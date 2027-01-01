; ================================================================
; |     LLARS LABEL LIBRARY     -     LLARS LABEL LIBRARY        |
; ================================================================

; Provides Escape-key shortcuts for closing the various secondary LLARS GUIs through the same close paths used by their Close buttons.
~Esc::
; The active RuneScape client is in a different process. Cancel a live
; capture before checking GUI ownership so Escape works while sampling.
if (LLARS_ConfigCaptureActive != "")
{
    GoSub, CancelConfigCapture
    Return
}
WinGet, LLARS_EscapeActivePID, PID, A
if (LLARS_EscapeActivePID != DllCall("GetCurrentProcessId"))
	Return

IfWinActive, Coordinates ahk_class AutoHotkeyGUI
{
	EnableHotkey()
	GoSub, close
}

Else IfWinActive, Timer ahk_class AutoHotkeyGUI
{
	EnableHotkey()
	LLARS_DeveloperUIAction("Timer Configuration", "Closed")
	Gui 5: Destroy
	Gui 1: Show
}

Else IfWinActive, Coordinate Verifier ahk_class AutoHotkeyGUI
{
    GoSub, LLARS_CloseCoordinateVerifier
}

Else IfWinActive, Timer Helper ahk_class AutoHotkeyGUI
{
    GoSub, LLARS_CloseTimerHelper
}

Else IfWinActive, Script Instructions ahk_class AutoHotkeyGUI
{
    GoSub, CloseInstructions
}

Else IfWinActive, Information ahk_class AutoHotkeyGUI
{
	GoSub, CloseInfo
}

Else IfWinActive, Input Settings ahk_class AutoHotkeyGUI
{
	GoSub, CloseInputSettings
}

Else IfWinActive, Timing Audit ahk_class AutoHotkeyGUI
{
	GoSub, CloseDeveloperTimingAudit
}

Else IfWinActive, Developer Mode ahk_class AutoHotkeyGUI
{
	GoSub, CloseDeveloperMode
}

Else IfWinActive, Check Setup ahk_class AutoHotkeyGUI
{
	GoSub, CloseSetupCheck
}

Else IfWinActive, Setup ahk_class AutoHotkeyGUI
{
	EnableHotkey()
	GoSub, closecombo
}

Else IfWinActive, Config Settings ahk_class AutoHotkeyGUI
{
	EnableHotkey()
	GoSub, CloseConfigSettings
}

Else IfWinActive, Colors ahk_class AutoHotkeyGUI
{
	EnableHotkey()
	GoSub, close1
}

Else IfWinActive, Hotkeys ahk_class AutoHotkeyGUI
{
	EnableHotkey()
	GoSub, close2
}

Else IfWinActive, Reset Configuration ahk_class AutoHotkeyGUI
{
	EnableHotkey()
	GoSub, CloseResetConfig
}

Else IfWinActive, Multiple Client ahk_class AutoHotkeyGUI
{
	GoSub, CloseClient
}

Else IfWinActive, No Client Detected ahk_class AutoHotkeyGUI
{
	GoSub, CloseClient
}

Else IfWinActive, Config Error ahk_class AutoHotkeyGUI
{
	GoSub, CloseError
}

Else IfWinActive, Game Not Found ahk_class AutoHotkeyGUI
{
	GoSub, CloseGNF
}

Return

; One cancellation path shared by point/rectangle/color capture. No
; coordinates, colors, or hotkeys are written when Escape is pressed.
CancelConfigCapture:
if (LLARS_ConfigCaptureActive = "")
    Return
cancelledCaptureKind := LLARS_ConfigCaptureActive
LLARS_ConfigCaptureActive := ""
LLARS_ConfigCaptureHoverHwnd := 0
LLARS_ConfigCaptureTargetHwnd := 0
LLARS_ConfigCaptureRightClickEvent := false
SetTimer, CheckClicks, Off
SetTimer, CheckClicksPixel, Off
SetTimer, CheckColorClick, Off
Gui, 11:Destroy
Gui, 11u:Destroy
Gui, 12:Destroy
Gui, 12u:Destroy
LLARS_HideCoordinatePreview()
LLARS_DeveloperUIAction(cancelledCaptureKind = "color" ? "Colors" : "Coordinates", "Closed")
Gui, 2:Destroy
LLARS_VisualRestoreMain()
EnableHotkey()
Return

; Refreshes shared LLARS hotkeys and the main GUI configuration status.
CheckLLARSConfig:
LLARS_CheckHotkeyConfig()
LLARS_UpdateConfigStatus()
return

; Developer Mode remains available independently of normal control locking.
LLARS_AlwaysOnHotkeyWatchdog:
LLARS_EnableDeveloperHotkey(LLARS_lhk5)
LLARS_TargetingObserveExternal()
return

; Updates the temporary Random Sleep countdown shown in the status area.
UpdateCountdown:
RemainingTime := EndTime - LLARS_NowMS()
if (RemainingTime > 0)
	GuiControl, 1:, State3, % RandomSleepAmountToMinutesSeconds(RemainingTime)
else
	SetTimer, UpdateCountdown, Off

return

; Formats a millisecond countdown as minutes and seconds for the GUI.
RandomSleepAmountToMinutesSeconds(time)
{
	return LLARS_TimerRemainingText(time)
}

; =========================================================================
; |     ESTIMATED TIME COUNTDOWN     -     ESTIMATED TIME COUNTDOWN       |
; =========================================================================

; The estimate timer runs every 250 ms, but its values are displayed in
; whole seconds. Avoid invalidating transparent status text four times per second.
LLARS_GUISetRemainingText(controlId, displayText)
{
    global LLARS_GUIRemainingPaintCache
    if (!IsObject(LLARS_GUIRemainingPaintCache))
        LLARS_GUIRemainingPaintCache := {}
    if (LLARS_GUIRemainingPaintCache.HasKey(controlId) && LLARS_GUIRemainingPaintCache[controlId] == displayText)
        return false
    LLARS_GUIRemainingPaintCache[controlId] := displayText
    GuiControl, 1:, %controlId%, %displayText%
    return true
}

; Updates the current-loop and full-run estimates shown by RunCount scripts.
UpdateEstimatedTime:
LLARS_UpdateEstimatedTimeNow()
return

LLARS_UpdateEstimatedTimeNow()
{
	global LLARS_RUNNING, EstCompletedLoops, EstConfiguredFirstLoopAverage
	global EstFollowingCompletedLoops, EstFollowingAverageLoopTime
	global EstConfiguredFollowingLoopAverage, EstConfiguredLoopAverage
	global EstLoopStartTick, EstRandomSleepAdjustment, EstConfiguredSleepAdjustment, EstFinalSleepActive, EstFinalSleepEndTick
	global runcount3, count, LLARS_RUN_TYPE
	if (!LLARS_RUNNING)
		return

	; Reconcile the main GUI from the same count2 that Developer Mode uses.
	; This is a cached GUI-1-only write and cannot advance script execution.
	if (LLARS_RUN_TYPE = "RunCount")
		LLARS_RunCountPaintProgress()

	if (EstCompletedLoops = 0 && EstConfiguredFirstLoopAverage > 0)
	{
		EstimatedLoopTime := EstConfiguredFirstLoopAverage
	}

	else if (EstFollowingCompletedLoops > 0 && EstFollowingAverageLoopTime > 0)
	{
		; Once real following loops exist, their measured average continuously improves the prediction for all remaining ordinary loops.
		EstimatedLoopTime := EstFollowingAverageLoopTime
	}

	else if (EstConfiguredFollowingLoopAverage > 0)
	{
		EstimatedLoopTime := EstConfiguredFollowingLoopAverage
	}

	else if (EstConfiguredLoopAverage > 0)
	{
		EstimatedLoopTime := EstConfiguredLoopAverage
	}

	else
	{
		LLARS_GUISetRemainingText("EstLoopRemaining", "Calculating")
		LLARS_GUISetRemainingText("EstRunRemaining", "Calculating")
		return
	}

	if (EstLoopStartTick > 0)
	{
		ElapsedLoopTime := LLARS_NowMS() - EstLoopStartTick
		PredictiveLoopRemainingTime := EstimatedLoopTime + EstRandomSleepAdjustment + EstConfiguredSleepAdjustment - ElapsedLoopTime
	}

	else
	{
		PredictiveLoopRemainingTime := EstimatedLoopTime + EstRandomSleepAdjustment + EstConfiguredSleepAdjustment
	}

	if (PredictiveLoopRemainingTime < 0)
		PredictiveLoopRemainingTime := 0
	if (EstFinalSleepActive && EstFinalSleepEndTick > 0)
		EstLoopRemainingTime := EstFinalSleepEndTick - LLARS_NowMS()
	else
		EstLoopRemainingTime := PredictiveLoopRemainingTime
	if (EstLoopRemainingTime < 0)
		EstLoopRemainingTime := 0
	EstLoopTotalSeconds := Floor(EstLoopRemainingTime / 1000)
	EstLoopHours := Floor(EstLoopTotalSeconds / 3600)
	EstLoopMinutes := Floor(Mod(EstLoopTotalSeconds, 3600) / 60)
	EstLoopSeconds := Mod(EstLoopTotalSeconds, 60)
	EstLoopDisplay := EstLoopHours "h " EstLoopMinutes "m " EstLoopSeconds "s"
	LLARS_GUISetRemainingText("EstLoopRemaining", EstLoopDisplay)
	if (EstFollowingCompletedLoops > 0 && EstFollowingAverageLoopTime > 0)
		FutureLoopTime := EstFollowingAverageLoopTime
	else if (EstConfiguredFollowingLoopAverage > 0)
		FutureLoopTime := EstConfiguredFollowingLoopAverage
	else
		FutureLoopTime := EstimatedLoopTime

	if (EstLoopStartTick > 0)
		LoopsRemaining := runcount3 - count
	else
		LoopsRemaining := runcount3
	if (LoopsRemaining < 0)
		LoopsRemaining := 0
	if (EstLoopStartTick > 0)
		EstRunRemainingTime := EstLoopRemainingTime + (LoopsRemaining * FutureLoopTime)
	else if (LoopsRemaining > 0)
		EstRunRemainingTime := EstimatedLoopTime + ((LoopsRemaining - 1) * FutureLoopTime)
	else
		EstRunRemainingTime := 0
	if (EstRunRemainingTime < 0)
		EstRunRemainingTime := 0
	EstRunTotalSeconds := Floor(EstRunRemainingTime / 1000)
	EstRunHours := Floor(EstRunTotalSeconds / 3600)
	EstRunMinutes := Floor(Mod(EstRunTotalSeconds, 3600) / 60)
	EstRunSeconds := Mod(EstRunTotalSeconds, 60)
	EstRunDisplay := EstRunHours "h " EstRunMinutes "m " EstRunSeconds "s"
	LLARS_GUISetRemainingText("EstRunRemaining", EstRunDisplay)
}

; =====================================================================
; |     SETUP GUI     -     SETUP GUI     -     SETUP GUI             |
; =====================================================================

; Opens the shared Setup window for script/input setup controls. Mechanical
; script capabilities come from the same Config.ini-derived object used by the
; Selector and preflight. Global LLARS Hotkeys remain available for every script.
Combo:
LLARS_DeveloperHotkey("Setup")
Gui 1: Hide
DisableHotkey()
Menu, Tray, NoIcon
Gui Combo: Destroy
Gui Combo: +LastFound +OwnDialogs +AlwaysOnTop +HwndLLARSSetupGuiHwnd
LLARS_VisualPrepare("Combo")
setupCaps := LLARS_GetScriptCapabilities()
; All setup actions stay on this window, grouped by purpose.
LLARS_VisualModalHeader("Combo", 480, "Setup")
Gui Combo: Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
Gui Combo: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui Combo: Add, Text, x20 y90 w440 h22 Center BackgroundTrans, Script Setup
Gui Combo: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Combo: Add, Button, x20 y117 w210 h35 gColor vSetupColorsButton, Colors
if (!setupCaps.Colors)
    GuiControl, Combo:Disable, SetupColorsButton
Gui Combo: Add, Button, x250 y117 w210 h35 gCoordinates vSetupCoordinatesButton, Coordinates
if (!setupCaps.Coordinates)
    GuiControl, Combo:Disable, SetupCoordinatesButton
Gui Combo: Add, Button, x20 y159 w210 h35 gHotkey vSetupHotkeysButton, Hotkeys
Gui Combo: Add, Button, x250 y159 w210 h35 gLLARS_CustomComboTimer vSetupTimerButton, Timer
if (!setupCaps.Timer)
    GuiControl, Combo:Disable, SetupTimerButton
Gui Combo: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui Combo: Add, Text, x20 y220 w440 h22 Center BackgroundTrans, Settings
Gui Combo: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Combo: Add, Button, x20 y247 w210 h35 gCheckSetup, Check Setup
Gui Combo: Add, Button, x250 y247 w210 h35 gLLARS_SetupHeaderStyle, Header Style
Gui Combo: Add, Button, x20 y289 w210 h35 gInputSettings, Input Settings
Gui Combo: Add, Button, x250 y289 w210 h35 gSetupOpenScriptConfig vSetupScriptConfigButton, Script Config
if (!setupCaps.ScriptConfig)
    GuiControl, Combo:Disable, SetupScriptConfigButton
Gui Combo: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui Combo: Add, Text, x20 y350 w440 h22 Center BackgroundTrans, Helpers
Gui Combo: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Combo: Add, Button, x20 y377 w210 h35 gLLARS_OpenCoordinateVerifier, Coordinate Verifier
Gui Combo: Add, Button, x250 y377 w210 h35 gLLARS_OpenTimerHelper, Timer Helper
; Keep each Helpers row balanced. When Watchdog is available, Help Center
; is the odd fifth option, centered below Window Targeting and Watchdog.
; Without Watchdog, Window Targeting and Help Center share an even row.
if (LLARS_WatchdogHasProfile())
{
    Gui Combo: Add, Button, x20 y419 w210 h33 gLLARS_OpenWindowTargeting, Window Targeting
    Gui Combo: Add, Button, x250 y419 w210 h33 gLLARS_OpenWatchdog, Watchdog
    Gui Combo: Add, Button, x135 y467 w210 h33 gLLARS_ScriptSetupHelp, Help Center
    setupCloseY := 515
}
else
{
    Gui Combo: Add, Button, x20 y419 w210 h33 gLLARS_OpenWindowTargeting, Window Targeting
    Gui Combo: Add, Button, x250 y419 w210 h33 gLLARS_ScriptSetupHelp, Help Center
    setupCloseY := 467
}
; Close Setup always has a centered bottom row of its own, not a helper pair.
setupHeight := setupCloseY + 48
Gui Combo: Add, Button, % "x135 y" . setupCloseY . " w210 h33 gCloseCombo", Close Setup
Gui Combo: -ToolWindow +E0x40000
Gui Combo: -caption
Gui Combo: Show, % "Center w480 h" . setupHeight, Setup
LLARS_VisualFinish("Combo")
LLARS_DeveloperUIAction("Setup")
return

; Installation-wide runtime target selector; Setup writes the shared settings.
LLARS_OpenWindowTargeting:
LLARS_TargetingShow()
return

LLARS_TargetingModeChanged:
LLARS_TargetingUpdateEdit()
return

LLARS_TargetingSaveButton:
LLARS_TargetingSave()
return

LLARS_TargetingCloseButton:
TargetingGuiClose:
TargetingGuiEscape:
Gui, Targeting:Destroy
return

; Watchdog profile setup is read-only; importing is performed inside RuneScape.
LLARS_OpenWatchdog:
LLARS_WatchdogShow()
return

LLARS_WatchdogCopyButton:
LLARS_WatchdogCopy()
return

LLARS_WatchdogCloseButton:
WatchdogGuiClose:
WatchdogGuiEscape:
Gui, Watchdog:Destroy
LLARSWatchdogProfileContent := ""
Gui, Combo:Show
return

; The same Header Appearance panel is available from the Setup menu.
; Its preview is isolated from the current script session.
LLARS_SetupHeaderStyle:
LLARS_HeaderPrefsShow("Combo")
return

HeaderPrefsPrevious:
headerCatalog := LLARS_VisualHeaderCatalog()
if (headerCatalog.Length())
{
    LLARSHeaderPrefsIndex := (LLARSHeaderPrefsIndex <= 1) ? headerCatalog.Length() : LLARSHeaderPrefsIndex - 1
    LLARS_HeaderPrefsPreviewChosen()
}
return

HeaderPrefsNext:
headerCatalog := LLARS_VisualHeaderCatalog()
if (headerCatalog.Length())
{
    LLARSHeaderPrefsIndex := Mod(LLARSHeaderPrefsIndex, headerCatalog.Length()) + 1
    LLARS_HeaderPrefsPreviewChosen()
}
return

HeaderPrefsSave:
GuiControlGet, headerMode, HeaderPrefs:, LLARSHeaderPrefsMode
StringLower, headerMode, headerMode
headerItems := LLARS_VisualHeaderCatalog()
if (LLARSHeaderPrefsIndex < 1 || LLARSHeaderPrefsIndex > headerItems.Length())
{
    Gui, HeaderPrefs:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, 262192, Header Appearance, The selected header is unavailable. Please reopen Header Style.
    return
}
headerName := headerItems[LLARSHeaderPrefsIndex].Id
if !LLARS_VisualHeaderSavePreferences(headerMode, headerName, preferenceError)
{
    Gui, HeaderPrefs:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, 262192, Header Appearance, %preferenceError%
    return
}
Gui, HeaderPrefs:Destroy
Gui, Combo:Default
Gui, +OwnDialogs +AlwaysOnTop
MsgBox, 262208, Header Appearance, Preference saved. Your active session keeps its current header; the next launch uses the new setting.
return

HeaderPrefsCancel:
HeaderPrefsGuiClose:
HeaderPrefsGuiEscape:
Gui, HeaderPrefs:Destroy
return

; Opens the local script Config.ini without changing the active Setup window.
SetupOpenScriptConfig:
if FileExist(LLARS_SCRIPT_DIR . "\Config.ini")
	Run, %LLARS_SCRIPT_DIR%\Config.ini
return

; Runs the shared setup preflight and shows the actionable result window.
CheckSetup:
Gui Combo: Hide
LLARS_ShowSetupPreflight()
return

; Opens the same Config.ini-driven timer editor from Setup, Checklist and Instructions.
LLARS_CustomComboTimer:
LLARS_TimerSetupShow()
return

; Returns from Setup to the main LLARS window.
closecombo:
Gui, Targeting:Destroy
Gui, Watchdog:Destroy
LLARSWatchdogProfileContent := ""
LLARS_DeveloperUIAction("Setup", "Closed")
Gui Combo: Destroy
Gui SetupCheck: Destroy
Gui 1: Show
EnableHotkey()
return

; Returns from Check Setup to the shared Setup window.
CloseSetupCheck:
Gui SetupCheck: Destroy
Gui Combo: Show
return

; Opens the matching setup editor after the blocked-Start warning is dismissed.
LLARS_ConfigRepairOpen:
SetTimer, LLARS_ConfigRepairOpen, Off
repairKind := LLARS_ConfigRepairKind
repairSection := LLARS_ConfigRepairSection
LLARS_ConfigRepairKind := ""
LLARS_ConfigRepairSection := ""
if (repairKind = "color")
{
    GoSub, Color
    LLARS_SetupFocusSection("Colors", repairSection)
}
else if (repairKind = "coordinate")
{
    GoSub, Coordinates
    ; Focus the correct section, but never start an in-game capture automatically.
    LLARS_SetupFocusSection("Coordinates", repairSection)
}
else if (repairKind = "hotkey")
{
    GoSub, Hotkey
    if (LLARS_SetupFocusSection("Hotkeys", repairSection))
        GoSub, DropDownChanged2
}
else if (repairKind = "timer")
{
    GoSub, LLARS_CustomComboTimer
    LLARS_SetupFocusSection("Timer", repairSection)
}
else
    GoSub, Combo
return

; Move through every exact-field issue without losing the issue-to-editor mapping.
; Each redraw refreshes preflight and clamps the page when values were fixed.
SetupCheckPreviousPage:
LLARS_ShowSetupPreflight(LLARS_SETUP_PREFLIGHT_PAGE - 1)
return

SetupCheckNextPage:
LLARS_ShowSetupPreflight(LLARS_SETUP_PREFLIGHT_PAGE + 1)
return

; An issue's Edit action navigates to the exact section in its existing editor.
; Selection alone never begins coordinate/color capture or writes an INI.
SetupCheckEditIssue:
; Four fixed global GUI control variables are reused on each page.
; Convert the displayed row to the actual FieldIssues index.
if (!RegExMatch(A_GuiControl, "^SetupCheckIssue([1-4])$", issueMatch))
    return
issueRow := issueMatch1 + 0
issueNumber := (LLARS_SETUP_PREFLIGHT_PAGE - 1) * 4 + issueRow
if (!IsObject(LLARS_SETUP_PREFLIGHT) || !IsObject(LLARS_SETUP_PREFLIGHT.FieldIssues)
    || issueNumber < 1 || issueNumber > LLARS_SETUP_PREFLIGHT.FieldIssues.Length())
    return
issue := LLARS_SETUP_PREFLIGHT.FieldIssues[issueNumber]
issueCategory := issue.Category
issueSection := issue.Section
Gui SetupCheck: Destroy
if (issueCategory = "Hotkeys")
{
    GoSub, Hotkey
    if (LLARS_SetupFocusSection("Hotkeys", issueSection))
        GoSub, DropDownChanged2
}
else if (issueCategory = "Coordinates")
{
    GoSub, Coordinates
    LLARS_SetupFocusSection("Coordinates", issueSection)
}
else if (issueCategory = "Colors")
{
    GoSub, Color
    LLARS_SetupFocusSection("Colors", issueSection)
}
else if (issueCategory = "Timer")
{
    GoSub, LLARS_CustomComboTimer
    LLARS_SetupFocusSection("Timer", issueSection)
}
else
    GoSub, Combo
return

; Find the exact dropdown index rather than ChooseString's prefix match, so
; [Bank] cannot be mistaken for [Bank Prime] or another longer section.
; A missing or changed section fails closed without triggering capture or saving.
LLARS_SetupFocusSection(category, section)
{
    global LLARS_TIMER_SECTIONS, sectionList
    if (section = "")
        return false
    if (category = "Hotkeys" && section = "Color/Coordinate/Hotkey Hotkey")
        section := "Setup/Pause/Resume"
    if (category = "Hotkeys" || category = "Coordinates" || category = "Colors")
    {
        matchedIndex := 0
        choices := StrSplit(sectionList, "|")
        for index, candidate in choices
        {
            if (Trim(candidate) = section)
            {
                matchedIndex := index
                break
            }
        }
        if (!matchedIndex)
            return false
        if (category = "Hotkeys")
        {
            GuiControl, 3:Choose, SectionList, %matchedIndex%
            GuiControlGet, chosen, 3:, SectionList
            if (chosen != section)
                return false
            GuiControl, 3:Focus, SectionList
        }
        else
        {
            GuiControl, 2:Choose, SectionList, %matchedIndex%
            GuiControlGet, chosen, 2:, SectionList
            if (chosen != section)
                return false
            GuiControl, 2:Focus, SectionList
        }
        return true
    }
    if (category = "Timer" && IsObject(LLARS_TIMER_SECTIONS))
    {
        for index, timerSection in LLARS_TIMER_SECTIONS
        {
            if (timerSection != section)
                continue
            GuiControl, TimerSetup:Choose, LLARSTimerSelection, %index%
            LLARS_TimerSetupLoadSelected()
            GuiControl, TimerSetup:Focus, LLARSTimerMin
            return true
        }
    }
    return false
}

; Action buttons from the preflight result reuse the existing editors.
SetupCheckHotkeys:
Gui SetupCheck: Destroy
GoSub, Hotkey
return

SetupCheckCoordinates:
Gui SetupCheck: Destroy
GoSub, Coordinates
return

SetupCheckColors:
Gui SetupCheck: Destroy
GoSub, Color
return

SetupCheckTimer:
Gui SetupCheck: Destroy
GoSub, LLARS_CustomComboTimer
return

TimerSetupChoose:
LLARS_TimerSetupLoadSelected()
return

TimerSetupSave:
LLARS_TimerSetupSaveSelected()
return

TimerSetupGuiClose:
TimerSetupGuiEscape:
TimerSetupClose:
LLARS_TimerSetupClose()
return

SetupCheckInput:
Gui SetupCheck: Destroy
GoSub, InputSettings
return

; Main Setup Status rows are quick-open links whenever that capability belongs
; to the active script. Ready rows stay clickable for fast edits; Not Required
; rows are inert so users cannot enter script-inactive setup surfaces by mistake.
SetupStatusHotkeys:
LLARS_UpdateConfigStatus()
if LLARS_SetupItemIsAvailable("Hotkeys")
	GoSub, Hotkey
return

SetupStatusCoordinates:
LLARS_UpdateConfigStatus()
if LLARS_SetupItemIsAvailable("Coordinates")
	GoSub, Coordinates
return

SetupStatusColors:
LLARS_UpdateConfigStatus()
if LLARS_SetupItemIsAvailable("Colors")
	GoSub, Color
return

SetupStatusTimer:
LLARS_UpdateConfigStatus()
if LLARS_SetupItemIsAvailable("Timer")
	GoSub, LLARS_CustomComboTimer
return

SetupStatusScriptConfig:
LLARS_UpdateConfigStatus()
if LLARS_SetupItemIsAvailable("Script Config")
{
	if FileExist(LLARS_SCRIPT_DIR . "\Config.ini")
		GoSub, SetupOpenScriptConfig
	else
		MsgBox, 262192, LLARS Setup, The required script Config.ini is missing.`n`nRe-extract or redownload the complete LLARS package.
}
return

; =====================================================================
; |     CONFIG SETTINGS GUI     -     CONFIG SETTINGS GUI              |
; =====================================================================

; Keeps file/backup/reset operations separate from gameplay setup.
ConfigSettings:
LLARS_DeveloperHotkey("Config Settings")
LLARS_MainSavePosition()
Gui 1: Hide
DisableHotkey()
Gui ConfigSettings: Destroy
Gui ConfigSettings: +LastFound +OwnDialogs +AlwaysOnTop +HwndLLARSSettingsGuiHwnd
LLARS_VisualPrepare("ConfigSettings")
settingsLayout := LLARS_VisualCompactStackLayout(7, 320)
LLARS_VisualModalHeader("ConfigSettings", settingsLayout.width, "Config Settings")
LLARS_VisualCompactStackCard("ConfigSettings", settingsLayout)
Gui ConfigSettings: Add, Button, % "x" . settingsLayout.buttonX . " y" . settingsLayout.buttonY . " w" . settingsLayout.buttonW . " h" . settingsLayout.buttonH . " gInfoBackupConfig", Backup Config
Gui ConfigSettings: Add, Button, % "x" . settingsLayout.buttonX . " y" . (settingsLayout.buttonY+settingsLayout.step) . " w" . settingsLayout.buttonW . " h" . settingsLayout.buttonH . " gInfoLLARS", Shared Settings
Gui ConfigSettings: Add, Button, % "x" . settingsLayout.buttonX . " y" . (settingsLayout.buttonY+2*settingsLayout.step) . " w" . settingsLayout.buttonW . " h" . settingsLayout.buttonH . " gResetConfig", Reset Config
Gui ConfigSettings: Add, Button, % "x" . settingsLayout.buttonX . " y" . (settingsLayout.buttonY+3*settingsLayout.step) . " w" . settingsLayout.buttonW . " h" . settingsLayout.buttonH . " gInfoRestoreConfig", Restore Config
Gui ConfigSettings: Add, Button, % "x" . settingsLayout.buttonX . " y" . (settingsLayout.buttonY+4*settingsLayout.step) . " w" . settingsLayout.buttonW . " h" . settingsLayout.buttonH . " gInfoConfig vConfigSettingsScriptButton", Script Config
if !FileExist(LLARS_SCRIPT_DIR . "\Config.ini")
    GuiControl, ConfigSettings:Disable, ConfigSettingsScriptButton
Gui ConfigSettings: Add, Button, % "x" . settingsLayout.buttonX . " y" . (settingsLayout.buttonY+5*settingsLayout.step) . " w" . settingsLayout.buttonW . " h" . settingsLayout.buttonH . " gLLARS_OpenScriptBackups vLLARSSavedConfigButton", Saved Configurations
if !FileExist(LLARS_SCRIPT_DIR . "\Config.ini")
    GuiControl, ConfigSettings:Disable, LLARSSavedConfigButton
Gui ConfigSettings: Add, Button, % "x" . settingsLayout.buttonX . " y" . settingsLayout.footerButtonY . " w" . settingsLayout.buttonW . " h" . settingsLayout.buttonH . " gCloseConfigSettings", Close Config Settings
Gui ConfigSettings: -ToolWindow +E0x40000
Gui ConfigSettings: -caption
Gui ConfigSettings: Show, % "Center w" . settingsLayout.width . " h" . settingsLayout.height, Config Settings
LLARS_VisualFinish("ConfigSettings")
LLARS_DeveloperUIAction("Config Settings")
return

CloseConfigSettings:
LLARS_DeveloperUIAction("Config Settings", "Closed")
Gui ConfigSettings: Destroy
Gui 1: Show
EnableHotkey()
return

; Offer review only once per opening, and never apply a configuration automatically.
LLARS_ScriptBackupOfferRecovery:
if (LLARS_RUNNING || LLARS_CONTROLS_LOCKED || LLARS_DISABLE_SCRIPT_CONFIG)
    return
