[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Inspect','Backup','Stage','Install','VerifyBackup','RestoreCopy','DownloadStage','VerifyInstalled')][string]$Action,
    [Parameter(Mandatory=$true)][string]$Root,
    [Parameter(Mandatory=$true)][string]$Job,
    [Parameter(Mandatory=$true)][int]$LauncherPID,
    [string]$Archive = '',
    [string]$Selection = '',
    [string]$Destination = '',
    [string]$ExpectedVersion = ''
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$jobDir = ''
$jobReady = $false
$pending = ''
$committed = $false
$mutex = $null
$locked = $false
$personalMutex = $null
$personalLocked = $false
$utf8 = [Text.UTF8Encoding]::new($false)
$maxFiles = 40000
$maxBytes = 8GB

function Full([string]$path) {
    $p = [IO.Path]::GetFullPath($path)
    if ($p.Length -gt [IO.Path]::GetPathRoot($p).Length) { $p = $p.TrimEnd('\') }
    return $p
}
function Under([string]$child,[string]$parent) {
    return (Full $child).StartsWith((Full $parent).TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)
}
function Plain([string]$path) {
    $p = Full $path
    if ($p -notmatch '^[A-Za-z]:\\') { throw 'Choose a local Windows drive, not a network or device path.' }
    while ($p) {
        if (Test-Path -LiteralPath $p) {
            if ((Get-Item -LiteralPath $p -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw ('A linked or redirected folder is not supported: '+$p) }
        }
        $parent = [IO.Path]::GetDirectoryName($p)
        if (!$parent -or $parent -eq $p) { break }
        $p = $parent
    }
}
function Relative([string]$name) {
    if (!$name -or $name.Length -gt 512 -or $name.StartsWith('/') -or $name.Contains('\')) { throw 'Unsafe relative file path.' }
    foreach ($part in $name.Split('/')) {
        if (!$part -or $part -in @('.','..') -or $part -match '[\x00-\x1f<>:"|?*]' -or $part -match '[. ]$' -or $part -match '^(?i:CON|PRN|AUX|NUL|COM[1-9¹²³]|LPT[1-9¹²³]|CONIN\$|CONOUT\$)[ ]*(\.|$)') {
            throw ('Unsafe Windows filename: '+$name)
        }
    }
    return $name.Replace('/','\')
}
function New-Directory([string]$p) {
    Plain $p
    if (Test-Path -LiteralPath $p) { throw ('Destination already exists: '+$p) }
    [void][IO.Directory]::CreateDirectory($p)
}
function Space([string]$path,[long]$bytes) {
    $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot((Full $path)))
    if ($drive.AvailableFreeSpace -lt ($bytes+64MB)) { throw 'Not enough free disk space. Free some space or choose another drive.' }
}
function Atomic-Text([string]$path,[string]$value,[Text.Encoding]$encoding) {
    $temp = $path+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
    try {
        [IO.File]::WriteAllText($temp,$value,$encoding)
        if ([IO.File]::Exists($path)) { [IO.File]::Replace($temp,$path,[NullString]::Value) }
        else { [IO.File]::Move($temp,$path) }
    } finally { if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) } }
}
function Progress([string]$message) {
    try { Atomic-Text (Join-Path $jobDir 'Progress.txt') $message ([Text.Encoding]::Unicode) } catch {}
}
function Summary([string]$path,[hashtable]$fields) {
    $lines = @('[Result]')
    foreach ($k in ($fields.Keys | Sort-Object)) {
        $v = ([string]$fields[$k]) -replace '[\r\n]',' '
        $lines += $k+'='+$v
    }
    Atomic-Text $path (($lines -join "`r`n")+"`r`n") ([Text.Encoding]::Unicode)
}
function Hash([string]$path) { return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }
function Tree([string]$base,[string[]]$exclude = @()) {
    Plain $base
    if (!(Test-Path -LiteralPath $base -PathType Container)) { throw ('Folder is missing: '+$base) }
    $stack = New-Object 'System.Collections.Generic.Stack[string]'
    $stack.Push($base)
    $rows = New-Object 'System.Collections.Generic.List[object]'
    $total = 0L; $items = 0
    while ($stack.Count) {
        $folder = $stack.Pop()
        foreach ($item in (Get-ChildItem -LiteralPath $folder -Force -ErrorAction Stop)) {
            $rel = $item.FullName.Substring($base.TrimEnd('\').Length+1).Replace('\','/')
            if ($rel -in $exclude) { continue }
            if ((++$items) -gt 60000) { throw 'Too many files and directories for a recovery copy.' }
            [void](Relative $rel)
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw ('A linked file or folder cannot be backed up safely: '+$rel) }
            if ($item.PSIsContainer) { $stack.Push($item.FullName); continue }
            $total += [long]$item.Length
            if ($rows.Count -ge $maxFiles -or $total -gt $maxBytes) { throw 'The selected installation or saved data exceeds the recovery size limit (40,000 files or 8 GiB).' }
            $rows.Add([pscustomobject]@{Path=$rel;Size=[long]$item.Length})
        }
    }
    return @{Rows=@($rows.ToArray() | Sort-Object Path);Bytes=$total}
}
function Inventory([string]$base,$tree) {
    foreach ($r in $tree.Rows) {
        $path = Join-Path $base (Relative $r.Path)
        Plain $path
        $file = Get-Item -LiteralPath $path -Force
        if ($file.PSIsContainer -or $file.Length -ne $r.Size) { throw ('A file changed while being read: '+$r.Path) }
        [pscustomobject]@{Path=$r.Path;Size=$r.Size;Hash=(Hash $path)}
    }
}
function Fingerprint($rows) {
    $builder = New-Object Text.StringBuilder
    foreach ($r in $rows) {
        [void]$builder.Append($r.Path+"`t"+$r.Size+"`t"+$r.Hash+"`n")
    }
    return $builder.ToString()
}
function Copy-Tree([string]$source,[string]$target,$inventory) {
    New-Directory $target
    $done = 0
    foreach ($r in $inventory) {
        $from = Join-Path $source (Relative $r.Path)
        $to = Join-Path $target (Relative $r.Path)
        Plain $from
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
        [IO.File]::Copy($from,$to,$false)
        if ((Get-Item -LiteralPath $to).Length -ne $r.Size -or (Hash $to) -cne $r.Hash) { throw ('Copy did not match the source: '+$r.Path) }
        $done++
        if ($done % 100 -eq 0) { Progress ('Copying and checking files: '+$done+' of '+@($inventory).Count) }
    }
}
function Verify-Copy([string]$base,$expected) {
    $actual = @(Inventory $base (Tree $base))
    if ((Fingerprint $actual) -cne (Fingerprint $expected)) { throw 'The saved copy does not match its recorded inventory.' }
    return $actual.Count
}
function Version([string]$base) {
    $file = Join-Path $base 'VERSION'
    Plain $file
    if (!(Test-Path -LiteralPath $file -PathType Leaf) -or (Get-Item -LiteralPath $file).Length -gt 80) { throw 'VERSION is missing or invalid.' }
    $v = [IO.File]::ReadAllText($file).Trim()
    if ($v -notmatch '^\d{1,5}\.\d{1,5}\.\d{1,5}$') { throw 'Only numbered stable LLARS releases are supported by this installer.' }
    return $v
}
function Verify-Release([string]$base) {
    $v = Version $base
    foreach ($dir in @('Core','Assets','Documentation','Scripts','Scripts - Menu Entry Swapper','Templates','Vendor','Backup')) {
        if (!(Test-Path -LiteralPath (Join-Path $base $dir) -PathType Container)) { throw ('Required folder is missing: '+$dir) }
    }
    $mf = Join-Path $base 'Core\LLARS_RequiredFiles.manifest'
    if (!(Test-Path -LiteralPath $mf -PathType Leaf) -or (Get-Item -LiteralPath $mf).Length -gt 2MB) { throw 'Required-file manifest is missing or invalid.' }
    $required = @{}; $hashes = @{}
    foreach ($line in [IO.File]::ReadAllLines($mf)) {
        if (!$line.Trim() -or $line.StartsWith('#')) { continue }
        $f = $line.Split("`t")
        if ($f.Count -lt 2) { throw 'Malformed required-file manifest.' }
        $path = Join-Path $base (Relative $f[1])
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw ('Required file is missing: '+$f[1]) }
        if ($f[0] -ceq 'required' -and $f.Count -eq 2 -and !$required.ContainsKey($f[1])) { $required[$f[1]] = $true }
        elseif ($f[0] -ceq 'sha256' -and $f.Count -eq 3 -and $f[2] -match '^[0-9a-fA-F]{64}$' -and !$hashes.ContainsKey($f[1])) {
            if ((Hash $path) -ine $f[2]) { throw ('Release checksum does not match: '+$f[1]) }
            $hashes[$f[1]] = $true
        } else { throw 'Unexpected or duplicate required-file entry.' }
    }
    foreach ($needed in @('VERSION','LLARS Launcher.ahk','Core/LLARS.ahk','Core/LLARS_Core.ahk','Core/LLARS_Update.ahk','Core/LLARS_Config.ahk','Core/LLARS_HelpArticles.dat')) {
        if (!$required.ContainsKey($needed)) { throw ('Release manifest is incomplete: '+$needed) }
    }
    foreach ($needed in @('Vendor/AutoHotInterception/Lib/AutoHotInterception.dll','Vendor/AutoHotInterception/Lib/x64/interception.dll','Vendor/AutoHotInterception/Lib/x86/interception.dll','Vendor/AutoHotInterception/install-interception.exe')) {
        if (!$hashes.ContainsKey($needed)) { throw ('Release vendor checksum is missing: '+$needed) }
    }
    return $v
}
function Quiet-LLARS {
    foreach ($proc in (Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%.exe'" -OperationTimeoutSec 8 -ErrorAction Stop)) {
        if ($proc.ProcessId -eq $LauncherPID) { continue }
        $cmd = [string]$proc.CommandLine
        if (!$cmd -or $cmd -match '(?i)\\LLARS Launcher\.ahk|\\Scripts(?: - Menu Entry Swapper)?\\.*\.ahk' -or $cmd.IndexOf($Root,[StringComparison]::OrdinalIgnoreCase) -ge 0) {
            throw 'Close other LLARS scripts and Launchers before backing up or installing. Nothing was stopped automatically.'
        }
    }
}
function Snapshot {
    Quiet-LLARS
    Progress 'Checking the files to protect...'
    $installTree = Tree $Root
    $dataTree = Tree $local @('Update Recovery','Cache')
    if ($installTree.Rows.Count+$dataTree.Rows.Count -gt $maxFiles -or $installTree.Bytes+$dataTree.Bytes -gt $maxBytes) { throw 'Combined recovery copy exceeds 40,000 files or 8 GiB. Use an external backup for larger installations.' }
    Space $store ($installTree.Bytes+$dataTree.Bytes)
    $installRows = @(Inventory $Root $installTree)
    $dataRows = @(Inventory $local $dataTree)
    $script:pending = Join-Path $backups ('.pending-'+$Job)
    New-Directory $pending
    Progress 'Copying your current installation and Local AppData...'
    Copy-Tree $Root (Join-Path $pending 'Installation') $installRows
    Copy-Tree $local (Join-Path $pending 'Local AppData') $dataRows
    Progress 'Checking the saved files against the originals...'
    if ((Fingerprint @(Inventory $Root (Tree $Root))) -cne (Fingerprint $installRows) -or
        (Fingerprint @(Inventory $local (Tree $local @('Update Recovery','Cache')))) -cne (Fingerprint $dataRows)) {
        throw 'Your files changed during the backup. Close other tools and try again.'
    }
    $data = @{Schema=1;Installation=@($installRows);Local=@($dataRows)}
    Atomic-Text (Join-Path $pending 'Inventory.json') (ConvertTo-Json -InputObject $data -Depth 5) $utf8
    $fields = @{Status='OK';Version=$current;Created=[DateTime]::Now.ToString('yyyy-MM-dd HH:mm:ss');Files=$installRows.Count+$dataRows.Count;Bytes=$installTree.Bytes+$dataTree.Bytes;Original=$Root;ID=$Job}
    Summary (Join-Path $pending 'Summary.ini') $fields
    $check = Read-Inventory $pending
    [void](Verify-Copy (Join-Path $pending 'Installation') @($check.Installation))
    [void](Verify-Copy (Join-Path $pending 'Local AppData') @($check.Local))
    $final = Join-Path $backups $Job
    [IO.Directory]::Move($pending,$final)
    $script:pending = ''
    return $final
}
function Read-Inventory([string]$folder) {
    Plain $folder
    $path = Join-Path $folder 'Inventory.json'
    Plain $path
    if (!(Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -gt 32MB) { throw 'The recorded file inventory is missing or invalid.' }
    return ([IO.File]::ReadAllText($path) | ConvertFrom-Json)
}
# Central-directory CRCs allow byte-level checking even on Windows PowerShell 5.1,
# where ZipArchiveEntry does not expose the CRC as a public property.
function Zip-Crcs([IO.Stream]$file) {
    $reader = [IO.BinaryReader]::new($file,[Text.Encoding]::UTF8,$true)
    try {
        if ($file.Length -lt 22 -or $reader.ReadUInt32() -ne 0x04034b50) { throw 'Choose a complete ZIP archive.' }
        $length = [Math]::Min($file.Length,65557)
        $file.Position = $file.Length-$length
        $tail = $reader.ReadBytes([int]$length)
        $e = $tail.Length-22
        while ($e -ge 0) {
            if ([BitConverter]::ToUInt32($tail,$e) -eq 0x06054b50 -and $e+22+[BitConverter]::ToUInt16($tail,$e+20) -eq $tail.Length) { break }
            $e--
        }
        if ($e -lt 0 -or [BitConverter]::ToUInt32($tail,$e+4) -ne 0) { throw 'Incomplete or multi-disk ZIP.' }
        $count = [BitConverter]::ToUInt16($tail,$e+10)
        $size = [BitConverter]::ToUInt32($tail,$e+12)
        $offset = [BitConverter]::ToUInt32($tail,$e+16)
        if (!$count -or $count -gt 20000 -or $count -ne [BitConverter]::ToUInt16($tail,$e+8) -or [long]$offset+$size -ne $file.Length-$length+$e) { throw 'Unsupported or incomplete ZIP directory.' }
        $file.Position = $offset
        $rows = New-Object 'System.Collections.Generic.List[object]'
        for ($i=0;$i -lt $count;$i++) {
            $h = $reader.ReadBytes(46)
            if ($h.Length -ne 46 -or [BitConverter]::ToUInt32($h,0) -ne 0x02014b50 -or ([BitConverter]::ToUInt16($h,8) -band 1) -or [BitConverter]::ToUInt16($h,34) -ne 0) { throw 'Unsupported ZIP entry.' }
            $rows.Add([pscustomobject]@{CRC=[BitConverter]::ToUInt32($h,16);Size=[BitConverter]::ToUInt32($h,24);Attributes=[BitConverter]::ToUInt32($h,38)})
            $file.Position += [BitConverter]::ToUInt16($h,28)+[BitConverter]::ToUInt16($h,30)+[BitConverter]::ToUInt16($h,32)
            if ($file.Position -gt [long]$offset+$size) { throw 'Damaged ZIP directory.' }
        }
        if ($file.Position -ne [long]$offset+$size) { throw 'Damaged ZIP directory.' }
        return $rows.ToArray()
    } finally { $reader.Dispose() }
}
function Expand-Release([string]$source,[string]$target) {
    Plain $source
    if (!(Test-Path -LiteralPath $source -PathType Leaf) -or (Get-Item -LiteralPath $source).Length -gt 512MB) { throw 'Choose a release ZIP smaller than 512 MiB.' }
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -TypeDefinition @'
using System;
using System.IO;
public static class LLARSZipCopy {
    private static readonly uint[] Table = Build();
    private static uint[] Build() {
        uint[] table = new uint[256];
        for (uint i=0;i<256;i++) {
            uint c=i;
            for(int j=0;j<8;j++) c=(c&1)!=0 ? 0xEDB88320U^(c>>1) : c>>1;
            table[i]=c;
        }
        return table;
    }
    public static void Copy(Stream input, Stream output, long expected, uint crc) {
        byte[] buffer=new byte[65536]; long total=0; uint actual=0xFFFFFFFFU; int n;
        while ((n=input.Read(buffer,0,buffer.Length))>0) {
            total+=n; if(total>expected) throw new InvalidDataException("ZIP entry exceeds declared size.");
            for(int i=0;i<n;i++) actual=Table[(actual^buffer[i])&255]^(actual>>8);
            output.Write(buffer,0,n);
        }
        if(total!=expected || (actual^0xFFFFFFFFU)!=crc) throw new InvalidDataException("ZIP entry is damaged (length or CRC mismatch).");
    }
}
'@
    $file = [IO.File]::Open($source,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
    try {
        $crcs = @(Zip-Crcs $file)
        $file.Position = 0
        $zip = [IO.Compression.ZipArchive]::new($file,[IO.Compression.ZipArchiveMode]::Read,$true)
        try {
            if ($zip.Entries.Count -ne $crcs.Count) { throw 'ZIP directory count mismatch.' }
            $map = @{}; $files = @{}; $dirs = @{}; $total = 0L; $versions = @()
            for ($i=0;$i -lt $zip.Entries.Count;$i++) {
                $entry = $zip.Entries[$i]; $c = $crcs[$i]; $name = $entry.FullName
                $dir = $name.EndsWith('/')
                $rel = if ($dir) { $name.Substring(0,$name.Length-1) } else { $name }
                [void](Relative $rel)
                $type = ($c.Attributes -shr 16) -band 0xf000
                if (($c.Attributes -band 0x400) -or $type -notin @(0,0x4000,0x8000) -or ($type -eq 0x4000 -and !$dir) -or ($type -eq 0x8000 -and $dir)) { throw 'ZIP contains a link or unsupported file type.' }
                if ($map.ContainsKey($rel)) { throw ('Duplicate or case-colliding ZIP entry: '+$rel) }
                $map[$rel] = $true
                $parts = $rel.Split('/')
                for ($j=1;$j -lt $parts.Count;$j++) {
                    $parent = ($parts[0..($j-1)] -join '/')
                    if ($files.ContainsKey($parent) -or ($dirs.ContainsKey($parent) -and $dirs[$parent] -cne $parent)) { throw 'ZIP has conflicting file and directory names.' }
                    $dirs[$parent]=$parent
                }
                if ($dir) {
                    if ($entry.Length -ne 0 -or $files.ContainsKey($rel) -or ($dirs.ContainsKey($rel) -and $dirs[$rel] -cne $rel)) { throw 'ZIP has conflicting directories.' }
                    $dirs[$rel]=$rel; continue
                }
                if ($dirs.ContainsKey($rel) -or $entry.Length -ne $c.Size -or $entry.Length -gt 128MB) { throw 'Invalid or oversized ZIP entry.' }
                $total += $entry.Length
                if ($total -gt 1GB) { throw 'Expanded release exceeds 1 GiB.' }
                $files[$rel] = $i
                if ($rel -cmatch '^(?:[^/]+/)?VERSION$') { $versions += $rel }
            }
            if ($versions.Count -ne 1) { throw 'ZIP must contain one complete LLARS release.' }
            $prefix = $versions[0].Substring(0,$versions[0].Length-7)
            if (!$files.ContainsKey($prefix+'LLARS Launcher.ahk') -or !$files.ContainsKey($prefix+'Core/LLARS_RequiredFiles.manifest')) { throw 'This archive is not a complete LLARS release.' }
            foreach ($name in $files.Keys) {
                if (!$name.StartsWith($prefix,[StringComparison]::Ordinal)) { throw 'ZIP contains files outside the release folder.' }
            }
            Space $store $total
            New-Directory $target
            foreach ($name in ($files.Keys | Sort-Object)) {
                $i = $files[$name]; $entry = $zip.Entries[$i]
                $out = Join-Path $target (Relative ($name.Substring($prefix.Length)))
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($out))
                $entryStream = $entry.Open()
                try {
                    $output = [IO.File]::Open($out,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
                    try { [LLARSZipCopy]::Copy($entryStream,$output,$entry.Length,$crcs[$i].CRC) }
                    finally { $output.Dispose() }
                } finally { $entryStream.Dispose() }
            }
        } finally { $zip.Dispose() }
    } finally { $file.Dispose() }
}

function Read-Receipt([string]$path) {
    Plain $path
    if (!(Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -gt 65536) { throw 'A completed installation receipt is missing.' }
    $values=@{}
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        if (!$line -or $line -eq '[Result]') { continue }
        $pair=$line.Split('=',2)
        if ($pair.Count -ne 2 -or $values.ContainsKey($pair[0])) { throw 'The installation receipt is malformed.' }
        $values[$pair[0]]=$pair[1]
    }
    return $values
}
function Download-Official([string]$tag,[string]$output) {
    if ($tag -cnotmatch '^v?\d{1,5}\.\d{1,5}\.\d{1,5}$') { throw 'Choose a checked stable version first.' }
    $uri=[Uri]('https://github.com/Gubna-Tech/RuneScape/archive/refs/tags/'+$tag+'.zip')
    $limit=512MB
    [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
    Space (Split-Path -Parent $output) $limit
    for ($i=0;$i -lt 5;$i++) {
        if ($uri.Scheme -cne 'https' -or $uri.Host -notin @('github.com','codeload.github.com') -or $uri.UserInfo -or !$uri.IsDefaultPort) { throw 'Unexpected download redirect.' }
        $request=[Net.HttpWebRequest]::Create($uri)
        $request.AllowAutoRedirect=$false; $request.Timeout=20000; $request.ReadWriteTimeout=20000
        $request.UserAgent='LLARS release recovery'
        $response=$request.GetResponse()
        try {
            if ([int]$response.StatusCode -in @(301,302,303,307,308)) {
                $uri=[Uri]::new($uri,$response.Headers['Location'])
                continue
            }
            if ([int]$response.StatusCode -ne 200 -or $response.ContentLength -gt $limit) { throw 'Official download is unavailable or too large.' }
            $stream=$response.GetResponseStream()
            $file=[IO.File]::Open($output,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
            try {
                $buf=New-Object byte[] 65536; $total=0L; $timer=[Diagnostics.Stopwatch]::StartNew()
                while (($n=$stream.Read($buf,0,$buf.Length)) -gt 0) {
                    $total+=$n
                    if ($total -gt $limit -or $timer.Elapsed.TotalMinutes -gt 10) { throw 'Download exceeded its size or time limit.' }
                    $file.Write($buf,0,$n)
                }
                if ($total -lt 1024 -or ($response.ContentLength -ge 0 -and $total -ne $response.ContentLength)) { throw 'The download was incomplete.' }
            } finally { $file.Dispose(); $stream.Dispose() }
            return
        } finally { $response.Dispose() }
    }
    throw 'Too many download redirects.'
}

try {
    if ($Job -notmatch '^[0-9a-f]{32}$' -or $LauncherPID -le 0) { throw 'Invalid recovery job.' }
    $Root = Full $Root; Plain $Root
    $current = Version $Root
    if (!(Test-Path -LiteralPath (Join-Path $Root 'LLARS Launcher.ahk') -PathType Leaf)) { throw 'Current LLARS installation is missing.' }
    $base = [Environment]::GetFolderPath('LocalApplicationData')
    # The existing LLARS storage contract honors LOCALAPPDATA when it is set.
    if ($env:LOCALAPPDATA) { $base = $env:LOCALAPPDATA }
    if (!$base) { throw 'Windows Local AppData is unavailable.' }
    $local = Full (Join-Path $base 'LLARS')
    $store = Join-Path $local 'Update Recovery'
    if ($Root -ieq $local -or (Under $Root $local) -or (Under $local $Root)) { throw 'Keep the installation separate from LLARS Local AppData.' }
    $backups = Join-Path $store 'Backups'; $stages = Join-Path $store 'Staged'
    foreach ($dir in @($store,$backups,$stages,(Join-Path $store 'Jobs'))) {
        Plain $dir; [void][IO.Directory]::CreateDirectory($dir)
    }
    $jobDir = Join-Path (Join-Path $store 'Jobs') $Job
    New-Directory $jobDir
    $jobReady = $true
    $mutex = [Threading.Mutex]::new($false,'Local\LLARS-ReleaseRecovery-v1')
    try { $locked = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $locked=$true }
    if (!$locked) { throw 'Another recovery operation is in progress. Wait for it to finish.' }
    $personalMutex = [Threading.Mutex]::new($false,'Local\LLARS-Personal-Library-v1')
    try { $personalLocked=$personalMutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $personalLocked=$true }
    if (!$personalLocked) { throw 'A personal library operation is in progress. Wait for it to finish before continuing with recovery.' }
    $fields = @{Status='OK';Version=$current;Action=$Action}
    Summary (Join-Path $jobDir 'Intent.ini') @{Action=$Action;Root=$Root;Version=$current;Destination=$Destination;Selection=$Selection;Started=[DateTime]::Now.ToString('yyyy-MM-dd HH:mm:ss')}
    if ($Action -eq 'Inspect') {
        Progress 'Counting files in the current installation and saved data...'
        $a = Tree $Root; $b = Tree $local @('Update Recovery','Cache')
        $fields.InstallFiles=$a.Rows.Count; $fields.LocalFiles=$b.Rows.Count; $fields.Bytes=$a.Bytes+$b.Bytes
        $fields.Configs=@($a.Rows | Where-Object {$_.Path -match '(?i)(^|/)Config\.ini$'}).Count
        $fields.Message='Backup includes the complete current installation and saved Local AppData, excluding the update store and cache.'
    } elseif ($Action -in @('Stage','DownloadStage')) {
        if ($Action -eq 'DownloadStage') {
            if ($ExpectedVersion -cnotmatch '^\d{1,5}\.\d{1,5}\.\d{1,5}$' -or $Archive.TrimStart('v') -cne $ExpectedVersion -or [version]$ExpectedVersion -le [version]$current) { throw 'The checked release is not a newer stable version.' }
            Progress 'Downloading the checked official repository ZIP. Your current files are not changed...'
            $tag=$Archive
            $Archive=Join-Path $jobDir 'Official.zip'
            try { Download-Official $tag $Archive }
            catch { if ([IO.File]::Exists($Archive)) { [IO.File]::Delete($Archive) }; throw }
        }
        Progress 'Checking archive paths and extracting to a private staging folder...'
        $pending = Join-Path $stages ('.pending-'+$Job)
        New-Directory $pending
        $release = Join-Path $pending 'Release'
        try { Expand-Release $Archive $release } finally { if ($Action -eq 'DownloadStage' -and [IO.File]::Exists($Archive)) { [IO.File]::Delete($Archive) } }
        Progress 'Checking version, required files and packaged vendor checksums...'
        $v = Verify-Release $release
        if ([version]$v -le [version]$current) { throw 'Choose a release newer than the running LLARS version.' }
        if ($ExpectedVersion -and $v -cne $ExpectedVersion) { throw 'ZIP version differs from the release you selected.' }
        $rows = @(Inventory $release (Tree $release))
        Atomic-Text (Join-Path $pending 'Inventory.json') (ConvertTo-Json -InputObject @{Schema=1;Release=@($rows)} -Depth 5) $utf8
        $fields.Version=$v; $fields.ID=$Job; $fields.Files=$rows.Count; $fields.Created=[DateTime]::Now.ToString('yyyy-MM-dd HH:mm:ss')
        $fields.Message='Release staged and structure checked. No files in your current installation were changed.'
        Summary (Join-Path $pending 'Summary.ini') $fields
        [IO.Directory]::Move($pending,(Join-Path $stages $Job)); $pending=''
    } elseif ($Action -eq 'VerifyInstalled') {
        Quiet-LLARS
        if ($Selection -notmatch '^[0-9a-f]{32}$') { throw 'Choose a completed install receipt.' }
        $receipt=Join-Path (Join-Path $store 'Jobs') $Selection
        $intent=Read-Receipt (Join-Path $receipt 'Intent.ini')
        $result=Read-Receipt (Join-Path $receipt 'Result.ini')
        if ($intent.Action -cne 'Install' -or $result.Action -cne 'Install' -or $result.Status -cne 'OK' -or $intent.Root -ine $Root -or $intent.Selection -notmatch '^[0-9a-f]{32}$') { throw 'The prepared installation does not belong to this LLARS folder.' }
        $dest=Full $result.Destination; Plain $dest
        $v=Version $dest
        if ($v -cne $result.Version -or $v -cne $ExpectedVersion -or [version]$v -le [version]$current -or $dest -ine $intent.Destination -or $dest -ine (Full $Destination) -or (Split-Path -Leaf $dest) -cne ('LLARS v'+$v) -or $dest -ieq $Root -or (Under $dest $Root) -or (Under $Root $dest) -or $dest -ieq $local -or (Under $dest $local) -or (Under $local $dest)) { throw 'The prepared version or destination changed.' }
        $data=Read-Inventory (Join-Path $stages $intent.Selection)
        if ($data.Schema -ne 1) { throw 'Unsupported staged inventory.' }
        Progress 'Verifying the prepared installation before opening it...'
        [void](Verify-Copy $dest @($data.Release))
        [void](Verify-Release $dest)
        $fields.Destination=$dest; $fields.Version=$v; $fields.Message='Prepared installation verified.'
    } elseif ($Action -eq 'VerifyBackup') {
        if ($Selection -notmatch '^[0-9a-f]{32}$') { throw 'Choose a completed recovery copy.' }
        $folder = Join-Path $backups $Selection
        $data = Read-Inventory $folder
        if ($data.Schema -ne 1) { throw 'Unsupported recovery inventory.' }
        Progress 'Checking every recorded backup file...'
        $fields.Files=(Verify-Copy (Join-Path $folder 'Installation') @($data.Installation))+(Verify-Copy (Join-Path $folder 'Local AppData') @($data.Local))
        $fields.Message='Backup matches its recorded file checksums. Open the backup folder to review it.'
    } elseif ($Action -eq 'RestoreCopy') {
        Quiet-LLARS
        if ($Selection -notmatch '^[0-9a-f]{32}$') { throw 'Choose a completed recovery copy.' }
        $folder = Join-Path $backups $Selection
        $source = Join-Path $folder 'Installation'
        $data = Read-Inventory $folder
        if ($data.Schema -ne 1) { throw 'Unsupported recovery inventory.' }
        Progress 'Checking the selected installation backup...'
        [void](Verify-Copy $source @($data.Installation))
        $v = Verify-Release $source
        $dest = Full $Destination; Plain $dest
        if ((Split-Path -Leaf $dest) -cne ('LLARS v'+$v+' Restored') -or (Test-Path -LiteralPath $dest) -or $dest -ieq $Root -or (Under $dest $Root) -or (Under $Root $dest) -or $dest -ieq $local -or (Under $dest $local) -or (Under $local $dest)) {
            throw 'Choose a new separate restoration folder outside LLARS and Local AppData.'
        }
        $parent = Split-Path -Parent $dest
        if (!(Test-Path -LiteralPath $parent -PathType Container)) { throw 'Choose an existing parent folder.' }
        Space $parent ((Tree $source).Bytes)
        $pending = Join-Path $parent ('.LLARS-restoring-'+$Job)
        Progress 'Restoring the verified previous installation to a separate folder...'
        Copy-Tree $source $pending @($data.Installation)
        [void](Verify-Copy $pending @($data.Installation))
        [void](Verify-Release $pending)
        Quiet-LLARS
        Summary (Join-Path $jobDir 'Commit.ini') @{Status='Prepared';Version=$v;Destination=$dest;Backup=$folder}
        [IO.Directory]::Move($pending,$dest); $pending=''; $committed=$true
        $fields.Version=$v; $fields.Destination=$dest
        $fields.Message='Previous installation restored into a separate folder. Shared Local AppData and all current files remain unchanged. Review compatibility before opening it.'
    } else {
        # Cooperate with the normal LLARS preference transaction lock.
        $pref = [Threading.Mutex]::new($false,'Local\LLARS-Preferences-v1')
        $havePref = $false
        try {
            try { $havePref=$pref.WaitOne(5000) } catch [Threading.AbandonedMutexException] { $havePref=$true }
            if (!$havePref) { throw 'Settings are busy. Close other LLARS windows and try again.' }
            if ($Action -eq 'Backup') {
                $fields.Backup=Snapshot
                $fields.Message='Verified recovery copy created. Your current files were not replaced.'
            } else {
                Quiet-LLARS
                if ($Selection -notmatch '^[0-9a-f]{32}$') { throw 'Choose a staged release first.' }
                $folder=Join-Path $stages $Selection; $release=Join-Path $folder 'Release'
                $data=Read-Inventory $folder
                if ($data.Schema -ne 1) { throw 'Unsupported staged inventory.' }
                Progress 'Rechecking staged files before creating the new installation...'
                [void](Verify-Copy $release @($data.Release))
                $v=Verify-Release $release
                if ($v -cne $ExpectedVersion -or [version]$v -le [version]$current) { throw 'The staged release no longer matches your selected newer version.' }
                $dest=Full $Destination; Plain $dest
                if ((Split-Path -Leaf $dest) -cne ('LLARS v'+$v) -or (Test-Path -LiteralPath $dest) -or $dest -ieq $Root -or (Under $dest $Root) -or (Under $Root $dest) -or $dest -ieq $local -or (Under $dest $local) -or (Under $local $dest)) {
                    throw 'Choose a new folder outside both the current installation and Local AppData. Existing folders cannot be replaced.'
                }
                $parent=Split-Path -Parent $dest
                if (!(Test-Path -LiteralPath $parent -PathType Container)) { throw 'Choose an existing parent folder.' }
                Space $parent ((Tree $release).Bytes)
                $fields.Backup=Snapshot
                Quiet-LLARS
                Progress 'Copying the verified release into a separate installation...'
                $pending=Join-Path $parent ('.LLARS-pending-'+$Job)
                Copy-Tree $release $pending @($data.Release)
                [void](Verify-Copy $pending @($data.Release))
                [void](Verify-Release $pending)
                Quiet-LLARS
                # Directory.Move fails rather than merging if the destination appeared meanwhile.
                Summary (Join-Path $jobDir 'Commit.ini') @{Status='Prepared';Version=$v;Destination=$dest;Backup=$fields.Backup}
                [IO.Directory]::Move($pending,$dest); $pending=''; $committed=$true
                $fields.Version=$v; $fields.Destination=$dest
                $fields.Message='New version is ready in its own folder. Close this Launcher before opening the new one.'
            }
        } finally { if ($havePref) { $pref.ReleaseMutex() }; $pref.Dispose() }
    }
    Summary (Join-Path $jobDir 'Result.ini') $fields
} catch {
    if ($jobReady -and (Test-Path -LiteralPath $jobDir -PathType Container)) {
        try {
            $message = $_.Exception.Message
            if ($committed) { $message = 'The new folder was created, but its final receipt could not be recorded. Review the destination and keep the old installation. '+$message }
            Summary (Join-Path $jobDir 'Result.ini') @{Status='ERROR';Message=$message;Action=$Action}
        } catch {}
    }
    exit 1
} finally {
    # Incomplete folders are never recognized as completed copies. Leave them
    # visible for manual inspection if interrupted; do not recursively delete.
    if ($personalLocked) { $personalMutex.ReleaseMutex() }
    if ($personalMutex) { $personalMutex.Dispose() }
    if ($locked) { $mutex.ReleaseMutex() }
    if ($mutex) { $mutex.Dispose() }
}
