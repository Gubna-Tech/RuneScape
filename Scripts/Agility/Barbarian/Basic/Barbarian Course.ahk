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
		LLARS_SetStatus("Traversing", "Rope Swing")
		LLARS_RedClick("Rope swing prime")

		LLARS_Sleep("Sleep Rope swing prime")

	}
	else
	{
		; Make sure RuneScape is active before continuing.

		LLARS_SetStatus("Traversing", "Rope Swing")
		LLARS_RedClick("Rope swing Main")

		LLARS_Sleep("Sleep Rope swing Main")

	}

	LLARS_SetStatus("Traversing", "Log Balance")
	LLARS_RedClick("Log balance")

	LLARS_Sleep("Sleep Log balance")

	LLARS_SetStatus("Traversing", "Obstacle Net")
	LLARS_RedClick("Obstacle net")

	LLARS_Sleep("Sleep Obstacle net")

	LLARS_SetStatus("Traversing", "Balancing Ledge")
	LLARS_RedClick("Balancing ledge")

	LLARS_Sleep("Sleep Balancing ledge")

	LLARS_SetStatus("Traversing", "Ladder")
	LLARS_RedClick("Ladder")

	LLARS_Sleep("Sleep Ladder")

	LLARS_SetStatus("Traversing", "Crumbling Wall 1")
	LLARS_RedClick("Crumbling Wall 1")

	LLARS_Sleep("Sleep Crumbling Wall 1")

	LLARS_SetStatus("Traversing", "Crumbling Wall 2")
	LLARS_RedClick("Crumbling Wall 2")

	LLARS_Sleep("Sleep Crumbling Wall 2", !LLARS_RandomSleepRoll())

	LLARS_RandomSleep()
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\..\..\Core\LLARS_ScriptBootstrap.ahk
