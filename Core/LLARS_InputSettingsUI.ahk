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
Gui 21: Color, FFFFFF, FFFFFF
LLARS_VisualModalHeader("21", 500, "Input Settings")
Gui 21: Font, s10 Norm c24324A, Segoe UI
Gui 21: Add, Text, BackgroundTrans x20 y96 w460 h42 Center, AutoHotInterception (AHI) is the recommended LLARS input backend.`nStandard AutoHotkey remains available as a fallback.
Gui 21: Font, s10 Bold c24324A, Segoe UI
Gui 21: Add, Text, BackgroundTrans x20 y144 w460 h20 Center, Current Input Status
Gui 21: Add, Text, BackgroundTrans x15 y169 w470 h20 Center vInputBackendStatus
Gui 21: Add, Text, BackgroundTrans x15 y193 w470 h20 Center vInputActiveStatus
Gui 21: Add, Text, BackgroundTrans x15 y217 w470 h20 Center vInputDriverStatus
Gui 21: Add, Text, x12 y243 w476 h2 0x10
Gui 21: Font, s10 Norm c24324A, Segoe UI
Gui 21: Add, Text, BackgroundTrans x20 y254 w460 h20 vInputMouseRoute
Gui 21: Add, Text, BackgroundTrans x20 y278 w460 h20 vInputKeyboardRoute
Gui 21: Add, Text, BackgroundTrans x20 y302 w460 h20 vInputLastMouse
Gui 21: Add, Text, BackgroundTrans x20 y326 w460 h20 vInputLastKeyboard
Gui 21: Add, Text, BackgroundTrans x20 y350 w460 h20 vInputStartupTiming
Gui 21: Add, Text, BackgroundTrans x20 y374 w460 h20 vInputFallbackStatus
Gui 21: Add, Text, x12 y402 w476 h2 0x10
Gui 21: Font, s10 Bold c24324A, Segoe UI
Gui 21: Add, Button, x20 y414 w220 h31 gInputTestAHI, Test AHI
Gui 21: Add, Button, x260 y414 w220 h31 gInputEnableAHI, Enable / Repair AHI
Gui 21: Add, Button, x20 y450 w220 h31 gInputUseStandard, Use Standard AutoHotkey
Gui 21: Add, Button, x260 y450 w220 h31 gInputUninstallAHI vInputUninstallButton, Uninstall AHI / Interception
Gui 21: Add, Text, x12 y491 w476 h2 0x10
Gui 21: Add, Button, x135 y504 w230 h31 gCloseInputSettings, Close Input Settings
Gosub, RefreshInputSettings
Gui 21: Show, Center w500 h552, Input Settings
LLARS_VisualFinish("21")
return

RefreshInputSettings:
if IsFunc("LLARS_AHI_StatusSnapshot")
	inputSnapshot := LLARS_AHI_StatusSnapshot(LLARS_InputSettingsProjectRoot())
else
	inputSnapshot := {Configured:"Unknown", Active:"Unknown", Driver:"Unknown", MouseRoute:"Unknown", KeyboardRoute:"Unknown", MouseLast:"<none>", KeyboardLast:"<none>", Startup:"n/a", Fallback:"Unknown"}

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

InputUseStandard:
if IsFunc("LLARS_AHI_SetMode")
	LLARS_AHI_SetMode(LLARS_InputSettingsProjectRoot(), "standard")
if IsFunc("LLARS_AHI_DisableForProcess")
	LLARS_AHI_DisableForProcess("Standard AutoHotkey fallback selected")
MsgBox, 0x40040, LLARS Input Settings, Standard AutoHotkey fallback is selected.`n`nYou can switch back to the recommended AHI backend at any time from Input Settings.
Gosub, RefreshInputSettings
return

InputEnableAHI:
inputAHIReady := false
if IsFunc("LLARS_AHI_Enable")
	inputAHIReady := LLARS_AHI_Enable(LLARS_InputSettingsProjectRoot(), true)
if (inputAHIReady)
	MsgBox, 0x40040, LLARS Input Settings, AutoHotInterception (AHI) is enabled and ready.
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
	. "`n`nLLARS will use Standard AutoHotkey fallback until AHI is installed again."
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
