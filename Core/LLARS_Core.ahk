; ================================================================
; |     LLARS CORE     -     LLARS CORE                          |
; ================================================================

global LLARS_CONFIG_FILE
global LLARS_DISABLE_SCRIPT_CONFIG

; ================================================================
; |     CORE FUNCTIONS     -     CORE FUNCTIONS                  |
; ================================================================
; Allows LLARS borderless GUI windows to be dragged with the mouse.
WM_LBUTTONDOWN() {
	global LLARS_CHECKPOS_DISABLED

	If (A_Gui)
	{
		if GetKeyState("Ctrl", "P")
			LLARS_CHECKPOS_DISABLED := true
		PostMessage, 0xA1, 2
	}
}

; Restores normal CheckPOS protection after a Ctrl+drag move completes.
WM_EXITSIZEMOVE(wParam := 0, lParam := 0, msg := 0, hwnd := 0) {
	global LLARS_CHECKPOS_DISABLED, LLARSMainGuiHwnd, DeveloperGuiHwnd

	LLARS_CHECKPOS_DISABLED := false
	if (LLARSMainGuiHwnd && hwnd = LLARSMainGuiHwnd)
		LLARS_MainSavePosition(LLARSMainGuiHwnd)
	if (DeveloperGuiHwnd && hwnd = DeveloperGuiHwnd)
		LLARS_DeveloperSavePosition(DeveloperGuiHwnd)
}

; Rechecks interactive LLARS window positions whenever Windows reports a move.
WM_WINDOWPOSCHANGED(wParam, lParam, msg, hwnd) {
	CheckPOS(hwnd)
}

; Keeps every interactive LLARS GUI fully inside the visible desktop area.
CheckPOS(hwnd := "")
{
	global LLARS_CHECKPOS_DISABLED

	if (LLARS_CHECKPOS_DISABLED)
		return

	if (hwnd = "")
		hwnd := WinExist("A")

	if (!hwnd)
		return

	WinGet, processID, PID, ahk_id %hwnd%
	if (processID != DllCall("GetCurrentProcessId"))
		return

	WinGetTitle, guiTitle, ahk_id %hwnd%
	isLLARSMainTitle := (guiTitle = "LLARS" || InStr(guiTitle, "LLARS - v") = 1)
	if (!isLLARSMainTitle)
	{
		if guiTitle not in Combo,Window Targeting,Reset Configuration,Coordinates,Colors,Hotkeys,Information,Input Settings,Developer Mode,Multiple Client,No Client Detected,Config Error,Game Not Found,Timer,Coordinate Verifier,Timer Helper
			return
	}

	WinGetPos, GUIx, GUIy, GUIw, GUIh, ahk_id %hwnd%
	if (GUIw = "" || GUIh = "")
		return

	; Clamp against the work area of the monitor nearest this window instead of the primary monitor.
	hMonitor := DllCall("MonitorFromWindow", "Ptr", hwnd, "UInt", 2, "Ptr")
	if (hMonitor)
	{
		VarSetCapacity(monitorInfo, 40, 0)
		NumPut(40, monitorInfo, 0, "UInt")
		if DllCall("GetMonitorInfo", "Ptr", hMonitor, "Ptr", &monitorInfo)
		{
			workLeft := NumGet(monitorInfo, 20, "Int")
			workTop := NumGet(monitorInfo, 24, "Int")
			workRight := NumGet(monitorInfo, 28, "Int")
			workBottom := NumGet(monitorInfo, 32, "Int")
		}
	}

	if (workRight = "" || workBottom = "")
	{
		workLeft := 0
		workTop := 0
		workRight := A_ScreenWidth
		workBottom := A_ScreenHeight
	}

	X := GUIx
	Y := GUIy
	maxX := workRight - GUIw
	maxY := workBottom - GUIh
	if (maxX < workLeft)
		maxX := workLeft
	if (maxY < workTop)
		maxY := workTop

	if (X < workLeft)
		X := workLeft
	if (Y < workTop)
		Y := workTop
	if (X > maxX)
		X := maxX
	if (Y > maxY)
		Y := maxY

	if (X != GUIx || Y != GUIy)
		WinMove, ahk_id %hwnd%,, X, Y
}

; Reads the current main LLARS GUI position by HWND only.
LLARS_MainGetPosition(ByRef x, ByRef y, hwnd := 0)
{
	global LLARSMainGuiHwnd

	if (!hwnd)
		hwnd := LLARSMainGuiHwnd
	if (!hwnd || !WinExist("ahk_id " . hwnd))
		return false

	WinGetPos, x, y,,, ahk_id %hwnd%
	if !LLARS_IsNumericConfigValue(x) || !LLARS_IsNumericConfigValue(y)
		return false

	x := Round(x + 0)
	y := Round(y + 0)
	return true
}

; Reads a valid saved main LLARS GUI top-left position.
LLARS_MainLoadPosition(ByRef x, ByRef y)
{
	global LLARS_CONFIG_FILE

	x := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "GUI POS", "guix", "ERROR")
	y := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "GUI POS", "guiy", "ERROR")
	x := Trim(x)
	y := Trim(y)
	if (x = "ERROR" || y = "ERROR" || !LLARS_IsNumericConfigValue(x) || !LLARS_IsNumericConfigValue(y))
	{
		x := ""
		y := ""
		return false
	}

	x := Round(x + 0)
	y := Round(y + 0)
	return true
}

; Saves the main LLARS GUI position only when its actual HWND still exists and Windows returned valid coordinates.
LLARS_MainSavePosition(hwnd := 0)
{
	global LLARS_CONFIG_FILE, LLARSMainGuiHwnd

	if (!hwnd)
		hwnd := LLARSMainGuiHwnd
	if !LLARS_MainGetPosition(x, y, hwnd)
		return false

	LLARS_ConfigWriteFile(LLARS_CONFIG_FILE, "GUI POS", "guix", x)
	LLARS_ConfigWriteFile(LLARS_CONFIG_FILE, "GUI POS", "guiy", y)
	return true
}

; Reads a valid saved Developer Mode top-left position.
LLARS_DeveloperLoadPosition(ByRef x, ByRef y)
{
	global LLARS_CONFIG_FILE

	x := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Developer Mode GUI POS", "guix", "ERROR")
	y := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Developer Mode GUI POS", "guiy", "ERROR")
	x := Trim(x)
	y := Trim(y)
	if (x = "ERROR" || y = "ERROR")
		return false
	if !LLARS_IsNumericConfigValue(x) || !LLARS_IsNumericConfigValue(y)
		return false
	x := Round(x + 0)
	y := Round(y + 0)
	return true
}

; Saves Developer Mode by HWND only when Windows returned real coordinates.
LLARS_DeveloperSavePosition(hwnd := 0)
{
	global LLARS_CONFIG_FILE, DeveloperGuiHwnd

	if (!hwnd)
		hwnd := DeveloperGuiHwnd
	if (!hwnd || !WinExist("ahk_id " . hwnd))
		return false

	WinGetPos, x, y,,, ahk_id %hwnd%
	if !LLARS_IsNumericConfigValue(x) || !LLARS_IsNumericConfigValue(y)
		return false

	LLARS_ConfigWriteFile(LLARS_CONFIG_FILE, "Developer Mode GUI POS", "guix", x)
	LLARS_ConfigWriteFile(LLARS_CONFIG_FILE, "Developer Mode GUI POS", "guiy", y)
	return true
}

; Waits for the primary key of a configured hotkey to be released.
LLARS_WaitForHotkeyRelease(hotkey)
{
	hotkey := Trim(hotkey)
	if (hotkey = "")
		return

	keyName := RegExReplace(hotkey, "^[\$\*\~<>\^!+#]+")
	if (keyName = "" || InStr(keyName, " & "))
		return

	KeyWait, %keyName%
}

; Finds existing LLARS AutoHotkey windows and closes them
; to prevent multiple active LLARS instances from running simultaneously.
CloseOtherLLARS()
{
	WinGet, hWndList, List, LLARS
	WinGet, hWndList2, List, Script Selector
	Loop, %hWndList%
	{
		hWnd := hWndList%A_Index%
		WinGet, processName, ProcessName, ahk_id %hWnd%
		if (processName = "AutoHotkey.exe" || processName = "AutoHotkeyU64.exe" || processName = "AutoHotkeyU32.exe")
		{
			WinClose, % "ahk_id " hWnd
		}
	}

	Loop, %hWndList2%
	{
		hWnd := hWndList2%A_Index%
		WinGet, processName, ProcessName, ahk_id %hWnd%
		if (processName = "AutoHotkey.exe" || processName = "AutoHotkeyU64.exe" || processName = "AutoHotkeyU32.exe")
		{
			WinClose, % "ahk_id " hWnd
		}
	}
}

; Forces normal LLARS keyboard hotkeys to use AutoHotkey's keyboard hook
; instead of Windows RegisterHotKey.
LLARS_HookHotkey(hotkey)
{
	hotkey := Trim(hotkey)
	if (hotkey = "")
		return ""
	if (SubStr(hotkey, 1, 1) = "$")
		return hotkey
	return "$" . hotkey
}

; Developer Mode remains available even if Ctrl/Alt/Shift/Win happens to be held.
LLARS_AlwaysHotkey(hotkey)
{
	hotkey := Trim(hotkey)
	if (hotkey = "")
		return ""
	hotkey := RegExReplace(hotkey, "^[\$\*]+")
	return "$*" . hotkey
}

; Reads the shared LLARS hotkeys and safely enables, disables, or remaps them.
SetLLARSHOTKEYS(state := "On", startOnly := false)
{
	global LLARS_lhk1
	global LLARS_lhk2
	global LLARS_lhk3
	global LLARS_lhk4
	global LLARS_RUNNING
	global LLARS_CONTROLS_LOCKED

	lhk1 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Start", "hotkey", "ERROR")
	if (lhk1 = "ERROR")
		lhk1 := ""
	lhk1 := Trim(lhk1)

	oldlhk1 := LLARS_HookHotkey(LLARS_lhk1)
	newlhk1 := LLARS_HookHotkey(lhk1)

	; Disable the previously configured Start hotkey if it changed.
	if (oldlhk1 != "" && LLARS_lhk1 != lhk1)
		Hotkey, %oldlhk1%, Start, Off

	; Save the current Start hotkey.
	LLARS_lhk1 := lhk1

	; Enable/disable the current Start hotkey.
	if (newlhk1 != "")
	{
		if (state = "On" && !LLARS_RUNNING && !LLARS_CONTROLS_LOCKED)
			Hotkey, %newlhk1%, Start, On
		else
			Hotkey, %newlhk1%, Start, Off
	}

	; Only update the Start hotkey when requested.
	if (startOnly)
		return true

	lhk2 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Information", "hotkey", "ERROR")
	lhk3 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Setup/Pause/Resume", "hotkey", "ERROR")
	if (lhk3 = "ERROR")
		lhk3 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Color/Coordinate/Hotkey Hotkey", "hotkey", "ERROR")
	lhk4 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Exit", "hotkey", "ERROR")
	if (lhk2 = "ERROR")
		lhk2 := ""
	if (lhk3 = "ERROR")
		lhk3 := ""
	if (lhk4 = "ERROR")
		lhk4 := ""
	lhk2 := Trim(lhk2)
	lhk3 := Trim(lhk3)
	lhk4 := Trim(lhk4)

	oldlhk2 := LLARS_HookHotkey(LLARS_lhk2)
	newlhk2 := LLARS_HookHotkey(lhk2)
	oldlhk3 := LLARS_HookHotkey(LLARS_lhk3)
	newlhk3 := LLARS_HookHotkey(lhk3)
	oldlhk4 := LLARS_HookHotkey(LLARS_lhk4)
	newlhk4 := LLARS_HookHotkey(lhk4)

	; Information remains available throughout the run on its own binding.
	if (oldlhk2 != "" && LLARS_lhk2 != lhk2)
	{
		Hotkey, %oldlhk2%, Info, Off
		Hotkey, %oldlhk2%, PauseB, Off
	}
	LLARS_lhk2 := lhk2
	if (newlhk2 != "")
	{
		Hotkey, %newlhk2%, PauseB, Off
		if (state = "On" && !LLARS_CONTROLS_LOCKED)
			Hotkey, %newlhk2%, Info, On
		else
			Hotkey, %newlhk2%, Info, Off
	}

	; The Setup binding opens Setup while idle and toggles Pause/Resume while running.
	if (oldlhk3 != "" && LLARS_lhk3 != lhk3)
	{
		Hotkey, %oldlhk3%, Combo, Off
		Hotkey, %oldlhk3%, ResumeB, Off
		Hotkey, %oldlhk3%, TogglePauseResume, Off
	}
	LLARS_lhk3 := lhk3
	if (newlhk3 != "")
	{
		Hotkey, %newlhk3%, ResumeB, Off
		if (state = "On" && !LLARS_CONTROLS_LOCKED)
		{
			if (LLARS_RUNNING)
			{
				Hotkey, %newlhk3%, Combo, Off
				Hotkey, %newlhk3%, TogglePauseResume, On
			}
			else
			{
				Hotkey, %newlhk3%, TogglePauseResume, Off
				Hotkey, %newlhk3%, Combo, On
			}
		}
		else
		{
			Hotkey, %newlhk3%, Combo, Off
			Hotkey, %newlhk3%, TogglePauseResume, Off
		}
	}

	; Exit uses the same normal dynamic-hotkey path as Pause/Resume and stays enabled.
	if (lhk4 = "" || !LLARS_IsValidConfigHotkey(lhk4))
		return false

	if (oldlhk4 != "" && LLARS_lhk4 != lhk4)
		Hotkey, %oldlhk4%, ExitB, Off

	LLARS_lhk4 := lhk4
	Hotkey, %newlhk4%, ExitB, On

	return true
}

; Keeps Developer Mode available independently of normal LLARS hotkey state.
LLARS_EnableDeveloperHotkey(lhk5 := "")
{
	global LLARS_lhk5

	if (lhk5 = "")
		lhk5 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Developer Mode", "hotkey", "ERROR")

	if (lhk5 = "ERROR")
		lhk5 := ""
	lhk5 := Trim(lhk5)

	; A temporary missing/blank config read never disables the last known Developer Mode hotkey.
	if (lhk5 = "")
		return

	; If the configured Developer Mode key is unchanged, explicitly make sure its hook is still enabled after any GUI/control/hotkey state transition.
	if (LLARS_lhk5 = lhk5)
	{
		newlhk5 := LLARS_AlwaysHotkey(lhk5)
		Hotkey, %newlhk5%, DeveloperModeHotkey, On
		return
	}

	oldlhk5 := LLARS_AlwaysHotkey(LLARS_lhk5)
	newlhk5 := LLARS_AlwaysHotkey(lhk5)

	if (oldlhk5 != "")
		Hotkey, %oldlhk5%, DeveloperModeHotkey, Off

	LLARS_lhk5 := lhk5
	Hotkey, %newlhk5%, DeveloperModeHotkey, On
}

; Applies shared hotkey config changes without cycling unchanged bindings.
LLARS_CheckHotkeyConfig()
{
	global LLARS_lhk1, LLARS_lhk2, LLARS_lhk3, LLARS_lhk4, LLARS_lhk5

	lhk1 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Start", "hotkey", "ERROR")
	lhk2 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Information", "hotkey", "ERROR")
	lhk3 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Setup/Pause/Resume", "hotkey", "ERROR")
	if (lhk3 = "ERROR")
		lhk3 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Color/Coordinate/Hotkey Hotkey", "hotkey", "ERROR")
	lhk4 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Exit", "hotkey", "ERROR")
	lhk5 := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Developer Mode", "hotkey", "ERROR")

	if (lhk1 = "ERROR" || lhk2 = "ERROR" || lhk3 = "ERROR" || lhk4 = "ERROR")
		return

	if (lhk5 = "ERROR")
		lhk5 := ""

	lhk1 := Trim(lhk1)
	lhk2 := Trim(lhk2)
	lhk3 := Trim(lhk3)
	lhk4 := Trim(lhk4)
	lhk5 := Trim(lhk5)

	if (lhk1 != LLARS_lhk1 || lhk2 != LLARS_lhk2 || lhk3 != LLARS_lhk3 || lhk4 != LLARS_lhk4)
		SetLLARSHOTKEYS("On")

	LLARS_EnableDeveloperHotkey(lhk5)
}

; Normalizes an individual section name supplied by config enumeration or callers.
LLARS_NormalizeConfigSectionName(section)
{
	section := Trim(section)
	section := StrReplace(section, Chr(0xFEFF))
	section := StrReplace(section, "[")
	section := StrReplace(section, "]")
	return Trim(section)
}

; Filters disabled sections for status/diagnostics; validation stays in CheckConfigFile().
LLARS_ConfigSectionEnabled(ConfigPath, section)
{
	section := LLARS_NormalizeConfigSectionName(section)
	option := LLARS_ConfigReadFile(ConfigPath, section, "option", "true")
	option := Trim(option)
	StringLower, optionLower, option
	if (optionLower = "false")
		return false

	depends := LLARS_ConfigReadFile(ConfigPath, section, "depends", "ERROR")
	if (depends = "ERROR" || Trim(depends) = "")
		return true

	depends := Trim(depends)
	dependsOption := LLARS_ConfigReadFile(ConfigPath, depends, "option", "true")
	dependsOption := Trim(dependsOption)
	StringLower, dependsOptionLower, dependsOption
	return (dependsOptionLower != "false")
}

; Returns the current script's derived mechanical setup capabilities.
LLARS_GetScriptCapabilities()
{
	global LLARS_SCRIPT_DIR, LLARS_DISABLE_SCRIPT_CONFIG
	configPath := LLARS_SCRIPT_DIR . "\Config.ini"
	disabledOverride := LLARS_DISABLE_SCRIPT_CONFIG ? true : ""
	return LLARS_ConfigCapabilityScan(configPath, A_ScriptFullPath, disabledOverride)
}

; Converts category counters into the four user-facing preflight states.
LLARS_SetupCategoryState(capabilityAvailable, requiredCount, missingCount, invalidCount)
{
	if (!capabilityAvailable)
		return "Not Required"
	if (invalidCount > 0)
		return "Invalid"
	if (missingCount > 0)
		return "Missing"
	return "Ready"
}

; Stable per-field findings for Check Setup. Aggregated category states remain
; backward compatible for the main status panel and support bundles.
LLARS_SetupRecordIssue(ByRef result, section, category, state, reason)
{
    result.FieldIssues.Push({Section: section, Category: category, State: state, Reason: reason})
}

; Builds one side-effect-free setup result used by the main status panel,
; Setup preflight, diagnostics, and actionable setup navigation.
LLARS_BuildSetupPreflight(includeInput := true)
{
	global LLARS_ROOT, LLARS_SCRIPT_DIR, LLARS_DISABLE_SCRIPT_CONFIG

	caps := LLARS_GetScriptCapabilities()
	result := {Capabilities: caps, Items: {}, FieldIssues: [], Overall: "Ready", IssueCount: 0, RequiredCount: 0}
	counts := {hotkey: {required: 0, missing: 0, invalid: 0}
		, coordinate: {required: 0, missing: 0, invalid: 0}
		, color: {required: 0, missing: 0, invalid: 0}
		, timer: {required: 0, missing: 0, invalid: 0}}

	configPath := LLARS_SCRIPT_DIR . "\Config.ini"
	if (caps.ConfigExists)
	{
		sections := LLARS_ConfigSectionList(configPath)
		if (sections != "ERROR")
		{
			Loop, Parse, sections, `n, `r
			{
				section := LLARS_NormalizeConfigSectionName(A_LoopField)
				if (section = "" || !LLARS_ConfigSectionEnabled(configPath, section)
                    || !LLARS_ConfigSectionUsedByScript(configPath, A_ScriptFullPath, section))
					continue

				configType := LLARS_ConfigCapabilitySectionType(configPath, section)
				if (configType = "")
					continue

				if (configType = "hotkey")
				{
					counts.hotkey.required++
					hotkeyValue := LLARS_ConfigReadFile(configPath, section, "hotkey", "ERROR")
					if (hotkeyValue = "ERROR" || Trim(hotkeyValue) = "")
					{
						counts.hotkey.missing++
						LLARS_SetupRecordIssue(result, section, "Hotkeys", "Missing", "Assign a hotkey")
					}
					else if !LLARS_IsValidConfigHotkey(hotkeyValue)
					{
						counts.hotkey.invalid++
						LLARS_SetupRecordIssue(result, section, "Hotkeys", "Invalid", "Invalid hotkey")
					}
					continue
				}

				if (configType = "coordinate")
				{
					counts.coordinate.required++
					x := LLARS_ConfigReadFile(configPath, section, "x", "ERROR")
					y := LLARS_ConfigReadFile(configPath, section, "y", "ERROR")
					xmin := LLARS_ConfigReadFile(configPath, section, "xmin", "ERROR")
					xmax := LLARS_ConfigReadFile(configPath, section, "xmax", "ERROR")
					ymin := LLARS_ConfigReadFile(configPath, section, "ymin", "ERROR")
					ymax := LLARS_ConfigReadFile(configPath, section, "ymax", "ERROR")
					hasPoint := (x != "ERROR" || y != "ERROR")
					hasRectangle := (xmin != "ERROR" || xmax != "ERROR" || ymin != "ERROR" || ymax != "ERROR")

					if (hasPoint)
					{
						if (x = "ERROR" || y = "ERROR" || Trim(x) = "" || Trim(y) = "")
						{
							counts.coordinate.missing++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Missing", "Set both X and Y")
						}
						else if (!LLARS_IsNumericConfigValue(x) || !LLARS_IsNumericConfigValue(y))
						{
							counts.coordinate.invalid++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Invalid", "Invalid X or Y")
						}
					}
					else if (hasRectangle)
					{
						if (xmin = "ERROR" || xmax = "ERROR" || ymin = "ERROR" || ymax = "ERROR" || Trim(xmin) = "" || Trim(xmax) = "" || Trim(ymin) = "" || Trim(ymax) = "")
						{
							counts.coordinate.missing++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Missing", "Pick top-left, then bottom-right")
						}
						else if (!LLARS_IsNumericConfigValue(xmin) || !LLARS_IsNumericConfigValue(xmax) || !LLARS_IsNumericConfigValue(ymin) || !LLARS_IsNumericConfigValue(ymax) || (xmin + 0) > (xmax + 0) || (ymin + 0) > (ymax + 0))
						{
							counts.coordinate.invalid++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Invalid", "Check the selected area corners")
						}
					}
					else
					{
						counts.coordinate.missing++
						LLARS_SetupRecordIssue(result, section, "Coordinates", "Missing", "Choose the point or area")
					}
					continue
				}

				if (configType = "color")
				{
					counts.color.required++
					colorKey := LLARS_GetColorKey(configPath, section)
					colorValue := LLARS_ConfigReadFile(configPath, section, colorKey, "ERROR")
					if (colorValue = "ERROR" || Trim(colorValue) = "")
					{
						counts.color.missing++
						LLARS_SetupRecordIssue(result, section, "Colors", "Missing", "Choose a color")
					}
					else if !RegExMatch(Trim(colorValue), "i)^0x[0-9A-F]{6}$")
					{
						counts.color.invalid++
						LLARS_SetupRecordIssue(result, section, "Colors", "Invalid", "Expected 0xRRGGBB")
					}
					continue
				}

				if (configType = "timer")
				{
					counts.timer.required++
					minValue := LLARS_ConfigReadFile(configPath, section, "min", "ERROR")
					maxValue := LLARS_ConfigReadFile(configPath, section, "max", "ERROR")
					if (minValue = "ERROR" || maxValue = "ERROR" || Trim(minValue) = "" || Trim(maxValue) = "")
					{
						counts.timer.missing++
						LLARS_SetupRecordIssue(result, section, "Timer", "Missing", "Set min and max")
					}
					else if (!LLARS_IsNumericConfigValue(minValue) || !LLARS_IsNumericConfigValue(maxValue) || (minValue + 0) > (maxValue + 0))
					{
						counts.timer.invalid++
						LLARS_SetupRecordIssue(result, section, "Timer", "Invalid", "Invalid time range")
					}
				}
			}
		}
	}

	result.Items["Hotkeys"] := {State: LLARS_SetupCategoryState(caps.Hotkeys, counts.hotkey.required, counts.hotkey.missing, counts.hotkey.invalid), Required: counts.hotkey.required, Missing: counts.hotkey.missing, Invalid: counts.hotkey.invalid}
	result.Items["Coordinates"] := {State: LLARS_SetupCategoryState(caps.Coordinates, counts.coordinate.required, counts.coordinate.missing, counts.coordinate.invalid), Required: counts.coordinate.required, Missing: counts.coordinate.missing, Invalid: counts.coordinate.invalid}
	result.Items["Colors"] := {State: LLARS_SetupCategoryState(caps.Colors, counts.color.required, counts.color.missing, counts.color.invalid), Required: counts.color.required, Missing: counts.color.missing, Invalid: counts.color.invalid}
	result.Items["Timer"] := {State: LLARS_SetupCategoryState(caps.Timer, counts.timer.required, counts.timer.missing, counts.timer.invalid), Required: counts.timer.required, Missing: counts.timer.missing, Invalid: counts.timer.invalid}

	if (LLARS_DISABLE_SCRIPT_CONFIG)
		scriptConfigState := "Not Required"
	else if FileExist(configPath)
		scriptConfigState := "Ready"
	else
		scriptConfigState := "Missing"
	result.Items["Script Config"] := {State: scriptConfigState, Required: caps.RequiresLocalConfig ? 1 : 0, Missing: (scriptConfigState = "Missing") ? 1 : 0, Invalid: 0}

	if (includeInput)
	{
		inputMode := LLARS_AHI_Mode(LLARS_ROOT)
		if (inputMode = "standard")
			inputState := "Ready"
		else if (LLARS_AHI_IsReady("mouse") && LLARS_AHI_IsReady("keyboard"))
			inputState := "Ready"
		else
			inputState := "Invalid"
		result.Items["Input Backend"] := {State: inputState, Required: 1, Missing: 0, Invalid: (inputState = "Invalid") ? 1 : 0}
	}

	for _, itemName in ["Hotkeys", "Coordinates", "Colors", "Timer", "Script Config"]
	{
		item := result.Items[itemName]
		result.RequiredCount += item.Required
		if (item.State = "Missing" || item.State = "Invalid")
			result.IssueCount++
	}
	if (includeInput)
	{
		item := result.Items["Input Backend"]
		if (item.State = "Missing" || item.State = "Invalid")
			result.IssueCount++
	}

	if (result.IssueCount > 0)
	{
		result.Overall := "Setup Required"
		for _, item in result.Items
		{
			if (item.State = "Invalid")
			{
				result.Overall := "Invalid Setup"
				break
			}
		}
	}
	return result
}

