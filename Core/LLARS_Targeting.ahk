; Shared GUI-owned window targeting for this LLARS installation.
; Setup writes [Targeting] in the existing root LLARS Config.ini.
; Previous per-script targeting INIs are intentionally ignored (not deleted).
LLARS_TargetingFile()
{
    global LLARS_CONFIG_FILE
    return LLARS_CONFIG_FILE
}

LLARS_TargetingValidExe(exe)
{
    return RegExMatch(exe, "i)^[a-z0-9][a-z0-9_.-]{0,95}\.exe$")
}

LLARS_TargetingLoad()
{
    global LLARS_TargetingMode, LLARS_TargetingExe, LLARS_TARGET_EXE
    file := LLARS_TargetingFile()
    LLARS_TargetingMode := "RuneScape"
    LLARS_TargetingExe := ""
    if (file = "" || !FileExist(file))
        return false
    ; An older Creator-generated script can still use its static executable
    ; until the user chooses an installation-wide override through Setup.
    IniRead, mode, %file%, Targeting, Mode, __LLARS_TARGETING_MISSING__
    if (mode = "__LLARS_TARGETING_MISSING__")
    {
        legacy := Trim(LLARS_TARGET_EXE)
        if (LLARS_TargetingValidExe(legacy))
        {
            LLARS_TargetingMode := "Specific"
            LLARS_TargetingExe := legacy
        }
        return true
    }
    IniRead, exe, %file%, Targeting, Executable,
    mode := Trim(mode)
    exe := Trim(exe)
    if (mode != "RuneScape" && mode != "Specific" && mode != "Multiple")
        return false
    if (mode = "Specific" && !LLARS_TargetingValidExe(exe))
        return false
    LLARS_TargetingMode := mode
    LLARS_TargetingExe := (mode = "Specific") ? exe : ""
    return true
}

LLARS_TargetingIsUnlocked()
{
    global LLARS_TargetingMode
    return (LLARS_TargetingMode = "Multiple")
}

; Unlocked means any normal foreground application EXCEPT this LLARS process
; and shell/desktop surfaces. It does NOT mean unguarded input dispatch.
LLARS_TargetingSafeWindow(hwnd)
{
    if (!hwnd || !DllCall("IsWindow", "Ptr", hwnd) || !DllCall("IsWindowVisible", "Ptr", hwnd))
        return false
    WinGet, pid, PID, ahk_id %hwnd%
    if (!pid || pid = DllCall("GetCurrentProcessId", "UInt"))
        return false
    WinGetClass, class, ahk_id %hwnd%
    if class in Progman,WorkerW,Shell_TrayWnd
        return false
    WinGet, state, MinMax, ahk_id %hwnd%
    return (state != -1)
}

LLARS_TargetingForeground()
{
    hwnd := DllCall("GetForegroundWindow", "Ptr")
    return LLARS_TargetingSafeWindow(hwnd) ? hwnd : 0
}

; Remember the app that was foreground when Start was requested. Native run
; prompts and LLARS status windows can take focus before the first action.
; This is cleared on every new run and consumed once by startup.
LLARS_TargetingRememberExternal(hwnd)
{
    global LLARS_TargetingRecentHwnd, LLARS_TargetingRecentPid
    if (!LLARS_TargetingIsUnlocked() || !LLARS_TargetingSafeWindow(hwnd))
        return false
    WinGetClass, class, ahk_id %hwnd%
    if class in #32768,tooltips_class32
        return false
    WinGet, pid, PID, ahk_id %hwnd%
    if (!pid)
        return false
    LLARS_TargetingRecentHwnd := hwnd
    LLARS_TargetingRecentPid := pid
    return true
}

; The low-frequency hotkey timer only observes windows the user actually
; foregrounds. It never activates or sends input to those windows.
LLARS_TargetingObserveExternal()
{
    global LLARS_RUNNING
    if (!LLARS_RUNNING && LLARS_TargetingIsUnlocked())
    {
        hwnd := LLARS_TargetingForeground()
        if (hwnd)
            LLARS_TargetingRememberExternal(hwnd)
    }
}

LLARS_TargetingRecentExternal()
{
    global LLARS_TargetingRecentHwnd, LLARS_TargetingRecentPid
    hwnd := LLARS_TargetingRecentHwnd
    if (!LLARS_TargetingIsUnlocked() || !LLARS_TargetingSafeWindow(hwnd))
        return 0
    WinGet, pid, PID, ahk_id %hwnd%
    return (pid && pid = LLARS_TargetingRecentPid) ? hwnd : 0
}

