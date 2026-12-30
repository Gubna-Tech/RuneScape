; Launcher editor for shared hotkeys.
; Uses the same native Hotkey control and Core/LLARS_Config.ahk read/write
; contract as the gameplay editor. No script-only labels, runtime globals,
; or gameplay hotkeys are registered by this launcher dialog.

LLARS_LauncherHotkeysShow()
{
    global LLARSLauncherHotkeysHwnd, LLARSLauncherHotkeySection
    global LLARSLauncherHotkeyChosen, LLARSLauncherHotkeyCurrent, LLARSLauncherHotkeyPath, LLARSLauncherHotkeySummary
    LLARSLauncherHotkeyPath := LLARS_PreferencesFile()
    if !FileExist(LLARSLauncherHotkeyPath)
    {
        MsgBox, 0x40030, LLARS Global Hotkeys, Shared settings are unavailable. Reopen Launcher.
        return
    }
    Gui, LauncherHotkeys:Destroy
    Gui, LauncherHotkeys:New, +Owner1 +AlwaysOnTop +OwnDialogs +HwndLLARSLauncherHotkeysHwnd, LLARS Global Hotkeys
    Gui, LauncherHotkeys:Margin, 20, 18
    LLARS_VisualPrepare("LauncherHotkeys")
    LLARS_VisualModalHeader("LauncherHotkeys",520,"Global Hotkeys")
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, LauncherHotkeys:Add, Text, x20 y91 w480 h43 +Wrap, Review or change framework-wide bindings. Changes apply after each gameplay script restarts.
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Bold c15253E"), Segoe UI
    Gui, LauncherHotkeys:Add, Text, x20 y137 w480 h22, CURRENT GLOBAL BINDINGS
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, LauncherHotkeys:Add, Edit, x20 y161 w480 h112 ReadOnly -WantReturn vLLARSLauncherHotkeySummary,
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Bold c15253E"), Segoe UI
    Gui, LauncherHotkeys:Add, Text, x20 y289 w480 h22, Choose an LLARS action
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, LauncherHotkeys:Add, DropDownList, x20 y316 w480 vLLARSLauncherHotkeySection gLauncherHotkeysSectionChanged Choose1, Start|Information|Setup/Pause/Resume|Exit|Developer Mode
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Bold c15253E"), Segoe UI
    Gui, LauncherHotkeys:Add, Text, x20 y360 w480 h22, Current binding
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s11 Norm c152039"), Segoe UI
    Gui, LauncherHotkeys:Add, Text, x20 y386 w480 h28 vLLARSLauncherHotkeyCurrent, 
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Bold c15253E"), Segoe UI
    Gui, LauncherHotkeys:Add, Text, x20 y433 w480 h22, New binding
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, LauncherHotkeys:Add, Hotkey, x20 y460 w480 h33 vLLARSLauncherHotkeyChosen
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherHotkeys:Add, Text, x20 y508 w480 h42 +Wrap, Click the input above and press the desired key combination. Saving will not change a currently running script's hotkeys.
    Gui, LauncherHotkeys:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, LauncherHotkeys:Add, Button, x20 y572 w232 h40 gLauncherHotkeysSave Default, Save Hotkey
    Gui, LauncherHotkeys:Add, Button, x268 y572 w232 h40 gLauncherHotkeysClose, Cancel
    Gui, LauncherHotkeys:Show, w520 h632 Center, LLARS Global Hotkeys
    LLARS_VisualFinish("LauncherHotkeys")
    LLARS_LauncherHotkeysLoad()
    LLARS_LauncherHotkeysSummary()
}

LLARS_LauncherHotkeysSections()
{
    return ["Start", "Information", "Setup/Pause/Resume", "Exit", "Developer Mode"]
}

LLARS_LauncherHotkeysLoad()
{
    global LLARSLauncherHotkeyPath
    GuiControlGet, section, LauncherHotkeys:, LLARSLauncherHotkeySection
    if (section = "")
        return
    current := LLARS_ConfigReadFile(LLARSLauncherHotkeyPath, section, "hotkey", "")
    if (current = "" && section = "Setup/Pause/Resume")
        current := LLARS_ConfigReadFile(LLARSLauncherHotkeyPath, "Color/Coordinate/Hotkey Hotkey", "hotkey", "")
    GuiControl, LauncherHotkeys:, LLARSLauncherHotkeyCurrent, % current != "" ? LLARS_LauncherHotkeyDisplay(current) : "Not configured"
    GuiControl, LauncherHotkeys:, LLARSLauncherHotkeyChosen, %current%
}

