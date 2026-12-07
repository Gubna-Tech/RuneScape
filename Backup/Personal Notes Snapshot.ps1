# Snapshot LLARS personal notes stored in the current Windows user's roaming AppData.
# PowerShell 5.1 compatible; never overwrites notes that already differ.
# Stage writes only to the backup staging directory. Validate performs no writes.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Stage','Validate','Restore')][string]$Mode,
    [Parameter(Mandatory=$true)][string]$Snapshot
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

function Guard-Path([string]$Path) {
    $cursor = [IO.Path]::GetPathRoot([IO.Path]::GetFullPath($Path))
    $rest = [IO.Path]::GetFullPath($Path).Substring($cursor.Length)
    foreach ($segment in ($rest -split '[\\/]')) {
        if (-not $segment) { continue }
        $cursor = Join-Path $cursor $segment
        if (Test-Path -LiteralPath $cursor) {
            $info = Get-Item -LiteralPath $cursor -Force
            if ($info.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Personal Notes path contains a reparse point.' }
        }
    }
}
function Note-Name([string]$Name) { return $Name -cmatch '^[0-9A-Fa-f]{16}\.txt$' }
function Note-File([string]$Path) {
    Guard-Path $Path
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw 'Personal Notes file missing.' }
    if ((Get-Item -LiteralPath $Path -Force).Length -gt 262144) { throw 'Personal Notes file exceeds the size limit.' }
}
function Sha([string]$Path) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() }
function Copy-Verified([string]$Source,[string]$Target,[string]$Hash) {
    $temp = $Target + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
    try {
        Copy-Item -LiteralPath $Source -Destination $temp -ErrorAction Stop
        if ((Sha $temp) -cne $Hash) { throw 'Personal Notes checksum changed during copy.' }
        if (Test-Path -LiteralPath $Target) { throw 'Personal Notes destination became occupied.' }
        Move-Item -LiteralPath $temp -Destination $Target -ErrorAction Stop
        if ((Sha $Target) -cne $Hash) { throw 'Personal Notes destination failed checksum verification.' }
    } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue } }
}

try {
    if (-not $env:APPDATA) { throw 'APPDATA is unavailable for this Windows user.' }
    $notesRoot = Join-Path $env:APPDATA 'LLARS\Personal Notes'
    $Snapshot = [IO.Path]::GetFullPath($Snapshot)
    if (-not (Test-Path -LiteralPath $Snapshot -PathType Container)) { throw 'Backup snapshot folder missing.' }
    Guard-Path $Snapshot
    Guard-Path $notesRoot
    $saved = Join-Path $Snapshot 'Personal Notes'
    $manifest = Join-Path $saved '.snapshot-sha256.txt'

    if ($Mode -eq 'Stage') {
        if (Test-Path -LiteralPath $saved) { throw 'Personal Notes staging folder is already present.' }
        New-Item -ItemType Directory -Path $saved -Force | Out-Null
        $lines = [Collections.Generic.List[string]]::new()
        if (Test-Path -LiteralPath $notesRoot) {
            if (-not (Test-Path -LiteralPath $notesRoot -PathType Container)) { throw 'Personal Notes path is not a folder.' }
            foreach ($file in @(Get-ChildItem -LiteralPath $notesRoot -Force -ErrorAction Stop)) {
                if (Note-Name $file.Name) {
                    if ($file.PSIsContainer) { throw 'Notes identifier must be a file, not a folder.' }
                    Note-File $file.FullName
                    $hash = Sha $file.FullName
                    $target = Join-Path $saved $file.Name
                    Copy-Verified $file.FullName $target $hash
                    $lines.Add($hash + "`t" + $file.Name)
                }
            }
        }
        if ($lines.Count -gt 4096) { throw 'Too many Personal Notes files.' }
        [IO.File]::WriteAllLines($manifest, $lines.ToArray(), ([Text.UTF8Encoding]::new($false)))
        Write-Output ('Staged {0} Personal Notes file(s).' -f $lines.Count)
        exit 0
    }

    # Older snapshots predate Personal Notes; absence is normal and must not fail restoration.
    if (-not (Test-Path -LiteralPath $saved)) { exit 0 }
    Guard-Path $saved
    if (-not (Test-Path -LiteralPath $saved -PathType Container)) { throw 'Invalid Personal Notes snapshot folder.' }
    if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) { throw 'Personal Notes snapshot manifest missing.' }
    Guard-Path $manifest
    if ((Get-Item -LiteralPath $manifest -Force).Length -gt 524288) { throw 'Personal Notes snapshot manifest is too large.' }
    $entries = [Collections.Generic.List[object]]::new()
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($line in [IO.File]::ReadAllLines($manifest)) {
        if ($line -cnotmatch '^([a-f0-9]{64})\t([a-fA-F0-9]{16}\.txt)$') { throw 'Invalid Personal Notes snapshot manifest entry.' }
        $hash = $Matches[1]; $name = $Matches[2]
        if (-not $seen.Add($name)) { throw 'Duplicate Personal Notes snapshot entry.' }
        if ($seen.Count -gt 4096) { throw 'Too many Personal Notes snapshot entries.' }
        $source = Join-Path $saved $name
        Note-File $source
        if ((Sha $source) -cne $hash) { throw 'Personal Notes snapshot checksum mismatch.' }
        $target = Join-Path $notesRoot $name
        if (Test-Path -LiteralPath $target) {
            Note-File $target
            if ((Sha $target) -cne $hash) { throw ('Personal Notes conflict: ' + $name + '. Keep both versions; nothing was overwritten.') }
        }
        $entries.Add(@($source, $target, $hash))
    }
    # Reject unexpected snapshot payloads even if their names were omitted from the manifest.
    foreach ($file in @(Get-ChildItem -LiteralPath $saved -Force -ErrorAction Stop)) {
        Guard-Path $file.FullName
        if ($file.PSIsContainer) { throw 'Unexpected directory in Personal Notes snapshot.' }
        if ($file.Name -ne '.snapshot-sha256.txt' -and -not $seen.Contains($file.Name)) { throw 'Unlisted Personal Notes snapshot file.' }
    }
    if ($Mode -eq 'Validate') { Write-Output ('Validated {0} Personal Notes file(s).' -f $entries.Count); exit 0 }
    if ($entries.Count -gt 0 -and -not (Test-Path -LiteralPath $notesRoot)) {
        New-Item -ItemType Directory -Path $notesRoot -Force | Out-Null
        Guard-Path $notesRoot
    }
    $created = [Collections.Generic.List[string]]::new()
    try {
        foreach ($entry in $entries) {
            if (Test-Path -LiteralPath $entry[1]) { continue }
            Copy-Verified $entry[0] $entry[1] $entry[2]
            $created.Add($entry[1])
        }
    } catch {
        foreach ($path in $created) { Remove-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue }
        throw
    }
    Write-Output ('Restored {0} missing Personal Notes file(s); existing notes preserved.' -f $created.Count)
} catch { Write-Error ('LLARS Personal Notes: ' + $_.Exception.Message); exit 1 }