LLARSScriptBackupPreferred := LLARS_ScriptBackupRecoveryCandidate()
if (LLARSScriptBackupPreferred = "")
    return
DisableHotkey()
Gui 1: +OwnDialogs
MsgBox, 262180, Saved Configuration Found, LLARS found a saved configuration for this script in Local AppData. Your current settings are unconfigured.`n`nWould you like to review a saved copy and choose whether to restore it?`n`nNothing will be changed without your approval.
IfMsgBox, Yes
{
    Gosub, ConfigSettings
    Gosub, LLARS_OpenScriptBackups
}
else
{
    LLARSScriptBackupPreferred := ""
    EnableHotkey()
}
return

; Saved configurations are scoped to the currently open script folder.
LLARS_OpenScriptBackups:
LLARS_ScriptBackupFlush()
LLARS_ScriptBackupCapture(false)
Gui ConfigSettings: Hide
Gui ScriptBackups: Destroy
Gui ScriptBackups: +AlwaysOnTop +OwnDialogs +HwndLLARSScriptBackupsHwnd
LLARS_VisualPrepare("ScriptBackups")
LLARS_VisualModalHeader("ScriptBackups", 760, "Saved Configurations")
LLARS_VisualCard("ScriptBackups", 14, 85, 732, 104)
Gui ScriptBackups: Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
Gui ScriptBackups: Add, Text, x29 y97 w699 h24 BackgroundTrans, % LLARS_DisplayScriptName()
Gui ScriptBackups: Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
Gui ScriptBackups: Add, Text, x29 y124 w699 h53 BackgroundTrans, Modified configurations are saved across releases. Select an earlier copy to compare with the current settings before choosing what to restore.
LLARS_VisualCard("ScriptBackups", 14, 200, 732, 278)
Gui ScriptBackups: Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
Gui ScriptBackups: Add, Text, x29 y211 w250 h20 BackgroundTrans, Saved copies
Gui ScriptBackups: Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
Gui ScriptBackups: Add, Checkbox, x487 y209 w244 h24 BackgroundTrans vLLARSScriptBackupShowFactory gLLARS_ScriptBackupRefresh, Show factory copies
Gui ScriptBackups: Add, ListView, x29 y240 w702 h180 -Multi NoSortHdr AltSubmit vLLARSScriptBackupList gLLARS_ScriptBackupSelect, Name|Copy|File modified|Status
Gui ScriptBackups: Add, Text, x29 y430 w702 h36 vLLARSScriptBackupStatus BackgroundTrans, Select a saved configuration.
Gui ScriptBackups: Add, Button, x29 y492 w226 h38 vLLARSScriptBackupViewButton gLLARS_ScriptBackupViewSelected Disabled, View and compare
Gui ScriptBackups: Add, Button, x267 y492 w226 h38 vLLARSScriptBackupRenameButton gLLARS_ScriptBackupRenameSelected Disabled, Rename selected
Gui ScriptBackups: Add, Button, x505 y492 w226 h38 vLLARSScriptBackupRestoreButton gLLARS_ScriptBackupRestoreSelected Disabled, Restore selected
Gui ScriptBackups: Add, Button, x29 y540 w346 h36 gLLARS_ScriptBackupSaveCurrent, Save current backup
Gui ScriptBackups: Add, Button, x385 y540 w346 h36 gLLARS_ScriptBackupOpenFolder, Open backup folder
Gui ScriptBackups: Add, Button, x287 y588 w186 h36 gLLARS_CloseScriptBackups, Close
Gui ScriptBackups: Show, w760 h638 Center, Saved Configurations
Gosub, LLARS_ScriptBackupRefresh
LLARS_VisualFinish("ScriptBackups")
return

LLARS_ScriptBackupRefresh:
Gui ScriptBackups: Default
GuiControlGet, showFactory, ScriptBackups:, LLARSScriptBackupShowFactory
Gui, ListView, LLARSScriptBackupList
LV_Delete()
LLARSScriptBackupRows := [], LLARSScriptBackupDigests := []
LLARSScriptBackupCurrentDigest := ""
LLARSScriptBackupHidden := 0
LLARSScriptBackupPaths := LLARS_ScriptBackupPaths()
if IsObject(LLARSScriptBackupPaths)
{
    LLARSScriptBackupCurrentDigest := LLARS_ScriptBackupDigest(LLARSScriptBackupPaths.Local)
    if LLARS_ScriptBackupValid(LLARSScriptBackupPaths.Latest)
    {
        savedPath := LLARSScriptBackupPaths.Latest
        savedKind := "Latest backup"
        Gosub, LLARS_ScriptBackupAddRow
    }
    savedNames := ""
    Loop, Files, % LLARSScriptBackupPaths.History . "\*.ini", F
        if (LLARS_ScriptBackupHistoryName(A_LoopFileName) && LLARS_ScriptBackupValid(A_LoopFileFullPath))
            savedNames .= A_LoopFileName . "`n"
    Sort, savedNames, R
    Loop, Parse, savedNames, `n, `r
    {
        if (A_LoopField = "")
            continue
        savedPath := LLARSScriptBackupPaths.History . "\" . A_LoopField
        savedKind := "Saved version"
        Gosub, LLARS_ScriptBackupAddRow
    }
}
LV_ModifyCol(1, 208)
LV_ModifyCol(2, 106)
LV_ModifyCol(3, 166)
LV_ModifyCol(4, 196)
GuiControl, ScriptBackups:Disable, LLARSScriptBackupRenameButton
GuiControl, ScriptBackups:Disable, LLARSScriptBackupViewButton
GuiControl, ScriptBackups:Disable, LLARSScriptBackupRestoreButton
if (LLARSScriptBackupRows.Length())
{
    selectIndex := 1
    if (LLARSScriptBackupPreferred != "")
    {
        for rowIndex, rowPath in LLARSScriptBackupRows
            if (rowPath = LLARSScriptBackupPreferred)
            {
                selectIndex := rowIndex
                break
            }
    }
    LLARSScriptBackupPreferred := ""
    LV_Modify(selectIndex, "Select Focus Vis")
    Gosub, LLARS_ScriptBackupSelect
}
else if (LLARSScriptBackupHidden)
    GuiControl, ScriptBackups:, LLARSScriptBackupStatus, No modified backups. Select Show factory copies to review older default copies.
else
    GuiControl, ScriptBackups:, LLARSScriptBackupStatus, No saved copies yet. Modified settings will be saved automatically.
return

LLARS_ScriptBackupAddRow:
savedFactory := LLARS_ScriptBackupFactory(LLARSScriptBackupPaths, savedPath)
if (savedFactory = 1 && !showFactory)
{
    LLARSScriptBackupHidden++
    return
}
FileGetTime, savedTime, %savedPath%, M
FormatTime, savedDate, %savedTime%, yyyy-MM-dd HH:mm:ss
savedStatus := LLARS_ScriptBackupSame(savedPath, LLARSScriptBackupPaths.Local) ? "Matches current" : "Different from current"
if (savedFactory = 1)
    savedStatus := "Unconfigured / " . savedStatus
savedDigest := LLARS_ScriptBackupDigest(savedPath)
if (savedDigest = "")
    return
LLARSScriptBackupRows.Push(savedPath)
LLARSScriptBackupDigests.Push(savedDigest)
savedLabel := LLARS_ScriptBackupName(LLARSScriptBackupPaths, savedPath, savedDigest)
LV_Add("", savedLabel = "" ? "(Unnamed)" : savedLabel, savedKind, savedDate, savedStatus)
return

LLARS_ScriptBackupSelect:
Gui ScriptBackups: Default
Gui, ListView, LLARSScriptBackupList
savedIndex := LV_GetNext()
if (!savedIndex || !LLARSScriptBackupRows.HasKey(savedIndex))
{
    GuiControl, ScriptBackups:Disable, LLARSScriptBackupRenameButton
    GuiControl, ScriptBackups:Disable, LLARSScriptBackupViewButton
    GuiControl, ScriptBackups:Disable, LLARSScriptBackupRestoreButton
    return
}
savedPath := LLARSScriptBackupRows[savedIndex]
GuiControl, ScriptBackups:Enable, LLARSScriptBackupViewButton
GuiControl, ScriptBackups:Enable, LLARSScriptBackupRenameButton
savedChanges := LLARS_ScriptBackupChanges(LLARSScriptBackupPaths.Local, savedPath)
if (!IsObject(savedChanges))
{
    GuiControl, ScriptBackups:, LLARSScriptBackupStatus, Current or saved INI could not be compared. View the selected copy to inspect it.
    GuiControl, ScriptBackups:Disable, LLARSScriptBackupRestoreButton
}
else if (!savedChanges.Length())
{
    GuiControl, ScriptBackups:, LLARSScriptBackupStatus, No compatible values differ. View and compare to inspect the saved copy.
    GuiControl, ScriptBackups:Disable, LLARSScriptBackupRestoreButton
}
else
{
    GuiControl, ScriptBackups:, LLARSScriptBackupStatus, % savedChanges.Length() . " compatible value(s) differ. View and compare before restoring."
    GuiControl, ScriptBackups:Enable, LLARSScriptBackupRestoreButton
}
return

LLARS_ScriptBackupSaveCurrent:
Gui ScriptBackups: +OwnDialogs
if LLARS_ScriptBackupCapture(true, "", "", true)
{
    LLARS_ScriptBackupPending := false
    ; An explicitly saved default remains accessible through the factory filter.
    if (IsObject(LLARSScriptBackupPaths) && LLARS_ScriptBackupFactory(LLARSScriptBackupPaths, LLARSScriptBackupPaths.Local) = 1)
        GuiControl, ScriptBackups:, LLARSScriptBackupShowFactory, 1
    Gosub, LLARS_ScriptBackupRefresh
    GuiControl, ScriptBackups:, LLARSScriptBackupStatus, Current configuration saved. Earlier distinct copies have been retained.
}
else
    MsgBox, 262192, Script Config Backup, The backup could not be saved. Check Local AppData permissions and the current Config.ini.
return

LLARS_ScriptBackupRenameSelected:
Gui ScriptBackups: Default
Gui, ListView, LLARSScriptBackupList
savedIndex := LV_GetNext()
if (!savedIndex || !LLARSScriptBackupRows.HasKey(savedIndex) || !IsObject(LLARSScriptBackupPaths))
    return
renamePath := LLARSScriptBackupRows[savedIndex]
renameDigest := LLARSScriptBackupDigests[savedIndex]
if (renameDigest = "" || LLARS_ScriptBackupDigest(renamePath) != renameDigest)
{
    MsgBox, 262192, Rename Saved Configuration, The selected configuration could not be read. Refresh the list and try again.
    return
}
oldName := LLARS_ScriptBackupName(LLARSScriptBackupPaths, renamePath, renameDigest)
Gui ScriptBackups: +OwnDialogs
InputBox, newName, Rename Saved Configuration, Give this configuration a descriptive name (up to 80 characters). Leave blank to remove the name.,, 440, 170,,,,, %oldName%
if ErrorLevel
    return
if (StrLen(Trim(newName)) > 80 || RegExMatch(newName, "[\x00-\x1F]"))
{
    MsgBox, 262192, Rename Saved Configuration, Use a single-line name of no more than 80 characters.
    return
}
if !LLARS_ScriptBackupSetName(renamePath, renameDigest, newName)
{
    MsgBox, 262192, Rename Saved Configuration, The name could not be saved. The selected copy may have changed; refresh the list and try again.
    return
}
LLARSScriptBackupPreferred := renamePath
Gosub, LLARS_ScriptBackupRefresh
return

LLARS_ScriptBackupViewSelected:
Gui ScriptBackups: Default
Gui, ListView, LLARSScriptBackupList
savedIndex := LV_GetNext()
if (!savedIndex || !LLARSScriptBackupRows.HasKey(savedIndex) || !IsObject(LLARSScriptBackupPaths))
    return
previewPath := LLARSScriptBackupRows[savedIndex]
if (!LLARS_ScriptBackupSelectionAllowed(LLARSScriptBackupPaths, previewPath)
    || LLARS_ScriptBackupDigest(previewPath) != LLARSScriptBackupDigests[savedIndex]
    || LLARS_ScriptBackupDigest(LLARSScriptBackupPaths.Local) != LLARSScriptBackupCurrentDigest)
{
    MsgBox, 262192, Compare Configurations, A configuration changed. The list will refresh; select the copy again.
    Gosub, LLARS_ScriptBackupRefresh
    return
}
LV_GetText(previewName, savedIndex, 1)
LV_GetText(previewKind, savedIndex, 2)
LV_GetText(previewDate, savedIndex, 3)
LLARSScriptBackupComparison := LLARS_ScriptBackupCompare(LLARSScriptBackupPaths.Local, previewPath)
FileRead, LLARSScriptBackupSavedText, %previewPath%
if ErrorLevel
    LLARSScriptBackupSavedText := "The saved file could not be read."
if LLARS_ScriptBackupValid(LLARSScriptBackupPaths.Local)
{
    FileRead, LLARSScriptBackupCurrentText, % LLARSScriptBackupPaths.Local
    if ErrorLevel
        LLARSScriptBackupCurrentText := "The current file could not be read."
}
else
    LLARSScriptBackupCurrentText := "The current file is unavailable or invalid."
if (LLARS_ScriptBackupDigest(previewPath) != LLARSScriptBackupDigests[savedIndex]
    || LLARS_ScriptBackupDigest(LLARSScriptBackupPaths.Local) != LLARSScriptBackupCurrentDigest)
{
    MsgBox, 262192, Compare Configurations, A configuration changed while it was being read. The list will refresh.
    Gosub, LLARS_ScriptBackupRefresh
    return
}
Gui ScriptBackups: Hide
Gui ScriptBackupPreview: Destroy
Gui ScriptBackupPreview: +AlwaysOnTop +OwnDialogs
LLARS_VisualPrepare("ScriptBackupPreview")
LLARS_VisualModalHeader("ScriptBackupPreview", 840, "Compare configurations")
LLARS_VisualCard("ScriptBackupPreview", 14, 85, 812, 108)
Gui ScriptBackupPreview: Font, % LLARS_ThemeFont("s12 Bold"), Segoe UI
Gui ScriptBackupPreview: Add, Text, x29 y95 w782 h24 BackgroundTrans, % LLARS_DisplayScriptName()
Gui ScriptBackupPreview: Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
Gui ScriptBackupPreview: Add, Text, x29 y122 w782 h20 BackgroundTrans, % previewName . "  /  " . previewKind . "  /  " . previewDate
Gui ScriptBackupPreview: Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
previewSummary := IsObject(LLARSScriptBackupComparison) ? LLARSScriptBackupComparison.Changes.Length() . " to restore   /   " . LLARSScriptBackupComparison.Unchanged . " unchanged   /   " . LLARSScriptBackupComparison.Kept . " other differences (not restored)" : "Comparison unavailable. Raw files can still be viewed."
Gui ScriptBackupPreview: Add, Text, x29 y153 w782 h26 BackgroundTrans, %previewSummary%
Gui ScriptBackupPreview: Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
Gui ScriptBackupPreview: Add, DropDownList, x14 y204 w210 h30 vLLARSScriptBackupPreviewMode gLLARS_ScriptBackupPreviewRefresh Choose1, Differences only|All settings|Saved INI|Current INI
Gui ScriptBackupPreview: Add, Text, x239 y207 w587 h34 BackgroundTrans vLLARSScriptBackupPreviewHint, Values marked Will restore change only if you confirm Restore selected.
Gui ScriptBackupPreview: Add, ListView, x14 y243 w812 h284 -Multi NoSortHdr AltSubmit vLLARSScriptBackupCompareList gLLARS_ScriptBackupPreviewSelect, Section|Setting|Current value|Saved value|Result
Gui ScriptBackupPreview: Add, Edit, x14 y536 w812 h83 ReadOnly -Wrap vLLARSScriptBackupCompareDetail
Gui ScriptBackupPreview: Font, % LLARS_ThemeFont("s10 Norm"), Consolas
Gui ScriptBackupPreview: Add, Edit, x14 y243 w812 h376 ReadOnly -Wrap HScroll Hidden vLLARSScriptBackupRaw
Gui ScriptBackupPreview: Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
Gui ScriptBackupPreview: Add, Button, x327 y632 w186 h36 gLLARS_CloseScriptBackupPreview, Back to saved copies
Gui ScriptBackupPreview: Show, w840 h682 Center, Compare configurations
Gosub, LLARS_ScriptBackupPreviewRefresh
LLARS_VisualFinish("ScriptBackupPreview")
return

LLARS_ScriptBackupPreviewRefresh:
Gui ScriptBackupPreview: Default
GuiControlGet, previewMode, ScriptBackupPreview:, LLARSScriptBackupPreviewMode
if (previewMode = "Saved INI" || previewMode = "Current INI")
{
    GuiControl, ScriptBackupPreview:Hide, LLARSScriptBackupCompareList
    GuiControl, ScriptBackupPreview:Hide, LLARSScriptBackupCompareDetail
    GuiControl, ScriptBackupPreview:, LLARSScriptBackupRaw, % previewMode = "Saved INI" ? LLARSScriptBackupSavedText : LLARSScriptBackupCurrentText
    GuiControl, ScriptBackupPreview:Show, LLARSScriptBackupRaw
    GuiControl, ScriptBackupPreview:, LLARSScriptBackupPreviewHint, Read-only file contents. You can select and copy text.
    return
}
GuiControl, ScriptBackupPreview:Hide, LLARSScriptBackupRaw
GuiControl, ScriptBackupPreview:Show, LLARSScriptBackupCompareList
GuiControl, ScriptBackupPreview:Show, LLARSScriptBackupCompareDetail
GuiControl, ScriptBackupPreview:, LLARSScriptBackupPreviewHint, Values marked Will restore change only if you confirm Restore selected.
Gui, ListView, LLARSScriptBackupCompareList
LV_Delete()
LLARSScriptBackupCompareRows := []
if IsObject(LLARSScriptBackupComparison)
{
    for _, entry in LLARSScriptBackupComparison.Rows
    {
        if (previewMode = "Differences only" && entry.Status = "Unchanged")
            continue
        LLARSScriptBackupCompareRows.Push(entry)
        LV_Add("", entry.Section, entry.Key, LLARS_ScriptBackupPreviewValue(entry.Current, entry.HasCurrent), LLARS_ScriptBackupPreviewValue(entry.Saved, entry.HasSaved), entry.Status)
    }
}
LV_ModifyCol(1, 174)
LV_ModifyCol(2, 112)
LV_ModifyCol(3, 180)
LV_ModifyCol(4, 180)
LV_ModifyCol(5, 140)
if (LLARSScriptBackupCompareRows.Length())
{
    LV_Modify(1, "Select Focus Vis")
    Gosub, LLARS_ScriptBackupPreviewSelect
}
else
    GuiControl, ScriptBackupPreview:, LLARSScriptBackupCompareDetail, % IsObject(LLARSScriptBackupComparison) ? "No differences found in the settings. Choose an INI view to inspect the complete file." : "Unable to compare the files. Choose Saved INI or Current INI to inspect them."
return

LLARS_ScriptBackupPreviewSelect:
Gui ScriptBackupPreview: Default
Gui, ListView, LLARSScriptBackupCompareList
previewIndex := LV_GetNext()
if (!previewIndex || !LLARSScriptBackupCompareRows.HasKey(previewIndex))
    return
entry := LLARSScriptBackupCompareRows[previewIndex]
previewDetail := "[" . entry.Section . "] " . entry.Key . "  /  " . entry.Status . "`r`nCurrent: " . LLARS_ScriptBackupPreviewValue(entry.Current, entry.HasCurrent)
    . "`r`nSaved: " . LLARS_ScriptBackupPreviewValue(entry.Saved, entry.HasSaved)
GuiControl, ScriptBackupPreview:, LLARSScriptBackupCompareDetail, %previewDetail%
return

ScriptBackupPreviewGuiEscape:
ScriptBackupPreviewGuiClose:
LLARS_CloseScriptBackupPreview:
Gui ScriptBackupPreview: Destroy
LLARSScriptBackupComparison := "", LLARSScriptBackupCompareRows := ""
LLARSScriptBackupSavedText := "", LLARSScriptBackupCurrentText := ""
Gui ScriptBackups: Show
return

LLARS_ScriptBackupRestoreSelected:
Gui ScriptBackups: Default
Gui, ListView, LLARSScriptBackupList
savedIndex := LV_GetNext()
if (!savedIndex || !LLARSScriptBackupRows.HasKey(savedIndex))
    return
selectedBackup := LLARSScriptBackupRows[savedIndex]
restoreSavedDigest := LLARSScriptBackupDigests[savedIndex]
restoreCurrentDigest := LLARSScriptBackupCurrentDigest
Gui ScriptBackups: +OwnDialogs
MsgBox, 262180, Restore Saved Configuration, Restore compatible settings from the selected copy? The current configuration will be saved first. LLARS will reload after restoring.`n`nCheck all restored hotkeys and screen coordinates before starting.
IfMsgBox, No
    return
if !LLARS_ScriptBackupRestore(selectedBackup, restoredValues, restoreError, restoreSavedDigest, restoreCurrentDigest)
{
    MsgBox, 262192, Script Config Backup, % restoreError != "" ? restoreError : "The configuration could not be restored. The current file was not replaced."
    Gosub, LLARS_ScriptBackupRefresh
    return
}
if (!restoredValues)
{
    GuiControl, ScriptBackups:, LLARSScriptBackupStatus, No compatible values needed restoring.
    return
}
LLARS_ScriptBackupPending := false
restoreMessage := restoredValues . " compatible value(s) restored. LLARS will reload. Review Setup before starting."
if (restoreError != "")
    restoreMessage .= "`n`n" . restoreError
MsgBox, 262208, Script Config Backup, %restoreMessage%
Reload
return

LLARS_ScriptBackupOpenFolder:
savedFolder := LLARS_StorageRoot()
if (savedFolder != "" && InStr(FileExist(savedFolder . "\Script Config Backups"), "D"))
    Run, % savedFolder . "\Script Config Backups"
return

ScriptBackupsGuiEscape:
ScriptBackupsGuiClose:
LLARS_CloseScriptBackups:
Gui ScriptBackups: Destroy
LLARSScriptBackupPreferred := ""
Gui ConfigSettings: Show
return


; The two helpers open directly from Setup.
CoordinateVerifierGuiClose:
CoordinateVerifierGuiEscape:
LLARS_CoordinateVerifierClose()
return

TimerHelperGuiClose:
TimerHelperGuiEscape:
LLARS_TimerHelperClose()
return

LLARS_OpenCoordinateVerifier:
LLARS_CoordinateVerifierShow()
return

LLARS_CoordinateVerifierChoose:
LLARS_CoordinateVerifierPreview()
return

LLARS_CoordinateVerifierClear:
LLARS_HideCoordinatePreview()
GuiControl, CoordinateVerifier:, LLARSVerifierStatus, Preview cleared.
return

LLARS_CloseCoordinateVerifier:
LLARS_CoordinateVerifierClose()
return

LLARS_OpenTimerHelper:
LLARS_TimerHelperShow()
return

LLARS_TimerHelperStart:
LLARS_TimerHelperStart()
return

LLARS_TimerHelperStop:
LLARS_TimerHelperStop()
return

LLARS_TimerHelperEdit:
LLARS_TimerHelperOpenEditor()
return

LLARS_CloseTimerHelper:
LLARS_TimerHelperClose()
return

; Timer calibration shortcuts work while the helper is open, even when its window
; is not focused. Outside the helper, F11 keeps its normal LLARS binding.
#If LLARS_TimerHelperHotkeysActive()
F10::
    LLARS_TimerHelperStart()
return
F11::
    LLARS_TimerHelperStop()
return
#If

; =====================================================================
; |     RESET CONFIG GUI     -     RESET CONFIG GUI                    |
; =====================================================================

; Builds a reset list from the script's Config.ini only. An entry is
; included only when its section is explicitly type=hotkey, coordinate,
; or color and currently contains a saved value.
ResetConfig:
LLARS_MainSavePosition()
Gui 1: Hide
Gui ConfigSettings: Destroy
DisableHotkey()
Gui Reset: Destroy
Gui Reset: +LastFound +OwnDialogs +AlwaysOnTop +HwndLLARSResetGuiHwnd
LLARS_VisualPrepare("Reset")
LLARS_VisualModalHeader("Reset", 320, "Reset Configuration")
LLARS_VisualCard("Reset", 12, 82, 296, 178)
Gui Reset: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
resetConfigItems := {}
resetSectionList := " ***** Make a Selection ***** "
resetSections := LLARS_ConfigSectionList("Config.ini")

if (resetSections != "ERROR")
{
	Loop, Parse, resetSections, `n, `r
	{
		resetSection := Trim(A_LoopField)
		if (resetSection = "")
			continue

		resetType := GetConfigType("Config.ini", resetSection)
		if (resetType != "hotkey" && resetType != "coordinate" && resetType != "color")
			continue

		if !LLARS_ConfigItemHasResettableValue("Config.ini", resetSection, resetType)
			continue

		if (resetType = "hotkey")
			resetTypeDisplay := "Hotkey"
		else if (resetType = "coordinate")
			resetTypeDisplay := "Coordinate"
		else
			resetTypeDisplay := "Color"

		resetDisplay := resetTypeDisplay " - " resetSection
		resetSectionList .= "|" resetDisplay
		resetConfigItems[resetDisplay] := {section: resetSection, type: resetType, typeDisplay: resetTypeDisplay}
	}
}

Gui Reset: Font, s10 Norm
Gui Reset: Add, Text, x20 y94 w280 h35 Center, Only saved Hotkeys, Coordinates, and Colors can be reset.
Gui Reset: Font, s10 Bold
Gui Reset: Add, DropDownList, x20 y139 w280 vResetSectionList Choose1 gResetConfigSelection, %resetSectionList%
Gui Reset: Add, Button, x20 y174 w132 h34 vResetConfigButton gResetSelectedConfig Disabled, Reset Selected
Gui Reset: Add, Button, x168 y174 w132 h34 gResetAllConfig, Clear All
Gui Reset: Add, Button, x20 y213 w280 h33 gCloseResetConfig, Cancel
Gui Reset: -Caption
Gui Reset: Show, w320 h274 Center, Reset Configuration
LLARS_VisualFinish("Reset")
LLARS_DeveloperUIAction("Reset Configuration")
Gui Reset: -ToolWindow +E0x40000
return

; Enables the reset button only after a real, framework-recognized item
; from the generated list has been selected.
ResetConfigSelection:
GuiControlGet, resetSelection, Reset:, ResetSectionList
if (resetConfigItems.HasKey(resetSelection))
	GuiControl, Reset: Enable, ResetConfigButton
else
	GuiControl, Reset: Disable, ResetConfigButton
return

; Clears only the recognized key(s) belonging to the selected typed editor section.
ResetSelectedConfig:
GuiControlGet, resetSelection, Reset:, ResetSectionList
if !resetConfigItems.HasKey(resetSelection)
	return

resetItem := resetConfigItems[resetSelection]
resetSection := resetItem.section
resetType := resetItem.type
resetTypeDisplay := resetItem.typeDisplay
LLARS_DeveloperUIAction("Reset Configuration", "Closed")
Gui Reset: Destroy

if !LLARS_ResetConfigItem("Config.ini", resetSection, resetType)
{
	MsgBox, 262192, Reset Configuration, The selected configuration value could not be reset.
	GoSub, ConfigSettings
	return
}

LLARS_ScriptBackupFlush()
LLARS_DeveloperAction("Config Reset || " . resetTypeDisplay . " || " . resetSection)
LLARS_UpdateConfigStatus()
LLARS_VisualConfigNotice("CONFIGURATION RESET", resetTypeDisplay . " [ " . resetSection . " ]", "Cleared from Config.ini", 1500)
GoSub, ConfigSettings
return


; Clears every saved framework-recognized Hotkey, Coordinate, and Color currently shown by the Reset Config GUI.
; touched because every item still passes through LLARS_ResetConfigItem().
ResetAllConfig:
resetCount := 0
for resetDisplay, resetItem in resetConfigItems
	resetCount++

if (resetCount = 0)
	return

LLARS_DeveloperUIAction("Reset Configuration", "Closed")
Gui Reset: Destroy
MsgBox, 262180, Reset Configuration, Clear all saved Hotkeys, Coordinates, and Colors?`n`nOffsets, timers, options, ranges, and all other settings will remain unchanged.
IfMsgBox, No
{
	GoSub, ConfigSettings
	return
}

resetChanged := false
for resetDisplay, resetItem in resetConfigItems
{
	if LLARS_ResetConfigItem("Config.ini", resetItem.section, resetItem.type)
	{
		resetChanged := true
	}
}

if !resetChanged
{
	MsgBox, 262192, Reset Configuration, No saved Hotkeys, Coordinates, or Colors could be reset.
	GoSub, ConfigSettings
	return
}

LLARS_ScriptBackupFlush()
LLARS_DeveloperAction("Config Reset || Clear All")
LLARS_UpdateConfigStatus()
LLARS_VisualConfigNotice("CONFIGURATION RESET", "All saved Hotkeys, Coordinates, and Colors cleared", "Saved to Config.ini", 1500)
GoSub, ConfigSettings
return

; Cancels the reset workflow without changing Config.ini.
CloseResetConfig:
LLARS_DeveloperUIAction("Reset Configuration", "Closed")
Gui Reset: Destroy
GoSub, ConfigSettings
return

; ===============================================================================
; |     COORDINATES GUI     -     COORDINATES GUI     -     COORDINATES GUI     |
; ===============================================================================

