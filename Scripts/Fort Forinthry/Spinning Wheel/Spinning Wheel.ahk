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
		LLARS_SetStatus("Banking", "Spinning")
		LLARS_RedClick("Bank Prime")

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Loading Preset", "Spinning")
		LLARS_PressHotkey("Bank Preset")

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Moving", "Spinning Wheel")
		LLARS_RedClick("Spinning Wheel")

		LLARS_Sleep("Sleep Walk")

	}
	else
	{
		LLARS_SetStatus("Banking", "Spinning")
		LLARS_RedClick("Bank Main")

		LLARS_Sleep("Sleep Walk")

		LLARS_Sleep("Sleep Brief")

		LLARS_SetStatus("Loading Preset", "Spinning")
		LLARS_PressHotkey("Bank Preset")

		LLARS_RandomSleep()

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Moving", "Spinning Wheel")
		LLARS_RedClick("Spinning Wheel")

		LLARS_Sleep("Sleep Walk")

	}

	LLARS_SetStatus("Spinning", "Spinning Wheel")
	LLARS_PressKey("Space")

	LLARS_Sleep("Sleep Craft", true)
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\..\Core\LLARS_ScriptBootstrap.ahk
