# Snapshot LLARS personal notes, Script Insights history and selected Local AppData preferences.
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
            if ($info.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'LLARS user data path contains a reparse point.' }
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
        if ((Sha $temp) -cne $Hash) { throw 'LLARS user data checksum changed during copy.' }
        if (Test-Path -LiteralPath $Target) { throw 'LLARS user data destination became occupied.' }
        Move-Item -LiteralPath $temp -Destination $Target -ErrorAction Stop
        if ((Sha $Target) -cne $Hash) { throw 'LLARS user data destination failed checksum verification.' }
    } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue } }
}


# Read the legacy shared INI without changing its backup bytes.
function Read-SharedIni([string]$Path) {
    Guard-Path $Path
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf) -or (Get-Item -LiteralPath $Path).Length -gt 8388608) { throw 'Invalid shared settings snapshot.' }
    $result = [ordered]@{}
    $section = ''
    foreach ($line in [IO.File]::ReadAllLines($Path, [Text.Encoding]::Default)) {
        if ($line -match '^\s*\[([^\]]+)\]\s*$') {
            $section = $Matches[1].Trim()
            switch ($section) {
                'Script Selector' { $section = 'Launcher' }
                'Start Hotkey' { $section = 'Start' }
                'Information Hotkey' { $section = 'Information' }
                'Exit Hotkey' { $section = 'Exit' }
                'Developer Mode Hotkey' { $section = 'Developer Mode' }
                'Color/Coordinate/Hotkey Hotkey' { $section = 'Setup/Pause/Resume' }
                'Setup/Pause/Resume Hotkey' { $section = 'Setup/Pause/Resume' }
            }
            if (-not $result.Contains($section)) { $result[$section] = [ordered]@{} }
        } elseif ($section -and $line -match '^\s*([^#;=\s][^=]*)=(.*)$') {
            $result[$section][$Matches[1].Trim()] = $Matches[2].Trim()
        }
    }
    if ($result.Contains('LLARS') -and $result['LLARS'].Contains('config_schema')) {
        $schema = $result['LLARS']['config_schema']
        if ($schema -notmatch '^[12]$') { throw 'Unsupported shared settings schema.' }
    }
    return $result
}
function Merge-SharedIni($Base, $Legacy, [string]$Output) {
    foreach ($section in $Legacy.Keys) {
        if (-not $Base.Contains($section) -or $section -in @('Input Backend','Targeting','Logout','Random Sleep')) { $Base[$section] = [ordered]@{} }
        foreach ($key in $Legacy[$section].Keys) { $Base[$section][$key] = $Legacy[$section][$key] }
    }
    if (-not $Base.Contains('LLARS')) { $Base['LLARS'] = [ordered]@{} }
    $Base['LLARS']['config_schema'] = '2'
    $lines = [Collections.Generic.List[string]]::new()
    foreach ($section in $Base.Keys) {
        $lines.Add('[' + $section + ']')
        foreach ($key in $Base[$section].Keys) { $lines.Add($key + '=' + $Base[$section][$key]) }
        $lines.Add('')
    }
    [IO.File]::WriteAllLines($Output, $lines.ToArray(), [Text.Encoding]::Unicode)
}