; Builds the coordinate editor dynamically by checking the type assigned
; to each configuration section. Sections marked type=coordinate are
; automatically included without requiring their names in the script.
Coordinates:
LLARS_ConfigCaptureActive := ""
LLARS_ConfigCaptureHoverHwnd := 0
LLARS_ConfigCaptureTargetHwnd := 0
LLARS_MainSavePosition()
Gui 1: Hide
LLARS_DeveloperUIAction("Setup", "Closed")
Gui Combo: Destroy
Gui 2: +LastFound +OwnDialogs +AlwaysOnTop +HwndLLARSConfigGuiHwnd
LLARS_VisualPrepare("2")
LLARS_VisualModalHeader("2", 320, "Coordinates")
LLARS_VisualCard("2", 12, 82, 296, 106)
Gui 2: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
DisableHotkey()
scriptHotkeyConfigFile := LLARS_SCRIPT_DIR . "\Config.ini"
allContents := LLARS_ConfigSectionList(scriptHotkeyConfigFile)
llarsContents := LLARS_ConfigSectionList(LLARS_CONFIG_FILE)
sectionList := " ***** Make a Selection ***** | "
configCoordinatesFound := false
coordinateConfigFiles := {}

; Add a section header for Config.ini coordinates.
sectionList .= "| ---- Script Coordinates ---- "

; Add sections from Config.ini that are explicitly categorized
; as coordinates.
Loop, Parse, allContents, `n, `r
{
	currentSection := LLARS_NormalizeConfigSectionName(A_LoopField)
	if (currentSection = "")
		continue
	StringReplace, currentSection, currentSection, [, , All
	StringReplace, currentSection, currentSection, ], , All
	currentSection := Trim(currentSection)
	if (LLARS_ConfigSectionUsedByScript(scriptHotkeyConfigFile, A_ScriptFullPath, currentSection)
        && GetConfigType(scriptHotkeyConfigFile, currentSection) = "coordinate")
	{
		sectionList .= "|" currentSection
		coordinateConfigFiles[currentSection] := scriptHotkeyConfigFile
		configCoordinatesFound := true
	}
}

; Add a blank space between Config.ini and shared settings coordinates.
if (configCoordinatesFound)
	sectionList .= "| "

; Add a section header for shared settings coordinates.
sectionList .= "| ---- LLARS Coordinates ---- "

; Add sections from shared settings that are explicitly categorized
; as coordinates.
Loop, Parse, llarsContents, `n, `r
{
	currentSection := LLARS_NormalizeConfigSectionName(A_LoopField)
	if (currentSection = "")
		continue
	StringReplace, currentSection, currentSection, [, , All
	StringReplace, currentSection, currentSection, ], , All
	currentSection := Trim(currentSection)
	if (GetConfigType(LLARS_CONFIG_FILE, currentSection) = "coordinate")
	{
		sectionList .= "|" currentSection
		coordinateConfigFiles[currentSection] := LLARS_CONFIG_FILE
	}
}

Gui, 2: Add, DropDownList, x30 y98 w260 vSectionList Choose1 gDropDownChanged, % sectionList
Gui, 2: Add, Button, x30 y144 w128 h34 gDropDownChanged, Capture Selected
Gui, 2: Add, Button, x166 y144 w124 h34 gClose, Close
Gui 2: -Caption
Gui, 2: Show, w320 h198 Center, Coordinates
LLARS_VisualFinish("2")
LLARS_DeveloperUIAction("Coordinates")
Gui 2: -ToolWindow +E0x40000
return

; Closes the coordinate editor and returns to the main LLARS window.
Close:
LLARS_ConfigCaptureHoverHwnd := 0
LLARS_ConfigCaptureTargetHwnd := 0
LLARS_DeveloperUIAction("Coordinates", "Closed")
Gui 2: Destroy
LLARS_VisualRestoreMain()
EnableHotkey()
return

; Starts coordinate selection after a valid configuration section
; has been chosen from the dropdown.
DropDownChanged:
GuiControlGet, selectedSection,, SectionList
if (selectedSection = "" || selectedSection = " " || selectedSection = " ***** Make a Selection ***** " || selectedSection = " ---- Script Coordinates ---- " || selectedSection = " ---- LLARS Coordinates ---- ")
	return

GoSub, ButtonClicked
return

; Handles coordinate selection from the section's actual schema.
ButtonClicked:
coordinateConfigFile := coordinateConfigFiles.HasKey(selectedSection) ? coordinateConfigFiles[selectedSection] : "Config.ini"
missingCoordinateKey := "__LLARS_COORDINATE_KEY_MISSING__"
pointXKey := LLARS_ConfigReadFile(coordinateConfigFile, selectedSection, "x", missingCoordinateKey)
pointYKey := LLARS_ConfigReadFile(coordinateConfigFile, selectedSection, "y", missingCoordinateKey)
rectangleXMinKey := LLARS_ConfigReadFile(coordinateConfigFile, selectedSection, "xmin", missingCoordinateKey)
rectangleXMaxKey := LLARS_ConfigReadFile(coordinateConfigFile, selectedSection, "xmax", missingCoordinateKey)
rectangleYMinKey := LLARS_ConfigReadFile(coordinateConfigFile, selectedSection, "ymin", missingCoordinateKey)
rectangleYMaxKey := LLARS_ConfigReadFile(coordinateConfigFile, selectedSection, "ymax", missingCoordinateKey)
hasAnyPointCoordinateKeys := (pointXKey != missingCoordinateKey || pointYKey != missingCoordinateKey)
hasPointCoordinateKeys := (pointXKey != missingCoordinateKey && pointYKey != missingCoordinateKey)
hasAnyRectangleCoordinateKeys := (rectangleXMinKey != missingCoordinateKey || rectangleXMaxKey != missingCoordinateKey || rectangleYMinKey != missingCoordinateKey || rectangleYMaxKey != missingCoordinateKey)
hasRectangleCoordinateKeys := (rectangleXMinKey != missingCoordinateKey && rectangleXMaxKey != missingCoordinateKey && rectangleYMinKey != missingCoordinateKey && rectangleYMaxKey != missingCoordinateKey)

if ((!hasPointCoordinateKeys && hasAnyPointCoordinateKeys) || (!hasRectangleCoordinateKeys && hasAnyRectangleCoordinateKeys) || (hasAnyPointCoordinateKeys && hasAnyRectangleCoordinateKeys) || (!hasAnyPointCoordinateKeys && !hasAnyRectangleCoordinateKeys))
{
	LLARS_CreatorConfigError("Coordinate section [" . selectedSection . "] must define either x/y for one pixel or xmin/xmax/ymin/ymax for a rectangle.")
	return
}

pointCoordinateSection := hasPointCoordinateKeys

if (pointCoordinateSection)
{
    Gui, 2: Hide
    if (!LLARS_TargetingIsUnlocked())
        LLARS_ActivateValidatedRuneScape()
    LLARS_ConfigCaptureHoverHwnd := 0
    LLARS_ConfigCaptureTargetHwnd := 0
    x := ""
    y := ""
    ButtonText := selectedSection
    CoordinateRButtonWasDown := false
    LLARS_ConfigCaptureRightClickEvent := false
    LLARS_VisualCapturePrompt("11", "Update Coordinates", "Right-click the pixel for [ " . selectedSection . " ]")
    LLARS_ConfigCaptureActive := "coordinate"
    SetTimer, CheckClicksPixel, 10
}

else
{
    Gui, 2: Hide
    if (!LLARS_TargetingIsUnlocked())
        LLARS_ActivateValidatedRuneScape()
    LLARS_ConfigCaptureHoverHwnd := 0
    LLARS_ConfigCaptureTargetHwnd := 0
    ClickCount := 0
    xmin := ""
    ymin := ""
    xmax := ""
    ymax := ""
    ButtonText := selectedSection
    CoordinateRButtonWasDown := false
    LLARS_ConfigCaptureRightClickEvent := false
    LLARS_VisualCapturePrompt("11", "Update Coordinates", "Right-click the top-left corner for [ " . selectedSection . " ]")
    LLARS_ConfigCaptureActive := "coordinate"
    SetTimer, CheckClicks, 10
}

return

; Captures the first and second right-click positions for rectangle coordinates, then writes the resulting bounds to the appropriate configuration file.
CheckClicks:
if GetKeyState("Esc", "P")
{
    GoSub, CancelConfigCapture
    Return
}

CoordinateRButtonDown := (LLARS_ConfigCaptureRightClickEvent || GetKeyState("RButton", "P"))
if (LLARS_TargetingIsUnlocked() && !CoordinateRButtonDown)
    LLARS_ConfigCaptureHoverHwnd := LLARS_CaptureSetupHoverWindow()
if (CoordinateRButtonDown && !CoordinateRButtonWasDown)
{
    ; Latch immediately: the timer and mouse hook must never count one click twice.
    CoordinateRButtonWasDown := true
    clickedHwnd := 0
    expectedHwnd := (ClickCount > 0 && LLARS_TargetingIsUnlocked()) ? LLARS_ConfigCaptureTargetHwnd : 0
    if !LLARS_CaptureRuneScapeClientPoint(MouseX, MouseY, clickedHwnd, expectedHwnd, captureReason)
    {
        LLARS_DeveloperAction("Coordinates || Capture Rejected || " . captureReason, false)
        return
    }
    if (ClickCount = 0)
        LLARS_ConfigCaptureTargetHwnd := clickedHwnd
    if (ClickCount = 0 && LLARS_TargetingIsUnlocked())
        LLARS_TargetingRememberExternal(clickedHwnd)
	ClickCount++
	if (ClickCount = 1)
	{
		Gui 11: Destroy
		Gui 11u: Destroy
		LLARS_VisualCapturePrompt("12", "Update Coordinates", "Right-click the bottom-right corner for [ " . selectedSection . " ]")
		xmin := MouseX
		ymin := MouseY
	}
	else if (ClickCount = 2)
	{
		Gui 12: Destroy
		Gui 12u: Destroy
		xmax := MouseX
		ymax := MouseY

		; Show the selected area while the saved confirmation is visible.
		LLARS_ShowCoordinatePreview(xmin, ymin, xmax, ymax
            , LLARS_TargetingIsUnlocked() ? LLARS_ConfigCaptureTargetHwnd : 0)
		SetTimer, CheckClicks, Off
        LLARS_ConfigCaptureActive := ""
		configFile := (coordinateConfigFile != "") ? coordinateConfigFile : ((ButtonText = "Logout") ? LLARS_CONFIG_FILE : "Config.ini")
		LLARS_ConfigWriteFile(configFile, ButtonText, "xmin", xmin)
		LLARS_ConfigWriteFile(configFile, ButtonText, "xmax", xmax)
		LLARS_ConfigWriteFile(configFile, ButtonText, "ymin", ymin)
		LLARS_ConfigWriteFile(configFile, ButtonText, "ymax", ymax)
		LLARS_ScriptBackupFlush()
		LLARS_DeveloperAction("Coordinates || " . selectedSection . " || X=" . xmin . "-" . xmax . " || Y=" . ymin . "-" . ymax, false)
		coordinateConfigDisplay := (configFile = LLARS_CONFIG_FILE) ? "shared settings" : "Config.ini"
		LLARS_VisualConfigNotice("COORDINATES UPDATED", selectedSection, "Saved to " . coordinateConfigDisplay, 1500)
		LLARS_HideCoordinatePreview()
        LLARS_ConfigCaptureHoverHwnd := 0
        LLARS_ConfigCaptureTargetHwnd := 0
		LLARS_DeveloperUIAction("Coordinates", "Closed")
		Gui, 2: Destroy
		LLARS_VisualRestoreMain()
		EnableHotkey()
	}

	Sleep, 250
}
CoordinateRButtonWasDown := CoordinateRButtonDown

return

; Handles single-point coordinate capture for point-only configuration sections.
CheckClicksPixel:
if GetKeyState("Esc", "P")
{
    GoSub, CancelConfigCapture
    Return
}

CoordinateRButtonDown := (LLARS_ConfigCaptureRightClickEvent || GetKeyState("RButton", "P"))
if (LLARS_TargetingIsUnlocked() && !CoordinateRButtonDown)
    LLARS_ConfigCaptureHoverHwnd := LLARS_CaptureSetupHoverWindow()
if (CoordinateRButtonDown && !CoordinateRButtonWasDown)
{
    ; Latch immediately: the timer and mouse hook must never count one click twice.
    CoordinateRButtonWasDown := true
    clickedHwnd := 0
    if !LLARS_CaptureRuneScapeClientPoint(MouseX, MouseY, clickedHwnd, 0, captureReason)
    {
        LLARS_DeveloperAction("Coordinates || Capture Rejected || " . captureReason, false)
        return
    }
    LLARS_ConfigCaptureTargetHwnd := clickedHwnd
    if (LLARS_TargetingIsUnlocked())
        LLARS_TargetingRememberExternal(clickedHwnd)
	Gui 11: Destroy
	Gui 11u: Destroy
	x := MouseX
	y := MouseY
	SetTimer, CheckClicksPixel, Off
    LLARS_ConfigCaptureActive := ""
	configFile := (coordinateConfigFile != "") ? coordinateConfigFile : "Config.ini"
	; Point sections are authoritative single X/Y coordinates.
	LLARS_ConfigDeleteFile(configFile, ButtonText, "xmin")
	LLARS_ConfigDeleteFile(configFile, ButtonText, "xmax")
	LLARS_ConfigDeleteFile(configFile, ButtonText, "ymin")
	LLARS_ConfigDeleteFile(configFile, ButtonText, "ymax")
	LLARS_ConfigWriteFile(configFile, ButtonText, "x", x)
	LLARS_ConfigWriteFile(configFile, ButtonText, "y", y)
	LLARS_ScriptBackupFlush()
	LLARS_DeveloperAction("Coordinates || " . selectedSection . " || X=" . x . " || Y=" . y, false)
	coordinateConfigDisplay := (configFile = LLARS_CONFIG_FILE) ? "shared settings" : "Config.ini"
	LLARS_VisualConfigNotice("COORDINATES UPDATED", selectedSection, "Saved to " . coordinateConfigDisplay, 1500)
    LLARS_ConfigCaptureHoverHwnd := 0
    LLARS_ConfigCaptureTargetHwnd := 0
	LLARS_DeveloperUIAction("Coordinates", "Closed")
	Gui, 2: Destroy
	LLARS_VisualRestoreMain()
	EnableHotkey()
	Sleep, 250
}
CoordinateRButtonWasDown := CoordinateRButtonDown

return

; A transient context menu can take focus before a 10-ms timer sees a
; quick right-click. This Setup-only, pass-through mouse hook processes the
; press immediately without blocking the user's normal right-click.
#If (LLARS_ConfigCaptureActive = "coordinate")
~*RButton::
    LLARS_ConfigCaptureRightClickEvent := true
    if (pointCoordinateSection)
        GoSub, CheckClicksPixel
    else
        GoSub, CheckClicks
    LLARS_ConfigCaptureRightClickEvent := false
return
#If

; Draws a temporary border around a two-click coordinate range so the user
; can visually confirm the saved rectangle before continuing.
LLARS_ShowCoordinatePreview(x1, y1, x2, y2, captureHwnd := 0)
{
	LLARS_HideCoordinatePreview()

    ; A Multiple Applications capture must draw on the same client that
    ; supplied both points, even after a right-click opens a context menu.
	if (!LLARS_ClientToScreen(x1, y1, captureHwnd)
        || !LLARS_ClientToScreen(x2, y2, captureHwnd))
		return false
	border := 3
	left := (x1 < x2) ? x1 : x2
	top := (y1 < y2) ? y1 : y2
	right := (x1 > x2) ? x1 : x2
	bottom := (y1 > y2) ? y1 : y2
	width := right - left + 1
	height := bottom - top + 1

	; Keep very small selections visible without changing the saved coordinates.
	if (width < border * 2)
		width := border * 2
	if (height < border * 2)
		height := border * 2

	; These are top-level layered + transparent windows.
	; ClientToScreen supplies screen pixels, so keep these border strips -DPIScale.

	Gui, 14: -DPIScale +AlwaysOnTop -Caption -Border +ToolWindow +E0x08080020 +HwndoverlayTopHwnd
	Gui, 14: Color, Red
	Gui, 14: Show, NoActivate x%left% y%top% w%width% h%border%, LLARSCoordinatePreviewTop
	LLARS_MakeCoordinateOverlayLayered(overlayTopHwnd)

	bottomY := top + height - border
	Gui, 15: -DPIScale +AlwaysOnTop -Caption -Border +ToolWindow +E0x08080020 +HwndoverlayBottomHwnd
	Gui, 15: Color, Red
	Gui, 15: Show, NoActivate x%left% y%bottomY% w%width% h%border%, LLARSCoordinatePreviewBottom
	LLARS_MakeCoordinateOverlayLayered(overlayBottomHwnd)

	Gui, 16: -DPIScale +AlwaysOnTop -Caption -Border +ToolWindow +E0x08080020 +HwndoverlayLeftHwnd
	Gui, 16: Color, Red
	Gui, 16: Show, NoActivate x%left% y%top% w%border% h%height%, LLARSCoordinatePreviewLeft
	LLARS_MakeCoordinateOverlayLayered(overlayLeftHwnd)

	rightX := left + width - border
	Gui, 17: -DPIScale +AlwaysOnTop -Caption -Border +ToolWindow +E0x08080020 +HwndoverlayRightHwnd
	Gui, 17: Color, Red
	Gui, 17: Show, NoActivate x%rightX% y%top% w%border% h%height%, LLARSCoordinatePreviewRight
	LLARS_MakeCoordinateOverlayLayered(overlayRightHwnd)
	return true
}

; Makes the already-created border strip fully opaque while retaining its layered/click-through window style.
LLARS_MakeCoordinateOverlayLayered(hWnd)
{
	if (!hWnd)
		return false

	return DllCall("user32\SetLayeredWindowAttributes"
		, "Ptr", hWnd
		, "UInt", 0
		, "UChar", 255
		, "UInt", 0x2)
}

; Developer Mode records successful transport commands, not measured cursor motion.
LLARS_DeveloperTrailInit()
{
    global LLARS_DeveloperTrailInitialized, LLARS_DeveloperTrailEnabled
    global LLARS_DeveloperTrailStyle, LLARS_DeveloperTrailHistory
    global LLARS_DeveloperTrailSession, LLARS_DeveloperTrailDirty
    if (!LLARS_DeveloperTrailInitialized)
    {
        wasCritical := A_IsCritical
        Critical, On
        try
        {
            if (!LLARS_DeveloperTrailInitialized)
            {
                LLARS_DeveloperTrailStyle := LLARS_DeveloperTrailLoadStyle()
                LLARS_DeveloperTrailEnabled := true
                LLARS_DeveloperTrailHistory := []
                LLARS_DeveloperTrailSession += 1
                LLARS_DeveloperTrailDirty := false
                LLARS_DeveloperTrailInitialized := true
            }
        }
        finally
            Critical, % wasCritical ? wasCritical : "Off"
    }
}

LLARS_DeveloperTrailCanRecord()
{
    global LLARS_DeveloperTrailStyle
    LLARS_DeveloperTrailInit()
    return IsObject(LLARS_DeveloperTrailStyle) && LLARS_DeveloperTrailStyle.CaptureEnabled
}

LLARS_DeveloperTrailCanShow()
{
    global LLARS_DeveloperTrailEnabled, LLARS_DeveloperTrailDisplayAttached, DeveloperGuiHwnd, LLARS_DeveloperTrailStyle
    return LLARS_DeveloperTrailDisplayAttached && LLARS_DeveloperTrailEnabled && IsObject(LLARS_DeveloperTrailStyle)
        && LLARS_DeveloperTrailStyle.CaptureEnabled && DeveloperGuiHwnd && DllCall("IsWindow","Ptr",DeveloperGuiHwnd)
}

LLARS_DeveloperTrailHistoryCaption()
{
    global LLARS_DeveloperTrailHistory, LLARS_DeveloperTrailStyle
    count := IsObject(LLARS_DeveloperTrailHistory) ? LLARS_DeveloperTrailHistory.Length() : 0
    return count . "/" . LLARS_DeveloperTrailHistoryLimit()
}

LLARS_DeveloperTrailUpdateButton(force := false)
{
    global DeveloperGuiHwnd, LLARS_DeveloperTrailStyle
    static lastHwnd := 0, lastText := ""
    if (!DeveloperGuiHwnd || !DllCall("IsWindow","Ptr",DeveloperGuiHwnd))
        return
    title := (LLARS_DeveloperDetectionAvailable() ? "Debug Tools (" : "Mouse Paths (") . (LLARS_DeveloperTrailStyle.CaptureEnabled ? LLARS_DeveloperTrailHistoryCaption() : "Off") . ")"
    if (force || DeveloperGuiHwnd!=lastHwnd || title!=lastText)
    {
        GuiControl, Dev:, LLARS_DevPathButton, %title%
        lastHwnd := DeveloperGuiHwnd, lastText := title
    }
}

LLARS_DeveloperTrailEnable(enabled)
{
    global LLARS_DeveloperTrailEnabled, LLARS_DeveloperTrailMonitor, LLARS_DeveloperTrailDisplayAttached
    LLARS_DeveloperTrailDisplayAttached := true
    LLARS_DeveloperTrailEnabled := !!enabled
    if !LLARS_DeveloperTrailCanShow()
    {
        LLARS_DeveloperTrailStop()
        LLARS_DeveloperTrailUpdateButton(true)
        return
    }
    if !IsObject(LLARS_DeveloperTrailMonitor)
        LLARS_DeveloperTrailMonitor := Func("LLARS_DeveloperTrailCheckOverlay")
    SetTimer, % LLARS_DeveloperTrailMonitor, 250
    LLARS_DeveloperTrailRedrawLast()
    LLARS_DeveloperTrailUpdateButton(true)
}

LLARS_DeveloperTrailGeometry(hwnd, ByRef sx, ByRef sy, ByRef w, ByRef h)
{
    if (!hwnd || !DllCall("IsWindow", "Ptr", hwnd))
        return false
    VarSetCapacity(rect, 16, 0)
    VarSetCapacity(origin, 8, 0)
    if (!DllCall("user32\GetClientRect", "Ptr", hwnd, "Ptr", &rect)
        || !DllCall("user32\ClientToScreen", "Ptr", hwnd, "Ptr", &origin))
        return false
    sx := NumGet(origin, 0, "Int"), sy := NumGet(origin, 4, "Int")
    w := NumGet(rect, 8, "Int"), h := NumGet(rect, 12, "Int")
    return (w >= 2 && h >= 2 && w <= 6000 && h <= 4000)
}

; A trace is owned by one movement attempt, not by the shared input backend.
LLARS_DeveloperTrailBegin(hwnd, startX, startY)
{
    global LLARS_DeveloperTrailSession
    if !LLARS_DeveloperTrailCanRecord()
        return ""
    if !LLARS_DeveloperTrailGeometry(hwnd, sx, sy, w, h)
        return ""
    return {Hwnd:hwnd, Geometry:sx . "," . sy . "," . w . "," . h
        , W:w, H:h, Session:LLARS_DeveloperTrailSession, Finished:false
        , Visible:false, Points:[{x:Round(startX), y:Round(startY)}]}
}

; Test whether a segment intersects the client; GDI clips the actual
; commanded polyline to that rectangle, including off-client approaches.
LLARS_DeveloperTrailSegmentVisible(ax, ay, bx, by, w, h)
{
    if ((ax>=0 && ax<w && ay>=0 && ay<h) || (bx>=0 && bx<w && by>=0 && by<h))
        return true
    lo := 0.0, hi := 1.0
    for _, axis in [[ax,bx,w-1],[ay,by,h-1]]
    {
        delta := axis[2]-axis[1]
        if (!delta)
        {
            if (axis[1]<0 || axis[1]>axis[3])
                return false
            continue
        }
        t1 := -axis[1]/delta, t2 := (axis[3]-axis[1])/delta
        lo := Max(lo,Min(t1,t2)), hi := Min(hi,Max(t1,t2))
        if (lo>hi)
            return false
    }
    return true
}

LLARS_DeveloperTrailPoint(trace, x, y, hwnd)
{
    global LLARS_DeveloperTrailStyle, LLARS_DeveloperTrailSession
    if (!LLARS_DeveloperTrailStyle.CaptureEnabled || !IsObject(trace) || trace.Finished
        || trace.Session != LLARS_DeveloperTrailSession || trace.Hwnd != hwnd)
        return false
    points := trace.Points
    count := points.Length()
    x := Round(x), y := Round(y)
    last := points[count]
    if (last.x=x && last.y=y)
        return true
    if (!trace.Visible && LLARS_DeveloperTrailSegmentVisible(last.x,last.y,x,y,trace.W,trace.H))
        trace.Visible := true
    points.Push({x:x, y:y})
    ; All normal playback points fit within this limit. Bound exceptional traces.
    if (points.Length()>1024)
    {
        reduced := []
        for idx, point in points
            if (idx=1 || idx=points.Length() || Mod(idx,2)=0)
                reduced.Push(point)
        trace.Points := reduced
    }
    return true
}

; Retain data before asking Windows to paint. A renderer failure is not a
; recording failure, and a trace can be finalized only once.
LLARS_DeveloperTrailCommit(hwnd, trace, partial := false)
{
    global LLARS_DeveloperTrailStyle, DeveloperGuiHwnd, LLARS_DeveloperTrailSession
    global LLARS_DeveloperTrailHistory, LLARS_DeveloperTrailLastHwnd
    global LLARS_DeveloperTrailLastGeometry, LLARS_DeveloperTrailDirty, LLARS_DeveloperTrailRevision
    if (!IsObject(trace) || trace.Finished)
        return false
    trace.Finished := true
    if (!LLARS_DeveloperTrailStyle.CaptureEnabled
        || trace.Session!=LLARS_DeveloperTrailSession || trace.Hwnd!=hwnd
        || !trace.Visible || trace.Points.Length()<2)
        return false
    if !LLARS_DeveloperTrailGeometry(hwnd,sx,sy,w,h)
        return false
    if (trace.Geometry!=sx . "," . sy . "," . w . "," . h)
        return false
    wasCritical := A_IsCritical
    Critical, On
    if (!LLARS_DeveloperTrailStyle.CaptureEnabled || trace.Session!=LLARS_DeveloperTrailSession)
    {
        Critical, % wasCritical ? wasCritical : "Off"
        return false
    }
    history := []
    if IsObject(LLARS_DeveloperTrailHistory)
        for _, entry in LLARS_DeveloperTrailHistory
            if (entry.Hwnd=hwnd && entry.W=trace.W && entry.H=trace.H)
                history.Push(entry)
    trace.Partial := !!partial
    history.Push(trace)
    limit := LLARS_DeveloperTrailHistoryLimit()
    while (history.Length()>limit)
        history.RemoveAt(1)
    LLARS_DeveloperTrailHistory := history
    LLARS_DeveloperTrailLastHwnd := hwnd
    LLARS_DeveloperTrailLastGeometry := trace.Geometry
    LLARS_DeveloperTrailRevision += 1
    LLARS_DeveloperTrailDirty := true
    Critical, % wasCritical ? wasCritical : "Off"
    if (DeveloperGuiHwnd && DllCall("IsWindow","Ptr",DeveloperGuiHwnd))
    {
        LLARS_DeveloperAction("Mouse path overlay || " . (partial ? "Partial movement recorded (attempt not completed)" : "Completed movement recorded") . " || " . history.Length() . " path(s) || " . trace.Points.Length() . " latest positions")
        LLARS_DeveloperTrailUpdateButton()
        if LLARS_DeveloperTrailCanShow()
            LLARS_DeveloperTrailRedrawLast()
    }
    return true
}

LLARS_DeveloperTrailHistoryLimit()
{
    global LLARS_DeveloperTrailStyle
    if (!IsObject(LLARS_DeveloperTrailStyle) || !LLARS_DeveloperTrailStyle.HistoryEnabled)
        return 1
    limit := LLARS_DeveloperTrailStyle.HistoryLimit
    return (RegExMatch(limit, "^\d{1,3}$") && limit >= 1 && limit <= 250) ? (limit + 0) : 50
}

