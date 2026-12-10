# LLARS public GitHub importer: download-only staging. Never runs imported code.
# This helper accepts public github.com repository/blob/tree URLs only; no tokens.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Stage')][string]$Action,
    [Parameter(Mandatory=$true)][string]$Url,
    [Parameter(Mandatory=$true)][string]$Result
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$MaxArchive = 25MB
$MaxBytes = 32MB
$MaxItems = 280
$MaxScripts = 75
$stage = ''
function Fail([string]$message) { throw $message }
function Write-Response([string]$status, [string]$message, [hashtable]$fields) {
    $lines = New-Object 'System.Collections.Generic.List[string]'
    $lines.Add('[Result]')
    $lines.Add('Status=' + $status)
    $lines.Add('Message=' + ($message -replace '[\r\n=]',' '))
    foreach ($key in ($fields.Keys | Sort-Object)) {
        $value = [string]$fields[$key]
        if ($value -match '[\r\n]') { Fail 'Unexpected control character in response.' }
        $lines.Add($key + '=' + $value)
    }
    [IO.File]::WriteAllText($Result, (($lines -join "`r`n") + "`r`n"), [Text.Encoding]::Unicode)
}
function Ensure-SafePart([string]$part) {
    if (!$part -or $part -in @('.','..') -or $part.Length -gt 100 -or $part -match '[\x00-\x1f\\/:*?"<>|]' -or $part -match '[. ]$' -or $part -match '^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(\..*)?$') {
        Fail 'Repository contains a name that is not safe for Windows paths.'
    }
}
function GitHub-Get($client, [string]$url) {
    $response = $client.GetAsync($url, [Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()
    try {
        if (!$response.IsSuccessStatusCode) { Fail ('GitHub request failed (HTTP ' + [int]$response.StatusCode + '). Check the public link or API rate limit.') }
        $stream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
        $reader = New-Object IO.StreamReader($stream, [Text.Encoding]::UTF8)
        try { return ($reader.ReadToEnd() | ConvertFrom-Json) } finally { $reader.Dispose() }
    } finally { $response.Dispose() }
}
$http = $null
$archive = $null
try {
    if ($Url.Length -gt 700 -or $Url -notmatch '^https://') { Fail 'Use an HTTPS github.com repository, blob, or tree URL.' }
    $uri = [Uri]::new($Url)
    if ($uri.Host -cne 'github.com' -or $uri.Port -ne 443 -or $uri.UserInfo -or $uri.Query -or $uri.Fragment -or $Url -match '%') {
        Fail 'Only direct public github.com URLs without query strings or encoded characters are supported.'
    }
    $parts = $uri.AbsolutePath.Trim('/').Split('/')
    if ($parts.Count -lt 2 -or $parts.Count -eq 3) { Fail 'Paste a GitHub repository or a direct blob/tree link.' }
    $owner = $parts[0]; $repo = $parts[1]
    if ($repo.EndsWith('.git')) { $repo = $repo.Substring(0,$repo.Length-4) }
    foreach ($slug in @($owner,$repo)) {
        if ($slug -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_.-]{0,99}$' -or $slug -in @('.','..')) { Fail 'Invalid GitHub owner or repository name.' }
    }
    $ref = ''
    $preferred = ''
    $scope = ''
    if ($parts.Count -gt 2) {
        if ($parts.Count -lt 5 -or $parts[2] -notin @('blob','tree')) { Fail 'Only GitHub repository, blob, and tree links are supported.' }
        $ref = $parts[3]
        if ($ref -notmatch '^[A-Za-z0-9_][A-Za-z0-9_.-]{0,99}$') { Fail 'Unsupported branch name. Use the repository root link for branch names containing slashes.' }
        $sub = ($parts[4..($parts.Count-1)] -join '/')
        foreach ($p in $parts[4..($parts.Count-1)]) { Ensure-SafePart $p }
        if ($parts[2] -eq 'blob') {
            if ($sub -notmatch '(?i)\.ahk$') { Fail 'A GitHub file link must point to an .ahk script.' }
            $preferred = $sub
        } else { $scope = $sub.TrimEnd('/') + '/' }
    }
    Add-Type -AssemblyName System.Net.Http
    Add-Type -AssemblyName System.IO.Compression
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $handler = [Net.Http.HttpClientHandler]::new()
    $handler.AllowAutoRedirect = $false
    $http = [Net.Http.HttpClient]::new($handler)
    $http.Timeout = [TimeSpan]::FromSeconds(45)
    $http.DefaultRequestHeaders.UserAgent.ParseAdd('LLARS-ScriptImport/2')
    $http.DefaultRequestHeaders.Accept.ParseAdd('application/vnd.github+json')
    $base = 'https://api.github.com/repos/' + $owner + '/' + $repo
    $details = GitHub-Get $http $base
    if ($details.private -eq $true) { Fail 'Private GitHub repositories require authentication and are not supported.' }
    if (!$ref) { $ref = [string]$details.default_branch }
    if (!$ref -or $ref -notmatch '^[A-Za-z0-9_][A-Za-z0-9_./-]{0,199}$' -or $ref.Contains('..')) { Fail 'Repository default branch is unsupported.' }
    $commit = GitHub-Get $http ($base + '/commits/' + [Uri]::EscapeDataString($ref))
    $sha = [string]$commit.sha
    if ($sha -notmatch '^[a-fA-F0-9]{40}$') { Fail 'GitHub did not return a valid commit SHA.' }
    $download = 'https://codeload.github.com/' + $owner + '/' + $repo + '/zip/' + $sha
    $response = $http.GetAsync($download, [Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()
    try {
        if (!$response.IsSuccessStatusCode) { Fail ('GitHub archive download failed (HTTP ' + [int]$response.StatusCode + ').') }
        if ($response.Content.Headers.ContentLength -gt $MaxArchive) { Fail 'Repository archive exceeds the 25 MB download limit.' }
        $source = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
        $memory = [IO.MemoryStream]::new()
        $buffer = New-Object byte[] 65536
        try {
            while (($read = $source.Read($buffer,0,$buffer.Length)) -gt 0) {
                if ($memory.Length + $read -gt $MaxArchive) { Fail 'Repository archive exceeds the 25 MB download limit.' }
                $memory.Write($buffer,0,$read)
            }
        } finally { $source.Dispose() }
        $memory.Position = 0
        $archive = [IO.Compression.ZipArchive]::new($memory, [IO.Compression.ZipArchiveMode]::Read, $false)
    } finally { $response.Dispose() }
    $entries = New-Object 'System.Collections.Generic.List[object]'
    $scripts = New-Object 'System.Collections.Generic.List[string]'
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $top = ''
    $total = 0L
    foreach ($item in $archive.Entries) {
        $full = $item.FullName
        if ($full.Contains('\') -or $full.StartsWith('/') -or $full.Contains('//') -or $full.Contains(':')) { Fail 'Repository ZIP contains an unsafe path.' }
        $segments = $full.TrimEnd('/').Split('/')
        foreach ($segment in $segments) { Ensure-SafePart $segment }
        if ($segments.Count -lt 2) { continue }
        if (!$top) { $top = $segments[0] }
        if ($segments[0] -cne $top) { Fail 'Repository ZIP has inconsistent root paths.' }
        if (!$seen.Add($full)) { Fail 'Repository ZIP has duplicate case-insensitive paths.' }
        if ($seen.Count -gt $MaxItems) { Fail 'Repository contains too many files and folders (280 maximum).' }
        $mode = (($item.ExternalAttributes -shr 16) -band 0xF000)
        if ($mode -eq 0xA000 -or ($mode -ne 0 -and $mode -ne 0x8000 -and $mode -ne 0x4000)) { Fail 'Repository contains a symbolic link or unsupported ZIP entry.' }
        if ($full.EndsWith('/')) { continue }
        $total += [long]$item.Length
        if ($item.Length -gt $MaxBytes -or $total -gt $MaxBytes) { Fail 'Repository exceeds the 32 MB extracted-size limit.' }
        $relative = $segments[1..($segments.Count-1)] -join '/'
        if ($relative -match '(?i)\.ahk$' -and (!$scope -or $relative.StartsWith($scope,[StringComparison]::OrdinalIgnoreCase))) {
            if ($scripts.Count -ge $MaxScripts) { Fail 'Repository contains more than 75 AutoHotkey scripts.' }
            $scripts.Add($relative.Replace('/','\'))
        }
        $entries.Add(@($item,$relative))
    }
    if ($scripts.Count -eq 0) { Fail 'No .ahk scripts were found at that GitHub link.' }
    if ($preferred -and !($scripts -contains $preferred.Replace('/','\'))) { Fail 'The linked .ahk file was not present at the resolved commit.' }
    $name = ('github-' + $owner + '-' + $repo + '-' + $sha.Substring(0,8))
    if ($name.Length -gt 80) { $name = $name.Substring(0,80) }
    Ensure-SafePart $name
    $stage = Join-Path ([IO.Path]::GetTempPath()) ('LLARS_GitHub_Stage_' + [Guid]::NewGuid().ToString('N'))
    $folder = Join-Path $stage $name
    [IO.Directory]::CreateDirectory($folder) | Out-Null
    $written = 0L
    foreach ($pair in $entries) {
        $item = $pair[0]
        $rel = [string]$pair[1]
        $path = Join-Path $folder ($rel.Replace('/','\'))
        $parent = [IO.Path]::GetDirectoryName($path)
        [IO.Directory]::CreateDirectory($parent) | Out-Null
        $inputStream = $item.Open()
        $outputStream = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
        try {
            $buf = New-Object byte[] 65536
            $local = 0L
            while (($n = $inputStream.Read($buf,0,$buf.Length)) -gt 0) {
                $written += $n; $local += $n
                if ($written -gt $MaxBytes -or $local -gt $item.Length) { Fail 'Repository extraction exceeded verified ZIP sizes.' }
                $outputStream.Write($buf,0,$n)
            }
            if ($local -ne $item.Length) { Fail 'Repository ZIP entry length did not match.' }
        } finally { $outputStream.Dispose(); $inputStream.Dispose() }
    }
    $resultFields = @{
        Stage=$stage; Folder=$folder; Owner=$owner; Repo=$repo; Ref=$ref; SHA=$sha
        SourceUrl=('https://github.com/' + $owner + '/' + $repo + '/tree/' + $sha)
        Count=$scripts.Count; Files=$entries.Count; Bytes=$written
        Preferred=$preferred.Replace('/','\')
    }
    for ($i=0;$i -lt $scripts.Count;$i++) { $resultFields['Script' + ($i+1)] = $scripts[$i] }
    Write-Response 'OK' 'GitHub repository staged without executing code.' $resultFields
    $stage = ''  # Owner GUI now manages this temporary directory until import or cancel.
} catch {
    $message = [string]$_.Exception.Message
    try { Write-Response 'ERROR' $message @{} } catch {}
    Write-Error $message
    exit 1
} finally {
    if ($archive) { $archive.Dispose() }
    if ($http) { $http.Dispose() }
    if ($stage -and [IO.Directory]::Exists($stage)) {
        Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
    }
}