; Summarizes required script configuration for the main LLARS status display.
LLARS_UpdateConfigStatus()
{
	global LLARS_CONFIG_READY, LLARS_CONFIG_MISSING_COUNT, LLARS_CONFIG_REQUIRED_COUNT
	global LLARS_SCRIPT_CAPABILITIES, LLARS_SETUP_PREFLIGHT

	LLARS_SETUP_PREFLIGHT := LLARS_BuildSetupPreflight(false)
	LLARS_SCRIPT_CAPABILITIES := LLARS_SETUP_PREFLIGHT.Capabilities
	LLARS_CONFIG_REQUIRED_COUNT := LLARS_SETUP_PREFLIGHT.RequiredCount
	LLARS_CONFIG_MISSING_COUNT := 0

	for _, itemName in ["Hotkeys", "Coordinates", "Colors", "Timer", "Script Config"]
	{
		item := LLARS_SETUP_PREFLIGHT.Items[itemName]
		LLARS_CONFIG_MISSING_COUNT += item.Missing + item.Invalid
	}
	LLARS_CONFIG_READY := (LLARS_CONFIG_MISSING_COUNT = 0)

	LLARS_SetConfigStatusState("ConfigStatusHotkeys", "ConfigStatusHotkeysLabel", LLARS_SETUP_PREFLIGHT.Items["Hotkeys"].State)
	LLARS_SetConfigStatusState("ConfigStatusCoordinates", "ConfigStatusCoordinatesLabel", LLARS_SETUP_PREFLIGHT.Items["Coordinates"].State)
	LLARS_SetConfigStatusState("ConfigStatusColors", "ConfigStatusColorsLabel", LLARS_SETUP_PREFLIGHT.Items["Colors"].State)
	LLARS_SetConfigStatusState("ConfigStatusTimer", "ConfigStatusTimerLabel", LLARS_SETUP_PREFLIGHT.Items["Timer"].State)
	LLARS_SetConfigStatusState("ConfigStatusScriptConfig", "ConfigStatusScriptConfigLabel", LLARS_SETUP_PREFLIGHT.Items["Script Config"].State)
	if (!LLARS_RUNNING && !LLARS_PAUSED)
		LLARS_VisualSetHeaderStatus(LLARS_CONFIG_READY ? "READY" : "SETUP REQUIRED")
	return LLARS_CONFIG_READY
}

; Formats one main-GUI setup status category. Required categories remain
; quick-open links after setup is complete; Missing/Invalid links are red so
; attention state is visible without using hyperlink-blue. Not Required rows
; stay visually neutral and their handlers remain inert.
LLARS_SetConfigStatusState(controlName, labelName, state)
{
    global LLARS_ConfigStatusPaintCache
    GuiControlGet, statusHwnd, 1:Hwnd, %controlName%
    if (!statusHwnd)
        return
    if (!IsObject(LLARS_ConfigStatusPaintCache))
        LLARS_ConfigStatusPaintCache := {}
    prior := LLARS_ConfigStatusPaintCache[controlName]
    if (IsObject(prior) && prior.Hwnd = statusHwnd && prior.State = state)
        return  ; No font, text or transparent control repaint on unchanged preflight.
	if (state = "Invalid" || state = "Missing")
    {
        statusColor := "EF4444"
        labelColor := "253650"
    }
    else if (state = "Ready")
    {
        statusColor := "16836F"
        labelColor := "253650"
    }
    else
    {
        statusColor := "64748B"
        labelColor := "253650"
    }

    Gui, 1:Font, s10 Bold c%labelColor%, Segoe UI
    GuiControl, 1:Font, %labelName%
    Gui, 1:Font, s10 Bold c%statusColor%, Segoe UI
    GuiControl, 1:Font, %controlName%
	GuiControl, 1:, %controlName%, %state%
    LLARS_ConfigStatusPaintCache[controlName] := {Hwnd: statusHwnd, State: state}
}

; Returns true only when the current preflight says the named setup item needs attention.
LLARS_SetupItemNeedsAction(itemName)
{
	global LLARS_SETUP_PREFLIGHT
	if !IsObject(LLARS_SETUP_PREFLIGHT) || !IsObject(LLARS_SETUP_PREFLIGHT.Items) || !LLARS_SETUP_PREFLIGHT.Items.HasKey(itemName)
		LLARS_SETUP_PREFLIGHT := LLARS_BuildSetupPreflight(false)
	item := LLARS_SETUP_PREFLIGHT.Items[itemName]
	return (item.State = "Missing" || item.State = "Invalid")
}

; Returns true for setup categories that belong to the active script. Ready,
; Missing, and Invalid rows are quick-open links; Not Required rows are inert.
LLARS_SetupItemIsAvailable(itemName)
{
	global LLARS_SETUP_PREFLIGHT
	if !IsObject(LLARS_SETUP_PREFLIGHT) || !IsObject(LLARS_SETUP_PREFLIGHT.Items) || !LLARS_SETUP_PREFLIGHT.Items.HasKey(itemName)
		LLARS_SETUP_PREFLIGHT := LLARS_BuildSetupPreflight(false)
	item := LLARS_SETUP_PREFLIGHT.Items[itemName]
	return (item.State != "Not Required")
}

; Shows a compact preflight result. The exact same derived capability/state
; object also powers Selector metadata, main Setup Status, and Setup controls.
LLARS_ShowSetupPreflight(page := 1)
{
    ; AHK v1 GUI vOptions inside a function must name globals/statics. Use
    ; four fixed row identifiers, then resolve the absolute issue via the page.
    global LLARS_SETUP_PREFLIGHT, LLARS_SETUP_PREFLIGHT_PAGE
    global SetupCheckIssue1, SetupCheckIssue2, SetupCheckIssue3, SetupCheckIssue4

    LLARS_SETUP_PREFLIGHT := LLARS_BuildSetupPreflight(true)
    ; Every issue remains reachable without opening the editor manually.
    ; Clamp on every refresh because fixing a field changes the page count.
    issueTotal := LLARS_SETUP_PREFLIGHT.FieldIssues.Length()
    pageCount := Max(1, Ceil(issueTotal / 4))
    LLARS_SETUP_PREFLIGHT_PAGE := Max(1, Min(page, pageCount))
    LLARS_SupportEvent("Setup preflight", LLARS_SETUP_PREFLIGHT.Overall)
    Gui SetupCheck: Destroy
    Gui SetupCheck: +LastFound +OwnDialogs +AlwaysOnTop -ToolWindow +E0x40000 -Caption +HwndLLARSSetupCheckHwnd
    LLARS_VisualPrepare("SetupCheck")
    Gui SetupCheck: Color, FFFFFF, FFFFFF
    LLARS_VisualModalHeader("SetupCheck", 440, "Check Setup")

    ; Use one readable status table. All cells have a uniform white background;
    ; no alternating text-box fills or stretched panel art.
    y := 97
    for _, itemName in ["Hotkeys", "Coordinates", "Colors", "Timer", "Script Config", "Input Backend"]
    {
        item := LLARS_SETUP_PREFLIGHT.Items[itemName]
        state := item.State
        Gui SetupCheck: Font, s10 Bold c24324A, Segoe UI
        Gui SetupCheck: Add, Text, % "x25 y" . y . " w156 h22 +0x200 BackgroundTrans", %itemName%
        if (state = "Ready")
            severityColor := "128C79"
        else if (state = "Missing" || state = "Invalid")
            severityColor := "EF4444"
        else
            severityColor := "60768F"
        Gui SetupCheck: Font, s10 Bold c%severityColor%, Segoe UI
        Gui SetupCheck: Add, Text, % "x181 y" . y . " w146 h22 Center +0x200 BackgroundTrans", %state%
        if (state = "Missing" || state = "Invalid")
        {
            if (itemName = "Hotkeys")
                Gui SetupCheck: Add, Button, % "x344 y" . (y-3) . " w73 h28 gSetupCheckHotkeys", Open
            else if (itemName = "Coordinates")
                Gui SetupCheck: Add, Button, % "x344 y" . (y-3) . " w73 h28 gSetupCheckCoordinates", Open
            else if (itemName = "Colors")
                Gui SetupCheck: Add, Button, % "x344 y" . (y-3) . " w73 h28 gSetupCheckColors", Open
            else if (itemName = "Timer")
                Gui SetupCheck: Add, Button, % "x344 y" . (y-3) . " w73 h28 gSetupCheckTimer", Open
            else if (itemName = "Input Backend")
                Gui SetupCheck: Add, Button, % "x344 y" . (y-3) . " w73 h28 gSetupCheckInput", Open
        }
        y += 36
        if (itemName != "Input Backend")
            LLARS_VisualDivider("SetupCheck", 25, y-6, 390)
    }
    LLARS_VisualDivider("SetupCheck", 25, y+1, 390)
    Gui SetupCheck: Font, s10 Bold c24324A, Segoe UI
    Gui SetupCheck: Add, Text, % "x25 y" . (y+16) . " w155 h25 +0x200 BackgroundTrans", Overall
    overall := LLARS_SETUP_PREFLIGHT.Overall
    severityColor := overall = "Ready" ? "128C79" : "EF4444"
    Gui SetupCheck: Font, s10 Bold c%severityColor%, Segoe UI
    Gui SetupCheck: Add, Text, % "x181 y" . (y+16) . " w146 h25 Center +0x200 BackgroundTrans", %overall%
    ; Show the actual fields that need attention; do not require users to
    ; open every editor just to discover which section is missing.
    closeY := y + 68
    if (LLARS_SETUP_PREFLIGHT.FieldIssues.Length())
    {
        firstIssue := (LLARS_SETUP_PREFLIGHT_PAGE - 1) * 4 + 1
        showIssues := Min(4, issueTotal - firstIssue + 1)
        Gui SetupCheck: Font, s11 Bold c24324A, Segoe UI
        Gui SetupCheck: Add, Text, % "x25 y" . (y+54) . " w390 h26 BackgroundTrans", % "Needs attention (" . issueTotal . " fields)"
        ; Keep the section name and actionable category visible. The longer
        ; reason remains in FieldIssues for diagnostics and editor routing.
        ; Larger text and a 30px row pitch prevent the Edit buttons touching.
        rowTop := y + 86
        rowStep := 30
        Loop, %showIssues%
        {
            issueIndex := firstIssue + A_Index - 1
            issue := LLARS_SETUP_PREFLIGHT.FieldIssues[issueIndex]
            summary := issue.State . " " . issue.Category
            sectionName := issue.Section
            ; Shorten only a genuinely long section name; never hide the
            ; status/category (e.g. Missing Coordinates) behind an ellipsis.
            maxNameLength := Max(12, 49 - StrLen(summary) - 3)
            if (StrLen(sectionName) > maxNameLength)
                sectionName := SubStr(sectionName, 1, maxNameLength-3) . "..."
            detail := "[" . sectionName . "] " . summary
            rowY := rowTop + (A_Index-1)*rowStep
            Gui SetupCheck: Font, s10 Norm cB33C3C, Segoe UI
            Gui SetupCheck: Add, Text, % "x25 y" . rowY . " w334 h26 +0x200 BackgroundTrans", %detail%
            Gui SetupCheck: Font, s10 Bold c24324A, Segoe UI
            ; Fixed global vOptions are required by AutoHotkey v1 GUI controls.
            ; Resolve this row to the displayed absolute issue in the g-label.
            Gui SetupCheck: Add, Button, % "x366 y" . (rowY-1) . " w52 h26 gSetupCheckEditIssue vSetupCheckIssue" . A_Index, Edit
        }
        if (pageCount > 1)
        {
            pagerY := rowTop + 4*rowStep + 5
            Gui SetupCheck: Font, s10 Bold c24324A, Segoe UI
            if (LLARS_SETUP_PREFLIGHT_PAGE > 1)
                Gui SetupCheck: Add, Button, % "x25 y" . pagerY . " w100 h26 gSetupCheckPreviousPage", Previous
            Gui SetupCheck: Add, Text, % "x148 y" . pagerY . " w144 h26 Center +0x200 BackgroundTrans", % "Page " . LLARS_SETUP_PREFLIGHT_PAGE . " of " . pageCount
            if (LLARS_SETUP_PREFLIGHT_PAGE < pageCount)
                Gui SetupCheck: Add, Button, % "x315 y" . pagerY . " w100 h26 gSetupCheckNextPage", Next
        }
        ; Preserve a stable dialog height across all pages, including the last.
        closeY := (pageCount > 1) ? (pagerY + 37) : (rowTop + showIssues*rowStep + 22)
    }
    Gui SetupCheck: Font, s10 Bold c24324A, Segoe UI
    Gui SetupCheck: Add, Button, % "x128 y" . closeY . " w184 h34 gCloseSetupCheck", Close Check Setup
    height := closeY + 47
    Gui SetupCheck: Show, Center w440 h%height%, Check Setup
    LLARS_VisualFinish("SetupCheck")
    return LLARS_SETUP_PREFLIGHT
}

; Locks normal LLARS controls while a configuration/editor flow is active.
DisableHotkey()
{
	global LLARS_CONTROLS_LOCKED

	LLARS_CONTROLS_LOCKED := true
	Control, Disable,, Button1, LLARS ahk_class AutoHotkeyGUI
	Control, Disable,, Button2, LLARS ahk_class AutoHotkeyGUI
	Control, Disable,, Button3, LLARS ahk_class AutoHotkeyGUI
	SetLLARSHOTKEYS("Off")
	LLARS_EnableDeveloperHotkey()
}

; Re-enables the normal LLARS controls and hotkeys after an editor closes.
EnableHotkey()
{
	global LLARS_CONTROLS_LOCKED

	LLARS_CONTROLS_LOCKED := false
	Control, Enable,, Button1, LLARS ahk_class AutoHotkeyGUI
	Control, Enable,, Button2, LLARS ahk_class AutoHotkeyGUI
	Control, Enable,, Button3, LLARS ahk_class AutoHotkeyGUI
	SetLLARSHOTKEYS("On")
	LLARS_EnableDeveloperHotkey()
}

; Disables only the Start control while the timed script is running.
DisableButton()
{
	Control, Disable,, Button1, LLARS ahk_class AutoHotkeyGUI
	SetLLARSHOTKEYS("Off", true)
	LLARS_EnableDeveloperHotkey()
}

; Re-enables the Start control after the timed run is finished.
EnableButton()
{
	Control, Enable,, Button1, LLARS ahk_class AutoHotkeyGUI
	SetLLARSHOTKEYS("On", true)
	LLARS_EnableDeveloperHotkey()
}

; Walks upward from the script folder until the LLARS project root is found.
LLARS_FindRoot()
{
	CurrentDir := A_ScriptDir
	Loop
	{
		if (FileExist(CurrentDir "\Core\LLARS.ahk"))
			return CurrentDir

		SplitPath, CurrentDir, , ParentDir
		if (ParentDir = "" || ParentDir = CurrentDir)
			break
		CurrentDir := ParentDir
	}

	return ""
}

; Performs shared startup: locates LLARS, loads settings, checks files,
; prepares hotkeys and creates the main GUI.
LLARS_Initialize()
{
	global LLARS_ROOT, LLARS_SCRIPT_DIR, LLARS_CONFIG_FILE
	global LLARS_TARGET_EXE
	global LLARS_RUNNING, LLARS_PAUSED, LLARS_lhk1, LLARS_lhk2, LLARS_lhk3, LLARS_lhk4, LLARS_lhk5, LLARS_CONTROLS_LOCKED, LLARS_CHECKPOS_DISABLED
	global LLARS_DeveloperActions, LLARS_DeveloperActionSerial, LLARS_DeveloperAuditActions, LLARS_DeveloperLastHotkey, LLARS_RunStartTick, LLARS_RUN_TYPE
	global LLARS_DeveloperLastSleepValue, LLARS_DeveloperLastSleepName
	global LLARS_DeveloperKeyboardHook, LLARS_DeveloperKeyboardCallback, LLARS_DeveloperMessageHwnd
	global LLARS_DeveloperHotkeyMap, LLARS_DeveloperKeyStates, LLARS_DeveloperControlKeyStates
	global LLARS_RunRuneScapeHwnd
	global LLARS_DeveloperLightweight, LLARS_DeveloperLastInputEngine, LLARS_DeveloperLastLightweightDebug
	global LLARS_DiagnosticWarnings, LLARS_DiagnosticErrors, LLARS_DiagnosticRecoveries, LLARS_LastDiagnostic
	global LLARS_SupportEvents, LLARS_SupportEventMax, LLARS_SupportEventSerial
global LLARS_DetectionName, LLARS_DetectionState, LLARS_DetectionConfidence, LLARS_DetectionThreshold, LLARS_DetectionDetail, LLARS_DetectionTick, LLARS_DetectionSignature
	global LLARS_AHI_GateStartTick, LLARS_AHI_GateReady, LLARS_AHI_GateElapsed
	global LLARS_AHI_InitStartTick, LLARS_AHI_InitElapsed, LLARS_AHI_FullyReady
	global EstimationRunCount
    global LLARS_StartupContinuation
	global coordcount, frcount, LastClickTime, clickspot, scriptname, LLARS_GUIScriptName

	CoordMode, Pixel, Client
	CoordMode, Mouse, Client
	LLARS_SCRIPT_DIR := A_ScriptDir
	LLARS_ROOT := LLARS_FindRoot()
	LLARS_VisualEnsureIcon(LLARS_ROOT)
	LLARS_CONFIG_FILE := LLARS_ROOT "\LLARS Config.ini"
	if (LLARS_ROOT = "")
	{
		MsgBox, 262192, LLARS Error, Unable to locate the LLARS Core folder.`n`nThe script must be located somewhere inside the LLARS Scripts folder.
		return false
	}

	SetWorkingDir, %LLARS_SCRIPT_DIR%
	CloseOtherLLARS()
	if (!LLARS_CheckStartupFiles())
		return false
	if (!LLARS_CheckConfigCompatibility(LLARS_ROOT))
		return false
	; The shared target setting is loaded only after its root config path exists.
	if !LLARS_TargetingLoad()
		MsgBox, 262192, LLARS Window Targeting, Invalid shared targeting settings. RuneScape mode is active; correct them through Setup.

	; Build validated startup snapshots. Writes through the shared config API invalidate
	; the cache so Setup changes are deliberately reloaded instead of going stale.
	LLARS_ConfigSnapshotReload(LLARS_CONFIG_FILE)
	scriptConfigPath := LLARS_SCRIPT_DIR . "\Config.ini"
	if FileExist(scriptConfigPath)
		LLARS_ConfigSnapshotReload(scriptConfigPath)

	; Complete the bounded GitHub release check, then keep its indicator visible
    ; during setup instead of leaving a silent gap before the main GUI appears.
	; Scripts launched by the selector inherit its completed-check marker and skip it.
    LLARS_StartupContinuation := true
	LLARS_CheckForUpdates()
    LLARS_StartupStage("Checking input setup...", "Checking keyboard and mouse input readiness.")

	; Supports both normal Launcher launches and scripts opened directly.
	; AHI is the recommended input backend; Standard AutoHotkey remains the
	; fallback when AHI is declined or unavailable.
	LLARS_AHI_GateStartTick := LLARS_NowMS()
	LLARS_AHI_GateReady := LLARS_AHI_StartupGate(LLARS_ROOT, true)
	LLARS_AHI_GateElapsed := LLARS_NowMS() - LLARS_AHI_GateStartTick
    LLARS_StartupStage("Preparing script controls...", "Loading hotkeys, settings, and runtime controls.")
	LLARS_lhk1 := ""
	LLARS_lhk2 := ""
	LLARS_lhk3 := ""
	LLARS_lhk4 := ""
	LLARS_lhk5 := ""
	LLARS_CONTROLS_LOCKED := false
	LLARS_RUNNING := false
	LLARS_PAUSED := false
	LLARS_RunRuneScapeHwnd := 0
	LLARS_CHECKPOS_DISABLED := false
	LLARS_DeveloperActions := ""
	LLARS_DeveloperActionSerial := 0
	LLARS_DeveloperAuditActions := []
	LLARS_DeveloperLastHotkey := "None"
	LLARS_DeveloperLastSleepValue := ""
	LLARS_DeveloperLastSleepName := ""
	LLARS_DeveloperKeyboardHook := 0
	LLARS_DeveloperKeyboardCallback := 0
	LLARS_DeveloperMessageHwnd := A_ScriptHwnd
	LLARS_DeveloperHotkeyMap := {}
	LLARS_DeveloperKeyStates := {}
	LLARS_DeveloperControlKeyStates := {}
	LLARS_DeveloperLightweight := false
	LLARS_DeveloperLastInputEngine := ""
	LLARS_DeveloperLastLightweightDebug := ""
	LLARS_DiagnosticWarnings := 0
	LLARS_DiagnosticErrors := 0
	LLARS_DiagnosticRecoveries := 0
	LLARS_LastDiagnostic := "None"
	LLARS_SupportEvents := []
	LLARS_SupportEventMax := 150
	LLARS_SupportEventSerial := 0
	LLARS_DetectionName := "None"
	LLARS_DetectionState := "Idle"
	LLARS_DetectionConfidence := ""
	LLARS_DetectionThreshold := ""
	LLARS_DetectionDetail := ""
	LLARS_DetectionTick := 0
	LLARS_DetectionSignature := ""
	LLARS_RunStartTick := 0
	LLARS_RUN_TYPE := "Not Started"

	if !SetLLARSHOTKEYS("On")
	{
		MsgBox, 262160, LLARS Exit Hotkey Error, The configured Exit hotkey is invalid.`n`nLLARS will close instead of running without a working Exit key.
		ExitApp
	}
	LLARS_DeveloperInitializeKeyboardHook()
	LLARS_EnableDeveloperHotkey()
	SetTimer, LLARS_AlwaysOnHotkeyWatchdog, 250
	DetectHiddenWindows, On

	coordcount = 0
	frcount = 0
	LastClickTime := 0
	clickspot := 1
	; Start the config monitor after the first main-window paint and input bootstrap.
	scriptname := regexreplace(A_scriptname,"\..*","")
	LLARS_GUIScriptName := RegExReplace(scriptname, "i)\s+Script Template$")
	if (LLARS_GUIScriptName = "")
		LLARS_GUIScriptName := scriptname
	EstimationRunCount := 1000
    LLARS_StartupStage("Opening script window...", "Creating the main LLARS control window.")
	LLARS_CreateMainGUI()
    ; The primary GUI is visible now. Leave its existing backend initialization
    ; and readiness gate unchanged; do not add an artificial startup delay.
    LLARS_HideUpdateCheckSplash()

	; The LLARS window is visible before CLR/AHI device initialization begins.
	; LLARS_Initialize() still does not return until AHI is ready (or has safely
	; fallen back), so automation cannot start against an uninitialized backend.
	LLARS_AHI_InitStartTick := LLARS_NowMS()
	LLARS_AHI_Initialize(LLARS_ROOT)
	LLARS_AHI_InitElapsed := LLARS_NowMS() - LLARS_AHI_InitStartTick
	LLARS_AHI_FullyReady := (LLARS_AHI_IsReady("mouse") && LLARS_AHI_IsReady("keyboard"))
	; StartupGate already owns first-run/install/restart messaging. Only show an
	; additional runtime warning when the gate was healthy but AHI initialization
	; still failed or only one physical input route was available.
	if (LLARS_AHI_GateReady && !LLARS_AHI_FullyReady && !LLARS_AHI_PendingRestart(LLARS_ROOT))
		LLARS_AHI_ShowRuntimeProblem(LLARS_ROOT)
	LLARS_AHI_LogDeveloperStatus(LLARS_ROOT)
	LLARS_DeveloperAction("AHI Startup || Gate=" . LLARS_AHI_GateElapsed . " ms || Initialize=" . LLARS_AHI_InitElapsed . " ms")
	LLARS_SupportEvent("Script initialized", LLARS_DisplayScriptName())
	LLARS_SupportEvent("Configuration loaded")
	LLARS_SupportEvent("Input backend ready", LLARS_AHI_Mode(LLARS_ROOT))

	OnMessage(0x0047, "WM_WINDOWPOSCHANGED")
	OnMessage(0x8001, "LLARS_DeveloperKeyboardMessage")
	OnMessage(0x0201, "WM_LBUTTONDOWN")
	OnMessage(0x0232, "WM_EXITSIZEMOVE")
	LLARS_DeveloperRefreshHotkeyMap(true)
	SetTimer, CheckLLARSConfig, 1000
	return true
}

; Returns the compact GUI name without a trailing "Script Template" suffix.
LLARS_DisplayScriptName()
{
	global LLARS_GUIScriptName, scriptname

	if (LLARS_GUIScriptName != "")
		return LLARS_GUIScriptName
	return scriptname
}

; Installs the low-level keyboard hook used by Developer timing.
LLARS_DeveloperInitializeKeyboardHook()
{
	global LLARS_DeveloperKeyboardHook, LLARS_DeveloperKeyboardCallback

	if (LLARS_DeveloperKeyboardHook)
		return true

	LLARS_DeveloperKeyboardCallback := RegisterCallback("LLARS_DeveloperKeyboardProc", "Fast")
	if (!LLARS_DeveloperKeyboardCallback)
		return false

	LLARS_DeveloperKeyboardHook := DllCall("SetWindowsHookEx"
		, "Int", 13
		, "Ptr", LLARS_DeveloperKeyboardCallback
		, "Ptr", DllCall("GetModuleHandle", "Ptr", 0, "Ptr")
		, "UInt", 0
		, "Ptr")
	return (LLARS_DeveloperKeyboardHook != 0)
}

LLARS_DeveloperKeyboardProc(nCode, wParam, lParam)
{
	global LLARS_DeveloperMessageHwnd

	if (nCode >= 0 && lParam)
	{
		vkCode := NumGet(lParam + 0, 0, "UInt")
		flags := NumGet(lParam + 0, 8, "UInt")
		extraInfo := NumGet(lParam + 0, 16, "UPtr")

		; Developer timing remains diagnostic only.
		if (LLARS_DeveloperMessageHwnd && (flags & 0x10))
		{
			if (extraInfo = 0xFFC3D44F || extraInfo = 0xFFC3D44E || extraInfo = 0xFFC3D44D)
			{
				if (wParam = 0x0100 || wParam = 0x0101 || wParam = 0x0104 || wParam = 0x0105)
				{
					keyUp := (wParam = 0x0101 || wParam = 0x0105) ? 1 : 0
					eventTick := NumGet(lParam + 0, 12, "UInt")
					messageKey := vkCode + (keyUp ? 0x10000 : 0)
					DllCall("PostMessage"
						, "Ptr", LLARS_DeveloperMessageHwnd
						, "UInt", 0x8001
						, "Ptr", messageKey
						, "Ptr", eventTick)
				}
			}
		}
	}

	return DllCall("CallNextHookEx"
		, "Ptr", 0
		, "Int", nCode
		, "Ptr", wParam
		, "Ptr", lParam
		, "Ptr")
}

; Moves keyboard diagnostics out of the low-level hook callback and back onto
; the normal LLARS thread before any config lookup or Developer Mode updates.
LLARS_DeveloperKeyboardMessage(wParam, lParam, msg, hwnd)
{
	vkCode := Mod(wParam + 0, 0x10000)
	keyUp := ((wParam + 0) >= 0x10000) ? true : false
	eventTick := lParam + 0
	if (eventTick < 0)
		eventTick += 4294967296
	LLARS_DeveloperScriptKey(vkCode, keyUp, eventTick)
	return 0
}

; Refreshes the script hotkey lookup used by Developer diagnostics.
LLARS_DeveloperRefreshHotkeyMap(force := false)
{
	global LLARS_SCRIPT_DIR, LLARS_DeveloperHotkeyMap
	static lastRefreshTick := 0

	if (!force && lastRefreshTick && (LLARS_NowMS() - lastRefreshTick) < 1000)
		return

	lastRefreshTick := LLARS_NowMS()
	LLARS_DeveloperHotkeyMap := {}
	ConfigPath := LLARS_SCRIPT_DIR . "\Config.ini"
	if !FileExist(ConfigPath)
		return

	sections := LLARS_ConfigSectionList(ConfigPath)
	if (sections = "ERROR")
		return

	Loop, Parse, sections, `n, `r
	{
		section := Trim(A_LoopField)
		if (section = "")
			continue

		if !LLARS_ConfigSectionEnabled(ConfigPath, section)
			continue

		sectionData := LLARS_ConfigReadSection(ConfigPath, section)
		if (sectionData = "ERROR")
			continue

		Loop, Parse, sectionData, `n, `r
		{
			configLine := Trim(A_LoopField)
			separatorPos := InStr(configLine, "=")
			if (!separatorPos)
				continue

			keyName := Trim(SubStr(configLine, 1, separatorPos - 1))
			configuredHotkey := Trim(SubStr(configLine, separatorPos + 1))
			keyNameLower := keyName
			StringLower, keyNameLower, keyNameLower
			if (!InStr(keyNameLower, "hotkey") || configuredHotkey = "" || configuredHotkey = "ERROR")
				continue

			compareKey := RegExReplace(configuredHotkey, "^[\$\*\~<>\^!+#]+")
			if (compareKey = "")
				continue

			configuredVK := GetKeyVK(compareKey)
			if (!configuredVK)
				continue

			displaySection := section
			if (keyNameLower != "hotkey")
				displaySection .= " / " . keyName

			if !LLARS_DeveloperHotkeyMap.HasKey(configuredVK)
				LLARS_DeveloperHotkeyMap[configuredVK] := {Section: displaySection, Hotkey: configuredHotkey}
		}
	}
}