LLARS_DeveloperTrailDraw(history, sx, sy, w, h, ByRef drawError, revision)
{
    global LLARS_DeveloperTrailOverlayHwnd, LLARS_DeveloperTrailStyle
    global LLARS_DeveloperTrailRevision, LLARS_DeveloperTrailCaptureDepth, LLARS_DeveloperTrailEnabled
    global LLARS_DeveloperTrailLastHwnd
    drawError := 0
    if !IsObject(history)
        return false
    if !IsObject(LLARS_DeveloperTrailStyle)
        LLARS_DeveloperTrailStyle := LLARS_DeveloperTrailDefaultStyle()
    refs := [], used := {}
    for _,rgb in LLARS_DeveloperTrailPalette(LLARS_DeveloperTrailStyle,history.Length())
    {
        ref := LLARS_DeveloperTrailColorRef(rgb)
        refs.Push(ref), used[ref] := true
    }
    if !refs.Length()
        return false
    lineRef := refs[1]
    lineWidth := LLARS_DeveloperTrailStyle.LineWidth
    ; The offscreen bitmap is color-keyed, leaving only drawn paths visible.
    key := 0x00030201
    while used.HasKey(key)
        key++
    screenDC := DllCall("user32\GetDC", "Ptr", 0, "Ptr")
    if (!screenDC)
    {
        drawError := A_LastError
        return false
    }
    paintDC := DllCall("gdi32\CreateCompatibleDC", "Ptr", screenDC, "Ptr")
    bitmap := paintDC ? DllCall("gdi32\CreateCompatibleBitmap", "Ptr", screenDC, "Int", w, "Int", h, "Ptr") : 0
    if (!paintDC || !bitmap)
    {
        drawError := A_LastError
        if (bitmap)
            DllCall("gdi32\DeleteObject", "Ptr", bitmap)
        if (paintDC)
            DllCall("gdi32\DeleteDC", "Ptr", paintDC)
        DllCall("user32\ReleaseDC", "Ptr", 0, "Ptr", screenDC)
        return false
    }
    oldBitmap := DllCall("gdi32\SelectObject", "Ptr", paintDC, "Ptr", bitmap, "Ptr")
    valid := oldBitmap && oldBitmap!=-1
    VarSetCapacity(bounds, 16, 0)
    NumPut(w, bounds, 8, "Int"), NumPut(h, bounds, 12, "Int")
    brush := valid ? DllCall("gdi32\CreateSolidBrush", "UInt", key, "Ptr") : 0
    filled := brush && DllCall("user32\FillRect", "Ptr", paintDC, "Ptr", &bounds, "Ptr", brush)
    if (brush)
        DllCall("gdi32\DeleteObject", "Ptr", brush)
    pen := filled ? DllCall("gdi32\CreatePen", "Int", 0, "Int", lineWidth, "UInt", lineRef, "Ptr") : 0
    oldPen := pen ? DllCall("gdi32\SelectObject", "Ptr", paintDC, "Ptr", pen, "Ptr") : 0
    painted := filled && oldPen && oldPen!=-1
    if (painted)
    {
        for index, entry in history
        {
            if (refs[index]!=lineRef)
            {
                nextRef := refs[index]
                nextPen := DllCall("gdi32\CreatePen","Int",0,"Int",lineWidth,"UInt",nextRef,"Ptr")
                priorPen := nextPen ? DllCall("gdi32\SelectObject","Ptr",paintDC,"Ptr",nextPen,"Ptr") : 0
                if (!priorPen || priorPen=-1)
                {
                    if nextPen
                        DllCall("gdi32\DeleteObject","Ptr",nextPen)
                    painted := false
                    break
                }
                DllCall("gdi32\DeleteObject","Ptr",pen)
                pen := nextPen, lineRef := nextRef
            }
            points := entry.Points
            count := points.Length()
            VarSetCapacity(vertices, count * 8, 0)
            for index, point in points
            {
                offset := (index - 1) * 8
                NumPut(point.x, vertices, offset, "Int")
                NumPut(point.y, vertices, offset + 4, "Int")
            }
            if !DllCall("gdi32\Polyline", "Ptr", paintDC, "Ptr", &vertices, "Int", count)
            {
                painted := false
                break
            }
            last := points[count]
            if (last.x>=0 && last.x<w && last.y>=0 && last.y<h)
                if !DllCall("gdi32\SetPixelV","Ptr",paintDC,"Int",last.x,"Int",last.y,"UInt",lineRef)
                {
                    painted := false
                    break
                }
        }
    }
    if (oldPen && oldPen!=-1)
        DllCall("gdi32\SelectObject", "Ptr", paintDC, "Ptr", oldPen)
    if (pen)
        DllCall("gdi32\DeleteObject", "Ptr", pen)
    VarSetCapacity(dst, 8, 0), VarSetCapacity(size, 8, 0), VarSetCapacity(src, 8, 0)
    NumPut(sx, dst, 0, "Int"), NumPut(sy, dst, 4, "Int")
    NumPut(w, size, 0, "Int"), NumPut(h, size, 4, "Int")
    rendered := false
    ; Finish offscreen first. Guard only the presentation step against a
    ; capture, settings change, close, or newer committed trace.
    wasCritical := A_IsCritical
    Critical, On
    if (painted && LLARS_DeveloperTrailCanShow() && !LLARS_DeveloperTrailCaptureDepth
        && revision=LLARS_DeveloperTrailRevision
        && LLARS_DeveloperTrailGeometry(LLARS_DeveloperTrailLastHwnd,cx,cy,cw,ch)
        && sx=cx && sy=cy && w=cw && h=ch
        && !DllCall("user32\IsIconic","Ptr",LLARS_DeveloperTrailLastHwnd))
    {
        if (!LLARS_DeveloperTrailOverlayHwnd || !DllCall("IsWindow", "Ptr", LLARS_DeveloperTrailOverlayHwnd))
        {
            Gui, LLARSPath:New, +AlwaysOnTop -Caption -Border +ToolWindow +E0x8080020 +HwndLLARS_DeveloperTrailOverlayHwnd
            Gui, LLARSPath:-DPIScale
            Gui, LLARSPath:Show, % "Hide NoActivate x" . sx . " y" . sy . " w" . w . " h" . h
        }
        rendered := LLARS_DeveloperTrailOverlayHwnd && DllCall("user32\UpdateLayeredWindow"
            , "Ptr", LLARS_DeveloperTrailOverlayHwnd, "Ptr", screenDC, "Ptr", &dst
            , "Ptr", &size, "Ptr", paintDC, "Ptr", &src, "UInt", key, "Ptr", 0
            , "UInt", 1, "Int")
        if (rendered)
        {
            DllCall("user32\ShowWindow", "Ptr", LLARS_DeveloperTrailOverlayHwnd, "Int", 8)
            rendered := DllCall("user32\IsWindowVisible","Ptr",LLARS_DeveloperTrailOverlayHwnd)
            if (!rendered)
                drawError := A_LastError ? A_LastError : -1
        }
        else
            drawError := A_LastError ? A_LastError : -1
    }
    else if (!painted)
        drawError := A_LastError ? A_LastError : -1
    Critical, % wasCritical ? wasCritical : "Off"
    if (oldBitmap && oldBitmap!=-1)
        DllCall("gdi32\SelectObject", "Ptr", paintDC, "Ptr", oldBitmap)
    DllCall("gdi32\DeleteObject", "Ptr", bitmap)
    DllCall("gdi32\DeleteDC", "Ptr", paintDC)
    DllCall("user32\ReleaseDC", "Ptr", 0, "Ptr", screenDC)
    return !!rendered
}

; RedClick/ContextMenu verification uses visible-screen pixel captures. Even
; click-through paths can be seen by PixelSearch, so hide them for the complete
; pre-click baseline and post-click confirmation interval. No input is sent.
; Returns 1 when rendering is suspended, 0 when inactive, -1 on failure.
LLARS_DeveloperTrailSuspendForCapture()
{
    global LLARS_DeveloperTrailOverlayHwnd, LLARS_DeveloperTrailCaptureDepth, LLARS_DeveloperTrailEnabled
    detectionToken := LLARS_DeveloperDetectionSuspendForCapture()
    if (detectionToken=-1)
        return -1
    LLARS_DeveloperTrailCaptureDepth += 1
    hwnd := LLARS_DeveloperTrailOverlayHwnd
    if (hwnd && DllCall("user32\IsWindow", "Ptr", hwnd)
        && DllCall("user32\IsWindowVisible", "Ptr", hwnd))
    {
        DllCall("user32\ShowWindow", "Ptr", hwnd, "Int", 0)
        if DllCall("user32\IsWindowVisible", "Ptr", hwnd)
        {
            LLARS_DeveloperTrailClearOverlay()
            if (DllCall("user32\IsWindow", "Ptr", hwnd)
                && DllCall("user32\IsWindowVisible", "Ptr", hwnd))
            {
                LLARS_DeveloperTrailCaptureDepth -= 1
                LLARS_DeveloperDetectionResumeAfterCapture(detectionToken)
                return -1
            }
        }
    }
    return 1
}

LLARS_DeveloperTrailResumeAfterCapture(wasHidden)
{
    global LLARS_DeveloperTrailCaptureDepth, LLARS_DeveloperTrailDirty
    global LLARS_DeveloperTrailOverlayHwnd, LLARS_DeveloperTrailEnabled
    global LLARS_DeveloperTrailLastHwnd, LLARS_DeveloperTrailLastGeometry
    if (wasHidden!=1)
        return
    wasCritical := A_IsCritical
    Critical, On
    LLARS_DeveloperDetectionResumeAfterCapture(wasHidden)
    LLARS_DeveloperTrailCaptureDepth := Max(0,LLARS_DeveloperTrailCaptureDepth-1)
    if (LLARS_DeveloperTrailCaptureDepth || !LLARS_DeveloperTrailCanShow())
    {
        Critical, % wasCritical ? wasCritical : "Off"
        return
    }
    ; Restore the existing surface without allocating another bitmap when
    ; no new path or settings change arrived during verification.
    hwnd := LLARS_DeveloperTrailOverlayHwnd
    if (!LLARS_DeveloperTrailDirty && hwnd && DllCall("user32\IsWindow","Ptr",hwnd)
        && LLARS_DeveloperTrailGeometry(LLARS_DeveloperTrailLastHwnd,sx,sy,w,h)
        && LLARS_DeveloperTrailLastGeometry=sx . "," . sy . "," . w . "," . h
        && !DllCall("user32\IsIconic","Ptr",LLARS_DeveloperTrailLastHwnd))
    {
        DllCall("user32\ShowWindow","Ptr",hwnd,"Int",8)
        LLARS_DeveloperTrailDirty := !DllCall("user32\IsWindowVisible","Ptr",hwnd)
    }
    else
        LLARS_DeveloperTrailDirty := true
    Critical, % wasCritical ? wasCritical : "Off"
    if (LLARS_DeveloperTrailDirty)
        LLARS_DeveloperTrailRedrawLast()
}

LLARS_DeveloperTrailCheckOverlay()
{
    global LLARS_DeveloperTrailOverlayHwnd, LLARS_DeveloperTrailLastHwnd, LLARS_DeveloperTrailLastGeometry
    global LLARS_DeveloperTrailDirty, LLARS_DeveloperTrailCaptureDepth
    if !LLARS_DeveloperTrailCanShow()
    {
        LLARS_DeveloperTrailStop()
        return
    }
    if (!LLARS_DeveloperTrailLastHwnd)
        return
    if (!LLARS_DeveloperTrailGeometry(LLARS_DeveloperTrailLastHwnd,sx,sy,w,h)
        || DllCall("user32\IsIconic","Ptr",LLARS_DeveloperTrailLastHwnd))
    {
        LLARS_DeveloperTrailClearOverlay()
        LLARS_DeveloperTrailDirty := true
        return
    }
    if (LLARS_DeveloperTrailLastGeometry!=sx . "," . sy . "," . w . "," . h)
    {
        LLARS_DeveloperTrailClearOverlay()
        LLARS_DeveloperTrailDirty := true
    }
    if (LLARS_DeveloperTrailCaptureDepth)
        return
    if (LLARS_DeveloperTrailDirty || !LLARS_DeveloperTrailOverlayHwnd
        || !DllCall("user32\IsWindowVisible","Ptr",LLARS_DeveloperTrailOverlayHwnd))
        LLARS_DeveloperTrailRedrawLast()
}

LLARS_DeveloperTrailClearOverlay()
{
    global LLARS_DeveloperTrailOverlayHwnd
    if (LLARS_DeveloperTrailOverlayHwnd)
        Gui, LLARSPath:Destroy
    LLARS_DeveloperTrailOverlayHwnd := 0
}

LLARS_DeveloperTrailStop(clearHistory := false)
{
    global LLARS_DeveloperTrailMonitor, LLARS_DeveloperTrailSession, LLARS_DeveloperTrailRevision
    global LLARS_DeveloperTrailLastHwnd, LLARS_DeveloperTrailLastGeometry
    global LLARS_DeveloperTrailHistory, LLARS_DeveloperTrailDirty, LLARS_DeveloperTrailDisplayAttached
    wasCritical := A_IsCritical
    Critical, On
    LLARS_DeveloperTrailDisplayAttached := false
    if IsObject(LLARS_DeveloperTrailMonitor)
        SetTimer, % LLARS_DeveloperTrailMonitor, Off
    LLARS_DeveloperTrailRevision += 1
    LLARS_DeveloperTrailDirty := true
    LLARS_DeveloperTrailClearOverlay()
    if (clearHistory)
    {
        LLARS_DeveloperTrailSession += 1
        LLARS_DeveloperTrailDirty := false
        LLARS_DeveloperTrailLastHwnd := 0
        LLARS_DeveloperTrailLastGeometry := ""
        LLARS_DeveloperTrailHistory := []
    }
    Critical, % wasCritical ? wasCritical : "Off"
}

; Mouse-path appearance settings are private per-user preferences. No changes to
; shared settings, the mouse backend or any gameplay timing are involved.
LLARS_DeveloperTrailDefaultStyle()
{
    return {ColorMode:"Heat gradient", LineColor:"54E0FF", EndColor:"FF7448", LineWidth:4, CaptureEnabled:1, HistoryEnabled:1, HistoryLimit:50}
}

LLARS_DeveloperTrailSettingsFile()
{
    folder := LLARS_StorageRoot()
    return folder . "\DeveloperMousePath.ini"
}

LLARS_DeveloperTrailNormalizeColor(value, fallback := "54E0FF")
{
    value := Trim(value)
    if (SubStr(value, 1, 1) = "#")
        value := SubStr(value, 2)
    else if (SubStr(value, 1, 2) = "0x")
        value := SubStr(value, 3)
    if !RegExMatch(value, "i)^[0-9a-f]{6}$")
        return fallback
    StringUpper, value, value
    return value
}

LLARS_DeveloperTrailColorRef(rgb)
{
    rgb := LLARS_DeveloperTrailNormalizeColor(rgb)
    ; AHK v1 marks strings built by concatenating "0x" as nonnumeric.
    ; Using those strings in arithmetic made each channel 0 (black pens).
    ; Convert the two hexadecimal digits explicitly, without coercion.
    red := LLARS_DeveloperTrailHexByte(SubStr(rgb, 1, 2))
    green := LLARS_DeveloperTrailHexByte(SubStr(rgb, 3, 2))
    blue := LLARS_DeveloperTrailHexByte(SubStr(rgb, 5, 2))
    return (blue << 16) | (green << 8) | red
}

LLARS_DeveloperTrailHexByte(hexPair)
{
    digits := "0123456789ABCDEF"
    StringUpper, hexPair, hexPair
    first := InStr(digits, SubStr(hexPair, 1, 1), true) - 1
    second := InStr(digits, SubStr(hexPair, 2, 1), true) - 1
    return (first * 16) + second
}

LLARS_DeveloperTrailColorMode(value)
{
    for _,mode in ["Heat gradient","Cool gradient","Purple to gold","Custom gradient","Solid color"]
        if (value=mode)
            return mode
    return "Heat gradient"
}

LLARS_DeveloperTrailPalette(style,count)
{
    colors := []
    mode := LLARS_DeveloperTrailColorMode(style.ColorMode)
    start := LLARS_DeveloperTrailNormalizeColor(style.LineColor)
    finish := LLARS_DeveloperTrailNormalizeColor(style.EndColor,"FF7448")
    stops := mode="Heat gradient" ? ["4674FF","38D9F4","76E859","FFD44D","FF5438"]
        : mode="Cool gradient" ? ["695BFF","4B9BFF","4DE1F5","73FFD1"]
        : mode="Purple to gold" ? ["8B57E8","DC70EA","FF8EA0","FFE26B"]
        : mode="Custom gradient" ? [start,finish] : [start,start]
    Loop, %count%
    {
        t := count=1 ? 1.0 : (A_Index-1)/(count-1)
        pos := t*(stops.Length()-1)
        i := Min(stops.Length()-1,1+Floor(pos)), f := pos-(i-1)
        rgb := ""
        Loop, 3
        {
            at := 2*A_Index-1
            lo := LLARS_DeveloperTrailHexByte(SubStr(stops[i],at,2))
            hi := LLARS_DeveloperTrailHexByte(SubStr(stops[i+1],at,2))
            rgb .= Format("{:02X}",Round(lo+(hi-lo)*f))
        }
        colors.Push(rgb)
    }
    return colors
}

LLARS_DeveloperTrailLoadStyle()
{
    style := LLARS_DeveloperTrailDefaultStyle()
    file := LLARS_DeveloperTrailSettingsFile()
    IniRead, value, %file%, Appearance, ColorMode, Heat gradient
    style.ColorMode := LLARS_DeveloperTrailColorMode(value)
    IniRead, value, %file%, Appearance, EndColor, % style.EndColor
    style.EndColor := LLARS_DeveloperTrailNormalizeColor(value,style.EndColor)
    IniRead, value, %file%, Appearance, LineColor, % style.LineColor
    style.LineColor := LLARS_DeveloperTrailNormalizeColor(value, style.LineColor)
    IniRead, value, %file%, Appearance, LineWidth, % style.LineWidth
    if (RegExMatch(value, "^\d{1,2}$") && value >= 1 && value <= 16)
        style.LineWidth := value + 0
    IniRead, value, %file%, Appearance, CaptureEnabled, 1
    style.CaptureEnabled := (value != "0") ? 1 : 0
    IniRead, value, %file%, Appearance, HistoryEnabled, % style.HistoryEnabled
    style.HistoryEnabled := (value = "1") ? 1 : 0
    IniRead, value, %file%, Appearance, HistoryLimit, % style.HistoryLimit
    if (RegExMatch(value, "^\d{1,3}$") && value >= 1 && value <= 250)
        style.HistoryLimit := value + 0
    return style
}

LLARS_DeveloperTrailSaveStyle(style)
{
    file := LLARS_DeveloperTrailSettingsFile()
    data := "[Appearance]`r`n"
    for key, value in style
        data .= key . "=" . value . "`r`n"
    return LLARS_WriteTextAtomic(file,data,"UTF-16",true)
}

; Changing appearance or history preferences re-renders completed paths,
; without initiating mouse movement or replaying any actions.
LLARS_DeveloperTrailRedrawLast()
{
    global LLARS_DeveloperTrailEnabled, LLARS_DeveloperTrailLastHwnd, LLARS_DeveloperTrailLastGeometry
    global LLARS_DeveloperTrailHistory, LLARS_DeveloperTrailDirty, LLARS_DeveloperTrailRevision
    global LLARS_DeveloperTrailCaptureDepth, LLARS_DeveloperTrailRendering
    global LLARS_DeveloperTrailLastDrawError
    if (!LLARS_DeveloperTrailCanShow() || !LLARS_DeveloperTrailLastHwnd
        || LLARS_DeveloperTrailCaptureDepth || LLARS_DeveloperTrailRendering)
        return false
    hwnd := LLARS_DeveloperTrailLastHwnd
    requestedRevision := LLARS_DeveloperTrailRevision
    if (!LLARS_DeveloperTrailGeometry(hwnd,sx,sy,w,h)
        || DllCall("user32\IsIconic","Ptr",hwnd))
        return false
    wasCritical := A_IsCritical
    Critical, On
    if (!LLARS_DeveloperTrailCanShow() || LLARS_DeveloperTrailCaptureDepth || LLARS_DeveloperTrailRendering
        || requestedRevision!=LLARS_DeveloperTrailRevision || hwnd!=LLARS_DeveloperTrailLastHwnd)
    {
        Critical, % wasCritical ? wasCritical : "Off"
        return false
    }
    history := []
    for _, entry in LLARS_DeveloperTrailHistory
        if (entry.Hwnd=hwnd && entry.W=w && entry.H=h)
            history.Push(entry)
    limit := LLARS_DeveloperTrailHistoryLimit()
    while (history.Length()>limit)
        history.RemoveAt(1)
    if (!history.Length())
    {
        Critical, % wasCritical ? wasCritical : "Off"
        return false
    }
    LLARS_DeveloperTrailLastGeometry := sx . "," . sy . "," . w . "," . h
    revision := LLARS_DeveloperTrailRevision
    LLARS_DeveloperTrailRendering := true
    Critical, % wasCritical ? wasCritical : "Off"
    drawError := 0
    try shown := LLARS_DeveloperTrailDraw(history,sx,sy,w,h,drawError,revision)
    catch
        shown := false, drawError := -1
    finally
        LLARS_DeveloperTrailRendering := false
    Critical, On
    if (revision=LLARS_DeveloperTrailRevision)
        LLARS_DeveloperTrailDirty := !shown
    Critical, % wasCritical ? wasCritical : "Off"
    if (shown)
        LLARS_DeveloperTrailLastDrawError := ""
    else if (drawError && LLARS_DeveloperTrailLastDrawError!=drawError)
    {
        LLARS_DeveloperTrailLastDrawError := drawError
        LLARS_DeveloperAction("Mouse path overlay || Recorded path retained; display retry pending || Windows error: " . drawError)
    }
    return shown
}

LLARS_DeveloperTrailTrim()
{
    global LLARS_DeveloperTrailHistory, LLARS_DeveloperTrailRevision, LLARS_DeveloperTrailDirty
    wasCritical := A_IsCritical
    Critical, On
    limit := LLARS_DeveloperTrailHistoryLimit()
    while (IsObject(LLARS_DeveloperTrailHistory) && LLARS_DeveloperTrailHistory.Length()>limit)
        LLARS_DeveloperTrailHistory.RemoveAt(1)
    LLARS_DeveloperTrailRevision += 1
    LLARS_DeveloperTrailDirty := true
    Critical, % wasCritical ? wasCritical : "Off"
}

LLARS_DeveloperTrailClearNow()
{
    global LLARS_DeveloperTrailEnabled
    LLARS_DeveloperTrailStop(true)
    LLARS_DeveloperTrailEnable(LLARS_DeveloperTrailEnabled)
    LLARS_DeveloperTrailUpdateButton()
    GuiControl, PathCfg:, LLARSPathSettingsStatus, Path history cleared. New movements will be recorded if enabled.
}

LLARS_DeveloperTrailSettingsOpen()
{
    global LLARS_DeveloperTrailSettingsHwnd, LLARS_DeveloperTrailStyle, LLARS_DeveloperTrailEnabled
    global LLARSPathEnabled, LLARSPathCaptureEnabled, LLARSPathLineColor, LLARSPathLineWidth
    global LLARSPathHistoryEnabled, LLARSPathHistoryLimit
    global LLARSPathColorMode, LLARSPathEndColor, LLARSPathSettingsStatus, DeveloperGuiHwnd
    global LLARSPathAgePreview, LLARSPathStartPicker, LLARSPathEndPicker
    if (!DeveloperGuiHwnd || !DllCall("IsWindow", "Ptr", DeveloperGuiHwnd))
        return
    if (LLARS_DeveloperTrailSettingsHwnd && DllCall("IsWindow", "Ptr", LLARS_DeveloperTrailSettingsHwnd))
    {
        Gui, PathCfg:Show
        WinActivate, % "ahk_id " . LLARS_DeveloperTrailSettingsHwnd
        return
    }
    if !IsObject(LLARS_DeveloperTrailStyle)
        LLARS_DeveloperTrailStyle := LLARS_DeveloperTrailLoadStyle()
    style := LLARS_DeveloperTrailStyle
    Gui, PathCfg:New, +HwndLLARS_DeveloperTrailSettingsHwnd +AlwaysOnTop +OwnDialogs
    Gui, PathCfg:Margin, 0, 0
    Gui, PathCfg:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualBanner("PathCfg", 560, 75)
    Gui, PathCfg:Font, % LLARS_ThemeFont("s14 Bold cFFFFFF"), Segoe UI
    Gui, PathCfg:Add, Text, x12 y7 w536 h26 Center BackgroundTrans, LLARS
    Gui, PathCfg:Font, % LLARS_ThemeFont("s10 Bold cDCE7F4"), Segoe UI
    Gui, PathCfg:Add, Text, x12 y36 w536 h22 Center BackgroundTrans, Mouse Path Settings
    LLARS_VisualCard("PathCfg", 18, 90, 524, 419)
    Gui, PathCfg:Font, % LLARS_ThemeFont("s10 Bold c173A61"), Segoe UI
    checked := LLARS_DeveloperTrailEnabled ? "Checked" : ""
    Gui, PathCfg:Add, Checkbox, x34 y106 w485 h24 BackgroundTrans vLLARSPathEnabled %checked%, Show recorded mouse paths in Developer Mode
    Gui, PathCfg:Font, % LLARS_ThemeFont("s9 Norm c51677E"), Segoe UI
    recordingChecked := style.CaptureEnabled ? "Checked" : ""
    Gui, PathCfg:Add, Checkbox, x35 y132 w485 h22 BackgroundTrans vLLARSPathCaptureEnabled %recordingChecked%, Record paths even when Developer Mode is closed
    Gui, PathCfg:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, PathCfg:Add, GroupBox, x31 y158 w498 h194, Path appearance
    Gui, PathCfg:Font, % LLARS_ThemeFont("s9 Norm c24324A"), Segoe UI
    Gui, PathCfg:Add, Text, x46 y185 w70 h21 BackgroundTrans, Colors
    Gui, PathCfg:Add, DropDownList, x130 y182 w220 r5 vLLARSPathColorMode gDeveloperTrailColorEdited, Heat gradient|Cool gradient|Purple to gold|Custom gradient|Solid color
    GuiControl, PathCfg:ChooseString, LLARSPathColorMode, % style.ColorMode
    Gui, PathCfg:Add, Text, x390 y185 w55 h21 BackgroundTrans, Width
    Gui, PathCfg:Add, Edit, x457 y182 w56 h25 Number vLLARSPathLineWidth, % style.LineWidth
    Gui, PathCfg:Add, UpDown, Range1-16, % style.LineWidth
    Gui, PathCfg:Add, Text, x46 y219 w80 h21 BackgroundTrans, Start / solid
    Gui, PathCfg:Add, Edit, x130 y216 w100 h25 vLLARSPathLineColor gDeveloperTrailColorEdited, % "#" . style.LineColor
    Gui, PathCfg:Add, Button, x240 y216 w86 h25 gDeveloperTrailChooseLineColor hwndstartPicker, Pick color
    Gui, PathCfg:Add, Text, x46 y253 w80 h21 BackgroundTrans, End color
    Gui, PathCfg:Add, Edit, x130 y250 w100 h25 vLLARSPathEndColor gDeveloperTrailColorEdited, % "#" . style.EndColor
    Gui, PathCfg:Add, Button, x240 y250 w86 h25 gDeveloperTrailChooseEndColor hwndendPicker, Pick color
    Gui, PathCfg:Add, Text, x344 y216 w170 h58 Wrap BackgroundTrans, Custom colors apply to Custom gradient or Solid color.
    LLARSPathStartPicker := startPicker, LLARSPathEndPicker := endPicker
    LLARSPathAgePreview := []
    for i,rgb in LLARS_DeveloperTrailPalette(style,12)
    {
        x := 46+(i-1)*39
        Gui, PathCfg:Add, Progress, % "x" . x . " y293 w39 h18 -Theme c" . rgb . " Background" . rgb . " hwndageSwatch Range0-100", 100
        LLARSPathAgePreview.Push(ageSwatch)
    }
    Gui, PathCfg:Add, Text, x46 y317 w150 h22 BackgroundTrans, Oldest retained path
    Gui, PathCfg:Add, Text, x362 y317 w152 h22 Right BackgroundTrans, Newest path
    Gui, PathCfg:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, PathCfg:Add, GroupBox, x31 y360 w498 h101, Rolling history
    Gui, PathCfg:Font, % LLARS_ThemeFont("s9 Norm c24324A"), Segoe UI
    rollingChecked := style.HistoryEnabled ? "Checked" : ""
    Gui, PathCfg:Add, Checkbox, x46 y383 w255 h23 BackgroundTrans vLLARSPathHistoryEnabled gDeveloperTrailHistoryToggle %rollingChecked%, Keep previous movement paths
    Gui, PathCfg:Add, Edit, x362 y382 w120 h25 Number vLLARSPathHistoryLimit, % style.HistoryLimit
    Gui, PathCfg:Add, UpDown, Range1-250, % style.HistoryLimit
    if (!style.HistoryEnabled)
        GuiControl, PathCfg:Disable, LLARSPathHistoryLimit
    Gui, PathCfg:Font, % LLARS_ThemeFont("s9 Norm c51677E"), Segoe UI
    Gui, PathCfg:Add, Text, x46 y418 w331 h37 Wrap BackgroundTrans, Keep 1–250 paths in memory until the script closes.
    Gui, PathCfg:Add, Button, x386 y420 w127 h28 gDeveloperTrailClearNow, Clear paths
    Gui, PathCfg:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, PathCfg:Add, Text, x36 y469 w492 h32 Center BackgroundTrans vLLARSPathSettingsStatus, % "Retained: " . LLARS_DeveloperTrailHistoryCaption() . ". Apply to save preferences."
    Gui, PathCfg:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, PathCfg:Add, Button, x32 y526 w146 h32 gDeveloperTrailSettingsReset, Reset Defaults
    Gui, PathCfg:Add, Button, x207 y526 w146 h32 gDeveloperTrailSettingsApply, Apply
    Gui, PathCfg:Add, Button, x382 y526 w146 h32 gDeveloperTrailSettingsClose, Close
    LLARS_DeveloperTrailSettingsPreviewHex()
    Gui, PathCfg:Show, w560 h575, LLARS Mouse Path Settings
    LLARS_VisualFinish("PathCfg")
}

LLARS_DeveloperTrailSettingsClose()
{
    global LLARS_DeveloperTrailSettingsHwnd
    if (LLARS_DeveloperTrailSettingsHwnd)
        Gui, PathCfg:Destroy
    LLARS_DeveloperTrailSettingsHwnd := 0
}

