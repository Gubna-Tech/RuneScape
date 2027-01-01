[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$Root,
    [Parameter(Mandatory=$true)][string]$Destination,
    [Parameter(Mandatory=$true)][string]$Receipt,
    [Parameter(Mandatory=$true)][string]$Version,
    [Parameter(Mandatory=$true)][int]$LauncherPID,
    [Parameter(Mandatory=$true)][string]$AhkPath
)
$ErrorActionPreference='Stop'
try {
    if ($Receipt -cnotmatch '^[0-9a-f]{32}$' -or $Version -cnotmatch '^\d{1,5}\.\d{1,5}\.\d{1,5}$' -or $LauncherPID -le 0) { throw 'Invalid prepared version.' }
    $parent=Get-Process -Id $LauncherPID -ErrorAction SilentlyContinue
    if ($parent) {
        if ($parent.Path -ine $AhkPath) { throw 'The Launcher process changed.' }
        if (!$parent.WaitForExit(30000)) { throw 'The current Launcher did not close. Close it and open the prepared folder manually.' }
    }
    if ($AhkPath -notmatch '^[A-Za-z]:\\' -or !(Test-Path -LiteralPath $AhkPath -PathType Leaf) -or $AhkPath -match '["\r\n]') { throw 'The AutoHotkey interpreter is unavailable.' }
    $job=[Guid]::NewGuid().ToString('N')
    $worker=Join-Path $Root 'Core\LLARS_ReleaseRecovery.ps1'
    $ps=Join-Path $PSHOME 'powershell.exe'
    & $ps -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $worker -Action VerifyInstalled -Root $Root -Job $job -LauncherPID $PID -Selection $Receipt -Destination $Destination -ExpectedVersion $Version
    if ($LASTEXITCODE -ne 0) { throw 'The prepared installation could not be verified. Reopen the old Launcher or prepare a fresh copy.' }
    $launcher=Join-Path $Destination 'LLARS Launcher.ahk'
    if ($launcher -match '["\r\n]') { throw 'Invalid Launcher path.' }
    Start-Process -FilePath $AhkPath -ArgumentList ('"'+$launcher+'"') -WorkingDirectory $Destination
} catch {
    Add-Type -AssemblyName System.Windows.Forms
    [void][Windows.Forms.MessageBox]::Show($_.Exception.Message+"`r`n`r`nYour previous installation remains available.",'LLARS - Open prepared version','OK','Warning')
    exit 1
}
