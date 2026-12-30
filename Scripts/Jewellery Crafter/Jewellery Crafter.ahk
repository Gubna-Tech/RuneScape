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
		LLARS_SetStatus("Banking", "Jewellery")
		LLARS_RedClick("Bank Prime")

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Loading Preset", "Jewellery")
		LLARS_PressHotkey("Bank Preset")

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Moving", "Furnace")
		LLARS_RedClick("Furnace")

		LLARS_Sleep("Sleep Walk")

		x1 := LLARS_ConfigRead("bar", "xmin", "")
		x2 := LLARS_ConfigRead("bar", "xmax", "")
		y1 := LLARS_ConfigRead("bar", "ymin", "")
		y2 := LLARS_ConfigRead("bar", "ymax", "")
		Random, x, %x1%, %x2%
		Random, y, %y1%, %y2%
		if !LLARS_WaitForRuneScape("MouseMove")
			return
		LLARS_InputMouseMove(x, y)

		LLARS_Sleep("Sleep Brief")

		scrollMin := LLARS_ConfigRead("Scroll", "min", "")
		scrollMax := LLARS_ConfigRead("Scroll", "max", "")
		Random, ScrollRand, %scrollMin%, %scrollMax%

		Loop, % ScrollRand
		{
			LLARS_PressKey("WheelDown")
			Random, ScrollSleep, 50, 250
			Sleep, %ScrollSleep%
		}

		LLARS_Sleep("Sleep Brief")

		LLARS_Click("bar")

		LLARS_Sleep("Sleep Short")

		LLARS_Click("item")

		LLARS_Sleep("Sleep Brief")

		MouseGetPos, clickX, clickY
		NaturalClick(clickX, clickY)

		LLARS_Sleep("Sleep Short")

	}
	else
	{
		LLARS_SetStatus("Banking", "Jewellery")
		LLARS_RedClick("Bank Main")

		LLARS_Sleep("Sleep Walk")

		LLARS_SetStatus("Loading Preset", "Jewellery")
		LLARS_PressHotkey("Bank Preset")

		LLARS_RandomSleep()

		LLARS_Sleep("Sleep Short")

		LLARS_SetStatus("Moving", "Furnace")
		LLARS_RedClick("Furnace")

		LLARS_Sleep("Sleep Walk")

	}

	LLARS_SetStatus("Crafting", "Jewellery")
	LLARS_PressKey("Space")

	LLARS_Sleep("Sleep Craft", true)
}

; SCRIPT_EDIT_END_4C4C415253

; ==================================================================
; |     >>> END SCRIPT EDITING <<<     >>> END SCRIPT EDITING <<<  |
; ==================================================================

return
; Loads the required LLARS Core bootstrap.
#Include %A_ScriptDir%\..\..\Core\LLARS_ScriptBootstrap.ahk