LLARS_DeveloperTrailSettingsApply()
{
    global LLARS_DeveloperTrailStyle, LLARS_DeveloperTrailEnabled
    global LLARS_DeveloperTrailRevision, LLARS_DeveloperTrailDirty
    global LLARSPathEnabled, LLARSPathCaptureEnabled, LLARSPathLineColor, LLARSPathLineWidth
    global LLARSPathHistoryEnabled, LLARSPathHistoryLimit, LLARSPathColorMode, LLARSPathEndColor
    Gui, PathCfg:Submit, NoHide
    if (LLARSPathHistoryLimit = "")
        LLARSPathHistoryLimit := IsObject(LLARS_DeveloperTrailStyle) ? LLARS_DeveloperTrailStyle.HistoryLimit : 50
    mode := LLARS_DeveloperTrailColorMode(LLARSPathColorMode)
    if ((mode="Custom gradient" || mode="Solid color") && !RegExMatch(Trim(LLARSPathLineColor), "i)^(?:#|0x)?[0-9a-f]{6}$"))
    {
        MsgBox, 0x40030, Mouse Path Settings, Line color must be a six-digit RGB hex value such as #54E0FF.
        return false
    }
    if (mode="Custom gradient" && !RegExMatch(Trim(LLARSPathEndColor),"i)^(?:#|0x)?[0-9a-f]{6}$"))
    {
        MsgBox, 0x40030, Mouse Path Settings, End color must be a six-digit RGB hex value.
        return false
    }
    if (!RegExMatch(LLARSPathLineWidth, "^\d{1,2}$") || LLARSPathLineWidth < 1 || LLARSPathLineWidth > 16)
    {
        MsgBox, 0x40030, Mouse Path Settings, Line width must be between 1 and 16 pixels.
        return false
    }
    if (!RegExMatch(Trim(LLARSPathHistoryLimit), "^\d{1,3}$") || LLARSPathHistoryLimit < 1 || LLARSPathHistoryLimit > 250)
    {
        MsgBox, 0x40030, Mouse Path Settings, Enter a whole-number history limit from 1 to 250.
        return false
    }
    style := {ColorMode:mode,LineColor:LLARS_DeveloperTrailNormalizeColor(LLARSPathLineColor,LLARS_DeveloperTrailStyle.LineColor)
        , EndColor:LLARS_DeveloperTrailNormalizeColor(LLARSPathEndColor,LLARS_DeveloperTrailStyle.EndColor)
        , LineWidth:LLARSPathLineWidth + 0
        , CaptureEnabled:(LLARSPathCaptureEnabled=1 ? 1 : 0)
        , HistoryEnabled:(LLARSPathHistoryEnabled = 1) ? 1 : 0
        , HistoryLimit:LLARSPathHistoryLimit + 0}
    if !LLARS_DeveloperTrailSaveStyle(style)
    {
        GuiControl, PathCfg:, LLARSPathSettingsStatus, Could not save preferences. No changes applied.
        return false
    }
    LLARS_DeveloperTrailStyle := style
    if (!style.CaptureEnabled)
        LLARS_DeveloperTrailStop(true)
    else
        LLARS_DeveloperTrailTrim()
    LLARS_DeveloperTrailRevision += 1
    LLARS_DeveloperTrailDirty := true
    GuiControl, PathCfg:, LLARSPathLineColor, % "#" . style.LineColor
    GuiControl, PathCfg:, LLARSPathEndColor, % "#" . style.EndColor
    LLARS_DeveloperTrailSettingsPreviewHex()
    LLARS_DeveloperTrailEnable(LLARSPathEnabled = 1)
    LLARS_DeveloperTrailUpdateButton()
    message := !style.CaptureEnabled ? "Recording off; history cleared." : ("Retained: " . LLARS_DeveloperTrailHistoryCaption() . (LLARS_DeveloperTrailEnabled ? " paths; overlay on." : " paths; overlay hidden."))
    GuiControl,  % "PathCfg:+" . LLARS_ThemeFont("c166B3B"), LLARSPathSettingsStatus
    GuiControl, PathCfg:, LLARSPathSettingsStatus, % "SAVED  -  " . message
    return true
}

LLARS_DeveloperTrailSettingsReset()
{
    style := LLARS_DeveloperTrailDefaultStyle()
    GuiControl, PathCfg:, LLARSPathEnabled, 1
    GuiControl, PathCfg:, LLARSPathCaptureEnabled, 1
    GuiControl, PathCfg:, LLARSPathLineColor, % "#" . style.LineColor
    GuiControl, PathCfg:, LLARSPathLineWidth, % style.LineWidth
    GuiControl, PathCfg:, LLARSPathHistoryEnabled, % style.HistoryEnabled
    GuiControl, PathCfg:, LLARSPathHistoryLimit, % style.HistoryLimit
    LLARS_DeveloperTrailSettingsHistoryToggle()
    GuiControl, PathCfg:, LLARSPathEndColor, % "#" . style.EndColor
    GuiControl, PathCfg:ChooseString, LLARSPathColorMode, % style.ColorMode
    LLARS_DeveloperTrailSettingsPreviewHex()
    GuiControl,  % "PathCfg:+" . LLARS_ThemeFont("c173A61"), LLARSPathSettingsStatus
    GuiControl, PathCfg:, LLARSPathSettingsStatus, Defaults selected. Click Apply to save.
}

LLARS_DeveloperTrailSettingsHistoryToggle()
{
    GuiControlGet, rolling, PathCfg:, LLARSPathHistoryEnabled
    if (rolling)
        GuiControl, PathCfg:Enable, LLARSPathHistoryLimit
    else
        GuiControl, PathCfg:Disable, LLARSPathHistoryLimit
}

; Show a live preview for valid typed hex codes. The overlay itself is only
; updated by Apply, never while the user is typing or opening the picker.
LLARS_DeveloperTrailSettingsPreviewHex()
{
    global LLARSPathAgePreview, LLARSPathStartPicker, LLARSPathEndPicker
    GuiControlGet, mode, PathCfg:, LLARSPathColorMode
    GuiControlGet, typed, PathCfg:, LLARSPathLineColor
    GuiControlGet, ending, PathCfg:, LLARSPathEndColor
    mode := LLARS_DeveloperTrailColorMode(mode)
    GuiControl, % "PathCfg:" . (mode="Custom gradient" || mode="Solid color" ? "Enable" : "Disable"), LLARSPathLineColor
    GuiControl, % "PathCfg:" . (mode="Custom gradient" ? "Enable" : "Disable"), LLARSPathEndColor
    GuiControl, % "PathCfg:" . (mode="Custom gradient" || mode="Solid color" ? "Enable" : "Disable"), %LLARSPathStartPicker%
    GuiControl, % "PathCfg:" . (mode="Custom gradient" ? "Enable" : "Disable"), %LLARSPathEndPicker%
    style := {ColorMode:mode,LineColor:LLARS_DeveloperTrailNormalizeColor(typed),EndColor:LLARS_DeveloperTrailNormalizeColor(ending,"FF7448")}
    if IsObject(LLARSPathAgePreview)
        for i,rgb in LLARS_DeveloperTrailPalette(style,LLARSPathAgePreview.Length())
        {
            handle := LLARSPathAgePreview[i]
            ref := LLARS_DeveloperTrailColorRef(rgb)
            DllCall("SendMessageW","Ptr",handle,"UInt",0x409,"Ptr",0,"Ptr",ref)
            DllCall("SendMessageW","Ptr",handle,"UInt",0x2001,"Ptr",0,"Ptr",ref)
        }
}

; ChooseColorW is the native Windows picker; selecting a color fills the
; independent editable #RRGGBB field, rather than storing an opaque color id.
LLARS_DeveloperTrailSettingsPickColor(which)
{
    global LLARS_DeveloperTrailSettingsHwnd
    control := which="End" ? "LLARSPathEndColor" : "LLARSPathLineColor"
    GuiControlGet, current, PathCfg:, %control%
    fallback := "54E0FF"
    rgb := LLARS_DeveloperTrailNormalizeColor(current, fallback)
    VarSetCapacity(customColors, 64, 0)
    bytes := (A_PtrSize = 8) ? 72 : 36
    VarSetCapacity(choose, bytes, 0)
    NumPut(bytes, choose, 0, "UInt")
    NumPut(LLARS_DeveloperTrailSettingsHwnd, choose, (A_PtrSize = 8) ? 8 : 4, "Ptr")
    offset := (A_PtrSize = 8) ? 24 : 12
    NumPut(LLARS_DeveloperTrailColorRef(rgb), choose, offset, "UInt")
    NumPut(&customColors, choose, (A_PtrSize = 8) ? 32 : 16, "Ptr")
    NumPut(0x3, choose, (A_PtrSize = 8) ? 40 : 20, "UInt")
    if !DllCall("comdlg32\ChooseColorW", "Ptr", &choose, "Int")
        return
    colorRef := NumGet(choose, offset, "UInt")
    selected := Format("{:02X}{:02X}{:02X}", colorRef & 255, (colorRef >> 8) & 255, (colorRef >> 16) & 255)
    GuiControl, PathCfg:, %control%, % "#" . selected
    LLARS_DeveloperTrailSettingsPreviewHex()
    GuiControl, PathCfg:, LLARSPathSettingsStatus, % "Selected #" . selected . ". Click Apply to redraw the completed path."
}

; While Developer Mode is open, shows the Config.ini coordinate region that contains the current NaturalClick target.
LLARS_DeveloperCoordinateOverlay(x, y, section := "", scope := "script")
{
	global LLARS_SCRIPT_DIR, LLARS_CONFIG_FILE

	if !WinExist("Developer Mode ahk_class AutoHotkeyGUI")
		return false

	scope := Trim(scope)
	StringLower, scope, scope
	if scope in llars,framework,global
		configPath := LLARS_CONFIG_FILE
	else
		configPath := LLARS_SCRIPT_DIR . "\Config.ini"

	; LLARS_Click() passes the exact configured coordinate section so the
	; debugger does not have to guess which rectangle produced a randomized target.
	if (section = "")
	{
		if !IsFunc("LLARS_DeveloperClickTarget")
			return false
		section := LLARS_DeveloperClickTarget(x, y)
	}

	if (section = "" || !FileExist(configPath))
		return false

	xmin := LLARS_ConfigReadFile(configPath, section, "xmin", "ERROR")
	xmax := LLARS_ConfigReadFile(configPath, section, "xmax", "ERROR")
	ymin := LLARS_ConfigReadFile(configPath, section, "ymin", "ERROR")
	ymax := LLARS_ConfigReadFile(configPath, section, "ymax", "ERROR")

	if (xmin != "ERROR" && xmax != "ERROR" && ymin != "ERROR" && ymax != "ERROR")
	{
		xmin := Trim(xmin)
		xmax := Trim(xmax)
		ymin := Trim(ymin)
		ymax := Trim(ymax)
		if (xmin != "" && xmax != "" && ymin != "" && ymax != "")
		{
			LLARS_ShowCoordinatePreview(xmin, ymin, xmax, ymax)
			; Keep the target visible for the full NaturalClick.
			SetTimer, LLARS_HideDeveloperCoordinateOverlay, Off
			return true
		}
	}

	fixedX := LLARS_ConfigReadFile(configPath, section, "x", "ERROR")
	fixedY := LLARS_ConfigReadFile(configPath, section, "y", "ERROR")
	if (fixedX = "ERROR" || fixedY = "ERROR")
		return false

	fixedX := Trim(fixedX)
	fixedY := Trim(fixedY)
	if (fixedX = "" || fixedY = "")
		return false

	LLARS_ShowCoordinatePreview(fixedX - 5, fixedY - 5, fixedX + 5, fixedY + 5)
	; Keep the target visible for the full NaturalClick.
	SetTimer, LLARS_HideDeveloperCoordinateOverlay, Off
	return true
}

; Ends the Developer Mode coordinate overlay.
LLARS_DeveloperCoordinateOverlayHide(delay := 0)
{
	SetTimer, LLARS_HideDeveloperCoordinateOverlay, Off
	if (delay > 0)
	{
		delay := -Abs(Round(delay))
		SetTimer, LLARS_HideDeveloperCoordinateOverlay, %delay%
		return
	}

	LLARS_HideCoordinatePreview()
}

LLARS_HideDeveloperCoordinateOverlay:
LLARS_HideCoordinatePreview()
return

; Resolve the external application directly beneath the physical pointer for
; Setup capture. Foreground lookup alone can select a context-menu popup after
; the right mouse button is pressed, even though the click was in an app.
LLARS_CaptureSetupHoverWindow()
{
    VarSetCapacity(point, 8, 0)
    if !DllCall("user32\GetCursorPos", "Ptr", &point)
        return 0
    ; Win32 POINT is two signed 32-bit fields passed by value as 64 bits.
    pointedHwnd := DllCall("user32\WindowFromPoint", "Int64", NumGet(point, 0, "Int64"), "Ptr")
    if (!pointedHwnd)
        return 0
    rootHwnd := DllCall("user32\GetAncestor", "Ptr", pointedHwnd, "UInt", 2, "Ptr")
    if (rootHwnd)
        pointedHwnd := rootHwnd
    if (!LLARS_TargetingSafeWindow(pointedHwnd))
        return 0
    WinGetClass, pointedClass, ahk_id %pointedHwnd%
    ; A right-click may create a transient popup before the timer samples it.
    ; For native menus, use their owned root if it is a safe application window.
    if (pointedClass = "#32768")
    {
        ownerHwnd := DllCall("user32\GetAncestor", "Ptr", pointedHwnd, "UInt", 3, "Ptr")
        return (ownerHwnd != pointedHwnd && LLARS_TargetingSafeWindow(ownerHwnd)) ? ownerHwnd : 0
    }
    if (pointedClass = "tooltips_class32")
        return 0
    return pointedHwnd
}

; Capture client-relative coordinates using the actual window the user clicked.
; In Multiple mode a pre-click hover HWND survives native context-menu focus
; changes. A rectangle's second point must belong to that same client.
LLARS_CaptureRuneScapeClientPoint(ByRef clientX, ByRef clientY, ByRef capturedHwnd := "", requiredHwnd := 0, ByRef captureReason := "")
{
    global LLARS_RunRuneScapeHwnd, LLARS_ConfigCaptureHoverHwnd
    capturedHwnd := 0
    captureReason := "No eligible window"
    if (LLARS_TargetingIsUnlocked())
    {
        hwnd := LLARS_CaptureSetupHoverWindow()
        if (!hwnd)
            hwnd := LLARS_ConfigCaptureHoverHwnd
        if (!LLARS_TargetingSafeWindow(hwnd))
            return false
        if (requiredHwnd && hwnd != requiredHwnd)
        {
            captureReason := "Rectangle corners must use the same application"
            return false
        }
    }
    else
    {
        hwnd := 0
        if (LLARS_RunRuneScapeHwnd && DllCall("user32\IsWindow", "Ptr", LLARS_RunRuneScapeHwnd)
            && LLARS_IsRuneScapeWindow(LLARS_RunRuneScapeHwnd))
            hwnd := LLARS_RunRuneScapeHwnd
        if (!hwnd)
        {
            hwnd := DllCall("user32\GetForegroundWindow", "Ptr")
            if (!hwnd || !LLARS_IsRuneScapeWindow(hwnd))
                hwnd := LLARS_FindRuneScapeWindow()
        }
    }
    if (!hwnd)
        return false
    if !LLARS_AHI_CursorClientPoint(hwnd, clientX, clientY)
    {
        captureReason := "Could not read client-relative pointer position"
        return false
    }
    VarSetCapacity(clientRect, 16, 0)
    if !DllCall("user32\GetClientRect", "Ptr", hwnd, "Ptr", &clientRect)
    {
        captureReason := "Could not read window client area"
        return false
    }
    if !(clientX >= 0 && clientY >= 0 && clientX < NumGet(clientRect, 8, "Int")
        && clientY < NumGet(clientRect, 12, "Int"))
    {
        captureReason := "Pointer is outside the application client area"
        return false
    }
    capturedHwnd := hwnd
    return true
}

; Convert using the captured client when provided, not a transient foreground
; menu; other callers retain the existing target-resolution behavior.
LLARS_ClientToScreen(ByRef x, ByRef y, captureHwnd := 0)
{
    global LLARS_RunRuneScapeHwnd
    if (captureHwnd && LLARS_TargetingIsUnlocked())
        hwnd := LLARS_TargetingSafeWindow(captureHwnd) ? captureHwnd : 0
    else if (LLARS_TargetingIsUnlocked())
        hwnd := LLARS_TargetingForeground()
    else
    {
        hwnd := (LLARS_RunRuneScapeHwnd && DllCall("user32\IsWindow", "Ptr", LLARS_RunRuneScapeHwnd)
            && LLARS_IsRuneScapeWindow(LLARS_RunRuneScapeHwnd)) ? LLARS_RunRuneScapeHwnd : 0
        if (!hwnd)
        {
            hwnd := DllCall("user32\GetForegroundWindow", "Ptr")
            if (!hwnd || !LLARS_IsRuneScapeWindow(hwnd))
                hwnd := LLARS_FindRuneScapeWindow()
        }
    }
    if (!hwnd || !LLARS_AHI_ClientPointToScreen(x, y, hwnd, screenX, screenY))
        return false
    x := screenX, y := screenY
    return true
}

; Removes the temporary coordinate selection outline.
LLARS_HideCoordinatePreview()
{
	Gui, 14: Destroy
	Gui, 15: Destroy
	Gui, 16: Destroy
	Gui, 17: Destroy
}

; ================================================================
; |     COLORS GUI     -     COLORS GUI     -     COLORS GUI     |
; ================================================================

; Builds the color editor dynamically by using the type assigned to
; each configuration section. Sections marked type=color are
; automatically included without requiring their names in the script.
Color:
LLARS_ConfigCaptureActive := ""
LLARS_MainSavePosition()
Gui 1: Hide
LLARS_DeveloperUIAction("Setup", "Closed")
Gui Combo: Destroy
Gui 2: +LastFound +OwnDialogs +AlwaysOnTop +HwndLLARSConfigGuiHwnd
LLARS_VisualPrepare("2")
LLARS_VisualModalHeader("2", 320, "Colors")
LLARS_VisualCard("2", 12, 82, 296, 106)
Gui 2: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
DisableHotkey()
colorConfigFile := LLARS_SCRIPT_DIR . "\Config.ini"
allContents := LLARS_ConfigSectionList(colorConfigFile)
sectionList := " ***** Make a Selection ***** "

; Only add sections that are explicitly categorized as colors.
Loop, Parse, allContents, `n, `r
{
	currentSection := LLARS_NormalizeConfigSectionName(A_LoopField)
	if (currentSection = "")
		continue
	StringReplace, currentSection, currentSection, [, , All
	StringReplace, currentSection, currentSection, ], , All
	currentSection := Trim(currentSection)
	if (LLARS_ConfigSectionUsedByScript(colorConfigFile, A_ScriptFullPath, currentSection)
        && GetConfigType(colorConfigFile, currentSection) = "color")
		sectionList .= "|" currentSection
}

Gui, 2: Add, DropDownList, x30 y98 w260 vSectionList Choose1 gDropDownChanged1, % sectionList
Gui, 2: Add, Button, x30 y144 w128 h34 gDropDownChanged1, Capture Selected
Gui, 2: Add, Button, x166 y144 w124 h34 gClose1, Close
Gui 2: -Caption
Gui, 2: Show, w320 h198 Center, Colors
LLARS_VisualFinish("2")
LLARS_DeveloperUIAction("Colors")
Gui 2: -ToolWindow +E0x40000
return

; Closes the color editor and returns to the main LLARS GUI.
Close1:
LLARS_DeveloperUIAction("Colors", "Closed")
Gui 2: Destroy
LLARS_VisualRestoreMain()
EnableHotkey()
return

; Starts color selection after a valid section is selected.
DropDownChanged1:
GuiControlGet, selectedSection,, SectionList
if (selectedSection != " ***** Make a Selection ***** ")
	GoSub, ColorSelected
return

; Colors with coordinate= metadata use that exact point. When metadata is absent,
; LLARS also uses a uniquely matching x/y coordinate section by name. Standalone
; colors still ask for one physical right-click and sample that exact RGB value.
ColorSelected:
Gui, 2: Hide
LLARS_ActivateValidatedRuneScape()
x := ""
y := ""
ButtonText := selectedSection
colorConfigFile := LLARS_SCRIPT_DIR . "\Config.ini"
Sleep, 350
colorCoordinateSection := LLARS_ConfigReadFile(colorConfigFile, ButtonText, "coordinate", "ERROR")
colorCoordinateSection := Trim(colorCoordinateSection)
if (colorCoordinateSection = "" || colorCoordinateSection = "ERROR")
	colorCoordinateSection := LLARS_ColorMatchingPointSection(colorConfigFile, ButtonText)
if (colorCoordinateSection = "" || colorCoordinateSection = "ERROR")
{
	; Continue supporting scripts that use the shared [Pixel Coordinate]
	; as their shared color sample point.
	legacyColorX := LLARS_ConfigReadFile(colorConfigFile, "Pixel Coordinate", "x", "ERROR")
	legacyColorY := LLARS_ConfigReadFile(colorConfigFile, "Pixel Coordinate", "y", "ERROR")
	if legacyColorX is number
	{
		if legacyColorY is number
			colorCoordinateSection := "Pixel Coordinate"
	}
}
if (colorCoordinateSection = "" || colorCoordinateSection = "ERROR")
{
	colorHoverText := "Right-click the exact color for [ " . selectedSection . " ] | RGB: ------"
	LLARS_VisualCapturePrompt("11", "Update Colors", colorHoverText, 880)
    LLARS_ConfigCaptureActive := "color"
	SetTimer, CheckColorClick, 25
	return
}

x := LLARS_ConfigReadFile(colorConfigFile, colorCoordinateSection, "x", "ERROR")
y := LLARS_ConfigReadFile(colorConfigFile, colorCoordinateSection, "y", "ERROR")
if x is not number
{
	LLARS_CreatorConfigError(ButtonText . " references an invalid color coordinate section: " . colorCoordinateSection)
	Gui, 2: Destroy
	LLARS_VisualRestoreMain()
	EnableHotkey()
	return
}
if y is not number
{
	LLARS_CreatorConfigError(ButtonText . " references an invalid color coordinate section: " . colorCoordinateSection)
	Gui, 2: Destroy
	LLARS_VisualRestoreMain()
	EnableHotkey()
	return
}
PixelGetColor, color, %x%, %y%, RGB
GoSub, SaveColorSelection
return

LLARS_ColorMatchingPointSection(configFile, colorSection)
{
	colorToken := LLARS_DeveloperPixelSectionToken(colorSection)
	if (colorToken = "")
		return ""

	sections := LLARS_ConfigSectionList(configFile)
	matchedSection := ""
	Loop, Parse, sections, `n, `r
	{
		section := LLARS_NormalizeConfigSectionName(A_LoopField)
		if (section = "" || GetConfigType(configFile, section) != "coordinate")
			continue

		pointX := LLARS_ConfigReadFile(configFile, section, "x", "ERROR")
		pointY := LLARS_ConfigReadFile(configFile, section, "y", "ERROR")
		if pointX is not number
			continue
		if pointY is not number
			continue

		if (LLARS_DeveloperPixelSectionToken(section) != colorToken)
			continue

		if (matchedSection != "")
			return ""
		matchedSection := section
	}

	return matchedSection
}

; Captures one standalone RGB value directly from the RuneScape client.
CheckColorClick:
if GetKeyState("Esc", "P")
{
    GoSub, CancelConfigCapture
    Return
}

hoverColor := "------"
if LLARS_IsRuneScapeActive()
{
	MouseGetPos, hoverX, hoverY
	PixelGetColor, hoverColor, %hoverX%, %hoverY%, RGB
	if (hoverColor = "")
		hoverColor := "------"
	else
		StringUpper, hoverColor, hoverColor
}
colorHoverText := "Right-click the exact color for [ " . selectedSection . " ] | RGB: " . hoverColor
LLARS_VisualCapturePromptUpdate("11", colorHoverText)

if GetKeyState("RButton", "P")
{
	MouseGetPos, x, y
	PixelGetColor, color, %x%, %y%, RGB
	SetTimer, CheckColorClick, Off
    LLARS_ConfigCaptureActive := ""
	Gui 11: Destroy
	Gui 11u: Destroy
	GoSub, SaveColorSelection
	Sleep, 250
}
return

; Saves and displays the sampled RGB.
SaveColorSelection:
LLARS_ConfigCaptureActive := ""
StringUpper, color, color
colorKey := LLARS_GetColorKey(colorConfigFile, ButtonText)
LLARS_ConfigWriteFile(colorConfigFile, ButtonText, colorKey, color)
LLARS_ScriptBackupFlush()
duplicateColors := LLARS_ColorDuplicateSections(colorConfigFile, ButtonText, color)
LLARS_DeveloperAction("Color || " . ButtonText . " || RGB=" . color . ((duplicateColors != "") ? " || Matches=" . duplicateColors : ""), false)
LLARS_DeveloperColorConfigAction(ButtonText " | " colorKey " = " color . ((duplicateColors != "") ? " | Matches: " . duplicateColors : ""))
colorConfigDisplay := (colorConfigFile = LLARS_CONFIG_FILE) ? "shared settings" : "Config.ini"
LLARS_VisualColorNotice(ButtonText, color, duplicateColors, "Saved to " . colorConfigDisplay, 1800)
LLARS_DeveloperUIAction("Colors", "Closed")
Gui, 2: Destroy
LLARS_VisualRestoreMain()
EnableHotkey()
return

LLARS_ColorDuplicateSections(configFile, selectedSection, selectedColor)
{
	selectedColor := Trim(selectedColor)
	StringUpper, selectedColor, selectedColor
	duplicates := ""
	colorSections := LLARS_ConfigSectionList(configFile)
	Loop, Parse, colorSections, `n, `r
	{
		section := LLARS_NormalizeConfigSectionName(A_LoopField)
		StringReplace, section, section, [, , All
		StringReplace, section, section, ], , All
		section := Trim(section)
		if (section = "" || section = selectedSection)
			continue
		if (GetConfigType(configFile, section) != "color")
			continue
		otherKey := LLARS_GetColorKey(configFile, section)
		otherColor := LLARS_ConfigReadFile(configFile, section, otherKey, "ERROR")
		otherColor := Trim(otherColor)
		StringUpper, otherColor, otherColor
		if (otherColor = selectedColor)
		{
			if (duplicates != "")
				duplicates .= ", "
			duplicates .= section
		}
	}
	return duplicates
}

; ================================================================
; |     HOTKEY GUI     -     HOTKEY GUI     -     HOTKEY GUI     |
; ================================================================

; Builds the hotkey editor dynamically by using the type assigned to
; each configuration section. Sections marked type=hotkey are
; automatically included without requiring their names in the script.
;
; The hotkeyConfigFiles object records which INI file each section came from.
Hotkey:
LLARS_MainSavePosition()
Gui 1: Hide
LLARS_DeveloperUIAction("Setup", "Closed")
Gui Combo: Destroy
Gui 3: +LastFound +OwnDialogs +AlwaysOnTop +HwndLLARSHotkeyGuiHwnd
LLARS_VisualPrepare("3")
LLARS_VisualModalHeader("3", 320, "Hotkeys")
LLARS_VisualCard("3", 12, 82, 296, 176)
Gui 3: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
DisableHotkey()
scriptHotkeyConfigFile := LLARS_SCRIPT_DIR . "\Config.ini"
allContents := LLARS_ConfigSectionList(scriptHotkeyConfigFile)
llarsContents := LLARS_ConfigSectionList(LLARS_CONFIG_FILE)
sectionList := " ***** Make a Selection ***** | "
hotkeyConfigFiles := {}
configHotkeysFound := false

; Add a section header for Config.ini hotkeys.
sectionList .= "| ---- Script Hotkeys ---- "

; Add sections from Config.ini that are explicitly categorized as hotkeys.
Loop, Parse, allContents, `n
{
	currentSection := LLARS_NormalizeConfigSectionName(A_LoopField)
	if (currentSection = "")
		continue
	StringReplace, currentSection, currentSection, [, , All
	StringReplace, currentSection, currentSection, ], , All
	currentSection := Trim(currentSection)
	if (LLARS_ConfigSectionUsedByScript(scriptHotkeyConfigFile, A_ScriptFullPath, currentSection)
        && GetConfigType(scriptHotkeyConfigFile, currentSection) = "hotkey")
	{
		sectionList .= "|" currentSection
		hotkeyConfigFiles[currentSection] := scriptHotkeyConfigFile
		configHotkeysFound := true
	}
}

; Add a blank space between the Script Hotkeys and
; LLARS Hotkeys sections.
sectionList .= "| "

; Add a section header for shared settings hotkeys.
sectionList .= "| ---- LLARS Hotkeys ---- "

; Add sections from shared settings that are explicitly categorized as hotkeys.
Loop, Parse, llarsContents, `n
{
	currentSection := LLARS_NormalizeConfigSectionName(A_LoopField)
	if (currentSection = "")
		continue
	StringReplace, currentSection, currentSection, [, , All
	StringReplace, currentSection, currentSection, ], , All
	currentSection := Trim(currentSection)
	if (GetConfigType(LLARS_CONFIG_FILE, currentSection) = "hotkey")
	{
		displaySection := (currentSection = "Color/Coordinate/Hotkey Hotkey") ? "Setup/Pause/Resume" : currentSection
		sectionList .= "|" displaySection
		hotkeyConfigFiles[displaySection] := LLARS_CONFIG_FILE
	}
}

