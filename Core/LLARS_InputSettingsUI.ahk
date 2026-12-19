; Shared official LLARS Input Settings GUI and handlers.
; Keep this the single UI implementation for gameplay scripts and launcher.
InputSettings:
; Shared by the gameplay Setup GUI and the root Script Selector launcher.
; Only gameplay has the Combo and hotkey-init context.
if (LLARS_InputSettingsContext != "Launcher")
{
    ; EnableHotkey belongs to gameplay scripts, not the standalone launcher.
    ; AHK v1 resolves direct calls at load time even under IsFunc(), so the
    ; optional gameplay callback must be invoked through a Func object.
    if (IsFunc("EnableHotkey"))
    {
        inputHotkeyEnabler := Func("EnableHotkey")
        inputHotkeyEnabler.Call()
    }
    Gui Combo: Hide
}
Gui 21: Destroy
Gui 21: +AlwaysOnTop +OwnDialogs +LastFound -ToolWindow +E0x40000 -caption +HwndLLARSInputSettingsGuiHwnd
LLARS_VisualPrepare("21")
Gui 21: Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
LLARS_VisualModalHeader("21", 500, "Input Settings")
Gui 21: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui 21: Font, % LLARS_ThemeFont("s10 Bold cB91C1C"), Segoe UI
Gui 21: Add, Text, BackgroundTrans x20 y96 w460 h42 Center vInputSafetyStatus, Checking AHI safety status...
Gui 21: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui 21: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui 21: Add, Text, BackgroundTrans x20 y144 w460 h20 Center, Current Input Status
Gui 21: Add, Text, BackgroundTrans x15 y169 w470 h20 Center vInputBackendStatus
Gui 21: Add, Text, BackgroundTrans x15 y193 w470 h20 Center vInputActiveStatus
Gui 21: Add, Text, BackgroundTrans x15 y217 w470 h20 Center vInputDriverStatus
Gui 21: Add, Text, x12 y243 w476 h2 0x10
Gui 21: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui 21: Add, Text, BackgroundTrans x20 y254 w460 h20 vInputMouseRoute
Gui 21: Add, Text, BackgroundTrans x20 y278 w460 h20 vInputKeyboardRoute
Gui 21: Add, Text, BackgroundTrans x20 y302 w460 h20 vInputLastMouse
Gui 21: Add, Text, BackgroundTrans x20 y326 w460 h20 vInputLastKeyboard
Gui 21: Add, Text, BackgroundTrans x20 y350 w460 h20 vInputStartupTiming
Gui 21: Add, Text, BackgroundTrans x20 y374 w460 h20 vInputFallbackStatus
Gui 21: Add, Text, x12 y402 w476 h2 0x10
Gui 21: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui 21: Add, Button, x20 y414 w220 h31 gInputTestAHI, Test AHI
Gui 21: Add, Button, x260 y414 w220 h31 gInputEnableAHI, Enable / Repair AHI
Gui 21: Add, Button, x20 y450 w220 h31 gInputUseStandard, Use Standard AutoHotkey
Gui 21: Add, Button, x260 y450 w220 h31 gInputUninstallAHI vInputUninstallButton, Uninstall AHI / Interception
Gui 21: Add, Button, x140 y491 w220 h31 gInputTestAHIDetails, View AHI Details
Gui 21: Add, Text, x12 y531 w476 h2 0x10
Gui 21: Add, Button, x135 y544 w230 h31 gCloseInputSettings, Close Input Settings
Gosub, RefreshInputSettings
Gui 21: Show, Center w500 h592, Input Settings
LLARS_VisualFinish("21")
return

RefreshInputSettings:
if IsFunc("LLARS_AHI_StatusSnapshot")
	inputSnapshot := LLARS_AHI_StatusSnapshot(LLARS_InputSettingsProjectRoot())
else
	inputSnapshot := {Configured:"Unknown", Active:"Unknown", Driver:"Unknown", MouseRoute:"Unknown", KeyboardRoute:"Unknown", MouseLast:"<none>", KeyboardLast:"<none>", Startup:"n/a", Fallback:"Unknown"}

if (IsFunc("LLARS_AHI_StandardUnconfirmed") && LLARS_AHI_StandardUnconfirmed(LLARS_InputSettingsProjectRoot()))
    inputSafetyText := "WARNING: Unconfirmed Standard setting ignored. AHI is required."
else if (IsFunc("LLARS_AHI_Mode") && LLARS_AHI_Mode(LLARS_InputSettingsProjectRoot()) = "standard")
    inputSafetyText := "CAUTION: Standard input explicitly selected. AHI is disabled."
else if (IsFunc("LLARS_AHI_IsReady") && LLARS_AHI_IsReady("mouse") && LLARS_AHI_IsReady("keyboard"))
    inputSafetyText := "AHI READY - Mouse and keyboard routes available."
else
    inputSafetyText := "AHI NOT READY - Automation blocked. Test or repair AHI below."
GuiControl, 21:, InputSafetyStatus, %inputSafetyText%
GuiControl, 21:, InputBackendStatus, % "Backend: " . inputSnapshot.Configured
GuiControl, 21:, InputActiveStatus, % "Active input: " . inputSnapshot.Active
GuiControl, 21:, InputDriverStatus, % "AHI driver: " . inputSnapshot.Driver
GuiControl, 21:, InputMouseRoute, % "Mouse route: " . inputSnapshot.MouseRoute
GuiControl, 21:, InputKeyboardRoute, % "Keyboard route: " . inputSnapshot.KeyboardRoute
GuiControl, 21:, InputLastMouse, % "Last mouse transport: " . inputSnapshot.MouseLast
GuiControl, 21:, InputLastKeyboard, % "Last keyboard transport: " . inputSnapshot.KeyboardLast
GuiControl, 21:, InputStartupTiming, % "AHI startup: " . inputSnapshot.Startup
GuiControl, 21:, InputFallbackStatus, % "Fallback state: " . inputSnapshot.Fallback

