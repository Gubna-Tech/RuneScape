# LLARS personal library bundle transport. Windows PowerShell 5.1, no external tooling.
# A library is a verified ZIP of complete, individually verified LLARS Script ZIPs.
# Never runs any imported code. Existing single-script package schema is unchanged.
[CmdletBinding()]
param(
    [ValidateSet('Create','Inspect','Extract')][string]$Action,
    [string]$Archive,
    [string]$Source,
    [string]$Destination,
    [string]$Result
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$utf8 = [System.Text.UTF8Encoding]::new($false)
$MaxScripts = 50
$MaxNested = 34MB
$MaxPayload = 160MB
$MaxArchive = 170MB
function Fail([string]$message) { throw $message }
function Hash-Stream([IO.Stream]$stream) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','').ToLowerInvariant() }
    finally { $sha.Dispose() }
}
function Script-Info([string]$filename) {
    if (![IO.File]::Exists($filename)) { Fail 'A child script package is missing.' }
    if ((Get-Item -LiteralPath $filename).Length -gt $MaxNested) { Fail 'A child script ZIP exceeds the 34 MB limit.' }
    $zip = [IO.Compression.ZipFile]::OpenRead($filename)
    try {
        $m = $zip.GetEntry('LLARS-Package.json')
        if (!$m -or $m.Length -gt 128KB) { Fail 'A child ZIP lacks a valid script manifest.' }
        $reader = [IO.StreamReader]::new($m.Open(),$utf8,$true)
        try { $json = $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Close() }
        if ($json.format -ne 'LLARS Script Package' -or [int]$json.schema -ne 1) { Fail 'Only LLARS script packages can be included.' }
        if ([string]::IsNullOrWhiteSpace([string]$json.name) -or ([string]$json.name).Length -gt 80) { Fail 'A script has invalid identity metadata.' }
        return [string]$json.name
    } finally { $zip.Dispose() }
}
function Read-Library([string]$filename) {
    if (![IO.File]::Exists($filename) -or (Get-Item -LiteralPath $filename).Length -gt $MaxArchive) { Fail 'Library ZIP is missing or oversized.' }
    $zip = [IO.Compression.ZipFile]::OpenRead($filename)
    try {
        $manifest = $zip.GetEntry('LLARS-Library.json')
        if (!$manifest) { Fail 'NOT_LIBRARY' }
        if ($manifest.Length -gt 128KB) { Fail 'Invalid library manifest size.' }
        $reader = [IO.StreamReader]::new($manifest.Open(),$utf8,$true)
        try { $m = $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Close() }
        if ($m.format -ne 'LLARS Personal Library' -or [int]$m.schema -ne 1) { Fail 'Unsupported library package format.' }
        $entries = @($m.entries)
        if ($entries.Count -lt 1 -or $entries.Count -gt $MaxScripts) { Fail 'Invalid number of scripts in library.' }
        if ($zip.Entries.Count -ne $entries.Count + 1) { Fail 'Unexpected entries in library ZIP.' }
        $seen = @{}
        $total = 0L
        foreach ($entry in $zip.Entries) {
            $name = $entry.FullName
            if ($name -notmatch '^(LLARS-Library\.json|Packages/[0-9]{4}\.llars-script\.zip)$') { Fail 'Unexpected filename in library ZIP.' }
            $key = $name.ToLowerInvariant()
            if ($seen.ContainsKey($key)) { Fail 'Duplicate filenames in library ZIP.' }
            $seen[$key] = $true
            if ($name.EndsWith('/') -or (($entry.ExternalAttributes -shr 16) -band 0xF000) -eq 0xA000) { Fail 'Library ZIP has a link or directory entry.' }
        }
        $names = @{}
        for ($i=1; $i -le $entries.Count; $i++) {
            $e = $entries[$i-1]
            $file = ('Packages/{0:0000}.llars-script.zip' -f $i)
            if ([string]$e.file -cne $file) { Fail 'Invalid library entry order or name.' }
            $item = $zip.GetEntry($file)
            if (!$item -or $item.Length -lt 1 -or $item.Length -gt $MaxNested -or [long]$e.size -ne [long]$item.Length) { Fail 'Invalid nested package size.' }
            if ([string]$e.sha256 -notmatch '^[0-9a-fA-F]{64}$') { Fail 'Invalid nested package hash.' }
            $total += [long]$item.Length
            if ($total -gt $MaxPayload) { Fail 'Library exceeds the maximum 160 MB payload.' }
            $stream = $item.Open()
            try { $hash = Hash-Stream $stream } finally { $stream.Close() }
            if ($hash -cne ([string]$e.sha256).ToLowerInvariant()) { Fail 'Library content hash mismatch.' }
            $name = [string]$e.name
            if ([string]::IsNullOrWhiteSpace($name) -or $name.Length -gt 80 -or $name -match '[\r\n\[\]]') { Fail 'Invalid script name in library.' }
            if ($names.ContainsKey($name.ToLowerInvariant())) { Fail 'Library contains duplicate script names.' }
            $names[$name.ToLowerInvariant()] = $true
        }
        return $m
    } finally { $zip.Dispose() }
}
function Write-Result([string]$status,[string]$message,$data) {
    if (!$Result) { return }
    $text = New-Object 'System.Collections.Generic.List[string]'
    $text.Add('[Result]')
    $text.Add('Status=' + $status)
    $text.Add('Message=' + (($message -replace '[\r\n=\[\]]',' ').Substring(0,[Math]::Min(400,$message.Length))))
    if ($data) {
        $text.Add('[Library]')
        $entries = @($data.entries)
        $text.Add('Count=' + $entries.Count)
        for ($i=0; $i -lt $entries.Count; $i++) {
            $text.Add(('Name{0}={1}' -f ($i+1),$entries[$i].name))
        }
    }
    [IO.File]::WriteAllText($Result,($text -join "`r`n"),[Text.Encoding]::Unicode)
}
try {
    $data = $null
    if ($Action -eq 'Create') {
        if (![IO.Directory]::Exists($Source)) { Fail 'Script packages staging folder is missing.' }
        if ([IO.File]::Exists($Archive)) { Fail 'Destination ZIP already exists.' }
        $folder = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Archive))
        if (![IO.Directory]::Exists($folder)) { Fail 'Destination directory is missing.' }
        $files = @(Get-ChildItem -LiteralPath $Source -Force)
        if ($files.Count -lt 1 -or $files.Count -gt $MaxScripts) { Fail 'Choose between 1 and 50 scripts to share.' }
        $items = @()
        $names = @{}
        $bytes = 0L
        for ($i=1; $i -le $files.Count; $i++) {
            $file = Join-Path $Source ('{0:0000}.llars-script.zip' -f $i)
            if (!(Test-Path -LiteralPath $file -PathType Leaf)) { Fail 'The selected script files are incomplete.' }
            $details = Get-Item -LiteralPath $file
            if (($details.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { Fail 'Linked script files are not permitted.' }
            $name = Script-Info $file
            if ($names.ContainsKey($name.ToLowerInvariant())) { Fail 'Duplicate script names are not allowed.' }
            $names[$name.ToLowerInvariant()] = $true
            $bytes += [long]$details.Length
            if ($bytes -gt $MaxPayload) { Fail 'The library exceeds 160 MB. Export fewer scripts.' }
            $stream = [IO.File]::OpenRead($file)
            try { $sha = Hash-Stream $stream } finally { $stream.Close() }
            $items += [pscustomobject][ordered]@{file=('Packages/{0:0000}.llars-script.zip' -f $i);name=$name;size=[long]$details.Length;sha256=$sha}
        }
        $m = [pscustomobject][ordered]@{format='LLARS Personal Library';schema=1;entries=$items}
        $temporary = $Archive + '.llars-creating'
        if ([IO.File]::Exists($temporary)) { Fail 'Temporary export file already exists.' }
        try {
            $zip = [IO.Compression.ZipFile]::Open($temporary,[IO.Compression.ZipArchiveMode]::Create)
            try {
                for ($index=1; $index -le $items.Count; $index++) {
                    $item = $items[$index-1]
                    $src = Join-Path $Source ('{0:0000}.llars-script.zip' -f $index)
                    $entry = $zip.CreateEntry([string]$item.file,[IO.Compression.CompressionLevel]::NoCompression)
                    $inStream = [IO.File]::OpenRead($src)
                    $out = $entry.Open()
                    try { $inStream.CopyTo($out) } finally { $out.Close(); $inStream.Close() }
                }
                $entry = $zip.CreateEntry('LLARS-Library.json',[IO.Compression.CompressionLevel]::Optimal)
                $out = $entry.Open()
                $manifestBytes = $utf8.GetBytes((ConvertTo-Json -InputObject $m -Depth 6))
                try { $out.Write($manifestBytes,0,$manifestBytes.Length) } finally { $out.Close() }
            } finally { $zip.Dispose() }
            $data = Read-Library $temporary
            [IO.File]::Move($temporary,$Archive)
        } finally { if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) } }
    } else {
        $data = Read-Library $Archive
        if ($Action -eq 'Extract') {
            if ([IO.Directory]::Exists($Destination) -or [IO.File]::Exists($Destination)) { Fail 'Import staging folder already exists.' }
            $parent = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Destination))
            if (![IO.Directory]::Exists($parent)) { Fail 'Temporary import directory is missing.' }
            if ((Get-Item -LiteralPath $parent).Attributes -band [IO.FileAttributes]::ReparsePoint) { Fail 'Unsafe import staging path.' }
            [IO.Directory]::CreateDirectory($Destination) | Out-Null
            try {
                $zip = [IO.Compression.ZipFile]::OpenRead($Archive)
                try {
                    $idx = 0
                    foreach ($decl in @($data.entries)) {
                        $idx++
                        $name = ('Packages/{0:0000}.llars-script.zip' -f $idx)
                        $entry = $zip.GetEntry($name)
                        $target = Join-Path $Destination ('{0:0000}.llars-script.zip' -f $idx)
                        $inputStream = $entry.Open()
                        $outputStream = [IO.File]::Open($target,[IO.FileMode]::CreateNew)
                        try { $inputStream.CopyTo($outputStream) } finally { $outputStream.Close(); $inputStream.Close() }
                        $hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
                        if ($hash -cne ([string]$decl.sha256).ToLowerInvariant()) { Fail 'Extracted library entry failed SHA-256 verification.' }
                    }
                } finally { $zip.Dispose() }
            } catch { [IO.Directory]::Delete($Destination,$true); throw }
        }
    }
    Write-Result 'OK' 'Library bundle validated successfully.' $data
    exit 0
} catch {
    Write-Result 'ERROR' $_.Exception.Message $null
    exit 1
}