; Keeps the currently selected valid section locked separately
; from the dropdown selection.
selectedHotkeySection := ""
selectedHotkeyConfigFile := ""
Gui, 3: Add, DropDownList, x30 y98 w260 vSectionList Choose1 gDropDownChanged2, % sectionList
Gui, 3: Add, Text, x30 y131 w260 h20 Center vHotkeysText, Hotkeys will be displayed here
Gui, 3: Add, Hotkey, x60 y157 w200 h28 vChosenHotkey gHotkeyChanged Center Disabled, ** NONE **
Gui, 3: Add, Button, x42 y200 w236 h34 gClose2, Close Hotkeys
Gui 3: -Caption
Gui, 3: Show, w320 h270 Center, Hotkeys
LLARS_VisualFinish("3")
LLARS_DeveloperUIAction("Hotkeys")
Gui 3: -ToolWindow +E0x40000
return

; Closes the hotkey editor and returns to the main LLARS GUI.
Close2:
LLARS_DeveloperUIAction("Hotkeys", "Closed")
Gui 3: Destroy
LLARS_VisualRestoreMain()
EnableHotkey()
return

; Loads the existing hotkey for the selected section and prepares
; the hotkey control for a replacement value.
DropDownChanged2:
; A Check Setup Edit action invokes this label from another GUI's event.
; Always activate the actual Hotkeys GUI before enabling its edit control.
Gui, 3:Default
GuiControlGet, selectedSection, 3:, SectionList

; Always invalidate the previously selected hotkey first.
selectedHotkeySection := ""
selectedHotkeyConfigFile := ""

; Disable and clear the hotkey control until a valid section is selected.
GuiControl, Disable, ChosenHotkey
GuiControl,, ChosenHotkey, ** NONE **
if (selectedSection = "" || selectedSection = " " || selectedSection = " ***** Make a Selection ***** " || selectedSection = " ---- Script Hotkeys ---- " || selectedSection = " ---- LLARS Hotkeys ---- ")
{

	; Move focus away from the dropdown so keyboard letters cannot jump to another section while no hotkey section is selected.
	GuiControl, Focus, HotkeysText
	return
}

; Use the configuration file recorded when the dropdown was built.
configFile := hotkeyConfigFiles[selectedSection]

; If the selected entry is not a real configuration section, do nothing.
if (configFile = "")
{
	GuiControl, Focus, HotkeysText
	return
}

; Lock the valid section and configuration file independently
; from the dropdown selection.
selectedHotkeySection := selectedSection
selectedHotkeyConfigFile := configFile
configSection := selectedSection
if (selectedSection = "Setup/Pause/Resume" && LLARS_ConfigReadFile(configFile, selectedSection, "Hotkey", "ERROR") = "ERROR")
    configSection := "Color/Coordinate/Hotkey Hotkey"
selectedHotkeySection := configSection
existingHotkey := LLARS_ConfigReadFile(configFile, configSection, "Hotkey", "ERROR")
GuiControl,, ChosenHotkey, %existingHotkey%
GuiControl, Enable, ChosenHotkey
GoSub, ButtonClicked2
return

; Gives focus to the hotkey input control. Escape cancels the editor
; without restarting LLARS or spawning another main window.
ButtonClicked2:
if GetKeyState("Esc", "P")
{
    GoSub, Close2
    Return
}

GuiControl,, HotkeysText, Enter new hotkey
GuiControl, Focus, ChosenHotkey
return

; Saves the newly selected hotkey and displays the same confirmation
; overlay used by the other configuration editors.
HotkeyChanged:

; Do nothing unless a valid hotkey section was explicitly selected.
if (selectedHotkeySection = "" || selectedHotkeyConfigFile = "")
	return

Gui, 3: Submit, NoHide

; The Hotkey control fires while modifiers are still being pressed.
if !LLARS_IsValidConfigHotkey(ChosenHotkey)
	return

; Use the locked section and configuration file instead of whatever
; the dropdown may currently be highlighting.
LLARS_ConfigWriteFile(selectedHotkeyConfigFile, selectedHotkeySection, "Hotkey", ChosenHotkey)
LLARS_ScriptBackupFlush()
LLARS_DeveloperAction("Hotkey Config || " . selectedHotkeySection . " || " . ChosenHotkey, false)
if WinExist("Developer Mode ahk_class AutoHotkeyGUI")
	Gosub, LLARS_DeveloperAutoRefresh
if (selectedHotkeyConfigFile = LLARS_CONFIG_FILE)
{
	LLARS_CheckHotkeyConfig()
	hotkeyConfigDisplay := "shared settings"
}
else
	hotkeyConfigDisplay := "Config.ini"
LLARS_DeveloperUIAction("Hotkeys", "Closed")
Gui, 3: Destroy
LLARS_VisualConfigNotice("HOTKEY UPDATED", selectedHotkeySection . "  =  " . ChosenHotkey, "Saved to " . hotkeyConfigDisplay, 1500)
LLARS_VisualRestoreMain()
EnableHotkey()
return

; =============================================================================================================
; |     PAUSE/RESUME BUTTON LOGIC     -     PAUSE/RESUME BUTTON LOGIC     -     PAUSE/RESUME BUTTON LOGIC     |
; =============================================================================================================

; Pause and Resume use one non-blocking transition and one visible control.
TogglePauseResume:
if (!LLARS_RUNNING)
    Return
if (LLARS_PAUSED)
    GoSub, ResumeB
else
    GoSub, PauseB
Return

ResumeB:
if (!LLARS_PAUSED)
    Return
LLARS_PAUSED := false
LLARS_InsightsPause(false)
Pause, Off, 1
LLARS_DeveloperAction("Script || Resumed")
GuiControl, 1:, ScriptBlue, % LLARS_DisplayScriptName()
GuiControl, 1:, State3, Running
LLARS_VisualShowStatus("blue")
GuiControl, 1:, LLARSRunPauseButton, Pause
GuiControl, Dev:, DeveloperRunningText, Running
Return

PauseB:
if (LLARS_PAUSED || !LLARS_RUNNING)
    Return
if IsFunc("LLARS_AHI_ReleaseAllInput")
    LLARS_AHI_ReleaseAllInput()
LLARS_PAUSED := true
LLARS_InsightsPause(true)
LLARS_DeveloperAction("Script || Paused")
GuiControl, 1:, State2, Paused
GuiControl, 1:, ScriptRed, % LLARS_DisplayScriptName()
LLARS_VisualShowStatus("red")
GuiControl, 1:, LLARSRunPauseButton, Resume
GuiControl, Dev:, DeveloperRunningText, Paused
; Suspend the interrupted automation thread but return from this control callback.
Pause, On, 1
Return

; =========================================================================
; |     EXIT BUTTON     -     EXIT BUTTON     -     EXIT BUTTON           |
; =========================================================================

; Handles the Exit hotkey/button and normal GUI close event.
ExitB:
LLARS_DeveloperHotkey("Exit")
guiclose:
LLARS_MainSavePosition()

if (DeveloperGuiHwnd && WinExist("ahk_id " . DeveloperGuiHwnd))
	LLARS_DeveloperSavePosition(DeveloperGuiHwnd)

if IsFunc("LLARS_TimerStopAll")
	LLARS_TimerStopAll()
if IsFunc("LLARS_AHI_ReleaseAllInput")
	LLARS_AHI_ReleaseAllInput()
LLARS_InsightsFinalize("Stopped","Script window closed by the user.")
ExitApp

; Script Setup and Information launch the same LLARS-native reader. The
; originating window is hidden while Help is open, then restored on Close.
LLARS_ScriptSetupHelp:
LLARS_HelpOpen("script-context-setup", "Combo")
return

LLARS_ScriptInfoHelp:
LLARS_HelpOpen("script-context-information", "20")
return

LLARSHelpSearchChanged:
LLARS_HelpBuildTree()
return

LLARSHelpClear:
GuiControl, LLARSHelp:, LLARSHelpSearch,
LLARS_HelpBuildTree()
GuiControl, LLARSHelp:Focus, LLARSHelpSearch
return

LLARSHelpTreeEvent:
if (A_GuiEvent = "S" || A_GuiEvent = "Normal" || A_GuiEvent = "DoubleClick")
    LLARS_HelpTreeChosen(A_EventInfo, A_GuiEvent)
return

LLARSHelpHome:
LLARS_HelpQuickNavigate("welcome")
return

LLARSHelpQuickStart:
LLARS_HelpQuickNavigate("first-run")
return

LLARSHelpQuickFix:
LLARS_HelpQuickNavigate("troubleshooting")
return

LLARSHelpQuickAPI:
LLARS_HelpQuickNavigate("api-index")
return

LLARSHelpFontDown:
LLARS_HelpChangeFont(-1)
return

LLARSHelpFontUp:
LLARS_HelpChangeFont(1)
return

LLARSHelpBookmark:
LLARS_HelpToggleBookmark()
return

LLARSHelpShortcutsButton:
LLARS_HelpShowShortcuts()
return

LLARSHelpSearchPreview:
LLARS_HelpOpenPreview()
return

LLARSHelpClose:
LLARS_HelpClose()
return

LLARSHelpBack:
LLARS_HelpStepHistory(-1)
return

LLARSHelpForward:
LLARS_HelpStepHistory(1)
return

LLARSHelpGuiSize:
LLARS_HelpResize(A_GuiWidth, A_GuiHeight, A_EventInfo)
return

LLARSHelpGuiClose:
LLARSHelpGuiEscape:
LLARS_HelpClose()
return

; ===================================================================
; |     INFORMATION     -     INFORMATION     -     INFORMATION     |
; ===================================================================

; Builds the Information window with current LLARS/script hotkeys,
; shared options, developer/community resources, and project details.
Instructions:
LLARS_InstructionsShow()
return

InstructionsGuiClose:
InstructionsGuiEscape:
CloseInstructions:
LLARS_InstructionsClose()
return

InstructionsOpenColors:
LLARS_InstructionsClose()
GoSub, Color
return

InstructionsOpenCoordinates:
LLARS_InstructionsClose()
GoSub, Coordinates
return

InstructionsOpenHotkeys:
LLARS_InstructionsClose()
GoSub, Hotkey
return

InstructionsOpenTimer:
LLARS_InstructionsClose()
GoSub, LLARS_CustomComboTimer
return

Info:
LLARS_DeveloperHotkey("Information")
logout := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Logout", "option", "ERROR")
sleepoption := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Random Sleep", "option", "ERROR")
chance := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Random Sleep", "chance", "ERROR")

; Build the list of script hotkeys automatically.
scriptHotkeys := ""
if (LLARS_lhk1 != "")
	scriptHotkeys .= "Start: " . LLARS_lhk1 . "`n"
if (LLARS_lhk2 != "")
	scriptHotkeys .= "Information: " . LLARS_lhk2 . "`n"
if (LLARS_lhk3 != "")
	scriptHotkeys .= "Setup / Pause / Resume: " . LLARS_lhk3 . "`n"
if (LLARS_lhk4 != "")
	scriptHotkeys .= "Exit: " . LLARS_lhk4 . "`n"
if (LLARS_lhk5 != "")
	scriptHotkeys .= "Developer Mode: " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk5) . "`n"

; Read script-specific hotkeys from Config.ini.
configHotkeys := ""
sections := LLARS_ConfigSectionList("Config.ini")
Loop, Parse, sections, `n, `r
{
	section := A_LoopField
	if (section = "")
		continue
	type := LLARS_ConfigReadFile("Config.ini", section, "type", "ERROR")
	if (type = "hotkey")
	{
		hotkey := LLARS_ConfigReadFile("Config.ini", section, "hotkey", "ERROR")
		if (hotkey = "")
			hotkey := "Not Set"
		configHotkeys .= section . ": " . hotkey . "`n"
	}
}

; Add a blank line only when script-specific hotkeys actually exist.
if (configHotkeys != "")
{
	if (scriptHotkeys != "")
		scriptHotkeys .= "`n"
	scriptHotkeys .= configHotkeys
}

if (scriptHotkeys = "")
	scriptHotkeys := "No script hotkeys configured"
else
	scriptHotkeys := RTrim(scriptHotkeys, "`n`r")
LLARS_MainSavePosition()
Gui 3: hide
; Content-driven layout with evenly centered section titles, distinct
; separators, and breathable grouping. Action callbacks remain unchanged.
hotkeyLineCount := 0
Loop, Parse, scriptHotkeys, `n, `r
    hotkeyLineCount++
if (hotkeyLineCount < 1)
    hotkeyLineCount := 1
hotkeyRowHeight := 23
hotkeyHeight := hotkeyLineCount * hotkeyRowHeight + 8
hotkeyHeadingY := 86
hotkeyTextY := hotkeyHeadingY + 34
informationHeadingY := hotkeyTextY + hotkeyHeight + 16
optionsHeadingY := informationHeadingY + 33
optionsRow1Y := optionsHeadingY + 25
optionsRow2Y := optionsRow1Y + 23
optionsRow3Y := optionsRow2Y + 23
notesHeadingY := optionsRow3Y + 36
notesTextY := notesHeadingY + 34
notesTextHeight := 63
mitY := notesTextY + notesTextHeight + 8
createdY := mitY + 23
resourcesHeadingY := createdY + 38
resourceButtonY := resourcesHeadingY + 34
resourceButtonY2 := resourceButtonY + 40
resourceHelpY := resourceButtonY2 + 40
closeInfoY := resourceHelpY + 45
informationHeight := closeInfoY + 45

Gui 20: +AlwaysOnTop +OwnDialogs +LastFound +HwndLLARSInfoGuiHwnd -ToolWindow +E0x40000 -Caption
LLARS_VisualPrepare("20")
Gui 20: Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
LLARS_VisualBanner("20", 360, 73)
Gui 20: Font, % LLARS_ThemeFont("s16 Bold cFFFFFF"), Segoe UI
Gui 20: Add, Text, x14 y10 w332 h29 Center BackgroundTrans, LLARS
Gui 20: Font, % LLARS_ThemeFont("s11 Bold cDCE7F4"), Segoe UI
Gui 20: Add, Text, x14 y40 w332 h21 Center BackgroundTrans, Information
; Hotkey section: heading is a colored band, not body text.
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . hotkeyHeadingY . " w318 h28 Disabled BackgroundEAF1FB hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EAF1FB")
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . hotkeyHeadingY . " w4 h28 Disabled Background3676E8 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3676E8")
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c1D4F8D"), Segoe UI
Gui 20: Add, Text, % "x25 y" . (hotkeyHeadingY+4) . " w310 h22 Center BackgroundTrans", Script Hotkeys
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . (hotkeyHeadingY+28) . " w318 h1 Disabled BackgroundD0DAE7 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D0DAE7")
; Separate key labels from actual key combinations. Values are bold and
; retain the familiar 11pt reading size; no opaque Edit field is needed.
hotkeyRowY := hotkeyTextY + 4
Loop, Parse, scriptHotkeys, `n, `r
{
    hotkeyLine := A_LoopField
    colonPos := InStr(hotkeyLine, ":")
    if (colonPos > 0)
    {
        hotkeyCaption := SubStr(hotkeyLine, 1, colonPos)
        hotkeyValue := Trim(SubStr(hotkeyLine, colonPos + 1))
        Gui 20: Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
        Gui 20: Add, Text, % "x26 y" . hotkeyRowY . " w160 h23 Right BackgroundTrans", %hotkeyCaption%
        Gui 20: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
        Gui 20: Add, Text, % "x192 y" . hotkeyRowY . " w142 h23 BackgroundTrans", %hotkeyValue%
    }
    else
    {
        Gui 20: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
        Gui 20: Add, Text, % "x27 y" . hotkeyRowY . " w305 h23 Center BackgroundTrans", %hotkeyLine%
    }
    hotkeyRowY += hotkeyRowHeight
}
; Script Information is a real major section, with nested Options.
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . informationHeadingY . " w318 h28 Disabled BackgroundEAF1FB hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EAF1FB")
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . informationHeadingY . " w4 h28 Disabled Background3676E8 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3676E8")
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c1D4F8D"), Segoe UI
Gui 20: Add, Text, % "x25 y" . (informationHeadingY+4) . " w310 h22 Center BackgroundTrans", Script Information
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . (informationHeadingY+28) . " w318 h1 Disabled BackgroundD0DAE7 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D0DAE7")
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c45689A"), Segoe UI
Gui 20: Add, Text, x25 y%optionsHeadingY% w310 h21 Center BackgroundTrans, Script Options
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c253650"), Segoe UI
Gui 20: Add, Text, x35 y%optionsRow1Y% w155 h20 BackgroundTrans, Logout
Gui 20: Add, Text, x35 y%optionsRow2Y% w155 h20 BackgroundTrans, Random Sleep
Gui 20: Add, Text, x35 y%optionsRow3Y% w155 h20 BackgroundTrans, Sleep Chance
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui 20: Add, Text, x193 y%optionsRow1Y% w132 h20 Right BackgroundTrans, %logout%
Gui 20: Add, Text, x193 y%optionsRow2Y% w132 h20 Right BackgroundTrans, %sleepoption%
Gui 20: Add, Text, x193 y%optionsRow3Y% w132 h20 Right BackgroundTrans, %chance%`%
; Script Notes uses a second genuine header band, not just bold body text.
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . notesHeadingY . " w318 h28 Disabled BackgroundEAF1FB hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EAF1FB")
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . notesHeadingY . " w4 h28 Disabled Background3676E8 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3676E8")
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c1D4F8D"), Segoe UI
Gui 20: Add, Text, % "x25 y" . (notesHeadingY+4) . " w310 h22 Center BackgroundTrans", Script Notes
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . (notesHeadingY+28) . " w318 h1 Disabled BackgroundD0DAE7 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D0DAE7")
Gui 20: Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
Gui 20: Add, Text, x30 y%notesTextY% w301 h%notesTextHeight% Center BackgroundTrans, Open Instructions on the idle LLARS window for script setup steps, requirements, and additional notes.
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . (mitY-7) . " w318 h1 Disabled BackgroundD0DAE7 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D0DAE7")
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c2868D9 underline"), Segoe UI
Gui 20: Add, Text, x24 y%mitY% w312 h20 Center BackgroundTrans gMIT, MIT License
Gui 20: Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
Gui 20: Add, Text, x104 y%createdY% w88 h20 Right BackgroundTrans, Created by
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui 20: Add, Text, x197 y%createdY% w82 h20 BackgroundTrans, Gubna
; Resources is an actionable area and gets its own prominent heading.
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . resourcesHeadingY . " w318 h28 Disabled BackgroundEAF1FB hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EAF1FB")
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . resourcesHeadingY . " w4 h28 Disabled Background3676E8 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3676E8")
Gui 20: Font, % LLARS_ThemeFont("s11 Bold c1D4F8D"), Segoe UI
Gui 20: Add, Text, % "x25 y" . (resourcesHeadingY+4) . " w310 h22 Center BackgroundTrans", Resources
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . (resourcesHeadingY+28) . " w318 h1 Disabled BackgroundD0DAE7 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D0DAE7")
Gui 20: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui 20: Add, Button, x24 y%resourceButtonY% w150 h33 gDeveloperMode, Developer Mode
Gui 20: Add, Button, x186 y%resourceButtonY% w150 h33 gInfoVerifyLLARSFiles, Verify LLARS Files
Gui 20: Add, Button, x24 y%resourceButtonY2% w150 h33 gInfoCreateSupportBundle, Create Support Bundle
Gui 20: Add, Button, x186 y%resourceButtonY2% w150 h33 gDiscord, Discord
Gui 20: Add, Button, x24 y%resourceHelpY% w150 h33 gLLARS_ScriptInfoHelp, Help Center
Gui 20: Add, Button, x186 y%resourceHelpY% w150 h33 gLLARS_InsightsReopen, Script Insights
Gui 20: Add, Text, % LLARS_ThemeOptions("x21 y" . (closeInfoY-8) . " w318 h1 Disabled BackgroundD0DAE7 hwndllarsThemeFillHwnd")
LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D0DAE7")
Gui 20: Add, Button, x92 y%closeInfoY% w176 h34 gCloseInfo, Close Information
Gui 20: Show, center w360 h%informationHeight%, Information
LLARS_VisualFinish("20")
LLARS_DeveloperUIAction("Information")
return

; Closes the information window and restores the main LLARS GUI.
CloseInfo:
Gui 1: Default
LLARS_DeveloperUIAction("Information", "Closed")
Gui 20: Destroy
Gui 1: Show
return

; Runs the non-restrictive installation integrity check.
InfoVerifyLLARSFiles:
integrityResult := LLARS_VerifyInstallation(LLARS_ROOT, true)
integrityText := LLARS_IntegrityResultText(integrityResult)
LLARS_SupportEvent("Installation integrity", integrityResult.Status . " | Issues=" . integrityResult.IssueCount)
if (integrityResult.Status = "PASS")
	MsgBox, 0x40040, LLARS File Verification, %integrityText%
else
	MsgBox, 0x40030, LLARS File Verification, %integrityText%
return

; Creates the privacy-safe four-file support ZIP after showing its contents.
InfoCreateSupportBundle:
LLARS_CreateSupportBundle(LLARS_ROOT, true)
return

; Opens the Discord link from the information GUI and returns to LLARS.
discord:
Gui 1: Default
LLARS_DeveloperUIAction("Information", "Closed")
Gui 20: Destroy
Run, https://discord.gg/Wmmf65myPG
Gui 1: Show
return

; Opens the main script configuration file.
InfoConfig:
EnableHotkey()
Run %LLARS_SCRIPT_DIR%\Config.ini
return

LLARS_DeveloperControlHotkeyReleaseTimer:
if IsFunc("LLARS_DeveloperCheckControlHotkeyReleases")
	LLARS_DeveloperCheckControlHotkeyReleases()
else
	SetTimer, LLARS_DeveloperControlHotkeyReleaseTimer, Off
return

DeveloperModeHotkey:
	Suspend, Permit
LLARS_WaitForHotkeyRelease(LLARS_lhk5)
LLARS_DeveloperHotkey("Developer Mode")
if (DeveloperGuiHwnd && WinExist("ahk_id " . DeveloperGuiHwnd))
{
	Gosub, CloseDeveloperMode
	return
}
DeveloperGuiHwnd := 0
LLARS_DeveloperUIAction("Developer Mode")
Gosub, DeveloperModeDashboard
return

; Opens the LLARS configuration file.
InfoLLARS:
EnableHotkey()
MsgBox, 0x40040, Shared Settings, Open Launcher > Settings to change Global Hotkeys or Run Settings. Settings are saved automatically in Local AppData.
return

; Uses the existing Backup\Config Backup.bat in automatic mode and keeps all backup
; behavior centralized in the same public tool used by update-time protection.
InfoBackupConfig:
backupError := ""
if LLARS_RunConfigBackup(LLARS_ROOT, true, backupError)
	MsgBox, 0x40040, LLARS Configuration, Configuration backup complete.`n`nLatest snapshot: Backup\Config Backup`nPrevious successful snapshots: Config Backup 1 and Config Backup 2.
else
	MsgBox, 0x40010, LLARS Configuration, Configuration backup failed.`n`n%backupError%
return

; Restore is intentionally explicit because it overwrites current configuration.
InfoRestoreConfig:
MsgBox, 0x40034, LLARS Configuration, Restore the latest LLARS configuration backup now?`n`nSource: Backup\Config Backup`n`nThis overwrites the current shared settings, saved Local AppData preferences, and script-local Config.ini files present in that snapshot. Two previous successful snapshots are retained as Config Backup 1 and Config Backup 2.
IfMsgBox, No
	return
restoreError := ""
if !LLARS_RunConfigRestore(LLARS_ROOT, true, restoreError)
{
	MsgBox, 0x40010, LLARS Configuration, Configuration restore failed.`n`n%restoreError%
	return
}
MsgBox, 0x40040, LLARS Configuration, Configuration restored successfully.`n`nLLARS will reload now so the restored settings take effect.
Reload
return

; Opens LLARS input-backend controls. AutoHotInterception is the recommended
; backend; Standard AutoHotkey remains available as a fallback.
#Include %A_LineFile%\..\LLARS_InputSettingsUI.ahk

; ============================================================================
; |     DEVELOPER MODE     -     DEVELOPER MODE     -     DEVELOPER MODE     |
; ============================================================================

; Opens the live Developer Mode dashboard directly from Information or the dedicated hotkey.
DeveloperMode:
EnableHotkey()
LLARS_DeveloperUIAction("Information", "Closed")
Gui 20: Destroy
LLARS_DeveloperUIAction("Developer Mode")
Gosub, DeveloperModeDashboard
return

DeveloperModeDashboard:
LLARS_DeveloperTrailInit()
if (LLARS_DeveloperLightweight)
{
	Gosub, DeveloperModeLightweightDashboard
	return
}

Gui Dev: Destroy
Gui Dev: +AlwaysOnTop +OwnDialogs +LastFound +HwndDeveloperGuiHwnd
LLARS_VisualPrepare("Dev")
devWidth := 560
LLARS_VisualBanner("Dev", devWidth, 66)
devHeaderWidth := devWidth - 10

Gui Dev: Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
; Native read-only panes avoid independently shown child windows obscuring labels.
Gui Dev: Font, % LLARS_ThemeFont("s14 Bold cFFFFFF"), Segoe UI
Gui Dev: Add, Text, x5 y4 w%devHeaderWidth% h24 Center BackgroundTrans, LLARS
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold cDCE7F4"), Segoe UI
Gui Dev: Add, Text, x5 y30 w%devHeaderWidth% h30 Center BackgroundTrans, % "Developer Mode — " . scriptname

if (LLARS_RUNNING)
{
	if (LLARS_PAUSED)
		developerRunning := "Paused"
	else
		developerRunning := "Running"
}
else
	developerRunning := "Idle"

developerFinalSleep := EstFinalSleepActive ? "Active" : "Inactive"
developerRunType := (LLARS_RUN_TYPE != "") ? LLARS_RUN_TYPE : "Not Started"

if (LLARS_RUNNING && LLARS_RunStartTick > 0)
{
	developerElapsedMS := LLARS_NowMS() - LLARS_RunStartTick
	developerElapsedHours := Floor(developerElapsedMS / 3600000)
	developerElapsedMinutes := Floor(Mod(developerElapsedMS, 3600000) / 60000)
	developerElapsedSeconds := Floor(Mod(developerElapsedMS, 60000) / 1000)
	developerElapsed := developerElapsedHours . "h " . developerElapsedMinutes . "m " . developerElapsedSeconds . "s"
}
else
	developerElapsed := "--"

if (developerRunType = "RunCount" && runcount3 != "")
	developerProgress := count2 . " / " . runcount3
else if (developerRunType = "Timer" && LLARS_RUNNING)
	developerProgress := LLARS_TimerRemainingText(endTime - LLARS_NowMS())
else
	developerProgress := "--"

LLARS_DeveloperMousePixel(developerMouseX, developerMouseY, developerPixelColor, developerInspectorStatus)
developerPixelTargets := LLARS_DeveloperPixelTargets()

developerStartState := (!LLARS_RUNNING && !LLARS_CONTROLS_LOCKED) ? "Enabled" : "Disabled"
developerInfoState := (!LLARS_CONTROLS_LOCKED) ? "Enabled" : "Disabled"
developerConfigState := (!LLARS_CONTROLS_LOCKED) ? "Enabled" : "Disabled"

developerInfoName := "Information"
developerConfigName := LLARS_RUNNING ? "Pause/Resume" : "Setup"

developerHotkeys := ""
developerHotkeys .= "Start: " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk1) . " (" . developerStartState . ")`n"
developerHotkeys .= developerInfoName . ": " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk2) . " (" . developerInfoState . ")`n"
developerHotkeys .= developerConfigName . ": " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk3) . " (" . developerConfigState . ")`n"
developerHotkeys .= "Exit: " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk4) . " (Enabled)"
if (LLARS_lhk5 != "")
	developerHotkeys .= "`nDeveloper Mode: " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk5)

developerScriptHotkeys := LLARS_DeveloperScriptHotkeys()
if (developerScriptHotkeys != "")
	developerHotkeys .= "`n`n" . developerScriptHotkeys

developerActionSnapshot := LLARS_DeveloperActionSnapshot()
developerActions := developerActionSnapshot.Text
developerActionSerial := developerActionSnapshot.Serial
if (developerActions = "")
	developerActions := "No framework actions recorded yet."

developerInputEngine := IsFunc("LLARS_AHI_DeveloperDisplay") ? LLARS_AHI_DeveloperDisplay(LLARS_ROOT) : "Input diagnostics unavailable"
developerDiagnostics := LLARS_DeveloperConfigDiagnostics()

