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
		LLARS_SetStatus("Traversing", "Fallen Palm Tree")
		LLARS_RedClick("Fallen Palm Tree prime")

		LLARS_Sleep("Sleep Fallen Palm Tree prime")

	}
	else
	{
		LLARS_SetStatus("Traversing", "Fallen Palm Tree")
		LLARS_RedClick("Fallen Palm Tree Main")

		LLARS_Sleep("Sleep Fallen Palm Tree Main")

	}

	LLARS_SetStatus("Traversing", "Fallen Palm Tree 1")
	LLARS_RedClick("Fallen Palm Tree 1")

	LLARS_Sleep("Sleep Fallen Palm Tree 1")

	LLARS_SetStatus("Traversing", "Rope Ladder")
	LLARS_RedClick("Rope Ladder")

	LLARS_Sleep("Sleep Rope Ladder")

	LLARS_SetStatus("Traversing", "Gap 1")
	LLARS_RedClick("Gap 1")

	LLARS_Sleep("Sleep Gap 1")

	LLARS_SetStatus("Traversing", "Stone Pillar")
	LLARS_RedClick("Stone Pillar")

	LLARS_Sleep("Sleep Stone Pillar")

	LLARS_SetStatus("Traversing", "Rock Wall")
	LLARS_RedClick("Rock Wall")

	LLARS_Sleep("Sleep Rock Wall")

	LLARS_SetStatus("Traversing", "Fallen Palm Tree 2")
	LLARS_RedClick("Fallen Palm Tree 2")

	LLARS_Sleep("Sleep Fallen Palm Tree 2")

	LLARS_SetStatus("Traversing", "Small Gap")
	LLARS_RedClick("Small Gap")

	LLARS_Sleep("Sleep Small Gap")

	LLARS_SetStatus("Traversing", "Medium Gap")
	LLARS_RedClick("Medium Gap")

	LLARS_Sleep("Sleep Medium Gap")

	LLARS_SetStatus("Traversing", "Fallen Palm Tree 3")
	LLARS_RedClick("Fallen Palm Tree 3")

	LLARS_Sleep("Sleep Fallen Palm Tree 3")

	LLARS_SetStatus("Traversing", "Collapsed Walls")
	LLARS_RedClick("Collapsed Walls")

	LLARS_Sleep("Sleep Collapsed Walls")

	LLARS_SetStatus("Traversing", "Large Rock 1")
	LLARS_RedClick("Large Rock 1")

	LLARS_Sleep("Sleep Large Rock 1")

	LLARS_SetStatus("Traversing", "Ledge 1")
	LLARS_RedClick("Ledge 1")

	LLARS_Sleep("Sleep Ledge 1")

	LLARS_SetStatus("Traversing", "Gap 2")
	LLARS_RedClick("Gap 2")

	LLARS_Sleep("Sleep Gap 2")

	LLARS_SetStatus("Traversing", "Ledge 2")
	LLARS_RedClick("Ledge 2")

	LLARS_Sleep("Sleep Ledge 2")

	LLARS_SetStatus("Traversing", "Large Rock 2")
	LLARS_RedClick("Large Rock 2")

	LLARS_Sleep("Sleep Large Rock 2", !LLARS_RandomSleepRoll())

	LLARS_RandomSleep()
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\..\Core\LLARS_ScriptBootstrap.ahk