LLARS_LauncherHotkeysSummary()
{
    global LLARSLauncherHotkeyPath
    report := ""
    for _, section in LLARS_LauncherHotkeysSections()
    {
        key := LLARS_ConfigReadFile(LLARSLauncherHotkeyPath, section, "hotkey", "")
        if (key = "")
            key := "Not configured"
        report .= section . ": " . LLARS_LauncherHotkeyDisplay(key) . "`r`n"
    }
    GuiControl, LauncherHotkeys:, LLARSLauncherHotkeySummary, %report%
}

LLARS_LauncherHotkeyDisplay(key)
{
    result := ""
    while RegExMatch(key,"^[+^!#]")
    {
        mod := SubStr(key,1,1)
        result .= mod = "+" ? "Shift + " : mod = "^" ? "Ctrl + " : mod = "!" ? "Alt + " : "Win + "
        key := SubStr(key,2)
    }
    return result . key
}

LLARS_LauncherHotkeysValid(value)
{
    ; Keep aligned with LLARS_IsValidConfigHotkey() in LLARS_Core.ahk.
    ; The standard Hotkey GUI control supplies the modifier syntax.
    value := Trim(value)
    if (value = "" || InStr(value, "`n") || InStr(value, "`r"))
        return false
    key := RegExReplace(value, "[~$*<>^!+#]")
    key := Trim(RegExReplace(key, "i)\s+Up$"))
    if (key = "")
        return false
    if GetKeyVK(key)
        return true
    if GetKeySC(key)
        return true
    if key in WheelUp,WheelDown,WheelLeft,WheelRight
        return true
    return false
}

LauncherHotkeysSectionChanged:
LLARS_LauncherHotkeysLoad()
return

LauncherHotkeysSave:
GuiControlGet, chosenSection, LauncherHotkeys:, LLARSLauncherHotkeySection
GuiControlGet, chosenHotkey, LauncherHotkeys:, LLARSLauncherHotkeyChosen
chosenHotkey := Trim(chosenHotkey)
if (!LLARS_LauncherHotkeysValid(chosenHotkey))
{
    MsgBox, 0x40030, LLARS Global Hotkeys, Choose a valid key combination before saving.
    return
}
rootConfig := LLARS_PreferencesFile()
; Case-normalize with AutoHotkey v1 StringLower (StrLower() is v2-only).
StringLower, normalizedChosen, chosenHotkey
; Do not allow two LLARS framework actions to compete for one hotkey.
for _, otherSection in LLARS_LauncherHotkeysSections()
{
    if (otherSection = chosenSection)
        continue
    previousKey := LLARS_ConfigReadFile(rootConfig, otherSection, "hotkey", "")
    if (otherSection = "Setup/Pause/Resume" && previousKey = "")
        previousKey := LLARS_ConfigReadFile(rootConfig, "Color/Coordinate/Hotkey Hotkey", "hotkey", "")
    StringLower, normalizedPrevious, previousKey
    if (previousKey != "" && normalizedPrevious = normalizedChosen)
    {
        MsgBox, 0x40030, LLARS Global Hotkeys, % "This key combination is already assigned to " . otherSection . ". Choose another key."
        return
    }
}
configBackupError := ""
if !LLARS_RunConfigBackup(A_ScriptDir, true, configBackupError)
{
    MsgBox, 0x40010, LLARS Global Hotkeys, % "Cannot protect existing configuration before editing: " . configBackupError
    return
}
if !LLARS_ConfigWriteFile(rootConfig, chosenSection, "hotkey", chosenHotkey)
{
    MsgBox, 0x40010, LLARS Global Hotkeys, Cannot save shared settings. Check Local AppData write permissions.
    return
}
LLARS_LauncherHotkeysLoad()
LLARS_LauncherHotkeysSummary()
MsgBox, 0x40040, LLARS Global Hotkeys, % chosenSection . " was updated. Restart any running script to apply the new hotkey."
return

LauncherHotkeysClose:
LauncherHotkeysGuiClose:
LauncherHotkeysGuiEscape:
Gui, LauncherHotkeys:Destroy
return