; Compact two-row run summary.
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x20 y71 w70 h18 Right, State:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x94 y71 w96 h18 vDeveloperRunningText, %developerRunning%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x195 y71 w78 h18 Right, Run Type:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x277 y71 w88 h18 vDeveloperRunTypeText, %developerRunType%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x370 y71 w74 h18 Right, Progress:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x448 y71 w92 h18 vDeveloperProgressText, %developerProgress%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x65 y92 w78 h18 Right, Elapsed:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x147 y92 w123 h18 vDeveloperElapsedText, %developerElapsed%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x290 y92 w88 h18 Right, Final Sleep:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x382 y92 w113 h18 vDeveloperFinalSleepText, %developerFinalSleep%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x5 y113 w82 h18 Right, Input Engine:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x91 y113 w464 h18 -Wrap vDeveloperInputEngineText, %developerInputEngine%
Gui Dev: Add, Text, x20 y139 w520 h2 0x10

Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x30 y151 w230 h22 Center BackgroundTrans, Live Inspector
Gui Dev: Add, Text, x300 y151 w230 h22 Center BackgroundTrans, Active Hotkeys
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
initialInspectorText := LLARS_DeveloperInspectorSummary(developerInspectorStatus, developerMouseX, developerMouseY, developerPixelColor, developerPixelTargets)
Gui Dev: Add, Edit, x30 y179 w230 h154 ReadOnly -TabStop +VScroll vDeveloperInspectorSummaryText, %initialInspectorText%
; Keep the hovered Mouse RGB and its native preview together in a fixed row,
; independent of the scrolling list of configured target colors.
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x36 y347 w78 h20 BackgroundTrans, Mouse RGB:
developerActualRGB := LLARS_DeveloperActualRGBText(developerInspectorStatus, developerPixelColor)
Gui Dev: Add, Text, x115 y347 w95 h20 BackgroundTrans vDeveloperActualRGBText, %developerActualRGB%
LLARS_DeveloperLastActualRGB := developerActualRGB
developerSwatchColor := LLARS_DeveloperSwatchColor(developerInspectorStatus, developerPixelColor)
Gui Dev: Add, Progress, x216 y343 w24 h24 +Border -Theme c%developerSwatchColor% BackgroundE1E7EF vDeveloperColorSwatch Range0-100, 100
Gui Dev: Add, Button, x300 y343 w230 h27 gDeveloperDebugTools vLLARS_DevPathButton, Mouse Paths
LLARS_DeveloperLastSwatchColor := developerSwatchColor
Gui Dev: Add, Edit, x300 y179 w230 h154 ReadOnly -TabStop +VScroll vDeveloperHotkeysSummaryText, %developerHotkeys%
LLARS_DeveloperLastInspectorText := initialInspectorText

; Full-width diagnostics keep this section easy to scan.
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x20 y378 w520 h18 Center, Configuration Diagnostics

Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Edit, x30 y402 w500 h73 ReadOnly -TabStop +VScroll +0x4 +0x40 -0x80 vDeveloperDiagnosticsText, %developerDiagnostics%

Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x20 y482 w520 h18 Center, Recent Framework Actions

Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Edit, x30 y505 w500 h151 ReadOnly +VScroll -TabStop hwndDeveloperActionsHwnd vDeveloperActionsText
LLARS_DeveloperConfigureActionControl(DeveloperActionsHwnd)

Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Button, x20 y671 w125 h27 gToggleDeveloperLightweight, Lightweight
Gui Dev: Add, Button, x152 y671 w125 h27 gDeveloperTimingAudit, Timing Audit
Gui Dev: Add, Button, x284 y671 w125 h27 gCopyAHISupportReport, Copy Support
Gui Dev: Add, Button, x416 y671 w124 h27 gCloseDeveloperMode, Close
LLARS_DeveloperDetectionControls()
Gui Dev: -ToolWindow +E0x40000
Gui Dev: -Caption
; Build the full dashboard while the parent is hidden so the hotkey toggle
; never exposes the unfinished Developer Mode shell before its child panes exist.
Gui Dev: Show, Hide w%devWidth% h711, Developer Mode
; The inspector and hotkey information is already held in native parent controls.
if LLARS_DeveloperLoadPosition(DeveloperGUIx, DeveloperGUIy)
{
	if (LLARS_RUNNING)
		Gui Dev: Show, NoActivate x%DeveloperGUIx% y%DeveloperGUIy% w%devWidth% h711, Developer Mode
	else
		Gui Dev: Show, x%DeveloperGUIx% y%DeveloperGUIy% w%devWidth% h711, Developer Mode
}
else
{
	if (LLARS_RUNNING)
		Gui Dev: Show, NoActivate Center w%devWidth% h711, Developer Mode
	else
		Gui Dev: Show, Center w%devWidth% h711, Developer Mode
}
LLARS_VisualFinish("Dev")
LLARS_DeveloperTrailEnable(LLARS_DeveloperTrailEnabled)
LLARS_DeveloperDetectionRefresh(true)
LLARS_DeveloperTrailUpdateButton()

; Populate the console only after the final Show and mark a snapshot current
; only after the read-only Edit control verifies the complete ordered text.
LLARS_DeveloperLastActionSerial := -1
if LLARS_DeveloperRenderActions(DeveloperActionsHwnd, developerActions)
{
	LLARS_DeveloperLastActionSerial := developerActionSerial
}

LLARS_EnableDeveloperHotkey()
LLARS_DeveloperLastHotkeys := developerHotkeys
LLARS_DeveloperLastInputEngine := developerInputEngine
LLARS_DeveloperLastDiagnostics := developerDiagnostics
SetTimer, LLARS_DeveloperAutoRefresh, 250
return

DeveloperModeLightweightDashboard:
Gui Dev: Destroy
DeveloperGuiHwnd := 0
Gui Dev: +AlwaysOnTop +OwnDialogs +LastFound +HwndDeveloperGuiHwnd
LLARS_VisualPrepare("Dev")
devWidth := 560
LLARS_VisualBanner("Dev", devWidth, 66)
devHeaderWidth := devWidth - 10

developerActionSnapshot := LLARS_DeveloperActionSnapshot()
developerActions := developerActionSnapshot.Text
developerActionSerial := developerActionSnapshot.Serial
if (developerActions = "")
	developerActions := "No framework actions recorded yet."
developerLightweightDebug := LLARS_DeveloperLightweightDebugData()
developerLWState := developerLightweightDebug.State
developerLWRunType := developerLightweightDebug.RunType
developerLWProgress := developerLightweightDebug.Progress
developerLWElapsed := developerLightweightDebug.Elapsed
developerLWFinalSleep := developerLightweightDebug.FinalSleep
developerLWEngine := developerLightweightDebug.Engine
developerLWMouseRoute := developerLightweightDebug.MouseRoute
developerLWKeyboardRoute := developerLightweightDebug.KeyboardRoute
LLARS_DeveloperMousePixel(developerMouseX, developerMouseY, developerPixelColor, developerInspectorStatus)
developerLWMouseRGB := LLARS_DeveloperActualRGBText(developerInspectorStatus, developerPixelColor)
developerLWSwatch := LLARS_DeveloperSwatchColor(developerInspectorStatus, developerPixelColor)

Gui Dev: Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
Gui Dev: Font, % LLARS_ThemeFont("s14 Bold cFFFFFF"), Segoe UI
Gui Dev: Add, Text, x5 y4 w%devHeaderWidth% h25 Center BackgroundTrans, LLARS
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold cDCE7F4"), Segoe UI
Gui Dev: Add, Text, x5 y30 w%devHeaderWidth% h30 Center BackgroundTrans, % "Developer Mode - Lightweight — " . scriptname

Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI


; Keep Lightweight focused on the status a user needs at a glance.
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x32 y78 w42 h18 Right, State:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x80 y78 w78 h18 -Wrap vDeveloperLWStateText, %developerLWState%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x170 y78 w68 h18 Right, Run Type:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x244 y78 w120 h18 -Wrap vDeveloperLWRunTypeText, %developerLWRunType%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x370 y78 w65 h18 Right, Progress:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x441 y78 w85 h18 -Wrap vDeveloperLWProgressText, %developerLWProgress%

Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x32 y99 w58 h18 Right, Elapsed:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x96 y99 w132 h18 -Wrap vDeveloperLWElapsedText, %developerLWElapsed%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x246 y99 w82 h18 Right, Final Sleep:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x334 y99 w150 h18 -Wrap vDeveloperLWFinalSleepText, %developerLWFinalSleep%

Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x32 y120 w92 h18 Right, Input Engine:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x130 y120 w396 h18 -Wrap vDeveloperLWEngineText, %developerLWEngine%

Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x32 y141 w82 h18 Right, Mouse Route:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x120 y141 w145 h18 -Wrap vDeveloperLWMouseRouteText, %developerLWMouseRoute%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x274 y141 w104 h18 Right, Keyboard Route:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x384 y141 w142 h18 -Wrap vDeveloperLWKeyboardRouteText, %developerLWKeyboardRoute%

Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Text, x36 y166 w88 h20 BackgroundTrans, Mouse RGB:
Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Text, x130 y166 w98 h20 BackgroundTrans vDeveloperLWMouseRGBText, %developerLWMouseRGB%
Gui Dev: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Dev: Add, Progress, x236 y162 w24 h24 +Border -Theme c%developerLWSwatch% BackgroundE1E7EF vDeveloperLWColorSwatch Range0-100, 100
Gui Dev: Add, Button, x357 y163 w177 h28 gDeveloperDebugTools vLLARS_DevPathButton, Mouse Paths
LLARS_DeveloperLastActualRGB := developerLWMouseRGB
LLARS_DeveloperLastSwatchColor := developerLWSwatch

Gui Dev: Add, Edit, x30 y199 w500 h210 ReadOnly +VScroll -TabStop hwndDeveloperActionsHwnd vDeveloperActionsText
LLARS_DeveloperConfigureActionControl(DeveloperActionsHwnd)

Gui Dev: Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
Gui Dev: Add, Button, x20 y424 w125 h27 gToggleDeveloperLightweight, Full Mode
Gui Dev: Add, Button, x152 y424 w125 h27 gDeveloperTimingAudit, Timing Audit
Gui Dev: Add, Button, x284 y424 w125 h27 gCopyAHISupportReport, Copy Support
Gui Dev: Add, Button, x416 y424 w124 h27 gCloseDeveloperMode, Close
LLARS_DeveloperDetectionControls()
Gui Dev: -ToolWindow +E0x40000
Gui Dev: -Caption
if LLARS_DeveloperLoadPosition(DeveloperGUIx, DeveloperGUIy)
{
	if (LLARS_RUNNING)
		Gui Dev: Show, NoActivate x%DeveloperGUIx% y%DeveloperGUIy% w%devWidth% h462, Developer Mode
	else
		Gui Dev: Show, x%DeveloperGUIx% y%DeveloperGUIy% w%devWidth% h462, Developer Mode
}
else
{
	if (LLARS_RUNNING)
		Gui Dev: Show, NoActivate Center w%devWidth% h462, Developer Mode
	else
		Gui Dev: Show, Center w%devWidth% h462, Developer Mode
}
LLARS_VisualFinish("Dev")
LLARS_DeveloperTrailEnable(LLARS_DeveloperTrailEnabled)
LLARS_DeveloperDetectionRefresh(true)

LLARS_DeveloperLastActionSerial := -1
if LLARS_DeveloperRenderActions(DeveloperActionsHwnd, developerActions)
{
	LLARS_DeveloperLastActionSerial := developerActionSerial
}

LLARS_EnableDeveloperHotkey()
LLARS_DeveloperLastLightweightDebug := developerLightweightDebug.Signature
SetTimer, LLARS_DeveloperAutoRefresh, 250
return


CopyAHISupportReport:
if IsFunc("LLARS_AHI_CopySupportReport")
{
	reportPath := LLARS_AHI_CopySupportReport(LLARS_ROOT, "Manual Developer Mode copy")
	if (reportPath != "")
	{
		LLARS_DeveloperAction("Support || Report copied to clipboard")
		MsgBox, 0x40040, LLARS Support Report, A sanitized LLARS support report was copied to your clipboard.`n`nIt includes current run/config/input health plus recent framework actions and AHI diagnostics.`n`nSaved at:`nLogs\LLARS-Support.txt
	}
	else
		MsgBox, 0x40030, LLARS Support Report, LLARS could not create the support report.
}
else
	MsgBox, 0x40030, LLARS Support Report, Support diagnostics are not available in this LLARS build.
return

DeveloperTimingAudit:
SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, Off
if (DeveloperTimingAuditHwnd && WinExist("ahk_id " . DeveloperTimingAuditHwnd))
{
	Gui Audit: Show
	WinActivate, ahk_id %DeveloperTimingAuditHwnd%
	SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, 750
	Gui Dev: Default
	return
}
Gui Audit: Destroy
DeveloperTimingAuditHwnd := 0
LLARS_DeveloperTimingAuditPaused := false
DeveloperTimingAuditLastText := ""
DeveloperTimingAuditFilter := ""
DeveloperTimingAuditSortColumn := 0
DeveloperTimingAuditSortDirection := "Asc"
Gui Audit: +AlwaysOnTop +OwnDialogs -ToolWindow +E0x40000 +HwndDeveloperTimingAuditHwnd
LLARS_VisualPrepare("Audit")
LLARS_VisualBanner("Audit", 540, 77)
LLARS_VisualCard("Audit", 12, 80, 516, 295)
LLARS_VisualCard("Audit", 12, 378, 516, 43)
Gui Audit: Font, % LLARS_ThemeFont("s14 Bold cFFFFFF"), Segoe UI
Gui Audit: Add, Text, x5 y5 w530 h26 Center BackgroundTrans, LLARS
Gui Audit: Font, % LLARS_ThemeFont("s11 Bold cDCE7F4"), Segoe UI
Gui Audit: Add, Text, x5 y36 w530 h27 Center BackgroundTrans, Timing Audit — latest 500 actions (newest first)
Gui Audit: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Audit: Add, Text, x20 y87 w42 h22 +0x200, Filter:
Gui Audit: Add, Edit, x64 y86 w326 h23 gDeveloperTimingAuditFilterChanged vDeveloperTimingAuditFilter
Gui Audit: Font, % LLARS_ThemeFont("s9 Bold c24324A"), Segoe UI
Gui Audit: Add, Button, x400 y85 w120 h25 gResetDeveloperTimingAuditView, Reset View
Gui Audit: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui Audit: Add, ListView, x20 y119 w500 h253 Grid -Multi AltSubmit gDeveloperTimingAuditListEvent +HwndDeveloperTimingAuditListHwnd vDeveloperTimingAuditList, Action|Detail|Value
Gui Audit: Default
Gui Audit: ListView, DeveloperTimingAuditList
LV_ModifyCol(1, 105)
LV_ModifyCol(2, 230)
LV_ModifyCol(3, 145)
LLARS_DeveloperPopulateTimingAudit()
Gui Audit: Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui Audit: Add, Button, x115 y385 w145 h28 gToggleDeveloperTimingAuditPause vDeveloperTimingAuditPauseButton, Pause
Gui Audit: Add, Button, x280 y385 w145 h28 gCloseDeveloperTimingAudit, Close
Gui Audit: -Caption
Gui Audit: Show, Center w540 h425, Timing Audit
LLARS_VisualFinish("Audit")
SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, 750
Gui Dev: Default
return

ToggleDeveloperTimingAuditPause:
LLARS_DeveloperTimingAuditPaused := !LLARS_DeveloperTimingAuditPaused
if (LLARS_DeveloperTimingAuditPaused)
{
	SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, Off
	GuiControl, Audit:, DeveloperTimingAuditPauseButton, Resume
}
else
{
	GuiControl, Audit:, DeveloperTimingAuditPauseButton, Pause
	DeveloperTimingAuditLastText := ""
	LLARS_DeveloperPopulateTimingAudit()
	SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, 750
}
return

LLARS_DeveloperTimingAuditAutoRefresh:
if (LLARS_DeveloperTimingAuditPaused)
	return
if (!DeveloperTimingAuditHwnd || !WinExist("ahk_id " . DeveloperTimingAuditHwnd))
{
	SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, Off
	return
}
LLARS_DeveloperPopulateTimingAudit()
return

DeveloperTimingAuditFilterChanged:
GuiControlGet, DeveloperTimingAuditFilter, Audit:, DeveloperTimingAuditFilter
DeveloperTimingAuditLastText := ""
LLARS_DeveloperPopulateTimingAudit()
return

DeveloperTimingAuditListEvent:
if (A_GuiEvent = "ColClick")
{
	if (DeveloperTimingAuditSortColumn = A_EventInfo)
		DeveloperTimingAuditSortDirection := (DeveloperTimingAuditSortDirection = "Asc") ? "Desc" : "Asc"
	else
	{
		DeveloperTimingAuditSortColumn := A_EventInfo
		DeveloperTimingAuditSortDirection := "Asc"
	}
	DeveloperTimingAuditLastText := ""
	LLARS_DeveloperPopulateTimingAudit()
}
return

ResetDeveloperTimingAuditView:
DeveloperTimingAuditFilter := ""
DeveloperTimingAuditSortColumn := 0
DeveloperTimingAuditSortDirection := "Asc"
GuiControl, Audit:, DeveloperTimingAuditFilter,
DeveloperTimingAuditLastText := ""
LLARS_DeveloperPopulateTimingAudit()
return

CloseDeveloperTimingAudit:
SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, Off
Gui Audit: Destroy
DeveloperTimingAuditHwnd := 0
LLARS_DeveloperTimingAuditPaused := false
DeveloperTimingAuditLastText := ""
DeveloperTimingAuditListHwnd := 0
Gui Dev: Default
return

AuditGuiClose:
AuditGuiEscape:
Gosub, CloseDeveloperTimingAudit
return

; Displays the concise audit history in fixed columns.
LLARS_DeveloperPopulateTimingAudit()
{
	global LLARS_DeveloperAuditActions, DeveloperTimingAuditLastText, DeveloperTimingAuditListHwnd
	global DeveloperTimingAuditFilter, DeveloperTimingAuditSortColumn, DeveloperTimingAuditSortDirection

	signature := "TimingAudit|" . DeveloperTimingAuditFilter . "|" . DeveloperTimingAuditSortColumn . "|" . DeveloperTimingAuditSortDirection . "|"
	if IsObject(LLARS_DeveloperAuditActions)
	{
		for _, auditAction in LLARS_DeveloperAuditActions
			signature .= auditAction . "|"
	}

	if (signature = DeveloperTimingAuditLastText)
		return
	DeveloperTimingAuditLastText := signature

	Gui Audit: Default
	Gui Audit: ListView, DeveloperTimingAuditList
	if (DeveloperTimingAuditListHwnd)
		SendMessage, 0xB, 0, 0,, ahk_id %DeveloperTimingAuditListHwnd%
	LV_Delete()
	LV_ModifyCol(1, "", "Action")
	LV_ModifyCol(2, "", "Detail")
	LV_ModifyCol(3, "", "Value")

	matchingActions := 0
	if (!IsObject(LLARS_DeveloperAuditActions) || LLARS_DeveloperAuditActions.Length() = 0)
	{
		LV_Add("", "No audit actions recorded yet.", "", "")
	}
	else
	{
		auditCount := LLARS_DeveloperAuditActions.Length()
		Loop, %auditCount%
		{
			auditIndex := auditCount - A_Index + 1
			auditAction := LLARS_DeveloperAuditActions[auditIndex]
			LLARS_DeveloperTimingAuditColumns(auditAction, auditType, auditDetail, auditValue)
			if (DeveloperTimingAuditFilter != "")
			{
				auditSearchText := auditType . " " . auditDetail . " " . auditValue
				if !InStr(auditSearchText, DeveloperTimingAuditFilter, false)
					continue
			}
			LV_Add("", auditType, auditDetail, auditValue)
			matchingActions++
		}

		if (matchingActions = 0)
			LV_Add("", "No matching audit actions.", "", "")
	}

	if (DeveloperTimingAuditSortColumn >= 1 && DeveloperTimingAuditSortColumn <= 3 && matchingActions > 0)
	{
		sortOption := (DeveloperTimingAuditSortDirection = "Desc") ? "SortDesc" : "Sort"
		LV_ModifyCol(DeveloperTimingAuditSortColumn, sortOption)
		sortArrow := (DeveloperTimingAuditSortDirection = "Desc") ? " ↓" : " ↑"
		if (DeveloperTimingAuditSortColumn = 1)
			LV_ModifyCol(1, "", "Action" . sortArrow)
		else if (DeveloperTimingAuditSortColumn = 2)
			LV_ModifyCol(2, "", "Detail" . sortArrow)
		else if (DeveloperTimingAuditSortColumn = 3)
			LV_ModifyCol(3, "", "Value" . sortArrow)
	}

	if (DeveloperTimingAuditListHwnd)
	{
		SendMessage, 0xB, 1, 0,, ahk_id %DeveloperTimingAuditListHwnd%
		WinSet, Redraw,, ahk_id %DeveloperTimingAuditListHwnd%
	}
	if (LV_GetCount() > 0)
		LV_Modify(1, "Vis")
	Gui Dev: Default
}

; Converts the concise framework action strings into the three audit columns.
LLARS_DeveloperTimingAuditColumns(action, ByRef auditType, ByRef auditDetail, ByRef auditValue)
{
	auditType := ""
	auditDetail := ""
	auditValue := ""
	parts := StrSplit(action, " || ")
	if (!IsObject(parts) || parts.Length() = 0)
		return

	auditType := Trim(parts[1])
	partCount := parts.Length()

	if (auditType = "Color Search")
	{
		if (partCount >= 2)
			auditType := Trim(parts[2])
		if (partCount >= 3)
			auditDetail := Trim(parts[3])
		if (partCount >= 4)
		{
			auditValue := Trim(parts[4])
			if RegExMatch(auditValue, "^-?\d+(?:\.\d+)?$")
				auditValue := "Clicks = " . auditValue
		}
		return
	}

	if (auditType = "Color Click")
	{
		auditType := "Target"
		if (partCount >= 2)
			auditDetail := Trim(parts[2])
		if (partCount >= 4)
			auditValue := Trim(parts[4])
		return
	}

	if (auditType = "MouseMove")
	{
		auditType := "Move"
		if (partCount >= 2)
		{
			auditValue := Trim(parts[2])
			auditValue := StrReplace(auditValue, "(", "")
			auditValue := StrReplace(auditValue, ")", "")
			auditValue := StrReplace(auditValue, " > ", " -> ")
		}
		return
	}

	if (auditType = "NaturalClick")
	{
		auditType := "Click"
		if (partCount >= 2)
			auditDetail := Trim(parts[2])
		if (partCount >= 3)
			auditValue := Trim(parts[3])
		return
	}

	if (auditType = "Move")
	{
		if (partCount >= 2)
			auditValue := Trim(parts[2])
		if (partCount >= 3)
			auditDetail := Trim(parts[3])
		return
	}

	if RegExMatch(auditType, "i)^(Left|Right|Middle|XButton1|XButton2) Click$")
	{
		if (partCount >= 2)
			auditValue := Trim(parts[2])
		if (partCount >= 3)
			auditDetail := Trim(parts[3])
		return
	}

	if (auditType = "Key Press" || auditType = "Key Hold")
	{
		if (partCount >= 2)
			auditDetail := Trim(parts[2])
		if (partCount >= 3)
			auditValue := Trim(parts[3])
		return
	}

	if (auditType = "NaturalClick Timing")
	{
		auditType := "Click Time"
		if (partCount >= 2)
			auditValue := Trim(parts[2])
		return
	}

	if (auditType = "Mouse Timing")
	{
		auditType := "Mouse Hold"
		if (partCount >= 2)
			auditDetail := Trim(parts[2])
		if (partCount >= 3)
			auditValue := Trim(parts[3])
		return
	}

	if (auditType = "Keyboard Timing")
	{
		auditType := "Key Hold"
		if (partCount >= 2)
			auditDetail := Trim(parts[2])
		if (partCount >= 3)
			auditValue := Trim(parts[3])
		return
	}

	if (partCount >= 3)
	{
		auditDetail := Trim(parts[2])
		auditValue := Trim(parts[3])
		return
	}

	if (partCount = 2)
	{
		secondField := Trim(parts[2])
		if RegExMatch(secondField, "i)(?:^Hold=|\bms$|^\([^)]*\)(?:\s*>\s*\([^)]*\))?$)")
			auditValue := secondField
		else
			auditDetail := secondField
	}
}

DeveloperDebugTools:
LLARS_DeveloperDetectionToolsOpen()
return

DeveloperDebugMousePaths:
LLARS_DeveloperDetectionToolsClose()
LLARS_DeveloperTrailSettingsOpen()
return

DeveloperDebugOverlayChanged:
LLARS_DeveloperDetectionToolsChanged()
return

DevToolsGuiClose:
DevToolsGuiEscape:
DeveloperDebugToolsClose:
LLARS_DeveloperDetectionToolsClose()
return

DeveloperDetectionSettings:
LLARS_DeveloperDetectionSettingsOpen()
return

DeveloperDetectionColorEdited:
LLARS_DeveloperDetectionSettingsPreview()
return

DeveloperDetectionPick:
LLARS_DeveloperDetectionSettingsPick()
return

DeveloperDetectionReset:
LLARS_DeveloperDetectionSettingsReset()
return

DeveloperDetectionApply:
LLARS_DeveloperDetectionSettingsApply()
return

DetectCfgGuiClose:
DetectCfgGuiEscape:
DeveloperDetectionSettingsClose:
LLARS_DeveloperDetectionSettingsClose()
return

DeveloperTrailSettings:
LLARS_DeveloperTrailSettingsOpen()
return

DeveloperTrailClearNow:
LLARS_DeveloperTrailClearNow()
return

DeveloperTrailSettingsApply:
LLARS_DeveloperTrailSettingsApply()
return

DeveloperTrailHistoryToggle:
LLARS_DeveloperTrailSettingsHistoryToggle()
return

DeveloperTrailSettingsReset:
LLARS_DeveloperTrailSettingsReset()
return

DeveloperTrailSettingsClose:
LLARS_DeveloperTrailSettingsClose()
return

DeveloperTrailColorEdited:
LLARS_DeveloperTrailSettingsPreviewHex()
return

DeveloperTrailChooseEndColor:
LLARS_DeveloperTrailSettingsPickColor("End")
return

DeveloperTrailChooseLineColor:
LLARS_DeveloperTrailSettingsPickColor("Line")
return

PathCfgGuiClose:
PathCfgGuiEscape:
LLARS_DeveloperTrailSettingsClose()
return

ToggleDeveloperLightweight:
LLARS_DeveloperDetectionDetach()
LLARS_DeveloperTrailSettingsClose()
SetTimer, LLARS_DeveloperAutoRefresh, Off
LLARS_DeveloperSavePosition(DeveloperGuiHwnd)
LLARS_DeveloperLightweight := !LLARS_DeveloperLightweight
if !LLARS_PreferencesCommit([{Section:"Developer Mode GUI POS", Key:"lightweight", Value:LLARS_DeveloperLightweight ? 1 : 0}])
	MsgBox, 262192, LLARS Preferences, Could not save Developer Mode layout. The current layout will still be used for this session.
Gosub, DeveloperModeDashboard
return

; Toggles Developer Mode without changing any normal LLARS runtime behavior.
LLARS_DeveloperAutoRefresh:
LLARS_DeveloperTrailUpdateButton()
if !WinExist("Developer Mode ahk_class AutoHotkeyGUI")
{
	LLARS_DeveloperDetectionDetach()
	SetTimer, LLARS_DeveloperAutoRefresh, Off
	return
}

if (LLARS_DeveloperLightweight)
{
	developerActionSnapshot := LLARS_DeveloperActionSnapshot()
	developerActions := developerActionSnapshot.Text
	developerActionSerial := developerActionSnapshot.Serial
	if (developerActions = "")
		developerActions := "No framework actions recorded yet."

	developerLightweightDebug := LLARS_DeveloperLightweightDebugData()
	if (developerLightweightDebug.Signature != LLARS_DeveloperLastLightweightDebug)
	{
		developerLWState := developerLightweightDebug.State
		developerLWRunType := developerLightweightDebug.RunType
		developerLWProgress := developerLightweightDebug.Progress
		developerLWElapsed := developerLightweightDebug.Elapsed
		developerLWFinalSleep := developerLightweightDebug.FinalSleep
		developerLWEngine := developerLightweightDebug.Engine
		developerLWMouseRoute := developerLightweightDebug.MouseRoute
		developerLWKeyboardRoute := developerLightweightDebug.KeyboardRoute

		GuiControl, Dev:, DeveloperLWStateText, %developerLWState%
		GuiControl, Dev:, DeveloperLWRunTypeText, %developerLWRunType%
		GuiControl, Dev:, DeveloperLWProgressText, %developerLWProgress%
		GuiControl, Dev:, DeveloperLWElapsedText, %developerLWElapsed%
		GuiControl, Dev:, DeveloperLWFinalSleepText, %developerLWFinalSleep%
		GuiControl, Dev:, DeveloperLWEngineText, %developerLWEngine%
		GuiControl, Dev:, DeveloperLWMouseRouteText, %developerLWMouseRoute%
		GuiControl, Dev:, DeveloperLWKeyboardRouteText, %developerLWKeyboardRoute%
		LLARS_DeveloperLastLightweightDebug := developerLightweightDebug.Signature
	}

	LLARS_DeveloperMousePixel(developerMouseX, developerMouseY, developerPixelColor, developerInspectorStatus)
	developerLWMouseRGB := LLARS_DeveloperActualRGBText(developerInspectorStatus, developerPixelColor)
	if (developerLWMouseRGB != LLARS_DeveloperLastActualRGB)
	{
		GuiControl, Dev:, DeveloperLWMouseRGBText, %developerLWMouseRGB%
		LLARS_DeveloperLastActualRGB := developerLWMouseRGB
	}
	developerLWSwatch := LLARS_DeveloperSwatchColor(developerInspectorStatus, developerPixelColor)
	if (developerLWSwatch != LLARS_DeveloperLastSwatchColor)
	{
		GuiControl, Dev: +c%developerLWSwatch%, DeveloperLWColorSwatch
		GuiControl, Dev:, DeveloperLWColorSwatch, 100
		LLARS_DeveloperLastSwatchColor := developerLWSwatch
	}

	if (developerActionSerial != LLARS_DeveloperLastActionSerial)
	{
		if LLARS_DeveloperRenderActions(DeveloperActionsHwnd, developerActions)
		{
			LLARS_DeveloperLastActionSerial := developerActionSerial
		}
	}
	LLARS_DeveloperDetectionRefresh()
	return
}

if (LLARS_RUNNING)
{
	if (LLARS_PAUSED)
		developerRunning := "Paused"
	else
		developerRunning := "Running"
}
else
	developerRunning := "Idle"

developerFinalSleep := EstFinalSleepActive ? "Active" : "Inactive"
developerRunType := (LLARS_RUN_TYPE != "") ? LLARS_RUN_TYPE : "Not Started"

if (LLARS_RUNNING && LLARS_RunStartTick > 0)
{
	developerElapsedMS := LLARS_NowMS() - LLARS_RunStartTick
	developerElapsedHours := Floor(developerElapsedMS / 3600000)
	developerElapsedMinutes := Floor(Mod(developerElapsedMS, 3600000) / 60000)
	developerElapsedSeconds := Floor(Mod(developerElapsedMS, 60000) / 1000)
	developerElapsed := developerElapsedHours . "h " . developerElapsedMinutes . "m " . developerElapsedSeconds . "s"
}
else
	developerElapsed := "--"

if (developerRunType = "RunCount" && runcount3 != "")
	developerProgress := count2 . " / " . runcount3
else if (developerRunType = "Timer" && LLARS_RUNNING)
	developerProgress := LLARS_TimerRemainingText(endTime - LLARS_NowMS())
else
	developerProgress := "--"

LLARS_DeveloperMousePixel(developerMouseX, developerMouseY, developerPixelColor, developerInspectorStatus)
developerPixelTargets := LLARS_DeveloperPixelTargets()

developerStartState := (!LLARS_RUNNING && !LLARS_CONTROLS_LOCKED) ? "Enabled" : "Disabled"
developerInfoState := (!LLARS_CONTROLS_LOCKED) ? "Enabled" : "Disabled"
developerConfigState := (!LLARS_CONTROLS_LOCKED) ? "Enabled" : "Disabled"

developerInfoName := "Information"
developerConfigName := LLARS_RUNNING ? "Pause/Resume" : "Setup"

developerHotkeys := ""
developerHotkeys .= "Start: " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk1) . " (" . developerStartState . ")`n"
developerHotkeys .= developerInfoName . ": " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk2) . " (" . developerInfoState . ")`n"
developerHotkeys .= developerConfigName . ": " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk3) . " (" . developerConfigState . ")`n"
developerHotkeys .= "Exit: " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk4) . " (Enabled)"
if (LLARS_lhk5 != "")
	developerHotkeys .= "`nDeveloper Mode: " . LLARS_DeveloperHotkeyDisplay(LLARS_lhk5)

