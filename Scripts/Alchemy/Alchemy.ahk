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

	LLARS_RandomSleep()

	LLARS_SetStatus("Casting", "High Alchemy")
	LLARS_PressHotkey("Skillbar")

	; Short randomized delay after skillbar activation.
	LLARS_Sleep("Sleep Short")

	LLARS_SetStatus("Casting", "High Alchemy")
	LLARS_Click("Item")

	LLARS_Sleep("Sleep Alch", true)
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\Core\LLARS_ScriptBootstrap.ahk