; Records script-generated key transitions and suppresses duplicate key-downs.
LLARS_DeveloperScriptKey(vkCode, keyUp := false, eventTick := "")
{
	global LLARS_RUNNING, LLARS_DeveloperHotkeyMap, LLARS_DeveloperKeyStates, LLARS_DeveloperKeyboardHook

	; Hook timestamps measure actual down/up transitions; direct calls are fallback only.
	if (eventTick = "")
	{
		if (LLARS_DeveloperKeyboardHook)
			return
		eventTick := LLARS_NowMS()
	}

	keyName := GetKeyName("vk" . Format("{:02X}", vkCode))
	if (keyName = "")
		keyName := "VK" . Format("{:02X}", vkCode)

	; Keep modifier transitions too.

	if (keyUp)
	{
		if !LLARS_DeveloperKeyStates.HasKey(vkCode)
			return

		keyInfo := LLARS_DeveloperKeyStates[vkCode]
		LLARS_DeveloperKeyStates.Delete(vkCode)
		keyHoldElapsed := eventTick - keyInfo.DownTick
		if (keyHoldElapsed < 0)
			keyHoldElapsed += 4294967296

		if (keyInfo.Type = "Hotkey")
		{
			LLARS_DeveloperAction("KeyPress || Hotkey " . keyInfo.Section . " || " . keyInfo.Hotkey . " || Hold=" . keyHoldElapsed . " ms")
			LLARS_DeveloperAction("Hotkey || Released || " . keyInfo.Section . " || " . keyInfo.Hotkey)
		}
		else
		{
			LLARS_DeveloperAction("KeyPress || Key " . keyInfo.KeyName . " || Hold=" . keyHoldElapsed . " ms")
			LLARS_DeveloperAction("Key || Released || " . keyInfo.KeyName)
		}
		return
	}

	if (!LLARS_RUNNING || !LLARS_IsRuneScapeActive())
		return
	if LLARS_DeveloperKeyStates.HasKey(vkCode)
		return

	LLARS_DeveloperRefreshHotkeyMap()
	if (LLARS_DeveloperHotkeyMap.HasKey(vkCode))
	{
		hotkeyInfo := LLARS_DeveloperHotkeyMap[vkCode]
		LLARS_DeveloperKeyStates[vkCode] := {Type: "Hotkey", Section: hotkeyInfo.Section, Hotkey: hotkeyInfo.Hotkey, DownTick: eventTick}
		LLARS_DeveloperAction("Hotkey || Pressed || " . hotkeyInfo.Section . " || " . hotkeyInfo.Hotkey)
	}
	else
	{
		LLARS_DeveloperKeyStates[vkCode] := {Type: "Key", KeyName: keyName, DownTick: eventTick}
		LLARS_DeveloperAction("Key || Pressed || " . keyName)
	}
}

; Compatibility entry point for existing callers.
LLARS_DeveloperKeyPressed(vkCode)
{
	LLARS_DeveloperScriptKey(vkCode, false)
}

LLARS_DeveloperAction(action, lightweight := true)
{
	global LLARS_DeveloperActions, LLARS_DeveloperActionSerial

	; Keep timestamping and insertion atomic so simultaneous GUI/hotkey/timer
	; events cannot be appended out of chronological order. Preserve an outer
	; Critical section if the caller already owns one.
	developerWasCritical := A_IsCritical
	Critical, On

	; Normalize legacy spaced separators in Developer Console actions.
	action := StrReplace(action, " | ", " || ")
	LLARS_DeveloperCaptureAuditAction(action)

	; Keep raw MouseMove audit-only while leaving useful input timing visible.
	if RegExMatch(action, "i)^(?:Status|MouseMove) \|\|")
	{
		if (!developerWasCritical)
			Critical, Off
		return
	}

	; Preserve intentional multi-line diagnostics and indent continuation lines
	; so wrapped blocks remain visually grouped under the first timestamp.
	action := StrReplace(action, "`r`n", "`n")
	action := StrReplace(action, "`r", "`n")
	if InStr(action, "`n")
		action := StrReplace(action, "`n", "`n              ")

	FormatTime, developerActionTime,, HH:mm:ss
	developerActionTime .= "." . Format("{:03}", A_MSec)
	developerActionLine := developerActionTime . "  " . action
	if (LLARS_DeveloperActions = "")
		LLARS_DeveloperActions := developerActionLine
	else
		LLARS_DeveloperActions .= "`n" . developerActionLine

	developerActionCount := 0
	Loop, Parse, LLARS_DeveloperActions, `n, `r
		developerActionCount++

	while (developerActionCount > 500)
	{
		developerActionBreak := InStr(LLARS_DeveloperActions, "`n")
		if (!developerActionBreak)
			break
		LLARS_DeveloperActions := SubStr(LLARS_DeveloperActions, developerActionBreak + 1)
		developerActionCount--
	}

	; Every visible action advances a monotonic serial. Developer Mode renders
	; one stable serial+text snapshot and only marks it current after verifying
	; that the visible console accepted the complete snapshot.
	LLARS_DeveloperActionSerial++
	if (!developerWasCritical)
		Critical, Off

	; Event producers only update the authoritative action buffer. Developer
	; Mode renders stable snapshots from that buffer; producers never write to
	; the visible console directly.
}

; Support/diagnostic ownership lives in LLARS_Support.ahk.

LLARS_DeveloperActionSnapshot()
{
	global LLARS_DeveloperActions, LLARS_DeveloperActionSerial

	; Avoid changing AHK thread Critical state just to take the snapshot. If an
	; action lands between reads, retry until the serial is stable around the
	; copied text. AHK executes event producers serially, so this converges fast.
	Loop, 4
	{
		serialBefore := LLARS_DeveloperActionSerial + 0
		textSnapshot := LLARS_DeveloperActions
		serialAfter := LLARS_DeveloperActionSerial + 0
		if (serialBefore = serialAfter)
			return {Serial:serialAfter, Text:textSnapshot}
	}

	return {Serial:(LLARS_DeveloperActionSerial + 0), Text:LLARS_DeveloperActions}
}


LLARS_DeveloperConfigureActionControl(hwnd)
{
	if (!hwnd)
		return false

	; Standard multiline Edit controls default to a comparatively small text
	; limit. LLARS keeps at most 500 action lines, so 1 MiB is ample headroom.
	; EM_SETLIMITTEXT = 0x00C5.
	DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00C5, "Ptr", 1048576, "Ptr", 0)
	return true
}

LLARS_DeveloperReadActionControl(hwnd)
{
	if (!hwnd)
		return ""

	textLength := DllCall("GetWindowTextLengthW", "Ptr", hwnd, "Int")
	if (textLength <= 0)
		return ""

	VarSetCapacity(textBuffer, (textLength + 1) * 2, 0)
	DllCall("GetWindowTextW", "Ptr", hwnd, "Ptr", &textBuffer, "Int", textLength + 1)
	return StrGet(&textBuffer, textLength, "UTF-16")
}

LLARS_DeveloperNormalizeActionText(text)
{
	text := StrReplace(text, "`r`n", "`n")
	return StrReplace(text, "`r", "`n")
}

LLARS_DeveloperActionRenderMatches(hwnd, expected)
{
	actual := LLARS_DeveloperReadActionControl(hwnd)
	return (LLARS_DeveloperNormalizeActionText(actual) = LLARS_DeveloperNormalizeActionText(expected))
}

LLARS_DeveloperRenderActions(hwnd, actions)
{
	static rendering := false

	if (!hwnd || rendering)
		return false
	if (actions = "")
		actions := "No framework actions recorded yet."

	; Content and ordering are more important than per-line styling. A normal
	; read-only multiline Edit control receives the entire authoritative snapshot
	; in one SetWindowText call, eliminating RichEdit selection/formatting races.
	rendering := true
	Critical, On
	LLARS_DeveloperConfigureActionControl(hwnd)
	plainText := StrReplace(LLARS_DeveloperNormalizeActionText(actions), "`n", "`r`n")
	DllCall("SetWindowTextW", "Ptr", hwnd, "WStr", plainText)

	renderVerified := LLARS_DeveloperActionRenderMatches(hwnd, actions)
	if (renderVerified)
	{
		; Keep the newest action visible after each successful full snapshot.
		; For a standard Edit control, -1/-1 does not reliably place the caret
		; at the end. Use the actual text length, then force the vertical
		; scrollbar to the bottom so live updates stay on the newest entry.
		renderedLength := DllCall("GetWindowTextLengthW", "Ptr", hwnd, "Int")
		DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00B1, "Ptr", renderedLength, "Ptr", renderedLength) ; EM_SETSEL
		DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00B7, "Ptr", 0, "Ptr", 0) ; EM_SCROLLCARET
		DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x0115, "Ptr", 7, "Ptr", 0) ; WM_VSCROLL / SB_BOTTOM
	}

	rendering := false
	Critical, Off
	return renderVerified
}


; Stores the concise event history consumed by Developer Timing Audit.
LLARS_DeveloperCaptureAuditAction(action)
{
	global LLARS_DeveloperAuditActions

	if !LLARS_DeveloperAuditActionWanted(action)
		return

	if !IsObject(LLARS_DeveloperAuditActions)
		LLARS_DeveloperAuditActions := []

	LLARS_DeveloperAuditActions.Push(action)
	while (LLARS_DeveloperAuditActions.Length() > 500)
		LLARS_DeveloperAuditActions.RemoveAt(1)
}

; Keeps only the timing/input events shown by Developer Timing Audit.
LLARS_DeveloperAuditActionWanted(action)
{
	if RegExMatch(action, "i)^(Runtime Estimate|KeyPress|Key Press|Key Hold|Keyboard Timing|Mouse Timing|MouseMove|Move|Left Click|Right Click|Middle Click|XButton[12] Click|NaturalClick(?: Timing| Movement)?) \|\|")
		return true

	if RegExMatch(action, "i)^(Color Search|Color Click|Divination Color Audit) \|\|")
		return true

	if RegExMatch(action, "i)^[^|]+ \|\| \d+(?:\.\d+)?-\d+(?:\.\d+)? ms \|\| \d+(?:\.\d+)? ms$")
		return true

	if RegExMatch(action, "i)^[^|]*(?:Sleep|Wait|Timer)[^|]* \|\| \d+(?:\.\d+)? ms$")
		return true

	return false
}

; Records LLARS GUI lifecycle events only.
LLARS_DeveloperUIAction(windowName, action := "Opened")
{
	static guiStates := {}

	windowName := Trim(windowName)
	action := Trim(action)
	if (windowName = "")
		return
	if (action = "")
		action := "Opened"

	; Keep GUI lifecycle entries symmetrical without duplicating them when a dashboard is rebuilt or a close path is reached more than once.
	if (action = "Opened")
	{
		if (guiStates.HasKey(windowName) && guiStates[windowName])
			return
		guiStates[windowName] := true
	}
	else if (action = "Closed")
	{
		if (!guiStates.HasKey(windowName) || !guiStates[windowName])
			return
		guiStates[windowName] := false
	}

	LLARS_DeveloperAction("GUI || " . action . " || " . windowName)
}

; Records a shared LLARS hotkey when the current label was entered by a hotkey.
LLARS_DeveloperHotkey(action)
{
	global LLARS_DeveloperLastHotkey, LLARS_DeveloperControlKeyStates

	if (A_ThisHotkey = "")
		return

	developerHotkey := A_ThisHotkey
	StringReplace, developerHotkey, developerHotkey, $, , All
	; LLARS control hotkeys are user input, but they are framework commands.
	controlKey := RegExReplace(developerHotkey, "^[\$\*\~<>\^!+#]+")
	controlKey := RegExReplace(controlKey, "i)\s+up$")
	controlKey := Trim(controlKey)
	if (controlKey = "" || !GetKeyState(controlKey, "P"))
		return

	LLARS_DeveloperLastHotkey := developerHotkey . " - " . action
	LLARS_DeveloperAction("Control Hotkey || Pressed || " . action . " || " . developerHotkey)

	stateKey := action . "|" . developerHotkey
	LLARS_DeveloperControlKeyStates[stateKey] := {Action: action, Hotkey: developerHotkey, KeyName: controlKey}
	SetTimer, LLARS_DeveloperControlHotkeyReleaseTimer, 25
}

; Polls only LLARS control hotkeys that were explicitly recorded above so their
; release events can be paired without monitoring arbitrary physical input.
LLARS_DeveloperCheckControlHotkeyReleases()
{
	global LLARS_DeveloperControlKeyStates

	if !IsObject(LLARS_DeveloperControlKeyStates)
	{
		SetTimer, LLARS_DeveloperControlHotkeyReleaseTimer, Off
		return
	}

	releasedKeys := []
	for stateKey, keyInfo in LLARS_DeveloperControlKeyStates
	{
		if !GetKeyState(keyInfo.KeyName, "P")
		{
			LLARS_DeveloperAction("Control Hotkey || Released || " . keyInfo.Action . " || " . keyInfo.Hotkey)
			releasedKeys.Push(stateKey)
		}
	}

	for _, stateKey in releasedKeys
		LLARS_DeveloperControlKeyStates.Delete(stateKey)

	if (LLARS_DeveloperControlKeyStates.Count() = 0)
		SetTimer, LLARS_DeveloperControlHotkeyReleaseTimer, Off
}

; Returns the live cursor position in RuneScape client coordinates and the
; RGB pixel color directly under the cursor without changing LLARS CoordMode.
LLARS_DeveloperMousePixel(ByRef mouseX, ByRef mouseY, ByRef pixelColor, ByRef inspectorStatus)
{
	mouseX := "--"
	mouseY := "--"
	pixelColor := "--"
	inspectorStatus := "INACTIVE"

	; Never inspect another application.
	developerRuneScapeHWND := WinExist("A")
	if !LLARS_IsRuneScapeWindow(developerRuneScapeHWND)
	{
		if LLARS_FindRuneScapeWindow()
			inspectorStatus := "INACTIVE"
		else
			inspectorStatus := "NOT FOUND"
		return false
	}

	inspectorStatus := "ACTIVE"
	VarSetCapacity(developerPoint, 8, 0)
	if !DllCall("GetCursorPos", "Ptr", &developerPoint)
		return false

	developerScreenX := NumGet(developerPoint, 0, "Int")
	developerScreenY := NumGet(developerPoint, 4, "Int")

	developerDC := DllCall("GetDC", "Ptr", 0, "Ptr")
	if (developerDC)
	{
		developerColor := DllCall("GetPixel", "Ptr", developerDC, "Int", developerScreenX, "Int", developerScreenY, "UInt")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", developerDC)
		if (developerColor != 0xFFFFFFFF)
		{
			developerRed := developerColor & 0xFF
			developerGreen := (developerColor >> 8) & 0xFF
			developerBlue := (developerColor >> 16) & 0xFF
			pixelColor := Format("0x{:02X}{:02X}{:02X}", developerRed, developerGreen, developerBlue)
		}
	}

	NumPut(developerScreenX, developerPoint, 0, "Int")
	NumPut(developerScreenY, developerPoint, 4, "Int")
	if DllCall("ScreenToClient", "Ptr", developerRuneScapeHWND, "Ptr", &developerPoint)
	{
		mouseX := NumGet(developerPoint, 0, "Int")
		mouseY := NumGet(developerPoint, 4, "Int")
	}

	return true
}

; Confirms RuneScape is available before allowing automation to begin.
LLARS_CheckGame()
{
    global LLARS_RUNNING
    ; Other LLARS scripts may have changed the shared mode since this GUI opened.
    ; Reload only before a run; never change its target mid-action.
    if (!LLARS_RUNNING && !LLARS_TargetingLoad())
    {
        MsgBox, 48, LLARS Window Targeting, Invalid shared targeting settings. Correct them in Setup before starting.
        return false
    }
    if (LLARS_TargetingIsUnlocked())
        return true
	if LLARS_FindRuneScapeWindow()
		return true
    target := LLARS_TargetExecutable()
    if (target != "")
    {
        MsgBox, 262192, LLARS Target Not Found, % "The configured target application is not running: " . target . "`nOpen that application before starting the script."
        return false
    }

	Gui 1: Hide
	Gui GNF: +LastFound +OwnDialogs +AlwaysOnTop
	LLARS_VisualPrepare("GNF")
	Gui GNF: Font, s13 Bold cEF4444, Segoe UI
	Gui GNF: Add, Text, Center w220 x5, ERROR
	Gui GNF: Add, Text, center x5 w220,
	Gui GNF: Font, s12 Bold c24324A, Segoe UI
	Gui GNF: Add, Text, Center w220 x5, RuneScape Not Found
	Gui GNF: Add, Text, center x5 w220,
	Gui GNF: Font, s10 Norm c24324A, Segoe UI
	Gui GNF: Add, Text, Center w220 x5, RuneScape was not found to be running.`n`n`nRuneScape will attempt to be auto-launched upon closing this error message.
	Gui GNF: Add, Text, center x5 w220,
	Gui GNF: Font, s10 Italic c516B89, Segoe UI
	Gui GNF: Add, Text, Center w220 x5, If RuneScape is already open and you're seeing this message, please use the Discord button below to contact Gubna for assistance.
	Gui GNF: Font, s11 Bold c24324A, Segoe UI
	Gui GNF: Add, Text, center x5 w220,
	Gui GNF: Add, Text, Center w220 x5, Created by Gubna
	Gui GNF: Add, Button, gDiscordError w150 x40 center, Discord
	Gui GNF: Add, Button, gCloseGNF w150 x40 center, Close Error
	Gui GNF: -ToolWindow +E0x40000
	Gui GNF: -caption
	Gui GNF: Show, center w230, Game Not Found
	LLARS_VisualFinish("GNF")
	return false
}

; Shared run/countdown/random-sleep timing ownership lives in LLARS_Timing.ahk.

; ================================================================
; |     CONFIGURATION     -     CONFIGURATION                    |
; ================================================================
; Shows the shared startup error used when a required config file is missing.
LLARS_ShowMissingConfigFile(fileName)
{
	Menu, Tray, NoIcon
	Gui Error: +LastFound +OwnDialogs +AlwaysOnTop
	LLARS_VisualPrepare("Error")
	Gui Error: Font, s13 Bold cEF4444, Segoe UI
	Gui Error: Add, Text, Center w220 x5,ERROR
	Gui Error: Add, Text, center x5 w220,
	Gui Error: Font, s12 Bold c24324A, Segoe UI
	Gui Error: Add, Text, Center w220 x5, % fileName . " not found"
	Gui Error: Add, Text, center x5 w220,
	Gui Error: Font, s10 Norm c24324A, Segoe UI
	Gui Error: Add, Text, Center w220 x5, Please ensure that you have all the original files from:
	Gui Error: Font, s12 Underline c2868D9, Segoe UI
	Gui Error: Add, Text, cBlue gGitLink center w220 x5, Gubna-Tech Github
	Gui Error: Font, s11 Bold c24324A, Segoe UI
	Gui Error: Add, Text, center x5 w220,
	Gui Error: Add, Text, Center w220 x5,Created by Gubna
	Gui Error: Add, Button, gDiscordError w150 x40 center,Discord
	Gui Error: add, button, gCloseError w150 x40 center,Close Error
	Gui Error: -ToolWindow +E0x40000
	Gui Error: -caption
	Gui Error: Show, center w230, Config Error
	LLARS_VisualFinish("Error")
}

; Checks that the script and shared LLARS configuration files are present.
LLARS_CheckStartupFiles()
{
	global LLARS_DISABLE_SCRIPT_CONFIG, LLARS_ROOT

	if !FileExist(LLARS_ROOT "\VERSION")
	{
		MsgBox, 262192, LLARS Files Missing, LLARS is missing VERSION.`n`nRe-extract or redownload the complete LLARS release before continuing.
		return false
	}

	if (!LLARS_DISABLE_SCRIPT_CONFIG)
	{
		if !FileExist("Config.ini")
		{
			LLARS_ShowMissingConfigFile("Config.ini")
			return false
		}

	}

	if !FileExist(LLARS_CONFIG_FILE)
	{
		LLARS_ShowMissingConfigFile("LLARS Config.ini")
		return false
	}

	return true
}

; Runs validation against the script Config.ini when enabled and always validates
; the shared LLARS Config.ini used by framework hotkeys and global settings.
ConfigError()
{
	global LLARS_DISABLE_SCRIPT_CONFIG

	if (!LLARS_DISABLE_SCRIPT_CONFIG && CheckConfigFile("Config.ini"))
		return true

	if (CheckConfigFile(LLARS_CONFIG_FILE))
		return true

	return false
}

; Reports a blocked Start and sends the user to the existing setup editor.
LLARS_ShowConfigError(file, message, logDetails, section, key)
{
    global LLARS_SCRIPT_DIR, LLARS_CONFIG_FILE, LLARS_ConfigRepairKind, LLARS_ConfigRepairSection

    configPath := InStr(file, ":\") ? file : LLARS_SCRIPT_DIR . "\" . file
    editor := GetConfigType(configPath, section)
    ; Match Check Setup: a script-owned min/max timer is edited in Timer,
    ; never by inventing new Config.ini keys or rewriting a shared config.
    if (editor = "" && configPath != LLARS_CONFIG_FILE
        && LLARS_ConfigCapabilitySectionType(configPath, section) = "timer"
        && LLARS_ConfigKeyExistsFile(configPath, section, "min")
        && LLARS_ConfigKeyExistsFile(configPath, section, "max"))
        editor := "timer"
    if (editor = "color")
        editorName := "Colors"
    else if (editor = "coordinate")
        editorName := "Coordinates"
    else if (editor = "hotkey")
        editorName := "Hotkeys"
    else if (editor = "timer")
        editorName := "Timer"
    else
    {
        editor := "setup"
        editorName := "Setup"
    }

    GuiControlGet, statusHwnd, 1:Hwnd, ScriptRed
    if (statusHwnd)
    {
        GuiControl, 1:, ScriptRed, CONFIG
        GuiControl, 1:, State2, ERROR
        LLARS_VisualShowStatus("red")
    }
    LLARS_ReportError("Config Error", message, "Start was blocked; no automation began."
        , "Correct the indicated setting in " . editorName . " and try Start again."
        , logDetails, false, "Configuration")
    notice := message . "`n`nStart was stopped. Select OK to open " . editorName
    if (editor != "setup" && Trim(section) != "")
        notice .= " at [" . LLARS_NormalizeConfigSectionName(section) . "]"
    notice .= "."
    if (editor = "setup")
        notice .= "`nUse Script Config in Setup only if this field has no dedicated editor."
    MsgBox, 0x40030, LLARS Setup Required, %notice%
    LLARS_ConfigRepairKind := editor
    LLARS_ConfigRepairSection := LLARS_NormalizeConfigSectionName(section)
    SetTimer, LLARS_ConfigRepairOpen, -10
}

; Reports a required configuration value that is missing or blank.
ConfigErrorMessage(file, section, key)
{
    message := "Please enter a value for:`n`n[" . section . "]`n" . key
    LLARS_ShowConfigError(file, message, file . " | [" . section . "] " . key . " is blank", section, key)
}

; Reports a present configuration value that fails semantic validation.
ConfigSemanticErrorMessage(file, section, key, details)
{
    message := "Invalid configuration value:`n`n[" . section . "]`n" . key . "`n`n" . details
    LLARS_ShowConfigError(file, message, file . " | [" . section . "] " . key . " | " . details, section, key)
}

; Returns true when a value is a complete signed integer or decimal.
LLARS_IsNumericConfigValue(value)
{
	value := Trim(value)
	return RegExMatch(value, "^-?(?:\d+(?:\.\d*)?|\.\d+)$")
}

; Validates the standard AutoHotkey hotkey strings produced by the
; LLARS Hotkey editor, including modifier prefixes and mouse wheel keys.
LLARS_IsValidConfigHotkey(value)
{
	value := Trim(value)
	if (value = "")
		return false

	keyName := value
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

	if (keyName = "")
		return false

	if (GetKeyVK(keyName) || GetKeySC(keyName))
		return true

	if keyName in WheelUp,WheelDown,WheelLeft,WheelRight
		return true

	return false
}

