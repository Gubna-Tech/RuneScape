; ================================================================
; |     AHK CONFIG     -     AHK CONFIG     -     AHK CONFIG     |
; ================================================================
#Requires AutoHotkey v1.1.37.02
#SingleInstance Force
#Persistent
#InstallKeybdHook
#InstallMouseHook
SetBatchLines, -1

LLARS_SCRIPT_TYPE := "MultiTimer"

LLARS_Initialize()

return

Start:

if (!LLARS_StartTimerRun())
	return

SetTimer, Countdown, 1000
MultiTimerSetup()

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

MultiTimer_StopTimers()

Goto, FinishTimedSession

; =========================================================================
; |     >>> BEGIN SCRIPT EDITING <<<     >>> BEGIN SCRIPT EDITING <<<     |
; =========================================================================

; ================================================================
; SCRIPT_EDIT_BEGIN_4C4C415253
; ================================================================

MultiTimerSetup()
{
	global TimerOneID, TimerTwoID

	; ============================================================
	; |     ENABLE / SCHEDULE EACH TIMER HERE                   |
	; ============================================================
	;
	; LLARS_TimerRepeat() uses the configured option/min/max values,
	; randomizes a fresh interval after every callback, reclaims the selected RuneScape client when the callback is due, and keeps the timer tracked for automatic cleanup.

	TimerOneID := LLARS_TimerRepeat("Timer One", Func("TimerOne"))
	TimerTwoID := LLARS_TimerRepeat("Timer Two", Func("TimerTwo"))
}


TimerOne()
{
	if !LLARS_RunActive()
		return

	; WRITE TIMER ONE ACTION HERE Example:
	; LLARS_SetStatus("Working", "Timer One")
	; LLARS_LogEvent("Timer One", "Callback started")
	; LLARS_Click("Action Location One")
}


TimerTwo()
{
	if !LLARS_RunActive()
		return

	; WRITE TIMER TWO ACTION HERE Example:
	; LLARS_SetStatus("Working", "Timer Two")
	; LLARS_PressHotkey("Action Hotkey")
}


MultiTimer_StopTimers()
{
	SetTimer, Countdown, Off
	LLARS_TimerStopAll()
}

; ================================================================
; SCRIPT_EDIT_END_4C4C415253
; ================================================================

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

FinishTimedSession:
if (!LLARS_RUNNING)
    return


MultiTimer_StopTimers()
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