; Run prompts and LLARS dashboards may hold focus when Start is pressed.
; Prefer the actual foreground external app; otherwise reuse only a window
; explicitly captured or previously observed in this LLARS session.
LLARS_TargetingCaptureRunStart()
{
    global LLARS_TargetingStartHwnd
    LLARS_TargetingStartHwnd := 0
    if (!LLARS_TargetingIsUnlocked())
        return 0
    hwnd := LLARS_TargetingForeground()
    if (hwnd)
        LLARS_TargetingRememberExternal(hwnd)
    else
        hwnd := LLARS_TargetingRecentExternal()
    LLARS_TargetingStartHwnd := hwnd
    return hwnd
}

LLARS_TargetingShow()
{
    global LLARSTargetRune, LLARSTargetSpecific, LLARSTargetMultiple, LLARSTargetExeInput
    global LLARS_TargetingMode, LLARS_TargetingExe, LLARS_RUNNING
    if (LLARS_RUNNING)
    {
        MsgBox, 48, LLARS Window Targeting, Stop the current run before changing window targeting.
        return
    }
    ; Another LLARS script may have changed this installation-wide setting.
    invalidTargeting := !LLARS_TargetingLoad()
    mode := LLARS_TargetingMode
    exe := LLARS_TargetingExe
    runChecked := (mode = "RuneScape") ? 1 : 0
    specificChecked := (mode = "Specific") ? 1 : 0
    multipleChecked := (mode = "Multiple") ? 1 : 0
    Gui, Targeting:Destroy
    Gui, Combo:+LastFoundExist
    comboOwnerHwnd := WinExist()
    ownerGui := comboOwnerHwnd ? "OwnerCombo" : "Owner1"
    options := "+OwnDialogs +AlwaysOnTop +" . ownerGui . " +HwndLLARSTargetingGuiHwnd"
    Gui, Targeting:%options%
    LLARS_VisualPrepare("Targeting")
    LLARS_VisualModalHeader("Targeting", 480, "Window Targeting")
    if (invalidTargeting)
    {
        Gui, Targeting:Font, % LLARS_ThemeFont("s10 Bold cAC3D30"), Segoe UI
        targetingHelp := "Saved targeting was invalid. RuneScape is selected. Choose a mode and save to correct it."
    }
    else
    {
        Gui, Targeting:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        targetingHelp := "Choose where LLARS may act. This is a shared setting for every script and saves automatically."
    }
    Gui, Targeting:Add, Text, x25 y83 w430 h39 +Wrap, %targetingHelp%
    Gui, Targeting:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    ; AutoHotkey starts a new radio group at every intervening non-radio control.
    ; Create all three radios consecutively, even though they occupy separate GUI rows.
    Gui, Targeting:Add, Radio, % "x28 y126 w423 h27 vLLARSTargetRune gLLARS_TargetingModeChanged Group Checked" . runChecked, RuneScape (default - existing protection)
    Gui, Targeting:Add, Radio, % "x28 y160 w423 h27 vLLARSTargetSpecific gLLARS_TargetingModeChanged Checked" . specificChecked, Specific application (one executable)
    Gui, Targeting:Add, Radio, % "x28 y252 w423 h27 vLLARSTargetMultiple gLLARS_TargetingModeChanged Checked" . multipleChecked, Multiple applications (window lock OFF)
    ; Add explanatory text and the executable edit AFTER the contiguous radio group.
    Gui, Targeting:Add, Text, x51 y191 w390 h20, Executable filename (example: notepad.exe)
    Gui, Targeting:Add, Edit, x51 y212 w373 h28 vLLARSTargetExeInput, %exe%
    Gui, Targeting:Add, Text, x51 y283 w383 h51 +Wrap, Actions follow the current foreground application. Use a Switch Application step or select an app before input. LLARS cannot target its own windows; no automatic focus recovery.
    Gui, Targeting:Add, Button, x75 y346 w155 h34 gLLARS_TargetingSaveButton, Save Targeting
    Gui, Targeting:Add, Button, x250 y346 w155 h34 gLLARS_TargetingCloseButton, Cancel
    Gui, Targeting:Show, Center w480 h400, Window Targeting
    LLARS_VisualFinish("Targeting")
    LLARS_TargetingUpdateEdit()
}