; Validates required values and semantics for every active config section.
CheckConfigFile(file)
{
	global LLARS_SCRIPT_DIR
	global LLARS_CONFIG_FILE

	ConfigPath := InStr(file, ":\") ? file : LLARS_SCRIPT_DIR "\" file
	sections := LLARS_ConfigSectionList(ConfigPath)
	Loop, Parse, sections, `n, `r
	{
		section := Trim(A_LoopField)
		if (section = "")
			continue
        ; Match Check Setup and Selector: only validate fields used by this
        ; script when several bundled variants share one Config.ini.
        ; The root LLARS Config.ini and every other script retain full checks.
        if (ConfigPath != LLARS_CONFIG_FILE && !LLARS_ConfigSectionUsedByScript(ConfigPath, A_ScriptFullPath, section))
            continue

		keys := LLARS_ConfigReadSection(ConfigPath, section)

		; Validate option metadata before deciding whether the section is active.
		option := LLARS_ConfigReadFile(ConfigPath, section, "option", "ERROR")
		if (option != "ERROR")
		{
			option := Trim(option)
			StringLower, optionLower, option
			if (optionLower != "true" && optionLower != "false")
			{
				ConfigSemanticErrorMessage(file, section, "option", "Expected true or false. Found: " option)
				return true
			}
		}
		else
			optionLower := "true"

		; Treat type as framework metadata only for recognized editor sections.
		typeIsMetadata := false
		hasCoordinateKeys := RegExMatch(keys, "im)^(x|y|xmin|xmax|ymin|ymax)=")
		hasHotkeyKey := RegExMatch(keys, "im)^hotkey=")
		sectionType := LLARS_ConfigReadFile(ConfigPath, section, "type", "ERROR")
		if (sectionType != "ERROR")
		{
			sectionType := Trim(sectionType)
			StringLower, sectionTypeLower, sectionType
			if (sectionTypeLower = "color" || sectionTypeLower = "coordinate" || sectionTypeLower = "hotkey")
				typeIsMetadata := true
			else if (hasCoordinateKeys || hasHotkeyKey)
			{
				ConfigSemanticErrorMessage(file, section, "type", "This editor section requires type=coordinate or type=hotkey. Found: " sectionType)
				return true
			}
		}
		else
			sectionTypeLower := ""

		; Validate dependency metadata and skip dependent sections while their parent option is disabled.
		depends := LLARS_ConfigReadFile(ConfigPath, section, "depends", "ERROR")
		if (depends != "ERROR" && Trim(depends) != "")
		{
			depends := Trim(depends)
			dependsKeys := LLARS_ConfigReadSection(ConfigPath, depends)
			if (dependsKeys = "ERROR")
			{
				ConfigSemanticErrorMessage(file, section, "depends", "Referenced section does not exist: " depends)
				return true
			}

			dependsOption := LLARS_ConfigReadFile(ConfigPath, depends, "option", "true")
			StringLower, dependsOption, dependsOption
			if (dependsOption = "false")
				continue
		}

		if (optionLower = "false")
			continue

		; Determine whether this section is a coordinate section.
		configType := typeIsMetadata ? GetConfigType(file, section) : ""
		if (configType = "coordinate")
		{

			; Read all possible coordinate values.
			x := LLARS_ConfigReadFile(ConfigPath, section, "x", "ERROR")
			y := LLARS_ConfigReadFile(ConfigPath, section, "y", "ERROR")
			xmin := LLARS_ConfigReadFile(ConfigPath, section, "xmin", "ERROR")
			xmax := LLARS_ConfigReadFile(ConfigPath, section, "xmax", "ERROR")
			ymin := LLARS_ConfigReadFile(ConfigPath, section, "ymin", "ERROR")
			ymax := LLARS_ConfigReadFile(ConfigPath, section, "ymax", "ERROR")

			; Determine which coordinate format is being used.
			;
			; If x or y exists, this is treated as a point coordinate.
			hasPointCoordinates := (x != "ERROR" || y != "ERROR")

			; If any rectangle coordinate exists, this is treated as a rectangle coordinate.
			hasRectangleCoordinates := (xmin != "ERROR" || xmax != "ERROR" || ymin != "ERROR" || ymax != "ERROR")
			if (hasPointCoordinates)
			{
				missingCoordinates := ""
				if (x = "ERROR" || Trim(x) = "")
					missingCoordinates .= "x`n"
				if (y = "ERROR" || Trim(y) = "")
					missingCoordinates .= "y`n"
				if (missingCoordinates != "")
				{
					missingCoordinates := RTrim(missingCoordinates, "`n")
					ConfigErrorMessage(file, section, missingCoordinates)
					return true
				}

				if !LLARS_IsNumericConfigValue(x)
				{
					ConfigSemanticErrorMessage(file, section, "x", "Coordinate values must be numeric. Found: " x)
					return true
				}
				if !LLARS_IsNumericConfigValue(y)
				{
					ConfigSemanticErrorMessage(file, section, "y", "Coordinate values must be numeric. Found: " y)
					return true
				}
			}
			else if (hasRectangleCoordinates)
			{
				missingCoordinates := ""
				if (xmin = "ERROR" || Trim(xmin) = "")
					missingCoordinates .= "xmin`n"
				if (xmax = "ERROR" || Trim(xmax) = "")
					missingCoordinates .= "xmax`n"
				if (ymin = "ERROR" || Trim(ymin) = "")
					missingCoordinates .= "ymin`n"
				if (ymax = "ERROR" || Trim(ymax) = "")
					missingCoordinates .= "ymax`n"
				if (missingCoordinates != "")
				{
					missingCoordinates := RTrim(missingCoordinates, "`n")
					ConfigErrorMessage(file, section, missingCoordinates)
					return true
				}

				if !LLARS_IsNumericConfigValue(xmin)
				{
					ConfigSemanticErrorMessage(file, section, "xmin", "Coordinate values must be numeric. Found: " xmin)
					return true
				}
				if !LLARS_IsNumericConfigValue(xmax)
				{
					ConfigSemanticErrorMessage(file, section, "xmax", "Coordinate values must be numeric. Found: " xmax)
					return true
				}
				if !LLARS_IsNumericConfigValue(ymin)
				{
					ConfigSemanticErrorMessage(file, section, "ymin", "Coordinate values must be numeric. Found: " ymin)
					return true
				}
				if !LLARS_IsNumericConfigValue(ymax)
				{
					ConfigSemanticErrorMessage(file, section, "ymax", "Coordinate values must be numeric. Found: " ymax)
					return true
				}
				if ((xmin + 0) > (xmax + 0))
				{
					ConfigSemanticErrorMessage(file, section, "xmin / xmax", "xmin cannot be greater than xmax.")
					return true
				}
				if ((ymin + 0) > (ymax + 0))
				{
					ConfigSemanticErrorMessage(file, section, "ymin / ymax", "ymin cannot be greater than ymax.")
					return true
				}
			}
			else
			{

				; No coordinate keys exist at all.
				ConfigErrorMessage(file, section, "coordinates")
				return true
			}

		}

		Loop, Parse, keys, `n, `r
		{
			line := A_LoopField
			equalsPos := InStr(line, "=")
			if (!equalsPos)
				continue
			key := Trim(SubStr(line, 1, equalsPos - 1))
			value := Trim(SubStr(line, equalsPos + 1))
			if (key = "option" || key = "depends")
				continue
			if (key = "type" && typeIsMetadata)
				continue
			if (value = "")
			{
				; Script Selector position and preference fields are optional; a blank position centers the window.
				if (ConfigPath = LLARS_CONFIG_FILE && (section = "Launcher" || section = "Script Selector") && (key = "favorites" || key = "recent" || key = "window_x" || key = "window_y"))
					continue
                ; RuneScape/Multiple intentionally leave this unused field empty.
                if (ConfigPath = LLARS_CONFIG_FILE && section = "Targeting" && key = "Executable")
                    continue
				ConfigErrorMessage(file, section, key)
				return true
			}
		}

		; Validate hotkey sections after the blank-value pass.
		if (configType = "hotkey")
		{
			hotkeyValue := LLARS_ConfigReadFile(ConfigPath, section, "hotkey", "ERROR")
			if (hotkeyValue = "ERROR")
			{
				ConfigErrorMessage(file, section, "hotkey")
				return true
			}
			if !LLARS_IsValidConfigHotkey(hotkeyValue)
			{
				ConfigSemanticErrorMessage(file, section, "hotkey", "Invalid AutoHotkey key name or modifier combination. Found: " hotkeyValue)
				return true
			}
		}

		; Validate color sections using the same 0xRRGGBB format expected by the LLARS color editor.
		if (configType = "color")
		{
			colorKey := LLARS_GetColorKey(ConfigPath, section)
			colorValue := LLARS_ConfigReadFile(ConfigPath, section, colorKey, "ERROR")
			if (colorValue = "ERROR" || !RegExMatch(Trim(colorValue), "i)^0x[0-9A-F]{6}$"))
			{
				ConfigSemanticErrorMessage(file, section, colorKey, "Colors must use 0xRRGGBB format. Found: " colorValue)
				return true
			}
		}

		; min/max pairs are used throughout LLARS for sleeps, counts, scrolling, offsets, and other random ranges.
		minValue := LLARS_ConfigReadFile(ConfigPath, section, "min", "ERROR")
		maxValue := LLARS_ConfigReadFile(ConfigPath, section, "max", "ERROR")
		if (minValue != "ERROR" || maxValue != "ERROR")
		{
			if (minValue = "ERROR" || maxValue = "ERROR")
			{
				ConfigSemanticErrorMessage(file, section, "min / max", "Both min and max must exist when either one is used.")
				return true
			}
			if !LLARS_IsNumericConfigValue(minValue)
			{
				ConfigSemanticErrorMessage(file, section, "min", "Range values must be numeric. Found: " minValue)
				return true
			}
			if !LLARS_IsNumericConfigValue(maxValue)
			{
				ConfigSemanticErrorMessage(file, section, "max", "Range values must be numeric. Found: " maxValue)
				return true
			}
			if ((minValue + 0) > (maxValue + 0))
			{
				ConfigSemanticErrorMessage(file, section, "min / max", "min cannot be greater than max.")
				return true
			}
		}

		; Offset-style ranges use minx/maxx and miny/maxy.
		minxValue := LLARS_ConfigReadFile(ConfigPath, section, "minx", "ERROR")
		maxxValue := LLARS_ConfigReadFile(ConfigPath, section, "maxx", "ERROR")
		if (minxValue != "ERROR" || maxxValue != "ERROR")
		{
			if (minxValue = "ERROR" || maxxValue = "ERROR" || !LLARS_IsNumericConfigValue(minxValue) || !LLARS_IsNumericConfigValue(maxxValue))
			{
				ConfigSemanticErrorMessage(file, section, "minx / maxx", "Both values must exist and be numeric.")
				return true
			}
			if ((minxValue + 0) > (maxxValue + 0))
			{
				ConfigSemanticErrorMessage(file, section, "minx / maxx", "minx cannot be greater than maxx.")
				return true
			}
		}

		minyValue := LLARS_ConfigReadFile(ConfigPath, section, "miny", "ERROR")
		maxyValue := LLARS_ConfigReadFile(ConfigPath, section, "maxy", "ERROR")
		if (minyValue != "ERROR" || maxyValue != "ERROR")
		{
			if (minyValue = "ERROR" || maxyValue = "ERROR" || !LLARS_IsNumericConfigValue(minyValue) || !LLARS_IsNumericConfigValue(maxyValue))
			{
				ConfigSemanticErrorMessage(file, section, "miny / maxy", "Both values must exist and be numeric.")
				return true
			}
			if ((minyValue + 0) > (maxyValue + 0))
			{
				ConfigSemanticErrorMessage(file, section, "miny / maxy", "miny cannot be greater than maxy.")
				return true
			}
		}

		; Script-specific hotkey keys such as bank hotkey and toolbar hotkey use the same AutoHotkey syntax as typed hotkey sections.
		Loop, Parse, keys, `n, `r
		{
			line := A_LoopField
			equalsPos := InStr(line, "=")
			if (!equalsPos)
				continue
			key := Trim(SubStr(line, 1, equalsPos - 1))
			value := Trim(SubStr(line, equalsPos + 1))
			StringLower, keyLower, key
			if (InStr(keyLower, "hotkey") && keyLower != "hotkey" && value != "")
			{
				if !LLARS_IsValidConfigHotkey(value)
				{
					ConfigSemanticErrorMessage(file, section, key, "Invalid AutoHotkey key name or modifier combination. Found: " value)
					return true
				}
			}
		}

		; Portable renewal counts must be positive whole numbers when enabled.
		portablesValue := LLARS_ConfigReadFile(ConfigPath, section, "portables", "ERROR")
		if (portablesValue != "ERROR" && Trim(portablesValue) != "")
		{
			if !RegExMatch(Trim(portablesValue), "^\d+$") || (portablesValue + 0) < 1
			{
				ConfigSemanticErrorMessage(file, section, "portables", "Portables must be a positive whole number. Found: " portablesValue)
				return true
			}
		}

		; Known boolean fields outside the option metadata use true/false.
		scrollValue := LLARS_ConfigReadFile(ConfigPath, section, "scroll", "ERROR")
		if (scrollValue != "ERROR" && Trim(scrollValue) != "")
		{
			scrollValue := Trim(scrollValue)
			StringLower, scrollLower, scrollValue
			if (scrollLower != "true" && scrollLower != "false")
			{
				ConfigSemanticErrorMessage(file, section, "scroll", "Expected true or false. Found: " scrollValue)
				return true
			}
		}

		; Percentage-style chance values must stay within 0-100.
		chanceValue := LLARS_ConfigReadFile(ConfigPath, section, "chance", "ERROR")
		if (chanceValue != "ERROR")
		{
			if !LLARS_IsNumericConfigValue(chanceValue)
			{
				ConfigSemanticErrorMessage(file, section, "chance", "Chance must be numeric and between 0 and 100. Found: " chanceValue)
				return true
			}
			if ((chanceValue + 0) < 0 || (chanceValue + 0) > 100)
			{
				ConfigSemanticErrorMessage(file, section, "chance", "Chance must be between 0 and 100. Found: " chanceValue)
				return true
			}
		}
	}

	return false
}

; Finds the key used to store a color value inside a color section.
; Supports both section-name keys and named keys such as red=0x5D1616.
LLARS_GetColorKey(file, section)
{
	keys := LLARS_ConfigReadSection(file, section)
	candidateKey := ""
	candidateCount := 0

	Loop, Parse, keys, `n, `r
	{
		line := Trim(A_LoopField)
		if (line = "")
			continue

		equalsPos := InStr(line, "=")
		if (!equalsPos)
			continue

		key := Trim(SubStr(line, 1, equalsPos - 1))
		color := Trim(SubStr(line, equalsPos + 1))
		if (key = "option" || key = "type" || key = "depends" || key = "coordinate" || key = "action")
			continue

		candidateKey := key
		candidateCount++

		if (key = section)
			return key

		if RegExMatch(color, "i)^0x[0-9A-F]{6}$")
			return key
	}

	; A typed color section with exactly one non-metadata key keeps that same key even after its value is reset to blank.
	if (candidateCount = 1)
		return candidateKey

	return section
}

; Returns true when a typed editor section contains a resettable saved value.
LLARS_ConfigItemHasResettableValue(file, section, configType)
{
	if (GetConfigType(file, section) != configType)
		return false

	if (configType = "hotkey")
	{
		value := LLARS_ConfigReadFile(file, section, "hotkey", "ERROR")
		return (value != "ERROR" && Trim(value) != "")
	}

	if (configType = "coordinate")
	{
		coordinateKeys := "x|y|xmin|xmax|ymin|ymax"
		Loop, Parse, coordinateKeys, |
		{
			key := A_LoopField
			value := LLARS_ConfigReadFile(file, section, key, "ERROR")
			if (value != "ERROR" && Trim(value) != "")
				return true
		}
		return false
	}

	if (configType = "color")
	{
		colorKey := LLARS_GetColorKey(file, section)
		value := LLARS_ConfigReadFile(file, section, colorKey, "ERROR")
		return (value != "ERROR" && Trim(value) != "")
	}

	return false
}

; Clears only the framework-owned value(s) for one typed editor section.
LLARS_ResetConfigItem(file, section, configType)
{
	if (GetConfigType(file, section) != configType)
		return false

	blank := ""
	changed := false

	if (configType = "hotkey")
	{
		value := LLARS_ConfigReadFile(file, section, "hotkey", "ERROR")
		if (value = "ERROR")
			return false

		LLARS_ConfigWriteFile(file, section, "hotkey", blank)
		return true
	}

	if (configType = "coordinate")
	{
		coordinateKeys := "x|y|xmin|xmax|ymin|ymax"
		Loop, Parse, coordinateKeys, |
		{
			key := A_LoopField
			value := LLARS_ConfigReadFile(file, section, key, "ERROR")
			if (value = "ERROR")
				continue

			LLARS_ConfigWriteFile(file, section, key, blank)
			changed := true
		}
		return changed
	}

	if (configType = "color")
	{
		colorKey := LLARS_GetColorKey(file, section)
		value := LLARS_ConfigReadFile(file, section, colorKey, "ERROR")
		if (value = "ERROR")
			return false

		LLARS_ConfigWriteFile(file, section, colorKey, blank)
		return true
	}

	return false
}

; Returns color, coordinate, or hotkey for recognized editor sections.
GetConfigType(file, section)
{
	section := LLARS_NormalizeConfigSectionName(section)

	; Read the type value.
	sectionType := LLARS_ConfigReadFile(file, section, "type", "ERROR")
	if (sectionType = "ERROR")
		return ""

	sectionType := Trim(sectionType)
	StringLower, sectionType, sectionType

	; Only recognized configuration types are returned.
	if (sectionType = "color")
		return "color"

	if (sectionType = "coordinate")
		return "coordinate"

	if (sectionType = "hotkey")
		return "hotkey"

	return ""
}

; Formats framework events for the Developer Mode console.
LLARS_DeveloperAntiAFKAction(Event, Details := "")
{
	global SleepAmount

	eventUpper := Event
	StringUpper, eventUpper, eventUpper

	detailText := Trim(Details)
	rangeText := ""
	actualValue := ""

	if RegExMatch(detailText, "i)(\d+)\D+(?:to|and|-)\D*(\d+)", timerRange)
		rangeText := timerRange1 . "-" . timerRange2 . " ms"
	else if RegExMatch(detailText, "i)(\d+)\s*-\s*(\d+)", timerRange)
		rangeText := timerRange1 . "-" . timerRange2 . " ms"

	if (rangeText != "")
	{
		rangeEndPos := InStr(detailText, timerRange2, false, 1)
		if (rangeEndPos)
		{
			remainingDetails := SubStr(detailText, rangeEndPos + StrLen(timerRange2))
			if RegExMatch(remainingDetails, "(\d+)", actualTimer)
				actualValue := actualTimer1
		}
	}

	if (actualValue = "" && SleepAmount != "")
		actualValue := SleepAmount

	if (InStr(eventUpper, "TIMER"))
	{
		if (rangeText != "" && actualValue != "")
			LLARS_DeveloperAction("Anti-AFK Timer Set || " . rangeText . " || " . actualValue . " ms")
		else if (rangeText != "")
			LLARS_DeveloperAction("Anti-AFK Timer Set || " . rangeText)
		else if RegExMatch(detailText, "i)(\d+)\s*ms", timerValue)
			LLARS_DeveloperAction("Anti-AFK Timer Set || " . timerValue1 . " ms")
		else
			LLARS_DeveloperAction("Anti-AFK Timer Set")
		return
	}

	if (InStr(eventUpper, "TRIGGER"))
	{
		LLARS_DeveloperAction("Anti-AFK Triggered")
		return
	}

	if (InStr(eventUpper, "MOVE") || InStr(eventUpper, "MOUSE"))
	{
		LLARS_DeveloperAction("Mouse Moved")
		return
	}

	if (InStr(eventUpper, "CLICK"))
	{
		LLARS_DeveloperAction("Mouse Clicked")
		return
	}

	if (InStr(eventUpper, "KEY") || InStr(eventUpper, "HOTKEY"))
	{
		if RegExMatch(detailText, "i)(?:key|hotkey)\s*[=:|-]?\s*([^\s|,;]+)", keyValue)
			LLARS_DeveloperAction("Key Pressed || " . keyValue1)
		else
			LLARS_DeveloperAction("Key Pressed")
		return
	}

	if (InStr(detailText, "Mouse moved"))
	{
		LLARS_DeveloperAction("Mouse Moved")
		return
	}

	if (InStr(detailText, "Mouse clicked"))
	{
		LLARS_DeveloperAction("Mouse Clicked")
		return
	}

	if (detailText != "")
	{
		StringReplace, detailText, detailText, ANTI-AFK, , All
		StringReplace, detailText, detailText, Anti-AFK, , All
		detailText := Trim(detailText, " `t-|:")
		if (StrLen(detailText) > 60)
			detailText := SubStr(detailText, 1, 57) . "..."
	}

	if (detailText != "")
		LLARS_DeveloperAction(detailText)
	else
		LLARS_DeveloperAction("Anti-AFK")
}

LLARS_DeveloperLoggedSleepAction(Event, Details := "")
{
	global SleepAmount
	global LLARS_SCRIPT_DIR, LLARS_CONFIG_FILE
	global LLARS_DeveloperLastSleepValue, LLARS_DeveloperLastSleepName

	eventText := Trim(Event)
	detailText := Trim(Details)

	if LLARS_DeveloperStatusOnly(eventText, detailText)
		return

	actualValue := ""
	timerName := ""
	timerMin := ""
	timerMax := ""

	if RegExMatch(detailText, "i)(\d+)\s*ms", loggedSleepValue)
		actualValue := loggedSleepValue1
	else if (SleepAmount != "")
		actualValue := SleepAmount

	if RegExMatch(detailText, "i)^\s*([^:|]+?)\s+(?:completed|triggered|started|set)\s*[:|-]?", loggedSleepName)
		timerName := Trim(loggedSleepName1)

	if (timerName = "" && InStr(eventText, "SLEEP"))
	{
		timerName := RegExReplace(eventText, "i)\s+WAIT$")
		timerName := Trim(timerName)
		StringLower, timerName, timerName
		StringUpper, timerName, timerName, T
	}

	if (eventText = "RANDOM SLEEP")
	{
		timerName := "Random Sleep"
		timerMin := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Random Sleep", "min", "ERROR")
		timerMax := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Random Sleep", "max", "ERROR")
		if (timerMin = "ERROR" || timerMax = "ERROR")
		{
			timerMin := ""
			timerMax := ""
		}
	}
	else if (actualValue != "" && LLARS_DeveloperTimerInfo(actualValue, configuredName, configuredMin, configuredMax))
	{
		if (timerName = "" || timerName = "Wait" || timerName = "Sleep")
			timerName := configuredName

		timerMin := configuredMin
		timerMax := configuredMax
	}

	if (timerName = "")
		timerName := "Sleep"

	; Suppress the matching follow-up after a framework sleep finishes.
	if (actualValue != "" && actualValue = LLARS_DeveloperLastSleepValue)
	{
		if (LLARS_DeveloperLastSleepName = timerName || LLARS_DeveloperLastSleepName = "Sleep" || timerName = "Sleep")
		{
			LLARS_DeveloperLastSleepValue := ""
			LLARS_DeveloperLastSleepName := ""
			return
		}
	}

	if (actualValue != "" && timerMin != "" && timerMax != "")
		LLARS_DeveloperAction(timerName . " || " . timerMin . "-" . timerMax . " ms || " . actualValue . " ms")
	else if (actualValue != "")
		LLARS_DeveloperAction(timerName . " || " . actualValue . " ms")
	else
		LLARS_DeveloperAction(timerName)
}

LLARS_DeveloperScriptTimerAction(Details)
{
	global SleepAmount

	detailText := Trim(Details)
	if (detailText = "")
		return

	; Recent Framework Actions is for actions that actually occurred.
	if RegExMatch(detailText, "i)\b(disabled|stopped|turned off|not enabled|inactive|skipped)\b")
		return

	; The run-start message is a duration, not a named action timer.
	if RegExMatch(detailText, "i)^Timer\s+set\s+to\s+(\d+)\s+minutes?\b", runTimerMatch)
	{
		LLARS_DeveloperAction("Run Timer || " . runTimerMatch1 . " min")
		return
	}

	timerName := detailText
	timerName := RegExReplace(timerName, "i)\s+(timer\s+)?(triggered|rescheduled|scheduled|set|completed|started|fired).*$")
	timerName := Trim(timerName, " `t-|:")

	if (timerName = "")
		timerName := "Timer"

	if (SubStr(timerName, 1, 1) ~= "[a-z]")
		StringUpper, timerName, timerName, T

	if LLARS_DeveloperTimerInfo(SleepAmount, configuredName, timerMin, timerMax)
	{
		if (InStr(configuredName, timerName) || InStr(timerName, configuredName))
			timerName := configuredName
	}

	if (SleepAmount != "" && LLARS_DeveloperTimerInfo(SleepAmount, configuredName, timerMin, timerMax))
		LLARS_DeveloperAction(timerName . " || " . timerMin . "-" . timerMax . " ms || " . SleepAmount . " ms")
	else
		LLARS_DeveloperAction(timerName)
}

LLARS_DeveloperColorConfigAction(Details)
{
	detailText := Trim(Details)
	colorSection := detailText
	colorValue := ""

	pipePos := InStr(detailText, "|")
	if (pipePos)
		colorSection := Trim(SubStr(detailText, 1, pipePos - 1))

	if RegExMatch(detailText, "i)(0x[0-9A-F]{6})", developerColorValue)
		colorValue := developerColorValue1

	if (colorSection = "")
		colorSection := "Color"

	if (colorValue != "")
		LLARS_DeveloperAction("Color Config || " . colorSection . " || " . colorValue, false)
	else
		LLARS_DeveloperAction("Color Config || " . colorSection, false)
}

LLARS_DeveloperStatusOnly(Event, Details := "")
{
	statusText := Trim(Event . " " . Details)

	if RegExMatch(statusText, "i)\b(disabled|not enabled|inactive|turned off|stopped|skipped)\b")
		return true

	return false
}


; Returns the active typed coordinate section containing a click target.
LLARS_DeveloperClickTarget(x, y)
{
	global LLARS_SCRIPT_DIR

	ConfigPath := LLARS_SCRIPT_DIR . "\Config.ini"
	if !FileExist(ConfigPath)
		return ""

	sections := LLARS_ConfigSectionList(ConfigPath)
	if (sections = "ERROR")
		return ""

	Loop, Parse, sections, `n, `r
	{
		section := Trim(A_LoopField)
		if (section = "")
			continue

		if (GetConfigType(ConfigPath, section) != "coordinate")
			continue

		if !LLARS_ConfigSectionEnabled(ConfigPath, section)
			continue

		configX := LLARS_ConfigReadFile(ConfigPath, section, "x", "ERROR")
		configY := LLARS_ConfigReadFile(ConfigPath, section, "y", "ERROR")
		if (configX != "ERROR" && configY != "ERROR")
		{
			configX := Trim(configX)
			configY := Trim(configY)
			if (configX != "" && configY != "" && x = configX && y = configY)
				return section
		}

		xmin := LLARS_ConfigReadFile(ConfigPath, section, "xmin", "ERROR")
		xmax := LLARS_ConfigReadFile(ConfigPath, section, "xmax", "ERROR")
		ymin := LLARS_ConfigReadFile(ConfigPath, section, "ymin", "ERROR")
		ymax := LLARS_ConfigReadFile(ConfigPath, section, "ymax", "ERROR")

		if (xmin = "ERROR" || xmax = "ERROR" || ymin = "ERROR" || ymax = "ERROR")
			continue

		xmin := Trim(xmin)
		xmax := Trim(xmax)
		ymin := Trim(ymin)
		ymax := Trim(ymax)
		if (xmin = "" || xmax = "" || ymin = "" || ymax = "")
			continue

		if (x >= xmin && x <= xmax && y >= ymin && y <= ymax)
			return section
	}

	return ""
}

; An explicit script-level executable target allows LLARS to run outside RuneScape.
; Only exact, ordinary .exe names are accepted; the current LLARS process
; cannot become the target. Scripts without this opt-in keep RuneScape rules.
LLARS_TargetExecutable()
{
    global LLARS_TargetingMode, LLARS_TargetingExe
    if (LLARS_TargetingMode != "Specific")
        return ""
    target := Trim(LLARS_TargetingExe)
    StringLower, target, target
    return LLARS_TargetingValidExe(target) ? target : ""
}

LLARS_IsApplicationWindow(hwnd)
{
    target := LLARS_TargetExecutable()
    if (target = "" || !hwnd || !DllCall("IsWindow", "Ptr", hwnd))
        return false
    WinGet, processName, ProcessName, ahk_id %hwnd%
    StringLower, processName, processName
    WinGet, processId, PID, ahk_id %hwnd%
    return (processName = target && processId != DllCall("GetCurrentProcessId", "UInt"))
}

; Recognizes RuneScape 3, the official Old School RuneScape client, and RuneLite.
LLARS_IsRuneScapeWindow(hwnd)
{
    if (LLARS_TargetingIsUnlocked())
        return LLARS_TargetingSafeWindow(hwnd)
    if (LLARS_TargetExecutable() != "")
        return LLARS_IsApplicationWindow(hwnd)
	if (!hwnd)
		return false

	WinGet, processName, ProcessName, ahk_id %hwnd%
	StringLower, processName, processName
	if processName in runescape.exe,rs2client.exe
		return true

	; Official OSRS: require both the client executable and its game-window class.
	if (processName = "osclient.exe")
	{
		WinGetClass, gameWindowClass, ahk_id %hwnd%
		return (gameWindowClass = "JagWindow")
	}

	; RuneLite: the window title can include a character name, which is not an identity.
	; Require both the RuneLite executable and Java game-window class instead.
	if (processName = "runelite.exe")
	{
		WinGetClass, gameWindowClass, ahk_id %hwnd%
		return (gameWindowClass = "SunAwtFrame")
	}

	WinGetTitle, windowTitle, ahk_id %hwnd%
	return (windowTitle = "RuneScape")
}

; Returns true only when the active window is the RuneScape client.
LLARS_IsRuneScapeActive()
{
	return LLARS_IsRuneScapeWindow(WinExist("A"))
}

; Finds RuneScape, preferring the active client before other visible matches.
LLARS_FindRuneScapeWindow()
{
    if (LLARS_TargetingIsUnlocked())
        return LLARS_TargetingForeground()
	activeHwnd := WinExist("A")
	if (LLARS_IsRuneScapeWindow(activeHwnd))
		return activeHwnd

	WinGet, titleHwnd, ID, RuneScape
	if (titleHwnd && LLARS_IsRuneScapeWindow(titleHwnd))
		return titleHwnd

	WinGet, windowList, List
	Loop, %windowList%
	{
		hwnd := windowList%A_Index%
		if (!DllCall("IsWindowVisible", "Ptr", hwnd))
			continue

		if (LLARS_IsRuneScapeWindow(hwnd))
			return hwnd
	}

	return 0
}

; Activates RuneScape only after resolving a window through the shared validator.
LLARS_ActivateValidatedRuneScape()
{
	runeScapeHwnd := LLARS_FindRuneScapeWindow()
	if (!runeScapeHwnd)
		return 0

	WinActivate, ahk_id %runeScapeHwnd%
	return runeScapeHwnd
}

; Returns the RuneScape HWND NaturalClick may use, reclaiming run focus if needed.
LLARS_ActivateRuneScapeForNaturalClick()
{
	global LLARS_RUNNING

	if (LLARS_RUNNING && IsFunc("LLARS_WaitForRuneScape"))
	{
		if !LLARS_WaitForRuneScape("NaturalClick")
			return 0
	}

	runeScapeHwnd := WinExist("A")
	if !LLARS_IsRuneScapeWindow(runeScapeHwnd)
	{
		return 0
	}

	return runeScapeHwnd
}

; Guards NaturalClick focus and reclaims the run client before a retry.
LLARS_NaturalClickRuneScapeGuard(reason, runeScapeHwnd := "")
{
	global LLARS_NaturalClickFocusLost, LLARS_RUNNING

	activeHwnd := DllCall("GetForegroundWindow", "Ptr")
	if (runeScapeHwnd != "")
	{
		if (activeHwnd = runeScapeHwnd)
			return true
	}
	else if (LLARS_IsRuneScapeWindow(activeHwnd))
	{
		return true
	}

	LLARS_NaturalClickFocusLost := true
	if (LLARS_RUNNING && IsFunc("LLARS_WaitForRuneScape"))
		LLARS_WaitForRuneScape("NaturalClick")
	return false
}

; Records an actual NaturalClick and includes the matching Config.ini
; coordinate section name whenever the target belongs to one.
LLARS_DeveloperNaturalClick(x, y, button, clickTarget := "")
{
	if (clickTarget = "")
		clickTarget := LLARS_DeveloperClickTarget(x, y)

	button := Trim(button)
	StringLower, button, button
	if (button != "right")
		button := "left"

	details := "NaturalClick || " . button
	if (clickTarget != "")
		details .= " || " . clickTarget
	details .= " || (" . x . ", " . y . ")"
	LLARS_DeveloperAction(details)
}

; ================================================================
; |     HUMAN RANDOMNESS     -     HUMAN RANDOMNESS              |
; ================================================================
; Uses Windows' system RNG when available instead of relying on AutoHotkey's process-local pseudo-random stream.
LLARS_RandomUInt()
{
	VarSetCapacity(randomBytes, 4, 0)
	status := DllCall("bcrypt\BCryptGenRandom"
		, "Ptr", 0
		, "Ptr", &randomBytes
		, "UInt", 4
		, "UInt", 0x00000002
		, "UInt")

	if (status = 0)
		return NumGet(randomBytes, 0, "UInt")

	Random, fallbackValue, 0, 2147483647
	return (fallbackValue * 2) + Mod(LLARS_NowMS(), 2)
}

; Returns a high-resolution random value in [0, 1).
LLARS_RandomUnit()
{
	return LLARS_RandomUInt() / 4294967296.0
}

; Remembers a short history per stream and avoids immediately recycling the
; exact same integer values when the available range is wide enough.
LLARS_HumanRememberedInt(value, minimum, maximum, stream := "", avoidRecent := 3)
{
	static histories := {}

	minimum := Round(minimum)
	maximum := Round(maximum)
	value := Round(value)

	if (maximum < minimum)
	{
		swap := minimum
		minimum := maximum
		maximum := swap
	}

	rangeSize := maximum - minimum + 1
	if (rangeSize <= 1 || avoidRecent <= 0)
		return value

	; Very small ranges naturally repeat.
	if (rangeSize <= 8)
		return value
	if (rangeSize <= 20 && avoidRecent > 1)
		avoidRecent := 1
	if (avoidRecent >= rangeSize)
		avoidRecent := rangeSize - 1

	if (stream = "")
		stream := minimum . ":" . maximum

	if !histories.HasKey(stream)
		histories[stream] := []

	history := histories[stream]
	attempts := 0
	Loop
	{
		repeated := false
		for _, previousValue in history
		{
			if (value = previousValue)
			{
				repeated := true
				break
			}
		}

		if (!repeated || attempts >= 10)
			break

		value := minimum + Floor(LLARS_RandomUnit() * rangeSize)
		attempts++
	}

	while (history.Length() >= avoidRecent)
		history.RemoveAt(1)

	history.Push(value)
	histories[stream] := history
	return value
}

; Uniform integer selection backed by the system RNG, with optional recent-value avoidance.
LLARS_HumanRandomInt(minimum, maximum, stream := "", avoidRecent := 3)
{
	minimum := Round(minimum)
	maximum := Round(maximum)

	if (maximum < minimum)
	{
		swap := minimum
		minimum := maximum
		maximum := swap
	}

	rangeSize := maximum - minimum + 1
	if (rangeSize <= 1)
		return minimum

	value := minimum + Floor(LLARS_RandomUnit() * rangeSize)
	return LLARS_HumanRememberedInt(value, minimum, maximum, stream, avoidRecent)
}

 ; Uses averaged random samples for a soft center instead of uniform timing.
LLARS_HumanTiming(minimum, maximum, stream := "", longChance := 0, longMinimum := "", longMaximum := "")
{
	minimum := Round(minimum)
	maximum := Round(maximum)

	if (maximum < minimum)
	{
		swap := minimum
		minimum := maximum
		maximum := swap
	}

	if (longChance > 0 && longMinimum != "" && longMaximum != "" && LLARS_RandomUnit() < longChance)
		return LLARS_HumanRandomInt(longMinimum, longMaximum, stream . ".Long", 4)

	shape := (LLARS_RandomUnit() + LLARS_RandomUnit() + LLARS_RandomUnit() + LLARS_RandomUnit()) / 4.0
	value := minimum + Round(shape * (maximum - minimum))
	return LLARS_HumanRememberedInt(value, minimum, maximum, stream, 4)
}

 ; Avoids overusing neat 5 ms endings while preserving the configured range.
LLARS_HumanizeTimingEnding(value, minimum, maximum, stream := "")
{
	value := Round(value)
	minimum := Round(minimum)
	maximum := Round(maximum)

	if (Mod(value, 5) != 0 || LLARS_RandomUnit() < 0.01)
		return value

	offset := LLARS_HumanRandomInt(1, 4, stream . ".FineEnding", 2)
	if (LLARS_RandomUnit() < 0.5)
		offset := -offset

	adjusted := value + offset
	if (adjusted < minimum || adjusted > maximum)
		adjusted := value - offset

	if (adjusted < minimum || adjusted > maximum)
		return value

	return adjusted
}

; Prevents an immediately repeated requested timing value while preserving the configured range.
; This operates on the requested LLARS timing value; Windows scheduler granularity can
; still make two measured elapsed durations display the same millisecond afterward.
LLARS_HumanDistinctTiming(value, minimum, maximum, stream := "")
{
	static lastValues := {}
	value := Round(value)
	minimum := Round(minimum)
	maximum := Round(maximum)

	if (maximum < minimum)
	{
		swap := minimum
		minimum := maximum
		maximum := swap
	}

	if (stream = "" || maximum <= minimum)
		return value

	if (lastValues.HasKey(stream) && value = lastValues[stream])
	{
		candidate := LLARS_HumanRandomInt(minimum, maximum, stream . ".Distinct", 4)
		if (candidate = lastValues[stream])
		{
			candidate := (value < maximum) ? value + 1 : value - 1
			if (candidate < minimum)
				candidate := minimum
		}
		value := candidate
	}

	lastValues[stream] := value
	return value
}

; Performs one physical mouse-button press with a varied down/up hold time.
LLARS_HumanMouseClick(button := "left")
{
	button := Trim(button)
	StringLower, button, button

	holdTime := LLARS_HumanTiming(38, 108, "MouseClick.Hold." . button, 0.045, 118, 176)
	holdMinimum := (holdTime >= 118) ? 118 : 38
	holdMaximum := (holdTime >= 118) ? 176 : 108
	holdTime := LLARS_HumanizeTimingEnding(holdTime, holdMinimum, holdMaximum, "MouseClick.Hold." . button)
	holdTime := LLARS_HumanDistinctTiming(holdTime, holdMinimum, holdMaximum, "MouseClick.Hold.Final." . button)

	wasCritical := A_IsCritical
	if (!wasCritical)
		Critical, On

	DllCall("QueryPerformanceFrequency", "Int64*", mouseHoldPerformanceFrequency)
	if !LLARS_InputMouseButton(button, 1)
	{
		if (!wasCritical)
			Critical, Off
		return 0
	}
	DllCall("QueryPerformanceCounter", "Int64*", mouseHoldStartCounter)
	Sleep, %holdTime%
	DllCall("QueryPerformanceCounter", "Int64*", mouseHoldEndCounter)
	released := LLARS_InputMouseButton(button, 0)
	if (!wasCritical)
		Critical, Off

	actualHoldTime := Round(((mouseHoldEndCounter - mouseHoldStartCounter) * 1000.0) / mouseHoldPerformanceFrequency)
	displayButton := (button = "right") ? "Right" : (button = "middle") ? "Middle" : (button = "xbutton1") ? "XButton1" : (button = "xbutton2") ? "XButton2" : "Left"
	transportName := IsFunc("LLARS_AHI_TransportName") ? LLARS_AHI_TransportName("mouse") : "Standard AutoHotkey"
	if (!released)
		return 0
	LLARS_DeveloperAction(displayButton . " Click || Hold=" . actualHoldTime . " ms || " . transportName)
	return actualHoldTime
}

; Developer coordinate overlays are debugger-only.
LLARS_DeveloperCoordinateOverlayShowSafe(x, y, section := "", scope := "script")
{
	if !IsFunc("LLARS_DeveloperCoordinateOverlay")
		return false

	try
		return LLARS_DeveloperCoordinateOverlay(x, y, section, scope)
	catch error
		return false
}

LLARS_DeveloperCoordinateOverlayHideSafe(delay := 0)
{
	if !IsFunc("LLARS_DeveloperCoordinateOverlayHide")
		return false

	try
	{
		LLARS_DeveloperCoordinateOverlayHide(delay)
		return true
	}
	catch error
		return false
}

; ================================================================
; |     MOUSE     -     MOUSE     -     MOUSE     -     MOUSE    |
; ================================================================

; LLARS-owned wind / attraction movement. The local lateral feedback below is
; deliberately distinct from timing: it prevents a long reach from wandering
; in slow, broad arcs while retaining small correlated deviations. A drag has
; its own tighter lateral envelope and no click-specific aiming correction.
; This is geometry only. Caller retains AHI, focus/stop and click safeguards.
LLARS_WindMousePath(startX, startY, targetX, targetY, runeScapeHwnd, ByRef failureDetail := "", motionMode := "point")
{
    failureDetail := ""
    dx := targetX - startX
    dy := targetY - startY
    distance := Sqrt((dx * dx) + (dy * dy))
    if (distance <= 2 || !runeScapeHwnd)
    {
        failureDetail := "Invalid movement distance or client window"
        return ""
    }

    VarSetCapacity(clientRect, 16, 0)
    if !DllCall("GetClientRect", "Ptr", runeScapeHwnd, "Ptr", &clientRect)
    {
        failureDetail := "Could not read RuneScape client bounds"
        return ""
    }
    width := NumGet(clientRect, 8, "Int")
    height := NumGet(clientRect, 12, "Int")
    if (width < 2 || height < 2 || targetX < 0 || targetY < 0 || targetX >= width || targetY >= height)
    {
        failureDetail := "Destination is outside the RuneScape client"
        return ""
    }

    ; The user's cursor may start elsewhere on the desktop after a long sleep.
    if !LLARS_AHI_ClientPointToScreen(0, 0, runeScapeHwnd, clientScreenX, clientScreenY)
    {
        failureDetail := "Could not convert client origin"
        return ""
    }
    SysGet, virtualLeft, 76
    SysGet, virtualTop, 77
    SysGet, virtualWidth, 78
    SysGet, virtualHeight, 79
    if (virtualWidth < 2 || virtualHeight < 2)
    {
        failureDetail := "Virtual desktop dimensions are unavailable"
        return ""
    }
    desktopMinX := virtualLeft - clientScreenX
    desktopMinY := virtualTop - clientScreenY
    desktopMaxX := virtualLeft + virtualWidth - 1 - clientScreenX
    desktopMaxY := virtualTop + virtualHeight - 1 - clientScreenY
    if (startX < desktopMinX || startX > desktopMaxX || startY < desktopMinY || startY > desktopMaxY)
    {
        failureDetail := "Starting cursor is outside the visible desktop"
        return ""
    }
    if (targetX < desktopMinX || targetX > desktopMaxX || targetY < desktopMinY || targetY > desktopMaxY)
    {
        failureDetail := "Destination is outside the visible desktop"
        return ""
    }
    startInsideClient := (startX >= 0 && startY >= 0 && startX < width && startY < height)
    boundMinX := startInsideClient ? Max(0, desktopMinX) : desktopMinX
    boundMinY := startInsideClient ? Max(0, desktopMinY) : desktopMinY
    boundMaxX := startInsideClient ? Min(width - 1, desktopMaxX) : desktopMaxX
    boundMaxY := startInsideClient ? Min(height - 1, desktopMaxY) : desktopMaxY

    isDrag := (motionMode = "drag")
    axisX := dx / distance
    axisY := dy / distance
    sideX := -axisY
    sideY := axisX
    ; Give each reach a distinct bounded curvature character instead of
    ; repeating shallow, similarly shaped strokes at every distance.
    ; Correlated wind varies inside that reach; the corridor still narrows
    ; near the exact destination and held dragging remains more restrained.
    shapeCharacter := 0.72 + (0.56 * LLARS_RandomUnit())
    maxLateral := (isDrag ? Min(20.0, 2.5 + distance * 0.0066) : Min(27.0, 3.0 + distance * 0.008)) * shapeCharacter
    windPower := (isDrag ? 1.40 : 1.48) * Min(1.0, distance / 75.0) * Max(0.94, shapeCharacter)
    maxSpeed := 17.0 + Min(6.0, distance / 280.0)
    stepLimit := Min(1200, Ceil(distance / 2.3) + 230)

    points := [{x:startX, y:startY}]
    ; Arc-length values let playback pace an unevenly spaced physics path
    ; by actual traveled distance, without changing any of its coordinates.
    arcLengths := [0.0]
    pathLength := 0.0
    x := startX + 0.0
    y := startY + 0.0
    velocityX := 0.0
    velocityY := 0.0
    windX := 0.0
    windY := 0.0
    slowWindX := 0.0
    slowWindY := 0.0
    ; Every reach has a fixed wind character, while the force still evolves
    ; on every physics update. Avoid holding a single gust for 3-22 steps.
    localNoise := windPower * (0.47 + (0.26 * LLARS_RandomUnit()))
    ; Reduce long-memory lateral drift; retain local variation within each reach.
    slowNoise := windPower * (0.105 + (0.095 * LLARS_RandomUnit()))
    ; Two different wind memories evolve on every physics step. Wind shapes
    ; the curve; the corridor is a safety bound, not an authored spline.

    Loop, %stepLimit%
    {
        toX := targetX - x
        toY := targetY - y
        remaining := Sqrt((toX * toX) + (toY * toY))
        if (remaining <= 1.5)
            break

        progressAlong := ((x - startX) * axisX) + ((y - startY) * axisY)
        lateralOffset := ((x - startX) * sideX) + ((y - startY) * sideY)
        ; A smoothly narrowing corridor suppresses end-of-stroke hooks. It
        ; influences velocity rather than cutting the visual path at a border.
        corridorFade := Min(1.0, Max(0.0, progressAlong / 100.0), Max(0.0, (distance - progressAlong) / 190.0))
        corridor := Max(1.2, maxLateral * corridorFade)

        ; Keep the last approach oriented toward the real pixel. Do not orbit,
        ; overshoot, or snap at the end of a held drag or ordinary movement.
        if (remaining <= 30.0)
        {
            settleFraction := Min(0.55, Max(0.25, remaining / 95.0))
            nextX := x + (toX * settleFraction)
            nextY := y + (toY * settleFraction)
        }
        else
        {
            edgeDistance := Min(x - boundMinX, y - boundMinY, boundMaxX - x, boundMaxY - y)
            edgeFade := Min(1.0, Max(0.0, edgeDistance / 16.0))
            targetFade := Min(1.0, Max(0.0, (remaining - 25.0) / 80.0))
            ; Strongest wind through the middle, quieter at both ends.
            ; This scales forces, not positions, so there is no authored curve.
            startStrength := Min(1.0, Max(0.0, progressAlong / 260.0))
            endStrength := Min(1.0, Max(0.0, (remaining - 95.0) / 260.0))
            windEnvelope := 0.48 + (0.52 * Min(startStrength, endStrength))
            noiseFade := edgeFade * targetFade * windEnvelope
            ; A shorter-memory local acceleration and a weaker long-memory
            ; drift evolve independently, with per-reach random amplitudes.
            slowWindX := (slowWindX * 0.86) + (((2 * LLARS_RandomUnit()) - 1) * slowNoise * noiseFade)
            slowWindY := (slowWindY * 0.86) + (((2 * LLARS_RandomUnit()) - 1) * slowNoise * noiseFade)
            windX := (windX * 0.62) + (((2 * LLARS_RandomUnit()) - 1) * localNoise * noiseFade)
            windY := (windY * 0.62) + (((2 * LLARS_RandomUnit()) - 1) * localNoise * noiseFade)
            gravity := 2.85 + Min(0.55, remaining / 1650.0)
            velocityX := (velocityX * 0.82) + (gravity * toX / remaining) + windX + slowWindX
            velocityY := (velocityY * 0.82) + (gravity * toY / remaining) + windY + slowWindY
            ; Natural wind/momentum carries mid-path curvature; restore gently
            ; only near corridor edges, with strong endpoint correction intact.
            sideVelocity := velocityX * sideX + velocityY * sideY
            if (remaining < 215.0)
            {
                ; Keep the terminal settle controlled near the exact target pixel.
                spring := 0.11
                sideDamping := 0.67
                tetherOffset := lateralOffset * 0.76
            }
            else
            {
                ; Light lateral restoring force throughout the reach limits
                ; prolonged sideways waves; strengthen it only near the edge.
                freeRadius := corridor * 0.72
                edgeRatio := Min(1.0, Max(0.0, (Abs(lateralOffset) - freeRadius) / Max(1.0, corridor - freeRadius)))
                spring := 0.030 + (0.075 * edgeRatio)
                sideDamping := (isDrag ? 0.86 : 0.89) - (0.13 * edgeRatio)
                tetherOffset := lateralOffset
                if (Abs(lateralOffset) > freeRadius)
                    tetherOffset += (lateralOffset < 0 ? -1 : 1) * (Abs(lateralOffset) - freeRadius) * 0.45
            }
            dampedSideVelocity := (sideVelocity * sideDamping) - (tetherOffset * spring)
            if (lateralOffset >= corridor && dampedSideVelocity > 0)
                dampedSideVelocity *= 0.25
            else if (lateralOffset <= -corridor && dampedSideVelocity < 0)
                dampedSideVelocity *= 0.25
            velocityX += (dampedSideVelocity - sideVelocity) * sideX
            velocityY += (dampedSideVelocity - sideVelocity) * sideY
            ; No backward loops while drawing a stroke. This also keeps the
            ; default movement from orbiting as the target approaches.
            forwardSpeed := velocityX * axisX + velocityY * axisY
            if (forwardSpeed < 0.58)
            {
                velocityX += (0.58 - forwardSpeed) * axisX
                velocityY += (0.58 - forwardSpeed) * axisY
            }
            speed := Sqrt((velocityX * velocityX) + (velocityY * velocityY))
            if (speed > maxSpeed)
            {
                velocityX *= maxSpeed / speed
                velocityY *= maxSpeed / speed
            }
            nextX := x + velocityX
            nextY := y + velocityY
        }

        nextX := Min(boundMaxX, Max(boundMinX, nextX))
        nextY := Min(boundMaxY, Max(boundMinY, nextY))
        segmentX := nextX - x
        segmentY := nextY - y
        segmentLength := Sqrt((segmentX * segmentX) + (segmentY * segmentY))
        if (segmentLength > 0.02)
        {
            pathLength += segmentLength
            points.Push({x:nextX, y:nextY})
            arcLengths.Push(pathLength)
            x := nextX
            y := nextY
        }
    }

    finalDx := targetX - x
    finalDy := targetY - y
    finalDistance := Sqrt((finalDx * finalDx) + (finalDy * finalDy))
    if (finalDistance > 2.8)
    {
        failureDetail := "Wind movement failed to converge within its bounded step limit"
        return ""
    }
    if (finalDistance > 0)
    {
        pathLength += finalDistance
        points.Push({x:targetX, y:targetY})
        arcLengths.Push(pathLength)
    }
    ; Gently average lateral bends using neighbouring physics points.
    ; Keep each point's forward position and both endpoints unchanged, so
    ; playback still uses the same reach and exact target coordinates.
    pointCount := points.Length()
    if (pointCount >= 6 && distance >= 55.0)
    {
        roundedPath := [points[1]]
        Loop, % pointCount - 2
        {
            index := A_Index + 1
            previousPoint := points[index - 1]
            currentPoint := points[index]
            nextPoint := points[index + 1]
            previousSide := ((previousPoint.x - startX) * sideX) + ((previousPoint.y - startY) * sideY)
            currentSide := ((currentPoint.x - startX) * sideX) + ((currentPoint.y - startY) * sideY)
            nextSide := ((nextPoint.x - startX) * sideX) + ((nextPoint.y - startY) * sideY)
            endFade := Min(1.0, (index - 1) / 4.0, (pointCount - index) / 6.0)
            blend := (isDrag ? 0.40 : 0.52) * endFade
            sideChange := (((previousSide + nextSide) * 0.5) - currentSide) * blend
            correctedX := Min(boundMaxX, Max(boundMinX, currentPoint.x + sideChange * sideX))
            correctedY := Min(boundMaxY, Max(boundMinY, currentPoint.y + sideChange * sideY))
            roundedPath.Push({x:correctedX, y:correctedY})
        }
        roundedPath.Push(points[pointCount])
        points := roundedPath
        ; Finish with a short, gentle five-point lateral filter to soften
        ; small curvature changes without flattening the larger wind bends.
        ; Keep longitudinal positions and both endpoints exactly as generated.
        if (pointCount >= 9 && distance >= 95.0)
        {
            finishedPath := [points[1], points[2]]
            Loop, % pointCount - 4
            {
                index := A_Index + 2
                beforeFar := points[index - 2]
                beforeNear := points[index - 1]
                currentPoint := points[index]
                afterNear := points[index + 1]
                afterFar := points[index + 2]
                beforeFarSide := ((beforeFar.x - startX) * sideX) + ((beforeFar.y - startY) * sideY)
                beforeNearSide := ((beforeNear.x - startX) * sideX) + ((beforeNear.y - startY) * sideY)
                currentSide := ((currentPoint.x - startX) * sideX) + ((currentPoint.y - startY) * sideY)
                afterNearSide := ((afterNear.x - startX) * sideX) + ((afterNear.y - startY) * sideY)
                afterFarSide := ((afterFar.x - startX) * sideX) + ((afterFar.y - startY) * sideY)
                smoothSide := (beforeFarSide + (4.0 * beforeNearSide) + (6.0 * currentSide) + (4.0 * afterNearSide) + afterFarSide) / 16.0
                endFade := Min(1.0, (index - 1) / 6.0, (pointCount - index) / 8.0)
                blend := (isDrag ? 0.44 : 0.54) * endFade
                sideChange := Max(-0.95, Min(0.95, (smoothSide - currentSide) * blend))
                correctedX := Min(boundMaxX, Max(boundMinX, currentPoint.x + sideChange * sideX))
                correctedY := Min(boundMaxY, Max(boundMinY, currentPoint.y + sideChange * sideY))
                finishedPath.Push({x:correctedX, y:correctedY})
            }
            finishedPath.Push(points[pointCount - 1])
            finishedPath.Push(points[pointCount])
            points := finishedPath
        }
        ; Recompute arc lengths once after all lateral shaping, so the
        ; distance-based playback clock follows the final stored geometry.
        arcLengths := [0.0]
        pathLength := 0.0
        previousPoint := points[1]
        for pointIndex, currentPoint in points
        {
            if (pointIndex = 1)
                continue
            deltaX := currentPoint.x - previousPoint.x
            deltaY := currentPoint.y - previousPoint.y
            pathLength += Sqrt((deltaX * deltaX) + (deltaY * deltaY))
            arcLengths.Push(pathLength)
            previousPoint := currentPoint
        }
    }
    ; For short-to-medium point reaches, the last-30px settle and the
    ; long-reach wind fade can leave almost no pixel-visible curvature.
    ; Give these movements a small, per-reach asymmetric lateral component
    ; that vanishes at the exact endpoints, remains full through 205px, and
    ; fades out by 350px. Do not modify held-button drag geometry.
    if (!isDrag && distance < 350.0 && pointCount >= 3)
    {
        shortFade := Min(1.0, Max(0.0, (350.0 - distance) / 145.0))
        shortAmplitude := Min(6.4, 0.65 + (distance * 0.075)) * shortFade
            * (0.52 + (0.75 * LLARS_RandomUnit()))
        shortDirection := (LLARS_RandomUnit() < 0.50) ? -1.0 : 1.0
        earlyScale := 0.75 + (0.50 * LLARS_RandomUnit())
        lateScale := 0.75 + (0.50 * LLARS_RandomUnit())
        ; Occasional smaller opposite-side correction; not every short
        ; movement is forced to have the same one-sided arc.
        if (LLARS_RandomUnit() < 0.12)
            lateScale := -(0.30 + (0.25 * LLARS_RandomUnit()))
        shortCurvedPoints := [points[1]]
        Loop, % pointCount - 2
        {
            index := A_Index + 1
            currentPoint := points[index]
            along := ((currentPoint.x - startX) * axisX) + ((currentPoint.y - startY) * axisY)
            progress := Min(1.0, Max(0.0, along / distance))
            rest := 1.0 - progress
            ; Two independent, smoothly joined early/late bend weights.
            ; Their derivatives are finite and the offsets vanish at t=0,1.
            earlyWeight := 3.375 * progress * rest * rest
            lateWeight := 3.375 * progress * progress * rest
            sideShift := shortDirection * shortAmplitude
                * ((earlyScale * earlyWeight) + (lateScale * lateWeight))
            ; Reduce the perpendicular offset BEFORE applying it at an
            ; edge. Per-axis clipping could otherwise alter forward travel.
            shiftSign := (sideShift < 0) ? -1.0 : 1.0
            signedSideX := sideX * shiftSign
            signedSideY := sideY * shiftSign
            availableSide := 1000000.0
            if (signedSideX > 0.000001)
                availableSide := Min(availableSide, (boundMaxX - currentPoint.x) / signedSideX)
            else if (signedSideX < -0.000001)
                availableSide := Min(availableSide, (currentPoint.x - boundMinX) / -signedSideX)
            if (signedSideY > 0.000001)
                availableSide := Min(availableSide, (boundMaxY - currentPoint.y) / signedSideY)
            else if (signedSideY < -0.000001)
                availableSide := Min(availableSide, (currentPoint.y - boundMinY) / -signedSideY)
            sideShift := shiftSign * Min(Abs(sideShift), Max(0.0, availableSide))
            curvedX := Min(boundMaxX, Max(boundMinX, currentPoint.x + (sideShift * sideX)))
            curvedY := Min(boundMaxY, Max(boundMinY, currentPoint.y + (sideShift * sideY)))
            shortCurvedPoints.Push({x:curvedX, y:curvedY})
        }
        shortCurvedPoints.Push(points[pointCount])
        points := shortCurvedPoints
        ; Playback samples arc length, so use the final, shaped geometry.
        arcLengths := [0.0]
        pathLength := 0.0
        previousPoint := points[1]
        for pointIndex, currentPoint in points
        {
            if (pointIndex = 1)
                continue
            deltaX := currentPoint.x - previousPoint.x
            deltaY := currentPoint.y - previousPoint.y
            pathLength += Sqrt((deltaX * deltaX) + (deltaY * deltaY))
            arcLengths.Push(pathLength)
            previousPoint := currentPoint
        }
    }
    if (pathLength < distance * 0.95 || pathLength > distance * 1.90 || points.Length() < 2)
    {
        failureDetail := "Wind movement exceeded the allowed path envelope"
        return ""
    }
    return {points:points, totalLength:pathLength, arcLengths:arcLengths}
}

; Held-button dragging uses the tighter corridor and does not perform the
; click-specific intentional near miss or terminal click verification.
LLARS_WindMouseDragPath(startX, startY, targetX, targetY, clientHwnd, ByRef failureDetail := "")
{
    return LLARS_WindMousePath(startX, startY, targetX, targetY, clientHwnd, failureDetail, "drag")
}

; Blend minimum-jerk timing with a small amount of cubic ease for short
; reaches. An asymmetric time warp gives each stroke a controlled pace,
; while both endpoints retain zero first derivative. The generated wind
; trajectory itself is not replaced by an artificial spline.
LLARS_WindMouseSmoothProgress(t, timingExponent := 1.0, paceBlend := 0.60)
{
    if (t <= 0)
        return 0.0
    if (t >= 1)
        return 1.0
    skew := Min(0.18, Max(-0.18, (1.0 - timingExponent) * 0.38))
    u := t + (skew * t * (1.0 - t))
    u := Min(1.0, Max(0.0, u))
    minimumJerk := (u ** 3) * (10.0 + u * (-15.0 + 6.0 * u))
    cubicEase := (u ** 2) * (3.0 - 2.0 * u)
    jerkWeight := Min(0.96, Max(0.72, 0.67 + (0.34 * paceBlend)))
    return (minimumJerk * jerkWeight) + (cubicEase * (1.0 - jerkWeight))
}

; Travel equal distances along the wind-generated path for equal increments
; of smoothed progress. Geometry stays wind-driven, while timing is no longer
; distorted by the variable length of the physics solver's individual steps.
; A binary search keeps long paths inexpensive even with many cursor updates.
LLARS_WindMousePlaybackPoint(trajectory, slot, totalSlots, timingExponent := 1.0, paceBlend := 0.60)
{
    if (!IsObject(trajectory) || !IsObject(trajectory.points))
        return ""
    rawSteps := trajectory.points.Length() - 1
    if (rawSteps < 1 || totalSlots < 1 || slot < 1 || slot > totalSlots)
        return ""
    if (slot = totalSlots)
        return trajectory.points[rawSteps + 1]
    progress := LLARS_WindMouseSmoothProgress(slot / totalSlots, timingExponent, paceBlend)
    if (IsObject(trajectory.arcLengths) && trajectory.arcLengths.Length() = rawSteps + 1
        && trajectory.totalLength > 0)
    {
        desiredDistance := progress * trajectory.totalLength
        low := 1
        high := rawSteps
        while (low < high)
        {
            middle := Floor((low + high) / 2)
            if (trajectory.arcLengths[middle + 1] < desiredDistance)
                low := middle + 1
            else
                high := middle
        }
        firstIndex := low
        lengthA := trajectory.arcLengths[firstIndex]
        segmentLength := trajectory.arcLengths[firstIndex + 1] - lengthA
        fraction := segmentLength > 0 ? (desiredDistance - lengthA) / segmentLength : 0.0
    }
    else
    {
        ; Support older in-memory path objects that do not expose arc length.
        position := progress * rawSteps
        firstIndex := Min(rawSteps, Floor(position) + 1)
        fraction := position - (firstIndex - 1)
    }
    fraction := Min(1.0, Max(0.0, fraction))
    pointA := trajectory.points[firstIndex]
    pointB := trajectory.points[firstIndex + 1]
    if (!IsObject(pointA) || !IsObject(pointB))
        return ""
    return {x:Round(pointA.x + ((pointB.x - pointA.x) * fraction))
        , y:Round(pointA.y + ((pointB.y - pointA.y) * fraction))}
}

; Ensure a planned movement has room for safe, evenly spaced cursor updates.
; This is a lower bound, not a guarantee: the validated playback planner still
; checks actual maximum step size before any AHI input is dispatched.
LLARS_WindMouseFeasibleDuration(trajectory, distance, requestedDuration, durationCap := 2700)
{
    if (!IsObject(trajectory) || trajectory.totalLength <= 0)
        return requestedDuration
    maxJump := Min(28.0, 12.0 + (distance / 180.0))
    ; A minimum-jerk stroke has a higher central speed than linear playback.
    neededSlots := Ceil((trajectory.totalLength / maxJump) * 2.05) + 2
    requiredMs := 6 * neededSlots
    return Min(durationCap, Max(requestedDuration, requiredMs))
}

; The normal travel allowance accounts for individual cursor updates and
; Windows scheduling. A separate progress-aware ceiling permits extra time
; only while the physical cursor continues to show recent movement.
LLARS_WindMouseTravelDeadline(duration, pointCount, reserveMs := 0)
{
    duration := Max(0, Round(duration))
    pointCount := Max(1, Round(pointCount))
    reserveMs := Max(0, Round(reserveMs))
    ; Keep room for exact endpoint verification and optional aim correction.
    ; The per-point allowance accounts for normal input/scheduler delays;
    ; it does not add a delay or guarantee input delivery on a slow system.
    available := Max(500, 2950 - reserveMs)
    pointAllowance := Round((pointCount * 24.0) + 140)
    return Min(available, Max(500, duration + 450, pointAllowance))
}

; A slow-but-moving cursor may continue beyond its initial allowance, but
; never beyond 4.45 seconds including time reserved for final positioning.
; This is a maximum for ONE attempt, not permission to send a stale click.
LLARS_WindMouseProgressLimit(normalLimit, reserveMs := 0)
{
    normalLimit := Max(500, Round(normalLimit))
    reserveMs := Max(0, Round(reserveMs))
    return Max(normalLimit, Min(4450 - reserveMs, normalLimit + 1400))
}

; A successful input call does not prove that the mouse physically moved.
; Only recent measured cursor movement can justify extending the deadline.
; A frozen cursor therefore fails and goes through the existing safe retry.
LLARS_WindMouseWithinProgressLimit(startTime, normalLimit, maxLimit, lastPhysicalProgressAt, ByRef reason := "")
{
    reason := ""
    elapsed := LLARS_NowMS() - startTime
    if (elapsed < normalLimit)
        return true
    if (elapsed >= maxLimit)
    {
        reason := "Playback: Mouse movement reached its overall safety time limit"
        return false
    }
    if ((LLARS_NowMS() - lastPhysicalProgressAt) >= 650)
    {
        reason := "Playback: The cursor stopped making progress for more than half a second"
        return false
    }
    return true
}

; Observe the physical pointer, not the number of planned or dispatched
; points. Tolerate 2px rounding noise. The regular interference guard runs
; before this observer so another user's cursor movement cannot authorize
; an unsafe click; final exact-target verification is still mandatory.
LLARS_WindMouseRecordCursorProgress(runeScapeHwnd, ByRef lastX, ByRef lastY, ByRef lastProgressAt)
{
    if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, currentX, currentY)
        return false
    if (Abs(currentX - lastX) > 2 || Abs(currentY - lastY) > 2)
        lastProgressAt := LLARS_NowMS()
    lastX := currentX
    lastY := currentY
    return true
}

