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

	LLARS_SetStatus("Banking", "Gems")
	LLARS_RedClick("Bank")

	LLARS_Sleep("Sleep Short")

	LLARS_SetStatus("Loading Preset", "Gems")
	LLARS_PressHotkey("Bank Preset")

	LLARS_RandomSleep()

	LLARS_Sleep("Sleep Short")

	LLARS_SetStatus("Cutting", "Gems")
	LLARS_PressHotkey("Skillbar")

	LLARS_Sleep("Sleep Short")

	LLARS_PressKey("Space")

	LLARS_Sleep("Sleep Craft", true)
}

; Declarative timing model: no total runtime is hard-coded. Values continue to
; come from Config.ini, and Random Sleep keeps its configured probability.
LLARS_RuntimeEstimateMetadata()
{
	model := LLARS_RuntimeMetadataCreate("modeled")
	LLARS_RuntimeMetadataAddSection(model, "Sleep Short", 3)
	LLARS_RuntimeMetadataAddRandomSleep(model)
	LLARS_RuntimeMetadataAddSection(model, "Sleep Craft", 1, "both", 1.0, "script", true)
	return model
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\Core\LLARS_ScriptBootstrap.ahk
