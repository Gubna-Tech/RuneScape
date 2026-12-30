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

	LLARS_SetStatus("Collecting", "Pool of Slime")
	LLARS_RedClick("Pool of Slime")

	LLARS_Sleep("Sleep Collect")

	LLARS_Click("Bucket of Slime")

	LLARS_Sleep("Sleep Brief")

	LLARS_SetStatus("Noting", "Slime")
	LLARS_Click("Magic Notepaper")

	LLARS_RandomSleepThisLoop := LLARS_RandomSleepRoll()

	sa1 := LLARS_ConfigRead("Sleep Short", "min", "ERROR")
	sa2 := LLARS_ConfigRead("Sleep Short", "max", "ERROR")
	Random, SleepAmount, %sa1%, %sa2%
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