; A user pause is a voluntary handoff, not a movement-system failure.
; Never resume cursor control until the run is explicitly unpaused.
LLARS_WindMouseRunReady(runBound)
{
    global LLARS_RUNNING, LLARS_PAUSED
    if (!runBound)
        return true
    while (LLARS_RUNNING && LLARS_PAUSED)
        Sleep, 100
    return LLARS_RUNNING
}

; Detect unexpected physical cursor movement independently of the planned
; AHI points. A short second sample avoids treating a delayed driver update
; as definite human input. Never dispatch the next planned point on a mismatch.
LLARS_WindMouseCursorInterrupted(runeScapeHwnd, expectedX, expectedY, tolerance := 10)
{
    if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, actualX, actualY)
        return true
    if (Abs(actualX - expectedX) <= tolerance && Abs(actualY - expectedY) <= tolerance)
        return false
    Sleep, 25
    if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, actualX, actualY)
        return true
    return (Abs(actualX - expectedX) > tolerance || Abs(actualY - expectedY) > tolerance)
}

; Wait passively for the mouse to become quiet. During a user handoff no
; LLARS cursor updates or clicks are sent. The window target and Stop/Pause
; safety checks remain in effect while LLARS waits.
LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound := false, quietMs := 450)
{
    global LLARS_RUNNING, LLARS_PAUSED
    lastX := ""
    lastY := ""
    lastChange := LLARS_NowMS()
    waitBegin := lastChange
    quietMs := Max(300, Min(2000, Round(quietMs)))
    announced := false
    Loop
    {
        if (runBound && !LLARS_RUNNING)
            return false
        if (runBound && LLARS_PAUSED)
        {
            Sleep, 100
            lastChange := LLARS_NowMS()
            continue
        }
        if (!DllCall("user32\IsWindow", "Ptr", runeScapeHwnd) || !LLARS_IsRuneScapeWindow(runeScapeHwnd))
            return false
        if (DllCall("GetForegroundWindow", "Ptr") != runeScapeHwnd)
        {
            if (!runBound || !IsFunc("LLARS_WaitForRuneScape") || !LLARS_WaitForRuneScape("Mouse movement waiting for user"))
                return false
            lastX := ""
            lastY := ""
            lastChange := LLARS_NowMS()
            continue
        }
        if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, currentX, currentY)
            return false
        now := LLARS_NowMS()
        if (lastX = "" || Abs(currentX - lastX) > 2 || Abs(currentY - lastY) > 2)
            lastChange := now
        else if (now - lastChange >= quietMs)
        {
            LLARS_DeveloperAction("Mouse movement resumed || Cursor is steady; planning a new route from its current position")
            return true
        }
        lastX := currentX, lastY := currentY
        if (!announced && now - waitBegin >= 3000)
        {
            LLARS_DeveloperAction("Mouse movement waiting || Cursor is still being used; LLARS is not moving or clicking until it settles")
            announced := true
        }
        Sleep, 75
    }
}

