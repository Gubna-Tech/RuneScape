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

	LLARS_SetStatus("Disassembling", "Invention")
	LLARS_PressHotkey("Skillbar")

	LLARS_Sleep("Sleep Short")

	LLARS_Click("Item")

	LLARS_RandomSleepThisLoop := LLARS_RandomSleepRoll()

	saf1 := LLARS_ConfigRead("Sleep Disassemble", "min", "ERROR")
	saf2 := LLARS_ConfigRead("Sleep Disassemble", "max", "ERROR")
	Random, SleepAmount, %saf1%, %saf2%
	if (LLARS_RandomSleepThisLoop)
		LLARS_EstimatedSleep(SleepAmount)
	else
		LLARS_FinalSleep(SleepAmount)

	LLARS_RandomSleep()
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\..\Core\LLARS_ScriptBootstrap.ahk
