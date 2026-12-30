; ================================================================
; |     AHK CONFIG     -     AHK CONFIG     -     AHK CONFIG     |
; ================================================================
#Requires AutoHotkey v1.1.37.02
#SingleInstance Force
#Persistent
#InstallKeybdHook
#InstallMouseHook
SetBatchLines, -1

LLARS_SCRIPT_TYPE := "Timer"

LLARS_Initialize()

return

Start:

if (!LLARS_StartTimerRun())
	return

SetTimer, Countdown, 1000

SetTimer, CheckPixel, 100

return

; =====================================================================
; |     TIMER COUNTDOWN     -     TIMER COUNTDOWN                     |
; =====================================================================

Countdown:
RemainingTime := endTime - A_TickCount

if (RemainingTime > 0)
{
	GuiControl,, TimerCount, % LLARS_TimerRemainingText(RemainingTime)
	return
}

GuiControl,, TimerCount, Done
GuiControl,, State3, Done

SetTimer, Countdown, Off

Goto, FinishTimedSession

; =========================================================================
; |     >>> BEGIN SCRIPT EDITING <<<     >>> BEGIN SCRIPT EDITING <<<     |
; =========================================================================

; ================================================================
; SCRIPT_EDIT_BEGIN_4C4C415253
; ================================================================

; ============================================================
; |     COLOR / PIXEL DETECTION CODE STARTS HERE             |
; ============================================================

CheckPixel:
if !LLARS_RunActive()
	return

LLARS_SetStatus("Monitoring", "Target Color")

if LLARS_PixelMatches("Pixel Coordinate", "Target Color")
{
	; Stop detection while the action is being handled.
	SetTimer, CheckPixel, Off

	; ========================================================
	; |     WRITE THE ACTION FOR A COLOR MATCH HERE          |
	; ========================================================

	; Standard creator API examples:
	; LLARS_LogEvent("Reached state", "Optional detail")
	; LLARS_SetDetection("Target", "Searching")
	; LLARS_Warn("Script Warning", "What happened", "What LLARS did", "What the user should do", "Optional detail", false)
	LLARS_Sleep("Sleep Timer")

	; A timer may finish while the sleep is running.
	if !LLARS_RunActive()
		return

	LLARS_SetStatus("Working", "Action Location")
	LLARS_Click("Action Location")

	; Wait until the watched pixel changes away from the target before allowing another detection.
	SetTimer, ResetCheck, 100
}

return


ResetCheck:
if !LLARS_RunActive()
	return

if !LLARS_PixelMatches("Pixel Coordinate", "Target Color")
{
	LLARS_SetStatus("Monitoring", "Target Color")
	SetTimer, ResetCheck, Off
	SetTimer, CheckPixel, 100
}

return

; ================================================================
; SCRIPT_EDIT_END_4C4C415253
; ================================================================

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

FinishTimedSession:
if (!LLARS_RUNNING)
    return


SetTimer, Countdown, Off
SetTimer, CheckPixel, Off
SetTimer, ResetCheck, Off
LLARS_TimerStopAll()
LLARS_FinishTimedSession()

return

; Automatically searches upward for the LLARS Core bootstrap.
#Include *i %A_ScriptDir%\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\..\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\..\..\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
#Include *i %A_ScriptDir%\..\..\..\..\..\..\..\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