; Nonurgent cursor actions wait for the user's mouse to settle. A due
; script click instead takes a fresh physical cursor reading and starts its
; safe movement promptly. It does not bypass focus, pause or click checks.
LLARS_WindMouseStartWhenQuiet(runeScapeHwnd, runBound := false, prioritizeAction := false)
{
    if (prioritizeAction)
        return LLARS_WindMouseRunReady(runBound)
    if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, firstX, firstY)
        return false
    Sleep, 65
    if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, secondX, secondY)
        return false
    if (Abs(firstX-secondX) <= 4 && Abs(firstY-secondY) <= 4)
        return true
    LLARS_DeveloperAction("Mouse movement waiting || Mouse activity detected before the movement started")
    return LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 1000)
}

; Construct a sequence of actual contiguous cursor updates before moving. Unlike
; wall-clock catch-up, an overdue frame can never skip across the simulated path.
; If this route cannot be sent within a reasonable point budget, fail closed.
LLARS_WindMouseSafePlaybackPlan(trajectory, distance, duration, exponent, paceBlend, ByRef failureDetail := "")
{
    failureDetail := ""
    if (!IsObject(trajectory) || !IsObject(trajectory.points) || trajectory.totalLength <= 0)
    {
        failureDetail := "The trajectory has no usable movement points"
        return ""
    }
    ; Keep the bounded global step limit as the safe fallback. Only
    ; subdivide the final ~34px if the duration permits extra updates.
    maxJump := Min(28.0, 12.0 + (distance / 180.0))
    maxSlots := Min(340, Max(6, Floor(duration / 6.0)))
    slots := Max(6, Ceil(trajectory.totalLength / (maxJump * 0.72)))
    if (slots > maxSlots)
    {
        failureDetail := "The requested duration is too short for safe cursor steps"
        return ""
    }
    finalPoint := trajectory.points[trajectory.points.Length()]

    Loop, 9
    {
        basePoints := []
        previousX := trajectory.points[1].x
        previousY := trajectory.points[1].y
        largestJump := 0.0
        Loop, %slots%
        {
            position := LLARS_WindMousePlaybackPoint(trajectory, A_Index, slots, exponent, paceBlend)
            if !IsObject(position)
            {
                failureDetail := "Could not sample the trajectory"
                return ""
            }
            stepX := position.x - previousX
            stepY := position.y - previousY
            stepDistance := Sqrt((stepX * stepX) + (stepY * stepY))
            largestJump := Max(largestJump, stepDistance)
            basePoints.Push(position)
            previousX := position.x
            previousY := position.y
        }
        if (largestJump <= maxJump)
        {
            if (duration < 240)
                return {points:basePoints, slots:basePoints.Length(), maxJump:maxJump, largestJump:largestJump, terminalRefined:false}
            refined := []
            previousX := trajectory.points[1].x
            previousY := trajectory.points[1].y
            refinedLargest := 0.0
            refinedTailLargest := 0.0
            for _, position in basePoints
            {
                segmentX := position.x - previousX
                segmentY := position.y - previousY
                segmentDistance := Sqrt((segmentX * segmentX) + (segmentY * segmentY))
                beforeDist := Sqrt(((finalPoint.x - previousX) ** 2) + ((finalPoint.y - previousY) ** 2))
                afterDist := Sqrt(((finalPoint.x - position.x) ** 2) + ((finalPoint.y - position.y) ** 2))
                tailStep := (Min(beforeDist, afterDist) <= 34)
                pieces := tailStep ? Max(1, Ceil(segmentDistance / 2.6)) : 1
                segmentStartX := previousX
                segmentStartY := previousY
                Loop, %pieces%
                {
                    fraction := A_Index / pieces
                    nextX := Round(segmentStartX + (segmentX * fraction))
                    nextY := Round(segmentStartY + (segmentY * fraction))
                    stepX := nextX - previousX
                    stepY := nextY - previousY
                    stepDistance := Sqrt((stepX * stepX) + (stepY * stepY))
                    if (stepDistance <= 0)
                        continue
                    refinedLargest := Max(refinedLargest, stepDistance)
                    if (tailStep)
                        refinedTailLargest := Max(refinedTailLargest, stepDistance)
                    refined.Push({x:nextX, y:nextY})
                    previousX := nextX
                    previousY := nextY
                }
            }
            if (refined.Length() > 0 && refined.Length() <= maxSlots
                && refinedLargest <= maxJump && refinedTailLargest <= 4.5)
                return {points:refined, slots:refined.Length(), maxJump:maxJump, largestJump:refinedLargest
                    , largestTerminalJump:refinedTailLargest, terminalRefined:true}
            ; Never reject a valid path just because its
            ; duration had insufficient room for additional terminal points.
            return {points:basePoints, slots:basePoints.Length(), maxJump:maxJump, largestJump:largestJump, terminalRefined:false}
        }
        slots := Max(slots + 1, Ceil(slots * (largestJump / maxJump) * 1.10))
        if (slots > maxSlots)
            break
    }
    failureDetail := "The safe playback point budget could not bound every cursor step"
    return ""
}

; Optional, read-only Developer Mode path observer. This module also loads in
; contexts without the GUI labels, so do not call a Labels-only function by name.
; The observer cannot affect any movement return value or input transport.
LLARS_DeveloperPathBeginSafe(hwnd, x, y)
{
    global LLARS_DeveloperTrailEnabled, DeveloperGuiHwnd
    static callback := ""
    if (!LLARS_DeveloperTrailEnabled || !DeveloperGuiHwnd)
        return
    if !IsObject(callback)
    {
        if (!IsFunc("LLARS_DeveloperTrailBegin"))
            return
        callback := Func("LLARS_DeveloperTrailBegin")
    }
    try callback.Call(hwnd, x, y)
}

LLARS_DeveloperPathPointSafe(x, y, hwnd)
{
    global LLARS_DeveloperTrailEnabled, DeveloperGuiHwnd
    static callback := ""
    if (!LLARS_DeveloperTrailEnabled || !DeveloperGuiHwnd)
        return
    if !IsObject(callback)
    {
        if (!IsFunc("LLARS_DeveloperTrailPoint"))
            return
        callback := Func("LLARS_DeveloperTrailPoint")
    }
    try callback.Call(x, y, hwnd)
}

; Draw a read-only mouse path only AFTER a complete, verified movement.
; The shared Launcher can load Core without Labels, so always call dynamically.
LLARS_DeveloperPathCommitSafe(hwnd)
{
    global LLARS_DeveloperTrailEnabled, DeveloperGuiHwnd
    static callback := ""
    if (!LLARS_DeveloperTrailEnabled || !DeveloperGuiHwnd)
        return
    if !IsObject(callback)
    {
        if (!IsFunc("LLARS_DeveloperTrailCommit"))
            return
        callback := Func("LLARS_DeveloperTrailCommit")
    }
    try callback.Call(hwnd)
}

; Anti-AFK has no click. A movement may have already sent numerous successful
; transport points before the final progress/focus/settle guard rejects it.
; Show those points as a PARTIAL path instead of silently discarding them.
; The optional Labels callback cannot change movement success or retries.
LLARS_DeveloperPathAntiAFKFinishSafe(hwnd, startX, startY, lastX, lastY, completed)
{
    global LLARS_DeveloperTrailEnabled, DeveloperGuiHwnd
    static callback := ""
    if (!LLARS_DeveloperTrailEnabled || !DeveloperGuiHwnd)
        return
    if !IsObject(callback)
    {
        if (!IsFunc("LLARS_DeveloperTrailFinishAntiAFK"))
            return
        callback := Func("LLARS_DeveloperTrailFinishAntiAFK")
    }
    try callback.Call(hwnd, startX, startY, lastX, lastY, completed)
    catch e
        LLARS_DeveloperAction("Mouse path overlay || Anti-AFK trace callback failed || " . e.Message)
}

; The main path already arrives at the planned final pixel. Do not send a
; redundant absolute cursor jump after it. When a real AHI position differs
; by a few pixels or an intentional near miss is selected, approach the real
; target with small strictly forward correction steps and decreasing speed.
; If the pointer is unexpectedly far away, fail without sending a click.
LLARS_WindMouseGentleSettle(targetX, targetY, runeScapeHwnd, runBound, duration, deadlineAt, ByRef failureDetail := "", ByRef sentPoints := 0)
{
    failureDetail := ""
    sentPoints := 0
    if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, fromX, fromY)
    {
        failureDetail := "Could not read physical cursor before terminal settle"
        return false
    }
    dx := targetX - fromX
    dy := targetY - fromY
    distance := Sqrt((dx * dx) + (dy * dy))
    if (distance <= 0)
        return true
    if (distance > 24)
    {
        failureDetail := "Physical cursor moved too far from the intended destination"
        return false
    }
    ; More samples near the final pixel, with progressively smaller changes.
    ; Preflight the complete sequence before sending any corrective input.
    slots := Max(2, Ceil(distance / 1.6) + 2)
    positions := []
    priorX := fromX
    priorY := fromY
    Loop, %slots%
    {
        progress := A_Index / slots
        easedProgress := 1.0 - ((1.0 - progress) ** 2)
        nextX := Round(fromX + (dx * easedProgress))
        nextY := Round(fromY + (dy * easedProgress))
        deltaX := nextX - priorX
        deltaY := nextY - priorY
        stepDistance := Sqrt((deltaX * deltaX) + (deltaY * deltaY))
        if (stepDistance > 4.5)
        {
            failureDetail := "Terminal correction would jump too far"
            return false
        }
        if (stepDistance <= 0)
            continue
        positions.Push({x:nextX, y:nextY})
        priorX := nextX
        priorY := nextY
    }
    if (positions.Length() < 1 || priorX != targetX || priorY != targetY)
    {
        failureDetail := "Terminal correction could not reach the exact destination"
        return false
    }
    beginTime := LLARS_NowMS()
    Loop, % positions.Length()
    {
        if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
        {
            failureDetail := "Run stopped during terminal correction"
            return false
        }
        if !LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus during terminal correction", runeScapeHwnd)
        {
            failureDetail := "Game focus lost during terminal correction"
            return false
        }
        elapsed := LLARS_NowMS() - beginTime
        scheduledAt := Round(duration * A_Index / positions.Length())
        if (elapsed < scheduledAt)
        {
            waitMs := Min(15, scheduledAt - elapsed)
            if (waitMs > 0)
                Sleep, %waitMs%
        }
        if (LLARS_NowMS() >= deadlineAt)
        {
            failureDetail := "Terminal correction exceeded the active movement deadline"
            return false
        }
        position := positions[A_Index]
        if !LLARS_InputMouseMove(position.x, position.y, 0, runeScapeHwnd)
        {
            failureDetail := "AHI could not deliver a terminal correction point"
            return false
        }
        sentPoints++
        LLARS_DeveloperPathPointSafe(position.x, position.y, runeScapeHwnd)
        LLARS_NaturalMovementRefreshEstimate()
    }
    return true
}

; Deliberate near-miss selection for eligible longer movements. The pointer
; moves to this point without clicking; the caller must complete a separate
; short, direct correction and verify the exact real destination before input.
; Rejected/unsafe miss points simply use the ordinary exact-target movement.
LLARS_WindMouseChooseNearMiss(startX, startY, targetX, targetY, runeScapeHwnd, ByRef missX, ByRef missY)
{
    missX := targetX
    missY := targetY
    dx := targetX - startX
    dy := targetY - startY
    distance := Sqrt((dx * dx) + (dy * dy))
    if (distance < 65 || LLARS_RandomUnit() >= 0.18)
        return false
    if !DllCall("IsWindow", "Ptr", runeScapeHwnd)
        return false
    VarSetCapacity(clientRect, 16, 0)
    if !DllCall("GetClientRect", "Ptr", runeScapeHwnd, "Ptr", &clientRect)
        return false
    width := NumGet(clientRect, 8, "Int")
    height := NumGet(clientRect, 12, "Int")
    if (width < 2 || height < 2)
        return false

    forward := 2 + Floor(5 * LLARS_RandomUnit())
    lateral := 6 + Floor(8 * LLARS_RandomUnit())
    side := LLARS_RandomUnit() < 0.5 ? -1 : 1
    unitX := dx / distance
    unitY := dy / distance
    candidateX := targetX + Round((unitX * forward) - (unitY * lateral * side))
    candidateY := targetY + Round((unitY * forward) + (unitX * lateral * side))
    offsetX := candidateX - targetX
    offsetY := candidateY - targetY
    offsetDistance := Sqrt((offsetX * offsetX) + (offsetY * offsetY))
    if (offsetDistance < 4 || offsetDistance > 18)
        return false
    if (candidateX < 0 || candidateY < 0 || candidateX >= width || candidateY >= height)
        return false
    if !LLARS_AHI_ClientPointToScreen(candidateX, candidateY, runeScapeHwnd, screenX, screenY)
        return false
    SysGet, desktopLeft, 76
    SysGet, desktopTop, 77
    SysGet, desktopWidth, 78
    SysGet, desktopHeight, 79
    if (screenX < desktopLeft || screenY < desktopTop || screenX >= desktopLeft + desktopWidth || screenY >= desktopTop + desktopHeight)
        return false
    missX := candidateX
    missY := candidateY
    return true
}

; Compresses very long travel estimates gradually, instead of snapping every
; long reach to the same hard limit. Below the knee, original short-move
; durations are unchanged; the hard limit remains the final safety boundary.
LLARS_NaturalMovementSoftLimit(value)
{
    knee := 850.0
    if (value <= knee)
        return Round(value)
    ; The gradual asymptote is below the safety cap, leaving room for natural
    ; per-movement timing variation and input transport overhead.
    return Round(knee + (1750.0 * (1.0 - Exp((knee - value) / 2150.0))))
}

; Builds a bounded distance-aware timing profile for the wind path.
; The playback sampler blends minimum-jerk and cubic easing; individual paths
; retain correlated wind and the final position retains its exact check.
LLARS_NaturalMovementProfile(distance, stream := "NaturalClick", targetWidth := 0)
{
	if (distance < 0)
		distance := 0

	; Transport speed rises with distance without making long reaches too fast.
	preferredBallisticSpeed := 600 + (22 * Sqrt(distance))

	; Short corrections can still be brisk, but bias them slightly away from the fastest tail.
	distanceFactor := distance / 1800.0
	if (distanceFactor < 0)
		distanceFactor := 0
	if (distanceFactor > 1)
		distanceFactor := 1
	minimumSpeedMultiplier := 0.72
	maximumSpeedMultiplier := 1.18 - (0.24 * distanceFactor)
	speedShape := 1.12 + (1.45 * distanceFactor)
	speedRoll := LLARS_RandomUnit() ** speedShape
	speedMultiplier := minimumSpeedMultiplier + ((maximumSpeedMultiplier - minimumSpeedMultiplier) * speedRoll)
	ballisticSpeed := preferredBallisticSpeed * speedMultiplier

	; Vary travel and correction proportions so equal-distance moves do not share a pace.
	ballisticDistanceFraction := 0.89 + (LLARS_RandomUnit() * 0.06)
	ballisticTimeFraction := 0.55 + (LLARS_RandomUnit() * 0.11)
	timingJitter := 0.96 + (LLARS_RandomUnit() * 0.08)

	duration := Round((((distance * ballisticDistanceFraction) / ballisticSpeed) * 1000) / ballisticTimeFraction * timingJitter)

	; Slow medium/long reaches progressively while preserving per-call variation.
	distanceSlowdownFactor := (distance - 300) / 1500.0
	if (distanceSlowdownFactor < 0)
		distanceSlowdownFactor := 0
	if (distanceSlowdownFactor > 1)
		distanceSlowdownFactor := 1
	distanceSlowdownStrength := (0.62 * distanceSlowdownFactor) + (0.64 * (distanceSlowdownFactor ** 1.5))
	distanceSlowdownMultiplier := 1.12 + distanceSlowdownStrength
	duration := Round(duration * distanceSlowdownMultiplier)

	; Add small timing jitter so similar profiles do not end on repeated values.
	fineTimingRange := Round(duration * 0.025)
	if (fineTimingRange < 7)
		fineTimingRange := 7
	if (fineTimingRange > 43)
		fineTimingRange := 43
	fineTimingJitter := LLARS_HumanRandomInt(-fineTimingRange, fineTimingRange, stream . ".FineTiming", 10)
	duration += fineTimingJitter

    ; Target width is optional. Only apply a Fitts-style difficulty term when
    ; the caller actually knows a reliable clickable width, never by guessing
    ; dimensions from the target coordinate or the game window.
    if (targetWidth >= 4 && targetWidth <= 2000)
    {
        difficulty := Log(1.0 + distance / targetWidth) / Log(2.0)
        duration += Round(Max(-110, Min(240, (difficulty - 3.0) * 36.0)))
    }

    ; Keep distance-aware variability, using a continuous long-reach limit
    ; instead of setting every overlong duration to 2700ms.
    ; A second per-call roll ensures even very long reaches do not repeatedly
    ; select the same duration near the ceiling.
    longReachBlend := Min(1.0, Max(0.0, (distance - 650.0) / 1200.0))
    duration := LLARS_NaturalMovementSoftLimit(duration)
    if (longReachBlend > 0)
        duration += Round(longReachBlend * LLARS_HumanRandomInt(-155, 100, stream . ".LongReachTiming", 6))

    ; The planned movement duration is capped at 2700ms to leave room
    ; for input delivery and final target checks. This is not a fixed pace.
    ; The anti-AFK short move retains its more restrictive 1600ms cap.
	if (stream = "AntiAFKShortMove")
		durationCap := 1600
	else
		durationCap := 2700
    ; A few-pixel reach also needs a per-call duration: do not force every
    ; micro movement to the same 55ms floor. The <=2px exact-move path is
    ; intentionally separate and still uses direct cursor verification.
    if (distance < 25 && duration < 55)
        duration := LLARS_HumanRandomInt(55, 74, stream . ".MicroReachTiming", 6)
	if (duration < 55)
		duration := 55
	if (duration > durationCap)
		duration := durationCap
	duration := LLARS_HumanizeTimingEnding(duration, 55, durationCap, stream . ".Movement")

	; Keep meaningful timing bounds available without forcing the selected duration into fixed buckets or rounded-looking values.
	fastestBallisticSpeed := preferredBallisticSpeed * maximumSpeedMultiplier
	slowestBallisticSpeed := preferredBallisticSpeed * minimumSpeedMultiplier
	minimumDuration := Round((((distance * 0.89) / fastestBallisticSpeed) * 1000) / 0.66 * 0.96)
	maximumDuration := Round((((distance * 0.95) / slowestBallisticSpeed) * 1000) / 0.55 * 1.04)
	minimumDuration := LLARS_NaturalMovementSoftLimit(Round(minimumDuration * distanceSlowdownMultiplier))
	maximumDuration := LLARS_NaturalMovementSoftLimit(Round(maximumDuration * distanceSlowdownMultiplier))
    minimumDuration -= Round(155 * longReachBlend)
    maximumDuration += Round(100 * longReachBlend)
	if (minimumDuration < 55)
		minimumDuration := 55
	if (minimumDuration > durationCap)
		minimumDuration := durationCap
	if (maximumDuration > durationCap)
		maximumDuration := durationCap
    if (distance < 25)
        maximumDuration := Max(maximumDuration, 74)

    ; Retain the original per-movement pace variability as well as its
    ; distance-aware duration; use it for time-to-trajectory sampling only.
    timingExponentPercent := LLARS_HumanRandomInt(82, 118, stream . ".TimingCurve", 6)
    timingExponent := timingExponentPercent / 100.0
    paceBlend := 0.43 + (0.42 * Min(1.0, distance / 1200.0))
    return {duration:duration
        , minimumDuration:minimumDuration
        , maximumDuration:maximumDuration
        , timingExponent:timingExponent
        , paceBlend:paceBlend}
}

