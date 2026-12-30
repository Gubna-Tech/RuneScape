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

	LLARS_SetStatus("Banking", "Amulets")
	LLARS_RedClick("Bank")

	; Short randomized delay after banking.
	LLARS_Sleep("Sleep Short")

	LLARS_SetStatus("Loading Preset", "Amulets")
	LLARS_PressHotkey("Bank Preset")

	LLARS_RandomSleep()

	LLARS_Sleep("Sleep Short")

	LLARS_SetStatus("Stringing", "Amulets")
	LLARS_Click("Amulet")

	LLARS_Sleep("Sleep Short")

	LLARS_Click("Ball of Wool")

	LLARS_Sleep("Sleep Short")
	LLARS_PressKey("Space")

	; Crafting wait.
	LLARS_Sleep("Sleep Craft", true)
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\Core\LLARS_ScriptBootstrap.ahk
