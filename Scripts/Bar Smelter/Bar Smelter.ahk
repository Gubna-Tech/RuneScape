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
		LLARS_SetStatus("Opening", "Smelter")
		LLARS_RedClick("Smelter")

		LLARS_Sleep("Sleep Short")

		LLARS_PressKey("1")

		LLARS_Sleep("Sleep Short")

		LLARS_Click("Bar Type")

	}
	else
	{
		LLARS_SetStatus("Opening", "Smelter")
		LLARS_RedClick("Smelter")

		LLARS_Sleep("Sleep Short")

		LLARS_PressKey("1")

	}

	LLARS_Sleep("Sleep Short")

	LLARS_RandomSleep()

	LLARS_SetStatus("Smelting", "Bars")
	LLARS_PressKey("Space")

	LLARS_Sleep("Sleep Smelt", true)
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\Core\LLARS_ScriptBootstrap.ahk
