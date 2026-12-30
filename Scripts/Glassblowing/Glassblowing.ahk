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
		LLARS_SetStatus("Banking", "Glass")
		LLARS_RedClick("Bank")

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Loading Preset", "Glass")
		LLARS_PressHotkey("Bank Preset")

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Glassblowing", "Glass")
		LLARS_PressHotkey("Skillbar")

		LLARS_Sleep("Sleep Short")

		LLARS_PressKey("2")

		LLARS_Sleep("Sleep Short")

		LLARS_Click("item")

	}
	else
	{
		LLARS_SetStatus("Banking", "Glass")
		LLARS_RedClick("Bank")

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Loading Preset", "Glass")
		LLARS_PressHotkey("Bank Preset")

		LLARS_RandomSleep()

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Glassblowing", "Glass")
		LLARS_PressHotkey("Skillbar")

	}

	LLARS_Sleep("Sleep Short")

	LLARS_SetStatus("Glassblowing", "Glass")
	LLARS_PressKey("Space")

	LLARS_Sleep("Sleep Blow", true)
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\Core\LLARS_ScriptBootstrap.ahk
