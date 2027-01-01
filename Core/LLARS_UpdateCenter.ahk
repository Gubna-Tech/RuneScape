LLARS_RecoveryFolder()
{
    root := LLARS_StorageRoot()
    return root="" ? "" : root . "\Update Recovery"
}

LLARS_RecoveryOpen()
{
    global LLARS_RecoveryHwnd, LLARS_RecoveryBusy, LLARS_RecoveryStages, LLARS_RecoveryStageChoice
    global RecoveryCurrent, RecoveryLatest, RecoveryScope, RecoveryStaged, RecoveryBackups
    global RecoveryCheck, RecoveryWebsite, RecoveryInspect, RecoveryChoose, RecoveryInstall, RecoveryDownload, RecoveryActivate
    global LLARS_ActivationReceipt
    global RecoveryBackup, RecoveryVerify, RecoveryOpenCopy, RecoveryFolderButton, RecoveryStop, RecoveryRestore
    global RecoveryStatus, RecoveryDetail, RecoveryCloseButton, RecoveryHelpButton, RecoveryPersonal
    if (LLARS_RecoveryHwnd && DllCall("IsWindow","Ptr",LLARS_RecoveryHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_RecoveryHwnd
        return
    }
    if (LLARS_RecoveryFolder()="")
    {
        MsgBox, 262192, LLARS Updates, Windows Local AppData is unavailable. Reopen LLARS after checking your Windows profile.
        return
    }
    Gui, ReleaseRecovery:New, +Owner1 +OwnDialogs +AlwaysOnTop +HwndLLARS_RecoveryHwnd, LLARS - Updates and Recovery
    LLARS_VisualPrepare("ReleaseRecovery")
    LLARS_VisualModalHeader("ReleaseRecovery",1000,"Updates and Recovery")
    LLARS_VisualCard("ReleaseRecovery",16,86,478,81)
    LLARS_VisualCard("ReleaseRecovery",506,86,478,81)
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x30 y95 w450 h22 BackgroundTrans Center, Installed version
    Gui, ReleaseRecovery:Add, Text, x520 y95 w450 h22 BackgroundTrans Center, Latest release check
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s17 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x30 y119 w450 h35 BackgroundTrans Center vRecoveryCurrent, % "v" . LLARS_GetVersion()
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s14 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x520 y119 w450 h35 BackgroundTrans Center vRecoveryLatest, Not checked
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Button, x16 y180 w236 h36 vRecoveryCheck gRecoveryCheck, Check for updates
    Gui, ReleaseRecovery:Add, Button, x264 y180 w230 h36 vRecoveryWebsite gRecoveryWebsite, Official releases
    Gui, ReleaseRecovery:Add, Button, x506 y180 w478 h36 vRecoveryInspect gRecoveryInspect, Review what will be backed up
    LLARS_VisualCard("ReleaseRecovery",16,231,526,381)
    LLARS_VisualCard("ReleaseRecovery",554,231,430,381)
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s14 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x30 y244 w498 h29 BackgroundTrans, Install a new version
    Gui, ReleaseRecovery:Add, Text, x568 y244 w402 h29 BackgroundTrans, Your recovery copies
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x30 y278 w498 h46 +Wrap BackgroundTrans, Download the checked official release or select a trusted ZIP. Both are verified in a separate staging folder before installation.
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Button, x30 y331 w243 h40 vRecoveryDownload gRecoveryDownload, Download checked release
    Gui, ReleaseRecovery:Add, Button, x285 y331 w243 h40 vRecoveryChoose gRecoveryChoose, Choose trusted ZIP
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x30 y383 w498 h22 BackgroundTrans, Verified releases ready to install
    Gui, ReleaseRecovery:Add, DropDownList, x30 y409 w498 vRecoveryStaged gRecoveryStageChanged AltSubmit, No verified release
    Gui, ReleaseRecovery:Add, Text, x30 y448 w498 h49 +Wrap BackgroundTrans, Installation creates a separate new folder and a verified recovery copy first. Your existing installation is never overwritten.
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Button, x30 y507 w243 h43 vRecoveryInstall gRecoveryInstall, Install selected release
    Gui, ReleaseRecovery:Add, Button, x285 y507 w243 h43 vRecoveryActivate gRecoveryActivate Disabled, Open prepared version
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x568 y278 w402 h25 BackgroundTrans, Completed backups on this PC
    Gui, ReleaseRecovery:Add, ListView, x568 y305 w402 h151 vRecoveryBackups gRecoveryBackupSelected AltSubmit -Multi NoSortHdr, Created (local)|Version|ID
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Button, x568 y468 w195 h36 vRecoveryBackup gRecoveryBackup, Create backup now
    Gui, ReleaseRecovery:Add, Button, x775 y468 w195 h36 vRecoveryVerify gRecoveryVerify, Verify selected
    Gui, ReleaseRecovery:Add, Button, x568 y514 w195 h36 vRecoveryOpenCopy gRecoveryOpenCopy, Open selected copy
    Gui, ReleaseRecovery:Add, Button, x775 y514 w195 h36 vRecoveryFolderButton gRecoveryOpenFolder, Open recovery folder
    Gui, ReleaseRecovery:Add, Button, x568 y558 w402 h36 vRecoveryRestore gRecoveryRestore, Restore selected installation copy
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x30 y558 w498 h39 +Wrap BackgroundTrans, To return to an older version, choose a recovery copy on the right.
    Gui, ReleaseRecovery:Add, Text, x22 y623 w956 h29 vRecoveryScope BackgroundTrans, Backups include your installation and saved Local AppData (not cache or other recovery copies).
    LLARS_VisualCard("ReleaseRecovery",16,657,968,117)
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s12 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Text, x30 y667 w940 h26 BackgroundTrans vRecoveryStatus, Ready
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ReleaseRecovery:Add, Edit, x30 y698 w940 h64 ReadOnly -WantReturn vRecoveryDetail, Choose an action above. Nothing is installed until you confirm the new folder.
    Gui, ReleaseRecovery:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, ReleaseRecovery:Add, Button, x16 y786 w234 h39 vRecoveryHelpButton gRecoveryHelp, Help
    Gui, ReleaseRecovery:Add, Button, x264 y786 w230 h39 vRecoveryStop gRecoveryStop Disabled, Stop preparation
    Gui, ReleaseRecovery:Add, Button, x752 y786 w232 h39 vRecoveryCloseButton gRecoveryClose, Close
    Gui, ReleaseRecovery:Add, Button, x506 y786 w234 h39 vRecoveryPersonal gRecoveryPersonal, Personal library
    LLARS_RecoveryBusy := false
    LLARS_RecoveryStages := []
    LLARS_RecoveryStageChoice := ""
    Gui, 1:+Disabled
    Gui, ReleaseRecovery:Show, w1000 h839 Center
    LLARS_VisualFinish("ReleaseRecovery")
    LLARS_RecoveryRefresh()
    LLARS_RecoveryLatestText()
    LLARS_RecoveryLastInstall()
    LLARS_RecoveryControls()
    GuiControl, ReleaseRecovery:Focus, RecoveryCloseButton
}

LLARS_RecoveryMessage(title, detail)
{
    GuiControl, ReleaseRecovery:, RecoveryStatus, %title%
    GuiControl, ReleaseRecovery:, RecoveryDetail, %detail%
}

LLARS_RecoveryLastInstall()
{
    global LLARS_ActivationReceipt
    LLARS_ActivationReceipt := "", newest := ""
    base := LLARS_RecoveryFolder()
    if (base="" || LLARS_StorageReparse(base) || LLARS_StorageReparse(base . "\Jobs"))
        return
    Loop, Files, % base . "\Jobs\*", D
    {
        if (!RegExMatch(A_LoopFileName,"^[0-9a-f]{32}$") || LLARS_StorageReparse(A_LoopFileFullPath))
            continue
        path := A_LoopFileFullPath . "\Result.ini"
        if LLARS_StorageReparse(path)
            continue
        IniRead, status, %path%, Result, Status, -
        IniRead, action, %path%, Result, Action, -
        IniRead, dest, %path%, Result, Destination, -
        IniRead, version, %path%, Result, Version, -
        if (status="OK" && action="Install" && dest=A_ScriptDir && version=LLARS_GetVersion())
        {
            LLARS_RecoveryMessage("New installation detected","This folder was prepared by Updates and Recovery. Review settings, configurations and personal files before running a script. Your previous installation remains separate.")
        }
        intent := A_LoopFileFullPath . "\Intent.ini"
        if (LLARS_StorageReparse(intent) || status!="OK" || action!="Install" || !RegExMatch(version,"^\d+\.\d+\.\d+$") || LLARS_VersionCompare(version,LLARS_GetVersion())<=0)
            continue
        IniRead, origin, %intent%, Result, Root, -
        IniRead, started, %intent%, Result, Started, -
        if (origin=A_ScriptDir && InStr(FileExist(dest),"D") && !LLARS_StorageReparse(dest) && started>newest)
            newest := started, LLARS_ActivationReceipt := {ID:A_LoopFileName,Destination:dest,Version:version}
    }
}

LLARS_RecoveryLatestText()
{
    global LLARS_ReleaseObservation
    label := "Not checked this session"
    if IsObject(LLARS_ReleaseObservation)
    {
        state := LLARS_ReleaseObservation.State
        tag := LLARS_ReleaseObservation.Tag
        label := state="available" ? tag . " available" : (state="current" ? "Up to date" : "Could not check")
    }
    GuiControl, ReleaseRecovery:, RecoveryLatest, %label%
}

LLARS_RecoveryRefresh(selectID := "")
{
    global LLARS_RecoveryStages, LLARS_RecoveryStageChoice, LLARS_RecoveryRefreshing
    base := LLARS_RecoveryFolder()
    if (base="" || LLARS_StorageReparse(base))
        return
    LLARS_RecoveryRefreshing := true
    if (selectID="")
        selectID := LLARS_RecoveryStageChoice
    LLARS_RecoveryStages := [], order := "", table := {}
    if !LLARS_StorageReparse(base . "\Staged")
    Loop, Files, % base . "\Staged\*", D
    {
        id := A_LoopFileName, folder := A_LoopFileFullPath
        if (!RegExMatch(id,"^[0-9a-f]{32}$") || LLARS_StorageReparse(folder))
            continue
        info := folder . "\Summary.ini"
        if LLARS_StorageReparse(info)
            continue
        IniRead, ok, %info%, Result, Status, -
        IniRead, v, %info%, Result, Version, -
        IniRead, stamp, %info%, Result, Created, -
        IniRead, stored, %info%, Result, ID, -
        if (ok!="OK" || stored!=id || !RegExMatch(v,"^\d{1,5}\.\d{1,5}\.\d{1,5}$") || LLARS_VersionCompare(v,LLARS_GetVersion())<=0
            || !RegExMatch(stamp,"^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d$") || !InStr(FileExist(folder . "\Release"),"D"))
            continue
        table[id] := {ID:id,Version:v,Stamp:stamp}
        order .= stamp . "|" . id . "`n"
    }
    Sort, order, R
    choices := "", chosen := 1
    Loop, Parse, order, `n, `r
    {
        if (A_LoopField="")
            continue
        id := SubStr(A_LoopField,21)
        row := table[id]
        if !IsObject(row)
            continue
        LLARS_RecoveryStages.Push(row)
        choices .= (choices="" ? "" : "|") . "v" . row.Version . "  /  " . row.Stamp
        if (id=selectID)
            chosen := LLARS_RecoveryStages.Length()
    }
    GuiControl, ReleaseRecovery:, RecoveryStaged, % "|" . (choices="" ? "No verified release" : choices)
    GuiControl, ReleaseRecovery:Choose, RecoveryStaged, %chosen%
    LLARS_RecoverySelectStage()
    previous := A_DefaultGui
    Gui, ReleaseRecovery:Default
    Gui, ReleaseRecovery:ListView, RecoveryBackups
    LV_Delete()
    if !LLARS_StorageReparse(base . "\Backups")
    Loop, Files, % base . "\Backups\*", D
    {
        id := A_LoopFileName, folder := A_LoopFileFullPath
        if (!RegExMatch(id,"^[0-9a-f]{32}$") || LLARS_StorageReparse(folder))
            continue
        info := folder . "\Summary.ini"
        if LLARS_StorageReparse(info)
            continue
        IniRead, ok, %info%, Result, Status, -
        IniRead, v, %info%, Result, Version, -
        IniRead, stamp, %info%, Result, Created, -
        IniRead, stored, %info%, Result, ID, -
        if (ok="OK" && stored=id && RegExMatch(v,"^\d{1,5}\.\d{1,5}\.\d{1,5}$") && RegExMatch(stamp,"^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d$"))
            LV_Add("",stamp,"v" . v,id)
    }
    LV_ModifyCol(1,236), LV_ModifyCol(2,142), LV_ModifyCol(3,0)
    LV_ModifyCol(1,"SortDesc")
    if LV_GetCount()
        LV_Modify(1,"Select Focus")
    Gui, %previous%:Default
    LLARS_RecoveryRefreshing := false
    LLARS_RecoveryControls()
}

LLARS_RecoverySelectStage()
{
    global LLARS_RecoveryStages, LLARS_RecoveryStageChoice
    GuiControlGet, index, ReleaseRecovery:, RecoveryStaged
    LLARS_RecoveryStageChoice := IsObject(LLARS_RecoveryStages) && LLARS_RecoveryStages.HasKey(index) ? LLARS_RecoveryStages[index].ID : ""
    return LLARS_RecoveryStageChoice="" ? "" : LLARS_RecoveryStages[index]
}

LLARS_RecoverySelectedBackup()
{
    previous := A_DefaultGui
    Gui, ReleaseRecovery:Default
    Gui, ReleaseRecovery:ListView, RecoveryBackups
    row := LV_GetNext(), id := ""
    if row
        LV_GetText(id,row,3)
    Gui, %previous%:Default
    return RegExMatch(id,"^[0-9a-f]{32}$") ? id : ""
}

LLARS_RecoveryControls()
{
    global LLARS_RecoveryBusy, LLARS_RecoveryAction, LLARS_RecoveryProcess, LLARS_RecoveryStageChoice, LLARS_RecoveryRefreshing
    global LLARS_ReleaseObservation, LLARS_ActivationReceipt
    if LLARS_RecoveryRefreshing
        return
    cmd := LLARS_RecoveryBusy ? "ReleaseRecovery:Disable" : "ReleaseRecovery:Enable"
    for _, name in ["RecoveryCheck","RecoveryWebsite","RecoveryInspect","RecoveryChoose","RecoveryStaged","RecoveryBackups","RecoveryBackup","RecoveryFolderButton","RecoveryCloseButton","RecoveryHelpButton","RecoveryPersonal"]
        GuiControl, %cmd%, %name%
    cmd := !LLARS_RecoveryBusy && LLARS_RecoveryStageChoice!="" ? "ReleaseRecovery:Enable" : "ReleaseRecovery:Disable"
    GuiControl, %cmd%, RecoveryInstall
    cmd := !LLARS_RecoveryBusy && IsObject(LLARS_ReleaseObservation) && LLARS_ReleaseObservation.State="available" ? "ReleaseRecovery:Enable" : "ReleaseRecovery:Disable"
    GuiControl, %cmd%, RecoveryDownload
    cmd := !LLARS_RecoveryBusy && IsObject(LLARS_ActivationReceipt) ? "ReleaseRecovery:Enable" : "ReleaseRecovery:Disable"
    GuiControl, %cmd%, RecoveryActivate
    cmd := !LLARS_RecoveryBusy && LLARS_RecoverySelectedBackup()!="" ? "ReleaseRecovery:Enable" : "ReleaseRecovery:Disable"
    GuiControl, %cmd%, RecoveryVerify
    GuiControl, %cmd%, RecoveryOpenCopy
    GuiControl, %cmd%, RecoveryRestore
    cmd := LLARS_RecoveryBusy && LLARS_RecoveryProcess && (LLARS_RecoveryAction="Inspect" || LLARS_RecoveryAction="Stage" || LLARS_RecoveryAction="DownloadStage") ? "ReleaseRecovery:Enable" : "ReleaseRecovery:Disable"
    GuiControl, %cmd%, RecoveryStop
}

LLARS_RecoveryStart(action, archive := "", selected := "", destination := "", version := "")
{
    global LLARS_RecoveryBusy, LLARS_RecoveryAction, LLARS_RecoveryJob, LLARS_RecoveryProcess, LLARS_RecoveryPID, LLARS_PersonalPID
    previous := A_IsCritical
    Critical, On
    try
    {
        if (LLARS_PersonalPID)
        {
            LLARS_RecoveryMessage("Personal library check in progress","Wait for the personal file check to finish, then try again.")
            return false
        }
        if LLARS_RecoveryBusy
            return false
        root := A_ScriptDir, base := LLARS_RecoveryFolder(), id := LLARS_CSWorkspaceID()
        helper := root . "\Core\LLARS_ReleaseRecovery.ps1"
        ps := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
        if (base="" || LLARS_StorageReparse(base) || id="" || !FileExist(helper) || !FileExist(ps))
        {
            LLARS_RecoveryMessage("Could not start","Required recovery files or Local AppData are unavailable. Use Verify LLARS Files.")
            return false
        }
        q := Chr(34)
        command := q . ps . q . " -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File " . q . helper . q
            . " -Action " . action . " -Root " . q . root . q . " -Job " . id . " -LauncherPID " . DllCall("GetCurrentProcessId","UInt")
        for _, pair in [["Archive",archive],["Selection",selected],["Destination",destination],["ExpectedVersion",version]]
            if (pair[2]!="")
            {
                if (InStr(pair[2],q) || SubStr(pair[2],0)="\")
                    return false
                command .= " -" . pair[1] . " " . q . pair[2] . q
            }
        LLARS_RecoveryBusy := true
        LLARS_RecoveryAction := action
        LLARS_RecoveryJob := base . "\Jobs\" . id
        LLARS_RecoveryProcess := 0
        LLARS_RecoveryPID := 0
        LLARS_RecoveryControls()
        LLARS_RecoveryMessage("Working","Preparing " . ((action="Stage" || action="DownloadStage") ? "the release check" : action="Install" ? "the new installation" : "the recovery operation") . "...")
        Run, %command%, %root%, Hide UseErrorLevel, pid
        if (ErrorLevel="ERROR" || !pid)
        {
            LLARS_RecoveryBusy := false
            LLARS_RecoveryControls()
            LLARS_RecoveryMessage("Could not start","Windows PowerShell could not be opened. The current installation is unchanged.")
            return false
        }
        LLARS_RecoveryPID := pid
        LLARS_RecoveryProcess := DllCall("OpenProcess","UInt",0x100001,"Int",false,"UInt",pid,"Ptr")
        LLARS_RecoveryControls()
        SetTimer, LLARS_RecoveryPoll, 180
        return true
    }
    finally
    {
        Critical, %previous%
    }
}

LLARS_RecoveryPoll()
{
    global LLARS_RecoveryBusy, LLARS_RecoveryAction, LLARS_RecoveryJob, LLARS_RecoveryProcess, LLARS_RecoveryPID
    if !LLARS_RecoveryBusy
    {
        SetTimer, LLARS_RecoveryPoll, Off
        return
    }
    progress := LLARS_RecoveryJob . "\Progress.txt"
    if FileExist(progress)
    {
        FileRead, msg, %progress%
        if (!ErrorLevel && msg!="")
            LLARS_RecoveryMessage("Working",msg)
    }
    if (LLARS_RecoveryProcess)
    {
        if (DllCall("WaitForSingleObject","Ptr",LLARS_RecoveryProcess,"UInt",0,"UInt")=0x102)
            return
        DllCall("CloseHandle","Ptr",LLARS_RecoveryProcess)
    }
    else
    {
        if !FileExist(LLARS_RecoveryJob . "\Result.ini")
        {
            Process, Exist, %LLARS_RecoveryPID%
            if ErrorLevel
                return
        }
    }
    SetTimer, LLARS_RecoveryPoll, Off
    LLARS_RecoveryProcess := 0, LLARS_RecoveryPID := 0, LLARS_RecoveryBusy := false
    path := LLARS_RecoveryJob . "\Result.ini"
    IniRead, state, %path%, Result, Status, -
    IniRead, msg, %path%, Result, Message, The operation stopped without a final result. Review the recovery folder and do not delete your old installation.
    IniRead, selected, %path%, Result, ID, %A_Space%
    LLARS_RecoveryRefresh(Trim(selected))
    if (state!="OK")
    {
        LLARS_RecoveryMessage("Needs attention",msg)
        return
    }
    if (LLARS_RecoveryAction="Inspect")
    {
        IniRead, install, %path%, Result, InstallFiles, 0
        IniRead, local, %path%, Result, LocalFiles, 0
        IniRead, bytes, %path%, Result, Bytes, 0
        IniRead, configs, %path%, Result, Configs, 0
        GuiControl, ReleaseRecovery:, RecoveryScope, % install . " installation files (" . configs . " config INIs) + " . local . " Local AppData files  /  " . Round(bytes/1048576,1) . " MiB"
        LLARS_RecoveryMessage("Backup scope reviewed","Includes personal scripts, notes, configurations, workspace profiles and recorded history that exist in these folders. Cache and other recovery copies are excluded.")
    }
    else if (LLARS_RecoveryAction="Install" || LLARS_RecoveryAction="RestoreCopy")
    {
        LLARS_RecoveryLastInstall()
        LLARS_RecoveryControls()
        IniRead, dest, %path%, Result, Destination, -
        LLARS_RecoveryMessage(LLARS_RecoveryAction="RestoreCopy" ? "Restored copy ready" : "New version ready",msg)
        MsgBox, 262212, LLARS Updates, % "The prepared installation is ready in:`n" . dest . "`n`nAll current files and your recovery copy remain. Close this Launcher before opening the prepared one. Review shared AppData compatibility if returning to an older version.`n`nOpen the new folder in File Explorer?"
        IfMsgBox, Yes
            if (dest!="-" && InStr(FileExist(dest),"D") && !LLARS_StorageReparse(dest))
                Run, % "explorer.exe " . Chr(34) . dest . Chr(34)
    }
    else
        LLARS_RecoveryMessage((LLARS_RecoveryAction="Stage" || LLARS_RecoveryAction="DownloadStage") ? "Release verified" : "Completed",msg)
}

RecoveryCheck:
if !LLARS_RecoveryBusy
{
    LLARS_CheckForUpdates(true,true)
    LLARS_RecoveryLatestText()
    LLARS_RecoveryControls()
    if (IsObject(LLARS_ReleaseObservation) && LLARS_ReleaseObservation.State="offline")
        LLARS_RecoveryMessage("Could not check","GitHub did not return a release version. You can try again or verify a previously downloaded trusted ZIP while offline.")
    else
        LLARS_RecoveryMessage("Release check complete","Download the checked release here, or choose an official ZIP you already have. No update was installed.")
}
return

RecoveryWebsite:
if !LLARS_RecoveryBusy
    Run, https://github.com/Gubna-Tech/RuneScape/releases/latest
return

RecoveryInspect:
LLARS_RecoveryStart("Inspect")
return

RecoveryChoose:
if LLARS_RecoveryBusy
    return
FileSelectFile, recoveryArchive, 3,, Choose an official LLARS release ZIP, ZIP archives (*.zip)
if (ErrorLevel || recoveryArchive="")
    return
MsgBox, 262196, LLARS Release Archive, Only continue if you trust where this archive came from. LLARS checks ZIP integrity and its included release manifest but cannot prove who published the file.`n`nVerify this archive now?
IfMsgBox, Yes
    LLARS_RecoveryStart("Stage",recoveryArchive)
return


RecoveryDownload:
if (LLARS_RecoveryBusy || !IsObject(LLARS_ReleaseObservation) || LLARS_ReleaseObservation.State!="available")
    return
tag := LLARS_ReleaseObservation.Tag
if !RegExMatch(tag,"^v?(\d+\.\d+\.\d+)$",ver)
    return
MsgBox, 262196, LLARS Updates, % "Download the official GitHub repository ZIP for " . tag . " and verify its contents? Nothing will be installed or executed until you explicitly choose the next action."
IfMsgBox, Yes
    LLARS_RecoveryStart("DownloadStage",tag,"","",ver1)
return

RecoveryActivate:
if (LLARS_RecoveryBusy || LLARS_PersonalPID || LLARS_PersonalPending || !IsObject(LLARS_ActivationReceipt))
{
    LLARS_RecoveryMessage("Wait for saved files","Finish current operations before opening a prepared release.")
    return
}
if !LLARS_WorkspaceSharedQuiet()
{
    LLARS_RecoveryMessage("Close other LLARS scripts","Close other LLARS scripts and Launchers first.")
    return
}
receipt := LLARS_ActivationReceipt
MsgBox, 262196, LLARS Updates, % "Close this Launcher and verify and open v" . receipt.Version . " in:`n" . receipt.Destination . "`n`nYour previous installation remains available. If verification fails, the new version will not open."
IfMsgBox, No
    return
helper := A_ScriptDir . "\Core\LLARS_ReleaseActivation.ps1"
ps := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
q := Chr(34)
if (!FileExist(helper) || !FileExist(ps) || InStr(receipt.Destination,q) || InStr(A_ScriptDir,q) || InStr(A_AhkPath,q))
    return
if !LLARS_LauncherSaveSession()
    return
command := q . ps . q . " -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File " . q . helper . q
    . " -Root " . q . A_ScriptDir . q . " -Destination " . q . receipt.Destination . q
    . " -Receipt " . receipt.ID . " -Version " . receipt.Version . " -LauncherPID " . DllCall("GetCurrentProcessId","UInt")
    . " -AhkPath " . q . A_AhkPath . q
LLARS_RecoveryActivatePrepared(receipt,command)
return

LLARS_RecoveryActivatePrepared(receipt,command)
{
    global LLARS_RecoveryBusy, LLARS_PersonalPID, LLARS_PersonalPending, LLARS_ActivationReceipt
    previous := A_IsCritical
    Critical, On
    try
    {
        if (LLARS_RecoveryBusy || LLARS_PersonalPID || LLARS_PersonalPending || !IsObject(LLARS_ActivationReceipt)
            || LLARS_ActivationReceipt.ID!=receipt.ID || !LLARS_WorkspaceSharedQuiet())
        {
            LLARS_RecoveryMessage("Wait for saved files","An operation or another LLARS process started during confirmation. Wait for it to finish, then try again.")
            return false
        }
        Run, %command%, %A_ScriptDir%, Hide UseErrorLevel, pid
        if (ErrorLevel="ERROR" || !pid)
        {
            LLARS_RecoveryMessage("Could not open prepared version","The current Launcher is still open. You can open the prepared folder manually after closing LLARS.")
            return false
        }
        ExitApp
    }
    finally
    {
        Critical, %previous%
    }
}

RecoveryStageChanged:
LLARS_RecoverySelectStage()
LLARS_RecoveryControls()
return

RecoveryBackupSelected:
LLARS_RecoveryControls()
return

RecoveryBackup:
if LLARS_RecoveryBusy
    return
MsgBox, 262196, LLARS Backup, Create a verified local recovery copy of the current installation and saved Local AppData?`n`nThis can take time and use disk space. Other LLARS scripts must be closed.
IfMsgBox, Yes
    LLARS_RecoveryStart("Backup")
return

RecoveryInstall:
if LLARS_RecoveryBusy
    return
recoveryStage := LLARS_RecoverySelectStage()
if !IsObject(recoveryStage)
    return
FileSelectFolder, recoveryParent,, 3, Choose the parent folder for the new LLARS installation
if (ErrorLevel || recoveryParent="")
    return
recoveryDestination := RTrim(recoveryParent,"\/") . "\LLARS v" . recoveryStage.Version
if FileExist(recoveryDestination)
{
    LLARS_RecoveryMessage("Choose another folder","The destination already exists. Nothing will be merged or replaced.")
    return
}
MsgBox, 262196, LLARS Install Release, % "Install v" . recoveryStage.Version . " into:`n" . recoveryDestination . "`n`nLLARS first creates a verified recovery copy. Your old installation remains in place. Shared Local AppData is not replaced. Script-local and personal files can be recovered separately.`n`nContinue?"
IfMsgBox, Yes
    LLARS_RecoveryStart("Install","",recoveryStage.ID,recoveryDestination,recoveryStage.Version)
return

RecoveryVerify:
recoverySelected := LLARS_RecoverySelectedBackup()
if (recoverySelected!="")
    LLARS_RecoveryStart("VerifyBackup","",recoverySelected)
return

RecoveryRestore:
if LLARS_RecoveryBusy
    return
recoverySelected := LLARS_RecoverySelectedBackup()
if (recoverySelected="")
    return
recoveryBase := LLARS_RecoveryFolder(), recoverySummary := recoveryBase . "\Backups\" . recoverySelected . "\Summary.ini"
if !LLARS_ImportSafePath(recoverySummary)
    return
IniRead, recoveryVersion, %recoverySummary%, Result, Version, -
if !RegExMatch(recoveryVersion,"^\d{1,5}\.\d{1,5}\.\d{1,5}$")
    return
FileSelectFolder, recoveryParent,, 3, Choose a parent folder for the restored installation
if (ErrorLevel || recoveryParent="")
    return
recoveryDestination := RTrim(recoveryParent,"\/") . "\LLARS v" . recoveryVersion . " Restored"
if FileExist(recoveryDestination)
{
    LLARS_RecoveryMessage("Choose another folder","The destination already exists. Nothing will be merged or replaced.")
    return
}
MsgBox, 262196, Restore installation, % "Restore the selected installation to:`n" . recoveryDestination . "`n`nThis checks every saved installation file. The current installation and shared Local AppData are not changed. Older versions may not understand newer saved settings. Close other LLARS scripts first.`n`nContinue?"
IfMsgBox, Yes
    LLARS_RecoveryStart("RestoreCopy","",recoverySelected,recoveryDestination)
return

RecoveryOpenCopy:
if LLARS_RecoveryBusy
    return
recoverySelected := LLARS_RecoverySelectedBackup()
recoveryBase := LLARS_RecoveryFolder()
recoveryPath := recoveryBase . "\Backups\" . recoverySelected
if (recoveryBase!="" && recoverySelected!="" && InStr(FileExist(recoveryPath),"D") && !LLARS_StorageReparse(recoveryBase) && !LLARS_StorageReparse(recoveryBase . "\Backups") && !LLARS_StorageReparse(recoveryPath))
    Run, % "explorer.exe " . Chr(34) . recoveryPath . Chr(34)
return

RecoveryOpenFolder:
if LLARS_RecoveryBusy
    return
recoveryPath := LLARS_RecoveryFolder()
if (recoveryPath!="" && LLARS_StorageEnsureDirectory(recoveryPath) && !LLARS_StorageReparse(recoveryPath))
    Run, % "explorer.exe " . Chr(34) . recoveryPath . Chr(34)
return

RecoveryStop:
if (LLARS_RecoveryBusy && LLARS_RecoveryProcess && (LLARS_RecoveryAction="Inspect" || LLARS_RecoveryAction="Stage" || LLARS_RecoveryAction="DownloadStage"))
{
    MsgBox, 262196, LLARS Updates, Stop preparing this release? An incomplete staging folder may remain for review. Your current installation is unchanged.
    IfMsgBox, Yes
        DllCall("TerminateProcess","Ptr",LLARS_RecoveryProcess,"UInt",1)
}
return

RecoveryHelp:
LLARS_HelpOpen("update-recovery")
LLARS_HelpRaiseForStudio()
return

ReleaseRecoveryGuiClose:
ReleaseRecoveryGuiEscape:
RecoveryClose:
if LLARS_RecoveryBusy
    return
Gui, ReleaseRecovery:Destroy
LLARS_RecoveryHwnd := 0
Gui, 1:-Disabled
WinActivate, % "ahk_id " . LLARSSelectorHwnd
return

RecoveryPersonal:
if !LLARS_RecoveryBusy
    LLARS_PersonalPanel()
return

LLARS_PersonalPanel()
{
    global LLARS_PersonalHwnd, LLARS_PersonalPanelStatus
    global PersonalCheck, PersonalRestore, PersonalPublish, PersonalFolder, PersonalHelp, PersonalClose, PersonalSnapshots
    global LLARS_RecoveryHwnd
    if (LLARS_PersonalHwnd && DllCall("IsWindow","Ptr",LLARS_PersonalHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_PersonalHwnd
        return
    }
    Gui, PersonalLibrary:New, +Owner%LLARS_RecoveryHwnd% +OwnDialogs +AlwaysOnTop +HwndLLARS_PersonalHwnd, LLARS - Personal Library
    LLARS_VisualPrepare("PersonalLibrary")
    LLARS_VisualModalHeader("PersonalLibrary",760,"Personal Library")
    LLARS_VisualCard("PersonalLibrary",16,86,728,143)
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s14 Bold"), Segoe UI
    Gui, PersonalLibrary:Add, Text, x30 y98 w700 h28 BackgroundTrans, Your personal files follow you across versions
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, PersonalLibrary:Add, Text, x30 y135 w700 h45 BackgroundTrans +Wrap, LLARS saves registered personal scripts and their supporting files, custom headers and eligible My Tools files in Windows Local AppData.
    Gui, PersonalLibrary:Add, Text, x30 y184 w700 h34 BackgroundTrans +Wrap, % "%LOCALAPPDATA%" . "\LLARS\Personal Library"
    LLARS_VisualCard("PersonalLibrary",16,240,728,167)
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s12 Bold"), Segoe UI
    Gui, PersonalLibrary:Add, Text, x30 y252 w700 h26 BackgroundTrans, Protection status
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, PersonalLibrary:Add, Edit, x30 y286 w700 h76 ReadOnly -WantReturn vLLARS_PersonalPanelStatus, Loading last completed check...
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, PersonalLibrary:Add, Button, x30 y369 w343 h30 gPersonalCheck vPersonalCheck, Check and save now
    Gui, PersonalLibrary:Add, Button, x387 y369 w343 h30 gPersonalFolder vPersonalFolder, Open saved files folder
    LLARS_VisualCard("PersonalLibrary",16,418,728,142)
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, PersonalLibrary:Add, Text, x30 y430 w700 h65 BackgroundTrans +Wrap, A fresh LLARS folder restores the current library automatically. Existing files are never overwritten. If two installations differ, review their saved copies and choose which library future installations should use.
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, PersonalLibrary:Add, Button, x30 y508 w343 h39 gPersonalRestore vPersonalRestore, Restore missing files
    Gui, PersonalLibrary:Add, Button, x387 y508 w343 h39 gPersonalPublish vPersonalPublish, Use this installation as current
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, PersonalLibrary:Add, Text, x30 y574 w700 h42 BackgroundTrans +Wrap, Local copies are not an off-device backup. My Tools saves selected files, not complete installed applications.
    Gui, PersonalLibrary:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, PersonalLibrary:Add, Button, x16 y624 w234 h38 gPersonalHelp vPersonalHelp, Help
    Gui, PersonalLibrary:Add, Button, x264 y624 w228 h38 gPersonalSnapshots vPersonalSnapshots, Browse saved libraries
    Gui, PersonalLibrary:Add, Button, x506 y624 w238 h38 gPersonalClose vPersonalClose, Close
    Gui, ReleaseRecovery:+Disabled
    Gui, PersonalLibrary:Show, w760 h676 Center
    LLARS_VisualFinish("PersonalLibrary")
    LLARS_PersonalPanelRefresh()
    GuiControl, PersonalLibrary:Focus, PersonalClose
}

LLARS_PersonalPanelRefresh()
{
    global LLARS_PersonalHwnd, LLARS_PersonalPID, LLARS_PersonalPending, LLARS_RecoveryBusy
    global LLARS_PersonalStarted, LLARS_PersonalMode, LLARS_PersonalStartError, LLARS_PersonalLastResult
    if (!LLARS_PersonalHwnd || !DllCall("IsWindow","Ptr",LLARS_PersonalHwnd))
        return
    if (LLARS_PersonalPID)
    {
        elapsed := Floor((DllCall("GetTickCount64","UInt64")-LLARS_PersonalStarted)/1000)
        action := LLARS_PersonalMode="Sync" ? "Checking and protecting files" : (LLARS_PersonalMode="Publish" ? "Saving this installation as current" : "Restoring missing files")
        status := action . " (" . elapsed . " s elapsed). You can close this window while the work continues."
        if (elapsed>=30)
            status .= "`r`nThis is taking longer than usual. LLARS will not interrupt an active copy or allow another operation until it finishes."
    }
    else if (LLARS_PersonalStartError!="")
        status := LLARS_PersonalStartError
    else if (LLARS_PersonalPending)
        status := LLARS_RecoveryBusy ? "Personal file check queued until recovery finishes." : "Personal file check queued."
    else
        status := LLARS_PersonalLastResult!="" ? LLARS_PersonalLastResult : LLARS_PersonalStatus(A_ScriptDir)
    GuiControl, PersonalLibrary:, LLARS_PersonalPanelStatus, %status%
    for _, control in ["PersonalCheck","PersonalRestore","PersonalPublish","PersonalSnapshots"]
        GuiControl, % "PersonalLibrary:" . (LLARS_PersonalPID || LLARS_RecoveryBusy ? "Disable" : "Enable"), %control%
}

PersonalCheck:
LLARS_PersonalQueue(A_ScriptDir)
return

PersonalRestore:
LLARS_PersonalRestoreCurrent()
LLARS_PersonalPanelRefresh()
return

PersonalPublish:
LLARS_PersonalChooseCurrent()
LLARS_PersonalPanelRefresh()
return

PersonalFolder:
folder := LLARS_PersonalFolder()
if (folder != "" && LLARS_StorageEnsureDirectory(folder) && LLARS_ImportSafePath(folder))
    Run, %folder%
return

PersonalHelp:
LLARS_HelpOpen("personal-library")
LLARS_HelpRaiseForStudio()
return

PersonalLibraryGuiClose:
PersonalLibraryGuiEscape:
PersonalClose:
Gui, PersonalLibrary:Destroy
LLARS_PersonalHwnd := 0
Gui, ReleaseRecovery:-Disabled
WinActivate, % "ahk_id " . LLARS_RecoveryHwnd
return

LLARS_PersonalQueue(root)
{
    global LLARS_PersonalPending, LLARS_PersonalPID, LLARS_PersonalStartError
    LLARS_PersonalPending := true
    if (!LLARS_PersonalPID)
        LLARS_PersonalStartError := ""
    SetTimer, LLARS_PersonalTick, 500
    LLARS_PersonalPanelRefresh()
    return true
}

LLARS_PersonalBegin(mode := "Sync", snapshot := "")
{
    global LLARS_PersonalPID, LLARS_PersonalProcess, LLARS_PersonalOperation, LLARS_PersonalStarted, LLARS_PersonalMode
    global LLARS_PersonalStartError, LLARS_PersonalLastResult
    operation := LLARS_CSWorkspaceID()
    if (operation="" || !(pid := LLARS_PersonalRun(A_ScriptDir,mode,snapshot,operation)))
    {
        LLARS_PersonalStartError := "Could not start the personal library operation. Verify LLARS files and Windows PowerShell, then choose Check and save now. Earlier saved copies are unchanged."
        return false
    }
    LLARS_PersonalPID := pid
    LLARS_PersonalProcess := DllCall("OpenProcess","UInt",0x100000,"Int",false,"UInt",pid,"Ptr")
    LLARS_PersonalOperation := operation, LLARS_PersonalStarted := DllCall("GetTickCount64","UInt64"), LLARS_PersonalMode := mode
    LLARS_PersonalStartError := "", LLARS_PersonalLastResult := ""
    SetTimer, LLARS_PersonalTick, 500
    return true
}

LLARS_PersonalWorkerRunning()
{
    global LLARS_PersonalPID, LLARS_PersonalProcess
    if (!LLARS_PersonalPID)
        return false
    if (LLARS_PersonalProcess)
    {
        wait := DllCall("WaitForSingleObject","Ptr",LLARS_PersonalProcess,"UInt",0,"UInt")
        if (wait=0x102)
            return true
        if (wait=0)
            return false
        ; An unusable wait handle must not keep the interface busy forever.
        DllCall("CloseHandle","Ptr",LLARS_PersonalProcess), LLARS_PersonalProcess := 0
    }
    Process, Exist, %LLARS_PersonalPID%
    return !!ErrorLevel
}

LLARS_PersonalTick()
{
    global LLARS_PersonalPID, LLARS_PersonalProcess, LLARS_PersonalOperation, LLARS_PersonalPending, LLARS_PersonalLastResult
    global LLARS_RecoveryBusy, LLARS_PersonalSnapshotsHwnd, LLARS_PersonalSnapshotOpening, LLARS_PersonalStartError
    previous := A_IsCritical
    completed := false, status := ""
    Critical, On
    try
    {
        if (LLARS_PersonalPID)
        {
            if !LLARS_PersonalWorkerRunning()
            {
                if (LLARS_PersonalProcess)
                    DllCall("CloseHandle","Ptr",LLARS_PersonalProcess)
                path := LLARS_PersonalResultPath(A_ScriptDir,LLARS_PersonalOperation)
                status := LLARS_PersonalReadResult(path)
                LLARS_PersonalPID := 0, LLARS_PersonalProcess := 0, LLARS_PersonalOperation := ""
                completed := true
                if (status="" || RegExMatch(status,"i)^Checking personal files\.{0,3}$"))
                {
                    LLARS_PersonalStartError := "The personal library check stopped without a completed result. Choose Check and save now to retry. Review saved libraries before deleting your old installation."
                    LLARS_PersonalPending := false
                }
                else
                {
                    LLARS_PersonalLastResult := status
                    if LLARS_ImportSafePath(path)
                    {
                        try
                            FileDelete, %path%
                    }
                    if (SubStr(status,1,7)="REVIEW:")
                        LLARS_PersonalPending := false
                }
            }
        }
        else if (LLARS_PersonalPending && !LLARS_RecoveryBusy
            && !LLARS_PersonalSnapshotOpening && !(LLARS_PersonalSnapshotsHwnd && DllCall("IsWindow","Ptr",LLARS_PersonalSnapshotsHwnd)))
        {
            LLARS_PersonalPending := false
            LLARS_PersonalBegin()
        }
        if (!LLARS_PersonalPID && !LLARS_PersonalPending)
            SetTimer, LLARS_PersonalTick, Off
    }
    finally
    {
        Critical, %previous%
    }
    ; Publish the finished status before any optional registry/UI refresh.
    LLARS_PersonalPanelRefresh()
    if (completed)
    {
        try
        {
            if (SubStr(status, 1, 9) = "RESTORED:")
            {
                LLARS_SelectorRefreshRegistry()
                TrayTip, LLARS Personal Library, Personal scripts restored from Local AppData., 5, 1
            }
            else if (SubStr(status, 1, 7) = "REVIEW:" || LLARS_PersonalStartError!="")
                TrayTip, LLARS Personal Library, Your personal files need review. Open Updates and Recovery > Personal library., 6, 1
            if LLARS_PersonalIsToolsPage()
                LLARS_HubToolsRefresh()
        }
        catch e
        {
            LLARS_PersonalLastResult := status . "`r`nThe Launcher list could not refresh. Reopen Launcher to see any restored files."
            LLARS_PersonalPanelRefresh()
        }
    }
}

LLARS_PersonalPeriodic()
{
    global LLARS_PersonalPID, LLARS_PersonalPending
    if (!LLARS_PersonalPID && !LLARS_PersonalPending)
        LLARS_PersonalQueue(A_ScriptDir)
}

LLARS_PersonalIsToolsPage()
{
    global LLARS_HubCurrentPage
    return LLARS_HubCurrentPage = "Tools"
}

LLARS_PersonalAtExit(reason, code)
{
    global LLARS_PersonalPending, LLARS_PersonalPID, LLARS_PersonalProcess, LLARS_RecoveryBusy
    if (LLARS_PersonalPending && !LLARS_PersonalPID && !LLARS_RecoveryBusy)
        LLARS_PersonalRun(A_ScriptDir)
    if (LLARS_PersonalProcess)
        DllCall("CloseHandle","Ptr",LLARS_PersonalProcess)
}

LLARS_PersonalChooseCurrent()
{
    global LLARS_PersonalPID
    if (LLARS_PersonalPID)
    {
        MsgBox, 0x40030, LLARS Personal Library, A personal library check is already running. Try again once it finishes.
        return
    }
    MsgBox, 0x40024, LLARS Personal Library, Make the registered scripts and custom headers in this installation the current library for future LLARS installations?`n`nEarlier verified copies remain in Local AppData. No existing installation will be overwritten.
    IfMsgBox, Yes
        LLARS_PersonalStartConfirmed("Publish")
}

LLARS_PersonalRestoreCurrent()
{
    global LLARS_PersonalPID
    if (LLARS_PersonalPID)
    {
        MsgBox, 0x40030, LLARS Personal Library, A personal library check is already running. Try again once it finishes.
        return
    }
    MsgBox, 0x40024, LLARS Personal Library, Restore missing files from the current saved personal library?`n`nExisting different files are never overwritten. If there is a conflict LLARS will stop and retain both versions.
    IfMsgBox, Yes
        LLARS_PersonalStartConfirmed("Restore")
}


PersonalSnapshots:
LLARS_PersonalSnapshotsOpen()
return

LLARS_PersonalSnapshotsOpen()
{
    global LLARS_PersonalSnapshotsHwnd, PersonalSnapshotList, PersonalSnapshotDetail, PersonalSnapshotRestore, PersonalSnapshotFolderButton
    global LLARS_PersonalPID, LLARS_PersonalHwnd, LLARS_PersonalSnapshotOpening
    if (LLARS_PersonalSnapshotsHwnd && DllCall("IsWindow","Ptr",LLARS_PersonalSnapshotsHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_PersonalSnapshotsHwnd
        return
    }
    previous := A_IsCritical
    Critical, On
    if LLARS_PersonalPID
    {
        Critical, %previous%
        MsgBox, 0x40040, Personal Library, A library operation is in progress. Wait for it to finish before browsing saved libraries.
        return
    }
    if LLARS_PersonalSnapshotOpening
    {
        Critical, %previous%
        return
    }
    LLARS_PersonalSnapshotOpening := true
    Critical, %previous%
    try
    {
        base := LLARS_PersonalFolder()
        if (base="" || LLARS_StorageReparse(base) || LLARS_StorageReparse(base . "\Scripts"))
        {
            MsgBox, 0x40030, Personal Library, The saved library folder is unavailable or uses an unsupported redirected path. Check Windows Local AppData.
            return
        }
        current := ""
        pointer := base . "\Current.txt"
        if LLARS_ImportSafePath(pointer)
        {
            FileGetSize, pointerBytes, %pointer%
            if (!ErrorLevel && pointerBytes<=128)
                FileRead, current, *P65001 %pointer%
        }
        current := Trim(current,"`r`n `t")
        Gui, PersonalSnapshots:New, % "+Owner" . LLARS_PersonalHwnd . " +OwnDialogs +AlwaysOnTop +HwndLLARS_PersonalSnapshotsHwnd", LLARS - Saved Personal Libraries
        LLARS_VisualPrepare("PersonalSnapshots")
        LLARS_VisualModalHeader("PersonalSnapshots",880,"Saved Personal Libraries")
        Gui, PersonalSnapshots:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
        Gui, PersonalSnapshots:Add, Text, x16 y85 w848 h50 +Wrap BackgroundTrans, Review a saved copy before restoring missing files. Different existing files are never overwritten. Earlier copies are kept until you choose to manage them outside LLARS.
        Gui, PersonalSnapshots:Add, ListView, x16 y141 w848 h232 vPersonalSnapshotList gPersonalSnapshotSelect AltSubmit -Multi, Captured (local folder time)|Library|ID
        Gui, PersonalSnapshots:Default
        Gui, PersonalSnapshots:ListView, PersonalSnapshotList
        Loop, Files, % base . "\Scripts\*", D
        {
            id := A_LoopFileName, folder := A_LoopFileFullPath
            if (!RegExMatch(id,"^[0-9a-f]{64}$") || LLARS_StorageReparse(folder) || LLARS_StorageReparse(folder . "\Inventory.txt") || !FileExist(folder . "\Inventory.txt"))
                continue
            FileGetTime, stamp, % folder . "\Inventory.txt", M
            FormatTime, when, %stamp%, yyyy-MM-dd HH:mm:ss
            LV_Add("",when,id=current ? "Current" : "Earlier",id)
        }
        LV_ModifyCol(1,202), LV_ModifyCol(2,120), LV_ModifyCol(3,480)
        Gui, PersonalSnapshots:Add, Text, x16 y385 w848 h25 BackgroundTrans, Saved file inventory (verified again before restore)
        Gui, PersonalSnapshots:Add, Edit, x16 y415 w848 h222 ReadOnly vPersonalSnapshotDetail -WantReturn, % LV_GetCount() ? "Select a saved library to see its files." : "No saved script libraries found yet. Return to Personal Library and choose Check and save now to protect eligible files."
        Gui, PersonalSnapshots:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
        Gui, PersonalSnapshots:Add, Button, x16 y650 w398 h40 gPersonalSnapshotRestore vPersonalSnapshotRestore Disabled, Restore selected missing files
        Gui, PersonalSnapshots:Add, Button, x435 y650 w212 h40 gPersonalSnapshotFolder vPersonalSnapshotFolderButton Disabled, Open selected folder
        Gui, PersonalSnapshots:Add, Button, x660 y650 w204 h40 gPersonalSnapshotClose, Close
        Gui, PersonalLibrary:+Disabled
        Gui, PersonalSnapshots:Show, w880 h704 Center
        LLARS_VisualFinish("PersonalSnapshots")
        GuiControl, PersonalSnapshots:Focus, PersonalSnapshotList
    }
    finally
    {
        LLARS_PersonalSnapshotOpening := false
    }
}

LLARS_PersonalSnapshotChoice()
{
    Gui, PersonalSnapshots:Default
    Gui, PersonalSnapshots:ListView, PersonalSnapshotList
    row := LV_GetNext()
    if row
        LV_GetText(id,row,3)
    return RegExMatch(id,"^[0-9a-f]{64}$") ? id : ""
}

PersonalSnapshotSelect:
if (A_GuiEvent!="I" && A_GuiEvent!="Normal" && A_GuiEvent!="DoubleClick")
    return
id := LLARS_PersonalSnapshotChoice()
folder := LLARS_PersonalFolder() . "\Scripts\" . id
path := folder . "\Inventory.txt"
GuiControl, PersonalSnapshots:Disable, PersonalSnapshotRestore
GuiControl, % "PersonalSnapshots:" . (id!="" && LLARS_ImportSafePath(folder) && InStr(FileExist(folder),"D") ? "Enable" : "Disable"), PersonalSnapshotFolderButton
GuiControl, PersonalSnapshots:, PersonalSnapshotDetail, % LV_GetCount() ? "Select a saved library to see its files." : "No saved script libraries found yet."
if (id="" || !LLARS_ImportSafePath(path))
    return
FileGetSize, bytes, %path%
if (ErrorLevel || bytes>2097152)
{
    GuiControl, PersonalSnapshots:, PersonalSnapshotDetail, The inventory is unavailable or too large to preview. Open the saved folder to inspect it.
    return
}
FileRead, inventory, *P65001 %path%
if ErrorLevel
{
    GuiControl, PersonalSnapshots:, PersonalSnapshotDetail, This saved inventory could not be read.
    return
}
detail := "", count := 0
Loop, Parse, inventory, `n, `r
{
    if RegExMatch(A_LoopField,"^[0-9a-f]{64}`t(.+)$",m)
    {
        count++
        if (count<=500)
            detail .= m1 . "`r`n"
    }
}
if (!count || LLARS_PersonalTextHash(inventory) != id)
{
    GuiControl, PersonalSnapshots:, PersonalSnapshotDetail, This inventory does not match the saved library. Select another copy.
    return
}
detail := count . " listed files`r`n`r`n" . detail . (count>500 ? "`r`nAdditional files: open the saved folder." : "")
GuiControl, PersonalSnapshots:, PersonalSnapshotDetail, %detail%
GuiControl, PersonalSnapshots:Enable, PersonalSnapshotRestore
return

PersonalSnapshotFolder:
id := LLARS_PersonalSnapshotChoice()
folder := LLARS_PersonalFolder() . "\Scripts\" . id
if (id!="" && LLARS_ImportSafePath(folder) && InStr(FileExist(folder),"D"))
    Run, %folder%
return

PersonalSnapshotRestore:
if LLARS_PersonalConfirmSelected()
    Gosub, PersonalSnapshotClose
LLARS_PersonalPanelRefresh()
return

LLARS_PersonalConfirmSelected()
{
    id := LLARS_PersonalSnapshotChoice()
    if (id="")
        return false
    MsgBox, 0x40024, LLARS Personal Library, Restore missing files from this selected saved library?`n`nExisting different files will not be overwritten. This does not make the selected copy the current library for other installations.
    IfMsgBox, Yes
    {
        if (id=LLARS_PersonalSnapshotChoice())
            return LLARS_PersonalStartConfirmed("RestoreSelected",id)
    }
    return false
}

LLARS_PersonalStartConfirmed(mode, snapshot := "")
{
    global LLARS_PersonalPID, LLARS_RecoveryBusy, LLARS_PersonalStartError, LLARS_PersonalPending
    previous := A_IsCritical
    Critical, On
    started := false
    try
    {
        if (LLARS_PersonalPID || LLARS_RecoveryBusy)
            message := "A library check or recovery operation started. Wait for it to finish and try again."
        else
        {
            started := LLARS_PersonalBegin(mode,snapshot)
            if (started)
                LLARS_PersonalPending := false
            else
                message := LLARS_PersonalStartError
        }
    }
    finally
    {
        Critical, %previous%
    }
    LLARS_PersonalPanelRefresh()
    if (!started)
        MsgBox, 0x40030, LLARS Personal Library, %message%
    return started
}

PersonalSnapshotsGuiClose:
PersonalSnapshotsGuiEscape:
PersonalSnapshotClose:
Gui, PersonalSnapshots:Destroy
LLARS_PersonalSnapshotsHwnd := 0
Gui, PersonalLibrary:-Disabled
WinActivate, % "ahk_id " . LLARS_PersonalHwnd
return