; Natural movement owns its cadence: block framework timers, remove MouseMove
; delay, use 1 ms timer resolution, then restore normal timing afterward.
LLARS_NaturalMovementTimingBegin()
{
	global LLARS_lhk5

	LLARS_EnableDeveloperHotkey(LLARS_lhk5)
	Thread, NoTimers, true
	SetMouseDelay, -1
	DllCall("winmm\timeBeginPeriod", "UInt", 1)
}

LLARS_NaturalMovementTimingEnd()
{
	DllCall("winmm\timeEndPeriod", "UInt", 1)
	SetMouseDelay, 10
	Thread, NoTimers, false
}

; Keeps RunCount estimates moving while natural mouse movement blocks timers.
LLARS_NaturalMovementRefreshEstimate()
{
	global LLARS_RUNNING, LLARS_SCRIPT_TYPE
	static lastUpdate := 0

	if (!LLARS_RUNNING || LLARS_SCRIPT_TYPE != "RunCount")
		return
	if ((LLARS_NowMS() - lastUpdate) < 200)
		return

	lastUpdate := LLARS_NowMS()
	if IsFunc("LLARS_UpdateEstimatedTimeNow")
		LLARS_UpdateEstimatedTimeNow()
}

; ================================================================
; |     REDCLICK VERIFICATION     -     REDCLICK VERIFICATION    |
; ================================================================
; RedClick uses the exact NaturalClick movement/click path, but verifies that
; RuneScape drew its red world-interaction X around the intended click point.
; Use this only for interactions that normally produce that red X.
;
; The solid red X is approximately 14 pixels across and is sampled near
; the click position during the immediate post-click verification window.
;
; Keep the verification area deliberately tight around the click so nearby red
; scenery/UI cannot satisfy the check.
LLARS_RedClickArmPresent(centerX, centerY, signX, signY, clientWidth, clientHeight)
{
	; The recorded X occupies only the immediate ~8 px around the click.
	if (signX < 0)
	{
		x1 := centerX - 8
		x2 := centerX - 1
	}
	else
	{
		x1 := centerX
		x2 := centerX + 7
	}

	if (signY < 0)
	{
		y1 := centerY - 8
		y2 := centerY - 1
	}
	else
	{
		y1 := centerY
		y2 := centerY + 7
	}

	if (x1 < 0)
		x1 := 0
	if (y1 < 0)
		y1 := 0
	if (x2 >= clientWidth)
		x2 := clientWidth - 1
	if (y2 >= clientHeight)
		y2 := clientHeight - 1
	if (x1 > x2 || y1 > y2)
		return false

	; Support the calibrated dark-red marker and the solid #FF0000
	; interaction X. Search only these two narrow color families,
	; inside the existing small arm quadrant (never generic red/pink).
	PixelSearch, redX, redY, %x1%, %y1%, %x2%, %y2%, 0x9C0906, 18, Fast RGB
	if (!ErrorLevel)
		return true
	PixelSearch, redX, redY, %x1%, %y1%, %x2%, %y2%, 0xFF0000, 18, Fast RGB
	return !ErrorLevel
}

LLARS_RedClickArmMask(centerX, centerY, runeScapeHwnd)
{
	if (!runeScapeHwnd || !DllCall("IsWindow", "Ptr", runeScapeHwnd))
		return 0

	VarSetCapacity(clientRect, 16, 0)
	if !DllCall("GetClientRect", "Ptr", runeScapeHwnd, "Ptr", &clientRect)
		return 0
	clientWidth := NumGet(clientRect, 8, "Int")
	clientHeight := NumGet(clientRect, 12, "Int")
	if (clientWidth < 2 || clientHeight < 2)
		return 0

	mask := 0
	if LLARS_RedClickArmPresent(centerX, centerY, -1, -1, clientWidth, clientHeight)
		mask := mask | 1 ; north-west
	if LLARS_RedClickArmPresent(centerX, centerY, 1, -1, clientWidth, clientHeight)
		mask := mask | 2 ; north-east
	if LLARS_RedClickArmPresent(centerX, centerY, -1, 1, clientWidth, clientHeight)
		mask := mask | 4 ; south-west
	if LLARS_RedClickArmPresent(centerX, centerY, 1, 1, clientWidth, clientHeight)
		mask := mask | 8 ; south-east
	return mask
}

LLARS_RedClickArmCount(mask)
{
	count := 0
	Loop, 4
	{
		bit := 1 << (A_Index - 1)
		if (mask & bit)
			count++
	}
	return count
}

LLARS_RedClickMaskLooksLikeX(mask)
{
	; The capture corpus showed all four arms every time. Requiring three arms
	; keeps a little tolerance for scaling/render variance while still proving
	; both diagonal axes are present.
	if (LLARS_RedClickArmCount(mask) < 3)
		return false
	if (!(mask & 9)) ; NW / SE axis
		return false
	if (!(mask & 6)) ; NE / SW axis
		return false
	return true
}

; Developer overlays are visual-only and must never become part of the
; captured game pixels used by RedX or context-menu verification.
; Returns -1 only if an overlay could not be removed safely.
LLARS_VerifiedClickPrepareCapture()
{
    LLARS_DeveloperCoordinateOverlayHideSafe()
    if !IsFunc("LLARS_DeveloperTrailSuspendForCapture")
        return 0
    callback := Func("LLARS_DeveloperTrailSuspendForCapture")
    try
        result := callback.Call()
    catch e
        return -1
    return result
}

LLARS_VerifiedClickFinishCapture(wasHidden)
{
    if (wasHidden != 1 || !IsFunc("LLARS_DeveloperTrailResumeAfterCapture"))
        return
    callback := Func("LLARS_DeveloperTrailResumeAfterCapture")
    try callback.Call(wasHidden)
}

LLARS_WaitForRedClickConfirmation(centerX, centerY, runeScapeHwnd, baselineMask := 0, timeoutMs := 520)
{
	startTick := LLARS_NowMS()
	consecutive := 0
	bestMask := 0
	bestArms := 0
	baselineLooksLikeX := LLARS_RedClickMaskLooksLikeX(baselineMask)
	baselineArms := LLARS_RedClickArmCount(baselineMask)

	Loop
	{
		if ((LLARS_NowMS() - startTick) > timeoutMs)
			break
		if (!DllCall("IsWindow", "Ptr", runeScapeHwnd) || WinExist("A") != runeScapeHwnd)
			return false

		mask := LLARS_RedClickArmMask(centerX, centerY, runeScapeHwnd)
		arms := LLARS_RedClickArmCount(mask)
		if (arms > bestArms)
		{
			bestArms := arms
			bestMask := mask
		}

		looksLikeX := LLARS_RedClickMaskLooksLikeX(mask)
		; Reject a pre-existing static red-X-like pattern. In normal use the
		; baseline is empty and the new 4-arm signature appears after the click.
		freshEvidence := !baselineLooksLikeX || (mask != baselineMask && arms >= baselineArms)

		if (looksLikeX && freshEvidence)
		{
			consecutive++
			if (consecutive >= 2)
			{
				LLARS_DeveloperAction("RedClick || Calibrated red X confirmed || Mask=" . mask . " || Arms=" . arms . " || " . (LLARS_NowMS() - startTick) . " ms")
				LLARS_DetectionRecord("RedClick", "Confirmed", arms, 3, "Mask=" . mask, false)
				return true
			}
		}
		else
		{
			consecutive := 0
		}

		Sleep, 16
	}

	if (baselineLooksLikeX)
		LLARS_DeveloperAction("RedClick || Verification inconclusive: red X was already present before click || BaselineMask=" . baselineMask . " || No fresh X observed")
	LLARS_DeveloperAction("RedClick || Calibrated red X not confirmed || BestMask=" . bestMask . " || BestArms=" . bestArms . " || BaselineMask=" . baselineMask . " || Timeout=" . timeoutMs . " ms")
	LLARS_DetectionRecord("RedClick", "Not confirmed", bestArms, 3, "BestMask=" . bestMask, false)
	return false
}

; Right-clicks do not create RuneScape's red interaction X. Verify them by
; confirming that a RuneScape context menu appears over/near the target.
LLARS_RightClickContextMenuVisible(centerX, centerY, runeScapeHwnd)
{
	if (!IsFunc("LLARS_ColorCaptureVisibleClient")
		|| !IsFunc("LLARS_ColorContextMenuOverlapsTarget")
		|| !IsFunc("LLARS_CreatorReleaseCapture"))
	{
		return -1
	}

	if (!runeScapeHwnd || !DllCall("IsWindow", "Ptr", runeScapeHwnd))
		return -1
	if (DllCall("GetForegroundWindow", "Ptr") != runeScapeHwnd)
		return -1

	VarSetCapacity(clientRect, 16, 0)
	if !DllCall("GetClientRect", "Ptr", runeScapeHwnd, "Ptr", &clientRect)
		return -1

	clientWidth := NumGet(clientRect, 8, "Int")
	clientHeight := NumGet(clientRect, 12, "Int")
	if (clientWidth <= 0 || clientHeight <= 0)
		return -1

	captureMethod := ""
	capture := LLARS_ColorCaptureVisibleClient(runeScapeHwnd, clientWidth, clientHeight, captureMethod)
	if !IsObject(capture)
		return -1

	visible := LLARS_ColorContextMenuOverlapsTarget(capture, centerX, centerY)
	LLARS_CreatorReleaseCapture(capture)
	return visible ? 1 : 0
}

LLARS_WaitForRightClickConfirmation(centerX, centerY, runeScapeHwnd, timeoutMs := 650)
{
	startTick := LLARS_NowMS()
	captureFailures := 0

	Loop
	{
		state := LLARS_RightClickContextMenuVisible(centerX, centerY, runeScapeHwnd)
		if (state = 1)
		{
			LLARS_DeveloperAction("RedClick || Right-click context menu confirmed || " . (LLARS_NowMS() - startTick) . " ms")
			LLARS_DetectionRecord("RightClick", "Confirmed", "", "", "Context menu", false)
			return true
		}
		if (state < 0)
			captureFailures++

		if ((LLARS_NowMS() - startTick) >= timeoutMs)
			break

		Sleep, 15
	}

	LLARS_DeveloperAction("RedClick || Right-click context menu not detected || CaptureFailures=" . captureFailures . " || Timeout=" . timeoutMs . " ms")
	LLARS_DetectionRecord("RightClick", "Not confirmed", "", "", "CaptureFailures=" . captureFailures, false)
	return false
}

LLARS_WaitForVerifiedClickConfirmation(centerX, centerY, button, runeScapeHwnd, redBaselineMask := 0)
{
	button := Trim(button)
	StringLower, button, button

	if (button = "right")
		return LLARS_WaitForRightClickConfirmation(centerX, centerY, runeScapeHwnd)

	return LLARS_WaitForRedClickConfirmation(centerX, centerY, runeScapeHwnd, redBaselineMask)
}

LLARS_StopRunTimersForMisclick()
{
	; Creator/API timers are tracked centrally. Legacy scripts also have a small
	; set of literal run timers, so stop those when their labels exist in the
	; currently loaded script. UI/developer watchdog timers are intentionally
	; left alone so the user can recover and start a new run normally.
	if IsFunc("LLARS_TimerStopAll")
		LLARS_TimerStopAll()

	runTimerLabels := ["Countdown", "UpdateCountdown", "UpdateEstimatedTime", "UpdateTime"
		, "CheckClicks", "CheckClicksPixel", "CheckColorClick", "CheckInventoryPixels"
		, "CheckPixel", "ResetCheck", "ColorSearchTick", "DivinationTick", "EternalTreeTick", "updatebob"]
	for _, labelName in runTimerLabels
	{
		if IsLabel(labelName)
			SetTimer, %labelName%, Off
	}
}

LLARS_AbortRunForMisclick(x, y, clickTarget := "")
{
	global LLARS_RUNNING, LLARS_PAUSED, LLARS_RunStartTick, LLARS_RunRuneScapeHwnd
	global LLARS_DeveloperKeyStates, LLARS_DeveloperControlKeyStates, LLARS_RUN_TYPE

	if (clickTarget = "")
		clickTarget := "verified world interaction"

	LLARS_DeveloperAction("RedClick Verification Failed || " . clickTarget . " || (" . x . ", " . y . ") || Run aborted")
	if IsFunc("LLARS_AHI_ReleaseAllInput")
		LLARS_AHI_ReleaseAllInput()
	LLARS_StopRunTimersForMisclick()

	LLARS_RUNNING := false
	LLARS_PAUSED := false
	LLARS_RunStartTick := 0
	LLARS_RunRuneScapeHwnd := 0
	LLARS_DeveloperKeyStates := {}
	LLARS_DeveloperControlKeyStates := {}
	LLARS_DeveloperCoordinateOverlayHideSafe()

	if IsFunc("EnableButton")
		EnableButton()
	if IsFunc("SetLLARSHOTKEYS")
		SetLLARSHOTKEYS("On")
	if IsFunc("LLARS_SetStatus")
		LLARS_SetStatus("Error", "Misclick detected")

	; TimerCount exists only on Timer-mode GUIs. RunCount/UntilDone scripts
	; must not touch it from the shared verified-click misclick halt path.
	; Keep this recovery-only GUI update from escaping into LLARS_RunCount's outer try/catch.
	if (LLARS_RUN_TYPE = "Timer")
	{
		try
			GuiControl,, TimerCount, Misclick
		catch
		{
		}
	}

	SoundBeep, 880, 180
	misclickWhat := "The expected RuneScape interaction confirmation was not detected.`nTarget: " . clickTarget . "`nCoordinate: (" . x . ", " . y . ")"
	LLARS_ReportError("LLARS Misclick Detected", misclickWhat
		, "Stopped this run, stopped run timers, and released LLARS-held input."
		, "Check RuneScape and start the run again when ready."
		, "Target=" . clickTarget . " || Coordinate=(" . x . ", " . y . ")", true, "Interaction verification")
	return false
}

; A physical cursor/coordinate failure is not a Red X failure. Stop the run
; before any further input, with a diagnostic that points to the actual problem.
LLARS_AbortRunForCoordinateFailure(x, y, clickTarget := "", pathFailureReason := "")
{
    global LLARS_RUNNING, LLARS_PAUSED, LLARS_RunStartTick, LLARS_RunRuneScapeHwnd
    global LLARS_DeveloperKeyStates, LLARS_DeveloperControlKeyStates, LLARS_RUN_TYPE
    if (clickTarget = "")
        clickTarget := "mouse target"
    isPlaybackFailure := (SubStr(pathFailureReason, 1, 9) = "Playback:")
    isPathFailure := (pathFailureReason != "" && !isPlaybackFailure)
    if (isPlaybackFailure)
        LLARS_DeveloperAction("Mouse movement stopped for safety || Target: " . clickTarget . " (" . x . ", " . y . ") || Reason: " . pathFailureReason . " || Run stopped; no click sent")
    else if (isPathFailure)
        LLARS_DeveloperAction("Mouse movement could not start || Target: " . clickTarget . " (" . x . ", " . y . ") || Reason: " . pathFailureReason . " || Run stopped; no click sent")
    else
        LLARS_DeveloperAction("Mouse position could not be confirmed || Target: " . clickTarget . " (" . x . ", " . y . ") || Run stopped; no further input sent")
    if IsFunc("LLARS_AHI_ReleaseAllInput")
        LLARS_AHI_ReleaseAllInput()
    LLARS_StopRunTimersForMisclick()
    LLARS_RUNNING := false
    LLARS_PAUSED := false
    LLARS_RunStartTick := 0
    LLARS_RunRuneScapeHwnd := 0
    LLARS_DeveloperKeyStates := {}
    LLARS_DeveloperControlKeyStates := {}
    LLARS_DeveloperCoordinateOverlayHideSafe()
    if IsFunc("EnableButton")
        EnableButton()
    if IsFunc("SetLLARSHOTKEYS")
        SetLLARSHOTKEYS("On")
    if IsFunc("LLARS_SetStatus")
        LLARS_SetStatus("Error", isPlaybackFailure ? "Movement stalled" : (isPathFailure ? "Movement path failed" : "Coordinate mismatch"))
    if (LLARS_RUN_TYPE = "Timer")
    {
        try
            GuiControl,, TimerCount, % ((isPlaybackFailure || isPathFailure) ? "Movement Error" : "Coordinate Error")
        catch
        {
        }
    }
    if (isPlaybackFailure)
        LLARS_ReportError("LLARS Movement Playback Stalled"
            , "LLARS could not finish moving the cursor safely in the available time.`nTarget: " . clickTarget . "`nCoordinate: (" . x . ", " . y . ")`nReason: " . pathFailureReason
            , "Stopped the run and released LLARS-held input. No click was sent for the interrupted attempt."
            , "Check the AHI input route and Developer Console timing report before trying again."
            , "Target=" . clickTarget . " || Coordinate=(" . x . ", " . y . ") || Reason=" . pathFailureReason, true, "Mouse playback")
    else if (isPathFailure)
    {
        LLARS_ReportError("LLARS Movement Path Error"
            , "LLARS could not generate a safe mouse trajectory before sending movement or a click.`nTarget: " . clickTarget . "`nCoordinate: (" . x . ", " . y . ")" . "`nReason: " . pathFailureReason
            , "Stopped the run, stopped run timers, and released LLARS-held input. No click was sent for this attempt."
            , "If the cursor was moved outside RuneScape, review the Developer Mode log and restart in a clear client view."
            , "Target=" . clickTarget . " || Coordinate=(" . x . ", " . y . ")" . " || Reason=" . pathFailureReason, true, "Framework")
    }
    else
        LLARS_ReportError("LLARS Coordinate Error"
            , "The physical cursor could not be confirmed at the saved RuneScape client coordinate.`nTarget: " . clickTarget . "`nCoordinate: (" . x . ", " . y . ")"
            , "Stopped this run and released LLARS-held input before clicking the wrong location."
            , "Check window scaling, RuneScape focus, and mouse transport before starting again."
            , "Target=" . clickTarget . " || Coordinate=(" . x . ", " . y . ")", true, "Cursor alignment")
    return false
}

; Direct-coordinate verified click. This keeps NaturalClick's movement,
; overshoot/correction, focus safety, and click timing unchanged. A failed
; verification is fatal for the active run.
RedClick(x, y, button := "left", coordinateSection := "", coordinateScope := "script")
{
	return NaturalClick(x, y, button, coordinateSection, coordinateScope, true, "abort")
}

; Nonfatal verified click for workflows that are expected to occasionally
; miss and can safely reacquire/retry the action themselves.
RedClickRetry(x, y, button := "left", coordinateSection := "", coordinateScope := "script")
{
	return NaturalClick(x, y, button, coordinateSection, coordinateScope, true, "return")
}

; ================================================================
; |     LLARS MOUSE LIBRARY     -     LLARS MOUSE LIBRARY        |
; ================================================================
; Moves the mouse to a target using LLARS naturalized movement, then clicks.
NaturalClick(x, y, button := "left", coordinateSection := "", coordinateScope := "script", verifyRedClick := false, redClickFailureMode := "abort", targetWidth := 0)
{
	global LLARS_NaturalClickFocusLost, LLARS_RUNNING

	LLARS_NaturalClickFocusLost := false
	DllCall("QueryPerformanceFrequency", "Int64*", naturalClickPerformanceFrequency)
	DllCall("QueryPerformanceCounter", "Int64*", naturalClickStartCounter)
	runBound := LLARS_RUNNING ? true : false
	runeScapeHwnd := LLARS_ActivateRuneScapeForNaturalClick()
	if (!runeScapeHwnd)
		return false

	; Retry bounded coordinate/transport failures without clicking elsewhere.
	coordinateFailures := 0
    playbackRestarts := 0
    interferenceRestarts := 0
	Loop
	{
        if !LLARS_WindMouseRunReady(runBound)
        {
            LLARS_DeveloperCoordinateOverlayHideSafe()
            return false
        }

		; Refresh the Developer coordinate overlay on every NaturalClick retry.
		LLARS_DeveloperCoordinateOverlayShowSafe(x, y, coordinateSection, coordinateScope)

		pathFailureReason := ""
		result := LLARS_NaturalClickAttempt(x, y, button, runeScapeHwnd, runBound, coordinateSection, verifyRedClick, redClickFailureMode, pathFailureReason, (playbackRestarts + interferenceRestarts), targetWidth)
		if (result = 1)
		{
			; Leave the target visible briefly after the successful physical click so the developer can see exactly where the action landed.
			LLARS_DeveloperCoordinateOverlayHideSafe(500)
			DllCall("QueryPerformanceCounter", "Int64*", naturalClickEndCounter)
			naturalClickElapsed := Round(((naturalClickEndCounter - naturalClickStartCounter) * 1000.0) / naturalClickPerformanceFrequency)
			LLARS_DeveloperAction("NaturalClick Timing || " . naturalClickElapsed . " ms || Includes moving, aiming and clicking")
			return true
		}
		if (result = 0)
		{
			LLARS_DeveloperCoordinateOverlayHideSafe()
			return false
		}

        if (result = -4)
        {
            ; Priority for a due script click: replan promptly from the
            ; measured cursor after ordinary user movement. Never click from
            ; the interrupted path or override the endpoint/focus safeguards.
            if (InStr(pathFailureReason, "Interference:") = 1)
            {
                if !LLARS_WindMouseRunReady(runBound)
                {
                    LLARS_DeveloperCoordinateOverlayHideSafe()
                    return false
                }
                interferenceRestarts++
                if (Mod(interferenceRestarts, 8) = 0)
                {
                    ; Persistent simultaneous cursor input cannot produce a
                    ; verified click. Yield instead of cancelling the script
                    ; or fighting for the pointer without end.
                    LLARS_DeveloperAction("Mouse action still pending || Multiple cursor interruptions; giving the user control until the cursor settles || No click sent")
                    if !LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 700)
                    {
                        LLARS_DeveloperCoordinateOverlayHideSafe()
                        return false
                    }
                }
                else
                {
                    LLARS_DeveloperAction("Mouse action retry || Cursor changed during the action; immediately planning another safe route || No click sent")
                    ; A tiny breathing interval prevents a tight retry loop
                    ; while remaining responsive to a scheduled script action.
                    Sleep, 25
                }
                continue
            }
            ; A delayed AHI/Windows playback is not evidence of user input.
            ; Retain the existing bounded timing retries and safe-stop rule.
            playbackRestarts++
            if (playbackRestarts > 3)
            {
                pathFailureReason := "Playback: Repeated timeouts exceeded safe recovery attempts (" . pathFailureReason . ")"
                LLARS_AbortRunForCoordinateFailure(x, y, coordinateSection, pathFailureReason)
                Exit
            }
            LLARS_DeveloperAction("Mouse movement retrying || The last route took too long or stopped progressing; checking the cursor before trying again || No click sent")
            if !LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 450)
            {
                LLARS_DeveloperCoordinateOverlayHideSafe()
                return false
            }
            continue
        }
        if (result = -3)
        {
            LLARS_AbortRunForCoordinateFailure(x, y, coordinateSection, pathFailureReason)
            Exit
        }

		; A solver rejection is not evidence that AHI failed to place the
		; physical cursor: the solver has not sent any input yet.
		if (result = -2)
		{
			coordinateFailures++
			if (coordinateFailures >= 3)
			{
				LLARS_AbortRunForCoordinateFailure(x, y, coordinateSection, pathFailureReason)
				Exit
			}
		}
		else if (WinExist("A") = runeScapeHwnd)
		{
			coordinateFailures++
			if (coordinateFailures >= 3)
			{
				LLARS_AbortRunForCoordinateFailure(x, y, coordinateSection)
				Exit
			}
		}

		if (!DllCall("IsWindow", "Ptr", runeScapeHwnd) || !LLARS_IsRuneScapeWindow(runeScapeHwnd))
		{
			LLARS_DeveloperCoordinateOverlayHideSafe()
			return false
		}

		if (WinExist("A") != runeScapeHwnd)
		{
			if (!LLARS_RUNNING || !IsFunc("LLARS_WaitForRuneScape"))
			{
				LLARS_DeveloperCoordinateOverlayHideSafe()
				return false
			}
			if !LLARS_WaitForRuneScape("NaturalClick retry")
			{
				LLARS_DeveloperCoordinateOverlayHideSafe()
				return false
			}
		}

		Sleep, 10
	}
}

