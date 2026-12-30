; ================================================================
; |     AHK CONFIG     -     AHK CONFIG     -     AHK CONFIG     |
; ================================================================
#Requires AutoHotkey v1.1.37.02
#SingleInstance Force
#Persistent
#InstallKeybdHook
#InstallMouseHook
SetBatchLines, -1

LLARS_SCRIPT_TYPE := "RunCount"

LLARS_Initialize()

return

Start:

LLARS_RunCount(Func("Run"))

return

; =========================================================================
; |     >>> BEGIN SCRIPT EDITING <<<     >>> BEGIN SCRIPT EDITING <<<     |
; =========================================================================

; ================================================================
; SCRIPT_EDIT_BEGIN_4C4C415253
; ================================================================

Run(ctx)
{
	; ============================================================
	; |     FIRST-RUN / SUBSEQUENT-RUN CODE GOES HERE           |
	; ============================================================
	;
	; LLARS owns the run counter and first-run bookkeeping.
	; Use ctx.IsFirst when loop 1 needs different behavior.
	;
	if (ctx.IsFirst)
	{
		; WRITE FIRST-RUN CODE HERE
	}
	else
	{
		; WRITE SUBSEQUENT-RUN CODE HERE
	}

	; ============================================================
	; |     CODE THAT RUNS EVERY LOOP GOES HERE                 |
	; ============================================================
	
	; RunCount requirement: include at least one enabled LLARS_Sleep() or
	; LLARS_RandomSleep() call in this editable section so LLARS can calculate
	; a safe loop/run estimate before starting. Example: LLARS_Sleep("Sleep Short")
	;
	; Standard creator API examples:
	; LLARS_LogEvent("Reached state", "Optional detail")
	; LLARS_SetDetection("Target", "Searching")
	; LLARS_Warn("Script Warning", "What happened", "What LLARS did", "What the user should do", "Optional detail", false)
	; LLARS_SetStatus("Banking", "Bank")
	; LLARS_Click("Target")
	; LLARS_PressHotkey("Example")
	; LLARS_PressKey("Space")  ; purposeful fixed key
	; LLARS_Sleep("Sleep Short")
	; LLARS_Sleep("Sleep Short", true)  ; use true only for the true final wait
	; LLARS_RandomSleep()
	;
	; ctx.IsLast is available when the final repetition needs special behavior.
	; WRITE NORMAL SCRIPT CODE HERE
}

; ================================================================
; SCRIPT_EDIT_END_4C4C415253
; ================================================================

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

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
