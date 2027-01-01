[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Root,
    [ValidateSet('Sync','Publish','Restore','RestoreSelected')][string]$Mode = 'Sync',
    [string]$Snapshot = '',
    [ValidatePattern('^(?:[0-9a-f]{32})?$')][string]$Operation = ''
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

function Full([string]$p) {
    $full=[IO.Path]::GetFullPath($p)
    if ($full -eq [IO.Path]::GetPathRoot($full)) { return $full }
    $full.TrimEnd('\')
}
function Safe([string]$p) {
    $p = Full $p
    if ($p -notmatch '^[A-Za-z]:\\' -or $p -match '[\x00-\x1f]') { throw 'Only plain local paths are supported.' }
    $cursor = [IO.Path]::GetPathRoot($p)
    if ($p -eq $cursor) { return $p }
    foreach ($part in ($p.Substring($cursor.Length) -split '\\')) {
        if ($part -match '^[ ]|[. ]$|[:<>|?*"]|^(CON|PRN|AUX|NUL|CONIN\$|CONOUT\$|COM[1-9\u00b9\u00b2\u00b3]|LPT[1-9\u00b9\u00b2\u00b3])(\.|$)') { throw 'Unsafe path component.' }
        $cursor = Join-Path $cursor $part
        $item=Get-Item -LiteralPath $cursor -Force -ErrorAction SilentlyContinue
        if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Linked files and folders are not copied.' }
    }
    $p
}
function Under([string]$base,[string]$relative) {
    if (-not $relative -or $relative -match '^[\\/]|[:/\x00-\x1f]|(^|\\)\.\.?($|\\)|\\\\|\\$') { throw 'Unsafe relative path.' }
    $p = Safe (Join-Path $base $relative)
    if (-not $p.StartsWith($base.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Path leaves its library.' }
    $p
}
function TextHash([string]$s) {
    $sha=[Security.Cryptography.SHA256]::Create()
    try { ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($s)))).Replace('-','').ToLowerInvariant() } finally { $sha.Dispose() }
}
function Hash([string]$p) { (Get-FileHash -LiteralPath (Safe $p) -Algorithm SHA256).Hash.ToLowerInvariant() }
function Ensure([string]$p) { $p=Safe $p; [void][IO.Directory]::CreateDirectory($p) }
function WriteAtomic([string]$p,[string]$value) {
    $p=Safe $p; Ensure (Split-Path -Parent $p)
    $tmp=$p+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
    try {
        [IO.File]::WriteAllText($tmp,$value,[Text.UTF8Encoding]::new($false))
        if (Test-Path -LiteralPath $p) { [IO.File]::Replace($tmp,$p,[NullString]::Value) } else { [IO.File]::Move($tmp,$p) }
    } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
}
function CopyChecked([string]$src,[string]$dst,[string]$expected) {
    $src=Safe $src; $dst=Safe $dst; Ensure (Split-Path -Parent $dst)
    $tmp=$dst+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
    try {
        [IO.File]::Copy($src,$tmp,$false)
        if ((Hash $tmp) -ne $expected -or (Hash $src) -ne $expected) { throw 'A file changed while being copied.' }
        [IO.File]::Move($tmp,$dst)
    } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
}
function ReadBounded([string]$p,[long]$limit) {
    $p=Safe $p
    $stream=[IO.File]::Open($p,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
    try {
        if ($stream.Length -gt $limit) { throw 'Saved library metadata exceeds its size limit.' }
        $reader=[IO.StreamReader]::new($stream)
        try { $reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $stream.Dispose() }
}
function ReadId([string]$p) {
    if (-not [IO.File]::Exists((Safe $p))) { return '' }
    $id=(ReadBounded $p 128).Trim()
    if ($id -notmatch '^[a-f0-9]{64}$') { throw 'Invalid saved library reference.' }
    $id
}
function Ini([string]$p) {
    $result=@{}; $part=''
    foreach ($line in ((ReadBounded $p 4MB) -split '\r?\n')) {
        if ($line -match '^\[([^\]]+)\]\s*$') { $part=$Matches[1]; if ($result.ContainsKey($part)) { throw 'Duplicate registry section.' }; $result[$part]=@{} }
        elseif ($part -and $line -match '^([^;=]+)=(.*)$') {
            $k=$Matches[1].Trim(); if ($result[$part].ContainsKey($k)) { throw 'Duplicate registry field.' }; $result[$part][$k]=$Matches[2]
        }
    }
    $result
}
function RegistryDirs([string]$base) {
    $p=Under $base 'Scripts\LLARS Creator Registry.ini'
    if (-not [IO.File]::Exists($p)) { return }
    $data=Ini $p
    if (-not $data.ContainsKey('Registry') -or $data.Registry['Count'] -notmatch '^\d{1,4}$' -or [int]$data.Registry['Count'] -gt 5000) { throw 'Invalid personal script registry.' }
    $seen=@{}
    for ($i=1;$i -le [int]$data.Registry['Count'];$i++) {
        $r=$data["Item$i"]
        if (-not $r -or $r.RootDirectory -notin @('Scripts','Scripts - Menu Entry Swapper') -or $r.FileName -notmatch '^[^\\/:*?"<>|]+\.ahk$' -or -not $r.RelativeDirectory) { throw 'Invalid personal script entry.' }
        $dir=$r.RootDirectory+'\'+$r.RelativeDirectory
        [void](Under $base $dir)
        foreach ($official in $script:Official) {
            if ($dir -ieq $official -or $official.StartsWith($dir+'\',[StringComparison]::OrdinalIgnoreCase) -or $dir.StartsWith($official+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Personal registration overlaps a shipped script directory.' }
        }
        $entry=Under $base ($dir+'\'+$r.FileName)
        if (-not [IO.File]::Exists($entry)) { throw ('Registered script is missing: '+$dir) }
        if (-not $seen.ContainsKey($dir)) { $seen[$dir]=$true; $dir }
    }
}
function Inventory([string]$base) {
    $files=@{}; $bytes=[long]0; $itemsVisited=0
    $registry='Scripts\LLARS Creator Registry.ini'
    if ([IO.File]::Exists((Under $base $registry))) {
        $registryPath=Under $base $registry
        $bytes=(Get-Item -LiteralPath $registryPath).Length
        if ($bytes -gt 4MB) { throw 'Personal registry exceeds its size limit.' }
        $files[$registry]=Hash $registryPath
    }
    $dirs=@(RegistryDirs $base)
    foreach ($dir in $dirs) {
        $pending=[Collections.Generic.Stack[string]]::new(); $pending.Push((Under $base $dir))
        while ($pending.Count) {
            foreach ($item in (Get-ChildItem -LiteralPath ($pending.Pop()) -Force)) {
                $itemsVisited++
                if ($itemsVisited -gt 10000) { throw 'Personal script directory inventory exceeds 10000 entries.' }
                $path=Safe $item.FullName
                if ($item.PSIsContainer) { $pending.Push($path); continue }
                $rel=$path.Substring($base.Length+1)
                if ($files.ContainsKey($rel)) { continue }
                $bytes+=$item.Length
                if ($files.Count -ge 5000 -or $bytes -gt 536870912 -or $item.Length -gt 67108864) { throw 'Personal script library exceeds the 5000-file / 512 MiB limit.' }
                $files[$rel]=Hash $path
            }
        }
    }
    $assets=Under $base 'Assets\UI'
    if ([IO.Directory]::Exists($assets)) {
        foreach ($item in (Get-ChildItem -LiteralPath $assets -File -Force)) {
            if ($item.Name -notmatch '^header_[A-Za-z0-9_-]+\.png$' -or $item.Name -in $script:Headers) { continue }
            $bytes+=$item.Length
            if ($files.Count -ge 5000 -or $bytes -gt 536870912 -or $item.Length -gt 67108864) { throw 'Personal artwork exceeds the library limit.' }
            $files['Assets\UI\'+$item.Name]=Hash $item.FullName
        }
    }
    $lines=@(foreach ($rel in ($files.Keys | Sort-Object)) { $files[$rel]+[char]9+$rel })
    $text=$lines -join "`n"
    if ([Text.Encoding]::UTF8.GetByteCount($text) -gt 2MB) { throw 'Personal library inventory exceeds the 2 MiB preview limit.' }
    $text
}
function ReadSnapshot([string]$id) {
    $dir=Under $script:Store ('Scripts\'+$id)
    $manifest=Under $dir 'Inventory.txt'
    $text=ReadBounded $manifest 16MB
    if ((TextHash $text) -ne $id) { throw 'Saved script manifest is damaged.' }
    $content=Under $dir 'Files'
    if ((Inventory $content) -cne $text) { throw 'Saved personal files are missing or changed.' }
    $dir
}
function RemoveOwnedStage([string]$pending) {
    $pending=Safe $pending
    $stageParent=Under $script:Store 'Scripts'
    if ((Split-Path -Parent $pending) -ine $stageParent -or (Split-Path -Leaf $pending) -notmatch '^pending-[0-9a-f]{32}$') { throw 'Invalid staging directory.' }
    $dirs=[Collections.Generic.List[string]]::new()
    $dirs.Add($pending)
    $files=[Collections.Generic.List[string]]::new()
    for ($i=0;$i -lt $dirs.Count;$i++) {
        foreach ($item in (Get-ChildItem -LiteralPath $dirs[$i] -Force)) {
            $path=Safe $item.FullName
            if ($item.PSIsContainer) { $dirs.Add($path) } else { $files.Add($path) }
        }
    }
    foreach ($path in $files) { [IO.File]::Delete((Safe $path)) }
    for ($i=$dirs.Count-1;$i -ge 0;$i--) { [IO.Directory]::Delete((Safe $dirs[$i]),$false) }
}
function SaveSnapshot([string]$manifest,[string]$id) {
    $target=Under $script:Store ('Scripts\'+$id)
    if ([IO.Directory]::Exists($target)) { [void](ReadSnapshot $id); return }
    $pending=Under $script:Store ('Scripts\pending-'+[Guid]::NewGuid().ToString('N'))
    try {
        Ensure (Join-Path $pending 'Files')
        foreach ($line in ($manifest -split "`n")) {
            if (-not $line) { continue }
            $pair=$line -split "`t",2
            CopyChecked (Under $script:Root $pair[1]) (Under (Join-Path $pending 'Files') $pair[1]) $pair[0]
        }
        if ((Inventory (Join-Path $pending 'Files')) -cne $manifest -or (Inventory $script:Root) -cne $manifest) { throw 'Personal files changed during capture. Try again.' }
        WriteAtomic (Join-Path $pending 'Inventory.txt') $manifest
        $time=[DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss')+' UTC'
        WriteAtomic (Join-Path $pending 'Summary.txt') ("Captured: "+$time+"`r`nInstallation: "+$script:Root+"`r`nInventory: "+$id)
        [IO.Directory]::Move($pending,$target)
    } finally {
        if ([IO.Directory]::Exists($pending)) {
            try { RemoveOwnedStage $pending } catch {}
        }
    }
}
function RestoreSnapshot([string]$id) {
    $dir=ReadSnapshot $id
    $content=Join-Path $dir 'Files'
    $manifest=ReadBounded (Join-Path $dir 'Inventory.txt') 16MB
    $missingFiles=@(); $expected=@{}
    foreach ($line in ($manifest -split "`n")) {
        if (-not $line) { continue }
        $pair=$line -split "`t",2
        $expected[$pair[1]]=$pair[0]
        $target=Under $script:Root $pair[1]
        if (Test-Path -LiteralPath $target) {
            if (-not [IO.File]::Exists($target) -or (Hash $target) -ne $pair[0]) { throw ('Existing personal file differs: '+$pair[1]+'. Nothing was overwritten.') }
        } else { $missingFiles+= [pscustomobject]@{Rel=$pair[1];Target=$target;Hash=$pair[0]} }
    }
    # Existing unlisted files in a registered project could change its behavior.
    # Refuse a merge before writing any files.
    $visited=0
    foreach ($relative in @(RegistryDirs $content)) {
        $target=Under $script:Root $relative
        if (-not [IO.Directory]::Exists($target)) { continue }
        $pending=[Collections.Generic.Stack[string]]::new(); $pending.Push($target)
        while ($pending.Count) {
            foreach ($item in (Get-ChildItem -LiteralPath ($pending.Pop()) -Force)) {
                $visited++
                if ($visited -gt 10000) { throw 'Existing personal folder is too large to verify.' }
                $path=Safe $item.FullName
                if ($item.PSIsContainer) { $pending.Push($path); continue }
                $rel=$path.Substring($script:Root.Length+1)
                if (-not $expected.ContainsKey($rel)) { throw ('Existing project has an additional file: '+$rel+'. Nothing was overwritten.') }
            }
        }
    }
    # Publish the registry only after all its files are present.
    $copied=[Collections.Generic.List[object]]::new()
    try {
        foreach ($row in @($missingFiles | Sort-Object @{Expression={ $_.Rel -ieq 'Scripts\LLARS Creator Registry.ini' }})) {
            CopyChecked (Under $content $row.Rel) $row.Target $row.Hash
            $copied.Add($row)
        }
        if ((Inventory $script:Root) -cne $manifest) { throw 'Restored files differ from the saved library.' }
    } catch {
        $reason=$_.Exception.Message
        $retained=0
        for ($i=$copied.Count-1;$i -ge 0;$i--) {
            $row=$copied[$i]
            try {
                $path=Safe $row.Target
                if ([IO.File]::Exists($path)) {
                    if ((Hash $path) -eq $row.Hash) { [IO.File]::Delete($path) } else { $retained++ }
                }
            } catch { $retained++ }
        }
        throw ($reason+' Restore stopped; existing files were not overwritten. '+$retained+' newly copied file(s) could not be safely removed.')
    }
}
function SaveTools {
    $p=Under $script:Data 'Tools & Apps.ini'
    if (-not [IO.File]::Exists($p)) { return 'No tools registered.' }
    $ini=Ini $p
    if (-not $ini.Tools -or $ini.Tools['Count'] -notmatch '^\d{1,3}$' -or [int]$ini.Tools['Count'] -gt 100) { throw 'Invalid My Tools registry.' }
    $saved=0; $skipped=0
    for ($i=1;$i -le [int]$ini.Tools['Count'];$i++) {
        try {
            $source=$ini["Tool$i"].Path
            if (-not $source -or $source -notmatch '^[A-Za-z]:\\' -or -not [IO.File]::Exists((Safe $source))) { $skipped++; continue }
            $source=Safe $source
            if ([IO.DriveInfo]::new([IO.Path]::GetPathRoot($source)).DriveType -eq [IO.DriveType]::Network) { $skipped++; continue }
            $name=[IO.Path]::GetFileName($source)
            if ($name -match '\.ahk2?$' -or (Get-Item -LiteralPath $source).Length -gt 67108864) { $skipped++; continue }
            if ($source.StartsWith($script:Store+'\',[StringComparison]::OrdinalIgnoreCase)) { $skipped++; continue }
            $key=TextHash ($ini["Tool$i"].Path)
            $digest=Hash $source
            $folder=Under $script:Store ('Tools\'+$key)
            $target=Under $folder ($digest+'\'+$name)
            if (-not [IO.File]::Exists($target)) { CopyChecked $source $target $digest }
            if ((Hash $target) -ne $digest) { throw 'Saved tool checksum mismatch.' }
            WriteAtomic (Join-Path $folder 'Original.txt') $source
            WriteAtomic (Join-Path $folder 'Name.txt') ($ini["Tool$i"].Name)
            WriteAtomic (Join-Path $folder 'Current.txt') $digest
            $saved++
        } catch { $skipped++ }
    }
    "$saved tool file(s) protected; $skipped not updated (unavailable, unsupported, oversized or failed). Earlier copies remain. Installed apps may need dependencies."
}

$mutex=$null; $locked=$false; $status=''; $statusPath=''; $resultPath=''
try {
    $Root=Safe $Root
    $local=$env:LOCALAPPDATA
    if (-not $local) { $local=[Environment]::GetFolderPath('LocalApplicationData') }
    if (-not $local) { throw 'Local AppData unavailable.' }
    $Data=Safe (Join-Path $local 'LLARS')
    $Store=Safe (Join-Path $Data 'Personal Library')
    Ensure $Store
    $key=TextHash $Root
    $state=Under $Store ('Installations\'+$key)
    Ensure $state
    $statusPath=Join-Path $state 'Status.txt'
    if ($Operation) { $resultPath=Under $state ('Result-'+$Operation+'.txt') }
    $mutex=[Threading.Mutex]::new($false,'Local\LLARS-Personal-Library-v1')
    try { $locked=$mutex.WaitOne(5000) } catch [Threading.AbandonedMutexException] { $locked=$true }
    if (-not $locked) { throw 'Another personal library operation is busy. Try again.' }
    # Only completed outcomes are persisted. A process exit cannot leave an active status.
    foreach ($old in (Get-ChildItem -LiteralPath $state -File -Filter 'Result-*.txt' -ErrorAction SilentlyContinue)) {
        if ($old.Name -cmatch '^Result-[0-9a-f]{32}\.txt$' -and $old.LastWriteTimeUtc -lt [DateTime]::UtcNow.AddDays(-7)) {
            try { [IO.File]::Delete((Safe $old.FullName)) } catch {}
        }
    }
    $Official=@(foreach ($line in [IO.File]::ReadAllLines((Under $Root 'Core\LLARS_OfficialScripts.manifest'))) {
        if ($line -and -not $line.StartsWith('#')) { Split-Path -Parent (($line -split "`t")[0]) }
    })
    if (-not $Official.Count) { throw 'Shipped script manifest is unavailable.' }
    $Headers=@('ribbon','terrain','topographic','honeycomb','mosaic','spiral','digital_wave','polygon_grid','nebula_cloud','shadow_botanica','wild_horses','owl','lotus','mushrooms','forest_naturescape','watercolor','pointillism','artisan_mosaic') | ForEach-Object { 'header_'+$_+'.png' }
    Ensure (Join-Path $Store 'Scripts')
    $currentPath=Join-Path $Store 'Current.txt'
    $basePath=Join-Path $state 'Base.txt'
    $current=ReadId $currentPath; $base=ReadId $basePath
    $registry=Under $Root 'Scripts\LLARS Creator Registry.ini'
    $restored=$false
    try {
        if ($Mode -eq 'RestoreSelected') {
            if ($Snapshot -cnotmatch '^[0-9a-f]{64}$') { throw 'Choose a saved personal library.' }
            RestoreSnapshot $Snapshot
            WriteAtomic $basePath $Snapshot
            $status='RESTORED: Selected personal library restored. The current library for future installations was not changed.'
        } else {
        if ($Mode -eq 'Restore' -and -not $current) { throw 'No current personal library is saved.' }
        if ($current -and ($Mode -eq 'Restore' -or ($Mode -eq 'Sync' -and (-not $base -or $base -eq $current) -and -not [IO.File]::Exists($registry)))) {
            $before=""
            try { $before=Inventory $Root } catch {}
            RestoreSnapshot $current
            WriteAtomic $basePath $current
            $base=$current; $restored=((TextHash $before) -ne $current)
        }
        $manifest=Inventory $Root
        if ($manifest) {
            $id=TextHash $manifest
            SaveSnapshot $manifest $id
            if ($Mode -eq 'Publish' -or (-not $current -and -not $base) -or $current -eq $base -or $current -eq $id) {
                WriteAtomic $currentPath $id
                WriteAtomic $basePath $id
                $status=if ($restored) { 'RESTORED: Personal files were restored to this installation.' } else { ('Personal scripts and artwork protected: '+(@($manifest -split "`n").Count)+' files.') }
            } else {
                $status='REVIEW: This installation differs from the current saved library. Both copies are retained. Use Publish this installation only if it should become the current library.'
            }
        } else { $status='No registered personal scripts or custom headers to protect.' }
        }
    } catch { $status='REVIEW: '+$_.Exception.Message }
    try { $status+="`r`n"+(SaveTools) } catch { $status+="`r`nMy Tools: "+$_.Exception.Message }
    WriteAtomic $statusPath $status
    if ($resultPath) { WriteAtomic $resultPath $status }
} catch {
    $failure='REVIEW: '+$_.Exception.Message
    if ($locked -and $statusPath) { try { WriteAtomic $statusPath $failure } catch {} }
    if ($resultPath) { try { WriteAtomic $resultPath $failure } catch {} }
    exit 1
} finally {
    if ($locked) { $mutex.ReleaseMutex() }
    if ($mutex) { $mutex.Dispose() }
}
