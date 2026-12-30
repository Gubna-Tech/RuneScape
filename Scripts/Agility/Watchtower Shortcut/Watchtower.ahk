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
		LLARS_SetStatus("Traversing", "Trellis")
		LLARS_RedClick("Trellis Prime")

		LLARS_Sleep("Sleep Climb 1")

	}
	else
	{
		LLARS_SetStatus("Traversing", "Trellis")
		LLARS_RedClick("Trellis Main")

		LLARS_Sleep("Sleep Climb 2")

	}

	LLARS_SetStatus("Traversing", "Ladder")
	LLARS_RedClick("Ladder")

	LLARS_Sleep("Sleep Ladder", !LLARS_RandomSleepRoll())

	LLARS_RandomSleep()
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\..\Core\LLARS_ScriptBootstrap.ahk
