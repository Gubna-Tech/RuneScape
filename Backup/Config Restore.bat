@echo off
setlocal EnableExtensions EnableDelayedExpansion

for %%I in ("%~dp0..") do set "llarsRoot=%%~fI"
set "backupRoot=%~dp0Config Backup"
set "source=%backupRoot%\Scripts"
set "destination=%llarsRoot%\Scripts"
set "sourceMES=%backupRoot%\Scripts - Menu Entry Swapper"
set "destinationMES=%llarsRoot%\Scripts - Menu Entry Swapper"
set "automatic=0"
set "failed=0"

if /I "%~1"=="--auto" set "automatic=1"

rem Refuse a missing root snapshot before adding any user-owned files.
if not exist "%backupRoot%\LLARS Config.ini" (
    set "failed=1"
    goto :finish
)

for %%F in ("%backupRoot%\LLARS Config.ini") do if %%~zF LEQ 0 (
    set "failed=1"
    goto :finish
)
if not exist "%source%\." (
    set "failed=1"
    goto :finish
)

rem Preflight Personal Notes conflicts and hashes BEFORE changing any config or user files.
rem Older backups without a Personal Notes snapshot are supported.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0Personal Notes Snapshot.ps1" -Mode Validate -Snapshot "%backupRoot%"
if errorlevel 1 (
    set "failed=1"
    if "%automatic%"=="0" echo Personal Notes restore blocked; no existing notes were overwritten.
    goto :finish
)

rem Preflight user-owned assets before overwriting shared configuration.
rem Older snapshots with no User Files directory remain compatible.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0User Files Snapshot.ps1" -Mode Restore -Root "%llarsRoot%" -Snapshot "%backupRoot%"
if errorlevel 1 (
    set "failed=1"
    if "%automatic%"=="0" echo User file restore was blocked; existing files were preserved.
    goto :finish
)

rem Restore missing notes only; existing different notes fail closed.
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0Personal Notes Snapshot.ps1" -Mode Restore -Snapshot "%backupRoot%"
if errorlevel 1 (
    set "failed=1"
    if "%automatic%"=="0" echo Personal Notes restore failed; configuration restore was not started.
    goto :finish
)

if exist "%backupRoot%\LLARS Config.ini" (
    copy /Y "%backupRoot%\LLARS Config.ini" "%llarsRoot%\LLARS Config.ini" >nul
    if errorlevel 1 (
        set "failed=1"
    ) else if "%automatic%"=="0" (
        echo Restored shared config: "%llarsRoot%\LLARS Config.ini"
    )
) else (
    set "failed=1"
    if "%automatic%"=="0" echo Missing shared backup: "%backupRoot%\LLARS Config.ini"
)

if exist "%source%" (
    for /r "%source%" %%G in (*) do (
        set "isScriptConfig=0"
        if /I "%%~nxG"=="Config.ini" set "isScriptConfig=1"
        if /I "%%~xG"==".ini" (
            set "candidateName=%%~nG"
            if /I "!candidateName:~0,25!"=="LLARS Window Targeting - " set "isScriptConfig=1"
        )
        if "!isScriptConfig!"=="1" (
            set "filepath=%%~dpG"
            set "filepath=!filepath:%source%=%destination%!"
            if exist "!filepath!" (
                copy /Y "%%G" "!filepath!\%%~nxG" >nul
                if errorlevel 1 (
                    set "failed=1"
                ) else if "%automatic%"=="0" (
                    echo Restored script config: "%%G"
                )
            )
        )
    )
) else (
    set "failed=1"
    if "%automatic%"=="0" echo Missing script backup folder: "%source%"
)

if exist "%sourceMES%" if exist "%destinationMES%" (
    for /r "%sourceMES%" %%G in (*) do (
        set "isScriptConfig=0"
        if /I "%%~nxG"=="Config.ini" set "isScriptConfig=1"
        if /I "%%~xG"==".ini" (
            set "candidateName=%%~nG"
            if /I "!candidateName:~0,25!"=="LLARS Window Targeting - " set "isScriptConfig=1"
        )
        if "!isScriptConfig!"=="1" (
            set "filepath=%%~dpG"
            set "filepath=!filepath:%sourceMES%=%destinationMES%!"
            if exist "!filepath!" (
                copy /Y "%%G" "!filepath!\%%~nxG" >nul
                if errorlevel 1 (
                    set "failed=1"
                ) else if "%automatic%"=="0" (
                    echo Restored Menu Entry Swapper config: "%%G"
                )
            )
        )
    )
)

:finish
if "%automatic%"=="0" (
    echo.
    if "%failed%"=="0" (
        echo Configuration restore complete.
    ) else (
        echo Configuration restore completed with one or more errors.
    )
    pause
)

exit /b %failed%