LLARS_TargetingUpdateEdit()
{
    Gui, Targeting:Submit, NoHide
    global LLARSTargetSpecific
    if (LLARSTargetSpecific)
        GuiControl, Targeting:Enable, LLARSTargetExeInput
    else
        GuiControl, Targeting:Disable, LLARSTargetExeInput
}

LLARS_TargetingSave()
{
    global LLARS_TargetingMode, LLARS_TargetingExe, LLARS_RUNNING
    global LLARS_TargetingRecentHwnd, LLARS_TargetingRecentPid
    global LLARSTargetRune, LLARSTargetSpecific, LLARSTargetMultiple, LLARSTargetExeInput
    if (LLARS_RUNNING)
        return false
    Gui, Targeting:Submit, NoHide
    ; Never save an ambiguous radio selection, even if external UI code missets it.
    if ((LLARSTargetRune + LLARSTargetSpecific + LLARSTargetMultiple) != 1)
    {
        MsgBox, 48, LLARS Window Targeting, Choose exactly one window-targeting mode before saving.
        return false
    }
    mode := LLARSTargetRune ? "RuneScape" : LLARSTargetSpecific ? "Specific" : LLARSTargetMultiple ? "Multiple" : ""
    exe := Trim(LLARSTargetExeInput)
    if (mode = "")
        return false
    if (mode = "Specific" && !LLARS_TargetingValidExe(exe))
    {
        MsgBox, 48, Invalid Target, Enter one executable filename (e.g. notepad.exe). Do not enter a path or window title.
        GuiControl, Targeting:Focus, LLARSTargetExeInput
        return false
    }
    if (mode != "Specific")
        exe := ""
    path := LLARS_TargetingFile()
    ; Preserve every other section in the shared LLARS Config.ini. Keep a
    ; same-directory temporary copy so failed writes cannot corrupt the original.
    if (path = "" || !FileExist(path))
        return LLARS_TargetingSaveError()
    temp := path . ".targeting.tmp"
    FileDelete, %temp%
    FileCopy, %path%, %temp%, 1
    if (ErrorLevel)
        return LLARS_TargetingSaveError()
    IniWrite, %mode%, %temp%, Targeting, Mode
    if (ErrorLevel)
    {
        FileDelete, %temp%
        return LLARS_TargetingSaveError()
    }
    IniWrite, %exe%, %temp%, Targeting, Executable
    if (ErrorLevel)
    {
        FileDelete, %temp%
        return LLARS_TargetingSaveError()
    }
    IniRead, savedMode, %temp%, Targeting, Mode, ERROR
    IniRead, savedExe, %temp%, Targeting, Executable, ERROR
    if (savedMode != mode || savedExe != exe)
    {
        FileDelete, %temp%
        return LLARS_TargetingSaveError()
    }
    FileMove, %temp%, %path%, 1
    if (ErrorLevel)
    {
        FileDelete, %temp%
        return LLARS_TargetingSaveError()
    }
    LLARS_ConfigInvalidateSnapshot(path)
    LLARS_TargetingMode := mode
    LLARS_TargetingExe := exe
    if (mode != "Multiple")
    {
        LLARS_TargetingRecentHwnd := 0
        LLARS_TargetingRecentPid := 0
    }
    Gui, Targeting:Destroy
    return true
}

LLARS_TargetingSaveError()
{
    MsgBox, 48, LLARS Window Targeting, The shared LLARS Config.ini could not be updated. Check installation folder permissions; the previous setting was kept.
    return false
}

; Creator/Sequence Builder action for an intentional foreground app switch.
; Only permitted in Multiple mode; does not launch programs or accept paths.
LLARS_SwitchApplication(executable)
{
    global LLARS_RUNNING, LLARS_PAUSED, LLARS_RunRuneScapeHwnd
    executable := Trim(executable)
    if (!LLARS_TargetingIsUnlocked() || !LLARS_RUNNING || LLARS_PAUSED
        || !LLARS_TargetingValidExe(executable))
        return false
    WinGet, count, List, % "ahk_exe " . executable
    Loop, %count%
    {
        hwnd := count%A_Index%
        if (!LLARS_TargetingSafeWindow(hwnd))
            continue
        WinActivate, ahk_id %hwnd%
        WinWaitActive, ahk_id %hwnd%,, 1
        if (LLARS_TargetingForeground() = hwnd)
        {
            LLARS_RunRuneScapeHwnd := hwnd
            return true
        }
    }
    return false
}
