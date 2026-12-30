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
TimerSetup()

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

TimerSetup()
{
	global ScriptTimerID

	; ============================================================
	; |     ONE-TIME STARTUP / TIMER SCHEDULING GOES HERE       |
	; ============================================================
	;
	; Managed callback timers read their configured min/max range, randomize a fresh interval every cycle, reclaim RuneScape when the callback is due, and are cleaned up automatically by LLARS.
	;
	; The example [Script Timer] section is disabled by default.
	ScriptTimerID := LLARS_TimerRepeat("Script Timer", Func("ScriptTimer"))

	; WRITE OTHER ONE-TIME STARTUP CODE HERE
}


ScriptTimer()
{
	if !LLARS_RunActive()
		return

	; ============================================================
	; |     REPEATING TIMER CODE GOES HERE                       |
	; ============================================================
	;
	; Standard creator API examples:
	; LLARS_LogEvent("Reached state", "Optional detail")
	; LLARS_SetDetection("Target", "Searching")
	; LLARS_Warn("Script Warning", "What happened", "What LLARS did", "What the user should do", "Optional detail", false)
	; LLARS_SetStatus("Working", "Timer Action")
	; LLARS_Click("Target")
	; LLARS_PressHotkey("Example")
	; LLARS_PressKey("Space")
	; LLARS_Sleep("Sleep Short")
	; LLARS_RandomSleep()
	;
	; WRITE TIMER ACTION HERE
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


SetTimer, Countdown, Off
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