# This manifest contains only user preferences; session records use their own manifest.
function AppData-Snapshot([string]$Root, [string]$Legacy, [string]$Snapshot, [string]$Action) {
    $names = @('Preferences.ini','HelpCenter.ini','DeveloperMousePath.ini')
    $folder = Join-Path $Snapshot 'AppData'
    $manifest = Join-Path $folder '.snapshot-sha256.txt'
    $lock = [Threading.Mutex]::new($false, 'Local\LLARS-Preferences-v1')
    $locked = $false
    try {
        try { $locked = $lock.WaitOne(5000) } catch [Threading.AbandonedMutexException] { $locked = $true }
        if (-not $locked) { throw 'LLARS preferences are busy.' }
        Guard-Path $Root
        if ($Action -eq 'Stage') {
            if (Test-Path -LiteralPath $folder) { throw 'Local AppData staging folder already exists.' }
            New-Item -ItemType Directory -Path $folder | Out-Null
            $lines = [Collections.Generic.List[string]]::new()
            foreach ($name in $names) {
                $source = Join-Path $Root $name
                if (-not (Test-Path -LiteralPath $source) -and $Legacy -and $name -ne 'Preferences.ini') {
                    $source = Join-Path $Legacy $name
                }
                if (-not (Test-Path -LiteralPath $source)) { if ($name -eq 'Preferences.ini') { throw 'Open Launcher before backing up shared settings.' }; continue }
                Guard-Path $source
                if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw 'Invalid preference file.' }
                $hash = Sha $source
                Copy-Verified $source (Join-Path $folder $name) $hash
                $lines.Add($hash + "`t" + $name)
            }
            [IO.File]::WriteAllLines($manifest, $lines.ToArray(), ([Text.UTF8Encoding]::new($false)))
            return
        }
        $entries = @{}
        $legacyConfig = Join-Path $Snapshot 'LLARS Config.ini'
        $legacyShared = $null
        if (Test-Path -LiteralPath $legacyConfig) {
            $legacyShared = Read-SharedIni $legacyConfig
            if (-not $legacyShared.Contains('Start') -or -not $legacyShared.Contains('Exit')) { throw 'Legacy shared settings lack required hotkeys.' }
        }
        if (Test-Path -LiteralPath $folder) {
            Guard-Path $folder
            Guard-Path $manifest
            if (-not (Test-Path -LiteralPath $manifest -PathType Leaf) -or (Get-Item -LiteralPath $manifest).Length -gt 2048) { throw 'Invalid Local AppData snapshot manifest.' }
            foreach ($line in [IO.File]::ReadAllLines($manifest)) {
                if ($line -cnotmatch '^([0-9a-f]{64})\t(Preferences\.ini|HelpCenter\.ini|DeveloperMousePath\.ini)$') { throw 'Invalid Local AppData snapshot entry.' }
                $hash = $Matches[1]; $name = $Matches[2]
                if ($entries.ContainsKey($name)) { throw 'Duplicate Local AppData snapshot entry.' }
                $source = Join-Path $folder $name
                Guard-Path $source
                if (-not (Test-Path -LiteralPath $source -PathType Leaf) -or (Sha $source) -cne $hash) { throw 'Local AppData snapshot checksum mismatch.' }
                $target = Join-Path $Root $name
                Guard-Path $target
                if ((Test-Path -LiteralPath $target) -and -not (Test-Path -LiteralPath $target -PathType Leaf)) { throw 'Preference destination is not a file.' }
                $entries[$name] = $hash
            }
            foreach ($file in @(Get-ChildItem -LiteralPath $folder -Force)) {
                Guard-Path $file.FullName
                if ($file.PSIsContainer -or ($file.Name -ne '.snapshot-sha256.txt' -and -not $entries.ContainsKey($file.Name))) { throw 'Unexpected Local AppData snapshot payload.' }
            }
        }
        $fromAppData = $entries.ContainsKey('Preferences.ini')
        Guard-Path (Join-Path $Root 'Preferences.ini')
        if (-not $fromAppData -and $null -eq $legacyShared) { throw 'Backup has no shared settings.' }
        if ($fromAppData) {
            $savedPreferences = Read-SharedIni (Join-Path $folder 'Preferences.ini')
            if ($null -eq $legacyShared -and (-not $savedPreferences.Contains('Start') -or -not $savedPreferences.Contains('Exit'))) { throw 'Shared settings snapshot lacks required hotkeys.' }
        }
        if ($null -ne $legacyShared -and -not $fromAppData) { $entries['Preferences.ini'] = '' }
        if ($Action -ne 'Restore' -or $entries.Count -eq 0) { return }
        New-Item -ItemType Directory -Path $Root -Force | Out-Null
        # Replacing preferences is explicit, just like restoring the shared config.
        # Stage and verify all files before replacing any of them.
        $staged = @{}
        $previous = @{}
        $changed = [Collections.Generic.List[string]]::new()
        $finished = $false
        try {
            foreach ($name in $entries.Keys) {
                $target = Join-Path $Root $name
                $temp = $target + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
                $staged[$name] = $temp
                if ($name -eq 'Preferences.ini' -and $null -ne $legacyShared) {
                    $base = [ordered]@{}
                    if ($fromAppData) { $base = $savedPreferences }
                    elseif (Test-Path -LiteralPath $target) { $base = Read-SharedIni $target }
                    Merge-SharedIni $base $legacyShared $temp
                    $null = Read-SharedIni $temp
                } else {
                    Copy-Verified (Join-Path $folder $name) $temp $entries[$name]
                }
            }
            foreach ($name in $entries.Keys) {
                $target = Join-Path $Root $name
                $temp = $staged[$name]
                if (Test-Path -LiteralPath $target) {
                    $rollback = $target + '.' + [Guid]::NewGuid().ToString('N') + '.rollback'
                    [IO.File]::Replace($temp, $target, $rollback)
                    $previous[$name] = $rollback
                } else { [IO.File]::Move($temp, $target) }
                $changed.Add($name)
            }
            $finished = $true
        } catch {
            foreach ($name in $changed) {
                $target = Join-Path $Root $name
                if ($previous.ContainsKey($name)) {
                    try {
                        $failedCopy = $target + "." + [Guid]::NewGuid().ToString("N") + ".failed"
                        [IO.File]::Replace($previous[$name], $target, $failedCopy)
                        Remove-Item -LiteralPath $failedCopy -Force -ErrorAction SilentlyContinue
                    }
                    catch { Write-Warning ('Preference rollback retained at: ' + $previous[$name]) }
                } else { Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue }
            }
            throw
        } finally {
            if ($finished) {
                foreach ($rollback in $previous.Values) { Remove-Item -LiteralPath $rollback -Force -ErrorAction SilentlyContinue }
            }
            foreach ($temp in $staged.Values) {
                if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
            }
        }
    } finally {
        if ($locked) { $lock.ReleaseMutex() }
        $lock.Dispose()
    }
}