; Performs one complete natural mouse path.
LLARS_NaturalClickAttempt(x, y, button, runeScapeHwnd, runBound := false, coordinateSection := "", verifyRedClick := false, redClickFailureMode := "abort", ByRef pathFailureReason := "", recoveryAttempt := 0, targetWidth := 0)
{
    global LLARS_RUNNING, LLARS_PAUSED
	pathFailureReason := ""
	if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
		return 0

	if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus before NaturalClick attempt", runeScapeHwnd))
		return -1

	if !LLARS_WindMouseStartWhenQuiet(runeScapeHwnd, runBound, true)
		return 0
    if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
    {
        if !LLARS_WindMouseRunReady(runBound)
            return 0
    }
	if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, startX, startY)
		return -1
	dx := x - startX
	dy := y - startY
	distance := Sqrt((dx * dx) + (dy * dy))
	; A small percentage of eligible reaches stop briefly near the target.
	; This remains movement-only until the correction reaches and verifies (x,y).
	movementX := x
	movementY := y
	nearMiss := false
	if (distance > 2 && recoveryAttempt = 0)
		nearMiss := LLARS_WindMouseChooseNearMiss(startX, startY, x, y, runeScapeHwnd, movementX, movementY)
	if (distance <= 2)
	{
		DllCall("QueryPerformanceFrequency", "Int64*", movementPerformanceFrequency)
		DllCall("QueryPerformanceCounter", "Int64*", movementStartCounter)
		if !LLARS_InputMouseMove(x, y, 0, runeScapeHwnd)
			return -1
		DllCall("QueryPerformanceCounter", "Int64*", movementEndCounter)
		actualMovementElapsed := Round(((movementEndCounter - movementStartCounter) * 1000.0) / movementPerformanceFrequency)
		moveTransport := IsFunc("LLARS_AHI_TransportName") ? LLARS_AHI_TransportName("mouse") : "Standard AutoHotkey"
		LLARS_DeveloperAction("Move || " . actualMovementElapsed . " ms || " . moveTransport . " || Cursor from (" . startX . ", " . startY . ") to (" . x . ", " . y . ")")
		LLARS_DeveloperPathBeginSafe(runeScapeHwnd, startX, startY)
		LLARS_DeveloperPathPointSafe(x, y, runeScapeHwnd)
		pause := LLARS_HumanTiming(42, 126, "NaturalClick.TargetDwell", 0.035, 135, 215)
		Sleep, %pause%
		if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus before NaturalClick verification", runeScapeHwnd))
			return -1
		if !LLARS_AHI_VerifyCursorClientPoint(runeScapeHwnd, x, y)
        {
            pathFailureReason := "Interference: Cursor moved before the click"
            return -4
        }
		if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus immediately before NaturalClick", runeScapeHwnd))
			return -1
		if !LLARS_AHI_VerifyCursorClientPoint(runeScapeHwnd, x, y)
        {
            pathFailureReason := "Interference: Cursor moved before the click"
            return -4
        }
        if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
        {
            if (LLARS_RUNNING && LLARS_PAUSED)
            {
                pathFailureReason := "Interference: Run paused before clicking"
                return -4
            }
            return 0
        }
		verificationButton := Trim(button)
		StringLower, verificationButton, verificationButton
		overlayHidden := 0
		if (verifyRedClick)
		{
			overlayHidden := LLARS_VerifiedClickPrepareCapture()
			if (overlayHidden < 0)
			{
				LLARS_DeveloperAction("RedClick || Verification blocked: Developer overlay could not be hidden || No click sent")
				return -1
			}
			; Let Windows present a clean game frame before the baseline capture.
			Sleep, 34
			if !LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus during verified-click capture", runeScapeHwnd)
			{
				LLARS_VerifiedClickFinishCapture(overlayHidden)
				return -1
			}
			if !LLARS_AHI_VerifyCursorClientPoint(runeScapeHwnd, x, y)
			{
				LLARS_VerifiedClickFinishCapture(overlayHidden)
				pathFailureReason := "Interference: Cursor moved during verified-click capture"
				return -4
			}
		}
		redBaselineMask := (verifyRedClick && verificationButton != "right") ? LLARS_RedClickArmMask(x, y, runeScapeHwnd) : 0
		if !LLARS_HumanMouseClick(button)
		{
			LLARS_VerifiedClickFinishCapture(overlayHidden)
			return -1
		}
		if (verifyRedClick)
		{
			verificationType := (verificationButton = "right") ? "ContextMenu" : "RedX"
			LLARS_DeveloperAction("RedClick || Click sent || Button=" . verificationButton . " || Verify=" . verificationType . " || BaselineMask=" . redBaselineMask . " || OverlayHidden=" . overlayHidden . " || (" . x . ", " . y . ")")
			verified := LLARS_WaitForVerifiedClickConfirmation(x, y, verificationButton, runeScapeHwnd, redBaselineMask)
			LLARS_VerifiedClickFinishCapture(overlayHidden)
			if (!verified)
			{
				LLARS_DeveloperNaturalClick(x, y, button, coordinateSection)
				if (redClickFailureMode = "return" || redClickFailureMode = "retry")
				{
					LLARS_DeveloperAction("RedClick Verification Failed || " . coordinateSection . " || (" . x . ", " . y . ") || Retry requested")
					return 0
				}
				LLARS_AbortRunForMisclick(x, y, coordinateSection)
				Exit
			}
		}
		LLARS_DeveloperNaturalClick(x, y, button, coordinateSection)
		LLARS_DeveloperPathCommitSafe(runeScapeHwnd)
		return true
	}

	movementProfile := LLARS_NaturalMovementProfile(distance, "NaturalClick", targetWidth)
	duration := movementProfile.duration
    ; Planned travel duration is bounded separately from actual playback time.
    ; Reserve time for final aiming and input delivery overhead.
    nearMissPause := nearMiss ? LLARS_HumanRandomInt(25, 45, "NaturalClick.NearMissPause", 2) : 0
    missDistance := nearMiss ? Sqrt(((x - movementX) ** 2) + ((y - movementY) ** 2)) : 0
    correctionDuration := nearMiss ? Min(210, Max(90, Round(missDistance * 8 + 55))) : 0
    travelDuration := nearMiss ? Max(75, duration - correctionDuration - nearMissPause - 45) : duration
	; LLARS's own wind/attraction trajectory is the built-in movement.
	; Reject an invalid trajectory before sending any cursor input.
	trajectory := LLARS_WindMousePath(startX, startY, movementX, movementY, runeScapeHwnd, pathFailureReason)
	if !IsObject(trajectory)
	{
		if (pathFailureReason = "")
			pathFailureReason := "Unknown path validation failure"
		LLARS_DeveloperAction("Mouse movement could not start || From (" . startX . ", " . startY . ") toward (" . movementX . ", " . movementY . ") || Reason: " . pathFailureReason . " || No click sent")
		return -2
	}

    travelDuration := LLARS_WindMouseFeasibleDuration(trajectory, distance, travelDuration, 2700)
	DllCall("QueryPerformanceFrequency", "Int64*", movementPerformanceFrequency)
	DllCall("QueryPerformanceCounter", "Int64*", movementStartCounter)
	rawSteps := trajectory.points.Length() - 1
    playbackDetail := ""
    playbackPlan := LLARS_WindMouseSafePlaybackPlan(trajectory, distance, travelDuration, movementProfile.timingExponent, movementProfile.paceBlend, playbackDetail)
    if !IsObject(playbackPlan)
    {
        pathFailureReason := playbackDetail
        LLARS_DeveloperAction("Mouse movement could not start || Unable to prepare a safe cursor path || Reason: " . pathFailureReason . " || No click sent")
        return -2
    }
    steps := playbackPlan.slots
    startTime := LLARS_NowMS()
    previousX := startX
    previousY := startY
    lastMouseDispatchAt := 0
    deliveredPoints := 0
    ; Allow extra playback time only while physical cursor movement continues.
    ; Keep a firm per-attempt maximum and exact-position click checks.
    reserveMs := nearMissPause + correctionDuration + 65
    playbackDeadline := LLARS_WindMouseTravelDeadline(travelDuration, steps, reserveMs)
    playbackMaxDeadline := LLARS_WindMouseProgressLimit(playbackDeadline, reserveMs)
    lastPhysicalProgressAt := startTime
    lastObservedX := startX
    lastObservedY := startY
    extensionAnnounced := false
    movementResult := 1
    LLARS_NaturalMovementTimingBegin()
    LLARS_DeveloperPathBeginSafe(runeScapeHwnd, startX, startY)
    Loop, %steps%
    {
        if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus during NaturalClick movement", runeScapeHwnd))
        {
            movementResult := -1
            break
        }
        if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
        {
            if (LLARS_RUNNING && LLARS_PAUSED)
            {
                pathFailureReason := "Interference: Run paused by the user"
                movementResult := -4
            }
            else
                movementResult := 0
            break
        }
        elapsed := LLARS_NowMS() - startTime
        if !LLARS_WindMouseWithinProgressLimit(startTime, playbackDeadline, playbackMaxDeadline, lastPhysicalProgressAt, pathFailureReason)
        {
            movementResult := -4
            break
        }
        if (!extensionAnnounced && elapsed >= playbackDeadline)
        {
            LLARS_DeveloperAction("Mouse movement is taking a little longer || The cursor is still moving; LLARS is allowing more time to finish safely || Maximum: " . Round(playbackMaxDeadline / 1000.0, 2) . " seconds")
            extensionAnnounced := true
        }
        ; Wait only when ahead of the profile. Never jump ahead in position
        ; to make up for a delayed driver call or a late Windows scheduler.
        scheduledAt := Round(travelDuration * A_Index / steps)
        while (elapsed + 2 < scheduledAt)
        {
            waitMs := Min(15, scheduledAt - elapsed - 2)
            if (waitMs > 0)
                Sleep, %waitMs%
            elapsed := LLARS_NowMS() - startTime
            if !LLARS_WindMouseWithinProgressLimit(startTime, playbackDeadline, playbackMaxDeadline, lastPhysicalProgressAt, pathFailureReason)
                break
        }
        if !LLARS_WindMouseWithinProgressLimit(startTime, playbackDeadline, playbackMaxDeadline, lastPhysicalProgressAt, pathFailureReason)
        {
            movementResult := -4
            break
        }
        ; Inspect the real cursor periodically. If another input moves it,
        ; stop this path and replan without sending a premature click.
        if (deliveredPoints > 0 && Mod(A_Index, 8) = 0)
        {
            if LLARS_WindMouseCursorInterrupted(runeScapeHwnd, previousX, previousY)
            {
                pathFailureReason := "Interference: Cursor changed position during the movement"
                movementResult := -4
                break
            }
            if !LLARS_WindMouseRecordCursorProgress(runeScapeHwnd, lastObservedX, lastObservedY, lastPhysicalProgressAt)
            {
                pathFailureReason := "Playback: LLARS could not check the current cursor position"
                movementResult := -4
                break
            }
        }
        nextPoint := playbackPlan.points[A_Index]
        if !IsObject(nextPoint)
        {
            movementResult := -1
            break
        }
        currentX := nextPoint.x
        currentY := nextPoint.y
        if (currentX != previousX || currentY != previousY)
        {
            if (lastMouseDispatchAt > 0)
            {
                sinceDispatch := LLARS_NowMS() - lastMouseDispatchAt
                if (sinceDispatch < 6)
                {
                    dispatchWait := 6 - sinceDispatch
                    Sleep, %dispatchWait%
                }
            }
            if !LLARS_InputMouseMove(currentX, currentY, 0, runeScapeHwnd)
            {
                movementResult := -1
                break
            }
            previousX := currentX
            previousY := currentY
            lastMouseDispatchAt := LLARS_NowMS()
            deliveredPoints++
            ; Developer overlay only; never changes the delivery result.
            LLARS_DeveloperPathPointSafe(currentX, currentY, runeScapeHwnd)
        }
        LLARS_NaturalMovementRefreshEstimate()
    }

    if (movementResult = -4 && InStr(pathFailureReason, "Playback:") = 1)
        LLARS_DeveloperAction("Mouse movement needs another try || " . SubStr(pathFailureReason, 11) . " || Sent " . deliveredPoints . " cursor updates along " . steps . " planned positions || Took " . Round((LLARS_NowMS() - startTime) / 1000.0, 2) . " seconds || Maximum while moving: " . Round(playbackMaxDeadline / 1000.0, 2) . " seconds || No click sent")
	if (movementResult != 1)
	{
		LLARS_NaturalMovementTimingEnd()
		return movementResult
	}

 	; Avoid scheduler clustering on neat 5 ms movement endings.
	DllCall("QueryPerformanceCounter", "Int64*", movementEndCounter)
	actualMovementElapsed := Round(((movementEndCounter - movementStartCounter) * 1000.0) / movementPerformanceFrequency)
	if (Mod(actualMovementElapsed, 5) = 0 && LLARS_RandomUnit() >= 0.01)
	{
		fineMovementDelay := LLARS_HumanRandomInt(1, 4, "NaturalClick.ActualMovementEnding", 2)
		Sleep, %fineMovementDelay%
	}
	if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus before NaturalClick final position", runeScapeHwnd))
	{
		LLARS_NaturalMovementTimingEnd()
		return -1
	}
    ; Observe the actual endpoint before even attempting a small aim change.
    ; A changed cursor means a new verified path, never a blind correction.
    if LLARS_WindMouseCursorInterrupted(runeScapeHwnd, movementX, movementY, 10)
    {
        LLARS_NaturalMovementTimingEnd()
        pathFailureReason := "Interference: Cursor moved at the end of the path"
        return -4
    }
    if ((LLARS_NowMS() - startTime) > playbackMaxDeadline)
    {
        LLARS_NaturalMovementTimingEnd()
        pathFailureReason := "Playback: Mouse movement reached its overall safety time limit before final aiming"
        LLARS_DeveloperAction("Mouse movement needs another try || The movement took too long to finish aiming safely || No click sent")
        return -4
    }
    ; The last playback point is already movementX/movementY. A second
    ; unconditional absolute move could make a visible end-of-path jolt.
    ; Only correct a measured physical displacement, never snap blindly.
    if (nearMiss)
    {
        if !LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus before aim correction", runeScapeHwnd)
        {
            LLARS_NaturalMovementTimingEnd()
            return -1
        }
        Sleep, %nearMissPause%
    }
    settleDuration := nearMiss ? correctionDuration : 65
    if !LLARS_WindMouseGentleSettle(x, y, runeScapeHwnd, runBound, settleDuration, startTime + 4450, settleFailure, settleSent)
    {
        LLARS_NaturalMovementTimingEnd()
        if (settleFailure = "Physical cursor moved too far from the intended destination")
            pathFailureReason := "Interference: Cursor moved during the final aim check"
        else if (LLARS_RUNNING && LLARS_PAUSED && settleFailure = "Run stopped during terminal correction")
            pathFailureReason := "Interference: Run paused during final aim correction"
        else
            pathFailureReason := "Playback: " . settleFailure
        LLARS_DeveloperAction("Mouse aim check failed || The cursor could not be safely aligned with its target || Reason: " . pathFailureReason . " || No click sent")
        return (InStr(pathFailureReason, "Interference:") = 1) ? -4 : -3
    }
    if (nearMiss)
        LLARS_DeveloperAction("Mouse aim adjusted || Reached a nearby point first, then lined up with the target using " . settleSent . (settleSent = 1 ? " small move" : " small moves") . " || No click during adjustment")
    else if (settleSent > 0)
        LLARS_DeveloperAction("Mouse aim adjusted || Cursor was slightly off target; aligned it using " . settleSent . (settleSent = 1 ? " small move" : " small moves") . " before clicking")

	DllCall("QueryPerformanceCounter", "Int64*", movementEndCounter)
	actualMovementElapsed := Round(((movementEndCounter - movementStartCounter) * 1000.0) / movementPerformanceFrequency)
	LLARS_NaturalMovementTimingEnd()
	moveTransport := IsFunc("LLARS_AHI_TransportName") ? LLARS_AHI_TransportName("mouse") : "Standard AutoHotkey"
	LLARS_DeveloperAction("Mouse movement details || Sent " . deliveredPoints . " cursor updates along " . steps . " planned positions || Expected: " . Round(duration / 1000.0, 2) . " seconds || Took: " . Round(actualMovementElapsed / 1000.0, 2) . " seconds")
	LLARS_DeveloperAction("Move || " . actualMovementElapsed . " ms || " . moveTransport . " || Cursor from (" . startX . ", " . startY . ") to (" . x . ", " . y . ")")
	pause := LLARS_HumanTiming(42, 126, "NaturalClick.TargetDwell", 0.035, 135, 215)
	Sleep, %pause%
	if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus before NaturalClick verification", runeScapeHwnd))
		return -1
	if !LLARS_AHI_VerifyCursorClientPoint(runeScapeHwnd, x, y)
    {
        pathFailureReason := "Interference: Cursor moved during the final click check"
        return -4
    }
	if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus immediately before NaturalClick", runeScapeHwnd))
		return -1
	if !LLARS_AHI_VerifyCursorClientPoint(runeScapeHwnd, x, y)
    {
        pathFailureReason := "Interference: Cursor moved during the final click check"
        return -4
    }
    if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
    {
        if (LLARS_RUNNING && LLARS_PAUSED)
        {
            pathFailureReason := "Interference: Run paused before clicking"
            return -4
        }
        return 0
    }
	verificationButton := Trim(button)
	StringLower, verificationButton, verificationButton
	overlayHidden := 0
	if (verifyRedClick)
	{
		overlayHidden := LLARS_VerifiedClickPrepareCapture()
		if (overlayHidden < 0)
		{
			LLARS_DeveloperAction("RedClick || Verification blocked: Developer overlay could not be hidden || No click sent")
			return -1
		}
		Sleep, 34
		if !LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus during verified-click capture", runeScapeHwnd)
		{
			LLARS_VerifiedClickFinishCapture(overlayHidden)
			return -1
		}
		if !LLARS_AHI_VerifyCursorClientPoint(runeScapeHwnd, x, y)
		{
			LLARS_VerifiedClickFinishCapture(overlayHidden)
			pathFailureReason := "Interference: Cursor moved during verified-click capture"
			return -4
		}
	}
	redBaselineMask := (verifyRedClick && verificationButton != "right") ? LLARS_RedClickArmMask(x, y, runeScapeHwnd) : 0
	if !LLARS_HumanMouseClick(button)
	{
		LLARS_VerifiedClickFinishCapture(overlayHidden)
		return -1
	}
	if (verifyRedClick)
	{
		verificationType := (verificationButton = "right") ? "ContextMenu" : "RedX"
		LLARS_DeveloperAction("RedClick || Click sent || Button=" . verificationButton . " || Verify=" . verificationType . " || BaselineMask=" . redBaselineMask . " || OverlayHidden=" . overlayHidden . " || (" . x . ", " . y . ")")
		verified := LLARS_WaitForVerifiedClickConfirmation(x, y, verificationButton, runeScapeHwnd, redBaselineMask)
		LLARS_VerifiedClickFinishCapture(overlayHidden)
		if (!verified)
		{
			LLARS_DeveloperNaturalClick(x, y, button, coordinateSection)
			if (redClickFailureMode = "return" || redClickFailureMode = "retry")
			{
				LLARS_DeveloperAction("RedClick Verification Failed || " . coordinateSection . " || (" . x . ", " . y . ") || Retry requested")
				return 0
			}
			LLARS_AbortRunForMisclick(x, y, coordinateSection)
			Exit
		}
	}
	LLARS_DeveloperNaturalClick(x, y, button, coordinateSection)
	LLARS_DeveloperPathCommitSafe(runeScapeHwnd)
	return true
}

; Moves the mouse naturally without clicking for anti-AFK activity.
AntiAFKNaturalClick(x, y, movementStream := "AntiAFKNaturalClick", recoveryAttempt := 0)
{
	global LLARS_RUNNING, LLARS_PAUSED

	runBound := LLARS_RUNNING ? true : false
	runeScapeHwnd := LLARS_ActivateRuneScapeForNaturalClick()
	if (!runeScapeHwnd)
		return false

	if !LLARS_WindMouseStartWhenQuiet(runeScapeHwnd, runBound)
        return false
	if !LLARS_AHI_CursorClientPoint(runeScapeHwnd, startX, startY)
		return false
	dx := x - startX
	dy := y - startY
	distance := Sqrt((dx * dx) + (dy * dy))

	if (distance <= 2)
	{
		Random, pause, 50, 120
		Sleep, %pause%
		if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
			return false
		if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus before AntiAFKNaturalClick movement", runeScapeHwnd))
			return false
		return LLARS_InputMouseMove(x, y, 0, runeScapeHwnd)
	}

	movementProfile := LLARS_NaturalMovementProfile(distance, movementStream)
	duration := movementProfile.duration
	trajectory := LLARS_WindMousePath(startX, startY, x, y, runeScapeHwnd, antiAFKPathFailure)
	if !IsObject(trajectory)
	{
		LLARS_DeveloperAction("Anti-AFK mouse movement could not start || From (" . startX . ", " . startY . ") to (" . x . ", " . y . ") || Reason: " . antiAFKPathFailure . " || This action does not click")
		return false
	}

    duration := LLARS_WindMouseFeasibleDuration(trajectory, distance, duration, stream = "AntiAFKShortMove" ? 1600 : 2700)
	rawSteps := trajectory.points.Length() - 1
    playbackDetail := ""
    playbackPlan := LLARS_WindMouseSafePlaybackPlan(trajectory, distance, duration, movementProfile.timingExponent, movementProfile.paceBlend, playbackDetail)
    if !IsObject(playbackPlan)
    {
        LLARS_DeveloperAction("Anti-AFK mouse movement could not start || Unable to prepare a safe cursor path || Reason: " . playbackDetail)
        return false
    }
    steps := playbackPlan.slots
    startTime := LLARS_NowMS()
    lastMouseDispatchAt := 0
    previousX := startX
    previousY := startY
    playbackDeadline := LLARS_WindMouseTravelDeadline(duration, steps, 65)
    playbackMaxDeadline := LLARS_WindMouseProgressLimit(playbackDeadline, 65)
    lastPhysicalProgressAt := startTime
    lastObservedX := startX
    lastObservedY := startY
    extensionAnnounced := false
    movementResult := true
    recoverablePause := false
    LLARS_NaturalMovementTimingBegin()
    LLARS_DeveloperPathBeginSafe(runeScapeHwnd, startX, startY)
    Loop, %steps%
    {
        if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
        {
            movementResult := false
            recoverablePause := (LLARS_RUNNING && LLARS_PAUSED)
            break
        }
        if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus during AntiAFKNaturalClick movement", runeScapeHwnd))
        {
            movementResult := false
            recoverablePause := runBound && LLARS_RUNNING
            break
        }
        elapsed := LLARS_NowMS() - startTime
        antiAFKProgressReason := ""
        if !LLARS_WindMouseWithinProgressLimit(startTime, playbackDeadline, playbackMaxDeadline, lastPhysicalProgressAt, antiAFKProgressReason)
        {
            movementResult := false
            recoverablePause := true
            LLARS_DeveloperAction("Anti-AFK movement retrying || The cursor did not finish its movement safely: " . SubStr(antiAFKProgressReason, 11) . " || No click attempted")
            break
        }
        if (!extensionAnnounced && elapsed >= playbackDeadline)
        {
            LLARS_DeveloperAction("Anti-AFK movement taking longer than expected || Cursor is still moving; LLARS is giving it a little more time")
            extensionAnnounced := true
        }
        scheduledAt := Round(duration * A_Index / steps)
        while (elapsed + 2 < scheduledAt)
        {
            waitMs := Min(15, scheduledAt - elapsed - 2)
            if (waitMs > 0)
                Sleep, %waitMs%
            elapsed := LLARS_NowMS() - startTime
            if !LLARS_WindMouseWithinProgressLimit(startTime, playbackDeadline, playbackMaxDeadline, lastPhysicalProgressAt, antiAFKProgressReason)
                break
        }
        if !LLARS_WindMouseWithinProgressLimit(startTime, playbackDeadline, playbackMaxDeadline, lastPhysicalProgressAt, antiAFKProgressReason)
        {
            movementResult := false
            recoverablePause := true
            LLARS_DeveloperAction("Anti-AFK movement retrying || The mouse could not finish safely: " . SubStr(antiAFKProgressReason, 11) . " || No click attempted")
            break
        }
        if (A_Index > 1 && Mod(A_Index, 8) = 0)
        {
            if LLARS_WindMouseCursorInterrupted(runeScapeHwnd, previousX, previousY)
            {
                movementResult := false
                recoverablePause := true
                LLARS_DeveloperAction("Anti-AFK movement interrupted || The cursor was moved during the action; waiting before retrying")
                break
            }
            if !LLARS_WindMouseRecordCursorProgress(runeScapeHwnd, lastObservedX, lastObservedY, lastPhysicalProgressAt)
            {
                movementResult := false
                recoverablePause := true
                LLARS_DeveloperAction("Anti-AFK movement retrying || LLARS could not check the cursor's position || No click attempted")
                break
            }
        }
        nextPoint := playbackPlan.points[A_Index]
        if !IsObject(nextPoint)
        {
            movementResult := false
            break
        }
        currentX := nextPoint.x
        currentY := nextPoint.y
        if (currentX != previousX || currentY != previousY)
        {
            if (lastMouseDispatchAt > 0)
            {
                sinceDispatch := LLARS_NowMS() - lastMouseDispatchAt
                if (sinceDispatch < 6)
                {
                    dispatchWait := 6 - sinceDispatch
                    Sleep, %dispatchWait%
                }
            }
            if !LLARS_InputMouseMove(currentX, currentY, 0, runeScapeHwnd)
            {
                movementResult := false
                break
            }
            previousX := currentX
            previousY := currentY
            lastMouseDispatchAt := LLARS_NowMS()
            LLARS_DeveloperPathPointSafe(currentX, currentY, runeScapeHwnd)
        }
        LLARS_NaturalMovementRefreshEstimate()
    }

	if (!movementResult)
    {
        LLARS_DeveloperPathAntiAFKFinishSafe(runeScapeHwnd, startX, startY, previousX, previousY, false)
        LLARS_NaturalMovementTimingEnd()
        if (recoverablePause && recoveryAttempt < 3
            && LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 900))
            return AntiAFKNaturalClick(x, y, movementStream, recoveryAttempt + 1)
        return false
    }
	if (runBound && IsFunc("LLARS_RunActive") && !LLARS_RunActive())
	{
        LLARS_DeveloperPathAntiAFKFinishSafe(runeScapeHwnd, startX, startY, previousX, previousY, false)
		LLARS_NaturalMovementTimingEnd()
		return false
	}
	if (!LLARS_NaturalClickRuneScapeGuard("RuneScape lost focus before AntiAFKNaturalClick final position", runeScapeHwnd))
    {
        LLARS_DeveloperPathAntiAFKFinishSafe(runeScapeHwnd, startX, startY, previousX, previousY, false)
        LLARS_NaturalMovementTimingEnd()
        if (runBound && LLARS_RUNNING && recoveryAttempt < 3
            && LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 900))
            return AntiAFKNaturalClick(x, y, movementStream, recoveryAttempt + 1)
        return false
    }
    if LLARS_WindMouseCursorInterrupted(runeScapeHwnd, x, y, 10)
    {
        LLARS_DeveloperPathAntiAFKFinishSafe(runeScapeHwnd, startX, startY, previousX, previousY, false)
        LLARS_NaturalMovementTimingEnd()
        LLARS_DeveloperAction("Anti-AFK mouse movement interrupted || Cursor moved at the end of the path; waiting before rerouting")
        if (recoveryAttempt < 3 && LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 900))
            return AntiAFKNaturalClick(x, y, movementStream, recoveryAttempt + 1)
        return false
    }
    if ((LLARS_NowMS() - startTime) > playbackMaxDeadline)
    {
        LLARS_DeveloperPathAntiAFKFinishSafe(runeScapeHwnd, startX, startY, previousX, previousY, false)
        LLARS_NaturalMovementTimingEnd()
        LLARS_DeveloperAction("Anti-AFK movement retrying || Not enough time remained to finish positioning the cursor safely || No click attempted")
        if (recoveryAttempt < 3 && LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 900))
            return AntiAFKNaturalClick(x, y, movementStream, recoveryAttempt + 1)
        return false
    }
    finalMoved := LLARS_WindMouseGentleSettle(x, y, runeScapeHwnd, runBound, 65, startTime + 4450, finalSettleFailure, finalSettleSent)
    if (!finalMoved)
        LLARS_DeveloperAction("Anti-AFK mouse aim check failed || Cursor could not be safely aligned with its target || Reason: " . finalSettleFailure . " || No click attempted")
    LLARS_NaturalMovementTimingEnd()
    ; Finalize exactly once: a verified complete curve, or an explicitly
    ; partial trace of already-dispatched points when the action failed.
    LLARS_DeveloperPathAntiAFKFinishSafe(runeScapeHwnd, startX, startY, previousX, previousY, finalMoved)
    if (!finalMoved && finalSettleFailure = "Physical cursor moved too far from the intended destination"
        && recoveryAttempt < 3 && LLARS_WindMouseWaitForCursorQuiet(runeScapeHwnd, runBound, 900))
        return AntiAFKNaturalClick(x, y, movementStream, recoveryAttempt + 1)
    return finalMoved
}
