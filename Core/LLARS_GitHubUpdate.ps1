# LLARS GitHub managed-import updates. No imported code is ever executed.
# Windows PowerShell 5.1; all repository downloads are performed by the
# existing bounded/validated LLARS_GitHubImport.ps1 Stage operation.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Initialize','Adopt','Compare','Apply')][string]$Action,
    [Parameter(Mandatory=$true)][string]$Root,
    [Parameter(Mandatory=$true)][string]$Managed,
    [Parameter(Mandatory=$true)][string]$StageFolder,
    [Parameter(Mandatory=$true)][string]$Owner,
    [Parameter(Mandatory=$true)][string]$Repo,
    [Parameter(Mandatory=$true)][string]$Entry,
    [Parameter(Mandatory=$true)][string]$SHA,
    [Parameter(Mandatory=$true)][string]$Result,
    [string]$ExpectedDigest = ''
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$TrackingName = 'LLARS-GitHub-Tracking.json'
$LogName = 'LLARS-GitHub-Update-Log.md'
$MaxFiles = 280
$MaxBytes = 33554432L
$Candidate = ''
$Backup = ''
function Fail([string]$why) { throw $why }
function Reply([string]$status,[string]$message,[hashtable]$fields) {
    $lines = New-Object 'System.Collections.Generic.List[string]'
    $lines.Add('[Result]')
    $lines.Add('Status=' + $status)
    $lines.Add('Message=' + ($message -replace '[\r\n=]',' '))
    foreach ($key in ($fields.Keys | Sort-Object)) {
        $v = [string]$fields[$key]
        if ($v -match '[\r\n]') { Fail 'Invalid update-result field.' }
        $lines.Add($key + '=' + $v)
    }
    [IO.File]::WriteAllText($Result,(($lines -join "`r`n") + "`r`n"), [Text.Encoding]::Unicode)
}
function Under([string]$child,[string]$parent) {
    $a = [IO.Path]::GetFullPath($child).TrimEnd('\')
    $b = [IO.Path]::GetFullPath($parent).TrimEnd('\')
    return $a.StartsWith($b+'\',[StringComparison]::OrdinalIgnoreCase)
}
function Safe-Relative([string]$rel) {
    if (!$rel -or $rel.Length -gt 512 -or $rel.Contains('/') -or $rel.StartsWith('\') -or $rel.Contains('\\')) { Fail 'Unsafe GitHub relative path.' }
    foreach ($part in $rel.Split('\')) {
        if (!$part -or $part -in @('.','..') -or $part.Length -gt 100 -or $part -match '[\x00-\x1f\\/:*?"<>|]' -or $part -match '[. ]$' -or $part -match '^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\..*)?$') { Fail 'Unsafe GitHub filename.' }
    }
}
function Protected([string]$rel) {
    $leaf = [IO.Path]::GetFileName($rel)
    return $leaf -in @('Config.ini','Instructions.txt','Creator Project.llars',$TrackingName,'LLARS-GitHub-Source.ini',$LogName)
}
function Safe-Tree([string]$path,[long]$limit = 67108864L) {
    if (!(Test-Path -LiteralPath $path -PathType Container)) { Fail 'Managed or staged directory is missing.' }
    $count = 0; $total = 0L
    foreach ($item in (Get-ChildItem -LiteralPath $path -Force -Recurse)) {
        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { Fail 'A folder link or symbolic link was found; update canceled.' }
        $rel = $item.FullName.Substring($path.TrimEnd('\').Length+1)
        Safe-Relative $rel
        if (!$item.PSIsContainer) {
            $count++; $total += [long]$item.Length
            if ($count -gt 1000 -or $total -gt $limit) { Fail 'Managed folder is too large to update safely.' }
        }
    }
}
function Inventory([string]$folder) {
    $hashes = @{}
    foreach ($item in (Get-ChildItem -LiteralPath $folder -File -Recurse -Force)) {
        $rel = $item.FullName.Substring($folder.TrimEnd('\').Length+1)
        Safe-Relative $rel
        if (!(Protected $rel)) { $hashes[$rel] = (Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash.ToLowerInvariant() }
    }
    return ,$hashes
}
function HashRows($map) {
    $rows = @()
    foreach ($name in ($map.Keys | Sort-Object)) { $rows += @{Path=$name; Hash=$map[$name]} }
    return $rows
}
function Save-Tracking([string]$path,[string]$sha,$map) {
    $meta = [ordered]@{Format=1; Owner=$Owner; Repo=$Repo; Repository=('https://github.com/'+$Owner+'/'+$Repo)
        Entry=$Entry; SHA=$sha; Files=@(HashRows $map) }
    $json = ConvertTo-Json -InputObject $meta -Depth 5
    [IO.File]::WriteAllText((Join-Path $path $TrackingName),$json,([Text.UTF8Encoding]::new($false)))
    $sourceLines = @('[Source]',('Owner='+$Owner),('Repo='+$Repo),('Entry='+$Entry),('SHA='+$sha))
    [IO.File]::WriteAllText((Join-Path $path 'LLARS-GitHub-Source.ini'), ($sourceLines -join "`r`n")+"`r`n",[Text.Encoding]::Unicode)
}
function Read-Tracking() {
    $path = Join-Path $Managed $TrackingName
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { Fail 'This import is not linked to a GitHub source yet.' }
    $meta = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($meta.Format -ne 1 -or $meta.Owner -cne $Owner -or $meta.Repo -cne $Repo -or $meta.Entry -cne $Entry -or $meta.SHA -notmatch '^(legacy|[a-fA-F0-9]{40})$') { Fail 'GitHub tracking information is invalid or does not match this repository.' }
    $files = @{}
    foreach ($row in @($meta.Files)) {
        $name = [string]$row.Path; $hash = [string]$row.Hash
        Safe-Relative $name
        if ((Protected $name) -or $hash -notmatch '^[a-fA-F0-9]{64}$' -or $files.ContainsKey($name)) { Fail 'Invalid or duplicate tracked file; nothing changed.' }
        $files[$name] = $hash.ToLowerInvariant()
    }
    if ($files.Count -gt $MaxFiles) { Fail 'Tracking inventory is too large.' }
    return @{SHA=[string]$meta.SHA; Files=$files}
}
function Compare-Files($old,$next) {
    $changes = New-Object 'System.Collections.Generic.List[object]'
    $conflicts = New-Object 'System.Collections.Generic.List[string]'
    foreach ($name in ($next.Keys | Sort-Object)) {
        $newHash = $next[$name]
        $oldExists = $old.ContainsKey($name)
        if ($oldExists -and $old[$name] -eq $newHash) { continue }
        $localPath = Join-Path $Managed $name
        if ($oldExists) {
            $localHash = ''
            if (Test-Path -LiteralPath $localPath -PathType Leaf) { $localHash = (Get-FileHash -LiteralPath $localPath -Algorithm SHA256).Hash.ToLowerInvariant() }
            if ($localHash -ne $old[$name]) { $conflicts.Add('Local changes: ' + $name) }
            $changes.Add(@{Kind='CHANGED'; Path=$name})
        } else {
            if (Test-Path -LiteralPath $localPath) { $conflicts.Add('Local file already exists: ' + $name) }
            $changes.Add(@{Kind='ADDED';Path=$name})
        }
    }
    foreach ($name in ($old.Keys | Sort-Object)) {
        if (!$next.ContainsKey($name)) {
            $localPath = Join-Path $Managed $name
            if (Test-Path -LiteralPath $localPath -PathType Leaf) {
                $h = (Get-FileHash -LiteralPath $localPath -Algorithm SHA256).Hash.ToLowerInvariant()
                if ($h -ne $old[$name]) { $conflicts.Add('Locally changed deleted upstream: ' + $name) }
            }
            $changes.Add(@{Kind='REMOVED';Path=$name})
        }
    }
    return @{Changes=@($changes.ToArray()); Conflicts=@($conflicts.ToArray())}
}
function Digest($map) {
    $s = New-Object Text.StringBuilder
    foreach ($name in ($map.Keys | Sort-Object)) { [void]$s.Append($name+'='+$map[$name]+"`n") }
    $sha256 = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha256.ComputeHash([Text.Encoding]::UTF8.GetBytes($s.ToString())))).Replace('-','').ToLowerInvariant() }
    finally { $sha256.Dispose() }
}
function To-Report($comparison,$next,$old) {
    $f = @{ Owner=$Owner; Repo=$Repo; Entry=$Entry; SHA=$SHA; PreviousSHA=$old.SHA
        ; Count=$comparison.Changes.Count; ConflictCount=$comparison.Conflicts.Count; Digest=(Digest $next)
        ; CanApply=([int]($comparison.Changes.Count -gt 0 -and $comparison.Conflicts.Count -eq 0)) }
    $i=0
    foreach ($c in $comparison.Changes) { $i++; $f['Change'+$i] = $c.Kind+'  '+$c.Path }
    $i=0
    foreach ($c in $comparison.Conflicts) { $i++; $f['Conflict'+$i] = $c }
    return $f
}
try {
    if ($Owner -notmatch '^[A-Za-z0-9][A-Za-z0-9_.-]{0,99}$' -or $Repo -notmatch '^[A-Za-z0-9][A-Za-z0-9_.-]{0,99}$' -or $SHA -notmatch '^[0-9a-fA-F]{40}$') { Fail 'Invalid GitHub identity.' }
    Safe-Relative $Entry
    if ($Entry -notmatch '(?i)\.ahk$') { Fail 'A tracked .ahk entry point is required.' }
    $managedBase = Join-Path ([IO.Path]::GetFullPath($Root)) 'Scripts\Custom\Imported'
    if (!(Under $Managed $managedBase)) { Fail 'Only the LLARS managed-import directory can be updated.' }
    if (!(Under $StageFolder ([IO.Path]::GetTempPath()))) { Fail 'Unexpected download staging location.' }
    $stageParent = Split-Path -Parent ([IO.Path]::GetFullPath($StageFolder))
    $stageLeaf = Split-Path -Leaf $stageParent
    if ($stageLeaf -notmatch '^LLARS_GitHub_Stage_[0-9a-f]{32}$') { Fail 'Unexpected GitHub staging directory.' }
    if (!(Test-Path -LiteralPath $Managed -PathType Container)) { Fail 'Imported script directory is missing.' }
    $Managed = [IO.Path]::GetFullPath($Managed).TrimEnd('\')
    $StageFolder = [IO.Path]::GetFullPath($StageFolder).TrimEnd('\')
    $entrySource = Join-Path $StageFolder $Entry
    if (!(Test-Path -LiteralPath $entrySource -PathType Leaf)) { Fail 'This entry point no longer exists in the new GitHub revision.' }
    $leaf = [IO.Path]::GetFileName($Entry)
    if (!(Test-Path -LiteralPath (Join-Path $Managed $leaf) -PathType Leaf)) { Fail 'The managed entry-point script was not found.' }
    $scope = [IO.Path]::GetDirectoryName($Entry)
    $source = if ($scope) { Join-Path $StageFolder $scope } else { $StageFolder }
    if (!(Under $source $StageFolder) -and $source -ne $StageFolder) { Fail 'Entry point escapes the GitHub source folder.' }
    Safe-Tree $Managed
    Safe-Tree $source $MaxBytes
    $remote = Inventory $source
    if ($remote.Count -gt $MaxFiles) { Fail 'There are too many files in the GitHub folder.' }
    if ($Action -eq 'Initialize') {
        if (Test-Path -LiteralPath (Join-Path $Managed $TrackingName)) { Fail 'This import already has update tracking.' }
        foreach ($name in $remote.Keys) {
            $localFile = Join-Path $Managed $name
            if (!(Test-Path -LiteralPath $localFile -PathType Leaf)) { Fail ('Cannot track missing imported file: '+$name) }
            if ((Get-FileHash -LiteralPath $localFile -Algorithm SHA256).Hash.ToLowerInvariant() -ne $remote[$name]) { Fail ('Imported content changed before tracking: '+$name) }
        }
        Save-Tracking $Managed $SHA $remote
        Reply 'OK' 'GitHub update tracking enabled for this import.' @{Owner=$Owner;Repo=$Repo;SHA=$SHA;Count=$remote.Count}
    } elseif ($Action -eq 'Adopt') {
        if (Test-Path -LiteralPath (Join-Path $Managed $TrackingName)) { Fail 'This import already has update tracking.' }
        $local = Inventory $Managed
        $initial = @{}
        foreach ($name in $local.Keys) { if ($remote.ContainsKey($name)) { $initial[$name] = $local[$name] } }
        if (!$initial.ContainsKey($leaf)) { Fail 'The selected GitHub entry does not match the installed script name.' }
        Save-Tracking $Managed 'legacy' $initial
        Reply 'OK' 'Existing import linked. Review differences before updating; a backup is retained.' @{Owner=$Owner;Repo=$Repo;SHA='legacy';Count=$initial.Count}
    } else {
        $old = Read-Tracking
        $comparison = Compare-Files $old.Files $remote
        $details = To-Report $comparison $remote $old
        if ($Action -eq 'Compare') {
            $message = if ($comparison.Conflicts.Count) { 'Local modifications need review; LLARS will not overwrite them.' } elseif ($comparison.Changes.Count) { 'Changes found. Review the files before applying.' } else { 'This imported script folder is up to date.' }
            Reply 'OK' $message $details
        } else {
            if ($comparison.Conflicts.Count) { Fail 'One or more locally changed files conflict with this update. Nothing was changed.' }
            if (!$comparison.Changes.Count) { Fail 'No changed files to apply.' }
            if (!$ExpectedDigest -or $ExpectedDigest -cne (Digest $remote)) { Fail 'Staged files differ from the reviewed update. Check again.' }
            $parent = Split-Path -Parent $Managed
            $id = [Guid]::NewGuid().ToString('N')
            $Candidate = Join-Path $parent ('.LLARS-GitHub-Pending-'+$id)
            $BackupRoot = Join-Path $parent 'LLARS-GitHub-Backups'
            if (!(Test-Path -LiteralPath $BackupRoot)) { [IO.Directory]::CreateDirectory($BackupRoot) | Out-Null }
            $Backup = Join-Path $BackupRoot ((Split-Path -Leaf $Managed)+'-'+[DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss')+'-'+$id.Substring(0,6))
            Copy-Item -LiteralPath $Managed -Destination $Candidate -Recurse -Force
            Safe-Tree $Candidate
            foreach ($c in $comparison.Changes) {
                $target = Join-Path $Candidate $c.Path
                if ($c.Kind -eq 'REMOVED') { if (Test-Path -LiteralPath $target -PathType Leaf) { Remove-Item -LiteralPath $target -Force } }
                else {
                    $sourceFile = Join-Path $source $c.Path
                    $destParent = Split-Path -Parent $target
                    if (!(Test-Path -LiteralPath $destParent)) { [IO.Directory]::CreateDirectory($destParent) | Out-Null }
                    Copy-Item -LiteralPath $sourceFile -Destination $target -Force
                }
            }
            Save-Tracking $Candidate $SHA $remote
            $logPath = Join-Path $Candidate $LogName
            $history = if (Test-Path -LiteralPath $logPath -PathType Leaf) { [IO.File]::ReadAllText($logPath) } else { '# LLARS GitHub update history' + "`r`n" }
            $add = "`r`n## " + [DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm') + ' UTC' + "`r`n"
            $add += '- Repository: `https://github.com/'+$Owner+'/'+$Repo+'`'+"`r`n"
            $add += '- Previous revision: `'+$old.SHA+'`'+"`r`n"
            $add += '- Installed revision: `'+$SHA+'`'+"`r`n"
            $add += '- Backup retained separately in `Scripts/Custom/Imported/LLARS-GitHub-Backups`.'+"`r`n"
            $add += '- Personal `Config.ini`, `Instructions.txt`, Creator project data and other untracked local files were preserved.'+"`r`n"
            foreach ($c in $comparison.Changes) { $add += '- '+$c.Kind+': `'+($c.Path -replace '`','')+'`'+"`r`n" }
            [IO.File]::WriteAllText($logPath, $history + $add, ([Text.UTF8Encoding]::new($false)))
            Safe-Tree $Candidate
            Move-Item -LiteralPath $Managed -Destination $Backup -ErrorAction Stop
            try { Move-Item -LiteralPath $Candidate -Destination $Managed -ErrorAction Stop; $Candidate = '' }
            catch {
                if (!(Test-Path -LiteralPath $Managed)) { Move-Item -LiteralPath $Backup -Destination $Managed -ErrorAction SilentlyContinue }
                throw
            }
            $details.Backup = $Backup
            Reply 'OK' 'GitHub update installed. Original folder backed up; changelog written.' $details
        }
    }
} catch {
    $message = [string]$_.Exception.Message
    try { Reply 'ERROR' $message @{} } catch {}
    Write-Error $message
    exit 1
} finally {
    if ($Candidate -and (Test-Path -LiteralPath $Candidate)) { Remove-Item -LiteralPath $Candidate -Recurse -Force -ErrorAction SilentlyContinue }
}