inputDriverInstalled := IsFunc("LLARS_AHI_DriverPresent") ? LLARS_AHI_DriverPresent() : false
if (inputDriverInstalled)
	GuiControl, 21:Enable, InputUninstallButton
else
	GuiControl, 21:Disable, InputUninstallButton
return

InputTestAHI:
inputTestSummary := ""
inputTestPassed := IsFunc("LLARS_AHI_SelfTest") ? LLARS_AHI_SelfTest(LLARS_InputSettingsProjectRoot(), inputTestSummary) : false
if (inputTestSummary = "")
	inputTestSummary := "AHI health test is unavailable. Open Input Settings and inspect the selected backend."
; Test AHI is observation-only. Do not send a sample gameplay click or key.
if (inputTestPassed)
	MsgBox, 0x40040, LLARS AHI Test, %inputTestSummary%
else
	MsgBox, 0x40030, LLARS AHI Test, %inputTestSummary%
Gosub, RefreshInputSettings
return

InputTestAHIDetails:
inputDetailSummary := ""
inputDetailsPassed := IsFunc("LLARS_AHI_SelfTest") ? LLARS_AHI_SelfTest(LLARS_InputSettingsProjectRoot(), inputDetailSummary, true) : false
if (inputDetailSummary = "")
    inputDetailSummary := "AHI device diagnostics are unavailable."
if (inputDetailsPassed)
    MsgBox, 0x40040, LLARS AHI Device Details, %inputDetailSummary%
else
    MsgBox, 0x40030, LLARS AHI Device Details, %inputDetailSummary%
Gosub, RefreshInputSettings
return

InputUseStandard:
standardSafetyText := "You are about to disable AHI and use Standard AutoHotkey for mouse and keyboard input."
    . "`n`nThis bypasses the AHI driver. LLARS cannot promise equivalent input behavior."
    . "`n`nThis choice is NOT required to fix an unavailable AHI route."
    . "`n`nOnly choose Yes if you deliberately intend to run without AHI. Each run will ask again."
    . "`n`nChoose No to keep AHI required and use Test AHI or Enable / Repair AHI."
MsgBox, 0x40034, LLARS - Confirm Standard Input, %standardSafetyText%
IfMsgBox, Yes
{
    standardSaved := IsFunc("LLARS_AHI_SetStandardExplicit") ? LLARS_AHI_SetStandardExplicit(LLARS_InputSettingsProjectRoot()) : false
    if (standardSaved)
    {
        if IsFunc("LLARS_AHI_DisableForProcess")
            LLARS_AHI_DisableForProcess("Standard AutoHotkey explicitly selected")
        MsgBox, 0x40030, LLARS Input Settings, Standard input explicitly selected. AHI will not be used. Every automation run will require confirmation.`n`nReturn here to re-enable AHI.
    }
    else
        MsgBox, 0x40030, LLARS Input Settings, Standard mode was NOT enabled because its confirmation could not be saved. Check that LLARS Config.ini is writable.
}
Gosub, RefreshInputSettings
return

InputEnableAHI:
inputAHIReady := false
if IsFunc("LLARS_AHI_Enable")
	inputAHIReady := LLARS_AHI_Enable(LLARS_InputSettingsProjectRoot(), true)
if (inputAHIReady)
	MsgBox, 0x40040, LLARS Input Settings, AutoHotInterception (AHI) is enabled and both input routes are ready.
else
	MsgBox, 0x40030, LLARS Input Settings, AHI could not establish both the mouse and keyboard routes.`n`nLLARS will BLOCK automation rather than silently use Standard AutoHotkey.`n`nSelect Test AHI for details. If the driver is installed but inactive, restart Windows, then reopen Input Settings.
Gosub, RefreshInputSettings
return

InputUninstallAHI:
if IsFunc("LLARS_AHI_DriverPresent") && !LLARS_AHI_DriverPresent()
{
	MsgBox, 0x40040, LLARS Input Settings, The AHI / Interception driver is not currently installed.
	Gosub, RefreshInputSettings
	return
}
confirmUninstall := "Uninstall the AHI / Interception keyboard and mouse driver from Windows?"
	. "`n`nLLARS automation will remain blocked until AHI is repaired or you explicitly opt into Standard mode."
	. "`nA Windows restart is required after uninstall to finish unloading the driver."
	. "`n`nThis is normally only needed for troubleshooting or a clean AHI reinstall."
MsgBox, 0x40034, LLARS Input Driver, %confirmUninstall%
IfMsgBox, Yes
{
	if IsFunc("LLARS_AHI_RequestUninstall")
		LLARS_AHI_RequestUninstall(LLARS_InputSettingsProjectRoot(), true, false)
}
Gosub, RefreshInputSettings
return

CloseInputSettings:
Gui 21: Destroy
if (LLARS_InputSettingsContext = "Launcher")
{
    LLARS_InputSettingsContext := ""
    Gui 1: Show
}
else if WinExist("Setup ahk_class AutoHotkeyGUI")
    Gui Combo: Show
else
    Gui 1: Show
return


; The launcher lives at the project root; gameplay scripts usually run in
; subdirectories and provide the authoritative LLARS_ROOT global.
LLARS_InputSettingsProjectRoot()
{
    global LLARS_ROOT
    if (LLARS_ROOT != "" && FileExist(LLARS_ROOT . "\LLARS Config.ini"))
        return LLARS_ROOT
    return A_ScriptDir
}
