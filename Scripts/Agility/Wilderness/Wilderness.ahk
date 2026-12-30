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

; SCRIPT_EDIT_BEGIN_4C4C415253

Run(ctx)
{
	global

	if (ctx.IsFirst)
	{
		LLARS_SetStatus("Traversing", "Obstacle Pipe")
		LLARS_RedClick("Obstacle Pipe Prime")

		LLARS_Sleep("Sleep Obstacle Pipe Prime")

	}
	else
	{
		LLARS_Sleep("Sleep Brief")

		LLARS_SetStatus("Traversing", "Obstacle Pipe")
		LLARS_RedClick("Obstacle Pipe Main")

		LLARS_Sleep("Sleep Obstacle Pipe Main")

	}

	LLARS_SetStatus("Traversing", "Rope Swing")
	LLARS_RedClick("Ropeswing")

	LLARS_Sleep("Sleep Ropeswing")

	LLARS_SetStatus("Traversing", "Stepping Stone")
	LLARS_RedClick("Stepping Stone")

	LLARS_Sleep("Sleep Stepping Stone")

	LLARS_SetStatus("Traversing", "Log Balance")
	LLARS_RedClick("Log Balance")

	LLARS_Sleep("Sleep Log Balance")

	LLARS_SetStatus("Traversing", "Cliffside")
	LLARS_RedClick("Cliffside")

	LLARS_Sleep("Sleep Cliffside", !LLARS_RandomSleepRoll())

	LLARS_RandomSleep()
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\..\Core\LLARS_ScriptBootstrap.ahk