function History-Name([string]$Name) { return $Name.Length -le 120 -and $Name -cmatch '^session-\d{14}-\d+-\d+-\d+\.tsv$' }
function History-File([string]$Path) {
    Guard-Path $Path
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf) -or (Get-Item -LiteralPath $Path).Length -gt 65536) { throw 'Invalid Script Insights history record.' }
}
function History-Merge([string]$Source,[string]$Destination,[string]$Hash) {
    $name = Split-Path -Leaf $Source
    if (-not (History-Name $name)) { throw 'Invalid Script Insights file name.' }
    $target = Join-Path $Destination $name
    $prefix = $name -replace '-\d+\.tsv$',''
    $suffix = [decimal]($name -replace '^.*-(\d+)\.tsv$','$1')
    $attempts = 0
    while (Test-Path -LiteralPath $target) {
        History-File $target
        if ((Sha $target) -ceq $Hash) { return }
        $attempts++
        if ($attempts -gt 10000 -or $suffix -gt 2147483647) { throw "Too many Script Insights history name collisions." }
        $suffix++
        $target = Join-Path $Destination ($prefix + '-' + $suffix.ToString([Globalization.CultureInfo]::InvariantCulture) + '.tsv')
    }
    Copy-Verified $Source $target $Hash
}
function History-Snapshot([string]$Root,[string]$Snapshot,[string]$Action) {
    $target = Join-Path $Root 'Script Insights History'
    $saved = Join-Path $Snapshot 'Script Insights History'
    $manifest = Join-Path $saved '.snapshot-sha256.txt'
    $lock = [Threading.Mutex]::new($false, 'Local\LLARS-Preferences-v1')
    $locked = $false
    try {
        try { $locked = $lock.WaitOne(5000) } catch [Threading.AbandonedMutexException] { $locked = $true }
        if (-not $locked) { throw 'Script Insights history is busy.' }
        Guard-Path $target
        if ($Action -eq 'Stage') {
            if (Test-Path -LiteralPath $saved) { throw 'Script Insights staging folder already exists.' }
            New-Item -ItemType Directory -Path $saved | Out-Null
            $old = Join-Path (Split-Path -Parent $PSScriptRoot) 'Script Insights History'
            foreach ($folder in @($target,$old)) {
                Guard-Path $folder
                if (-not (Test-Path -LiteralPath $folder)) { continue }
                if (-not (Test-Path -LiteralPath $folder -PathType Container)) { throw 'Invalid Script Insights history folder.' }
                foreach ($file in @(Get-ChildItem -LiteralPath $folder -Force)) {
                    if (-not (History-Name $file.Name)) { continue }
                    History-File $file.FullName
                    History-Merge $file.FullName $saved (Sha $file.FullName)
                }
            }
            $lines = [Collections.Generic.List[string]]::new()
            foreach ($file in @(Get-ChildItem -LiteralPath $saved -File -Force)) {
                $lines.Add((Sha $file.FullName) + [char]9 + $file.Name)
            }
            [IO.File]::WriteAllLines($manifest,$lines.ToArray(),([Text.UTF8Encoding]::new($false)))
            return
        }
        if (-not (Test-Path -LiteralPath $saved)) { return }
        Guard-Path $saved
        Guard-Path $manifest
        if (-not (Test-Path -LiteralPath $manifest -PathType Leaf) -or (Get-Item -LiteralPath $manifest).Length -gt 16777216) { throw 'Invalid Script Insights snapshot manifest.' }
        $entries = @{}
        foreach ($line in [IO.File]::ReadAllLines($manifest)) {
            if ($line -cnotmatch '^([0-9a-f]{64})\t(session-\d{14}-\d+-\d+-\d+\.tsv)$') { throw 'Invalid Script Insights snapshot entry.' }
            $hash = $Matches[1]; $name = $Matches[2]
            if (-not (History-Name $name)) { throw 'Invalid Script Insights file name.' }
            if ($entries.ContainsKey($name)) { throw 'Duplicate Script Insights snapshot entry.' }
            $file = Join-Path $saved $name
            History-File $file
            if ((Sha $file) -cne $hash) { throw 'Script Insights snapshot checksum mismatch.' }
            $entries[$name] = $hash
        }
        foreach ($file in @(Get-ChildItem -LiteralPath $saved -Force)) {
            Guard-Path $file.FullName
            if ($file.PSIsContainer -or ($file.Name -ne '.snapshot-sha256.txt' -and -not $entries.ContainsKey($file.Name))) { throw 'Unexpected Script Insights snapshot payload.' }
        }
        if ($Action -ne 'Restore' -or $entries.Count -eq 0) { return }
        if (-not (Test-Path -LiteralPath $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }
        Guard-Path $target
        foreach ($name in $entries.Keys) {
            History-Merge (Join-Path $saved $name) $target $entries[$name]
        }
    } finally {
        if ($locked) { $lock.ReleaseMutex() }
        $lock.Dispose()
    }
}

try {
    $local = $env:LOCALAPPDATA
    if (-not $local) { $local = [Environment]::GetFolderPath('LocalApplicationData') }
    if (-not $local) { throw 'Local AppData is unavailable for this Windows user.' }
    $dataRoot = Join-Path $local 'LLARS'
    # APPDATA identifies legacy Roaming data; all restores target Local AppData.
    $legacy = if ($env:APPDATA) { Join-Path $env:APPDATA 'LLARS' } else { '' }
    $notesRoot = Join-Path $dataRoot 'Personal Notes'
    if ($Mode -eq 'Stage' -and $legacy) {
        $oldNotes = Join-Path $legacy 'Personal Notes'
        if (Test-Path -LiteralPath $oldNotes) {
            if (Test-Path -LiteralPath $notesRoot) { throw 'Open the current LLARS Launcher once to merge Local and Roaming notes before backup.' }
            $notesRoot = $oldNotes
        }
    }
    $Snapshot = [IO.Path]::GetFullPath($Snapshot)
    if (-not (Test-Path -LiteralPath $Snapshot -PathType Container)) { throw 'Backup snapshot folder missing.' }
    Guard-Path $Snapshot
    Guard-Path $notesRoot
    AppData-Snapshot $dataRoot $legacy $Snapshot $(if ($Mode -eq "Restore") { "Validate" } else { $Mode })
    History-Snapshot $dataRoot $Snapshot $(if ($Mode -eq "Restore") { "Validate" } else { $Mode })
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
    if (-not (Test-Path -LiteralPath $saved)) {
        if ($Mode -eq 'Restore') { History-Snapshot $dataRoot $Snapshot 'Restore'; AppData-Snapshot $dataRoot $legacy $Snapshot 'Restore' }
        exit 0
    }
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
    History-Snapshot $dataRoot $Snapshot 'Restore'
    AppData-Snapshot $dataRoot $legacy $Snapshot 'Restore'
    Write-Output ('Restored {0} missing Personal Notes file(s); existing notes preserved.' -f $created.Count)
} catch { Write-Error ('LLARS user data: ' + $_.Exception.Message); exit 1 }
