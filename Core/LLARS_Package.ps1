# LLARS v2.4.0 portable script package helper. Requires built-in Windows PowerShell 5.1.
# Called only by the Script Launcher. Never executes a packaged file.
[CmdletBinding()]
param(
    [ValidateSet('Export','Preview','Inspect','Extract')][string]$Action,
    [string]$Root,
    [string]$Source,
    [string]$Metadata,
    [string]$Archive,
    [string]$Destination,
    [string]$Guide,
    [string]$Result,
    [string]$ExpectedDigest,
    [switch]$IncludeSettings
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$MaxCount = 300
$MaxBytes = 32MB
$MaxArchive = 34MB
$utf8 = [System.Text.UTF8Encoding]::new($false)

function Read-Ini([string]$path) {
    $ini = @{}
    $section = ''
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        if ($line -match '^\s*\[([^\]]+)\]\s*$') { $section = $Matches[1]; continue }
        if ($line -match '^([^=]+)=(.*)$' -and $section -ne '') {
            $ini[($section + '.' + $Matches[1].Trim())] = $Matches[2]
        }
    }
    return $ini
}
function Decode-Description([string]$text) {
    if (!$text.StartsWith('LLARS_DESC_V1:')) { return $text }
    $text = $text.Substring(14)
    # Percent-escaping matches LLARS_CreatorDescriptionEncode. Decode %25 LAST.
    $text = $text.Replace('%5B','[').Replace('%5D',']').Replace('%7C','|').Replace('%7F',[string][char]127)
    for ($i=1; $i -le 31; $i++) { $text = $text.Replace(('%{0:X2}' -f $i),[string][char]$i) }
    return $text.Replace('%25','%')
}
function Encode-Description([string]$text) {
    $old = $text
    $text = $text.Replace('%','%25')
    for ($i=1; $i -le 31; $i++) { $text = $text.Replace([string][char]$i,('%{0:X2}' -f $i)) }
    $text = $text.Replace([string][char]127,'%7F').Replace('[','%5B').Replace(']','%5D').Replace('|','%7C')
    if ($text -eq $old -and !$text.StartsWith('LLARS_DESC_V1:')) { return $old }
    return 'LLARS_DESC_V1:' + $text
}
function Fail([string]$message) { throw $message }
function Ensure-Text([string]$value,[string]$name,[int]$max) {
    if ([string]::IsNullOrWhiteSpace($value) -or $value.Length -gt $max -or $value -match '[\x00-\x1f\[\]|]') { Fail "Invalid package $name." }
}
function Validate-Rel([string]$path) {
    if ([string]::IsNullOrWhiteSpace($path) -or $path.Length -gt 190 -or $path -match '[\\:*?"<>|\x00-\x1f]' -or $path.StartsWith('/') -or $path.EndsWith('/')) { Fail 'Invalid archive filename.' }
    foreach ($part in $path.Split('/')) {
        if (!$part -or $part -in @('.','..') -or $part -match '[. ]$' -or $part -match '^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\..*)?$') { Fail 'Unsafe package path segment.' }
    }
}
function Validate-Metadata($m) {
    if ($m.format -ne 'LLARS Script Package' -or [int]$m.schema -ne 1) { Fail 'Not a supported LLARS script package.' }
    Ensure-Text ([string]$m.id) 'ID' 100
    Ensure-Text ([string]$m.name) 'name' 80
    Ensure-Text ([string]$m.author) 'author' 80
    Ensure-Text ([string]$m.category) 'category' 40
    Ensure-Text ([string]$m.version) 'version' 32
    if ([string]::IsNullOrWhiteSpace([string]$m.description) -or ([string]$m.description).Length -gt 400) { Fail 'Invalid package description.' }
    if ($m.difficulty -notin @('Easy','Intermediate','Hard') -or $m.family -notin @('Normal','Menu Entry Swapper')) { Fail 'Invalid script difficulty/family.' }
    if ($m.settings -notin @('Clean','Included')) { Fail 'Invalid package settings policy.' }
    try { $minimum = [version]([string]$m.min_llars_version) } catch { Fail 'Invalid minimum LLARS version.' }
    if ($minimum -gt [version]'2.4.0') { Fail 'This package needs a newer LLARS version.' }
    if ([string]$m.entry -notmatch '^[^\\/:*?"<>|\x00-\x1f]+\.ahk$') { Fail 'Invalid script entry point.' }
    Validate-Rel ([string]$m.entry)
}
function Check-Reparse([string]$path,[string]$stop) {
    $path = [IO.Path]::GetFullPath($path)
    while ($true) {
        if ([IO.File]::Exists($path) -or [IO.Directory]::Exists($path)) {
            $attr = [IO.File]::GetAttributes($path)
            if (($attr -band [IO.FileAttributes]::ReparsePoint) -ne 0) { Fail 'Linked files and folders cannot be packaged.' }
        }
        if ([string]::Equals($path, $stop, [StringComparison]::OrdinalIgnoreCase)) { break }
        $parent = [IO.Directory]::GetParent($path)
        if ($null -eq $parent) { break }
        $path = $parent.FullName
    }
}
function Clean-Config([byte[]]$raw) {
    $ms = [IO.MemoryStream]::new($raw)
    $reader = [IO.StreamReader]::new($ms,$utf8,$true)
    $content = $reader.ReadToEnd()
    $reader.Close()
    $lines = [regex]::Split($content,'\r\n|\n|\r')
    $kind = ''
    $block = New-Object 'System.Collections.Generic.List[string]'
    $out = New-Object 'System.Collections.Generic.List[string]'
    function Flush-Block {
        if ($block.Count -eq 0) { return }
        $type = ''
        foreach ($line in $block) { if ($line -match '^\s*type\s*=\s*(hotkey|coordinate|color)\s*$') { $type = $Matches[1].ToLowerInvariant(); break } }
        foreach ($line in $block) {
            if ($line -match '^\s*([^=;#]+?)\s*=(.*)$') {
                $rawKey = $Matches[1]
                $key = $rawKey.Trim().ToLowerInvariant()
                $private = $key -match '(password|secret|token|api.?key|username|account|email|session|auth)'
                $typed = ($type -eq 'hotkey' -and $key -eq 'hotkey') -or ($type -eq 'coordinate' -and $key -in @('xmin','xmax','ymin','ymax','x','y')) -or ($type -eq 'color' -and $key -in @('color','hex','value','variation','tolerance'))
                if ($private -or $typed) { $line = $rawKey + '=' }
            }
            $out.Add($line)
        }
        $block.Clear()
    }
    foreach ($line in $lines) {
        if ($line -match '^\s*\[[^\]]+\]') { Flush-Block }
        $block.Add($line)
    }
    Flush-Block
    return $utf8.GetBytes(($out -join "`r`n"))
}
function Hash-Bytes([byte[]]$bytes) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-','').ToLowerInvariant() } finally { $sha.Dispose() }
}
function Read-Archive([string]$path) {
    if (![IO.File]::Exists($path) -or (Get-Item -LiteralPath $path).Length -gt $MaxArchive) { Fail 'Package archive is missing or too large.' }
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        $seen = @{}
        $files = @{}
        $sum = 0L
        $manifestEntry = $null
        foreach ($item in $zip.Entries) {
            $name = $item.FullName
            Validate-Rel $name
            $key = $name.ToLowerInvariant()
            if ($seen.ContainsKey($key)) { Fail 'Package contains duplicate filenames.' }
            $seen[$key] = $true
            if ($name -ne 'LLARS-Package.json' -and !$name.StartsWith('Script/',[StringComparison]::Ordinal)) { Fail 'Package contains files outside Script/.' }
            # Reject directory records, Unix symbolic links, and non-regular files.
            if ($name.EndsWith('/') -or (($item.ExternalAttributes -shr 16) -band 0xF000) -eq 0xA000) { Fail 'Package has a linked or directory entry.' }
            $sum += [long]$item.Length
            if ($sum -gt $MaxBytes -or $seen.Count -gt ($MaxCount + 1) -or $item.Length -gt $MaxBytes) { Fail 'Package exceeds file count or 32 MB size limit.' }
            if ($name -eq 'LLARS-Package.json') { $manifestEntry = $item }
            else { $files[$name] = $item }
        }
        if (!$manifestEntry -or $manifestEntry.Length -gt 128KB) { Fail 'Package manifest is missing or oversized.' }
        $reader = [IO.StreamReader]::new($manifestEntry.Open(),$utf8,$true)
        try { $manifest = $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Close() }
        Validate-Metadata $manifest
        if (@($manifest.files).Count -ne $files.Count -or $files.Count -lt 1) { Fail 'Package file inventory is incomplete.' }
        $listed = @{}
        foreach ($decl in @($manifest.files)) {
            $name = [string]$decl.path
            Validate-Rel $name
            $key = ('Script/' + $name).ToLowerInvariant()
            if ($listed.ContainsKey($key) -or !$seen.ContainsKey($key)) { Fail 'Manifest contains duplicate/missing files.' }
            $listed[$key] = $true
            $entry = $files['Script/' + $name]
            if (!$entry -or [long]$decl.size -ne [long]$entry.Length -or [string]$decl.sha256 -notmatch '^[0-9a-fA-F]{64}$') { Fail 'Manifest size/hash is invalid.' }
            $sha = [Security.Cryptography.SHA256]::Create()
            $stream = $entry.Open()
            try { $actual = ([BitConverter]::ToString($sha.ComputeHash($stream))).Replace('-','').ToLowerInvariant() } finally { $stream.Close(); $sha.Dispose() }
            if ($actual -ne $decl.sha256) { Fail 'Package content hash mismatch.' }
        }
        if (!$listed.ContainsKey(('Script/' + $manifest.entry).ToLowerInvariant())) { Fail 'Script entry point is missing.' }
        return $manifest
    } finally { $zip.Dispose() }
}
function Write-Result($data,[string]$status,[string]$message,[string]$fingerprint = '',[bool]$withReview = $false) {
    if (!$Result) { return }
    $lines = New-Object 'System.Collections.Generic.List[string]'
    $lines.Add('[Result]')
    $lines.Add('Status=' + $status)
    $cleanMessage = [string]($message -replace '[\r\n=\[\]]',' ')
    $lines.Add('Message=' + $cleanMessage.Substring(0,[Math]::Min(400,$cleanMessage.Length)))
    if ($data) {
        $lines.Add('[Package]')
        foreach ($field in @('id','name','author','category','version','difficulty','family','entry','settings')) {
            $lines.Add($field + '=' + [string]$data.$field)
        }
        $lines.Add('description=' + (Encode-Description ([string]$data.description)))
        $lines.Add('count=' + @($data.files).Count)
        if ($withReview) {
            $lines.Add('[Review]')
            $lines.Add('Fingerprint=' + $fingerprint)
            $lines.Add('Count=' + @($data.files).Count)
            $total = 0L
            $index = 0
            foreach ($file in @($data.files)) {
                $index++
                $total += [long]$file.size
                $lines.Add(('File{0}={1} | {2} bytes | SHA256 {3}' -f $index,$file.path,$file.size,$file.sha256))
            }
            $lines.Add('TotalBytes=' + $total)
        }
    }
    [IO.File]::WriteAllText($Result,($lines -join "`r`n"),[Text.Encoding]::Unicode)
}
try {
    $data = $null
    $fingerprint = ''
    if ($Action -eq 'Export' -or $Action -eq 'Preview') {
        if (![IO.Directory]::Exists($Source) -or ![IO.File]::Exists($Metadata)) { Fail 'Script source or metadata is missing.' }
        $raw = Read-Ini $Metadata
        $family = $raw['Package.Family']
        $m = [pscustomobject][ordered]@{
            format = 'LLARS Script Package'; schema = 1
            id = $raw['Package.Id']; name = $raw['Package.Name']; author = $raw['Package.Author']
            category = $raw['Package.Category']; version = $raw['Package.Version']
            difficulty = $raw['Package.Difficulty']; family = $family
            entry = $raw['Package.Entry']; description = (Decode-Description $raw['Package.Description'])
            settings = $(if ($IncludeSettings) { 'Included' } else { 'Clean' })
            min_llars_version = '2.4.0'; files = @()
        }
        Validate-Metadata $m
        $rootFull = [IO.Path]::GetFullPath($Root).TrimEnd('\')
        $sourceFull = [IO.Path]::GetFullPath($Source).TrimEnd('\')
        if (!$sourceFull.StartsWith($rootFull + '\',[StringComparison]::OrdinalIgnoreCase)) { Fail 'Script source lies outside LLARS.' }
        Check-Reparse $sourceFull $rootFull
        # Walk explicitly. Never recurse through a junction or symlink.
        $items = New-Object 'System.Collections.Generic.List[object]'
        $pending = New-Object 'System.Collections.Generic.Stack[string]'
        $pending.Push($sourceFull)
        $visited = 0
        while ($pending.Count -gt 0) {
            $folder = $pending.Pop()
            Check-Reparse $folder $sourceFull
            foreach ($item in Get-ChildItem -LiteralPath $folder -Force) {
                Check-Reparse $item.FullName $sourceFull
                $visited++
                if ($visited -gt $MaxCount) { Fail 'Too many script files or folders to export.' }
                if ($item.PSIsContainer) { $pending.Push($item.FullName) }
                else { $items.Add($item) }
            }
        }
        $contents = New-Object System.Collections.ArrayList
        $total = 0L
        foreach ($item in $items) {
            Check-Reparse $item.FullName $sourceFull
            $rel = $item.FullName.Substring($sourceFull.Length + 1).Replace('\','/')
            Validate-Rel $rel
            if ($rel -match '(?i)(^|/)(\.git|__pycache__|node_modules)(/|$)' -or $rel -match '(?i)\.(log|tmp|bak|pyc)$') { continue }
            $bytes = [IO.File]::ReadAllBytes($item.FullName)
            if ($rel -ieq 'Config.ini' -and !$IncludeSettings) { $bytes = Clean-Config $bytes }
            $total += $bytes.Length
            if ($total -gt $MaxBytes) { Fail 'Script folder exceeds 32 MB.' }
            [void]$contents.Add([pscustomobject]@{ path=$rel; bytes=$bytes })
        }
        if ($Guide -and [IO.File]::Exists($Guide) -and !($contents | Where-Object { $_.path -ieq 'Instructions.txt' })) {
            Check-Reparse $Guide $rootFull
            $bytes = [IO.File]::ReadAllBytes($Guide)
            $total += $bytes.Length
            if ($total -gt $MaxBytes) { Fail 'Script folder exceeds 32 MB.' }
            [void]$contents.Add([pscustomobject]@{path='Instructions.txt'; bytes=$bytes})
        }
        # Newly exported LLARS packages must carry their setup instructions.
        # Import keeps accepting older schema-1 packages without a guide.
        if (!($contents | Where-Object { $_.path -ieq 'Instructions.txt' -and $_.bytes.Length -gt 0 })) {
            Fail 'Add a nonempty Instructions.txt to the script before sharing. For imported .ahk files, choose Edit Instructions in the Launcher.'
        }
        if (!($contents | Where-Object { $_.path -ieq $m.entry })) { Fail 'Selected .ahk entry point is missing.' }
        if (!$contents.Count -or $contents.Count -gt $MaxCount) { Fail 'Invalid file count.' }
        # Preview and Export use the exact same filtered, sanitized bytes.
        # A fingerprint binds the review to both creator metadata and file contents.
        $contents = @($contents | Sort-Object -Property path)
        $m.files = @($contents | ForEach-Object { [pscustomobject][ordered]@{path=$_.path;sha256=(Hash-Bytes $_.bytes);size=$_.bytes.Length} })
        $fingerprint = Hash-Bytes ($utf8.GetBytes((ConvertTo-Json -InputObject $m -Depth 6 -Compress)))
        if ($Action -eq 'Preview') {
            $data = $m
        } else {
            if ($ExpectedDigest -notmatch '^[0-9a-fA-F]{64}$' -or $fingerprint -ne $ExpectedDigest.ToLowerInvariant()) {
                Fail 'Script, guide, assets, settings, or package details changed after review. Click Review Files again before saving.'
            }
        if ([IO.File]::Exists($Archive)) { Fail 'Destination package already exists; choose a new name.' }
        $outputDir = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Archive))
        if (![IO.Directory]::Exists($outputDir)) { Fail 'Destination folder is missing.' }
        $temporary = $Archive + '.llars-creating'
        if ([IO.File]::Exists($temporary)) { Fail 'Package staging file already exists.' }
        try {
            $zip = [IO.Compression.ZipFile]::Open($temporary,[IO.Compression.ZipArchiveMode]::Create)
            try {
                foreach ($file in $contents) {
                    $entry = $zip.CreateEntry('Script/' + $file.path,[IO.Compression.CompressionLevel]::Optimal)
                    $stream = $entry.Open()
                    try { $stream.Write($file.bytes,0,$file.bytes.Length) } finally { $stream.Close() }
                }
                $json = ConvertTo-Json -InputObject $m -Depth 6
                $bytes = $utf8.GetBytes($json)
                $entry = $zip.CreateEntry('LLARS-Package.json',[IO.Compression.CompressionLevel]::Optimal)
                $stream = $entry.Open()
                try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Close() }
            } finally { $zip.Dispose() }
            # Self-test newly created ZIP before committing a visible package.
            $verified = Read-Archive $temporary
            [IO.File]::Move($temporary,$Archive)
            $data = $verified
        } finally { if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) } }
        }
    } elseif ($Action -eq 'Inspect') {
        $data = Read-Archive $Archive
    } elseif ($Action -eq 'Extract') {
        $data = Read-Archive $Archive
        if ([IO.Directory]::Exists($Destination) -or [IO.File]::Exists($Destination)) { Fail 'Staging directory already exists.' }
        $parent = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Destination))
        if (![IO.Directory]::Exists($parent)) { Fail 'Staging parent is missing.' }
        Check-Reparse $parent $null
        [IO.Directory]::CreateDirectory($Destination) | Out-Null
        try {
            $zip = [IO.Compression.ZipFile]::OpenRead($Archive)
            try {
                foreach ($entry in $zip.Entries) {
                    if ($entry.FullName -eq 'LLARS-Package.json') { continue }
                    $rel = $entry.FullName.Substring(7)
                    Validate-Rel $rel
                    $target = [IO.Path]::GetFullPath((Join-Path $Destination ($rel.Replace('/','\'))))
                    if (!$target.StartsWith(([IO.Path]::GetFullPath($Destination).TrimEnd('\') + '\'),[StringComparison]::OrdinalIgnoreCase)) { Fail 'Package path escapes staging folder.' }
                    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
                    $inputStream = $entry.Open()
                    $outputStream = [IO.File]::Open($target,[IO.FileMode]::CreateNew)
                    try { $inputStream.CopyTo($outputStream) } finally { $outputStream.Close(); $inputStream.Close() }
                }
            } finally { $zip.Dispose() }
            # Verify final extracted bytes against the already-validated manifest.
            foreach ($decl in @($data.files)) {
                $target = Join-Path $Destination (([string]$decl.path).Replace('/','\'))
                $actual = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
                if ($actual -ne $decl.sha256) { Fail 'Extracted file failed its content hash check.' }
            }
        } catch { [IO.Directory]::Delete($Destination,$true); throw }
    }
    Write-Result $data 'OK' 'Package validated successfully.' $fingerprint ($Action -eq 'Preview')
    exit 0
} catch {
    Write-Result $null 'ERROR' $_.Exception.Message
    exit 1
}