developerScriptHotkeys := LLARS_DeveloperScriptHotkeys()
if (developerScriptHotkeys != "")
	developerHotkeys .= "`n`n" . developerScriptHotkeys

developerActionSnapshot := LLARS_DeveloperActionSnapshot()
developerActions := developerActionSnapshot.Text
developerActionSerial := developerActionSnapshot.Serial
if (developerActions = "")
	developerActions := "No framework actions recorded yet."

developerInputEngine := IsFunc("LLARS_AHI_DeveloperDisplay") ? LLARS_AHI_DeveloperDisplay(LLARS_ROOT) : "Input diagnostics unavailable"
developerDiagnostics := LLARS_DeveloperConfigDiagnostics()

GuiControl, Dev:, DeveloperRunningText, %developerRunning%
GuiControl, Dev:, DeveloperRunTypeText, %developerRunType%
GuiControl, Dev:, DeveloperProgressText, %developerProgress%
GuiControl, Dev:, DeveloperElapsedText, %developerElapsed%
GuiControl, Dev:, DeveloperFinalSleepText, %developerFinalSleep%

developerInspectorText := LLARS_DeveloperInspectorSummary(developerInspectorStatus, developerMouseX, developerMouseY, developerPixelColor, developerPixelTargets)
if (developerInspectorText != LLARS_DeveloperLastInspectorText)
{
    GuiControl, Dev:, DeveloperInspectorSummaryText, %developerInspectorText%
    LLARS_DeveloperLastInspectorText := developerInspectorText
}
developerActualRGB := LLARS_DeveloperActualRGBText(developerInspectorStatus, developerPixelColor)
if (developerActualRGB != LLARS_DeveloperLastActualRGB)
{
    GuiControl, Dev:, DeveloperActualRGBText, %developerActualRGB%
    LLARS_DeveloperLastActualRGB := developerActualRGB
}
developerSwatchColor := LLARS_DeveloperSwatchColor(developerInspectorStatus, developerPixelColor)
if (developerSwatchColor != LLARS_DeveloperLastSwatchColor)
{
    GuiControl, Dev: +c%developerSwatchColor%, DeveloperColorSwatch
    GuiControl, Dev:, DeveloperColorSwatch, 100
    LLARS_DeveloperLastSwatchColor := developerSwatchColor
}
if (developerHotkeys != LLARS_DeveloperLastHotkeys)
{
    GuiControl, Dev:, DeveloperHotkeysSummaryText, %developerHotkeys%
    LLARS_DeveloperLastHotkeys := developerHotkeys
}

if (developerActionSerial != LLARS_DeveloperLastActionSerial)
{
	if LLARS_DeveloperRenderActions(DeveloperActionsHwnd, developerActions)
	{
		LLARS_DeveloperLastActionSerial := developerActionSerial
	}
}

if (developerInputEngine != LLARS_DeveloperLastInputEngine)
{
	GuiControl, Dev:, DeveloperInputEngineText, %developerInputEngine%
	LLARS_DeveloperLastInputEngine := developerInputEngine
}


if (developerDiagnostics != LLARS_DeveloperLastDiagnostics)
{
	GuiControl, Dev:, DeveloperDiagnosticsText, %developerDiagnostics%
	LLARS_DeveloperLastDiagnostics := developerDiagnostics
}
LLARS_DeveloperDetectionRefresh()
return

; Builds the compact live snapshot used by Lightweight Developer Mode.
; Keep every line intentionally short so the lightweight window remains stable
; across Windows DPI/font metrics.
LLARS_DeveloperLightweightDebugData()
{
	global LLARS_RUNNING, LLARS_PAUSED, LLARS_RUN_TYPE, LLARS_RunStartTick
	global EstFinalSleepActive, count2, runcount3, endTime, LLARS_ROOT

	if (LLARS_RUNNING)
		stateText := LLARS_PAUSED ? "Paused" : "Running"
	else
		stateText := "Idle"

	runTypeText := (LLARS_RUN_TYPE != "") ? LLARS_RUN_TYPE : "Not Started"

	if (LLARS_RUNNING && LLARS_RunStartTick > 0)
	{
		elapsedMS := LLARS_NowMS() - LLARS_RunStartTick
		elapsedHours := Floor(elapsedMS / 3600000)
		elapsedMinutes := Floor(Mod(elapsedMS, 3600000) / 60000)
		elapsedSeconds := Floor(Mod(elapsedMS, 60000) / 1000)
		elapsedText := elapsedHours . "h " . elapsedMinutes . "m " . elapsedSeconds . "s"
	}
	else
		elapsedText := "--"

	if (runTypeText = "RunCount" && runcount3 != "")
		progressText := count2 . " / " . runcount3
	else if (runTypeText = "Timer" && LLARS_RUNNING)
		progressText := LLARS_TimerRemainingText(endTime - LLARS_NowMS())
	else
		progressText := "--"

	finalSleepText := EstFinalSleepActive ? "Active" : "Inactive"

	if IsFunc("LLARS_AHI_DeveloperSnapshot")
	{
		inputStatus := LLARS_AHI_DeveloperSnapshot(LLARS_ROOT)
		engineText := inputStatus.Engine . " || " . inputStatus.Driver
		mouseRoute := inputStatus.MouseRoute
		keyboardRoute := inputStatus.KeyboardRoute
	}
	else
	{
		engineText := "Input diagnostics unavailable"
		mouseRoute := "Unavailable"
		keyboardRoute := "Unavailable"
	}

	signature := stateText
		. "`n" . runTypeText
		. "`n" . progressText
		. "`n" . elapsedText
		. "`n" . finalSleepText
		. "`n" . engineText
		. "`n" . mouseRoute
		. "`n" . keyboardRoute

	return {State:stateText
		, RunType:runTypeText
		, Progress:progressText
		, Elapsed:elapsedText
		, FinalSleep:finalSleepText
		, Engine:engineText
		, MouseRoute:mouseRoute
		, KeyboardRoute:keyboardRoute
		, Signature:signature}
}

; Closes only the developer diagnostics window.
CloseDeveloperMode:
LLARS_DeveloperDetectionDetach()
LLARS_DeveloperTrailSettingsClose()
LLARS_DeveloperTrailStop()
SetTimer, LLARS_DeveloperAutoRefresh, Off
SetTimer, LLARS_DeveloperTimingAuditAutoRefresh, Off
Gui Audit: Destroy
DeveloperTimingAuditHwnd := 0
DeveloperTimingAuditListHwnd := 0
LLARS_DeveloperTimingAuditPaused := false
DeveloperTimingAuditLastText := ""
LLARS_DeveloperSavePosition(DeveloperGuiHwnd)
LLARS_DeveloperUIAction("Developer Mode", "Closed")
Gui Dev: Destroy
DeveloperGuiHwnd := 0
Gui 1: Default
Gui 1: Show
return

; Builds Developer Mode pixel-target data from active typed Config.ini color sections.
LLARS_DeveloperPixelTargets()
{
	global LLARS_SCRIPT_DIR, LLARS_DISABLE_SCRIPT_CONFIG

	targets := []
	if (LLARS_DISABLE_SCRIPT_CONFIG)
	{
		targets.Push({Message: "Script Config.ini: Not Required"})
		return targets
	}

	ConfigPath := LLARS_SCRIPT_DIR . "\Config.ini"
	if !FileExist(ConfigPath)
	{
		targets.Push({Message: "Config.ini not found"})
		return targets
	}

	sections := LLARS_ConfigSectionList(ConfigPath)
	if (sections = "ERROR")
	{
		targets.Push({Message: "Unable to read Config.ini"})
		return targets
	}

	pointSections := []
	colorSections := []

	Loop, Parse, sections, `n, `r
	{
		section := LLARS_NormalizeConfigSectionName(A_LoopField)
		if (section = "")
			continue

		if !LLARS_DeveloperConfigSectionActive(ConfigPath, section)
			continue

		configType := GetConfigType(ConfigPath, section)
		if (configType = "coordinate")
		{
			x := LLARS_ConfigReadFile(ConfigPath, section, "x", "ERROR")
			y := LLARS_ConfigReadFile(ConfigPath, section, "y", "ERROR")
			if (x != "ERROR" || y != "ERROR")
				pointSections.Push({Name: section, X: Trim(x), Y: Trim(y)})
			continue
		}

		if (configType = "color")
			colorSections.Push(section)
	}

	if (colorSections.Length() = 0)
	{
		targets.Push({Message: "No configured color targets."})
		return targets
	}

	; Only the shared [Pixel Coordinate] section is treated as an implicit shared
	; fixed pixel.
	sharedPoint := ""
	for _, pointInfo in pointSections
	{
		if (pointInfo.Name = "Pixel Coordinate")
		{
			sharedPoint := pointInfo
			break
		}
	}

	pixelCache := {}
	for colorIndex, colorSection in colorSections
	{
		pointInfo := LLARS_DeveloperPixelPointForColor(ConfigPath, colorSection, pointSections, sharedPoint, colorIndex)
		coordinateText := "Not Set"
		actualColor := "--"

		if IsObject(pointInfo)
		{
			x := pointInfo.X
			y := pointInfo.Y
			if (LLARS_IsNumericConfigValue(x) && LLARS_IsNumericConfigValue(y))
			{
				x := Round(x + 0)
				y := Round(y + 0)
				coordinateText := "x" . x . " || y" . y
				cacheKey := x . "|" . y
				if (pixelCache.HasKey(cacheKey))
					actualColor := pixelCache[cacheKey]
				else
				{
					actualColor := LLARS_DeveloperPixelColorAt(x, y)
					pixelCache[cacheKey] := actualColor
				}
			}
		}

		colorKey := LLARS_GetColorKey(ConfigPath, colorSection)
		targetColor := LLARS_ConfigReadFile(ConfigPath, colorSection, colorKey, "ERROR")
		targetColor := Trim(targetColor)
		if (targetColor = "ERROR" || !RegExMatch(targetColor, "i)^0x[0-9A-F]{6}$"))
			targetColor := "Not Set"
		else
			StringUpper, targetColor, targetColor

		targets.Push({Name: colorSection
			, Coordinates: IsObject(pointInfo) ? coordinateText : "Search"
			, ActualColor: actualColor
			, TargetColor: targetColor
			, HasFixedPoint: IsObject(pointInfo)})
	}

	return targets
}

; The fixed readout and swatch share the same active-game mouse sample.
LLARS_DeveloperActualRGBText(status, mouseColor)
{
    if (status != "ACTIVE" || !RegExMatch(mouseColor, "i)^0x[0-9a-f]{6}$"))
        return "--"
    StringUpper, mouseColor, mouseColor
    return "0x" . SubStr(mouseColor, 3)
}

; Avoid stale/wrong-app colors when RuneScape loses focus.
LLARS_DeveloperSwatchColor(status, mouseColor)
{
    if (status != "ACTIVE" || !RegExMatch(mouseColor, "i)^0x[0-9a-f]{6}$"))
        return "E1E7EF"
    StringUpper, mouseColor, mouseColor
    return SubStr(mouseColor, 3)
}

; Human-readable, scrollable inspector snapshot. Visible panes are native
; controls on the Developer Mode window, so their labels cannot disappear
; behind independently displayed child GUIs. Values still refresh live.
LLARS_DeveloperInspectorSummary(status, mouseX, mouseY, mouseColor, targets)
{
    output := "Game Status: " . status . "`r`n"
    output .= "Mouse X: " . mouseX . "`r`n"
    output .= "Mouse Y: " . mouseY . "`r`n"
    output .= "Detection: " . (IsFunc("LLARS_DetectionDisplay") ? LLARS_DetectionDisplay(true) : "None")
    if (!IsObject(targets) || targets.Length() = 0)
        return output . "`r`n`r`nNo configured color targets."
    for _, targetInfo in targets
    {
        if (targetInfo.HasKey("Message"))
            output .= "`r`n`r`n" . targetInfo.Message
        else
        {
            output .= "`r`n`r`n" . targetInfo.Name . ": " . targetInfo.Coordinates
            output .= "`r`nTarget RGB: " . targetInfo.TargetColor
        }
    }
    return output
}

LLARS_DeveloperConfigSectionActive(ConfigPath, section)
{
	option := LLARS_ConfigReadFile(ConfigPath, section, "option", "true")
	option := Trim(option)
	StringLower, optionLower, option
	if (optionLower = "false")
		return false

	depends := LLARS_ConfigReadFile(ConfigPath, section, "depends", "ERROR")
	if (depends != "ERROR" && Trim(depends) != "")
	{
		depends := Trim(depends)
		dependsOption := LLARS_ConfigReadFile(ConfigPath, depends, "option", "true")
		dependsOption := Trim(dependsOption)
		StringLower, dependsOptionLower, dependsOption
		if (dependsOptionLower = "false")
			return false
	}

	return true
}

LLARS_DeveloperPixelPointForColor(ConfigPath, colorSection, pointSections, sharedPoint, colorIndex)
{
	; MultiColor templates can explicitly map each color section to the exact coordinate section it belongs to.
	mappedCoordinate := LLARS_ConfigReadFile(ConfigPath, colorSection, "coordinate", "ERROR")
	mappedCoordinate := Trim(mappedCoordinate)
	if (mappedCoordinate != "" && mappedCoordinate != "ERROR")
	{
		for _, pointInfo in pointSections
		{
			if (pointInfo.Name = mappedCoordinate)
				return pointInfo
		}
	}

	if IsObject(sharedPoint)
		return sharedPoint

	colorToken := LLARS_DeveloperPixelSectionToken(colorSection)
	if (colorToken != "")
	{
		for _, pointInfo in pointSections
		{
			if (LLARS_DeveloperPixelSectionToken(pointInfo.Name) = colorToken)
				return pointInfo
		}
	}

	; Do not pair a standalone color with a coordinate by list position.
	return ""
}

LLARS_DeveloperPixelSectionToken(section)
{
	token := Trim(section)
	StringLower, token, token
	token := RegExReplace(token, "i)\b(target|pixel|color|coordinate|coordinates|empty|default)\b", "")
	token := RegExReplace(token, "[^a-z0-9]+", "")
	return token
}

LLARS_DeveloperPixelColorAt(x, y)
{
	if !LLARS_IsRuneScapeActive()
		return "--"

	x := Round(x + 0)
	y := Round(y + 0)
    if LLARS_DeveloperDetectionVisible()
    {
        hwnd := DllCall("GetForegroundWindow","Ptr")
        if !LLARS_DeveloperTrailGeometry(hwnd,sx,sy,w,h)
            return "--"
        ref := LLARS_DeveloperDetectionInspectPixel(sx+x,sy+y)
        if (ref=0xFFFFFFFF)
            return "--"
        return Format("0x{:02X}{:02X}{:02X}",ref&255,(ref>>8)&255,(ref>>16)&255)
    }
    PixelGetColor, developerColor, %x%, %y%, RGB
	if (developerColor = "")
		return "--"

	StringUpper, developerColor, developerColor
	return developerColor
}

LLARS_DeveloperHotkeyDisplay(hotkey)
{
	hotkey := Trim(hotkey)
	if (hotkey = "")
		return "Not Set"

	hasCtrl := InStr(hotkey, "^")
	hasAlt := InStr(hotkey, "!")
	hasShift := InStr(hotkey, "+")
	hasWin := InStr(hotkey, "#")

	keyName := hotkey
	StringReplace, keyName, keyName, ~, , All
	StringReplace, keyName, keyName, $, , All
	StringReplace, keyName, keyName, *, , All
	StringReplace, keyName, keyName, <, , All
	StringReplace, keyName, keyName, >, , All
	StringReplace, keyName, keyName, ^, , All
	StringReplace, keyName, keyName, !, , All
	StringReplace, keyName, keyName, +, , All
	StringReplace, keyName, keyName, #, , All
	keyName := Trim(keyName)
	keyName := RegExReplace(keyName, "i)\s+Up$")

	if (StrLen(keyName) = 1)
		StringUpper, keyName, keyName
	else
	{
		displayKey := GetKeyName(keyName)
		if (displayKey != "")
			keyName := displayKey
	}

	displayHotkey := ""
	if (hasCtrl)
		displayHotkey .= "Ctrl+"
	if (hasAlt)
		displayHotkey .= "Alt+"
	if (hasShift)
		displayHotkey .= "Shift+"
	if (hasWin)
		displayHotkey .= "Win+"

	return displayHotkey . keyName
}

LLARS_DeveloperScriptHotkeys()
{
	global LLARS_SCRIPT_DIR

	ConfigPath := LLARS_SCRIPT_DIR . "\Config.ini"
	if !FileExist(ConfigPath)
		return ""

	hotkeys := ""
	sections := LLARS_ConfigSectionList(ConfigPath)
	if (sections = "ERROR")
		return ""

	Loop, Parse, sections, `n, `r
	{
		section := LLARS_NormalizeConfigSectionName(A_LoopField)
		if (section = "")
			continue

		if (GetConfigType(ConfigPath, section) != "hotkey")
			continue

		option := LLARS_ConfigReadFile(ConfigPath, section, "option", "true")
		option := Trim(option)
		StringLower, optionLower, option
		if (optionLower = "false")
			continue

		depends := LLARS_ConfigReadFile(ConfigPath, section, "depends", "ERROR")
		if (depends != "ERROR" && Trim(depends) != "")
		{
			depends := Trim(depends)
			dependsOption := LLARS_ConfigReadFile(ConfigPath, depends, "option", "true")
			dependsOption := Trim(dependsOption)
			StringLower, dependsOptionLower, dependsOption
			if (dependsOptionLower = "false")
				continue
		}

		hotkeyValue := LLARS_ConfigReadFile(ConfigPath, section, "hotkey", "ERROR")
		if (hotkeyValue = "ERROR" || Trim(hotkeyValue) = "")
			hotkeys .= section . ": Not Set`n"
		else
			hotkeys .= section . ": " . LLARS_DeveloperHotkeyDisplay(Trim(hotkeyValue)) . "`n"
	}

	return RTrim(hotkeys, "`n`r")
}

LLARS_DeveloperConfigDiagnostics()
{
	global LLARS_SCRIPT_DIR, LLARS_DISABLE_SCRIPT_CONFIG

	if (LLARS_DISABLE_SCRIPT_CONFIG)
		return "Script Config.ini: Not Required"

	ConfigPath := LLARS_SCRIPT_DIR "\Config.ini"
	if !FileExist(ConfigPath)
		return "Config.ini not found"

	diagnostics := ""
	sections := LLARS_ConfigSectionList(ConfigPath)
	if (sections = "ERROR")
		return "Unable to read Config.ini"

	Loop, Parse, sections, `n, `r
	{
		section := LLARS_NormalizeConfigSectionName(A_LoopField)
		if (section = "")
			continue

		option := LLARS_ConfigReadFile(ConfigPath, section, "option", "true")
		option := Trim(option)
		StringLower, optionLower, option
		if (optionLower = "false")
			continue

		depends := LLARS_ConfigReadFile(ConfigPath, section, "depends", "ERROR")
		if (depends != "ERROR" && Trim(depends) != "")
		{
			depends := Trim(depends)
			dependsOption := LLARS_ConfigReadFile(ConfigPath, depends, "option", "true")
			dependsOption := Trim(dependsOption)
			StringLower, dependsOptionLower, dependsOption
			if (dependsOptionLower = "false")
				continue
		}

		configType := GetConfigType(ConfigPath, section)
		if (configType = "hotkey")
		{
			hotkeyValue := LLARS_ConfigReadFile(ConfigPath, section, "hotkey", "ERROR")
			if (hotkeyValue = "ERROR" || Trim(hotkeyValue) = "")
				diagnostics .= section . ": Hotkey missing`n"
			else if (!LLARS_IsValidConfigHotkey(hotkeyValue))
				diagnostics .= section . ": Hotkey invalid`n"
			continue
		}

		if (configType = "coordinate")
		{
			x := LLARS_ConfigReadFile(ConfigPath, section, "x", "ERROR")
			y := LLARS_ConfigReadFile(ConfigPath, section, "y", "ERROR")
			xmin := LLARS_ConfigReadFile(ConfigPath, section, "xmin", "ERROR")
			xmax := LLARS_ConfigReadFile(ConfigPath, section, "xmax", "ERROR")
			ymin := LLARS_ConfigReadFile(ConfigPath, section, "ymin", "ERROR")
			ymax := LLARS_ConfigReadFile(ConfigPath, section, "ymax", "ERROR")

			hasPointCoordinates := (x != "ERROR" || y != "ERROR")
			hasRectangleCoordinates := (xmin != "ERROR" || xmax != "ERROR" || ymin != "ERROR" || ymax != "ERROR")
			coordinateInvalid := false

			if (hasPointCoordinates)
			{
				if (x = "ERROR" || y = "ERROR" || Trim(x) = "" || Trim(y) = "")
					coordinateInvalid := true
				else if (!LLARS_IsNumericConfigValue(x) || !LLARS_IsNumericConfigValue(y))
					coordinateInvalid := true
			}
			else if (hasRectangleCoordinates)
			{
				if (xmin = "ERROR" || xmax = "ERROR" || ymin = "ERROR" || ymax = "ERROR")
					coordinateInvalid := true
				else if (Trim(xmin) = "" || Trim(xmax) = "" || Trim(ymin) = "" || Trim(ymax) = "")
					coordinateInvalid := true
				else if (!LLARS_IsNumericConfigValue(xmin) || !LLARS_IsNumericConfigValue(xmax) || !LLARS_IsNumericConfigValue(ymin) || !LLARS_IsNumericConfigValue(ymax))
					coordinateInvalid := true
				else if ((xmin + 0) > (xmax + 0) || (ymin + 0) > (ymax + 0))
					coordinateInvalid := true
			}
			else
				coordinateInvalid := true

			if (coordinateInvalid)
				diagnostics .= section . ": Coordinates missing/invalid`n"
			continue
		}

		if (configType = "color")
		{
			colorKey := LLARS_GetColorKey(ConfigPath, section)
			colorValue := LLARS_ConfigReadFile(ConfigPath, section, colorKey, "ERROR")
			if (colorValue = "ERROR" || !RegExMatch(Trim(colorValue), "i)^0x[0-9A-F]{6}$"))
				diagnostics .= section . ": Color missing/invalid`n"
		}
	}

	if (diagnostics = "")
		return "No typed configuration problems found."

	return RTrim(diagnostics, "`n`r")
}

; Opens the project's GitHub repository from the configuration error window.
GitLink:
run, https://github.com/Gubna-Tech/RuneScape
Exitapp

; Opens Discord from the configuration error window and exits the script.
DiscordError:
Run, https://discord.gg/Wmmf65myPG
Exitapp

; Closes the script from the configuration error window.
CloseError:
ExitApp

; Opens the project's MIT license page.
MIT:
run https://github.com/Gubna-Tech/RuneScape/blob/main/LICENSE
return

; ============================================================================
; |     GAME NOT FOUND     -     GAME NOT FOUND     -     GAME NOT FOUND     |
; ============================================================================

; Handles the Game Not Found prompt and offers an installed client when possible.
CloseGNF:
Gui GNF: Destroy

; Checks for the Jagex Launcher and RuneScape client.
if FileExist("C:\Program Files (x86)\Jagex Launcher\JagexLauncher.exe")
{
	if FileExist("C:\Program Files\Jagex\RuneScape Launcher\RuneScape.exe")
	{
		Menu, Tray, NoIcon
		Gui Client: +LastFound +OwnDialogs +AlwaysOnTop
		LLARS_VisualPrepare("Client")
		Gui Client: Font, % LLARS_ThemeFont("s13 Bold cEF4444"), Segoe UI
		Gui Client: Add, Text, Center w220 x5, ERROR
		Gui Client: Add, Text, center x5 w220,
		Gui Client: Font, % LLARS_ThemeFont("s12 Bold c24324A"), Segoe UI
		Gui Client: Add, Text, Center w220 x5, RuneScape and Jagex Launcher Both Found.
		Gui Client: Add, Text, center x5 w220,
		Gui Client: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
		Gui Client: Add, Text, Center w220 x5, Please select below either RuneScape or Jagex to launch the appropriate client for your account.
		Gui Client: Add, Text, center x5 w220,
		Gui Client: Add, Button, gJagex w150 x40 center, Jagex
		Gui Client: Add, Button, gRuneScape w150 x40 center, RuneScape
		Gui Client: -ToolWindow +E0x40000
		Gui Client: -caption
		Gui Client: Show, center w230, Multiple Client
		LLARS_VisualFinish("Client")
		return
	}
	else
	{
		Gui 1: Show
		Run, C:\Program Files (x86)\Jagex Launcher\JagexLauncher.exe
		return
	}
}

else if FileExist("C:\Program Files\Jagex\RuneScape Launcher\RuneScape.exe")
{
	Gui 1: Show
	Run, rs-launch://www.runescape.com/k=5/l=$(Language:0)/jav_config.ws
	return
}

else
{
	Menu, Tray, NoIcon
	Gui Client: +LastFound +OwnDialogs +AlwaysOnTop
	LLARS_VisualPrepare("Client")
	Gui Client: Font, % LLARS_ThemeFont("s13 Bold cEF4444"), Segoe UI
	Gui Client: Add, Text, Center w220 x5, ERROR
	Gui Client: Add, Text, center x5 w220,
	Gui Client: Font, % LLARS_ThemeFont("s12 Bold c24324A"), Segoe UI
	Gui Client: Add, Text, Center w220 x5, Neither RuneScape Nor Jagex Launcher Were Found.
	Gui Client: Add, Text, center x5 w220,
	Gui Client: Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
	Gui Client: Add, Text, Center w220 x5, No game client was detected in its expected location, please manually launch RuneScape.
	Gui Client: Add, Text, center x5 w220,
	Gui Client: Add, Text, Center w220 x5, Please ensure that RuneScape is open before attempting to start the script again.
	Gui Client: Add, Text, center x5 w220,
	Gui Client: Add, Button, gCloseClient w150 x40 center, Close Error
	Gui Client: -ToolWindow +E0x40000
	Gui Client: -caption
	Gui Client: Show, center w230, No Client Detected
	LLARS_VisualFinish("Client")
	return
}

return

; Closes the client-detection message and returns to the main LLARS GUI.
CloseClient:
Gui Client: Destroy
Gui 1: Show
return

; Launches the Jagex Launcher from the client-selection window.
Jagex:
Gui Client: Destroy
Gui 1: Show
Run, C:\Program Files (x86)\Jagex Launcher\JagexLauncher.exe
return

; Launches the RuneScape client from the client-selection window.
RuneScape:
Gui Client: Destroy
Gui 1: Show
Run, rs-launch://www.runescape.com/k=5/l=$(Language:0)/jav_config.ws
return

LLARS_InsightsReopen:
LLARS_InsightsOpen("20")
return

#Include %A_LineFile%\..\LLARS_InsightsReport.ahk
