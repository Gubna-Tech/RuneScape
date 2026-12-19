; ================================================================
; |     AHK CONFIG     -     AHK CONFIG     -     AHK CONFIG     |
; ================================================================
#Requires AutoHotkey v1.1.37.02
#SingleInstance Force
#Include %A_ScriptDir%\..\Core\LLARS_Visual.ahk
#Include %A_ScriptDir%\..\Core\LLARS_Config.ahk
SetBatchLines, -1


SplitPath, A_ScriptDir, , GeneratorRoot
GeneratorScriptsRoot := GeneratorRoot . "\Scripts"
GeneratorOutputParent := GeneratorScriptsRoot
GeneratorMESRoot := GeneratorRoot . "\Scripts - Menu Entry Swapper"
GeneratorSequenceFamily := "Normal"
GeneratorSequenceBankingMethod := "Standard banking (Bank Preset)"
GeneratorMainBankingMethod := "Standard banking (Bank Preset)"
GeneratorKeyPickerHWND := 0
GeneratorKeyPickerSearch := ""
GeneratorKeyPickerCategory := "All keys"
GeneratorKeyPickerList := ""
GeneratorSequencePage := 1
GeneratorStartCloseHwnd := 0
GeneratorSequenceBuildNavHwnd := 0
GeneratorSequenceReviewNavHwnd := 0
GeneratorCodePreviewHWND := 0
GeneratorCodeSourceHwnd := 0
GeneratorCodeConfigHwnd := 0
GeneratorDockVisible := false
GeneratorDockCodeHwnd := 0
GeneratorRunOrderEditHwnd := 0
GeneratorRuntimeEstimateHWND := 0
GeneratorRuntimeEstimateRuns := 10
GeneratorSequenceFamilyParents := {Normal:GeneratorScriptsRoot, MES:GeneratorMESRoot}
GeneratorSequenceOutputParent := GeneratorScriptsRoot
GeneratorBankingHWND := 0
GeneratorBankingChoice := "Normal LLARS"
GeneratorTemplateChoice := "RunCount - Basic Loop"
GeneratorMainLLARSHWND := Generator_FindMainLLARS()
GeneratorSequence := []
GeneratorActionCatalog := {}
GeneratorActionLookup := {}
GeneratorSequenceHWND := 0
GeneratorActionEditorHWND := 0
GeneratorFlowEditorHWND := 0
GeneratorCustomEditorHWND := 0
GeneratorEditingIndex := 0
GeneratorEditingFunction := ""
GeneratorEditingMode := ""
GeneratorEditingParameterCount := 0
GeneratorEditingFlowIndex := 0
GeneratorEditingCustomIndex := 0
GeneratorConfigSections := {}
GeneratorConfigRequirements := {}
GeneratorConfigHWND := 0
GeneratorConfigEditorHWND := 0
GeneratorConfigEditingKey := ""
GeneratorConfigEditingFieldCount := 0
GeneratorConfigEditorTimingExact := {}
GeneratorConfigTypeLookup := {}
GeneratorConfigImportedCount := 0
GeneratorCapabilitySnapshot := ""
GeneratorCapabilityError := ""
GeneratorPreflightReport := ""
GeneratorStarterCatalog := []
GeneratorStarterLookup := {}
GeneratorStarterHWND := 0
GeneratorStarterChoice := ""
GeneratorRuntimePreview := ""
GeneratorCreatorCategory := "Utility"
GeneratorCreatorDifficulty := "Easy"
GeneratorCreatorDescription := "Created with LLARS Script Generator."
GeneratorCreatorAuthor := ""
GeneratorTargetExe := ""
GeneratorRegisterSelector := 1
GeneratorCreatedAHK := ""
GeneratorCreatedFolder := ""
GeneratorOpenProjectPath := ""
GeneratorOpenProjectSource := ""
GeneratorOpenProjectConfig := ""
GeneratorOpenProjectHash := ""
GeneratorOpenConfigHash := ""
GeneratorOpenProjectRegister := -1
GeneratorOpenProjectFileHash := ""
GeneratorOpenConfigDisk := ""
GeneratorOpenConfigOriginal := {}
GeneratorSyncingScriptName := false
; Optional file chosen by Launcher's Edit Scripts picker (never executed).
GeneratorRequestedScript := (IsObject(A_Args) && A_Args.Length() >= 1) ? A_Args[1] : ""

LLARS_VisualEnsureIcon(GeneratorRoot)
if !LLARS_CheckConfigCompatibility(GeneratorRoot)
    ExitApp

Generator_GetTemplate(GeneratorTemplateChoice, GeneratorSourceFolder, GeneratorSourceScript, GeneratorDescription)

Gui, 1:New, +OwnDialogs +AlwaysOnTop -ToolWindow +E0x40000 +HwndGeneratorGuiHWND +LabelGenerator
Gui, 1:Default
LLARS_VisualPrepare("1", 11)
LLARS_VisualAccent("1", 790)
LLARS_VisualBanner("1", 790, 106)
Gui, Font, % LLARS_ThemeFont("s21 Bold cFFFFFF"), Bahnschrift
Gui, Add, Text, x25 y17 w740 h38 Center BackgroundTrans, LLARS CREATOR STUDIO
Gui, Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
Gui, Add, Text, x35 y59 w720 h30 Center BackgroundTrans, Create and edit your own scripts without writing code.

LLARS_VisualCard("1", 18, 119, 754, 152)
Gui, Font, % LLARS_ThemeFont("s13 Bold c183352"), Segoe UI
Gui, Add, Text, x35 y129 w720 h30 BackgroundTrans, 1  Give your script a name
Gui, Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
Gui, Add, Text, x36 y168 w113 h27 BackgroundTrans, Script name
Gui, Add, Edit, x163 y161 w586 h32 vGeneratorScriptName hwndGeneratorScriptNameHwnd gGeneratorScriptIdentityChanged
Gui, Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
Gui, Add, Text, x36 y212 w113 h27 BackgroundTrans, Banking type
Gui, Add, DropDownList, x163 y206 w586 vGeneratorMainBankingMethod gGeneratorMainBankingChanged Choose1, Standard banking (Bank Preset)|Menu Entry Swapper (no preset)
Gui, Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
Gui, Add, Text, x163 y239 w586 h22 BackgroundTrans, Not sure? Keep Standard. You can change it in the Builder.

LLARS_VisualCard("1", 18, 280, 754, 208)
Gui, Font, % LLARS_ThemeFont("s13 Bold c183352"), Segoe UI
Gui, Add, Text, x35 y291 w720 h28 BackgroundTrans, 2  Choose how to begin
Gui, Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
Gui, Add, Text, x36 y326 w708 h26 BackgroundTrans, Examples are the easiest way to learn. All steps can be changed later.
Gui, Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui, Add, Button, x36 y367 w341 h46 gGeneratorStartExample Default, Start With an Example
Gui, Add, Button, x393 y367 w356 h46 gGeneratorStartBlank, Build From Scratch
Gui, Add, Button, x36 y428 w713 h40 gGeneratorOpenSaved, Open an Existing Creator Script

LLARS_VisualCard("1", 18, 498, 754, 112)
Gui, Font, % LLARS_ThemeFont("s12 Bold c183352"), Segoe UI
Gui, Add, Text, x35 y508 w714 h26 BackgroundTrans, Optional: code templates for experienced users
Gui, Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
Gui, Add, DropDownList, x36 y549 w470 vGeneratorTemplateChoice gGeneratorTemplateChanged Choose1, RunCount - Basic Loop|RunCount - Advanced Loop|Timer|MultiTimer|Color Detection|Multi Color Detection
Gui, Add, Button, x518 y545 w231 h36 gGeneratorCreate, Copy Code Template
; Preserve the existing description as a registered control for template updates.
Gui, Add, Text, x36 y585 w713 h19 vGeneratorDescription BackgroundTrans, %GeneratorDescription%
Gui, Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui, 1:Add, Button, x605 y621 w167 h40 +HwndGeneratorStartCloseHwnd gGeneratorClose, Close
Gui, Show, w790 h676, LLARS Creator Studio
LLARS_VisualFinish("1")
GuiControl, Focus, GeneratorScriptName
SendMessage, 0xB1, -1, -1,, % "ahk_id " . GeneratorScriptNameHwnd
if (GeneratorRequestedScript != "")
    SetTimer, GeneratorOpenRequestedFromLauncher, -100
return

GeneratorOpenRequestedFromLauncher:
; Wait for normal UI creation before loading; no game or AHK script runs.
requestedScript := GeneratorRequestedScript
GeneratorRequestedScript := ""
if (requestedScript != "")
{
    Generator_ShowSequenceBuilder()
    Generator_OpenExistingCreatorProject(requestedScript)
}
return

~*Esc::
if (GeneratorGuiHWND && WinActive("ahk_id " . GeneratorGuiHWND))
{
	GoSub, GeneratorClose
}
return

GeneratorTemplateChanged:
Gui, Submit, NoHide
Generator_GetTemplate(GeneratorTemplateChoice, GeneratorSourceFolder, GeneratorSourceScript, GeneratorDescription)
GuiControl,, GeneratorDescription, %GeneratorDescription%
return

GeneratorOpenSequenceBuilder:
Generator_ShowSequenceBuilder()
return

GeneratorStartExample:
Gui, 1:Submit, NoHide
Generator_ShowSequenceBuilder()
Generator_ShowStarterTemplates()
return

GeneratorStartBlank:
Gui, 1:Submit, NoHide
Generator_ShowSequenceBuilder()
return

GeneratorOpenSaved:
Gui, 1:Submit, NoHide
Generator_ShowSequenceBuilder()
Generator_OpenExistingCreatorProject()
return

GeneratorMainBankingChanged:
GuiControlGet, selectedBanking, 1:, GeneratorMainBankingMethod
Generator_ApplyUserBankingChoice(Generator_BankingModeFromLabel(selectedBanking))
return

GeneratorScriptIdentityChanged:
; Read only the edited field. Full GUI Submit and project preflight are too
; expensive for a keystroke and can make the edit control appear frozen.
if (GeneratorSyncingScriptName)
    return
GuiControlGet, GeneratorScriptName, 1:, GeneratorScriptName
if (GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
{
    GeneratorSyncingScriptName := true
    GuiControl, Sequence:, GeneratorSequenceScriptName, %GeneratorScriptName%
    GeneratorSyncingScriptName := false
}
return

GeneratorCreate:
Gui, Submit, NoHide
GeneratorScriptName := Trim(GeneratorScriptName)
GeneratorOutputParent := RTrim(GeneratorOutputParent, "\")

if (GeneratorScriptName = "")
{
	MsgBox, 0x40030, LLARS Script Generator, Enter a script name first.
	return
}

if RegExMatch(GeneratorScriptName, "[\\/:*?""<>|]")
{
	MsgBox, 0x40030, LLARS Script Generator, The script name contains a character Windows cannot use in a file or folder name.
	return
}

if RegExMatch(GeneratorScriptName, "[\. ]$")
{
	MsgBox, 0x40030, LLARS Script Generator, The script name cannot end with a period or space.
	return
}

GeneratorReservedName := GeneratorScriptName
StringUpper, GeneratorReservedName, GeneratorReservedName
if RegExMatch(GeneratorReservedName, "^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$")
{
	MsgBox, 0x40030, LLARS Script Generator, That name is reserved by Windows. Please choose a different script name.
	return
}

if (GeneratorScriptName = "." || GeneratorScriptName = "..")
{
	MsgBox, 0x40030, LLARS Script Generator, Please choose a different script name.
	return
}

if !FileExist(GeneratorOutputParent)
{
	MsgBox, 0x40030, LLARS Script Generator, The selected output folder no longer exists.
	return
}

if !Generator_IsInsideRoot(GeneratorOutputParent, GeneratorScriptsRoot)
{
	MsgBox, 0x40030, LLARS Script Generator, Choose the Scripts folder or one of its subfolders so the shared Core bootstrap can be found.
	return
}

Gui, 1:+OwnDialogs
FileSelectFolder, selectedFinalFolder, *%GeneratorOutputParent%, 3, Final step: choose where to save your new LLARS script
if (ErrorLevel || selectedFinalFolder = "")
    return
if !Generator_IsInsideRoot(selectedFinalFolder, GeneratorScriptsRoot)
{
    MsgBox, 0x40030, LLARS Script Generator, Select the LLARS Scripts folder or one of its subfolders; scripts need access to the shared framework.
    return
}
GeneratorOutputParent := RTrim(selectedFinalFolder, "\")
Generator_GetTemplate(GeneratorTemplateChoice, GeneratorSourceFolder, GeneratorSourceScript, GeneratorDescription)
GeneratorSourcePath := A_ScriptDir . "\" . GeneratorSourceFolder
GeneratorSourceAHK := GeneratorSourcePath . "\" . GeneratorSourceScript
GeneratorSourceConfig := GeneratorSourcePath . "\Config.ini"
GeneratorDestination := GeneratorOutputParent . "\" . GeneratorScriptName
GeneratorDestinationAHK := GeneratorDestination . "\" . GeneratorScriptName . ".ahk"

if !FileExist(GeneratorSourceAHK) || !FileExist(GeneratorSourceConfig)
{
	MsgBox, 0x40010, LLARS Script Generator, The selected template files could not be found.`n`nPlease restore the original Templates folder.
	return
}

if FileExist(GeneratorDestination)
{
	MsgBox, 0x40030, LLARS Script Generator, A folder named "%GeneratorScriptName%" already exists in the selected location.`n`nChoose a different script name or output folder.
	return
}

FileCreateDir, %GeneratorDestination%
if (ErrorLevel)
{
	MsgBox, 0x40010, LLARS Script Generator, The destination folder could not be created.
	return
}

FileCopy, %GeneratorSourceAHK%, %GeneratorDestinationAHK%, 0
if (ErrorLevel)
{
	FileRemoveDir, %GeneratorDestination%, 1
	MsgBox, 0x40010, LLARS Script Generator, The script template could not be copied.
	return
}

FileCopy, %GeneratorSourceConfig%, %GeneratorDestination%\Config.ini, 0
if (ErrorLevel)
{
	FileRemoveDir, %GeneratorDestination%, 1
	MsgBox, 0x40010, LLARS Script Generator, Config.ini could not be copied.
	return
}


if !Generator_WriteInstructionsDraft(GeneratorDestination, GeneratorScriptName, GeneratorTemplateChoice)
{
    FileRemoveDir, %GeneratorDestination%, 1
    MsgBox, 0x40010, LLARS Script Generator, Could not create the draft instructions. Script creation was rolled back.
    return
}
Gui, Destroy
MsgBox, 0x40044, LLARS Script Generator, Script and editable Instructions.txt created.`n`n%GeneratorDestinationAHK%`n`nEdit Instructions.txt, then in Launcher choose Add a Script > Add .ahk Script. Import the created folder with your author; then use Share Scripts from Launcher.`n`nOpen the folder now?
IfMsgBox, Yes
	Run, explorer.exe "%GeneratorDestination%"
Generator_ReturnToLLARS()
ExitApp
return

GeneratorClose:
GeneratorGuiClose:
GeneratorGuiEscape:
GuiClose:
GuiEscape:
; Every exit route from the welcome screen calls the same explicit handler.
Generator_RequestExit()
return

Generator_RequestExit()
{
    global GeneratorSequence, GeneratorOpenProjectPath
    ; The welcome window can remain open behind a builder or a child dialog.
    ; Own the confirmation to keep it in front of the always-on-top Creator.
    Gui, 1:+OwnDialogs
    if (IsObject(GeneratorSequence) && GeneratorSequence.Length() > 0)
    {
        message := GeneratorOpenProjectPath != "" ? "Close Creator Studio? Any changes not saved to your Creator project will be lost." : "Close Creator Studio? Any script steps not created or saved yet will be lost."
        MsgBox, 0x40024, LLARS Creator Studio, %message%`n`nChoose Yes to close, or No to keep editing.
        IfMsgBox, No
            return false
    }
    Generator_ReturnToLLARS()
    ExitApp
    return true
}

Generator_GetTemplate(choice, ByRef sourceFolder, ByRef sourceScript, ByRef description)
{
	if (choice = "RunCount - Advanced Loop")
	{
		sourceFolder := "RunCount\Advanced Loop"
		sourceScript := "Advanced Loop Script Template.ahk"
		description := "RunCount: first loop differs from the loops that follow."
	}
	else if (choice = "Timer")
	{
		sourceFolder := "Timer"
		sourceScript := "Timer Script Template.ahk"
		description := "Timer: repeat task logic for a user-selected duration."
	}
	else if (choice = "MultiTimer")
	{
		sourceFolder := "MultiTimer"
		sourceScript := "MultiTimer Script Template.ahk"
		description := "MultiTimer: run several independent recurring timed actions."
	}
	else if (choice = "Color Detection")
	{
		sourceFolder := "Color"
		sourceScript := "Color Detection Script Template.ahk"
		description := "Color Detection: react when a configured RuneScape pixel matches."
	}
	else if (choice = "Multi Color Detection")
	{
		sourceFolder := "MultiColor"
		sourceScript := "Multi Color Detection Script Template.ahk"
		description := "Multi Color: watch several pixels and map each target color to its own action."
	}
	else
	{
		sourceFolder := "RunCount\Basic Loop"
		sourceScript := "Basic Loop Script Template.ahk"
		description := "RunCount: repeat the same automation for a fixed number of loops."
	}
}

Generator_ReturnToLLARS()
{
	global GeneratorMainLLARSHWND

	DetectHiddenWindows, On
	if (GeneratorMainLLARSHWND && WinExist("ahk_id " . GeneratorMainLLARSHWND))
	{
		WinShow, % "ahk_id " . GeneratorMainLLARSHWND
		WinActivate, % "ahk_id " . GeneratorMainLLARSHWND
		return
	}

	GeneratorMainLLARSHWND := Generator_FindMainLLARS()
	if (GeneratorMainLLARSHWND)
	{
		WinShow, % "ahk_id " . GeneratorMainLLARSHWND
		WinActivate, % "ahk_id " . GeneratorMainLLARSHWND
	}
}

Generator_FindMainLLARS()
{
	DetectHiddenWindows, On
	WinGet, GeneratorWindowList, List, ahk_class AutoHotkeyGUI
	Loop, %GeneratorWindowList%
	{
		GeneratorWindowHWND := GeneratorWindowList%A_Index%
		WinGetTitle, GeneratorWindowTitle, ahk_id %GeneratorWindowHWND%
		if (GeneratorWindowTitle = "LLARS" || InStr(GeneratorWindowTitle, "LLARS - v") = 1)
			return GeneratorWindowHWND
	}

	return 0
}

Generator_IsInsideRoot(path, root)
{
	path := RTrim(path, "\")
	root := RTrim(root, "\")
	StringLower, pathLower, path
	StringLower, rootLower, root

	if (pathLower = rootLower)
		return true

	return (SubStr(pathLower, 1, StrLen(rootLower) + 1) = rootLower . "\")
}

; ================================================================
; |     SEQUENCE BUILDER     -     SEQUENCE BUILDER              |
; ================================================================

GeneratorSequenceCategoryChanged:
Gui, Sequence:Submit, NoHide
Generator_RefreshActionChoices(GeneratorActionCategory)
return

GeneratorSequenceActionChanged:
Gui, Sequence:Submit, NoHide
Generator_UpdateActionHelp(GeneratorActionCategory, GeneratorActionChoice)
return

GeneratorSequenceAdvancedChanged:
Gui, Sequence:Submit, NoHide
Generator_RefreshActionLibrary(GeneratorSequenceAdvanced)
; Reflow the toolbar instead of covering Live Code or closing an open dock.
Generator_LayoutActionToolbar(GeneratorSequenceAdvanced)
return

GeneratorSequenceAddAction:
Gui, Sequence:Submit, NoHide
GeneratorKey := GeneratorActionCategory . "|" . GeneratorActionChoice
if !GeneratorActionLookup.HasKey(GeneratorKey)
{
	MsgBox, 0x40030, LLARS Sequence Builder, Choose a step from the list first, then click Add This Step.
	return
}
Generator_OpenActionEditor(0, GeneratorActionLookup[GeneratorKey])
return

GeneratorCreatorHelpOpen:
Gui, Sequence:Submit, NoHide
key := GeneratorActionCategory . "|" . GeneratorActionChoice
chosen := GeneratorActionLookup.HasKey(key) ? GeneratorActionLookup[key] : ""
Generator_ShowCreatorHelp(chosen)
return

GeneratorSequenceQuickClick:
Generator_QuickAction("LLARS_Click")
return

GeneratorSequenceQuickKey:
Generator_QuickAction("LLARS_PressKey")
return

GeneratorSequenceQuickWait:
Generator_QuickAction("LLARS_Sleep")
return

GeneratorSequenceAddFlow:
Generator_OpenFlowEditor(0)
return

GeneratorSequenceAddCustom:
Generator_OpenCustomEditor(0)
return

GeneratorCreatorHelpFilter:
Gui, APIHelp:Submit, NoHide
Generator_RefreshCreatorHelp()
return

GeneratorCreatorHelpSelected:
; The clicked item is shown immediately; a deferred native ListView read
; then resolves any AHK v1 selection/focus notification ordering.
if (A_EventInfo > 0 && (A_GuiEvent = "Normal" || A_GuiEvent = "DoubleClick"))
    Generator_UpdateCreatorHelpSelection(A_EventInfo)
if (A_GuiEvent = "Normal" || A_GuiEvent = "DoubleClick" || A_GuiEvent = "I" || A_GuiEvent = "K")
    SetTimer, GeneratorCreatorHelpDeferredSelection, -35
return

; Some Windows ListView styles fire the focus notification before selection is
; committed. Poll while this small reference is visible so single-click and
; keyboard selection work regardless of the event ordering on that machine.
GeneratorCreatorHelpSelectionPoll:
if (GeneratorCreatorHelpHWND && WinExist("ahk_id " . GeneratorCreatorHelpHWND))
    Generator_ReferenceRefreshFromNativeSelection()
else
    SetTimer, GeneratorCreatorHelpSelectionPoll, Off
return

GeneratorCreatorHelpDeferredSelection:
if (GeneratorCreatorHelpHWND && WinExist("ahk_id " . GeneratorCreatorHelpHWND))
    Generator_ReferenceRefreshFromNativeSelection()
return

GeneratorCreatorHelpClose:
GeneratorCreatorHelpEscape:
SetTimer, GeneratorCreatorHelpDeferredSelection, Off
SetTimer, GeneratorCreatorHelpSelectionPoll, Off
Gui, APIHelp:Destroy
GeneratorCreatorHelpHWND := 0
GeneratorCreatorHelpListHwnd := 0
GeneratorCreatorHelpDetailsHwnd := 0
return

GeneratorActionEditorHelp:
Generator_ShowCreatorHelp(GeneratorEditingFunction)
return

GeneratorActionEditorPreviewChanged:
Generator_UpdateStatusEditorPreview()
return

GeneratorActionKeyCategoryChanged:
Generator_ActionKeyCategoryChanged()
return

GeneratorActionChooseKey:
Generator_ShowKeyPicker()
return

GeneratorKeyPickerFilterChanged:
Generator_RefreshKeyPicker()
return

GeneratorKeyPickerListEvent:
if (A_GuiEvent = "I" || A_GuiEvent = "Normal")
    Generator_UpdateKeyDeliveryHint()
if (A_GuiEvent = "DoubleClick")
    Generator_UseKeyPickerSelection()
return

GeneratorKeyPickerUse:
Generator_UseKeyPickerSelection()
return

GeneratorKeyPickerCancel:
GeneratorKeyPickerClose:
GeneratorKeyPickerEscape:
Gui, KeyPick:Destroy
GeneratorKeyPickerHWND := 0
return

GeneratorKeyPickerAdvanced:
Generator_ActionCustomKey()
return

GeneratorActionCustomKey:
Generator_ActionCustomKey()
return

GeneratorActionEditorProgressChanged:
Generator_UpdateStepProgressPreview()
return

GeneratorSequenceListEvent:
if (A_GuiEvent = "DoubleClick")
    Generator_EditSelectedSequence()
return

GeneratorSequenceEdit:
Generator_EditSelectedSequence()
return

GeneratorSequenceDuplicate:
Generator_DuplicateSelectedSequence()
return

GeneratorSequenceDelete:
Generator_DeleteSelectedSequence()
return

GeneratorSequenceMoveUp:
Generator_MoveSelectedSequence(-1)
return

GeneratorSequenceMoveDown:
Generator_MoveSelectedSequence(1)
return

GeneratorSequenceCreate:
Generator_CreateSequenceScript()
if (GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
{
    GuiControlGet, currentBuilderPage, Sequence:, GeneratorSequencePage
    Generator_UpdateBuilderNavigation(currentBuilderPage)
}
return

GeneratorSequenceOpenProject:
Generator_OpenExistingCreatorProject()
Generator_UpdateBuilderNavigation(1)
return

GeneratorSequenceSaveProject:
Generator_SaveLoadedCreatorProject()
return

GeneratorSequenceBeginnerHelp:
Generator_ShowBeginnerGuide()
return

GeneratorGuideBack:
if (GeneratorGuidePage > 1)
    GeneratorGuidePage--
Generator_UpdateGuidePage()
GuiControl, Guide:Focus, % (GeneratorGuidePage > 1 ? "GeneratorGuideBackButton" : "GeneratorGuideNextButton")
return

GeneratorGuideNext:
if (GeneratorGuidePage < Generator_GuidePageCount())
    GeneratorGuidePage++
Generator_UpdateGuidePage()
GuiControl, Guide:Focus, % (GeneratorGuidePage < Generator_GuidePageCount() ? "GeneratorGuideNextButton" : "GeneratorGuideBackButton")
return

GeneratorGuideDoThis:
page := GeneratorGuidePage
Gui, Guide:Destroy
if (page = 1)
    Generator_ShowStarterTemplates()
else if (page = 2)
{
    Generator_SelectBuilderPage(1)
    ; First beginner action: open the editable Click form immediately.
    Generator_QuickAction("LLARS_Click")
}
else if (page = 3)
{
    Generator_SelectBuilderPage(2)
    Generator_ShowConfigManager()
    Generator_OpenConfigEditor()  ; New saved coordinate, ready to name.
}
else if (page = 4)
{
    Generator_SelectBuilderPage(1)
    ; Opens the actual Pixel Matches condition editor and its setup references.
    Generator_OpenActionEditor(0, "LLARS_PixelMatches")
}
else if (page = 5)
{
    Generator_SelectBuilderPage(1)
    Generator_OpenFlowEditor(0)
}
else if (page = 6)
{
    Generator_SelectBuilderPage(1)
    Generator_ShowBankingWorkflow()
}
else if (page = 7)
{
    Generator_SelectBuilderPage(1)
    Generator_QuickAction("LLARS_Sleep")
}
else if (page = 8)
{
    Generator_SelectBuilderPage(2)
    Generator_ShowConfigManager()
}
else if (page = 9)
{
    Generator_SelectBuilderPage(2)
    Generator_ShowRunOrder()
}
else if (page = 10)
{
    Generator_SelectBuilderPage(2)
    Generator_ReviewOpenFirstFix()
}
else
    Generator_OpenExistingCreatorProject()
return

GeneratorGuideClose:
GeneratorGuideEscape:
Gui, Guide:Destroy
return

GeneratorSequenceIdentity:
Generator_ShowScriptDetails()
return

GeneratorIdentitySave:
Generator_SaveScriptDetails()
return

GeneratorIdentityCancel:
GeneratorIdentityClose:
GeneratorIdentityEscape:
Gui, Identity:Destroy
return

GeneratorCreatedOpenSource:
Run, notepad.exe "%GeneratorCreatedAHK%"
return

GeneratorCreatedOpenFolder:
Run, explorer.exe "%GeneratorCreatedFolder%"
return

GeneratorCreatedEditInstructions:
if FileExist(GeneratorCreatedFolder . "\Instructions.txt")
    Run, % "notepad.exe """ . GeneratorCreatedFolder . "\Instructions.txt"""
else
    MsgBox, 0x40030, LLARS Instructions, The instructions file is missing. Add Instructions.txt to your script folder before sharing.
return

GeneratorCreatedOpenSelector:
; Selector takes its authoritative Creator registry snapshot on startup.
; Launching it anew ensures newly registered scripts are visible immediately.
Run, "%A_AhkPath%" "%GeneratorRoot%\LLARS Launcher.ahk", %GeneratorRoot%, UseErrorLevel
if (ErrorLevel)
    MsgBox, 0x40030, LLARS Launcher, Could not open Launcher. Close an existing launcher and open LLARS Launcher.ahk from the LLARS folder.
return

GeneratorCreatedTest:
MsgBox, 0x40034, LLARS Script Test, Testing executes real input automation. Configure Setup first and only proceed on a safe test screen. Launch this generated script now?
IfMsgBox, No
	return
Run, "%A_AhkPath%" "%GeneratorCreatedAHK%", %GeneratorCreatedFolder%, UseErrorLevel
if (ErrorLevel)
	MsgBox, 0x40010, LLARS Script Test, AutoHotkey could not launch the generated script. Review its path and setup.
return

GeneratorCreatedClose:
GeneratorCreatedEscape:
Gui, Created:Destroy
return

GeneratorSequenceClear:
if !IsObject(GeneratorSequence) || GeneratorSequence.Length() = 0
	return
MsgBox, 0x40034, LLARS Sequence Builder, Clear every action from the current sequence?
IfMsgBox, No
	return
GeneratorSequence := []
Generator_ReconcileConfigRequirements(true)
Generator_RefreshSequence()
return

GeneratorSequenceSize:
if (A_EventInfo != 1)
    Generator_ResizeBuilder(A_GuiHeight)
return

GeneratorSequenceClose:
GeneratorSequenceEscape:
Generator_SyncScriptNameToMain()
Gui, Preview:Destroy
GeneratorCodePreviewHWND := 0
GeneratorDockVisible := false
Gui, Sequence:Destroy
GeneratorSequenceHWND := 0
Gui, 1:Show
LLARS_VisualWindow(GeneratorGuiHWND)
return

GeneratorActionEditorSave:
Generator_SaveActionEditor()
return

GeneratorActionEditorCancel:
GeneratorActionEditorClose:
GeneratorActionEditorEscape:
Gui, ActionEdit:Destroy
GeneratorActionEditorHWND := 0
return

GeneratorFlowTypeChanged:
Gui, FlowEdit:Submit, NoHide
Generator_UpdateFlowCountVisibility(GeneratorFlowType)
return

GeneratorFlowEditorSave:
Generator_SaveFlowEditor()
return

GeneratorFlowEditorCancel:
GeneratorFlowEditorClose:
GeneratorFlowEditorEscape:
Gui, FlowEdit:Destroy
GeneratorFlowEditorHWND := 0
return

GeneratorCustomEditorSave:
Generator_SaveCustomEditor()
return

GeneratorCustomEditorCancel:
GeneratorCustomEditorClose:
GeneratorCustomEditorEscape:
Gui, CustomEdit:Destroy
GeneratorCustomEditorHWND := 0
return

GeneratorSequenceSetupPreview:
Generator_ShowSetupRequirements()
return

GeneratorRequirementsEdit:
Gui, Requirements:Destroy
Generator_ShowConfigManager()
return

GeneratorRequirementsClose:
GeneratorRequirementsGuiClose:
GeneratorRequirementsGuiEscape:
Gui, Requirements:Destroy
return

GeneratorSequenceRunOrder:
Generator_ShowRunOrder()
return

GeneratorSequencePreflightDetails:
Generator_ShowPreflightDetails()
return

GeneratorSequenceFixFirst:
Generator_ReviewOpenFirstFix()
return

GeneratorSequenceValidate:
Generator_ValidateCurrentProject()
return

GeneratorSequenceTestSelected:
Generator_TestSelectedAction()
return

GeneratorSequenceRuntimeDetails:
Generator_ShowRuntimeEstimate()
return

GeneratorRunOrderClose:
RunOrderGuiClose:
RunOrderGuiEscape:
Gui, RunOrder:Destroy
return

GeneratorSequenceFamilyChanged:
GuiControlGet, selectedBanking, Sequence:, GeneratorSequenceBankingMethod
Generator_ApplyUserBankingChoice(Generator_BankingModeFromLabel(selectedBanking))
return

GeneratorSequenceScriptNameChanged:
if (GeneratorSyncingScriptName)
    return
; This label fires for EVERY typed character. Do not submit the whole Builder,
; write back into either Edit, or run disk/Selector/scaffold validation here.
; Keep the model current; synchronize the hidden main GUI on review/close/save.
GuiControlGet, GeneratorSequenceScriptName, Sequence:, GeneratorSequenceScriptName
GeneratorScriptName := GeneratorSequenceScriptName
if (GeneratorCodePreviewHWND && WinExist("ahk_id " . GeneratorCodePreviewHWND))
    SetTimer, GeneratorLiveCodeNameRefresh, -180
return

GeneratorLiveCodeNameRefresh:
if (GeneratorCodePreviewHWND && WinExist("ahk_id " . GeneratorCodePreviewHWND))
    Generator_UpdatePreview()
return

GeneratorSequencePageChanged:
; Read the selected tab by text OR index; AHK v1 Tab2 returns tab text.
; This must never misidentify REVIEW as BUILD or open a new code window.
generatorPageNow := Generator_CurrentBuilderPage()
Generator_UpdateBuilderNavigation(generatorPageNow)
if (generatorPageNow = 2)
{
    Generator_SyncScriptNameToMain()
    Generator_RefreshCreatorPreflight()
}
return

GeneratorSequenceReviewPage:
Generator_SelectBuilderPage(2)
return

GeneratorDockToggle:
; Live Code ALWAYS expands the current Builder HWND; it never creates Preview.
Generator_ToggleCodeDock()
return

GeneratorCodePreview:
; This separate complete AHK + Config.ini viewer belongs to Check & Save only.
Generator_ShowCodePreview()
return

GeneratorPreviewClose:
GeneratorPreviewGuiClose:
GeneratorPreviewGuiEscape:
Gui, Preview:Destroy
GeneratorCodePreviewHWND := 0
return

GeneratorSequenceBuildPage:
Generator_SelectBuilderPage(1)
return

; Keep the native tab control for AHK v1's reliable page ownership, but
; present the navigation as two large LLARS-style buttons over its tab header.
Generator_CurrentBuilderPage()
{
    GuiControlGet, selected, Sequence:, GeneratorSequencePage
    ; AHK v1's tab GuiControlGet returns the selected tab's label, not
    ; consistently its one-based index. Accept both forms intentionally.
    return (selected = "REVIEW" || selected = 2) ? 2 : 1
}

Generator_SelectBuilderPage(page)
{
    global GeneratorSequenceHWND
    if !(GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
        return
    page := (page = 2) ? 2 : 1
    GuiControl, Sequence:Choose, GeneratorSequencePage, %page%
    Generator_UpdateBuilderNavigation(page)
    if (page = 2)
    {
        Generator_SyncScriptNameToMain()
        Generator_RefreshCreatorPreflight()
    }
}

Generator_UpdateBuilderNavigation(page)
{
    global GeneratorSequenceBuildNavHwnd, GeneratorSequenceReviewNavHwnd
    ; Keep the user-controlled attached code dock open while switching pages.
    ; Both Build and Review offer their own blue toggle for the SAME dock.
    global LLARS_VisualActiveButtons
    if !IsObject(LLARS_VisualActiveButtons)
        LLARS_VisualActiveButtons := {}
    for index, hwnd in {1:GeneratorSequenceBuildNavHwnd, 2:GeneratorSequenceReviewNavHwnd}
    {
        if (!hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd))
            continue
        if (index = page)
            LLARS_VisualActiveButtons[hwnd] := true
        else if (LLARS_VisualActiveButtons.HasKey(hwnd))
            LLARS_VisualActiveButtons.Delete(hwnd)
        DllCall("user32\InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 1)
    }
}


GeneratorSequenceBankingWorkflow:
Generator_ShowBankingWorkflow()
return

GeneratorBankingChoiceChanged:
Gui, Banking:Submit, NoHide
Generator_UpdateBankingPreview()
return

GeneratorBankingAdd:
Generator_ApplyBankingWorkflow(false)
return

GeneratorBankingConvert:
GeneratorBankingChoice := GeneratorSequenceFamily = "MES" ? "Standard (Bank Preset)" : "Menu Entry Swapper"
Generator_ApplyBankingWorkflow(true)
return

GeneratorBankingCancel:
GeneratorBankingClose:
GeneratorBankingEscape:
Gui, Banking:Destroy
GeneratorBankingHWND := 0
return

GeneratorSequenceStarterTemplates:
Generator_ShowStarterTemplates()
return

GeneratorStarterChoiceChanged:
Gui, Starter:Submit, NoHide
Generator_UpdateStarterPreview()
return

GeneratorStarterLoad:
Generator_LoadSelectedStarter()
return

GeneratorStarterCancel:
GeneratorStarterClose:
GeneratorStarterEscape:
Gui, Starter:Destroy
GeneratorStarterHWND := 0
return

GeneratorSequenceConfigManager:
Generator_ShowConfigManager()
return

GeneratorConfigAdd:
Generator_OpenConfigEditor()
return

GeneratorConfigEdit:
Generator_EditSelectedConfig()
return

GeneratorConfigRename:
Generator_RenameSelectedConfig()
return

GeneratorConfigRemove:
Generator_RemoveSelectedConfig()
return

GeneratorConfigCreateMissing:
Generator_CreateMissingConfigSections()
return

GeneratorConfigImport:
Generator_ImportExistingConfig()
return

GeneratorConfigClose:
GeneratorConfigEscape:
Gui, ConfigMgr:Destroy
GeneratorConfigHWND := 0
return

GeneratorConfigEditorTypeChanged:
Generator_ConfigEditorTypeChanged()
return

GeneratorConfigEditorModeChanged:
	Generator_ConfigEditorModeChanged()
return

GeneratorConfigUnitsChanged:
    Generator_ConfigTimingUnitsChanged()
return

GeneratorConfigEditorSave:
Generator_SaveConfigEditor()
return

GeneratorConfigEditorCancel:
GeneratorConfigEditorClose:
GeneratorConfigEditorEscape:
Gui, ConfigEdit:Destroy
GeneratorConfigEditorHWND := 0
return

Generator_ShowScriptDetails()
{
    global GeneratorCreatorCategory, GeneratorCreatorDifficulty, GeneratorCreatorDescription, GeneratorCreatorAuthor, GeneratorRegisterSelector, GeneratorTargetExe
    Gui, Identity:Destroy
    Gui, Identity:New, +OwnDialogs +LabelGeneratorIdentity +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("Identity", 11)
    LLARS_VisualBanner("Identity", 590, 92)
    LLARS_VisualCard("Identity", 15, 106, 560, 464)
    Gui, Identity:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, Identity:Add, Text, x20 y18 w550 h34 Center BackgroundTrans, SCRIPT INFORMATION
    Gui, Identity:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, Identity:Add, Text, x25 y58 w540 h25 Center BackgroundTrans, Help others understand your script before they run it.
    Gui, Identity:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Identity:Add, Text, x32 y124 w140 h27 BackgroundTrans, Category
    Gui, Identity:Add, Text, x32 y173 w140 h27 BackgroundTrans, Difficulty
    Gui, Identity:Add, Text, x32 y222 w140 h27 BackgroundTrans, Description
    Gui, Identity:Add, Text, x32 y300 w140 h27 BackgroundTrans, Author (optional)
    Gui, Identity:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, Identity:Add, Edit, x182 y118 w370 h32 vGeneratorCreatorCategory, %GeneratorCreatorCategory%
    Gui, Identity:Add, DropDownList, x182 y168 w370 vGeneratorCreatorDifficulty Choose1, Easy|Intermediate|Hard
    GuiControl, Identity:ChooseString, GeneratorCreatorDifficulty, %GeneratorCreatorDifficulty%
    Gui, Identity:Add, Edit, x182 y214 w370 h70 +Wrap vGeneratorCreatorDescription, %GeneratorCreatorDescription%
    Gui, Identity:Add, Edit, x182 y295 w370 h31 vGeneratorCreatorAuthor, %GeneratorCreatorAuthor%
    Gui, Identity:Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
    Gui, Identity:Add, Text, x32 y337 w518 h23 BackgroundTrans, Optional compatibility field for older projects:
    Gui, Identity:Add, Edit, x182 y362 w370 h29 vGeneratorTargetExe, %GeneratorTargetExe%
    Gui, Identity:Add, Text, x32 y363 w140 h29 BackgroundTrans, Legacy target app
    Gui, Identity:Add, Text, x32 y399 w520 h38 +Wrap BackgroundTrans, Leave blank for new scripts. Set Window Targeting from the normal LLARS Setup screen.
    Gui, Identity:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, Identity:Add, CheckBox, x32 y453 w520 h29 vGeneratorRegisterSelector Checked%GeneratorRegisterSelector%, Show this script in My Scripts
    Gui, Identity:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Identity:Add, Button, x32 y523 w260 h41 gGeneratorIdentitySave Default, Save Information
    Gui, Identity:Add, Button, x306 y523 w252 h41 gGeneratorIdentityCancel, Cancel
    Gui, Identity:Show, w590 h582, LLARS - Script Information
    LLARS_VisualFinish("Identity")
}

Generator_SaveScriptDetails()
{
	global GeneratorCreatorCategory, GeneratorCreatorDifficulty, GeneratorCreatorDescription, GeneratorCreatorAuthor, GeneratorRegisterSelector, GeneratorTargetExe
	Gui, Identity:Submit, NoHide
	GeneratorCreatorCategory := Trim(GeneratorCreatorCategory)
	GeneratorCreatorDescription := Trim(GeneratorCreatorDescription)
	GeneratorCreatorAuthor := Trim(GeneratorCreatorAuthor)
    GeneratorTargetExe := Trim(GeneratorTargetExe)
	if !Generator_ValidateCreatorDetails(detailError)
	{
		MsgBox, 0x40030, LLARS Script Details, %detailError%
		return
	}
	Gui, Identity:Destroy
	Generator_RefreshCreatorPreflight()
}

Generator_ValidateCreatorDetails(ByRef error)
{
	global GeneratorCreatorCategory, GeneratorCreatorDifficulty, GeneratorCreatorDescription, GeneratorCreatorAuthor, GeneratorTargetExe
	error := ""
	if (GeneratorCreatorCategory = "" || StrLen(GeneratorCreatorCategory) > 50 || !RegExMatch(GeneratorCreatorCategory, "^[A-Za-z0-9][A-Za-z0-9 &+_-]*$"))
		error := "Category must be 1-50 ordinary letters, numbers, spaces or simple punctuation."
	else if (GeneratorCreatorDifficulty != "Easy" && GeneratorCreatorDifficulty != "Intermediate" && GeneratorCreatorDifficulty != "Hard")
		error := "Difficulty must be Easy, Intermediate, or Hard."
	else if (GeneratorCreatorDescription = "" || StrLen(GeneratorCreatorDescription) > 240 || RegExMatch(GeneratorCreatorDescription, "[\r\n\[\]]"))
		error := "Description must be 1-240 characters on one line without section markers."
	else if (StrLen(GeneratorCreatorAuthor) > 90 || RegExMatch(GeneratorCreatorAuthor, "[\r\n\[\]]"))
		error := "Author must be at most 90 characters on one line."
    else if (GeneratorTargetExe != "" && !RegExMatch(GeneratorTargetExe, "i)^[a-z0-9][a-z0-9_.-]{0,95}\.exe$"))
        error := "Target application must be an executable filename such as notepad.exe (no path)."
	return (error = "")
}

Generator_ApplyApplicationTarget(source)
{
    global GeneratorTargetExe
    ; Update the startup declaration rather than stacking a new one on every save.
    ; Clearing the optional target also removes the previous Creator declaration.
    initializePos := RegExMatch(source, "m)^[ \t]*LLARS_Initialize\(\)[ \t]*\r?$")
    if (!initializePos)
        return source
    beforeInit := SubStr(source, 1, initializePos - 1)
    afterInit := SubStr(source, initializePos)
    beforeInit := RegExReplace(beforeInit, "m)^[ \t]*LLARS_TARGET_EXE[ \t]*:=[ \t]*""[a-zA-Z0-9_.-]+""[ \t]*(?:;[^\r\n]*)?\r?\n", "")
    if (GeneratorTargetExe = "")
        return beforeInit . afterInit
    beforeInit .= "LLARS_TARGET_EXE := """ . GeneratorTargetExe . """`r`n"
    return beforeInit . afterInit
}

Generator_SelectorDisplayName(scriptName, family)
{
	return "Creator - " . scriptName . (family = "MES" ? " - MES" : "")
}

Generator_CreateRegistryRecord(destination, scriptName)
{
	global GeneratorRoot, GeneratorSequenceFamily, GeneratorCreatorCategory, GeneratorCreatorDescription, GeneratorCreatorDifficulty, GeneratorCreatorAuthor
	rootName := (GeneratorSequenceFamily = "MES") ? "Scripts - Menu Entry Swapper" : "Scripts"
	family := (GeneratorSequenceFamily = "MES") ? "Menu Entry Swapper" : "Normal"
	familyRoot := GeneratorRoot . "\" . rootName
	relative := SubStr(destination, StrLen(familyRoot) + 2)
	display := Generator_SelectorDisplayName(scriptName, GeneratorSequenceFamily)
	return {Name:display, InfoTitle:display, Difficulty:GeneratorCreatorDifficulty
		, Description:GeneratorCreatorDescription, RelativeDirectory:relative
		, FileName:scriptName . ".ahk", Category:GeneratorCreatorCategory
		, RootDirectory:rootName, ScriptFamily:family, Author:GeneratorCreatorAuthor}
}

Generator_ValidateRegistryTarget(destination, scriptName, ByRef error)
{
	global GeneratorRoot, GeneratorSequenceFamily, GeneratorRegisterSelector
	error := ""
	if !GeneratorRegisterSelector
		return true
	entries := LLARS_CreatorRegistryRead(GeneratorRoot, error)
	if (error != "")
		return false
	item := Generator_CreateRegistryRecord(destination, scriptName)
	if !LLARS_CreatorRegistryValid(item, error)
		return false
	key := item.Name
	StringLower, key, key
	for _, old in entries
	{
		previous := old.Name
		StringLower, previous, previous
		if (previous = key || (old.RootDirectory . "\" . old.RelativeDirectory . "\" . old.FileName) = (item.RootDirectory . "\" . item.RelativeDirectory . "\" . item.FileName))
		{
			error := "A generated Launcher entry already uses this identity or destination. Choose another name."
			return false
		}
	}
	; Compare against the authored Selector, not a parallel hard-coded list.
	selector := GeneratorRoot . "\LLARS Launcher.ahk"
	FileRead, authored, %selector%
	if ErrorLevel
	{
		error := "Cannot validate the authoritative Launcher registry."
		return false
	}
	Loop, Parse, authored, `n, `r
	{
		if RegExMatch(A_LoopField, "^\s*LLARS_SelectorRegistryAdd\(registry,\s*""([^""]+)""", match)
		{
			original := match1
			StringLower, original, original
			if (original = key)
			{
				error := "The authored Launcher already contains this display name."
				return false
			}
		}
	}
	return true
}

Generator_RegisterCreatedScript(destination, scriptName, ByRef error)
{
	global GeneratorRoot, GeneratorRegisterSelector
	error := ""
	if !GeneratorRegisterSelector
		return true
	old := LLARS_CreatorRegistryRead(GeneratorRoot, error)
	if (error != "")
		return false
	if !Generator_ValidateRegistryTarget(destination, scriptName, error)
		return false
	record := Generator_CreateRegistryRecord(destination, scriptName)
	old.Push(record)
	if !LLARS_CreatorRegistryWrite(GeneratorRoot, old, error)
		return false
	confirm := LLARS_CreatorRegistryRead(GeneratorRoot, checkError)
	if (checkError != "" || confirm.Length() != old.Length() || confirm[confirm.Length()].Name != record.Name)
	{
		old.Pop()
		LLARS_CreatorRegistryWrite(GeneratorRoot, old, restoreError)
		error := "Saved Creator registry failed verification. " . checkError . " " . restoreError
		return false
	}
	return true
}

; Every new Creator project has an editable guide to include in the ZIP.
; Deliberately calls it a DRAFT; author must replace the examples with actual steps.
Generator_WriteInstructionsDraft(folder, scriptName, kind)
{
    path := folder . "\Instructions.txt"
    if FileExist(path)
        return true
    text := scriptName . "`r`n`r`nDRAFT - AUTHOR REVIEW REQUIRED BEFORE SHARING`r`n"
    text .= "Created with LLARS " . kind . ". This is NOT a tested gameplay guide.`r`n`r`n"
    text .= "BEFORE YOU START`r`n- Describe needed prerequisites, game location, and items.`r`n- State supported LLARS / AutoHotkey versions and required external assets.`r`n`r`n"
    text .= "SETUP`r`n1. Open this script in LLARS Launcher and select Open Script / Setup.`r`n2. Explain required Hotkeys, Coordinates, Colors, and Timers used by this script.`r`n3. Explain the expected starting screen and any application-specific requirements.`r`n`r`n"
    text .= "STEPS TO RUN`r`n1. Replace this paragraph with actual safe, verified instructions.`r`n2. Explain how to stop or recover from unexpected behavior.`r`n`r`n"
    text .= "SHARING NOTES`r`n- Confirm all instructions and the source code are correct before publishing.`r`n- In Launcher choose Share Scripts and select the script(s) you want to export.`r`n- Review every included file for private details before sending the ZIP.`r`n"
    file := FileOpen(path, "w", "UTF-8")
    if !IsObject(file)
        return false
    file.Write(text)
    file.Close()
    return FileExist(path) != ""
}

Generator_ShowCreatedOptions(destination, scriptFile)
{
	global GeneratorCreatedAHK, GeneratorCreatedFolder, GeneratorRegisterSelector
	GeneratorCreatedAHK := scriptFile
	GeneratorCreatedFolder := destination
	Gui, Created:Destroy
	Gui, Created:New, +OwnDialogs +LabelGeneratorCreated +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("Created", 11)
    LLARS_VisualBanner("Created", 605, 91)
    LLARS_VisualCard("Created", 16, 105, 573, 301)
    Gui, Created:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, Created:Add, Text, x20 y19 w563 h32 Center BackgroundTrans, SCRIPT CREATED
    Gui, Created:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, Created:Add, Text, x22 y56 w559 h25 Center BackgroundTrans, Your script is saved. Nothing has been run automatically.
    Gui, Created:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, Created:Add, Text, x28 y122 w550 h75 +Wrap BackgroundTrans, % "File: " . scriptFile . "`n" . (GeneratorRegisterSelector ? "Added to My Scripts." : "Saved but not registered in My Scripts.")
    sharingHint := GeneratorRegisterSelector ? "Open Launcher > Share Scripts when you are ready to export." : "To register, use the Launcher Add a Script feature."
    Gui, Created:Add, Text, x28 y204 w548 h61 +Wrap BackgroundTrans, % "Review Instructions.txt before sharing. " . sharingHint . " Testing a script can send real input."
    Gui, Created:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Created:Add, Button, x28 y281 w263 h40 gGeneratorCreatedEditInstructions, Edit Instructions
    Gui, Created:Add, Button, x309 y281 w265 h40 gGeneratorCreatedOpenFolder, Open Folder
    Gui, Created:Add, Button, x28 y338 w135 h39 gGeneratorCreatedOpenSource, View Script
    if (GeneratorRegisterSelector)
        Gui, Created:Add, Button, x175 y338 w249 h39 gGeneratorCreatedOpenSelector, Open Launcher
    else
        Gui, Created:Add, Button, x175 y338 w249 h39 gGeneratorCreatedTest, Test Script
    Gui, Created:Add, Button, x436 y338 w138 h39 gGeneratorCreatedClose, Close
    Gui, Created:Show, w605 h425, LLARS Script Created
	LLARS_VisualFinish("Created")
}


; Saved projects are an optional editor snapshot only. The AHK and Config.ini remain
; independently runnable. A loaded project is editable only when the generated files
; still match their saved fingerprints; arbitrary hand-written AHK is never rewritten.
Generator_ProjectHex(value)
{
    out := ""
    Loop, Parse, value
        out .= Format("{:06X}", Ord(A_LoopField))
    return out
}

Generator_ProjectUnhex(value, ByRef error)
{
    if (value = "~")
        return ""
    if (Mod(StrLen(value), 6) || (value != "" && !RegExMatch(value, "i)^[0-9A-F]+$")))
    {
        error := "Invalid encoded Creator project field."
        return ""
    }
    out := ""
    Loop, % StrLen(value) // 6
        out .= Chr("0x" . SubStr(value, (A_Index - 1) * 6 + 1, 6))
    return out
}

Generator_ProjectHash(text)
{
    a := 1729, b := 7919
    Loop, Parse, text
    {
        n := Ord(A_LoopField)
        a := Mod(a * 131 + n, 2147483647)
        b := Mod(b * 137 + n, 2147483629)
    }
    return StrLen(text) . ":" . a . ":" . b
}

Generator_ProjectFileHash(path)
{
    if !FileExist(path)
        return "NONE"
    FileRead, text, %path%
    if ErrorLevel
        return "ERROR"
    return Generator_ProjectHash(text)
}

Generator_ProjectLine(kind, a, b := "", c := "")
{
    ; Keep four explicit fields, including empty values, for reliable AHK StrSplit.
    if (kind = "SECTION" && b = "")
        b := "-"
    if (c = "")
        c := "~"
    return kind . "|" . a . "|" . b . "|" . c . "`r`n"
}

Generator_WriteCreatorProject(projectPath, scriptPath, configPath, ByRef error)
{
    global GeneratorSequence, GeneratorConfigSections, GeneratorScriptName, GeneratorSequenceFamily
    global GeneratorCreatorCategory, GeneratorCreatorDifficulty, GeneratorCreatorDescription, GeneratorCreatorAuthor, GeneratorRegisterSelector, GeneratorTargetExe
    error := ""
    text := "LLARS_CREATOR_PROJECT_V1`r`n"
    details := {ScriptName:GeneratorScriptName, Family:GeneratorSequenceFamily
        , Category:GeneratorCreatorCategory, Difficulty:GeneratorCreatorDifficulty
        , Description:GeneratorCreatorDescription, Author:GeneratorCreatorAuthor
        , RegisterSelector:GeneratorRegisterSelector, TargetExe:GeneratorTargetExe, SourceHash:Generator_ProjectFileHash(scriptPath)
        , ConfigHash:Generator_ProjectFileHash(configPath)}
    if (details.SourceHash = "ERROR" || details.ConfigHash = "ERROR")
    {
        error := "Unable to fingerprint the generated files."
        return false
    }
    for key, val in details
        text .= Generator_ProjectLine("META", key, Generator_ProjectHex(val))
    text .= Generator_ProjectLine("COUNT", GeneratorSequence.Length(), GeneratorConfigSections.Count())
    for index, node in GeneratorSequence
    {
        if !IsObject(node)
        {
            error := "An action could not be serialized."
            return false
        }
        text .= Generator_ProjectLine("NODE", index, Generator_ProjectHex(node.Kind))
        for key, value in node
        {
            if (key = "Values")
            {
                for field, fieldValue in value
                    text .= Generator_ProjectLine("ARG", index, field, Generator_ProjectHex(fieldValue))
            }
            else
                text .= Generator_ProjectLine("PROP", index, key, Generator_ProjectHex(value))
        }
    }
    for key, section in GeneratorConfigSections
    {
        text .= Generator_ProjectLine("SECTION", Generator_ProjectHex(key))
        for prop, val in section
        {
            ; PreserveKey is an editor-only link to the original INI section.
            if (prop = "PreserveKey")
                continue
            if (prop = "Values")
            {
                for field, fieldVal in val
                    text .= Generator_ProjectLine("FIELD", Generator_ProjectHex(key), field, Generator_ProjectHex(fieldVal))
            }
            else
                text .= Generator_ProjectLine("SETTING", Generator_ProjectHex(key), prop, Generator_ProjectHex(val))
        }
    }
    text .= "END|LLARS`r`n"
    file := FileOpen(projectPath, "w", "UTF-16")
    if !IsObject(file)
    {
        error := "Creator project file could not be written."
        return false
    }
    file.Write(text)
    file.Close()
    return FileExist(projectPath) ? true : false
}

Generator_ParseCreatorProject(projectPath, ByRef project, ByRef error)
{
    error := ""
    FileRead, contents, %projectPath%
    if (ErrorLevel || SubStr(contents, 1, 24) != "LLARS_CREATOR_PROJECT_V1")
    {
        error := "This is not a supported LLARS Creator project."
        return false
    }
    project := {Meta:{}, Sequence:[], Config:{}}
    countNodes := -1, countConfig := -1, endSeen := false
    for _, line in StrSplit(contents, "`n", "`r")
    {
        if (line = "" || line = "LLARS_CREATOR_PROJECT_V1")
            continue
        fields := StrSplit(line, "|")
        kind := fields[1]
        if (kind = "META" && fields.Length() = 4)
            project.Meta[fields[2]] := Generator_ProjectUnhex(fields[3], error)
        else if (kind = "COUNT" && fields.Length() = 4)
            countNodes := fields[2], countConfig := fields[3]
        else if (kind = "NODE" && fields.Length() = 4)
        {
            index := fields[2]
            if (index != project.Sequence.Length() + 1 || index > 5000)
                error := "Creator project action ordering is invalid."
            else
                project.Sequence.Push({Kind:Generator_ProjectUnhex(fields[3], error), Values:{}})
        }
        else if (kind = "PROP" && fields.Length() = 4)
        {
            index := fields[2]
            if (index < 1 || index > project.Sequence.Length())
                error := "Unexpected action property index."
            else if (fields[3] != "Values")
                project.Sequence[index][fields[3]] := Generator_ProjectUnhex(fields[4], error)
        }
        else if (kind = "ARG" && fields.Length() = 4)
        {
            index := fields[2]
            if (index < 1 || index > project.Sequence.Length())
                error := "Unexpected action argument index."
            else
                project.Sequence[index].Values[fields[3]] := Generator_ProjectUnhex(fields[4], error)
        }
        else if (kind = "SECTION" && fields.Length() = 4)
        {
            key := Generator_ProjectUnhex(fields[2], error)
            if (project.Config.HasKey(key) || key = "")
                error := "Duplicate or empty project section."
            else
                project.Config[key] := {Values:{}}
        }
        else if ((kind = "SETTING" || kind = "FIELD") && fields.Length() = 4)
        {
            key := Generator_ProjectUnhex(fields[2], error)
            if !project.Config.HasKey(key)
                error := "Unexpected project config field."
            else if (kind = "SETTING" && fields[3] != "Values")
                project.Config[key][fields[3]] := Generator_ProjectUnhex(fields[4], error)
            else if (kind = "FIELD")
                project.Config[key].Values[fields[3]] := Generator_ProjectUnhex(fields[4], error)
        }
        else if (kind = "END" && fields[2] = "LLARS")
            endSeen := true
        else
            error := "Unknown Creator project record."
        if (error != "")
            return false
    }
    if (!endSeen || !RegExMatch(countNodes, "^\d+$") || countNodes > 5000 || !RegExMatch(countConfig, "^\d+$") || countConfig > 1000
        || countNodes != project.Sequence.Length() || countConfig != project.Config.Count())
    {
        error := "Creator project records are incomplete."
        return false
    }
    for _, key in ["ScriptName", "Family", "Category", "Difficulty", "Description", "Author", "RegisterSelector", "SourceHash", "ConfigHash"]
        if !project.Meta.HasKey(key)
        {
            error := "Missing Creator project field: " . key
            return false
        }
    return true
}

; Read an editable Creator Config.ini as typed sections. Never reconstruct a
; hand-edited file from generated defaults: its values, comments and extra keys
; are authoritative, while its section identity/type must remain unambiguous.
Generator_LoadExistingConfig(configFile, projectConfig, ByRef merged, ByRef disk, ByRef error)
{
    error := ""
    merged := {}
    disk := {Blocks:[], ByKey:{}, Preamble:"", Exists:false}
    if !FileExist(configFile)
    {
        if (projectConfig.Count())
            error := "Config.ini was deleted. Restore it before editing this project."
        return (error = "")
    }
    FileRead, raw, %configFile%
    if ErrorLevel
    {
        error := "Cannot read Config.ini."
        return false
    }
    disk.Exists := true
    ; All edited sections are written with CRLF; unedited files are copied byte for byte.
    normalized := StrReplace(StrReplace(raw, "`r`n", "`n"), "`r", "`n")
    current := ""
    lines := StrSplit(normalized, "`n")
    for lineNumber, line in lines
    {
        ; The trailing element of a terminated file is not an extra line.
        if (lineNumber = lines.Length() && line = "")
            break
        trimmed := Trim(line)
        if RegExMatch(trimmed, "^\[([^\[\]]+)\]$", match)
        {
            name := Trim(match1)
            key := Generator_NormalizeConfigName(name)
            if (key = "" || disk.ByKey.HasKey(key))
            {
                error := "Config.ini has an empty or repeated section name: " . name
                return false
            }
            current := {Key:key, Name:name, Lines:[], Values:{}, Seen:{}, Raw:""}
            disk.ByKey[key] := current
            disk.Blocks.Push(current)
        }
        else if (SubStr(trimmed, 1, 1) = "[")
        {
            error := "Invalid Config.ini section header: " . trimmed
            return false
        }
        if !IsObject(current)
        {
            disk.Preamble .= line . "`r`n"
            continue
        }
        current.Lines.Push(line)
        current.Raw .= line . "`r`n"
        if (trimmed = "" || SubStr(trimmed, 1, 1) = ";" || SubStr(trimmed, 1, 1) = "#" || SubStr(trimmed, 1, 1) = "[")
            continue
        eq := InStr(line, "=")
        if !eq
            continue
        field := Trim(SubStr(line, 1, eq - 1))
        StringLower, field, field
        if (field = "")
            continue
        if current.Seen.HasKey(field)
        {
            error := "Config.ini has a repeated field in [" . current.Name . "]: " . field
            return false
        }
        current.Seen[field] := true
        current.Values[field] := Trim(SubStr(line, eq + 1))
    }
    for key, section in projectConfig
    {
        if !disk.ByKey.HasKey(key)
        {
            error := "Saved Config.ini section is missing: [" . section.Name . "]."
            return false
        }
        block := disk.ByKey[key]
        if (section.ReadOnly)
        {
            section.RawText := block.Raw
            section.Values := block.Values
        }
        else
        {
            definition := LLARS_CreatorConfigGet(section.Type, section.Mode)
            if !IsObject(definition)
            {
                error := "Unknown Creator section type in [" . section.Name . "]."
                return false
            }
            if (definition.TypeLine != "")
            {
                if (!block.Values.HasKey("type") || block.Values.type != definition.TypeLine)
                {
                    error := "Section [" . section.Name . "] has a missing or changed type."
                    return false
                }
            }
            else if (block.Values.HasKey("type"))
            {
                error := "Unexpected type conversion in section [" . section.Name . "]."
                return false
            }
            ; A Point/Area conversion drops data; reject instead of guessing.
            if (section.Type = "coordinate")
            {
                if (section.Mode = "Point" && (block.Values.HasKey("xmin") || block.Values.HasKey("xmax") || block.Values.HasKey("ymin") || block.Values.HasKey("ymax")))
                {
                    error := "Coordinate [" . section.Name . "] was changed from Point to Area outside Creator."
                    return false
                }
                if (section.Mode = "Area" && (block.Values.HasKey("x") || block.Values.HasKey("y")))
                {
                    error := "Coordinate [" . section.Name . "] was changed from Area to Point outside Creator."
                    return false
                }
            }
            for _, field in definition.Fields
            {
                if !block.Values.HasKey(field.Name)
                {
                    error := "Missing managed field in [" . section.Name . "]: " . field.Name
                    return false
                }
                value := block.Values[field.Name]
                if !Generator_ValidateConfigField(field, value, fieldError)
                {
                    error := section.Name . ": " . fieldError
                    return false
                }
                section.Values[field.Name] := value
            }
            if ((section.Type = "timer" || section.Type = "timing_range") && (section.Values.min + 0) > (section.Values.max + 0))
            {
                error := "Minimum exceeds maximum in [" . section.Name . "]."
                return false
            }
        }
        section.PreserveKey := key
        merged[key] := section
    }
    ; Additional user-owned sections are never dropped or rewritten.
    for _, block in disk.Blocks
    {
        if merged.HasKey(block.Key)
            continue
        merged[block.Key] := {Name:block.Name, Type:Generator_InferImportedConfigType(block.Name, block.Values), Mode:"", Values:block.Values
            , Description:"", Source:"external", ReadOnly:true, Required:false, Orphan:false, RawText:block.Raw, PreserveKey:block.Key}
    }
    return true
}

Generator_RecordConfigBaseline()
{
    global GeneratorConfigSections, GeneratorOpenConfigOriginal
    GeneratorOpenConfigOriginal := {}
    for key, section in GeneratorConfigSections
    {
        if !section.HasKey("PreserveKey")
            continue
        values := {}
        for field, val in section.Values
            values[field] := val
        GeneratorOpenConfigOriginal[section.PreserveKey] := {Name:section.Name, Type:section.Type, Mode:section.Mode, Values:values}
    }
}

Generator_ConfigSectionEdited(section, original)
{
    if (section.Name != original.Name || section.Type != original.Type || section.Mode != original.Mode)
        return true
    for field, val in section.Values
        if (!original.Values.HasKey(field) || original.Values[field] != val)
            return true
    for field, val in original.Values
        if !section.Values.HasKey(field)
            return true
    return false
}

; Safely patch managed fields in the original file, preserving every untouched
; section, comment, header, extra field and user-authored value. Unchanged files
; use FileCopy so their original encoding/BOM/line endings are also retained.
Generator_BuildPreservedConfig(ByRef text, ByRef copyOriginal, ByRef error)
{
    global GeneratorOpenConfigDisk, GeneratorOpenConfigOriginal, GeneratorConfigSections
    error := "", text := "", copyOriginal := false
    disk := GeneratorOpenConfigDisk
    if !IsObject(disk)
    {
        text := Generator_BuildConfigPreview()
        return true
    }
    byOriginal := {}
    changed := false
    for key, section in GeneratorConfigSections
    {
        if !section.HasKey("PreserveKey")
        {
            changed := true
            continue
        }
        originalKey := section.PreserveKey
        if (!GeneratorOpenConfigOriginal.HasKey(originalKey) || byOriginal.HasKey(originalKey))
        {
            error := "Ambiguous or unsaved Config.ini section identity."
            return false
        }
        byOriginal[originalKey] := section
        original := GeneratorOpenConfigOriginal[originalKey]
        if Generator_ConfigSectionEdited(section, original)
            changed := true
    }
    for _, block in disk.Blocks
        if !byOriginal.HasKey(block.Key)
            changed := true
    if (!changed && disk.Exists)
    {
        copyOriginal := true
        return true
    }
    text := disk.Preamble
    for _, block in disk.Blocks
    {
        if !byOriginal.HasKey(block.Key)
            continue  ; removed explicitly in Creator
        section := byOriginal[block.Key]
        original := GeneratorOpenConfigOriginal[block.Key]
        if section.ReadOnly
        {
            if Generator_ConfigSectionEdited(section, original)
            {
                error := "An imported/read-only Config.ini section was changed."
                return false
            }
            text .= block.Raw
            continue
        }
        if (section.Type != original.Type || section.Mode != original.Mode)
        {
            error := "Changing the type or Point/Area mode of an existing Config.ini section could discard values. Create a new section instead."
            return false
        }
        definition := LLARS_CreatorConfigGet(section.Type, section.Mode)
        if !IsObject(definition)
        {
            error := "Unsupported Config.ini section type."
            return false
        }
        first := true
        for _, line in block.Lines
        {
            if (first)
            {
                text .= "[" . section.Name . "]`r`n"
                first := false
                continue
            }
            if RegExMatch(line, "^([ \t]*[^=\r\n]+?[ \t]*=[ \t]*)(.*)$", match)
            {
                fieldKey := Trim(SubStr(match1, 1, InStr(match1, "=") - 1))
                StringLower, fieldKey, fieldKey
                if (section.Values.HasKey(fieldKey) && original.Values.HasKey(fieldKey)
                    && section.Values[fieldKey] != original.Values[fieldKey])
                {
                    text .= match1 . section.Values[fieldKey] . "`r`n"
                    continue
                }
            }
            text .= line . "`r`n"
        }
    }
    for key, section in GeneratorConfigSections
    {
        if section.HasKey("PreserveKey")
            continue
        if section.ReadOnly
        {
            if (section.RawText = "")
            {
                error := "Imported Config.ini section has no raw text to preserve."
                return false
            }
            if (text != "" && SubStr(text, 0) != "`n")
                text .= "`r`n"
            text .= RTrim(section.RawText, "`r`n") . "`r`n`r`n"
            continue
        }
        definition := LLARS_CreatorConfigGet(section.Type, section.Mode)
        if !IsObject(definition)
        {
            error := "New Config.ini section has an unsupported type."
            return false
        }
        if (text != "" && SubStr(text, 0) != "`n")
            text .= "`r`n"
        text .= "[" . section.Name . "]`r`n"
        if (definition.TypeLine != "")
            text .= "type=" . definition.TypeLine . "`r`n"
        for _, field in definition.Fields
            text .= field.Name . "=" . section.Values[field.Name] . "`r`n"
        text .= "`r`n"
    }
    return true
}

Generator_OpenExistingCreatorProject(scriptFile := "")
{
    global GeneratorTargetExe
    global GeneratorSequence, GeneratorConfigSections, GeneratorSequenceFamily, GeneratorSequenceOutputParent
    global GeneratorScriptName, GeneratorCreatorCategory, GeneratorCreatorDifficulty, GeneratorCreatorDescription, GeneratorCreatorAuthor, GeneratorRegisterSelector
    global GeneratorOpenProjectPath, GeneratorOpenProjectSource, GeneratorOpenProjectConfig, GeneratorOpenProjectHash, GeneratorOpenConfigHash, GeneratorOpenProjectRegister
    global GeneratorScriptsRoot, GeneratorMESRoot, GeneratorOpenProjectFileHash, GeneratorOpenConfigDisk
    if (scriptFile = "")
    {
        Gui, Sequence:+OwnDialogs
        FileSelectFile, scriptFile, 1, %GeneratorScriptsRoot%, Open a script created by LLARS Sequence Builder, AutoHotkey scripts (*.ahk)
        if (ErrorLevel || scriptFile = "")
            return
    }
    if (!FileExist(scriptFile) || InStr(FileExist(scriptFile), "D"))
    {
        MsgBox, 0x40010, LLARS Open Script, The selected script file no longer exists.
        return
    }
    SplitPath, scriptFile, selectedName, folder, extension, stem
    if ((!Generator_IsInsideRoot(folder, GeneratorScriptsRoot) && !Generator_IsInsideRoot(folder, GeneratorMESRoot)) || !RegExMatch(selectedName, "i)\.ahk$"))
    {
        MsgBox, 0x40010, LLARS Open Script, Choose a script inside this LLARS installation's Scripts folders.
        return
    }
    projectFile := folder . "\Creator Project.llars"
    if !FileExist(projectFile)
    {
        MsgBox, 0x40034, LLARS Open Script, This script has no editable Creator project record. Existing hand-written scripts cannot safely be reconstructed from arbitrary AHK.`n`nOpen the source in Notepad instead?
        IfMsgBox, Yes
            Run, notepad.exe "%scriptFile%"
        return
    }
    if !Generator_ParseCreatorProject(projectFile, project, error)
    {
        MsgBox, 0x40010, LLARS Open Script, %error%
        return
    }
    family := project.Meta.Family
    root := family = "MES" ? GeneratorMESRoot : GeneratorScriptsRoot
    if ((family != "Normal" && family != "MES") || !Generator_IsInsideRoot(folder, root)
        || stem != project.Meta.ScriptName || selectedName != project.Meta.ScriptName . ".ahk")
    {
        MsgBox, 0x40010, LLARS Open Script, The script name or family does not match the saved Creator project.
        return
    }
    configFile := folder . "\Config.ini"
    if (Generator_ProjectFileHash(scriptFile) != project.Meta.SourceHash)
    {
        MsgBox, 0x40034, LLARS Open Script, The generated AHK was edited outside Sequence Builder. It cannot safely be overwritten.`n`nOpen the AHK in Notepad?
        IfMsgBox, Yes
            Run, notepad.exe "%scriptFile%"
        return
    }
    configChanged := (Generator_ProjectFileHash(configFile) != project.Meta.ConfigHash)
    if !Generator_LoadExistingConfig(configFile, project.Config, mergedConfig, disk, configError)
    {
        MsgBox, 0x40010, LLARS Open Script, % "Config.ini could not be imported safely: " . configError . "`n`nYour files were not changed."
        return
    }
    if configChanged
    {
        MsgBox, 0x40024, LLARS Open Script, Your Config.ini has been edited since the last Creator save.`n`nImport the current hotkeys and settings and preserve the external comments and extra fields when saving?`n`nThe generated AHK will still be protected from outside edits.
        IfMsgBox, No
            return
    }
    if (GeneratorSequence.Length() > 0)
    {
        MsgBox, 0x40034, LLARS Open Script, Opening another project replaces the current unsaved sequence and config. Continue?
        IfMsgBox, No
            return
    }
    GeneratorSequence := project.Sequence
    GeneratorConfigSections := mergedConfig
    GeneratorOpenConfigDisk := disk
    Generator_RecordConfigBaseline()
    GeneratorScriptName := project.Meta.ScriptName
    GeneratorCreatorCategory := project.Meta.Category
    GeneratorCreatorDifficulty := project.Meta.Difficulty
    GeneratorCreatorDescription := project.Meta.Description
    GeneratorCreatorAuthor := project.Meta.Author
    GeneratorTargetExe := project.Meta.HasKey("TargetExe") ? project.Meta.TargetExe : ""
    GeneratorRegisterSelector := project.Meta.RegisterSelector
    GeneratorOpenProjectRegister := project.Meta.RegisterSelector
    GeneratorSequenceFamily := family
    SplitPath, folder, , parentFolder
    GeneratorSequenceOutputParent := parentFolder  ; the saved destination stays fixed separately
    GeneratorOpenProjectPath := projectFile
    GeneratorOpenProjectSource := scriptFile
    GeneratorOpenProjectConfig := configFile
    GeneratorOpenProjectHash := project.Meta.SourceHash
    GeneratorOpenConfigHash := Generator_ProjectFileHash(configFile)
    GeneratorOpenProjectFileHash := Generator_ProjectFileHash(projectFile)
    GuiControl, 1:, GeneratorScriptName, %GeneratorScriptName%
    GuiControl, Sequence:, GeneratorSequenceScriptName, %GeneratorScriptName%
    GuiControl, Sequence:Disable, GeneratorSequenceScriptName
    GuiControl, Sequence:ChooseString, GeneratorSequenceBankingMethod, % Generator_BankingLabel(family)
    GuiControl, Sequence:Disable, GeneratorSequenceBankingMethod
    GuiControl, 1:Disable, GeneratorMainBankingMethod
    
    Generator_ReconcileConfigRequirements(false)
    Generator_RefreshSequence()
    GuiControl, Sequence:, GeneratorProjectStatus, % "Editing: " . GeneratorScriptName . " (AHK protected; Config.ini values preserved)"
    GuiControl, Sequence:Disable, GeneratorSequenceCreate
    GuiControl, Sequence:Enable, GeneratorSequenceSaveProject
    GuiControl, Sequence:Choose, GeneratorSequencePage, 1
    MsgBox, 0x40040, LLARS Open Script, Project loaded. You can edit actions without losing the current Config.ini hotkeys or setup values. Save Changes retains external comments and extra fields, with backup/rollback.
}

; Remove only this save attempt's staged outputs on a cancelled or failed
; pre-commit path. Leftover .llars-pending files would otherwise make the
; next Save Changes attempt refuse to run, even though no user file changed.
Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
{
    FileDelete, %tmpAHK%
    FileDelete, %tmpINI%
    FileDelete, %tmpProject%
}

Generator_SaveLoadedCreatorProject()
{
    global GeneratorOpenProjectPath, GeneratorOpenProjectSource, GeneratorOpenProjectConfig, GeneratorOpenProjectHash, GeneratorOpenConfigHash, GeneratorOpenProjectRegister
    global GeneratorScriptName, GeneratorSequence, GeneratorCreatorCategory, GeneratorCreatorDifficulty, GeneratorCreatorDescription, GeneratorCreatorAuthor, GeneratorRegisterSelector
    global GeneratorRoot, GeneratorOpenProjectFileHash, GeneratorOpenConfigDisk, GeneratorConfigSections
    if (GeneratorOpenProjectPath = "")
    {
        MsgBox, 0x40030, LLARS Save Changes, Open an existing Creator project first. Use Create from Sequence for new projects.
        return
    }
    Gui, 1:Submit, NoHide
    if (Generator_ProjectFileHash(GeneratorOpenProjectSource) != GeneratorOpenProjectHash || Generator_ProjectFileHash(GeneratorOpenProjectConfig) != GeneratorOpenConfigHash || Generator_ProjectFileHash(GeneratorOpenProjectPath) != GeneratorOpenProjectFileHash)
    {
        MsgBox, 0x40010, LLARS Save Changes, Files changed since this project was opened. Save was cancelled. Reopen the project to safely import new Config.ini edits; external AHK changes are never overwritten.
        return
    }
    if (GeneratorRegisterSelector != GeneratorOpenProjectRegister)
    {
        MsgBox, 0x40030, LLARS Save Changes, Selector registration cannot be changed while editing an existing script. Restore its original selection in Script Information.
        return
    }
    p := Generator_RunCreatorPreflight(false)
    Generator_DisplayCreatorPreflight(p)
    if (p.Errors)
    {
        MsgBox, 0x40030, LLARS Save Changes, % "Fix the " . p.Errors . " preflight error(s) before saving."
        return
    }
    SplitPath, GeneratorOpenProjectSource, , dir, , stem
    if (stem != GeneratorScriptName)
    {
        MsgBox, 0x40010, LLARS Save Changes, Changing the script name of an existing project is not supported. Create a new project instead.
        return
    }
    source := A_ScriptDir . "\RunCount\Basic Loop\Basic Loop Script Template.ahk"
    FileRead, scaffold, %source%
    if ErrorLevel
        return
    block := Generator_BuildEditableBlock()
    fresh := Generator_InjectEditableBlock(scaffold, block, injectError)
    if (fresh = "")
    {
        MsgBox, 0x40010, LLARS Save Changes, %injectError%
        return
    }
    fresh := "; Creator: " . GeneratorScriptName . " | " . GeneratorCreatorCategory . " | " . GeneratorCreatorDifficulty . "`r`n; Description: " . GeneratorCreatorDescription . "`r`n" . fresh
    if (GeneratorCreatorAuthor != "")
        fresh := "; Author: " . GeneratorCreatorAuthor . "`r`n" . fresh
    fresh := Generator_ApplyApplicationTarget(fresh)
    suffix := ".llars-pending-" . DllCall("GetCurrentProcessId", "UInt")
    tmpAHK := GeneratorOpenProjectSource . suffix
    tmpINI := GeneratorOpenProjectConfig . suffix
    tmpProject := GeneratorOpenProjectPath . suffix
    bakAHK := GeneratorOpenProjectSource . ".llars-backup"
    bakINI := GeneratorOpenProjectConfig . ".llars-backup"
    bakProject := GeneratorOpenProjectPath . ".llars-backup"
    if FileExist(tmpAHK) || FileExist(tmpINI) || FileExist(tmpProject) || FileExist(bakAHK) || FileExist(bakINI) || FileExist(bakProject)
    {
        MsgBox, 0x40010, LLARS Save Changes, Pending or backup files already exist. Inspect them before saving.
        return
    }
    FileAppend, %fresh%, %tmpAHK%, UTF-8
    if ErrorLevel
    {
        Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
        MsgBox, 0x40010, LLARS Save Changes, AHK staging failed. Original files are unchanged.
        return
    }
    if (Generator_ConfigHasSections() || FileExist(GeneratorOpenProjectConfig))
    {
        if !Generator_BuildPreservedConfig(configText, copyOriginal, configError)
        {
            Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
            MsgBox, 0x40010, LLARS Save Changes, %configError%
            return
        }
        if (copyOriginal)
            FileCopy, %GeneratorOpenProjectConfig%, %tmpINI%, 0
        else
            FileAppend, %configText%, %tmpINI%, UTF-16
        if ErrorLevel
        {
            Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
            MsgBox, 0x40010, LLARS Save Changes, Config.ini staging failed. Existing files are untouched.
            return
        }
    }
    expected := Generator_ScanGeneratedCapabilities(scanError)
    actual := LLARS_ConfigCapabilityScan(tmpINI, tmpAHK)
    if (scanError != "" || !Generator_CapabilityParity(expected, actual, parityError))
    {
        Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
        MsgBox, 0x40010, LLARS Save Changes, Generated config failed capability validation. Original files are unchanged.
        return
    }
    if !Generator_WriteCreatorProject(tmpProject, tmpAHK, tmpINI, projectError)
    {
        Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
        MsgBox, 0x40010, LLARS Save Changes, %projectError%
        return
    }
    MsgBox, 0x40024, LLARS Save Changes, Save the Creator changes? The AHK will be updated, while existing Config.ini hotkeys and other user values will be preserved. Original files will be backed up until verification completes.
    IfMsgBox, No
    {
        Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
        return
    }
    if (Generator_ProjectFileHash(GeneratorOpenProjectSource) != GeneratorOpenProjectHash || Generator_ProjectFileHash(GeneratorOpenProjectConfig) != GeneratorOpenConfigHash || Generator_ProjectFileHash(GeneratorOpenProjectPath) != GeneratorOpenProjectFileHash)
    {
        Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
        MsgBox, 0x40010, LLARS Save Changes, Files changed during review. Existing files were not overwritten.
        return
    }
    FileCopy, %GeneratorOpenProjectSource%, %bakAHK%, 0
    if (ErrorLevel)
    {
        FileDelete, %bakAHK%
        Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
        return
    }
    FileCopy, %GeneratorOpenProjectPath%, %bakProject%, 0
    if (ErrorLevel)
    {
        FileDelete, %bakAHK%
        Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
        return
    }
    hadINI := FileExist(GeneratorOpenProjectConfig) ? true : false
    if hadINI
    {
        FileCopy, %GeneratorOpenProjectConfig%, %bakINI%, 0
        if ErrorLevel
        {
            FileDelete, %bakAHK%
            FileDelete, %bakProject%
            Generator_CleanupStagedCreatorSave(tmpAHK, tmpINI, tmpProject)
            return
        }
    }
    committed := true
    FileMove, %tmpAHK%, %GeneratorOpenProjectSource%, 1
    if ErrorLevel
        committed := false
    if (committed && FileExist(tmpINI))
    {
        FileMove, %tmpINI%, %GeneratorOpenProjectConfig%, 1
        if ErrorLevel
            committed := false
    }
    else if (committed && hadINI)
        FileDelete, %GeneratorOpenProjectConfig%
    if committed
    {
        FileMove, %tmpProject%, %GeneratorOpenProjectPath%, 1
        if ErrorLevel
            committed := false
    }
    if committed
        committed := Generator_UpdateCreatorRegistryOnEdit(dir, registryError)
    if !committed
    {
        rollbackOK := true
        FileCopy, %bakAHK%, %GeneratorOpenProjectSource%, 1
        if ErrorLevel
            rollbackOK := false
        FileCopy, %bakProject%, %GeneratorOpenProjectPath%, 1
        if ErrorLevel
            rollbackOK := false
        if hadINI
        {
            FileCopy, %bakINI%, %GeneratorOpenProjectConfig%, 1
            if ErrorLevel
                rollbackOK := false
        }
        else
        {
            FileDelete, %GeneratorOpenProjectConfig%
            if FileExist(GeneratorOpenProjectConfig)
                rollbackOK := false
        }
        if rollbackOK
            MsgBox, 0x40010, LLARS Save Changes, % "Update failed. Original files were restored. " . registryError
        else
        {
            MsgBox, 0x40010, LLARS Save Changes, Rollback needs attention. Backup files have been retained beside the script. Do not run the edited files until originals are restored.
            return
        }
    }
    else
    {
        GeneratorOpenProjectHash := Generator_ProjectFileHash(GeneratorOpenProjectSource)
        GeneratorOpenConfigHash := Generator_ProjectFileHash(GeneratorOpenProjectConfig)
        GeneratorOpenProjectFileHash := Generator_ProjectFileHash(GeneratorOpenProjectPath)
        if Generator_LoadExistingConfig(GeneratorOpenProjectConfig, GeneratorConfigSections, refreshedConfig, refreshedDisk, refreshedError)
        {
            GeneratorConfigSections := refreshedConfig
            GeneratorOpenConfigDisk := refreshedDisk
            Generator_RecordConfigBaseline()
        }
        MsgBox, 0x40040, LLARS Save Changes, Updated script and project saved successfully. Restart Selector if its displayed details changed.
    }
    FileDelete, %tmpAHK%
    FileDelete, %tmpINI%
    FileDelete, %tmpProject%
    FileDelete, %bakAHK%
    FileDelete, %bakINI%
    FileDelete, %bakProject%
}

Generator_UpdateCreatorRegistryOnEdit(folder, ByRef error)
{
    global GeneratorRoot, GeneratorOpenProjectRegister, GeneratorScriptName
    error := ""
    if !GeneratorOpenProjectRegister
        return true
    items := LLARS_CreatorRegistryRead(GeneratorRoot, error)
    if (error != "")
        return false
    target := Generator_CreateRegistryRecord(folder, GeneratorScriptName)
    found := false
    for index, record in items
    {
        if (record.RootDirectory = target.RootDirectory && record.RelativeDirectory = target.RelativeDirectory && record.FileName = target.FileName)
        {
            if found
            {
                error := "Duplicate Creator Selector records."
                return false
            }
            items[index] := target
            found := true
        }
    }
    if !found
    {
        error := "The registered Selector entry is missing; saved source cannot be confirmed against its metadata."
        return false
    }
    return LLARS_CreatorRegistryWrite(GeneratorRoot, items, error)
}

Generator_ShowBeginnerGuide()
{
    global GeneratorGuidePage, GeneratorGuideBody, GeneratorGuidePageLabel
    global GeneratorGuideBackButton, GeneratorGuideNextButton, GeneratorGuideCloseButton, GeneratorGuideTitle
    global GeneratorGuideTask
    GeneratorGuidePage := 1
    Gui, Guide:Destroy
    Gui, Guide:New, +OwnDialogs +LabelGeneratorGuide +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("Guide", 11)
    LLARS_VisualBanner("Guide", 800, 102)
    LLARS_VisualCard("Guide", 20, 115, 760, 511)
    Gui, Guide:Font, % LLARS_ThemeFont("s18 Bold cFFFFFF"), Bahnschrift
    Gui, Guide:Add, Text, x22 y16 w756 h35 Center BackgroundTrans, LEARN TO BUILD A SCRIPT
    Gui, Guide:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, Guide:Add, Text, x24 y59 w752 h28 Center BackgroundTrans, One practical task at a time - try each task in your own Builder.
    Gui, Guide:Font, % LLARS_ThemeFont("s10 Bold c526885"), Segoe UI
    Gui, Guide:Add, Text, x39 y139 w720 h25 vGeneratorGuidePageLabel BackgroundTrans, % "TASK 1 OF " . Generator_GuidePageCount()
    Gui, Guide:Font, % LLARS_ThemeFont("s15 Bold c183352"), Segoe UI
    Gui, Guide:Add, Text, x39 y172 w720 h36 vGeneratorGuideTitle BackgroundTrans, % Generator_GuidePageHeading(1)
    Gui, Guide:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, Guide:Add, Text, x39 y224 w718 h214 +Wrap vGeneratorGuideBody BackgroundTrans, % Generator_GuidePageText(1)
    Gui, Guide:Font, % LLARS_ThemeFont("s11 Bold c183352"), Segoe UI
    Gui, Guide:Add, Text, x39 y458 w718 h67 +Wrap vGeneratorGuideTask BackgroundTrans, % Generator_GuidePageTask(1)
    Gui, Guide:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Guide:Add, Button, x38 y563 w146 h43 vGeneratorGuideBackButton gGeneratorGuideBack Disabled, Previous
    Gui, Guide:Add, Button, x196 y563 w147 h43 vGeneratorGuideNextButton gGeneratorGuideNext, Next Task
    Gui, Guide:Add, Button, x354 y563 w222 h43 gGeneratorGuideDoThis, Show Me This Step
    Gui, Guide:Add, Button, x589 y563 w174 h43 gGeneratorGuideClose Default vGeneratorGuideCloseButton, Close
    Gui, Guide:Show, w800 h647, LLARS Creator Studio - Learn By Doing
    LLARS_VisualFinish("Guide")
    GuiControl, Guide:Focus, GeneratorGuideNextButton
}

Generator_GuidePageCount()
{
    return 11
}

Generator_GuidePageHeading(page)
{
    if (page = 1)
        return "Start with a working example"
    if (page = 2)
        return "Make your first Click, Key, or Wait"
    if (page = 3)
        return "Save a mouse position or key"
    if (page = 4)
        return "Make the script react to a color"
    if (page = 5)
        return "Repeat steps and make decisions"
    if (page = 6)
        return "Use the Banking Helper"
    if (page = 7)
        return "Set a safe, realistic delay"
    if (page = 8)
        return "Finish all required setup values"
    if (page = 9)
        return "Read the exact Run Order"
    if (page = 10)
        return "Validate, create, and review"
    return "Reopen a saved Creator project safely"
}

Generator_UpdateGuidePage()
{
    global GeneratorGuidePage
    GuiControl, Guide:Text, GeneratorGuideTitle, % Generator_GuidePageHeading(GeneratorGuidePage)
    GuiControl, Guide:Text, GeneratorGuideBody, % Generator_GuidePageText(GeneratorGuidePage)
    GuiControl, Guide:Text, GeneratorGuideTask, % Generator_GuidePageTask(GeneratorGuidePage)
    GuiControl, Guide:Text, GeneratorGuidePageLabel, % "TASK " . GeneratorGuidePage . " OF " . Generator_GuidePageCount()
    if (GeneratorGuidePage = 1)
        GuiControl, Guide:Disable, GeneratorGuideBackButton
    else
        GuiControl, Guide:Enable, GeneratorGuideBackButton
    if (GeneratorGuidePage = Generator_GuidePageCount())
        GuiControl, Guide:Disable, GeneratorGuideNextButton
    else
        GuiControl, Guide:Enable, GeneratorGuideNextButton
}

; Each page answers what to do, why it matters, and what the user should see.
; Nothing here runs a script, writes source, or bypasses Creator validation.
Generator_GuidePageText(page)
{
    if (page = 1)
        return "1. Open Starting Examples and pick a task similar to yours.`n`n2. Read its ready-made steps in Build My Steps. Double-click any step to change it.`n`n3. Keep the example until you understand the order. A blank script is also available from the opening screen."
    if (page = 2)
        return "1. Choose Click to use a saved mouse position, Press Key to use a keyboard key, or Wait to pause before the next step.`n`n2. Enter values in the Step editor. Fields marked * are required. The help panel explains each field.`n`n3. Save Step, then double-click it in the list to adjust it. Use Move Up/Down to change execution order."
    if (page = 3)
        return "1. A step that uses a saved position, hotkey or color refers to a named Setup Value, not a hard-coded coordinate.`n`n2. Open Setup Values and create or edit the matching entry. Check every name used by your steps.`n`n3. A setup value can be reused by several steps. Changing it can affect every step that references that name."
    if (page = 4)
        return "1. Choose a supported Color Detection or condition action from the action library; some actions appear under advanced choices.`n`n2. In Setup Values, save the target pixel location and the color you want to detect.`n`n3. Use an If/End Block around the actions that should happen when the color matches. Check the Run Order before saving."
    if (page = 5)
        return "1. Select Repeat or Decide to add Repeat N Times, Repeat Forever, Else, or End Block.`n`n2. Put the actions you want repeated inside the block, then add End Block.`n`n3. For conditions, put the yes-actions after If, use Else for no-actions if needed, and end with End Block. Always add a reasonable Wait in loops."
    if (page = 6)
        return "1. Banking Helper can add the standard LLARS banking sequence instead of making you build every banking action by hand.`n`n2. Choose a compatible banking method and review the inserted steps.`n`n3. Follow the required setup prompts. If editing an existing script, the saved banking workflow is protected against unsafe changes."
    if (page = 7)
        return "1. Add a Wait after the action you want to pause. New waits use names such as Wait 01 - After Click so they are easy to find in Config.ini.`n`n2. Open Setup Values and enter its minimum and maximum in SECONDS, not milliseconds.`n`n3. A Wait pauses at that exact position in the run order. It does not automatically detect a game event or confirm that an action succeeded."
    if (page = 8)
        return "1. Open Check & Save, then Setup Values. Use Add Missing Values for unresolved names.`n`n2. Edit mouse positions, colors, keys, and delays required by your steps.`n`n3. Return to Check & Save and choose Check Script Now. Use Help Me Fix It to open the appropriate editor for the first error. Do not create a script while required values are missing or invalid."
    if (page = 9)
        return "1. Open Run Order to see the exact sequence LLARS will generate.`n`n2. Confirm that clicks, waits, banking actions, repeats, If/Else and End Block are in the right places.`n`n3. Remember: one Wait only delays the next step; it does not make a condition true or guarantee a successful click."
    if (page = 10)
        return "1. Open Check & Save and choose Check Script Now. LLARS checks required fields and script structure, but cannot prove game actions will work.`n`n2. Read the enlarged plain-language step review. Use Help Me Fix It for the first blocker, then check again.`n`n3. Use Create My Script only after reviewing timing, target and order. Generated scripts can later send real input; test safely on a suitable screen."
    return "1. From Creator Studio choose Open an Existing Creator Script, or use Edit Scripts in the Launcher.`n`n2. Pick the saved Creator project. LLARS checks the saved project and its matching source/config before allowing edits.`n`n3. Edit and save normally. A standalone hand-written .ahk file is not automatically converted into a Creator project."
}

Generator_GuidePageTask(page)
{
    if (page = 1)
        return "TRY IT: Open Starting Examples and inspect the first step."
    if (page = 2)
        return "TRY IT: Start with the Click editor, save the action, then add Wait and Press Key."
    if (page = 3)
        return "TRY IT: Name a new mouse-position value in the Setup Value editor."
    if (page = 4)
        return "TRY IT: Enter the Pixel Matches condition, then set its named pixel and color."
    if (page = 5)
        return "TRY IT: Build a Repeat N Times block and finish it with End Block."
    if (page = 6)
        return "TRY IT: Open Banking Helper and review its suggested steps."
    if (page = 7)
        return "TRY IT: Add a Wait, then set its duration in Setup Values."
    if (page = 8)
        return "TRY IT: Resolve missing setup values, then run validation."
    if (page = 9)
        return "TRY IT: Inspect the generated Run Order without executing it."
    if (page = 10)
        return "TRY IT: Open Check & Save and use Help Me Fix It to reach the first required correction."
    return "TRY IT: Reopen a saved Creator project and verify its steps."
}

; The on-screen banking wording describes what users do; the internal values
; stay Normal/MES for script directories and runtime compatibility.
Generator_BankingLabel(family)
{
    return family = "MES" ? "Menu Entry Swapper (no preset)" : "Standard banking (Bank Preset)"
}

Generator_BankingModeFromLabel(label)
{
    return InStr(label, "Menu Entry Swapper") ? "MES" : "Normal"
}

Generator_ShowSequenceBuilder()
{
    global GeneratorActionCategory, GeneratorActionChoice, GeneratorSequenceAdvanced
    global GeneratorActionHelp, GeneratorActionOutcome, GeneratorSequenceList, GeneratorSequencePreview, GeneratorConfigPreview
    global GeneratorRuntimeEstimateSummary, GeneratorPreflightSummary, GeneratorPreflightDetails
    global GeneratorSequence, GeneratorSequenceHWND, GeneratorSequenceFamily, GeneratorSequenceOutputParent
    global GeneratorSequenceSaveProject, GeneratorProjectStatus, GeneratorSequenceBankingMethod, GeneratorSequenceCapabilitySummary
    global GeneratorSequenceScriptName, GeneratorScriptName, GeneratorSequencePage, GeneratorSequenceScriptNameHwnd, GeneratorSequenceCustomCode
    global GeneratorSequenceTabs, GeneratorSequenceEditButton, GeneratorSequenceDuplicateButton
    global GeneratorSequenceRemoveButton, GeneratorSequenceUpButton, GeneratorSequenceDownButton
    global GeneratorSequenceClearButton, GeneratorSequenceReviewButton, GeneratorSequenceRuntimeButton
    global GeneratorSequenceBackButton, GeneratorSequenceOpenButton, GeneratorSequenceCreateButton
    global GeneratorSequenceCloseButton, GeneratorSequenceScriptNameLabel
    global GeneratorSequenceIdentityButton
    global GeneratorSequenceBuildRunOrderButton, GeneratorSequenceReviewRunOrderButton
    global GeneratorSequenceTopDivider
    global GeneratorWizardHint, GeneratorReviewPlainSummary, GeneratorReviewNextStep, GeneratorReviewStepCount
    global GeneratorSequenceMoreButton, GeneratorSequenceTestButton, GeneratorCodePreviewButton
    global GeneratorSequenceAddActionButton, GeneratorSequenceQuickClickButton, GeneratorSequenceQuickKeyButton
    global GeneratorSequenceQuickWaitButton, GeneratorSequenceFlowButton
    global GeneratorSequenceGoReviewButton, GeneratorSequenceLiveCodeButton, GeneratorReviewLiveCodeButton
    global GeneratorSequenceBuildNavHwnd, GeneratorSequenceReviewNavHwnd
    global GeneratorDockCode, GeneratorDockCodeHwnd, GeneratorDockTitle, GeneratorDockCard
    global GeneratorDockVisible

    if !IsObject(GeneratorSequence)
        GeneratorSequence := []
    if (GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
    {
        Gui, 1:Hide
        WinShow, % "ahk_id " . GeneratorSequenceHWND
        WinActivate, % "ahk_id " . GeneratorSequenceHWND
        return
    }

    GeneratorSequenceBankingMethod := Generator_BankingLabel(GeneratorSequenceFamily)
    GeneratorSequenceScriptName := GeneratorScriptName
    Gui, Sequence:New, +OwnDialogs +Resize +MinSize1250x770 +HwndGeneratorSequenceHWND +LabelGeneratorSequence +AlwaysOnTop
    LLARS_VisualPrepare("Sequence")
    LLARS_VisualAccent("Sequence", 1810)
    LLARS_VisualBanner("Sequence", 1810, 78)
    Gui, Sequence:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, Sequence:Add, Text, x24 y9 w430 h31 BackgroundTrans, LLARS CREATOR STUDIO
    Gui, Sequence:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, Sequence:Add, Text, x25 y42 w430 h22 BackgroundTrans, Build steps, check setup, then save.
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold cFFFFFF"), Segoe UI
    Gui, Sequence:Add, Text, x463 y32 w102 h24 BackgroundTrans, Banking type
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, DropDownList, x570 y24 w300 vGeneratorSequenceBankingMethod gGeneratorSequenceFamilyChanged, Standard banking (Bank Preset)|Menu Entry Swapper (no preset)
    GuiControl, Sequence:ChooseString, GeneratorSequenceBankingMethod, %GeneratorSequenceBankingMethod%
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x884 y24 w175 h34 vGeneratorSequenceGoReviewButton gGeneratorSequenceReviewPage, Check & Save
    Gui, Sequence:Add, Button, x1069 y24 w155 h34 gGeneratorSequenceBeginnerHelp, How It Works

    Gui, Sequence:Font, % LLARS_ThemeFont("s12 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Tab2, x20 y79 w1210 h602 vGeneratorSequencePage gGeneratorSequencePageChanged, BUILD|REVIEW
    Gui, Sequence:Tab, 1
    Gui, Sequence:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x34 y116 w200 h33 gGeneratorSequenceStarterTemplates, Choose an Example
    Gui, Sequence:Add, Button, x245 y116 w200 h33 gGeneratorSequenceBankingWorkflow, Banking Helper
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x465 y119 w735 h37 +Wrap vGeneratorWizardHint BackgroundTrans, Start with an example or choose a step below. Nothing runs until you launch your saved script.
    Gui, Sequence:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x34 y158 w1150 h25, Choose what your script should do next
    Gui, Sequence:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x54 y186 w105 h26, Step type
    Gui, Sequence:Add, DropDownList, x165 y182 w232 vGeneratorActionCategory gGeneratorSequenceCategoryChanged
    Gui, Sequence:Add, Text, x416 y186 w65 h25, Do this
    Gui, Sequence:Add, DropDownList, x483 y182 w425 vGeneratorActionChoice gGeneratorSequenceActionChanged
    Gui, Sequence:Add, CheckBox, x929 y184 w267 h26 vGeneratorSequenceAdvanced gGeneratorSequenceAdvancedChanged, Show advanced choices
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x54 y218 w740 h21, What this step does
    Gui, Sequence:Add, Text, x828 y218 w360 h21, When your script runs
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Edit, x54 y242 w753 h82 vGeneratorActionHelp ReadOnly +Wrap +VScroll, Choose a step to read what it does.
    Gui, Sequence:Add, Edit, x828 y242 w366 h82 vGeneratorActionOutcome ReadOnly +Wrap +VScroll, You are planning your script; nothing runs while you edit.
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x54 y331 w181 h32 vGeneratorSequenceAddActionButton gGeneratorSequenceAddAction, Add This Step
    Gui, Sequence:Add, Button, x245 y331 w120 h32 vGeneratorSequenceQuickClickButton gGeneratorSequenceQuickClick, Click
    Gui, Sequence:Add, Button, x375 y331 w120 h32 vGeneratorSequenceQuickKeyButton gGeneratorSequenceQuickKey, Press Key
    Gui, Sequence:Add, Button, x505 y331 w120 h32 vGeneratorSequenceQuickWaitButton gGeneratorSequenceQuickWait, Wait
    Gui, Sequence:Add, Button, x636 y331 w170 h32 vGeneratorSequenceFlowButton gGeneratorSequenceAddFlow, Repeat or Decide
    Gui, Sequence:Add, Button, x815 y331 w142 h32 vGeneratorSequenceMoreButton gGeneratorCreatorHelpOpen, More Details
    Gui, Sequence:Add, Button, x966 y331 w112 h32 vGeneratorSequenceTestButton gGeneratorSequenceTestSelected, Test Step
    Gui, Sequence:Add, Button, x1085 y331 w129 h32 gGeneratorSequenceAddCustom vGeneratorSequenceCustomCode, Advanced Code
    Gui, Sequence:Add, Button, x1085 y331 w129 h32 vGeneratorSequenceLiveCodeButton gGeneratorDockToggle, Live Code
    Gui, Sequence:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x34 y370 w1160 h26, Your script, from first step to last - double-click any step to edit it
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, ListView, x34 y398 w1180 h225 vGeneratorSequenceList Grid -Multi gGeneratorSequenceListEvent, #|Action|Setup / Target|Timing|Progress|Other details
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x34 y635 w142 h31 vGeneratorSequenceEditButton gGeneratorSequenceEdit, Edit Step
    Gui, Sequence:Add, Button, x184 y635 w142 h31 vGeneratorSequenceDuplicateButton gGeneratorSequenceDuplicate, Duplicate
    Gui, Sequence:Add, Button, x334 y635 w142 h31 vGeneratorSequenceRemoveButton gGeneratorSequenceDelete, Remove
    Gui, Sequence:Add, Button, x484 y635 w125 h31 vGeneratorSequenceUpButton gGeneratorSequenceMoveUp, Move Up
    Gui, Sequence:Add, Button, x617 y635 w125 h31 vGeneratorSequenceDownButton gGeneratorSequenceMoveDown, Move Down
    Gui, Sequence:Add, Button, x750 y635 w135 h31 vGeneratorSequenceClearButton gGeneratorSequenceClear, Remove All Steps
    Gui, Sequence:Add, Button, x893 y635 w101 h31 vGeneratorSequenceBuildRunOrderButton gGeneratorSequenceRunOrder, Run Order
    Gui, Sequence:Add, Button, x1003 y635 w211 h32 vGeneratorSequenceReviewButton gGeneratorSequenceReviewPage, Check & Save

    Generator_LayoutActionToolbar(false)
    Gui, Sequence:Tab, 2
    ; Match the main builder's navy/green hierarchy. These are three actionable
    ; sections, not a raw code workspace; all controls remain in the existing tab.
    Gui, Sequence:Font, % LLARS_ThemeFont("s14 Bold c183352"), Segoe UI
    Gui, Sequence:Add, Text, x35 y121 w510 h31 BackgroundTrans, CHECK YOUR SCRIPT & SAVE
    Gui, Sequence:Font, % LLARS_ThemeFont("s11 Norm c526885"), Segoe UI
    Gui, Sequence:Add, Text, x560 y128 w634 h27 Right BackgroundTrans vGeneratorReviewStepCount, Review your steps, setup and safety checks before creating.
    Gui, Sequence:Add, Text, % LLARS_ThemeOptions("x34 y157 w1180 h2 BackgroundADDE8A Disabled hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"ADDE8A")

    Gui, Sequence:Font, % LLARS_ThemeFont("s12 Bold c183352"), Segoe UI
    Gui, Sequence:Add, Text, x37 y168 w780 h27 BackgroundTrans, 1. SET UP THE VALUES YOUR STEPS USE
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x54 y197 w800 h38 +Wrap BackgroundTrans vGeneratorSequenceCapabilitySummary, LLARS will list which setup values your steps need here.
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x867 y189 w158 h37 gGeneratorSequenceConfigManager, Edit Setup Values
    Gui, Sequence:Add, Button, x1034 y189 w163 h37 gGeneratorSequenceSetupPreview, What Do I Need?
    Gui, Sequence:Add, Text, % LLARS_ThemeOptions("x34 y236 w1180 h1 Disabled BackgroundDCE6ED hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"DCE6ED")

    Gui, Sequence:Font, % LLARS_ThemeFont("s12 Bold c183352"), Segoe UI
    Gui, Sequence:Add, Text, x37 y247 w760 h27 BackgroundTrans, 2. CHECK FOR MISSING VALUES OR ERRORS
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x54 y277 w794 h24 +Wrap BackgroundTrans vGeneratorPreflightSummary, LLARS will check your script for problems.
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x867 y269 w158 h36 gGeneratorSequenceValidate, Check Script Now
    Gui, Sequence:Add, Button, x1034 y269 w163 h36 gGeneratorSequenceFixFirst, Help Me Fix It
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Edit, x54 y307 w1143 h43 vGeneratorPreflightDetails ReadOnly +Wrap +VScroll -Tabstop, Any missing values or safety warnings will appear here.
    Gui, Sequence:Add, Text, % LLARS_ThemeOptions("x34 y354 w1180 h1 Disabled BackgroundDCE6ED hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"DCE6ED")

    Gui, Sequence:Font, % LLARS_ThemeFont("s12 Bold c183352"), Segoe UI
    Gui, Sequence:Add, Text, x37 y367 w732 h27 BackgroundTrans, 3. REVIEW WHAT YOUR SCRIPT WILL DO
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
    Gui, Sequence:Add, Text, x785 y370 w410 h24 Right BackgroundTrans, Read-only summary - edit steps in the first tab.
    ; The source/config previews remain available for parity and optional View Code.
    Gui, Sequence:Add, Edit, x54 y401 w448 h242 vGeneratorSequencePreview ReadOnly +Wrap Hidden
    Gui, Sequence:Add, Edit, x518 y401 w446 h242 vGeneratorConfigPreview ReadOnly +Wrap Hidden
    Gui, Sequence:Font, % LLARS_ThemeFont("s12 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Edit, x54 y401 w910 h242 vGeneratorReviewPlainSummary ReadOnly +Wrap +VScroll -Tabstop, Your plain-language step summary appears here when you review your script.
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c183352"), Segoe UI
    Gui, Sequence:Add, Text, x54 y653 w910 h23 +Wrap BackgroundTrans vGeneratorReviewNextStep, NEXT: Add a step, then check setup and validation.
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
    Gui, Sequence:Add, Text, x982 y654 w216 h22 BackgroundTrans vGeneratorRuntimeEstimateSummary, Time estimate appears here when one is available.
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x982 y401 w216 h38 vGeneratorSequenceReviewRunOrderButton gGeneratorSequenceRunOrder, Exact Run Order
    Gui, Sequence:Add, Button, x982 y447 w216 h38 vGeneratorSequenceRuntimeButton gGeneratorSequenceRuntimeDetails, Time Estimate
    Gui, Sequence:Add, Button, x982 y493 w216 h38 vGeneratorCodePreviewButton gGeneratorCodePreview, View Code / Config
    Gui, Sequence:Add, Button, x982 y539 w216 h38 vGeneratorSequenceBackButton gGeneratorSequenceBuildPage, Back to Steps
    Gui, Sequence:Add, Button, x982 y585 w216 h38 vGeneratorReviewLiveCodeButton gGeneratorDockToggle, Live Code

    ; Keep the saved-project picker and save-folder chooser on demand. A single
    ; compact footer makes room for more steps without enlarging the window.
    Gui, Sequence:Tab
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x22 y687 w1206 h19 vGeneratorProjectStatus, New script: choose an example, or add your first step above.
    Gui, Sequence:Add, Text, % LLARS_ThemeOptions("x22 y710 w1206 h1 Disabled BackgroundE6ECF3 vGeneratorSequenceTopDivider hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"E6ECF3")
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Text, x22 y724 w83 h25 vGeneratorSequenceScriptNameLabel, Script name
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Sequence:Add, Edit, x107 y718 w199 h29 vGeneratorSequenceScriptName hwndGeneratorSequenceScriptNameHwnd gGeneratorSequenceScriptNameChanged, %GeneratorSequenceScriptName%
    Gui, Sequence:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x314 y717 w135 h34 vGeneratorSequenceIdentityButton gGeneratorSequenceIdentity, Script Information
    Gui, Sequence:Add, Button, x457 y717 w168 h34 vGeneratorSequenceOpenButton gGeneratorSequenceOpenProject, Open Saved Script
    Gui, Sequence:Add, Button, x633 y717 w142 h34 gGeneratorSequenceSaveProject vGeneratorSequenceSaveProject Disabled, Save Changes
    Gui, Sequence:Add, Button, x783 y717 w286 h34 vGeneratorSequenceCreateButton gGeneratorSequenceCreate, Create My Script
    Gui, Sequence:Add, Button, x1081 y717 w147 h34 vGeneratorSequenceCloseButton gGeneratorSequenceClose, Close

    ; The only way to open/close the attached dock is the blue Live Code button
    ; in Build My Steps. No duplicate Close button, hint, or floating preview.
    ; The dock header lives in the existing mountain banner; the body is code.
    ; Config.ini is intentionally NOT shown here (Check & Save > View Code).
    ; The wider, wrapped dock requires vertical scrolling only; its title is
    ; centered on exactly the same horizontal span as the code editor.
    dockAsset := LLARS_VisualAsset("panel_429x592.png")
    if (dockAsset = "")
        dockAsset := LLARS_VisualAsset("panel.png")
    if (dockAsset != "")
        Gui, Sequence:Add, Picture, x1250 y88 w550 h674 vGeneratorDockCard, % LLARS_ThemeArtwork(dockAsset,550,674)
    else
    {
        Gui, Sequence:Add, Text, % LLARS_ThemeOptions("x1250 y88 w550 h674 vGeneratorDockCard BackgroundFFFFFF hwndllarsThemeFillHwnd")
        LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    }
    Gui, Sequence:Font, % LLARS_ThemeFont("s14 Bold cFFFFFF"), Segoe UI
    Gui, Sequence:Add, Text, x1262 y31 w526 h33 vGeneratorDockTitle Center BackgroundTrans, LIVE AHK CODE
    Gui, Sequence:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Consolas
    Gui, Sequence:Add, Edit, x1262 y102 w526 h650 vGeneratorDockCode +HwndGeneratorDockCodeHwnd ReadOnly +Wrap +VScroll -Tabstop

    ; Two large route buttons replace the awkward thin native tab labels.
    ; The underlying AHK Tab2 still owns and hides each page's controls.
    Gui, Sequence:Font, % LLARS_ThemeFont("s12 Bold c24324A"), Segoe UI
    Gui, Sequence:Add, Button, x22 y80 w590 h34 +HwndGeneratorSequenceBuildNavHwnd gGeneratorSequenceBuildPage, 1   BUILD MY STEPS
    Gui, Sequence:Add, Button, x620 y80 w607 h34 +HwndGeneratorSequenceReviewNavHwnd gGeneratorSequenceReviewPage, 2   CHECK & SAVE

    if (GeneratorOpenProjectPath != "")
    {
        GuiControl, Sequence:Disable, GeneratorSequenceBankingMethod
        GuiControl, Sequence:Disable, GeneratorSequenceScriptName
        GuiControl, Sequence:Disable, GeneratorSequenceCreate
        GuiControl, Sequence:Enable, GeneratorSequenceSaveProject
        GuiControl, Sequence:, GeneratorProjectStatus, % "Editing: " . GeneratorScriptName
    }
    Generator_RefreshActionLibrary(false)
    Generator_ReconcileConfigRequirements(false)
    Generator_RefreshSequence()
    Generator_UpdateWizardCoach()
    ; The launch choices and builder are successive steps, not two competing windows.
    Gui, 1:Hide
    ; Grow the step list and previews when the builder is resized.
    GeneratorDockVisible := false
    ; Never reveal the pane accidentally when the main GUI is manually widened.
    for _, control in ["GeneratorDockCard", "GeneratorDockTitle", "GeneratorDockCode"]
        GuiControl, Sequence:Hide, %control%
    Gui, Sequence:Show, w1250 h770, LLARS Guided Script Builder
    LLARS_VisualFinish("Sequence")
    LLARS_VisualWindow(GeneratorSequenceHWND)
    Generator_UpdateBuilderNavigation(1)
    GuiControl, Sequence:Focus, GeneratorSequenceScriptName
    ; Focus the name, with no text highlighted and the caret at the end.
    SendMessage, 0xB1, -1, -1,, % "ahk_id " . GeneratorSequenceScriptNameHwnd
}

; Keep action lists, preview panes, and their associated controls in sync.
; Move ALL separators with their corresponding footer controls; otherwise a
; resized Review tab visually draws a divider through its buttons.
; UI-only guidance. The authoritative action catalog, project writer and
; Creator preflight remain unchanged by this presentation layer.
Generator_QuickAction(functionName)
{
    entry := LLARS_CreatorAPIGet(functionName)
    if !IsObject(entry) || !entry.GeneratorSafe || entry.AdvancedOnly
    {
        MsgBox, 0x40030, LLARS Creator Studio, The selected action is not available. Choose an action from the catalog instead.
        return
    }
    Generator_OpenActionEditor(0, functionName)
}

Generator_UpdateWizardCoach()
{
    global GeneratorSequence, GeneratorSequenceHWND, GeneratorWizardHint, GeneratorOpenProjectPath
    if !(GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
        return
    count := IsObject(GeneratorSequence) ? GeneratorSequence.Length() : 0
    if (count = 0)
        hint := "YOUR NEXT STEP: Choose an example, or pick an action below and select Add This Step."
    else if (count = 1)
        hint := "1 step added. Add another action or select Check & Save when ready."
    else
        hint := count . " steps ready. Double-click a step to edit it, or move it into the right order."
    if (GeneratorOpenProjectPath != "")
        hint .= "  You are editing a saved project."
    GuiControl, Sequence:, GeneratorWizardHint, %hint%
    for _, button in ["GeneratorSequenceEditButton", "GeneratorSequenceDuplicateButton"
        , "GeneratorSequenceRemoveButton", "GeneratorSequenceUpButton", "GeneratorSequenceDownButton"
        , "GeneratorSequenceClearButton", "GeneratorSequenceBuildRunOrderButton"]
    {
        if (count = 0)
            GuiControl, Sequence:Disable, %button%
        else
            GuiControl, Sequence:Enable, %button%
    }
}

Generator_UpdateReviewSummary(report := "")
{
    global GeneratorSequence, GeneratorSequenceHWND, GeneratorScriptName
    if !(GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
        return
    if !IsObject(report)
        report := Generator_RunCreatorPreflight(false)
    count := IsObject(GeneratorSequence) ? GeneratorSequence.Length() : 0
    name := Trim(GeneratorScriptName)
    if (name = "")
        name := "(name not entered yet)"
    result := "YOUR SCRIPT: " . name . "`r`n"
    result .= count . " steps in execution order. Read down to see what LLARS will do.`r`n"
    result .= "Each Wait pauses BEFORE the following action; a Wait does not check whether an action succeeded.`r`n"
    result .= "---------------------------------------------------------------`r`n"
    if (count = 0)
        result .= "No steps yet. Go back and choose an example or add your first action.`r`n"
    else
    {
        for index, node in GeneratorSequence
        {
            if (index > 50)
            {
                result .= "... plus " . (count - 50) . " more steps. Open Exact Run Order to see every action.`r`n"
                break
            }
            description := Generator_ReviewHumanStep(node, index)
            result .= index . ". " . description . "`r`n"
        }
    }
    result .= "`r`nBEFORE USING YOUR SCRIPT: Check required setup, game focus, timing and step order; test on a safe screen first. LLARS can check your settings and structure, not guarantee success in the game."
    GuiControl, Sequence:, GeneratorReviewPlainSummary, %result%
    GuiControl, Sequence:, GeneratorReviewStepCount, % count . (count = 1 ? " step" : " steps") . "  |  " . report.Errors . " errors  |  " . report.Warnings . " warnings"
    if (count = 0)
        next := "NEXT: Return to Build My Steps and add your first action."
    else if (report.Errors)
        next := "FIX FIRST: " . Generator_ReviewFirstFix(report)
    else if (report.Warnings)
        next := "NEXT: Review the warnings; save only when the steps look right."
    else
        next := "SETUP CHECK PASSED: Review step order, save, then safely test before trusting the script."
    GuiControl, Sequence:, GeneratorReviewNextStep, %next%
}

; Human-facing wording is derived from the real catalog and actual saved
; timing ranges. This describes the planned sequence, not a live game test.
; A wait's number in the execution review is its order among waits,
; not the overall script line. Existing saved Config.ini names remain stable.
Generator_ExecutionWaitOrdinal(stepIndex)
{
    global GeneratorSequence
    ordinal := 0
    for index, item in GeneratorSequence
    {
        if (index > stepIndex)
            break
        if Generator_IsConfiguredWait(item)
            ordinal++
    }
    return ordinal
}

; Display hotkey actions in execution order, like named waits. The
; configured section (e.g. Bank Preset) remains untouched for compatibility.
Generator_ExecutionHotkeyOrdinal(stepIndex)
{
    global GeneratorSequence
    ordinal := 0
    for index, item in GeneratorSequence
    {
        if (index > stepIndex)
            break
        if (IsObject(item) && item.HasKey("Function") && item.Function = "LLARS_PressHotkey")
            ordinal++
    }
    return ordinal
}

Generator_ReviewHumanStep(node, index)
{
    if (node.Kind = "custom")
        return "ADVANCED CODE - cannot be fully checked by the no-code validator. Review before running."
    if (node.Kind = "flow")
        return Generator_RunOrderActionLabel(node) . (node.FlowType = "repeat_n" ? " (" . node.Count . " times)" : "")
    if (Generator_IsConfiguredWait(node))
    {
        name := node.Values.HasKey("section") ? node.Values.section : "(missing delay name)"
        ordinal := Generator_ExecutionWaitOrdinal(index)
        return "Wait #" . ordinal . ": " . Generator_TimingRangeLabel(name) . " [" . name . "] BEFORE: " . Generator_RunOrderNextAction(index)
    }
    return Generator_RunOrderActionLabel(node)
}

; Help the user reach the appropriate existing editor for the FIRST actual
; blocking issue. Never silently "fix" source or generate an unverified script.
Generator_ReviewOpenFirstFix()
{
    global GeneratorSequenceScriptName
    report := Generator_RunCreatorPreflight(true)
    Generator_DisplayCreatorPreflight(report)
    Generator_UpdateReviewSummary(report)
    if (!report.Errors)
    {
        MsgBox, 0x40040, LLARS Creator Check, No blocking errors remain. Read any warnings and review your step order before saving. Real in-game testing is still necessary.
        return
    }
    first := ""
    for _, issue in report.Issues
    {
        if (issue.Severity = "Error")
        {
            first := issue
            break
        }
    }
    if !IsObject(first)
        return
    code := first.Code
    if (code = "IDENTITY")
    {
        ; Destination/name issues belong in the visible script-name field, not
        ; Script Information. Keep the blocker readable and show the right control.
        Generator_SelectBuilderPage(2)
        GuiControl, Sequence:, GeneratorReviewNextStep, % "FIX THIS FIRST: " . first.Text
        GuiControl, Sequence:Focus, GeneratorSequenceScriptName
    }
    else if (code = "SCRIPT_METADATA" || code = "SELECTOR_REGISTRY")
        Generator_ShowScriptDetails()
    else if (code = "EXTERNAL_SOURCE")
        Generator_OpenExistingCreatorProject()
    else if (code = "CONFIG" || code = "CONFIG_NAME" || code = "CAPABILITY_SCAN")
        Generator_ShowConfigManager()
    else if (InStr(code, "BANK"))
    {
        Generator_SelectBuilderPage(1)
        Generator_ShowBankingWorkflow()
    }
    else if (code = "EMPTY_SEQUENCE" || code = "MISSING_TIMING")
    {
        Generator_SelectBuilderPage(1)
        if (code = "MISSING_TIMING")
            Generator_QuickAction("LLARS_Sleep")
        else
            Generator_ShowStarterTemplates()
    }
    else if (InStr(code, "API") || InStr(code, "ACTION") || InStr(code, "BLOCK")
          || InStr(code, "LOOP") || code = "ELSE" || code = "END_BLOCK"
          || code = "UNKNOWN_FLOW" || code = "RESULT_VARIABLE"
          || code = "EMPTY_CUSTOM" || code = "UNCLOSED_BLOCK")
    {
        Generator_SelectBuilderPage(1)
        ; When the validator identifies a numbered item, open that actual
        ; action/flow editor. Merely focusing the list was not enough for beginners.
        if RegExMatch(first.Text, "i)\b(?:item|step)\s+(\d+)", match)
        {
            index := match1 + 0
            Gui, Sequence:Default
            GuiControl, Sequence:Focus, GeneratorSequenceList
            LV_Modify(0, "-Select")
            LV_Modify(index, "Select Focus Vis")
            if (code = "UNKNOWN_API" || code = "UNKNOWN_ACTION" || code = "ACTION_MODEL")
                MsgBox, 0x40030, LLARS Creator Check, % first.Text . "`n`nThis saved action cannot be edited with the current no-code catalog. Remove the highlighted step and add a supported replacement. Your other steps are unchanged."
            else
                Generator_EditSelectedSequence()
        }
        else
        {
            GuiControl, Sequence:Focus, GeneratorSequenceList
            MsgBox, 0x40040, LLARS Creator Check, % first.Text . "`n`nSelect the affected step, then choose Edit Step to correct it."
        }
    }
    else
        Generator_ShowPreflightDetails()
}

Generator_ReviewFirstFix(report)
{
    for _, issue in report.Issues
    {
        if (issue.Severity != "Error")
            continue
        if (issue.Code = "IDENTITY" || issue.Code = "SCRIPT_METADATA")
            return "Enter a name at the bottom; open Script Information if more details are missing."
        if (issue.Code = "CONFIG" || InStr(issue.Code, "TIMING") || InStr(issue.Code, "CAPABILITY"))
            return "Choose Edit Setup Values and complete the missing named values."
        if (InStr(issue.Code, "BLOCK") || InStr(issue.Code, "ACTION") || issue.Code = "EMPTY_SEQUENCE")
            return "Choose Build My Steps and fix the indicated action or block."
        if (InStr(issue.Code, "BANK"))
            return "Review Banking Helper and confirm the chosen banking type."
        return "Read the first error in section 2, make that correction, then Check Script Now."
    }
    return "Review the issues above and check again."
}

; The optional attached drawer is part of the main Builder window. Its width
; changes only on explicit user action; the original editing panel stays put.
Generator_LayoutActionToolbar(showAdvanced := false)
{
    ; The nine-button advanced row is measured to fit from x54 through x1214.
    ; Never place Custom Code or Test Step over the persistent Live Code button.
    if (showAdvanced)
    {
        positions := {GeneratorSequenceAddActionButton:[54,156]
            , GeneratorSequenceQuickClickButton:[217,105]
            , GeneratorSequenceQuickKeyButton:[329,116]
            , GeneratorSequenceQuickWaitButton:[452,93]
            , GeneratorSequenceFlowButton:[552,158]
            , GeneratorSequenceMoreButton:[717,120]
            , GeneratorSequenceTestButton:[844,94]
            , GeneratorSequenceCustomCode:[945,133]
            , GeneratorSequenceLiveCodeButton:[1085,129]}
    }
    else
    {
        positions := {GeneratorSequenceAddActionButton:[54,181]
            , GeneratorSequenceQuickClickButton:[245,120]
            , GeneratorSequenceQuickKeyButton:[375,120]
            , GeneratorSequenceQuickWaitButton:[505,120]
            , GeneratorSequenceFlowButton:[636,170]
            , GeneratorSequenceMoreButton:[815,142]
            , GeneratorSequenceLiveCodeButton:[1085,129]}
    }
    for name, pos in positions
        GuiControl, Sequence:Move, %name%, % "x" . pos[1] . " w" . pos[2]
    for _, name in ["GeneratorSequenceCustomCode", "GeneratorSequenceTestButton"]
    {
        if (showAdvanced)
            GuiControl, Sequence:Show, %name%
        else
            GuiControl, Sequence:Hide, %name%
    }
    GuiControl, Sequence:Show, GeneratorSequenceLiveCodeButton
}

Generator_ToggleCodeDock()
{
    global GeneratorDockVisible
    Generator_SetCodeDock(!GeneratorDockVisible)
}

Generator_SetCodeDock(show)
{
    global GeneratorSequenceHWND, GeneratorDockVisible, GeneratorSequenceLiveCodeButton, GeneratorReviewLiveCodeButton
    global GeneratorDockCodeHwnd
    if !(GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
        return
    ; The attached code dock is available on BOTH Builder pages.
    ; Do not close it during tab navigation or while showing validation.
    if (!!show = !!GeneratorDockVisible)
        return
    GeneratorDockVisible := !!show
    for _, control in ["GeneratorDockCard", "GeneratorDockTitle", "GeneratorDockCode"]
    {
        if (GeneratorDockVisible)
            GuiControl, Sequence:Show, %control%
        else
            GuiControl, Sequence:Hide, %control%
    }
    ; The right dock is clipped by the normal 1,250-wide window when closed.
    ; Expand the SAME HWND, so the user can continue editing without another GUI.
    width := GeneratorDockVisible ? 1810 : 1250
    Gui, Sequence:Show, % "w" . width . " NoActivate", LLARS Guided Script Builder
    ; Keep the expanded right edge in the monitor work area when possible.
    SysGet, creatorWork, MonitorWorkArea
    WinGetPos, px, py, pw, ph, % "ahk_id " . GeneratorSequenceHWND
    if (GeneratorDockVisible && px + pw > creatorWorkRight)
    {
        targetX := creatorWorkRight - pw
        if (targetX < creatorWorkLeft)
            targetX := creatorWorkLeft
        WinMove, % "ahk_id " . GeneratorSequenceHWND,, %targetX%, %py%
    }
    ; When screen space is limited, the window is still one movable workspace;
    ; there is never an unrelated floating code window covering the Builder.
    if (GeneratorDockVisible)
    {
        GuiControl, Sequence:, GeneratorSequenceLiveCodeButton, Hide Live Code
        GuiControl, Sequence:, GeneratorReviewLiveCodeButton, Hide Live Code
        Generator_RefreshDockCode()
        SendMessage, 0xB1, 0, 0,, % "ahk_id " . GeneratorDockCodeHwnd
        GuiControl, Sequence:Focus, % (Generator_CurrentBuilderPage() = 2 ? "GeneratorReviewLiveCodeButton" : "GeneratorSequenceLiveCodeButton")
    }
    else
    {
        GuiControl, Sequence:, GeneratorSequenceLiveCodeButton, Live Code
        GuiControl, Sequence:, GeneratorReviewLiveCodeButton, Live Code
    }
}

Generator_RefreshDockCode()
{
    global GeneratorDockVisible, GeneratorSequenceHWND, GeneratorDockCodeHwnd
    if (!GeneratorDockVisible || !GeneratorSequenceHWND)
        return
    GuiControlGet, code, Sequence:, GeneratorSequencePreview
    GuiControl, Sequence:, GeneratorDockCode, %code%
}

Generator_ShowCodePreview()
{
    global GeneratorCodePreviewHWND, GeneratorCodeSourceHwnd, GeneratorCodeConfigHwnd
    global GeneratorLiveCodeAHK, GeneratorLiveCodeConfig, GeneratorLiveCodeCloseButton
    if (GeneratorCodePreviewHWND && WinExist("ahk_id " . GeneratorCodePreviewHWND))
    {
        WinActivate, % "ahk_id " . GeneratorCodePreviewHWND
        return
    }
    GuiControlGet, sourceText, Sequence:, GeneratorSequencePreview
    GuiControlGet, configText, Sequence:, GeneratorConfigPreview
    Gui, Preview:Destroy
    Gui, Preview:New, +OwnDialogs +LabelGeneratorPreview +AlwaysOnTop +OwnerSequence +HwndGeneratorCodePreviewHWND
    LLARS_VisualPrepare("Preview", 11)
    LLARS_VisualBanner("Preview", 1050, 88)
    LLARS_VisualCard("Preview", 16, 102, 1018, 536)
    Gui, Preview:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, Preview:Add, Text, x26 y20 w990 h32 Center BackgroundTrans, LIVE CODE PREVIEW
    Gui, Preview:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, Preview:Add, Text, x24 y57 w1000 h25 Center BackgroundTrans, Read-only. Changes appear here when steps or setup values change. No code is executed.
    Gui, Preview:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Preview:Add, Text, x30 y118 w465 h27 BackgroundTrans, Generated script
    Gui, Preview:Add, Text, x550 y118 w465 h27 BackgroundTrans, Generated setup (Config.ini)
    Gui, Preview:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Consolas
    Gui, Preview:Add, Edit, x30 y150 w484 h401 vGeneratorLiveCodeAHK +HwndGeneratorCodeSourceHwnd ReadOnly +HScroll +VScroll, %sourceText%
    Gui, Preview:Add, Edit, x534 y150 w484 h401 vGeneratorLiveCodeConfig +HwndGeneratorCodeConfigHwnd ReadOnly +HScroll +VScroll, %configText%
    Gui, Preview:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Preview:Add, Button, x855 y591 w165 h38 vGeneratorLiveCodeCloseButton gGeneratorPreviewClose, Close
    Gui, Preview:Show, w1050 h647, LLARS Creator - Live Code Preview
    LLARS_VisualFinish("Preview")
    ; Windows often selects all text in the first Edit on first show. Avoid
    ; that distraction on BOTH read-only views and put focus on Close.
    SendMessage, 0xB1, 0, 0,, % "ahk_id " . GeneratorCodeSourceHwnd
    SendMessage, 0xB1, 0, 0,, % "ahk_id " . GeneratorCodeConfigHwnd
    GuiControl, Preview:Focus, GeneratorLiveCodeCloseButton
}

Generator_ResizeBuilder(height)
{
    extra := height - 770
    if (extra < 0)
        extra := 0
    GuiControl, Sequence:Move, GeneratorSequencePage, % "h" . (602 + extra)
    GuiControl, Sequence:Move, GeneratorSequenceList, % "h" . (225 + extra)
    GuiControl, Sequence:Move, GeneratorSequencePreview, % "h" . (242 + extra)
    GuiControl, Sequence:Move, GeneratorConfigPreview, % "h" . (242 + extra)
    GuiControl, Sequence:Move, GeneratorReviewPlainSummary, % "h" . (242 + extra)
    GuiControl, Sequence:Move, GeneratorDockCode, % "h" . (650 + extra)
    GuiControl, Sequence:Move, GeneratorDockCard, % "h" . (674 + extra)
    for control, y in {GeneratorSequenceEditButton:635, GeneratorSequenceDuplicateButton:635
        , GeneratorSequenceRemoveButton:635, GeneratorSequenceUpButton:635
        , GeneratorSequenceDownButton:635, GeneratorSequenceClearButton:635
        , GeneratorSequenceBuildRunOrderButton:635, GeneratorSequenceReviewButton:635
        , GeneratorReviewNextStep:653, GeneratorRuntimeEstimateSummary:654, GeneratorSequenceReviewRunOrderButton:401
        , GeneratorSequenceRuntimeButton:447, GeneratorCodePreviewButton:493, GeneratorSequenceBackButton:539
        , GeneratorSequenceOpenButton:717, GeneratorSequenceSaveProject:717
        , GeneratorSequenceCreateButton:717, GeneratorSequenceCloseButton:717
        , GeneratorSequenceScriptNameLabel:724, GeneratorSequenceScriptName:718
        , GeneratorSequenceIdentityButton:717
        , GeneratorSequenceTopDivider:710, GeneratorProjectStatus:687}
        GuiControl, Sequence:Move, %control%, % "y" . (y + extra)
}

; The starter picker consumes the catalog-defined patterns; no Creator API
; signatures or config types are independently maintained in this GUI.
Generator_SyncScriptNameToMain()
{
    global GeneratorSequenceHWND, GeneratorSyncingScriptName
    global GeneratorSequenceScriptName, GeneratorScriptName
    if !(GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
        return
    ; Synchronize only when the user leaves the active edit path. Avoid
    ; changing the focused control/caret or launching preflight from here.
    GuiControlGet, currentName, Sequence:, GeneratorSequenceScriptName
    GeneratorSequenceScriptName := currentName
    GeneratorScriptName := currentName
    GuiControlGet, mainName, 1:, GeneratorScriptName
    if (mainName != currentName)
    {
        GeneratorSyncingScriptName := true
        GuiControl, 1:, GeneratorScriptName, %currentName%
        GeneratorSyncingScriptName := false
    }
}

; The banking method is chosen before creating steps; editing a managed banking
; workflow uses the explicit conversion path, never a silent dropdown change.
Generator_ApplyUserBankingChoice(family)
{
    global GeneratorSequence, GeneratorSequenceFamily
    if (family = GeneratorSequenceFamily)
        return true
    for _, node in GeneratorSequence
    {
        if (IsObject(node) && node.HasKey("BankingWorkflow"))
        {
            Generator_RevertBankingChoice()
            MsgBox, 0x40030, LLARS Banking Type, This script already contains banking steps. Use Add Banking Steps, then Change Banking Method, to convert those steps safely.
            return false
        }
    }
    if !Generator_SetSequenceFamily(family)
    {
        Generator_RevertBankingChoice()
        return false
    }
    return true
}

Generator_RevertBankingChoice()
{
    global GeneratorSequenceFamily
    label := Generator_BankingLabel(GeneratorSequenceFamily)
    GuiControl, Sequence:ChooseString, GeneratorSequenceBankingMethod, %label%
    GuiControl, 1:ChooseString, GeneratorMainBankingMethod, %label%
}

Generator_SetSequenceFamily(family)
{
    global GeneratorOpenProjectPath, GeneratorSequenceFamily, GeneratorSequenceFamilyParents, GeneratorSequenceOutputParent
    if (GeneratorOpenProjectPath != "" && family != GeneratorSequenceFamily)
    {
        GuiControl, Sequence:ChooseString, GeneratorSequenceBankingMethod, % Generator_BankingLabel(GeneratorSequenceFamily)
        MsgBox, 0x40030, LLARS Guided Script Builder, The banking method cannot be changed while editing an existing script. Create a new script for the other method.
        return false
    }
	if (family != "Normal" && family != "MES")
		return false
	GeneratorSequenceFamily := family
	GeneratorSequenceOutputParent := GeneratorSequenceFamilyParents[family]
	GuiControl, Sequence:ChooseString, GeneratorSequenceBankingMethod, % Generator_BankingLabel(family)
	GuiControl, 1:ChooseString, GeneratorMainBankingMethod, % Generator_BankingLabel(family)
	
	Generator_RefreshCreatorPreflight()
	return true
}

; Banking steps reuse the existing catalog starter sequences, never a separate
; implementation of LLARS_Click/LLARS_PressHotkey parameter contracts.
Generator_BuildBankingSequence(mode, ByRef error)
{
	error := ""
	if (mode != "Normal" && mode != "MES")
	{
		error := "Unknown banking method."
		return ""
	}
	targetId := mode = "Normal" ? "normal_bank" : "mes_bank"
	for _, candidate in LLARS_CreatorStarterTemplates()
	{
		if (candidate.Id != targetId)
			continue
		whole := Generator_BuildStarterSequence(candidate, error)
		if !IsObject(whole)
			return ""
		result := []
		length := (mode = "Normal" ? 6 : 3)
		Loop, %length%
		{
			node := whole[A_Index]
			node.BankingWorkflow := mode
			node.BankingStep := A_Index
			result.Push(node)
		}
		return result
	}
	error := "Banking starter pattern is missing."
	return ""
}

; Starter projects can be safely converted only while their banking prefix is
; still the unmodified catalog pattern. User-edited steps are never rewritten.
Generator_TagBankingPrefix(ByRef sequence, mode)
{
	limit := mode = "Normal" ? 6 : 3
	Loop, %limit%
	{
		sequence[A_Index].BankingWorkflow := mode
		sequence[A_Index].BankingStep := A_Index
	}
}

Generator_BankingWorkflowRange(ByRef mode, ByRef startIndex, ByRef count)
{
	global GeneratorSequence
	mode := "", startIndex := 0, count := 0
	for index, node in GeneratorSequence
	{
		if !IsObject(node) || !node.HasKey("BankingWorkflow")
			continue
		if (node.BankingStep != 1 || startIndex)
			return false
		mode := node.BankingWorkflow
		startIndex := index
		count := mode = "Normal" ? 6 : (mode = "MES" ? 3 : 0)
		if !count || (index + count - 1 > GeneratorSequence.Length())
			return false
		Loop, %count%
		{
			item := GeneratorSequence[index + A_Index - 1]
			if !IsObject(item) || !item.HasKey("BankingWorkflow") || (item.BankingWorkflow != mode) || (item.BankingStep != A_Index)
				return false
		}
		for checkIndex, extra in GeneratorSequence
			if ((checkIndex < index || checkIndex >= index + count) && IsObject(extra) && extra.HasKey("BankingWorkflow"))
				return false
		return true
	}
	return false
}

Generator_BankingIsUnmodified(mode, startIndex, count)
{
	global GeneratorSequence
	reference := Generator_BuildBankingSequence(mode, error)
	if !IsObject(reference) || reference.Length() != count
		return false
	Loop, %count%
	{
		a := GeneratorSequence[startIndex + A_Index - 1], b := reference[A_Index]
		if (a.Kind != b.Kind || a.Function != b.Function || a.Negate != b.Negate)
			return false
		for key, value in b.Values
			if !a.Values.HasKey(key) || (a.Values[key] != value)
				return false
        for key, value in a.Values
            if !b.Values.HasKey(key)
                return false
        for _, property in ["ShowProgress", "ProgressStatus", "ProgressActivity"]
        {
            if (a.HasKey(property) != b.HasKey(property))
                return false
            if (a.HasKey(property) && a[property] != b[property])
                return false
        }
    }
    return true
}

Generator_ShowBankingWorkflow()
{
	global GeneratorBankingPreview
	global GeneratorBankingHWND, GeneratorBankingChoice, GeneratorSequenceFamily, GeneratorBankingConvertButton
	if (GeneratorBankingHWND && WinExist("ahk_id " . GeneratorBankingHWND))
	{
		WinActivate, % "ahk_id " . GeneratorBankingHWND
		return
	}
	GeneratorBankingChoice := GeneratorSequenceFamily = "MES" ? "Menu Entry Swapper" : "Standard (Bank Preset)"
	Gui, Banking:New, +OwnDialogs +HwndGeneratorBankingHWND +LabelGeneratorBanking +AlwaysOnTop +OwnerSequence
	LLARS_VisualPrepare("Banking")
	LLARS_VisualAccent("Banking", 576)
	Gui, Banking:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
	Gui, Banking:Add, Text, x18 y15 w540 h24, Add Banking Steps
	Gui, Banking:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, Banking:Add, Text, x18 y48 w535 h28, % "Banking type: " . Generator_BankingLabel(GeneratorSequenceFamily)
	Gui, Banking:Add, Edit, x18 y82 w540 h132 ReadOnly +Wrap vGeneratorBankingPreview
	Gui, Banking:Add, Button, x18 y234 w145 h32 gGeneratorBankingAdd, Add Bank Steps
	Gui, Banking:Add, Button, x174 y234 w169 h32 vGeneratorBankingConvertButton gGeneratorBankingConvert, Change Banking Method
	Gui, Banking:Add, Button, x355 y234 w110 h32 gGeneratorBankingCancel, Cancel
	Gui, Banking:Show, w576 h283, LLARS Add Banking Steps
	LLARS_VisualFinish("Banking")
    if !Generator_BankingWorkflowRange(existingMode, existingStart, existingCount)
        GuiControl, Banking:Disable, GeneratorBankingConvertButton
    Generator_UpdateBankingPreview()
}

Generator_UpdateBankingPreview()
{
	global GeneratorBankingChoice
	isMes := (GeneratorBankingChoice = "Menu Entry Swapper")
	text := isMes ? "Menu Entry Swapper: open bank, wait briefly, then continue. No Bank Preset hotkey or config required." : "Standard banking: open bank, wait, press your configured Bank Preset hotkey, then wait for the preset."
	text .= "`r`n`r`nAdds editable banking steps that use the banking type selected before building."
    text .= "`r`n`r`nChange Banking Method converts only complete, unmodified banking steps. To switch a brand-new script, use the choice at the top of the Builder."
	GuiControl, Banking:, GeneratorBankingPreview, %text%
}

; Isolate prospective edits so conversion failure never mutates the old config.
Generator_BankingCopySections(sections)
{
	copy := {}
	for key, source in sections
	{
		section := {}
		for name, val in source
		{
			if (name = "Values" && IsObject(val))
			{
				values := {}
				for field, content in val
					values[field] := content
				section[name] := values
			}
			else
				section[name] := val
		}
		copy[key] := section
	}
	return copy
}

Generator_BankingFillMissingConfig()
{
	global GeneratorConfigSections
	requirements := Generator_DiscoverConfigRequirements()
	for key, req in requirements
	{
		if (req.Conflict != "" || GeneratorConfigSections.HasKey(key))
			continue
		section := Generator_CreateRequirementConfigSection(req, "generated")
		if IsObject(section)
			GeneratorConfigSections[key] := section
	}
	Generator_ReconcileConfigRequirements(false)
}

Generator_ApplyBankingWorkflow(convert := false)
{
	global GeneratorBankingChoice, GeneratorBankingHWND, GeneratorSequence
	global GeneratorConfigSections, GeneratorConfigRequirements, GeneratorSequenceFamily
	mode := GeneratorBankingChoice = "Menu Entry Swapper" ? "MES" : "Normal"
	steps := Generator_BuildBankingSequence(mode, error)
	if !IsObject(steps)
	{
		MsgBox, 0x40010, LLARS Banking, %error%
		return
	}
	oldFamily := GeneratorSequenceFamily
	oldSequence := GeneratorSequence
	oldSections := GeneratorConfigSections
	oldRequirements := GeneratorConfigRequirements
	if (convert)
	{
		if !Generator_BankingWorkflowRange(currentMode, start, count) || !Generator_BankingIsUnmodified(currentMode, start, count)
		{
			MsgBox, 0x40030, LLARS Banking, Only a complete, unmodified Generator-created banking workflow can be converted. Edited steps must be handled manually.
			return
		}
		if (currentMode = mode)
		{
			MsgBox, 0x40040, LLARS Banking, This workflow already uses that banking method.
			return
		}
		MsgBox, 0x40024, LLARS Banking, % "Convert the " . currentMode . " banking steps to " . mode . "?`n`nUnused Generator-owned Bank Preset and Preset Wait configuration will be removed if converting to MES. Other actions are preserved."
		IfMsgBox, No
			return
		updated := []
		for index, node in GeneratorSequence
		{
			if (index = start)
				for _, step in steps
					updated.Push(step)
			if (index < start || index >= start + count)
				updated.Push(node)
		}
	}
	else
	{
		for _, node in GeneratorSequence
			if IsObject(node) && node.HasKey("BankingWorkflow")
			{
				MsgBox, 0x40030, LLARS Banking, A managed banking workflow already exists. Use Convert Workflow rather than adding another one.
				return
			}
		MsgBox, 0x40024, LLARS Banking, % "Append " . mode . " banking steps to this Sequence Builder project and select the corresponding output family?"
		IfMsgBox, No
			return
		updated := []
		for _, node in GeneratorSequence
			updated.Push(node)
		for _, step in steps
			updated.Push(step)
	}
	GeneratorSequence := updated
	GeneratorConfigSections := Generator_BankingCopySections(oldSections)
	Generator_SetSequenceFamily(mode)
	Generator_ReconcileConfigRequirements(false)
	Generator_BankingFillMissingConfig()
	if (convert && mode = "MES")
	{
		newRequirements := Generator_DiscoverConfigRequirements()
		for _, name in ["Bank Preset", "Preset Wait"]
		{
			key := Generator_NormalizeConfigName(name)
			if (!newRequirements.HasKey(key) && GeneratorConfigSections.HasKey(key) && !GeneratorConfigSections[key].ReadOnly)
				GeneratorConfigSections.Delete(key)
		}
		Generator_ReconcileConfigRequirements(false)
	}
	report := Generator_RunCreatorPreflight(false)
	if (report.Errors)
	{
		GeneratorSequence := oldSequence
		GeneratorConfigSections := oldSections
		GeneratorConfigRequirements := oldRequirements
		Generator_SetSequenceFamily(oldFamily)
		MsgBox, 0x40030, LLARS Banking, % "Cannot apply workflow; original work preserved.`n`n" . Generator_PreflightFormat(report, 8)
		return
	}
	Generator_RefreshSequence()
	Gui, Banking:Destroy
	GeneratorBankingHWND := 0
}

Generator_ValidateBankingFamily(ByRef report)
{
	global GeneratorSequenceFamily, GeneratorSequence, GeneratorConfigSections
	if (GeneratorSequenceFamily != "Normal" && GeneratorSequenceFamily != "MES")
	{
		Generator_PreflightAdd(report, "Error", "BANK_FAMILY", "Choose Normal or MES family.")
		return
	}
	preset := false, presetStatus := false, managedMode := ""
	for _, node in GeneratorSequence
	{
		if !IsObject(node)
			continue
		if node.HasKey("BankingWorkflow")
		{
			if (managedMode != "" && managedMode != node.BankingWorkflow)
				Generator_PreflightAdd(report, "Error", "BANK_MIXED", "Conflicting managed Normal/MES banking steps.")
			managedMode := node.BankingWorkflow
		}
		if (node.Kind = "api" || node.Kind = "value") && IsObject(node.Values)
		{
			entry := LLARS_CreatorAPIGet(node.Function)
			if IsObject(entry)
			{
				if (entry.Category = "Keyboard" && node.Values.HasKey("section") && Generator_NormalizeConfigName(node.Values.section) = "bank preset")
				{
					for _, dep in entry.ConfigDependencies
						if (dep = "hotkey")
							preset := true
				}
				if (entry.Category = "Status" && node.Values.HasKey("status") && InStr(node.Values.status, "Loading preset"))
					presetStatus := true
			}
		}
	}
	if (managedMode != "")
	{
		if (GeneratorSequenceFamily != managedMode)
			Generator_PreflightAdd(report, "Error", "BANK_FAMILY", "Managed banking mode " . managedMode . " does not match selected " . GeneratorSequenceFamily . " output family.")
		if !Generator_BankingWorkflowRange(foundMode, bankStart, bankCount)
			Generator_PreflightAdd(report, "Error", "BANK_STRUCTURE", "Banking steps were separated or removed. The bank workflow must stay together. Load the banking example again, or restore the missing step before creating.")
		if (managedMode = "Normal" && !preset)
			Generator_PreflightAdd(report, "Error", "BANK_NORMAL_PRESET", "Normal banking requires the configured Bank Preset hotkey.")
	}
	if (GeneratorSequenceFamily = "MES")
	{
		if (preset || presetStatus)
			Generator_PreflightAdd(report, "Error", "BANK_MES_PRESET", "MES banking must not call Bank Preset or show Loading preset.")
		key := Generator_NormalizeConfigName("Bank Preset")
		if GeneratorConfigSections.HasKey(key)
			Generator_PreflightAdd(report, "Error", "BANK_MES_CONFIG", "MES projects must not contain a Bank Preset configuration section, including retained orphans.")
	}
}

Generator_ShowStarterTemplates()
{
	global GeneratorStarterChoice, GeneratorStarterPreview
	global GeneratorStarterCatalog, GeneratorStarterLookup, GeneratorStarterHWND
	if (GeneratorStarterHWND && WinExist("ahk_id " . GeneratorStarterHWND))
	{
		WinActivate, % "ahk_id " . GeneratorStarterHWND
		return
	}
	GeneratorStarterCatalog := LLARS_CreatorStarterTemplates()
	GeneratorStarterLookup := {}
	names := ""
	for index, entry in GeneratorStarterCatalog
	{
		GeneratorStarterLookup[entry.DisplayName] := index
		names .= (names = "" ? "" : "|") . entry.DisplayName
	}
	Gui, Starter:New, +OwnDialogs +HwndGeneratorStarterHWND +LabelGeneratorStarter +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("Starter", 11)
    LLARS_VisualBanner("Starter", 720, 94)
    LLARS_VisualCard("Starter", 18, 105, 684, 433)
    Gui, Starter:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, Starter:Add, Text, x20 y20 w680 h35 Center BackgroundTrans, PICK A STARTING EXAMPLE
    Gui, Starter:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, Starter:Add, Text, x30 y59 w660 h25 Center BackgroundTrans, Every action can be changed or removed later.
    Gui, Starter:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Starter:Add, Text, x33 y120 w650 h25 BackgroundTrans, What do you want to automate?
    Gui, Starter:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, Starter:Add, DropDownList, x33 y151 w653 vGeneratorStarterChoice gGeneratorStarterChoiceChanged Choose1, %names%
    Gui, Starter:Add, Edit, x33 y195 w653 h290 vGeneratorStarterPreview ReadOnly +Wrap +VScroll
    Gui, Starter:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Starter:Add, Button, x33 y497 w311 h38 gGeneratorStarterLoad, Use This Example
    Gui, Starter:Add, Button, x357 y497 w329 h38 gGeneratorStarterCancel, Cancel
    Gui, Starter:Show, w720 h553, LLARS - Starting Examples
	LLARS_VisualFinish("Starter")
	Gui, Starter:Submit, NoHide
	Generator_UpdateStarterPreview()
}

Generator_StarterCurrent()
{
	global GeneratorStarterLookup, GeneratorStarterCatalog, GeneratorStarterChoice
	if !GeneratorStarterLookup.HasKey(GeneratorStarterChoice)
		return ""
	index := GeneratorStarterLookup[GeneratorStarterChoice]
	return GeneratorStarterCatalog[index]
}

Generator_UpdateStarterPreview()
{
	template := Generator_StarterCurrent()
	if !IsObject(template)
		return
	text := template.DisplayName . "`r`nDifficulty: " . template.Difficulty . " | Banking: " . Generator_BankingLabel(template.BankingMode)
	text .= "`r`n`r`nBest for: " . template.BestFor . "`r`n" . template.Purpose
	text .= "`r`n`r`nSetup values this example uses: " . template.ExpectedConfigTypes
	text .= "`r`n`r`nStarting actions:`r`n"
	for index, spec in template.Steps
	{
		if (spec.Kind = "flow")
			label := Generator_FlowTypeLabel(spec.FlowType)
		else
		{
			entry := LLARS_CreatorAPIGet(spec.Function)
			label := IsObject(entry) ? entry.DisplayName : "Unrecognized action"
			if (spec.Kind = "condition")
				label := "If " . label
		}
		text .= index . ". " . label . "`r`n"
	}
	text .= "`r`n" . template.Notes
	text .= "`r`n`r`nNext: edit these steps, fill in any required Setup Values, then check Check & Save before running."
	GuiControl, Starter:, GeneratorStarterPreview, %text%
}

; Resolve the source-of-truth parameter schema for each starter action.
; Never accept an unknown/unsafe API or unknown parameter from template data.
; A Wait's Config.ini section should identify both its step number and
; the action before it, instead of sharing vague [Action Delay] sections.
; Names are stable within the example and remain editable later.
Generator_StarterWaitName(index, sequence)
{
    previous := "Start"
    position := sequence.Length()
    while (position > 0)
    {
        node := sequence[position]
        if (node.Kind != "flow" && node.HasKey("Function"))
        {
            entry := LLARS_CreatorAPIGet(node.Function)
            if (IsObject(entry) && entry.PreviewKind != "status" && node.Function != "LLARS_Sleep")
            {
                previous := entry.DisplayName
                break
            }
        }
        position--
    }
    previous := RegExReplace(previous, "[^A-Za-z0-9 ]", "")
    previous := SubStr(Trim(previous), 1, 26)
    waitOrdinal := 1
    for _, prior in sequence
        if (Generator_IsConfiguredWait(prior))
            waitOrdinal++
    return "Wait " . Format("{:02}", waitOrdinal) . " - After " . previous
}

Generator_BuildStarterSequence(template, ByRef error)
{
	error := ""
	sequence := []
	for index, spec in template.Steps
	{
		if (spec.Kind = "flow")
		{
			if (spec.FlowType != "repeat_n" && spec.FlowType != "repeat_forever" && spec.FlowType != "else" && spec.FlowType != "end_block" && spec.FlowType != "break" && spec.FlowType != "continue")
			{
				error := "Unknown flow in starter item " . index
				return ""
			}
			sequence.Push({Kind:"flow", FlowType:spec.FlowType, Count:spec.Count})
			continue
		}
		entry := LLARS_CreatorAPIGet(spec.Function)
		if !IsObject(entry) || !entry.GeneratorSafe || entry.Classification = "Framework Internal"
		{
			error := "Starter references an unsupported Creator API at item " . index
			return ""
		}
		mode := Generator_ActionMode(entry)
		if ((spec.Kind = "condition" && mode != "condition") || (spec.Kind = "api" && mode != "statement"))
		{
			error := "Starter action result mode does not match the Creator catalog at item " . index
			return ""
		}
		values := {}
		for _, param in entry.Parameters
		{
			value := spec.Values.HasKey(param.Name) ? spec.Values[param.Name] : Generator_SuggestParamValue(param)
			if (spec.Function = "LLARS_Sleep" && param.Type = "config_timing_range")
				value := Generator_StarterWaitName(index, sequence)
			if ((param.Required && Trim(value) = "") || !Generator_ValidateParamValue(param, value, paramError))
			{
				error := "Invalid template parameter at item " . index . ": " . param.Name
				return ""
			}
			values[param.Name] := value
		}
		for key, _ in spec.Values
		{
			seen := false
			for _, param in entry.Parameters
				if (param.Name = key)
					seen := true
			if !seen
			{
				error := "Unknown starter parameter " . key . " at item " . index
				return ""
			}
		}
        node := {Kind:spec.Kind, Function:entry.Name, Values:values, Negate:false}
        ; Every input step gets a descriptive, editable progress message.
        ; Existing explicit Status steps are kept for familiar template behavior.
        if (entry.PreviewKind != "status" && spec.Kind != "flow")
        {
            node.ShowProgress := 1
            node.ProgressStatus := entry.Category = "Timing" ? "Waiting" : entry.DisplayName
            node.ProgressActivity := values.HasKey("section") ? values.section : (values.HasKey("keyName") ? values.keyName : "")
            ; Older starters already place some explicit Status steps. Do not
            ; immediately overwrite one with a second status on the next action.
            if (sequence.Length() > 0)
            {
                previous := sequence[sequence.Length()]
                if (previous.Kind = "api")
                {
                    previousEntry := LLARS_CreatorAPIGet(previous.Function)
                    if IsObject(previousEntry) && (previousEntry.PreviewKind = "status")
                        node.ShowProgress := 0
                }
            }
        }
        sequence.Push(node)
	}
	return sequence
}

Generator_LoadSelectedStarter()
{
	global GeneratorSequence, GeneratorConfigSections, GeneratorConfigRequirements
	global GeneratorStarterHWND, GeneratorConfigHWND, GeneratorSequenceFamily
	template := Generator_StarterCurrent()
	if !IsObject(template)
		return
	candidate := Generator_BuildStarterSequence(template, templateError)
	if !IsObject(candidate)
	{
		MsgBox, 0x40010, LLARS Creator Templates, % "Cannot load this template: " . templateError
		return
	}
	if (GeneratorSequence.Length() > 0 || Generator_ConfigHasSections())
	{
		MsgBox, 0x40024, LLARS Creator Templates, Replace the current Sequence Builder actions AND project-owned Config.ini sections with this starter template?`n`nChoose No to preserve your existing work.
		IfMsgBox, No
			return
	}
    if ((template.BankingMode = "Normal" || template.BankingMode = "MES") && template.BankingMode != GeneratorSequenceFamily)
    {
        label := Generator_BankingLabel(template.BankingMode)
        MsgBox, 0x40024, LLARS Banking Type, % "This example uses " . label . ".`n`nSwitch your banking type to match it? No keeps your current script unchanged."
        IfMsgBox, No
            return
    }
    oldSequence := GeneratorSequence
    oldSections := GeneratorConfigSections
    oldRequirements := GeneratorConfigRequirements
    oldFamily := GeneratorSequenceFamily
    GeneratorSequence := candidate
	if (template.BankingMode = "Normal" || template.BankingMode = "MES")
	{
		Generator_TagBankingPrefix(GeneratorSequence, template.BankingMode)
		Generator_SetSequenceFamily(template.BankingMode)
	}
	GeneratorConfigSections := {}
	GeneratorConfigRequirements := {}
	requirements := Generator_DiscoverConfigRequirements()
	for key, req in requirements
	{
		if (req.Conflict != "")
			continue
		section := Generator_CreateRequirementConfigSection(req, "starter")
		if IsObject(section)
			GeneratorConfigSections[key] := section
	}
	Generator_ReconcileConfigRequirements(false)
	result := Generator_RunCreatorPreflight(false)
	if (result.Errors > 0)
	{
		GeneratorSequence := oldSequence
		GeneratorConfigSections := oldSections
		GeneratorConfigRequirements := oldRequirements
		Generator_SetSequenceFamily(oldFamily)
		MsgBox, 0x40010, LLARS Creator Templates, % "This template failed Creator Preflight and was not loaded:`n`n" . Generator_PreflightFormat(result, 10)
		return
	}
	if (GeneratorConfigHWND && WinExist("ahk_id " . GeneratorConfigHWND))
		Generator_RefreshConfigManager()
	Generator_RefreshSequence()
	Generator_SelectBuilderPage(1)
	Gui, Starter:Destroy
	GeneratorStarterHWND := 0
    GuiControl, Sequence:, GeneratorWizardHint, % "Example loaded: " . template.DisplayName . ". Double-click a step to change it, or choose Check & Save."
}

Generator_DisplayActionCategory(category)
{
    ; Presentation only. Keep actual catalog category and saved Creator APIs stable.
    if (category = "Conditions")
        return "Pixel Checks"
    if (category = "Timing")
        return "Waits & Timers"
    return category
}

Generator_DisplayActionName(entry)
{
    if (entry.Name = "LLARS_Sleep")
        return "Wait - Named Delay"
    if (entry.Name = "LLARS_RandomSleep")
        return "Optional Random Break"
    return entry.DisplayName
}

Generator_RefreshActionLibrary(showAdvanced := false)
{
	global GeneratorActionCatalog, GeneratorActionLookup, GeneratorActionCategory, GeneratorActionChoice

	GeneratorActionCatalog := {}
	GeneratorActionLookup := {}
	categoryMap := {}
	actions := LLARS_CreatorAPIActions(showAdvanced)
	for _, entry in actions
	{
		GeneratorActionCatalog[entry.Name] := entry
        categoryMap[Generator_DisplayActionCategory(entry.Category)] := true
	}

	categoryList := ""
	for category, _ in categoryMap
		categoryList .= (categoryList = "" ? "" : "|") . category
	Sort, categoryList, D|

	previousCategory := GeneratorActionCategory
	GuiControl, Sequence:, GeneratorActionCategory, % "|" . categoryList
	if (previousCategory != "" && categoryMap.HasKey(previousCategory))
		GuiControl, Sequence:ChooseString, GeneratorActionCategory, %previousCategory%
	else if categoryMap.HasKey("Mouse")
        GuiControl, Sequence:ChooseString, GeneratorActionCategory, Mouse
	else
		GuiControl, Sequence:Choose, GeneratorActionCategory, 1
	Gui, Sequence:Submit, NoHide
	Generator_RefreshActionChoices(GeneratorActionCategory)
}

Generator_RefreshActionChoices(category)
{
	global GeneratorActionCatalog, GeneratorActionLookup, GeneratorActionChoice

	displayList := ""
    for name, entry in GeneratorActionCatalog
    {
        if (Generator_DisplayActionCategory(entry.Category) != category)
            continue
        displayName := Generator_DisplayActionName(entry)
        GeneratorActionLookup[category . "|" . displayName] := name
        displayList .= (displayList = "" ? "" : "|") . displayName
    }
	Sort, displayList, D|
	previousAction := GeneratorActionChoice
	GuiControl, Sequence:, GeneratorActionChoice, % "|" . displayList
	if (GeneratorActionLookup.HasKey(category . "|" . previousAction))
		GuiControl, Sequence:ChooseString, GeneratorActionChoice, %previousAction%
	else if (category = "Status" && GeneratorActionLookup.HasKey("Status|Set Status"))
		GuiControl, Sequence:ChooseString, GeneratorActionChoice, Set Status
	else
		GuiControl, Sequence:Choose, GeneratorActionChoice, 1
	Gui, Sequence:Submit, NoHide
	Generator_UpdateActionHelp(category, GeneratorActionChoice)
}

Generator_UpdateActionHelp(category, displayName)
{
    global GeneratorActionLookup, GeneratorActionCatalog
    key := category . "|" . displayName
    if !GeneratorActionLookup.HasKey(key)
    {
        GuiControl, Sequence:, GeneratorActionHelp, Choose a step to see its explanation.
        GuiControl, Sequence:, GeneratorActionOutcome, Nothing runs while you are choosing steps.
        return
    }
    entry := GeneratorActionCatalog[GeneratorActionLookup[key]]
    ; Display the SELECTED function's own authoritative description first.
    ; The old generic mouse/action category wording hid the useful explanation.
    help := Generator_BeginnerActionPurpose(entry)
    if (IsObject(entry.ConfigDependencies) && entry.ConfigDependencies.Length())
    {
        dependencies := ""
        for _, dependency in entry.ConfigDependencies
            dependencies .= (dependencies = "" ? "" : ", ") . dependency
        help .= "`r`nSetup values: " . dependencies . " (Edit Setup Values)"
    }
    GuiControl, Sequence:, GeneratorActionHelp, %help%
    GuiControl, Sequence:, GeneratorActionOutcome, % Generator_ActionOutcomeText(entry)
}

; The action catalog is the source of truth for EVERY basic and advanced
; option. Extra text below is limited to clarifying actual runtime semantics
; verified in the framework; it is not a second catalog of action signatures.
Generator_BeginnerActionPurpose(entry)
{
    purpose := Trim(entry.Purpose)
    if (entry.Name = "LLARS_RedClickRetry")
        return "The RED X is a small mark RuneScape briefly draws where you click in the game world. LLARS checks for that mark to tell whether the game visibly registered this click. Red Click Retry clicks your saved position; if no red X is seen, it reports false but does NOT stop the whole script. It does not automatically try again: add a condition or recovery step for that. A red X does NOT prove the right object was clicked or the action finished."
    if (entry.Name = "LLARS_RedClickRetryPoint")
        return "Click a position found while the script is running, then look for RuneScape's small RED X where the game-world click happened. That mark indicates the game visibly registered the click, not that the intended action succeeded. If the X is missing, report false without stopping the script; add your own recovery steps if you want another attempt."
    if (entry.Name = "LLARS_RedClick")
        return "Click a saved position in the RuneScape game world and look for the small RED X the game draws at the click point. LLARS uses that X to verify the game visibly registered the click (not to prove the right object or completed action). If the X is missing, strict Red Click stops the run. Choose Red Click Retry if you want to handle that failure yourself."
    if (entry.Name = "LLARS_Click")
        return "Move to and click a saved RuneScape location (or a random point in a saved rectangle), using LLARS's safe mouse-input path. Choose the location in Setup Values first. This sends a click when the script runs, but does not verify that the desired in-game action succeeded."
    if (entry.Name = "LLARS_PressKey")
        return "Press one keyboard key, such as Space, when this step runs. The key is sent through LLARS's safe game-input path. This does not wait for the game to react; add Wait or a separate check when needed."
    if (entry.Name = "LLARS_PressHotkey")
        return "Press a saved hotkey from Setup Values (for example, the key assigned to a bank preset). The step sends the configured key when it runs, but cannot guarantee that the game opened the intended menu or performed the action."
    if (entry.Name = "LLARS_PixelMatches")
        return "Read the color of one saved screen pixel and compare it with a saved target color. Returns true only when that color matches. Use it inside an If/Else block to decide which steps run; it does not automatically click or wait for a match."
    if (entry.Name = "LLARS_SetStatus")
        return "Show a short status/activity message in the LLARS interface, such as 'Banking' or 'Fishing'. This helps you see what the script is doing; it does not click, press keys or control the game."
    if (entry.Name = "LLARS_RedClickPoint")
        return "Click a position located while the script runs, and require RuneScape's small red game-world click X to appear there. That X shows a registered click, not a finished action. If the mark is not detected, the strict path stops the run."
    if (entry.Name = "LLARS_Sleep")
        return "WAIT - NAMED DELAY (normally every time this step is reached). Set a minimum and maximum duration for THIS wait in Edit Setup Values. While the run is active and this saved wait is enabled, LLARS pauses for a random time inside that range, then moves to the next step. This is a delay, NOT a check that a click or game action succeeded. If the saved value is missing or disabled, the API can return without waiting."
    if (entry.Name = "LLARS_RandomSleep")
        return "OPTIONAL RANDOM BREAK (may be skipped). Unlike a named Wait, this uses LLARS's shared Random Sleep setting, not a separate timer for this step. When that setting is enabled, LLARS rolls its configured chance; only a successful roll produces a random break from the shared range. A skipped roll means NO pause here. It does not confirm that the previous action worked. Use Wait - Named Delay for a predictable step-specific delay."
    if (entry.Name = "LLARS_TimerInterval")
        return "GET TIMER INTERVAL: calculate and return one random duration from a named timer setting. This step does NOT pause the script or schedule a callback. Use it only when another action needs the returned interval."
    if (entry.Name = "LLARS_TimerOnce")
        return "SCHEDULE ONCE: ask LLARS to run a named callback later, after one randomized timer interval. It does NOT pause the current steps. A callback is an advanced function; configure one before using this action."
    if (entry.Name = "LLARS_TimerRepeat")
        return "SCHEDULE REPEATEDLY: start a callback timer that chooses a new randomized delay after each callback. Your main steps do not pause here. This requires a valid callback and an explicit way to stop the timer."
    if (entry.Name = "LLARS_TimerStop")
        return "STOP A TIMER: cancel one previously started Creator timer using its handle. This does not wait or stop your entire script."
    if (entry.Name = "LLARS_TimerStopAll")
        return "STOP ALL CREATOR TIMERS: cancel timers created through the Creator API. This does not close LLARS or stop every script action."
    if (entry.Name = "LLARS_PixelColor")
        return "READ PIXEL COLOR: look at one saved game-screen point and return its current RGB color (or blank if unreadable). This only READS a color; it does not compare against a target, click, or automatically choose a branch."
    if (entry.Name = "LLARS_PixelMatches")
        return "DOES A PIXEL MATCH? Read one saved pixel and compare it with one saved RGB color. Returns true when they match, false otherwise. Use that result in an If/Else decision; checking a pixel does not click or wait."
    if (entry.Name = "LLARS_PixelMatchesAny")
        return "WHICH COLOR MATCHES? Read one saved pixel once and compare it against several saved color options. It returns the NAME of a matching color section, or blank if none match. It does not return a simple true/false or click anything."
    if (entry.Name = "LLARS_PixelChangedFrom")
        return "DID A PIXEL CHANGE? Compare one saved pixel with a baseline RGB color. Returns true when the color differs and also writes the current color into an output variable. This needs a baseline and a receiving variable; it does not wait for a future change."
    if (entry.Name = "LLARS_PixelMatchesWithinTolerance")
        return "PIXEL MATCH WITH TOLERANCE: compare one saved pixel to a target RGB color, allowing a specified difference in each red, green and blue channel. Returns true or false; it does not act on the result automatically."
    if (entry.Name = "LLARS_PixelChangedFromRuneScapePrintWindow")
        return "BACKGROUND PIXEL CHANGE CHECK: try reading a pixel from RuneScape's off-screen window capture and compare it with a baseline color. A usable capture is not proof that the frame is fresh; GPU rendering may return stale frames. This checks a color, not a completed game action."
    if (entry.Name = "LLARS_PixelMatchesWithinTolerancePrintWindow")
        return "BACKGROUND PIXEL TOLERANCE CHECK: try matching a saved RuneScape pixel and RGB color using PrintWindow capture and per-channel tolerance. Off-screen frames can be unavailable or stale while covered. This does not click or prove an in-game action completed."
    if (purpose != "")
        return purpose
    return "Select More Details to inspect this function's required values and behavior before adding it."
}

; This tells beginners whether a choice performs input, evaluates a condition,
; or simply reads/records data. The selection handler refreshes both panes.
Generator_ActionOutcomeText(entry)
{
    if (entry.Name = "LLARS_RedClickRetry" || entry.Name = "LLARS_RedClickRetryPoint")
        return "At runtime: attempt a verified click. Success = true; missing red X = false (run remains active). No input is sent while editing."
    if (entry.Name = "LLARS_RedClick" || entry.Name = "LLARS_RedClickPoint")
        return "At runtime: click and require a verified red X. A missing confirmation is a stop/failure, not a successful click."
    if (entry.PreviewKind = "status")
        return "Updates the displayed LLARS status. It does not click, move or press a key."
    if (entry.Name = "LLARS_Sleep")
        return "At runtime: wait here using this step's named min/max delay (when valid and enabled), THEN proceed. The preview does not wait."
    if (entry.Name = "LLARS_RandomSleep")
        return "At runtime: use the shared Random Sleep chance. The break may be skipped entirely; it does not use this step's own timer."
    if (entry.RuntimeTiming = "configured_section")
        return "At runtime: pause BEFORE the following step, using this wait's saved minimum/maximum. The preview does not wait."
    if (entry.Category = "Conditions")
    {
        if (entry.ReturnValue = "boolean")
            return "At runtime: compare/read this pixel and return true or false. Use If/Else to decide what happens next; no input is sent by this test."
        if (entry.Name = "LLARS_PixelMatchesAny")
            return "At runtime: return a matching saved color section name, or blank. This is NOT a true/false result and does not click."
        return "At runtime: return pixel/color information, not necessarily true/false. See More Details for its output fields. No input is sent by this check."
    }
    if (entry.PerformsInput)
        return "At runtime: send the specified mouse or keyboard input subject to LLARS safety/focus checks. No input is sent during editing."
    if (entry.Category = "Configuration")
        return "At runtime: read, update or check the named Config.ini setting as described on the left. This preview does not change it."
    if (entry.ReturnValue != "void")
        return "At runtime: calculate or return a result. If it is a yes/no result, it can be used in a condition. Nothing runs here."
    return "At runtime: perform the selected operation described on the left. Nothing executes in Creator Studio."
}

; Read-only Creator API browser: data, examples and parameter help come from
; LLARS_CreatorAPICatalog, never from a second Generator-specific API table.
Generator_ShowCreatorHelp(selectedFunction := "")
{
	global GeneratorCreatorHelpList, GeneratorCreatorHelpDetails
    global GeneratorCreatorHelpHWND, GeneratorCreatorHelpSearch, GeneratorCreatorHelpAdvanced, GeneratorActionEditorHWND
    global GeneratorCreatorHelpTechnical, GeneratorCreatorHelpSelection
    global GeneratorCreatorHelpListHwnd, GeneratorCreatorHelpDetailsHwnd, GeneratorCreatorHelpRich, GeneratorCreatorHelpPendingRow
    if (GeneratorCreatorHelpHWND && WinExist("ahk_id " . GeneratorCreatorHelpHWND))
    {
        GeneratorCreatorHelpSelection := selectedFunction
        Generator_RefreshCreatorHelp()
        WinActivate, % "ahk_id " . GeneratorCreatorHelpHWND
        return
    }
    GeneratorCreatorHelpSelection := selectedFunction
    GeneratorCreatorHelpSearch := ""
    GeneratorCreatorHelpAdvanced := 0
    GeneratorCreatorHelpTechnical := 0
    if (selectedFunction != "")
    {
        entry := LLARS_CreatorAPIGet(selectedFunction)
        if IsObject(entry) && entry.Classification != "Creator Public"
            GeneratorCreatorHelpAdvanced := 1
    }
    Gui, APIHelp:New, +OwnDialogs +HwndGeneratorCreatorHelpHWND +LabelGeneratorCreatorHelp +AlwaysOnTop
    ; The reference must stay above the dialog which opened it.
    if (GeneratorActionEditorHWND && WinExist("ahk_id " . GeneratorActionEditorHWND))
        Gui, APIHelp:+OwnerActionEdit
    else
        Gui, APIHelp:+OwnerSequence
    LLARS_VisualPrepare("APIHelp", 11)
    Gui, APIHelp:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualBanner("APIHelp", 1150, 91)
    LLARS_VisualCard("APIHelp", 16, 104, 1118, 638)
    Gui, APIHelp:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, APIHelp:Add, Text, x18 y18 w1114 h34 Center BackgroundTrans, ACTION REFERENCE
    Gui, APIHelp:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, APIHelp:Add, Text, x18 y57 w1114 h25 Center BackgroundTrans, Extra details for advanced Creator actions.
    Gui, APIHelp:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, APIHelp:Add, Text, x30 y130 w65 h25 BackgroundTrans, Search
    Gui, APIHelp:Add, Edit, x98 y124 w345 h31 vGeneratorCreatorHelpSearch gGeneratorCreatorHelpFilter
    Gui, APIHelp:Add, CheckBox, % "x460 y128 w240 h26 BackgroundTrans vGeneratorCreatorHelpAdvanced gGeneratorCreatorHelpFilter Checked" . GeneratorCreatorHelpAdvanced, Include advanced actions
    Gui, APIHelp:Add, CheckBox, x722 y128 w282 h26 BackgroundTrans vGeneratorCreatorHelpTechnical gGeneratorCreatorHelpFilter, Show technical signatures
    Gui, APIHelp:Add, ListView, x30 y176 w485 h545 +0x8 Grid -Multi vGeneratorCreatorHelpList hwndGeneratorCreatorHelpListHwnd gGeneratorCreatorHelpSelected, Function|Category|Access
    Gui, APIHelp:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    richModule := DllCall("GetModuleHandleW", "WStr", "Msftedit.dll", "Ptr")
    if (!richModule)
        richModule := DllCall("LoadLibraryW", "WStr", "Msftedit.dll", "Ptr")
    GeneratorCreatorHelpRich := !!richModule
    if (GeneratorCreatorHelpRich)
    {
        Gui, APIHelp:Add, Custom, ClassRICHEDIT50W x531 y176 w587 h545 +0x844 +VScroll -HScroll hwndGeneratorCreatorHelpDetailsHwnd vGeneratorCreatorHelpDetails
        ; EM_SETBKGNDCOLOR: keep the reference white, consistent with its card.
        DllCall("SendMessageW", "Ptr", GeneratorCreatorHelpDetailsHwnd, "UInt", 0x443, "Ptr", 0, "Ptr", LLARS_ThemeEnabled() ? LLARS_ThemeRef(LLARS_Theme().panel) : 0xFFFFFF)
    }
    else
        Gui, APIHelp:Add, Edit, % LLARS_ThemeOptions("x531 y176 w587 h545 ReadOnly +Wrap +VScroll -HScroll BackgroundFFFFFF hwndGeneratorCreatorHelpDetailsHwnd vGeneratorCreatorHelpDetails")
    Gui, APIHelp:Add, Text, x30 y751 w900 h45 +Wrap BackgroundTrans, Select a function once to read its explanation. Advanced actions may require manual AutoHotkey; the regular Builder supports safe no-code actions.
    Gui, APIHelp:Add, Button, x980 y755 w138 h39 gGeneratorCreatorHelpClose, Close
    Generator_RefreshCreatorHelp()
    Gui, APIHelp:Show, w1150 h810, LLARS - Action Reference
    LLARS_VisualFinish("APIHelp")
    SetTimer, GeneratorCreatorHelpSelectionPoll, 120
}

Generator_RefreshCreatorHelp()
{
    global GeneratorCreatorHelpSearch, GeneratorCreatorHelpAdvanced, GeneratorCreatorHelpSelection
    if !IsObject(LLARS_CreatorAPICatalog())
        return
    catalog := LLARS_CreatorAPICatalog(true)
    Gui, APIHelp:Default
    LV_Delete()
    search := Trim(GeneratorCreatorHelpSearch)
    selectedRow := 0
    for name, entry in catalog
    {
        if (entry.Classification = "Compatibility" || entry.Classification = "Deprecated")
            continue
        if (!GeneratorCreatorHelpAdvanced && entry.Classification != "Creator Public")
            continue
        haystack := entry.Name . " " . entry.DisplayName . " " . entry.Purpose . " " . entry.Category
        for _, param in entry.Parameters
            haystack .= " " . param.Name . " " . param.Type
        if (search != "" && !InStr(haystack, search, false))
            continue
        access := entry.GeneratorSafe ? "Generator action" : "AHK reference only"
        row := LV_Add("", name, entry.Category, access)
        if (name = GeneratorCreatorHelpSelection)
            selectedRow := row
    }
    LV_ModifyCol(1, 235)
    LV_ModifyCol(2, 116)
    LV_ModifyCol(3, 126)
    if (!selectedRow && LV_GetCount() > 0)
        selectedRow := 1
    if (selectedRow)
        LV_Modify(selectedRow, "Select Focus Vis")
    Generator_UpdateCreatorHelpSelection()
}

Generator_UpdateCreatorHelpSelection(clickedRow := 0)
{
    global GeneratorCreatorHelpSelection, GeneratorCreatorHelpTechnical, GeneratorCreatorHelpList
    Gui, APIHelp:Default
    Gui, APIHelp:ListView, GeneratorCreatorHelpList
    row := clickedRow > 0 && clickedRow <= LV_GetCount() ? clickedRow : LV_GetNext()
    if (!row)
        row := LV_GetNext(0, "F")
    if (!row)
    {
        GeneratorCreatorHelpSelection := ""
        Generator_ReferenceSetText("No matching Creator APIs.")
        return
    }
    LV_GetText(functionName, row, 1)
    GeneratorCreatorHelpSelection := functionName
    entry := LLARS_CreatorAPIGet(functionName)
    help := LLARS_CreatorHelpText(entry, GeneratorCreatorHelpTechnical)
    Generator_ReferenceSetText(help)
}

Generator_ReferenceSetText(help)
{
    global GeneratorCreatorHelpRich, GeneratorCreatorHelpDetailsHwnd
    if !GeneratorCreatorHelpDetailsHwnd
        return
    if (GeneratorCreatorHelpRich)
        DllCall("SetWindowTextW", "Ptr", GeneratorCreatorHelpDetailsHwnd, "WStr", help)
    else
        GuiControl, APIHelp:, GeneratorCreatorHelpDetails, %help%
    DllCall("SendMessageW", "Ptr", GeneratorCreatorHelpDetailsHwnd, "UInt", 0xB1, "Ptr", 0, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", GeneratorCreatorHelpDetailsHwnd, "UInt", 0x115, "Ptr", 6, "Ptr", 0)
}

; Settle ListView selection after the click notification, rather than reading
; the previously highlighted item while Windows is still changing focus.
Generator_ReferenceRefreshFromNativeSelection()
{
    global GeneratorCreatorHelpListHwnd, GeneratorCreatorHelpSelection
    if !GeneratorCreatorHelpListHwnd
        return
    ; LVM_GETNEXTITEM returns a signed 32-bit row (-1 when none).
    ; Do not use a pointer-sized return here on 64-bit AHK.
    selected := DllCall("SendMessageW", "Ptr", GeneratorCreatorHelpListHwnd, "UInt", 0x100C, "Ptr", -1, "Ptr", 2, "Int")
    if (selected < 0)
        selected := DllCall("SendMessageW", "Ptr", GeneratorCreatorHelpListHwnd, "UInt", 0x100C, "Ptr", -1, "Ptr", 1, "Int")
    if (selected >= 0)
    {
        Gui, APIHelp:Default
        Gui, APIHelp:ListView, GeneratorCreatorHelpList
        row := selected + 1
        LV_GetText(selectedName, row, 1)
        if (selectedName != "" && selectedName != GeneratorCreatorHelpSelection)
            Generator_UpdateCreatorHelpSelection(row)
    }
}

Generator_ActionMode(entry)
{
	if (entry.ReturnValue = "boolean" && !entry.PerformsInput && !entry.Blocks)
		return "condition"
	if (entry.Category = "Conditions" && entry.ReturnValue != "void")
		return "value"
	return "statement"
}

; Explain catalog-provided parameter names and types in everyday language.
; This is display-only: generated call signatures and saved values are unchanged.
Generator_BeginnerFieldLabel(param)
{
    if (param.Name = "status")
        return "Status (what is happening)"
    if (param.Name = "activity")
        return "Activity (task or target)"
    name := RegExReplace(param.Name, "([a-z])([A-Z])", "$1 $2")
    if (SubStr(param.Type, 1, 7) = "config_")
    {
        if (param.Type = "config_coordinate")
            name := "Saved location name"
        else if (param.Type = "config_hotkey")
            name := "Saved hotkey name"
        else if (param.Type = "config_color")
            name := "Saved color name"
        else if (param.Type = "config_color_list")
            name := "Saved color names"
        else if (param.Type = "config_timing_range")
            name := "Saved delay name"
    }
    return name
}

; Based on AutoHotkey v1 KeyList. LLARS_PressKey safely sends ONE key.
; Mouse-click buttons belong to the Mouse action; Ctrl+key combinations use Press Hotkey.
Generator_KeyCategories()
{
    return "Letters (A-Z)|Numbers (0-9)|Everyday keys|Navigation|Function keys (F1-F24)|Number pad|Modifiers and locks|Media and browser|Other supported keys"
}

Generator_KeysForCategory(category, original := "")
{
    if (category = "Letters (A-Z)")
        return "A|B|C|D|E|F|G|H|I|J|K|L|M|N|O|P|Q|R|S|T|U|V|W|X|Y|Z"
    if (category = "Numbers (0-9)")
        return "0|1|2|3|4|5|6|7|8|9"
    if (category = "Everyday keys")
        return "Space|Enter|Tab|Escape|Backspace|Delete|Insert|AppsKey|PrintScreen|Pause"
    if (category = "Navigation")
        return "Up|Down|Left|Right|Home|End|PgUp|PgDn"
    if (category = "Function keys (F1-F24)")
    {
        result := ""
        Loop, 24
            result .= (A_Index = 1 ? "" : "|") . "F" . A_Index
        return result
    }
    if (category = "Number pad")
        return "Numpad0|Numpad1|Numpad2|Numpad3|Numpad4|Numpad5|Numpad6|Numpad7|Numpad8|Numpad9|NumpadDot|NumpadDiv|NumpadMult|NumpadAdd|NumpadSub|NumpadEnter|NumpadIns|NumpadEnd|NumpadDown|NumpadPgDn|NumpadLeft|NumpadClear|NumpadRight|NumpadHome|NumpadUp|NumpadPgUp|NumpadDel"
    if (category = "Modifiers and locks")
        return "Shift|LShift|RShift|Ctrl|LCtrl|RCtrl|Alt|LAlt|RAlt|LWin|RWin|CapsLock|NumLock|ScrollLock"
    if (category = "Media and browser")
        return "Volume_Mute|Volume_Down|Volume_Up|Media_Next|Media_Prev|Media_Stop|Media_Play_Pause|Browser_Back|Browser_Forward|Browser_Refresh|Browser_Stop|Browser_Search|Browser_Favorites|Browser_Home|Launch_Mail|Launch_Media|Launch_App1|Launch_App2"
    ; Wheel keys are supported by LLARS_PressKey; direct clicks are deliberately not.
    result := "WheelUp|WheelDown|WheelLeft|WheelRight|CtrlBreak|Help|Sleep"
    if (original != "" && !InStr("|" . result . "|", "|" . original . "|"))
        result .= "|" . original
    return result
}

Generator_ActionKeyCategoryChanged()
{
    global GeneratorActionKeyCategory, GeneratorEditingKeyParamIndex, GeneratorEditingKeyOriginal
    if !GeneratorEditingKeyParamIndex
        return
    Gui, ActionEdit:Submit, NoHide
    keyField := "GeneratorActionParam" . GeneratorEditingKeyParamIndex
    choices := Generator_KeysForCategory(GeneratorActionKeyCategory, GeneratorEditingKeyOriginal)
    GuiControl, ActionEdit:, %keyField%, % "|" . choices
    GuiControl, ActionEdit:Choose, %keyField%, 1
}

; Accommodates unusual keys from AutoHotkey v1 KeyList without exposing syntax
; to everyone. AHK's own GetKeyVK/GetKeySC confirms recognized key names.
Generator_ActionCustomKey()
{
    global GeneratorEditingKeyParamIndex, GeneratorEditingKeyOriginal, GeneratorActionKeyCategory, GeneratorKeyPickerHWND
    Gui, ActionEdit:+OwnDialogs
    InputBox, chosen, Other keyboard key, Enter one key name from AutoHotkey v1 KeyList (for example vkBA or sc029). No Ctrl+key combinations here.,, 510, 185
    if ErrorLevel
        return
    chosen := Trim(chosen)
    if (chosen = "" || RegExMatch(chosen, "[{}^!+#]"))
    {
        MsgBox, 0x40030, LLARS Keyboard Step, Enter one valid key, not a combination or Send syntax. Use a saved Hotkey for combinations.
        return
    }
    if !(GetKeyVK(chosen) || GetKeySC(chosen))
    {
        MsgBox, 0x40030, LLARS Keyboard Step, Windows/AutoHotkey does not recognize that key name. Check the AutoHotkey v1 key list.
        return
    }
    GeneratorEditingKeyOriginal := chosen
    keyField := "GeneratorActionParam" . GeneratorEditingKeyParamIndex
    GuiControl, ActionEdit:, %keyField%, %chosen%
    if (GeneratorKeyPickerHWND && WinExist("ahk_id " . GeneratorKeyPickerHWND))
    {
        Gui, KeyPick:Destroy
        GeneratorKeyPickerHWND := 0
    }
}

; One searchable, scrollable collection of the supported AHK v1 key names.
; A plain-language description is shown alongside each AHK token. The user
; never needs to type raw Send syntax in the everyday keyboard workflow.
Generator_KeyHumanName(key)
{
    names := {Space:"Space bar", Enter:"Enter / Return", Escape:"Escape (Esc)", Backspace:"Backspace", Tab:"Tab", Up:"Up arrow", Down:"Down arrow", Left:"Left arrow", Right:"Right arrow", PgUp:"Page Up", PgDn:"Page Down", CapsLock:"Caps Lock", NumpadEnter:"Number pad Enter", PrintScreen:"Print Screen", AppsKey:"Menu key", Volume_Mute:"Mute volume", Volume_Up:"Volume up", Volume_Down:"Volume down", Media_Play_Pause:"Play / pause media", Media_Next:"Next media track", Media_Prev:"Previous media track", Browser_Back:"Browser back", Browser_Forward:"Browser forward", WheelUp:"Scroll wheel up", WheelDown:"Scroll wheel down", WheelLeft:"Scroll wheel left", WheelRight:"Scroll wheel right"}
    return names.HasKey(key) ? names[key] : key
}

Generator_KeyLibrary()
{
    global GeneratorEditingKeyOriginal
    entries := []
    groups := ["Everyday keys", "Letters (A-Z)", "Numbers (0-9)", "Navigation", "Function keys (F1-F24)", "Number pad", "Modifiers and locks", "Media and browser", "Other supported keys"]
    seen := {}
    for _, group in groups
    {
        for _, key in StrSplit(Generator_KeysForCategory(group), "|")
        {
            if (key = "" || seen.HasKey(key))
                continue
            seen[key] := true
            entries.Push({Name:Generator_KeyHumanName(key), Group:group, Key:key})
        }
    }
    if (GeneratorEditingKeyOriginal != "" && !seen.HasKey(GeneratorEditingKeyOriginal))
        entries.Push({Name:"Saved custom key", Group:"Other supported keys", Key:GeneratorEditingKeyOriginal})
    return entries
}

Generator_ShowKeyPicker()
{
    global GeneratorKeyPickerHWND, GeneratorKeyPickerSearch, GeneratorKeyPickerCategory, GeneratorKeyPickerList, GeneratorKeyPickerAdvancedButton, GeneratorKeyPickerDeliveryHint
    global GeneratorEditingKeyParamIndex, GeneratorSequenceAdvanced
    if !GeneratorEditingKeyParamIndex
        return
    if (GeneratorKeyPickerHWND && WinExist("ahk_id " . GeneratorKeyPickerHWND))
    {
        WinActivate, % "ahk_id " . GeneratorKeyPickerHWND
        return
    }
    GeneratorKeyPickerSearch := ""
    GeneratorKeyPickerCategory := "All keys"
    Gui, KeyPick:New, +OwnDialogs +HwndGeneratorKeyPickerHWND +LabelGeneratorKeyPicker +AlwaysOnTop +OwnerActionEdit
    LLARS_VisualPrepare("KeyPick", 11)
    LLARS_VisualBanner("KeyPick", 800, 91)
    LLARS_VisualCard("KeyPick", 17, 104, 766, 533)
    Gui, KeyPick:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, KeyPick:Add, Text, x20 y18 w760 h35 Center BackgroundTrans, CHOOSE A KEY
    Gui, KeyPick:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, KeyPick:Add, Text, x22 y58 w756 h25 Center BackgroundTrans, Select a key by name. No AutoHotkey code is needed.
    Gui, KeyPick:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, KeyPick:Add, Text, x30 y118 w740 h39 +Wrap BackgroundTrans, Type a name (Space, Enter, F5) or browse the categories. Double-click a key to select it.
    Gui, KeyPick:Add, Text, x30 y164 w74 h27 BackgroundTrans, Search
    Gui, KeyPick:Add, Edit, x112 y160 w339 h31 vGeneratorKeyPickerSearch gGeneratorKeyPickerFilterChanged
    Gui, KeyPick:Add, Text, x468 y164 w55 h27 BackgroundTrans, Show
    Gui, KeyPick:Add, DropDownList, x525 y160 w244 vGeneratorKeyPickerCategory gGeneratorKeyPickerFilterChanged Choose1, All keys|Everyday keys|Letters (A-Z)|Numbers (0-9)|Navigation|Function keys (F1-F24)|Number pad|Modifiers and locks|Media and browser|Other supported keys
    Gui, KeyPick:Add, ListView, x30 y201 w739 h303 vGeneratorKeyPickerList gGeneratorKeyPickerListEvent Grid -Multi, Key to press|Group|AHK v1 key name
    Gui, KeyPick:Add, Text, x30 y517 w738 h46 +Wrap vGeneratorKeyPickerDeliveryHint BackgroundTrans, Select a key to see how LLARS sends it. Use Press Hotkey for combinations; use Click for mouse input.
    Gui, KeyPick:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, KeyPick:Add, Button, x30 y578 w240 h42 gGeneratorKeyPickerUse Default, Use This Key
    Gui, KeyPick:Add, Button, x282 y578 w247 h42 vGeneratorKeyPickerAdvancedButton gGeneratorKeyPickerAdvanced, Unusual Key (Advanced)
    Gui, KeyPick:Add, Button, x570 y578 w199 h42 gGeneratorKeyPickerCancel, Cancel
    Gui, KeyPick:Show, w800 h640, LLARS - Choose Keyboard Key
    LLARS_VisualFinish("KeyPick")
    if !GeneratorSequenceAdvanced
        GuiControl, KeyPick:Hide, GeneratorKeyPickerAdvancedButton
    Generator_RefreshKeyPicker()
}

Generator_RefreshKeyPicker()
{
    global GeneratorKeyPickerSearch, GeneratorKeyPickerCategory, GeneratorEditingKeyOriginal
    GuiControlGet, query, KeyPick:, GeneratorKeyPickerSearch
    GuiControlGet, group, KeyPick:, GeneratorKeyPickerCategory
    if (group = "")
        group := "All keys"
    Gui, KeyPick:Default
    LV_Delete()
    for _, item in Generator_KeyLibrary()
    {
        if (group != "All keys" && item.Group != group)
            continue
        if (query != "" && !InStr(item.Name, query, false) && !InStr(item.Group, query, false) && !InStr(item.Key, query, false))
            continue
        LV_Add("", item.Name, item.Group, item.Key)
    }
    LV_ModifyCol(1, 232)
    LV_ModifyCol(2, 270)
    LV_ModifyCol(3, 220)
    if (LV_GetCount() > 0)
        LV_Modify(1, "Select Focus Vis")
    Generator_UpdateKeyDeliveryHint()
}

; This is a transport-readiness check, not a synthetic press into a game.
; Keys without a scan code cannot use the AHI keyboard route.
Generator_UpdateKeyDeliveryHint()
{
    Gui, KeyPick:Default
    row := LV_GetNext(0)
    if !row
    {
        GuiControl, KeyPick:, GeneratorKeyPickerDeliveryHint, Select a key above. A Press Key step is sent only while the RuneScape input safety gate passes.
        return
    }
    LV_GetText(key, row, 3)
    command := "LLARS_PressKey(" . Chr(34) . key . Chr(34) . ")"
    if key in WheelUp,WheelDown,WheelLeft,WheelRight
        hint := command . " sends a mouse wheel event through the configured input route."
    else if (GetKeySC(key))
        hint := command . " sends {" . key . "}. AHI scan code available; real game delivery depends on the selected keyboard/device."
    else
        hint := command . " is known to AHK but has no AHI scan code. It may require Standard input mode; verify on Windows."
    GuiControl, KeyPick:, GeneratorKeyPickerDeliveryHint, %hint%
}

Generator_UseKeyPickerSelection()
{
    global GeneratorEditingKeyParamIndex, GeneratorEditingKeyOriginal, GeneratorKeyPickerHWND
    Gui, KeyPick:Default
    row := LV_GetNext(0)
    if !row
    {
        MsgBox, 0x40030, LLARS Keyboard Step, Choose a key from the list first.
        return
    }
    LV_GetText(key, row, 3)
    if (key = "")
        return
    GeneratorEditingKeyOriginal := key
    field := "GeneratorActionParam" . GeneratorEditingKeyParamIndex
    GuiControl, ActionEdit:, %field%, %key%
    Gui, KeyPick:Destroy
    GeneratorKeyPickerHWND := 0
}

Generator_BeginnerFieldAdvice(param)
{
    if (param.Name = "status")
        return "Example: Banking or Waiting. This changes displayed text, not gameplay."
    if (param.Name = "activity")
        return "Example: Opening bank. Leave blank to show the script name."
    kind := param.Type
    if (kind = "config_coordinate")
        return "Type the name of a location in Setup Values, such as Bank. Create it there if missing."
    if (kind = "config_hotkey")
        return "Type the name of a saved key combination in Setup Values."
    if (kind = "config_color")
        return "Type the name of a color saved under Setup Values."
    if (kind = "config_color_list")
        return "Enter saved color names separated by commas. Create them in Setup Values."
    if (kind = "config_timing_range" || kind = "config_timer")
        return "Enter a saved delay name. A delay pauses RIGHT HERE, before the next action. Edit its minimum and maximum in seconds under Edit Setup Values; inspect Run Order before generating."
    if (kind = "config_section")
        return "Enter the name of a saved section from Setup Values."
    if (kind = "mouse_button")
        return "Choose Left, Right, or Middle from the menu. Left is the usual click."
    if (kind = "key_name")
        return "Click Choose a Key from the List. Search or browse A-Z, numbers, arrows, function keys, numpad and media keys. No key syntax required. Use a Hotkey action for combinations."
    if (kind = "boolean")
        return "Choose Yes or No. The Builder converts that choice automatically."
    if (kind = "scope")
        return "Use script for this script's values. Advanced: shared selects common LLARS values."
    if (kind = "integer")
        return "Enter a whole number such as 3 (no decimal point)."
    if (kind = "number" || kind = "number_or_blank")
        return "Enter a number, such as 5 or 0.5."
    if (kind = "string")
        return "Enter the words you want the script to use."
    return "Enter the value for this step. More Details explains advanced parameters."
}

Generator_ActionFieldGuide(entry)
{
    text := "WHAT THIS STEP DOES`r`n" . entry.Purpose . "`r`n`r`n"
    if (!entry.Parameters.Length())
        return text . "No inputs needed. Save Step to add this action. It will run at its position in your list."
    for _, param in entry.Parameters
    {
        text .= Generator_BeginnerFieldLabel(param) . (param.Required ? "  [REQUIRED]" : "  [OPTIONAL]") . "`r`n"
        text .= Generator_BeginnerFieldAdvice(param) . "`r`n`r`n"
    }
    text .= "NEXT`r`nSaved positions, colors, keys and delays live in Check & Save > Setup Values. If a value is missing, complete it there before creating the script."
    return text
}

Generator_OpenActionEditor(editIndex, functionName)
{
    global GeneratorActionNegate, GeneratorActionResultVariable
    global GeneratorActionParam1, GeneratorActionParam2, GeneratorActionParam3, GeneratorActionParam4
    global GeneratorActionParam5, GeneratorActionParam6, GeneratorActionParam7, GeneratorActionParam8
    global GeneratorActionEditorHWND, GeneratorEditingIndex, GeneratorEditingFunction, GeneratorEditingMode
    global GeneratorEditingParameterCount, GeneratorSequence, GeneratorActionEditorStatusPreview
    global GeneratorActionKeyCategory, GeneratorEditingKeyParamIndex, GeneratorEditingKeyOriginal
    global GeneratorStepShowProgress, GeneratorStepProgressStatus, GeneratorStepProgressActivity, GeneratorStepPreview
    global GeneratorActionEditorTabs, GeneratorActionEditorSaveButton

    entry := LLARS_CreatorAPIGet(functionName)
    if !IsObject(entry) || !entry.GeneratorSafe
    {
        MsgBox, 0x40010, LLARS Creator Studio, The selected action is not available to the no-code Builder.
        return
    }
    if (entry.Parameters.Length() > 8)
    {
        MsgBox, 0x40010, LLARS Creator Studio, This action has too many fields for the guided editor.
        return
    }
    GeneratorEditingIndex := editIndex
    GeneratorEditingFunction := functionName
    GeneratorEditingMode := Generator_ActionMode(entry)
    GeneratorEditingParameterCount := entry.Parameters.Length()
    oldNode := ""
    if (editIndex > 0 && IsObject(GeneratorSequence) && editIndex <= GeneratorSequence.Length())
        oldNode := GeneratorSequence[editIndex]

    Gui, ActionEdit:New, +OwnDialogs +HwndGeneratorActionEditorHWND +LabelGeneratorActionEditor +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("ActionEdit", 11)
    LLARS_VisualBanner("ActionEdit", 1000, 106)
    LLARS_VisualCard("ActionEdit", 17, 118, 965, 518)
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s18 Bold cFFFFFF"), Bahnschrift
    Gui, ActionEdit:Add, Text, x20 y14 w960 h35 Center BackgroundTrans, % entry.DisplayName
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, ActionEdit:Add, Text, x35 y54 w930 h46 +Wrap Center BackgroundTrans, % entry.Purpose

    hasMore := entry.Parameters.Length() > 4
    progressTab := hasMore ? 3 : 2
    tabLabels := hasMore ? "1. Step values|2. More values|3. Progress" : "1. Step values|2. Progress"
    if (entry.PreviewKind = "status")
        tabLabels := StrReplace(tabLabels, "Progress", "Preview")
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, ActionEdit:Add, Tab2, x30 y143 w618 h431 vGeneratorActionEditorTabs, %tabLabels%

    GeneratorEditingKeyParamIndex := 0
    GeneratorEditingKeyOriginal := ""
    Gui, ActionEdit:Tab, 1
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    if (entry.Parameters.Length() = 0)
        Gui, ActionEdit:Add, Text, x54 y212 w552 h65 +Wrap, No values are needed for this step. Use the Progress tab to decide whether to show a status message, then choose Save Step.
    row := 0
    for index, param in entry.Parameters
    {
        if (index = 5)
        {
            Gui, ActionEdit:Tab, 2
            row := 0
        }
        label := Generator_BeginnerFieldLabel(param)
        if param.Required
            label .= " *"
        initial := Generator_SuggestParamValue(param)
        if (!IsObject(oldNode) && entry.Name = "LLARS_PressHotkey" && param.Type = "config_hotkey")
            initial := Generator_SuggestUniqueHotkeyName()
        if IsObject(oldNode) && IsObject(oldNode.Values) && oldNode.Values.HasKey(param.Name)
            initial := oldNode.Values[param.Name]
        if (entry.PreviewKind = "status")
        {
            if (param.Name = "status")
                label := "Status (what is happening) *"
            else if (param.Name = "activity")
                label := "Activity (task or target)"
        }
        rowY := 205 + row * 75
        Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
        if (param.Type = "key_name")
        {
            GeneratorEditingKeyParamIndex := index
            GeneratorEditingKeyOriginal := initial
            label := "Key to press *"
        }
        Gui, ActionEdit:Add, Text, % "x52 y" . (rowY - 30) . " w558 h28 BackgroundTrans", %label%
        Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
        editOptions := "x52 y" . rowY . " w548 h33 vGeneratorActionParam" . index
        if (entry.PreviewKind = "status")
            editOptions .= " gGeneratorActionEditorPreviewChanged"
        if (param.Type = "boolean")
        {
            displayValue := (initial = "true" || initial = "1") ? "Yes" : "No"
            Gui, ActionEdit:Add, DropDownList, %editOptions%, Yes|No
            GuiControl, ActionEdit:ChooseString, % "GeneratorActionParam" . index, %displayValue%
        }
        else if (param.Type = "mouse_button")
        {
            Gui, ActionEdit:Add, DropDownList, %editOptions%, Left|Right|Middle
            GuiControl, ActionEdit:ChooseString, % "GeneratorActionParam" . index, %initial%
        }
        else if (param.Type = "key_name")
        {
            ; Keep the key chooser on the same row so four fields never overlap.
            keyOptions := StrReplace(editOptions, " w548 ", " w357 ")
            Gui, ActionEdit:Add, Edit, %keyOptions% ReadOnly, %initial%
            Gui, ActionEdit:Add, Button, % "x420 y" . rowY . " w180 h33 gGeneratorActionChooseKey", Choose a Key...
        }
        else
            Gui, ActionEdit:Add, Edit, %editOptions%, %initial%
        row++
    }
    extraTab := hasMore ? 2 : 1
    Gui, ActionEdit:Tab, %extraTab%
    extraY := 205 + (hasMore ? (entry.Parameters.Length()-4) : entry.Parameters.Length()) * 75
    if (GeneratorEditingMode = "condition")
    {
        negate := (IsObject(oldNode) && oldNode.HasKey("Negate") && oldNode.Negate) ? 1 : 0
        Gui, ActionEdit:Add, CheckBox, % "x52 y" . extraY . " w548 h32 vGeneratorActionNegate Checked" . negate, Run when the condition is NOT matched
    }
    else if (GeneratorEditingMode = "value")
    {
        resultVar := (IsObject(oldNode) && oldNode.HasKey("ResultVariable")) ? oldNode.ResultVariable : "result"
        Gui, ActionEdit:Add, Text, % "x52 y" . extraY . " w548 h26", Advanced result name *
        Gui, ActionEdit:Add, Edit, % "x52 y" . (extraY + 28) . " w548 h33 vGeneratorActionResultVariable", %resultVar%
    }

    Gui, ActionEdit:Tab, %progressTab%
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    if (entry.PreviewKind != "status")
    {
        defaultShow := entry.PerformsInput ? 1 : 0
        if IsObject(oldNode) && oldNode.HasKey("ShowProgress")
            defaultShow := oldNode.ShowProgress ? 1 : 0
        defaultStatus := entry.DisplayName
        defaultActivity := ""
        if IsObject(oldNode) && oldNode.HasKey("ProgressStatus")
            defaultStatus := oldNode.ProgressStatus
        if IsObject(oldNode) && oldNode.HasKey("ProgressActivity")
            defaultActivity := oldNode.ProgressActivity
        Gui, ActionEdit:Add, CheckBox, % "x53 y205 w547 h36 vGeneratorStepShowProgress gGeneratorActionEditorProgressChanged Checked" . defaultShow, Show a status message before this step
        Gui, ActionEdit:Add, Text, x53 y258 w540 h26 BackgroundTrans, What is happening?
        Gui, ActionEdit:Add, Edit, % "x53 y284 w547 h34 vGeneratorStepProgressStatus gGeneratorActionEditorProgressChanged", %defaultStatus%
        Gui, ActionEdit:Add, Text, x53 y331 w540 h26 BackgroundTrans, Task or target (optional)
        Gui, ActionEdit:Add, Edit, % "x53 y358 w547 h34 vGeneratorStepProgressActivity gGeneratorActionEditorProgressChanged", %defaultActivity%
        Gui, ActionEdit:Font, % LLARS_ThemeFont("s10 Bold c183352"), Segoe UI
        Gui, ActionEdit:Add, Text, x53 y408 w547 h24 BackgroundTrans, Preview (display only)
        Gui, ActionEdit:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ActionEdit:Add, Text, x53 y440 w545 h106 +Wrap vGeneratorStepPreview BackgroundTrans
    }
    else
    {
        Gui, ActionEdit:Add, Text, x53 y208 w545 h44 +Wrap, This action shows a status message. The preview updates as you edit values on the first tab.
        Gui, ActionEdit:Add, Text, x53 y278 w544 h220 +Wrap vGeneratorActionEditorStatusPreview BackgroundTrans
    }
    Gui, ActionEdit:Tab

    Gui, ActionEdit:Font, % LLARS_ThemeFont("s13 Bold c183352"), Segoe UI
    Gui, ActionEdit:Add, Text, x673 y143 w285 h32 BackgroundTrans, FIELD-BY-FIELD HELP
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    guide := Generator_ActionFieldGuide(entry)
    Gui, ActionEdit:Add, Edit, % "x673 y184 w288 h361 ReadOnly +Wrap +VScroll", %guide%
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
    Gui, ActionEdit:Add, Text, x674 y553 w285 h39 +Wrap BackgroundTrans, A * marks required information. No script runs while editing.
    Gui, ActionEdit:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, ActionEdit:Add, Button, x32 y590 w274 h40 vGeneratorActionEditorSaveButton gGeneratorActionEditorSave Default, Save Step
    Gui, ActionEdit:Add, Button, x318 y590 w273 h40 gGeneratorActionEditorCancel, Cancel
    Gui, ActionEdit:Add, Button, x603 y590 w357 h40 gGeneratorActionEditorHelp, More Details
    Gui, ActionEdit:Show, w1000 h653, LLARS Creator Studio - Edit Step
    LLARS_VisualFinish("ActionEdit")
    if (entry.PreviewKind = "status")
        Generator_UpdateStatusEditorPreview()
    else
        Generator_UpdateStepProgressPreview()
    ; Keep previews and read-only help from becoming selected when a step opens.
    GuiControl, ActionEdit:Focus, GeneratorActionEditorSaveButton
}

Generator_UpdateStepProgressPreview()
{
    global GeneratorEditingFunction
    entry := LLARS_CreatorAPIGet(GeneratorEditingFunction)
    if !IsObject(entry) || (entry.PreviewKind = "status")
        return
    GuiControlGet, enabled, ActionEdit:, GeneratorStepShowProgress
    GuiControlGet, statusText, ActionEdit:, GeneratorStepProgressStatus
    GuiControlGet, activityText, ActionEdit:, GeneratorStepProgressActivity
    if (!enabled)
        description := "No progress message before this step. The action will still run normally."
    else
    {
        description := "When this action runs, LLARS will first display:`r`nStatus: " . (Trim(statusText) = "" ? "(enter a message)" : Trim(statusText))
        description .= "`r`nActivity: " . (Trim(activityText) = "" ? "(script name)" : Trim(activityText))
    }
    GuiControl, ActionEdit:, GeneratorStepPreview, %description%
}

; Shows what the standard LLARS status controls would display. This is a
; non-executing visualization; editing here never updates the running GUI.
Generator_UpdateStatusEditorPreview()
{
	global GeneratorEditingFunction
	entry := LLARS_CreatorAPIGet(GeneratorEditingFunction)
	if !IsObject(entry) || (entry.PreviewKind != "status")
		return
	GuiControlGet, statusText, ActionEdit:, GeneratorActionParam1
	GuiControlGet, activityText, ActionEdit:, GeneratorActionParam2
	statusText := Trim(statusText)
	activityText := Trim(activityText)
	if (statusText = "")
		statusText := "(enter a status)"
	if (activityText = "")
		activityText := "(script name, if left blank)"
	lowerStatus := statusText
	StringLower, lowerStatus, lowerStatus
	color := (lowerStatus = "error") ? "red" : "blue"
	preview := "Activity (" . color . "): " . activityText . "`r`nStatus (" . color . "): " . statusText
	preview .= "`r`n`r`nThese are labels, not commands. Typing Banking here does not open a bank."
	GuiControl, ActionEdit:, GeneratorActionEditorStatusPreview, %preview%
}

Generator_SaveActionEditor()
{
	global GeneratorEditingIndex, GeneratorEditingFunction, GeneratorEditingMode, GeneratorEditingParameterCount
	global GeneratorActionNegate, GeneratorActionResultVariable, GeneratorSequence, GeneratorActionEditorHWND
    global GeneratorStepShowProgress, GeneratorStepProgressStatus, GeneratorStepProgressActivity

    Gui, ActionEdit:Submit, NoHide
	entry := LLARS_CreatorAPIGet(GeneratorEditingFunction)
	if !IsObject(entry)
		return

	values := {}
	for index, param in entry.Parameters
	{
        value := Generator_GetActionParamValue(index)
        value := Trim(value)
        if (param.Type = "boolean")
            value := (value = "Yes") ? "true" : "false"
        if (param.Required && value = "")
		{
			MsgBox, 0x40030, LLARS Action Editor, % param.Name . " is required."
			return
		}
		if !Generator_ValidateParamValue(param, value, paramError)
		{
			MsgBox, 0x40030, LLARS Action Editor, %paramError%
			return
		}
		values[param.Name] := value
	}

	if (GeneratorEditingMode = "condition")
		node := {Kind:"condition", Function:GeneratorEditingFunction, Values:values, Negate:(GeneratorActionNegate ? true : false)}
	else if (GeneratorEditingMode = "value")
	{
		resultVariable := Trim(GeneratorActionResultVariable)
		if !RegExMatch(resultVariable, "^[A-Za-z_][A-Za-z0-9_]*$")
		{
			MsgBox, 0x40030, LLARS Action Editor, Result variable must be a valid AutoHotkey variable name.
			return
		}
		node := {Kind:"value", Function:GeneratorEditingFunction, Values:values, ResultVariable:resultVariable}
	}
	else
		node := {Kind:"api", Function:GeneratorEditingFunction, Values:values}

    if (entry.PreviewKind != "status")
    {
        ; Status is per-action metadata, not a new LLARS runtime action format.
        node.ShowProgress := GeneratorStepShowProgress ? 1 : 0
        node.ProgressStatus := Trim(GeneratorStepProgressStatus)
        node.ProgressActivity := Trim(GeneratorStepProgressActivity)
        if (node.ShowProgress && node.ProgressStatus = "")
        {
            MsgBox, 0x40030, LLARS Action Editor, Please enter the message to show before this step, or uncheck Show a status message.
            return
        }
    }

    if (GeneratorEditingIndex > 0 && GeneratorEditingIndex <= GeneratorSequence.Length())
    {
        ; Editing a bank coordinate, timing or progress label must not sever
        ; the existing managed workflow. Converting remains guarded separately
        ; by Generator_BankingIsUnmodified against the canonical starter.
        previous := GeneratorSequence[GeneratorEditingIndex]
        if (IsObject(previous) && previous.HasKey("BankingWorkflow"))
        {
            node.BankingWorkflow := previous.BankingWorkflow
            node.BankingStep := previous.BankingStep
        }
        GeneratorSequence[GeneratorEditingIndex] := node
    }
    else
        GeneratorSequence.Push(node)

	Gui, ActionEdit:Destroy
	GeneratorActionEditorHWND := 0
	Generator_ReconcileConfigRequirements(true)
	Generator_RefreshSequence(GeneratorEditingIndex > 0 ? GeneratorEditingIndex : GeneratorSequence.Length())
}

Generator_GetActionParamValue(index)
{
	global GeneratorActionParam1, GeneratorActionParam2, GeneratorActionParam3, GeneratorActionParam4
	global GeneratorActionParam5, GeneratorActionParam6, GeneratorActionParam7, GeneratorActionParam8
	if (index = 1)
		return GeneratorActionParam1
	if (index = 2)
		return GeneratorActionParam2
	if (index = 3)
		return GeneratorActionParam3
	if (index = 4)
		return GeneratorActionParam4
	if (index = 5)
		return GeneratorActionParam5
	if (index = 6)
		return GeneratorActionParam6
	if (index = 7)
		return GeneratorActionParam7
	if (index = 8)
		return GeneratorActionParam8
	return ""
}

; Every new Wait starts with its own setup section so editing one delay does
; not accidentally change the duration of unrelated steps. Existing projects
; and curated starter names are not renamed.
Generator_SuggestUniqueTimingName()
{
    global GeneratorSequence, GeneratorConfigSections
    waitOrdinal := 1
    lastAction := "Start"
    if IsObject(GeneratorSequence)
    {
        for _, node in GeneratorSequence
        {
            if Generator_IsConfiguredWait(node)
                waitOrdinal++
        }
        position := GeneratorSequence.Length()
        while (position > 0)
        {
            prior := GeneratorSequence[position]
            if (prior.Kind != "flow" && prior.HasKey("Function"))
            {
                entry := LLARS_CreatorAPIGet(prior.Function)
                if (IsObject(entry) && entry.PreviewKind != "status" && !Generator_IsConfiguredWait(prior))
                {
                    lastAction := SubStr(Trim(RegExReplace(entry.DisplayName, "[^A-Za-z0-9 ]", "")), 1, 26)
                    break
                }
            }
            position--
        }
    }
    ; Count waits, NOT all script steps. Never reuse a section in the
    ; current project; older manually named waits are never overwritten.
    Loop, 1000
    {
        candidate := "Wait " . Format("{:02}", waitOrdinal + A_Index - 1) . " - After " . lastAction
        key := Generator_NormalizeConfigName(candidate)
        if (IsObject(GeneratorConfigSections) && GeneratorConfigSections.HasKey(key))
            continue
        used := false
        if IsObject(GeneratorSequence)
        {
            for _, node in GeneratorSequence
            {
                if (!IsObject(node) || !node.HasKey("Values") || !IsObject(node.Values) || !node.Values.HasKey("section"))
                    continue
                if (Generator_NormalizeConfigName(node.Values.section) = key)
                {
                    used := true
                    break
                }
            }
        }
        if !used
            return candidate
    }
    return "Wait Before Next Action (rename me)"
}

; New manual hotkey steps must not share the same generic [Example]
; Config.ini section. Preserve named bank presets and existing saved projects.
Generator_SuggestUniqueHotkeyName()
{
    global GeneratorSequence, GeneratorConfigSections
    nextOrdinal := 1
    if IsObject(GeneratorSequence)
    {
        for _, item in GeneratorSequence
            if (IsObject(item) && item.HasKey("Function") && item.Function = "LLARS_PressHotkey")
                nextOrdinal++
    }
    Loop, 1000
    {
        candidate := "Hotkey " . Format("{:02}", nextOrdinal + A_Index - 1)
        key := Generator_NormalizeConfigName(candidate)
        if (IsObject(GeneratorConfigSections) && GeneratorConfigSections.HasKey(key))
            continue
        used := false
        if IsObject(GeneratorSequence)
        {
            for _, item in GeneratorSequence
            {
                if (!IsObject(item) || !item.HasKey("Values") || !IsObject(item.Values))
                    continue
                if (item.Values.HasKey("section") && Generator_NormalizeConfigName(item.Values.section) = key)
                {
                    used := true
                    break
                }
            }
        }
        if !used
            return candidate
    }
    return "New Hotkey (rename me)"
}

Generator_SuggestParamValue(param)
{
	if (param.Default != "")
		return Generator_DefaultExpressionToValue(param.Default)
	if (param.Type = "config_coordinate")
		return "Target"
	if (param.Type = "config_hotkey")
		return "Example"
    if (param.Type = "config_timing_range")
        return Generator_SuggestUniqueTimingName()
	if (param.Type = "config_color")
		return "Target Color"
	if (param.Type = "config_color_list")
		return "Target Color"
	if (param.Type = "key_name")
		return "Space"
	return ""
}

Generator_DefaultExpressionToValue(expression)
{
	expression := Trim(expression)
	quote := Chr(34)
	if (StrLen(expression) >= 2 && SubStr(expression, 1, 1) = quote && SubStr(expression, 0) = quote)
	{
		value := SubStr(expression, 2, StrLen(expression) - 2)
		return StrReplace(value, quote . quote, quote)
	}
	return expression
}

Generator_ValidateParamValue(param, value, ByRef error)
{
	error := ""
	type := param.Type
	if (value = "" && !param.Required)
		return true
	if (type = "boolean")
	{
		lower := value
		StringLower, lower, lower
		if lower not in true,false
		{
			error := param.Name . " must be true or false."
			return false
		}
	}
    else if (type = "key_name")
    {
        if (RegExMatch(value, "[{}^!+#]"))
        {
            error := "Choose a single key, not a key combination or AHK Send expression. Use Press Hotkey for combinations."
            return false
        }
        if value in LButton,RButton,MButton,XButton1,XButton2
        {
            error := "Use the Mouse action for clicks, so LLARS can keep its click safety checks."
            return false
        }
        if (value = "" || InStr(value, "`n") || InStr(value, "`r"))
        {
            error := "Choose a valid key from the AutoHotkey v1 key list."
            return false
        }
        if value not in WheelUp,WheelDown,WheelLeft,WheelRight
        {
            if !(GetKeyVK(value) || GetKeySC(value))
            {
                error := "AutoHotkey does not recognize this single key. Choose one from the key picker."
                return false
            }
        }
    }
    else if (type = "mouse_button")
	{
		lower := value
		StringLower, lower, lower
		if lower not in left,right,middle
		{
			error := param.Name . " must be left, right, or middle."
			return false
		}
	}
	else if (type = "scope")
	{
		lower := value
		StringLower, lower, lower
		if lower not in script,shared,llars,root
		{
			error := param.Name . " must be script or a shared LLARS scope."
			return false
		}
	}
	else if (type = "integer")
	{
		if !RegExMatch(value, "^-?\d+$")
		{
			error := param.Name . " must be a whole number."
			return false
		}
	}
	else if (type = "number" || type = "number_or_blank")
	{
		if (value != "" && !RegExMatch(value, "^-?(?:\d+(?:\.\d+)?|\.\d+)$"))
		{
			error := param.Name . " must be numeric."
			return false
		}
	}
	else if (type = "config_color_list" || type = "string_list")
	{
		if (Trim(StrReplace(value, "|", ","), " ,") = "")
		{
			error := param.Name . " must contain at least one item."
			return false
		}
	}
	return true
}

Generator_OpenFlowEditor(editIndex)
{
	global GeneratorFlowCountLabel, GeneratorFlowExplanation
	global GeneratorFlowEditorHWND, GeneratorEditingFlowIndex, GeneratorSequence
	global GeneratorFlowType, GeneratorFlowCount

	GeneratorEditingFlowIndex := editIndex
	flowType := "Repeat N Times"
	flowCount := "3"
	if (editIndex > 0 && editIndex <= GeneratorSequence.Length())
	{
		node := GeneratorSequence[editIndex]
		flowType := Generator_FlowTypeLabel(node.FlowType)
		flowCount := node.HasKey("Count") ? node.Count : "3"
	}

	Gui, FlowEdit:New, +OwnDialogs +HwndGeneratorFlowEditorHWND +LabelGeneratorFlowEditor +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("FlowEdit", 11)
    LLARS_VisualBanner("FlowEdit", 490, 91)
    LLARS_VisualCard("FlowEdit", 17, 105, 456, 239)
    Gui, FlowEdit:Font, % LLARS_ThemeFont("s16 Bold cFFFFFF"), Bahnschrift
    Gui, FlowEdit:Add, Text, x16 y19 w458 h33 Center BackgroundTrans, REPEAT OR DECIDE
    Gui, FlowEdit:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, FlowEdit:Add, Text, x22 y57 w446 h24 Center BackgroundTrans, Choose how your script repeats or branches.
    Gui, FlowEdit:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, FlowEdit:Add, Text, x32 y129 w124 h25 BackgroundTrans, Rule
    Gui, FlowEdit:Add, DropDownList, x168 y123 w284 vGeneratorFlowType gGeneratorFlowTypeChanged, Repeat N Times|Repeat Forever|Else|End Block|Break|Continue
    Gui, FlowEdit:Add, Text, x32 y178 w124 h26 vGeneratorFlowCountLabel BackgroundTrans, Number of times
    Gui, FlowEdit:Add, Edit, x168 y174 w284 h31 vGeneratorFlowCount, %flowCount%
    Gui, FlowEdit:Add, Text, x32 y218 w420 h77 +Wrap vGeneratorFlowExplanation BackgroundTrans, Choose a rule to see where it belongs in your list of steps.
    Gui, FlowEdit:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, FlowEdit:Add, Button, x32 y298 w205 h38 gGeneratorFlowEditorSave, Save Rule
    Gui, FlowEdit:Add, Button, x248 y298 w204 h38 gGeneratorFlowEditorCancel, Cancel
    GuiControl, FlowEdit:ChooseString, GeneratorFlowType, %flowType%
    Generator_UpdateFlowCountVisibility(flowType)
    Gui, FlowEdit:Show, w490 h358, LLARS - Repeat or Decide
	LLARS_VisualFinish("FlowEdit")
}

Generator_UpdateFlowCountVisibility(flowType)
{
	if (flowType = "Repeat N Times")
	{
		GuiControl, FlowEdit:Show, GeneratorFlowCountLabel
		GuiControl, FlowEdit:Show, GeneratorFlowCount
	}
	else
	{
		GuiControl, FlowEdit:Hide, GeneratorFlowCountLabel
		GuiControl, FlowEdit:Hide, GeneratorFlowCount
	}
	hint := Generator_FlowPlainLanguage(flowType)
	GuiControl, FlowEdit:, GeneratorFlowExplanation, %hint%
}

Generator_FlowPlainLanguage(flowType)
{
	if (flowType = "Repeat N Times")
		return "Repeats the following steps exactly N times. Add End Block after the last repeated step."
	if (flowType = "Repeat Forever")
		return "Repeats following steps until the run stops. Include a delay and finish with End Block."
	if (flowType = "Else")
		return "Runs alternative steps when the preceding If condition is false. Place after an If branch."
	if (flowType = "End Block")
		return "Finishes a Repeat or If section. Each opened section needs one End Block."
	if (flowType = "Break")
		return "Exits the current Repeat loop immediately; only use inside a loop."
	if (flowType = "Continue")
		return "Skips the remaining steps in this Repeat iteration; only use inside a loop."
	return "Choose a flow step to see what it does."
}

Generator_SaveFlowEditor()
{
	global GeneratorFlowType, GeneratorFlowCount, GeneratorEditingFlowIndex, GeneratorSequence, GeneratorFlowEditorHWND
	Gui, FlowEdit:Submit, NoHide
	flowKey := Generator_FlowTypeKey(GeneratorFlowType)
	if (flowKey = "")
		return
	if (flowKey = "repeat_n")
	{
		count := Trim(GeneratorFlowCount)
		if !RegExMatch(count, "^\d+$") || count < 1
		{
			MsgBox, 0x40030, LLARS Flow Control, Repeat count must be a whole number greater than zero.
			return
		}
		node := {Kind:"flow", FlowType:flowKey, Count:count}
	}
	else
		node := {Kind:"flow", FlowType:flowKey}

	if (GeneratorEditingFlowIndex > 0 && GeneratorEditingFlowIndex <= GeneratorSequence.Length())
		GeneratorSequence[GeneratorEditingFlowIndex] := node
	else
		GeneratorSequence.Push(node)

	Gui, FlowEdit:Destroy
	GeneratorFlowEditorHWND := 0
	Generator_RefreshSequence(GeneratorEditingFlowIndex > 0 ? GeneratorEditingFlowIndex : GeneratorSequence.Length())
}

Generator_FlowTypeKey(label)
{
	if (label = "Repeat N Times")
		return "repeat_n"
	if (label = "Repeat Forever")
		return "repeat_forever"
	if (label = "Else")
		return "else"
	if (label = "End Block")
		return "end_block"
	if (label = "Break")
		return "break"
	if (label = "Continue")
		return "continue"
	return ""
}

Generator_FlowTypeLabel(key)
{
	if (key = "repeat_n")
		return "Repeat N Times"
	if (key = "repeat_forever")
		return "Repeat Forever"
	if (key = "else")
		return "Else"
	if (key = "end_block")
		return "End Block"
	if (key = "break")
		return "Break"
	if (key = "continue")
		return "Continue"
	return key
}

Generator_OpenCustomEditor(editIndex)
{
	global GeneratorCustomEditorHWND, GeneratorEditingCustomIndex, GeneratorSequence, GeneratorCustomCode
	GeneratorEditingCustomIndex := editIndex
	code := ""
	if (editIndex > 0 && editIndex <= GeneratorSequence.Length())
		code := GeneratorSequence[editIndex].Code

	Gui, CustomEdit:New, +OwnDialogs +HwndGeneratorCustomEditorHWND +LabelGeneratorCustomEditor +AlwaysOnTop +OwnerSequence
	LLARS_VisualPrepare("CustomEdit")
	LLARS_VisualAccent("CustomEdit", 600)
	Gui, CustomEdit:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
	Gui, CustomEdit:Add, Text, x15 y12 w570 h28 Center, Custom AHK Block
	Gui, CustomEdit:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
	Gui, CustomEdit:Add, Text, x20 y48 w560 h42, Advanced escape hatch: this code is inserted verbatim. LLARS cannot fully validate arbitrary AutoHotkey, so review the generated preview before creating the script.
	Gui, CustomEdit:Add, Edit, x20 y96 w560 h280 vGeneratorCustomCode WantTab -Wrap, %code%
	Gui, CustomEdit:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
	Gui, CustomEdit:Add, Button, x172 y392 w110 h32 gGeneratorCustomEditorSave, Save
	Gui, CustomEdit:Add, Button, x312 y392 w110 h32 gGeneratorCustomEditorCancel, Cancel
	Gui, CustomEdit:Show, w600 h442, LLARS Custom AHK
	LLARS_VisualFinish("CustomEdit")
}

Generator_SaveCustomEditor()
{
	global GeneratorCustomCode, GeneratorEditingCustomIndex, GeneratorSequence, GeneratorCustomEditorHWND
	Gui, CustomEdit:Submit, NoHide
	code := Trim(GeneratorCustomCode, " `t`r`n")
	if (code = "")
	{
		MsgBox, 0x40030, LLARS Custom AHK, Enter AutoHotkey code or cancel this block.
		return
	}
	node := {Kind:"custom", Code:code}
	if (GeneratorEditingCustomIndex > 0 && GeneratorEditingCustomIndex <= GeneratorSequence.Length())
		GeneratorSequence[GeneratorEditingCustomIndex] := node
	else
		GeneratorSequence.Push(node)
	Gui, CustomEdit:Destroy
	GeneratorCustomEditorHWND := 0
	Generator_RefreshSequence(GeneratorEditingCustomIndex > 0 ? GeneratorEditingCustomIndex : GeneratorSequence.Length())
}

Generator_EditSelectedSequence()
{
	global GeneratorSequence
	Gui, Sequence:Default
	index := LV_GetNext()
	if !index
	{
		MsgBox, 0x40030, LLARS Sequence Builder, Select a sequence item first.
		return
	}
	node := GeneratorSequence[index]
	if (node.Kind = "api" || node.Kind = "condition" || node.Kind = "value")
		Generator_OpenActionEditor(index, node.Function)
	else if (node.Kind = "flow")
		Generator_OpenFlowEditor(index)
	else if (node.Kind = "custom")
		Generator_OpenCustomEditor(index)
}

Generator_DeleteSelectedSequence()
{
	global GeneratorSequence
	Gui, Sequence:Default
	index := LV_GetNext()
	if !index
	{
		MsgBox, 0x40030, LLARS Sequence Builder, Select a sequence item first.
		return
	}
    if (IsObject(GeneratorSequence[index]) && GeneratorSequence[index].HasKey("BankingWorkflow"))
    {
        MsgBox, 0x40030, LLARS Banking Steps, This is part of a linked banking workflow. Edit its values instead of removing one banking step. To change the banking method, use Add Banking Steps then Change Banking Method.
        return
    }
    GeneratorSequence.RemoveAt(index)
    Generator_ReconcileConfigRequirements(true)
	newIndex := index
	if (newIndex > GeneratorSequence.Length())
		newIndex := GeneratorSequence.Length()
	Generator_RefreshSequence(newIndex)
}

Generator_DuplicateSelectedSequence()
{
	global GeneratorSequence, GeneratorConfigSections
	Gui, Sequence:Default
	index := LV_GetNext()
	if !index
	{
		MsgBox, 0x40030, LLARS Sequence Builder, Select a sequence item first.
		return
	}
    if (IsObject(GeneratorSequence[index]) && GeneratorSequence[index].HasKey("BankingWorkflow"))
    {
        MsgBox, 0x40030, LLARS Banking Steps, Banking steps work together. Duplicate other actions outside the linked banking workflow instead.
        return
    }
    copy := Generator_CloneSequenceNode(GeneratorSequence[index])
    if (copy.HasKey("Function") && copy.Function = "LLARS_PressHotkey"
        && copy.HasKey("Values") && IsObject(copy.Values) && copy.Values.HasKey("section"))
    {
        ; A duplicated manual hotkey must be independently configurable.
        ; Preserve the old source section and banking special-case guards.
        originalKey := Generator_NormalizeConfigName(copy.Values.section)
        newName := Generator_SuggestUniqueHotkeyName()
        newKey := Generator_NormalizeConfigName(newName)
        copy.Values.section := newName
        if (GeneratorConfigSections.HasKey(originalKey) && !GeneratorConfigSections[originalKey].ReadOnly)
        {
            clonedConfig := Generator_CloneSequenceNode(GeneratorConfigSections[originalKey])
            clonedConfig.Name := newName
            clonedConfig.ReadOnly := false
            clonedConfig.Source := "generated"
            clonedConfig.RawText := ""
        }
        else
            clonedConfig := Generator_CreateDefaultConfigSection(newName, "hotkey")
        if IsObject(clonedConfig)
            GeneratorConfigSections[newKey] := clonedConfig
    }
    GeneratorSequence.InsertAt(index + 1, copy)
    if (copy.HasKey("Function") && copy.Function = "LLARS_PressHotkey")
        Generator_ReconcileConfigRequirements(false)
	Generator_RefreshSequence(index + 1)
}

Generator_CloneSequenceNode(node)
{
	copy := {}
	for key, value in node
	{
		if IsObject(value)
		{
			child := {}
			for childKey, childValue in value
				child[childKey] := childValue
			copy[key] := child
		}
		else
			copy[key] := value
	}
	return copy
}

Generator_MoveSelectedSequence(delta)
{
	global GeneratorSequence
	Gui, Sequence:Default
	index := LV_GetNext()
	if !index
	{
		MsgBox, 0x40030, LLARS Sequence Builder, Select a sequence item first.
		return
	}
    target := index + delta
    if (target < 1 || target > GeneratorSequence.Length())
        return
    if ((IsObject(GeneratorSequence[index]) && GeneratorSequence[index].HasKey("BankingWorkflow"))
        || (IsObject(GeneratorSequence[target]) && GeneratorSequence[target].HasKey("BankingWorkflow")))
    {
        MsgBox, 0x40030, LLARS Banking Steps, The banking steps must stay together. Edit their values in place, or add new actions before or after the banking group.
        return
    }
    temp := GeneratorSequence[index]
	GeneratorSequence[index] := GeneratorSequence[target]
	GeneratorSequence[target] := temp
	Generator_RefreshSequence(target)
}

Generator_RefreshSequence(selectIndex := 0)
{
	global GeneratorSequence
	Gui, Sequence:Default
	LV_Delete()
	for index, node in GeneratorSequence
	{
		Generator_SequenceRow(node, actionText, targetText, timingText, progressText, detailText, index)
		LV_Add("", index, actionText, targetText, timingText, progressText, detailText)
	}
    ; Display one useful fact per column; detailed editing stays on double-click.
	LV_ModifyCol(1, 45)
	LV_ModifyCol(2, 205)
	LV_ModifyCol(3, 248)
	LV_ModifyCol(4, 150)
	LV_ModifyCol(5, 302)
	LV_ModifyCol(6, 220)
	if (selectIndex > 0 && selectIndex <= GeneratorSequence.Length())
		LV_Modify(selectIndex, "Select Focus Vis")
    Generator_UpdatePreview()
    Generator_UpdateWizardCoach()
}

; Present existing action data across glanceable columns. This is display-only:
; the saved Creator project, Config.ini and emitted code are never rewritten.
Generator_SequenceRow(node, ByRef actionText, ByRef targetText, ByRef timingText, ByRef progressText, ByRef detailText, stepIndex := 0)
{
    actionText := "", targetText := "", timingText := "", progressText := "", detailText := ""
    if !IsObject(node)
    {
        actionText := "Invalid step"
        detailText := "Edit or remove this step"
        return
    }
    if (node.Kind = "flow")
    {
        actionText := Generator_FlowTypeLabel(node.FlowType)
        if (node.FlowType = "repeat_n")
            targetText := node.Count . " repetitions"
        else if (node.FlowType = "repeat_forever")
            targetText := "Until stopped"
        detailText := "Flow control"
        return
    }
    if (node.Kind = "custom")
    {
        actionText := "Custom AHK"
        targetText := "Manual code"
        codeLines := StrSplit(node.Code, "`n", "`r")
        firstLine := codeLines.Length() ? Trim(codeLines[1]) : ""
        detailText := StrLen(firstLine) > 53 ? SubStr(firstLine, 1, 50) . "..." : firstLine
        return
    }
    entry := LLARS_CreatorAPIGet(node.Function)
    if !IsObject(entry)
    {
        actionText := node.HasKey("Function") ? node.Function : "Unknown action"
        detailText := "Unrecognized - review before saving"
        return
    }
    if (node.Kind = "condition")
        actionText := "If " . (node.Negate ? "NOT " : "") . entry.DisplayName
    else if (node.Kind = "value")
        actionText := entry.DisplayName . " -> " . node.ResultVariable
    else
        actionText := entry.DisplayName

    values := node.HasKey("Values") && IsObject(node.Values) ? node.Values : {}
    if (values.HasKey("section") && values.section != "")
        targetText := values.section
    else if (values.HasKey("keyName") && values.keyName != "")
        targetText := values.keyName
    else if (values.HasKey("x") && values.HasKey("y"))
        targetText := "X " . values.x . ", Y " . values.y
    else if (values.HasKey("colorSection") && values.colorSection != "")
        targetText := values.colorSection
    else if (values.HasKey("actionName") && values.actionName != "")
        targetText := values.actionName

    if (node.Function = "LLARS_PressHotkey")
        actionText := stepIndex ? "Hotkey #" . Generator_ExecutionHotkeyOrdinal(stepIndex) : "Press Hotkey"

    if (entry.RuntimeTiming = "configured_section")
    {
        actionText := stepIndex ? "Wait #" . Generator_ExecutionWaitOrdinal(stepIndex) : "Wait / Pause"
        timingText := targetText != "" ? Generator_TimingRangeLabel(targetText) : "Set up a delay"
    }
    else if (entry.RuntimeTiming = "shared_random_sleep")
    {
        targetText := "Shared LLARS settings"
        timingText := "Optional random break"
    }
    else if (entry.Category = "Timing" && values.HasKey("section") && values.section != "")
        timingText := Generator_TimingRangeLabel(values.section)

    if (node.Function = "LLARS_SetStatus")
    {
        progressText := values.HasKey("status") ? values.status : ""
        if (values.HasKey("activity") && values.activity != "")
            progressText .= (progressText = "" ? "" : " / ") . values.activity
    }
    else if (node.HasKey("ShowProgress") && node.ShowProgress && node.HasKey("ProgressStatus"))
    {
        progressText := node.ProgressStatus
        ; The target already has its own column. Avoid repeating long wait
        ; and hotkey section names in Progress, where they truncate badly.
        if (node.HasKey("ProgressActivity") && node.ProgressActivity != ""
            && node.ProgressActivity != targetText)
            progressText .= (progressText = "" ? "" : " / ") . node.ProgressActivity
    }

    other := []
    for _, param in entry.Parameters
    {
        name := param.Name
        if !values.HasKey(name)
            continue
        value := values[name]
        if (value = "" || name = "scope" || name = "section" || name = "keyName"
            || name = "x" || name = "y" || name = "colorSection" || name = "actionName"
            || (node.Function = "LLARS_SetStatus" && (name = "status" || name = "activity")))
            continue
        if (entry.RuntimeTiming = "configured_section" && name = "final")
        {
            if (value = "true" || value = "Yes" || value = "1")
                other.Push("Final countdown wait")
            continue
        }
        if (name = "button")
            other.Push(value . " button")
        else
            other.Push(name . ": " . value)
    }
    for index, item in other
    {
        if (index > 2)
        {
            detailText .= (detailText = "" ? "" : "; ") . "more in Edit Step"
            break
        }
        detailText .= (detailText = "" ? "" : "; ") . item
    }
    if (detailText = "" && node.Kind = "condition")
        detailText := "Branch condition"
    else if (detailText = "" && node.Kind = "value")
        detailText := "Stores returned value"
}

; Explain execution order without requiring users to read AHK code or
; guess whether a wait occurs before or after the next keypress.
; Human-facing seconds: show whole seconds when possible, otherwise the
; shortest decimal form up to hundredths (e.g. 2, 1.2, 1.25).
Generator_FormatTime(value)
{
    if (Abs(value + 0) < 0.005)
        return "0"
    formatted := Format("{:.2f}", value + 0)
    return RTrim(RTrim(formatted, "0"), ".")
}

; Config.ini values are stored in milliseconds. Keep the older conversion
; precision separate from the two-decimal display formatter.
Generator_FormatTimingStorage(value)
{
    rounded := Round(value + 0, 6)
    if (Abs(rounded) < 0.0000005)
        return "0"
    return RTrim(RTrim(Format("{:.6f}", rounded), "0"), ".")
}

Generator_TimingRangeLabel(name)
{
    global GeneratorConfigSections
    key := Generator_NormalizeConfigName(name)
    if !GeneratorConfigSections.HasKey(key)
        return "Timing NOT SET UP"
    section := GeneratorConfigSections[key]
    if (!IsObject(section.Values) || !section.Values.HasKey("min") || !section.Values.HasKey("max"))
        return "Timing NOT SET UP"
    minValue := section.Values.min, maxValue := section.Values.max
    if (!RegExMatch(minValue, "^-?(?:\d+(?:\.\d+)?|\.\d+)$") || !RegExMatch(maxValue, "^-?(?:\d+(?:\.\d+)?|\.\d+)$"))
        return "Timing NOT SET UP"
    lower := Generator_FormatTime(minValue / 1000)
    upper := Generator_FormatTime(maxValue / 1000)
    return lower . (lower = upper ? "" : " to " . upper) . " seconds"
}

Generator_IsConfiguredWait(node)
{
    if !IsObject(node) || !node.HasKey("Function")
        return false
    entry := LLARS_CreatorAPIGet(node.Function)
    return IsObject(entry) && entry.RuntimeTiming = "configured_section"
}

Generator_RunOrderActionLabel(node)
{
    global GeneratorConfigSections
    if !IsObject(node)
        return "End of run"
    if (node.Kind = "flow")
        return Generator_FlowTypeLabel(node.FlowType)
    if (node.Kind = "custom")
        return "Custom AHK action"
    entry := LLARS_CreatorAPIGet(node.Function)
    if !IsObject(entry)
        return node.Function
    if (entry.PreviewKind = "status")
        return "Show progress text (does NOT perform an action)"
    if (entry.RuntimeTiming = "configured_section")
        return "Wait " . Generator_TimingRangeLabel(node.Values.HasKey("section") ? node.Values.section : "")
    if (entry.Category = "Keyboard" && entry.PerformsInput)
    {
        for _, param in entry.Parameters
        {
            if (param.Type = "key_name")
                return "Press key " . (node.Values.HasKey(param.Name) ? node.Values[param.Name] : "(not set)")
            if (param.Type = "config_hotkey")
            {
                sectionName := node.Values.HasKey(param.Name) ? node.Values[param.Name] : "(not set)"
                key := Generator_NormalizeConfigName(sectionName)
                hotkey := ""
                if GeneratorConfigSections.HasKey(key)
                    hotkey := GeneratorConfigSections[key].Values.HasKey("hotkey") ? GeneratorConfigSections[key].Values.hotkey : ""
                return "Press saved hotkey [" . sectionName . "]" . (hotkey = "" ? " (key not set)" : " = " . hotkey)
            }
        }
    }
    if (entry.Category = "Mouse" && entry.PerformsInput && node.Values.HasKey("section"))
        return entry.DisplayName . " saved target [" . node.Values.section . "]"
    return entry.DisplayName
}

Generator_RunOrderNextAction(index)
{
    global GeneratorSequence
    for later, node in GeneratorSequence
    {
        if (later <= index)
            continue
        if (node.Kind = "api")
        {
            entry := LLARS_CreatorAPIGet(node.Function)
            if (IsObject(entry) && entry.PreviewKind = "status")
                continue
        }
        return Generator_RunOrderActionLabel(node)
    }
    return "End of this run"
}

Generator_RunOrderText()
{
    global GeneratorSequence, GeneratorConfigSections
    text := "READ BEFORE RUNNING: Each WAIT happens at its numbered position. The NEXT action does not start until that wait ends.`r`n"
    text .= "Timing is shown in seconds. The generated Config.ini uses milliseconds (1 second = 1000 ms).`r`n`r`n"
    if (!IsObject(GeneratorSequence) || !GeneratorSequence.Length())
        return text . "No actions added yet."
    for index, node in GeneratorSequence
    {
        label := Generator_RunOrderActionLabel(node)
        text .= index . ". " . label
        if (node.Kind = "api" && Generator_IsConfiguredWait(node))
        {
            name := node.Values.HasKey("section") ? node.Values.section : ""
            text .= " [" . name . "]`r`n"
            text .= "      THEN: " . Generator_RunOrderNextAction(index) . "`r`n"
            key := Generator_NormalizeConfigName(name)
            if (GeneratorConfigSections.HasKey(key))
            {
                section := GeneratorConfigSections[key]
                maxValue := section.Values.HasKey("max") ? section.Values.max : 0
                if (InStr(name, "short", false) && maxValue >= 5000)
                    text .= "      CHECK NAME: This is called 'short' but lasts up to " . Generator_FormatTime(maxValue/1000) . " seconds!`r`n"
            }
        }
        else
            text .= "`r`n"
    }
    text .= "`r`nTo change a wait, click Edit Setup Values, choose its saved name and Edit. The steps and Config.ini are saved separately so your custom values remain intact."
    return text
}

Generator_ShowRunOrder()
{
    global GeneratorRunOrderEditHwnd, GeneratorRunOrderCloseButton
    explanation := Generator_RunOrderText()
    Gui, RunOrder:Destroy
    Gui, RunOrder:New, +OwnDialogs +Resize +MinSize700x480 +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("RunOrder", 11)
    LLARS_VisualBanner("RunOrder", 910, 91)
    LLARS_VisualCard("RunOrder", 17, 106, 876, 517)
    Gui, RunOrder:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, RunOrder:Add, Text, x25 y18 w860 h33 Center BackgroundTrans, WHAT YOUR SCRIPT DOES
    Gui, RunOrder:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, RunOrder:Add, Text, x25 y56 w860 h26 Center BackgroundTrans, Follow the steps in order. Waits delay the next action.
    Gui, RunOrder:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, RunOrder:Add, Edit, x30 y127 w850 h433 +HwndGeneratorRunOrderEditHwnd ReadOnly +Wrap +VScroll, %explanation%
    Gui, RunOrder:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, RunOrder:Add, Button, x700 y571 w180 h39 vGeneratorRunOrderCloseButton gGeneratorRunOrderClose, Close
    Gui, RunOrder:Show, w910 h628, LLARS - Run Order
    LLARS_VisualFinish("RunOrder")
    ; Do not select the entire run order when this read-only editor opens.
    SendMessage, 0xB1, 0, 0,, % "ahk_id " . GeneratorRunOrderEditHwnd
    GuiControl, RunOrder:Focus, GeneratorRunOrderCloseButton
}

Generator_UpdatePreview()
{
	global GeneratorSequence, GeneratorCodePreviewHWND
	preview := Generator_BuildEditableBlock()
	if !Generator_ValidateSequenceStructure(structureError)
		preview := "; Generator warning: " . structureError . "`r`n`r`n" . preview
	else if !Generator_SequenceHasTiming()
		preview := "; Generator warning: RunCount output needs at least one Timing action.`r`n`r`n" . preview
	GuiControl, Sequence:, GeneratorSequencePreview, %preview%
    Generator_RefreshDockCode()

	configPreview := Generator_BuildConfigPreview()
	if !Generator_ValidateConfigRequirements(configError)
		configPreview := "# Generator warning: " . configError . "`r`n`r`n" . configPreview
	GuiControl, Sequence:, GeneratorConfigPreview, %configPreview%
    ; The optional read-only code view is live while the user edits.
    if (GeneratorCodePreviewHWND && WinExist("ahk_id " . GeneratorCodePreviewHWND))
    {
        GuiControl, Preview:, GeneratorLiveCodeAHK, %preview%
        GuiControl, Preview:, GeneratorLiveCodeConfig, %configPreview%
    }
	Generator_RefreshSetupRequirements()
	Generator_RefreshCreatorPreflight()
	runtime := Generator_BuildRuntimeModel()
	GeneratorRuntimePreview := Generator_RuntimeDetails(runtime)
	GuiControl, Sequence:, GeneratorRuntimeEstimateSummary, % "RunCount estimate: " . (runtime.Emit ? "modeled metadata" : "partial - parser fallback")
}

Generator_BuildEditableBlock()
{
	global GeneratorSequence
	out := "Run(ctx)`r`n{`r`n"
	indent := 1
    for _, node in GeneratorSequence
    {
        ; Each action can explain its own progress immediately before execution.
        ; Older Creator Project.llars records without these properties still work.
        if (node.HasKey("ShowProgress") && node.ShowProgress && node.HasKey("ProgressStatus") && Trim(node.ProgressStatus) != "")
        {
            progressCall := Generator_BuildProgressCall(node)
            if (progressCall != "")
                out .= Generator_Indent(indent) . progressCall . "`r`n"
        }
        if (node.Kind = "api")
			out .= Generator_Indent(indent) . Generator_BuildApiCall(node) . "`r`n"
		else if (node.Kind = "value")
			out .= Generator_Indent(indent) . node.ResultVariable . " := " . Generator_BuildApiCall(node) . "`r`n"
		else if (node.Kind = "condition")
		{
			out .= Generator_Indent(indent) . "if " . (node.Negate ? "!" : "") . Generator_BuildApiCall(node) . "`r`n"
			out .= Generator_Indent(indent) . "{`r`n"
			indent += 1
		}
		else if (node.Kind = "flow")
		{
			if (node.FlowType = "repeat_n")
			{
				out .= Generator_Indent(indent) . "Loop, " . node.Count . "`r`n"
				out .= Generator_Indent(indent) . "{`r`n"
				indent += 1
			}
			else if (node.FlowType = "repeat_forever")
			{
				out .= Generator_Indent(indent) . "Loop`r`n"
				out .= Generator_Indent(indent) . "{`r`n"
				indent += 1
			}
			else if (node.FlowType = "else")
			{
				indent := indent > 1 ? indent - 1 : 1
				out .= Generator_Indent(indent) . "}`r`n"
				out .= Generator_Indent(indent) . "else`r`n"
				out .= Generator_Indent(indent) . "{`r`n"
				indent += 1
			}
			else if (node.FlowType = "end_block")
			{
				indent := indent > 1 ? indent - 1 : 1
				out .= Generator_Indent(indent) . "}`r`n"
			}
			else if (node.FlowType = "break" || node.FlowType = "continue")
				out .= Generator_Indent(indent) . node.FlowType . "`r`n"
		}
		else if (node.Kind = "custom")
		{
			customCode := node.Code
			Loop, Parse, customCode, `n, `r
				out .= Generator_Indent(indent) . A_LoopField . "`r`n"
		}
	}
	out .= "}`r`n"
	model := Generator_BuildRuntimeModel()
	if (model.Emit)
		out .= "`r`n" . Generator_GenerateRuntimeMetadata(model)
	return out
}

; Find the public Status action by its catalog semantics (not a second
; hard-coded API map) and generate it with the same argument encoder.
Generator_BuildProgressCall(node)
{
    for _, entry in LLARS_CreatorAPIActions()
    {
        if (entry.PreviewKind = "status" && entry.GeneratorSafe)
        {
            activity := node.HasKey("ProgressActivity") ? node.ProgressActivity : ""
            actionEntry := LLARS_CreatorAPIGet(node.Function)
            if (Trim(activity) = "" && IsObject(actionEntry) && actionEntry.Category = "Keyboard" && IsObject(node.Values) && node.Values.HasKey("keyName"))
                activity := node.Values.keyName
            return Generator_BuildApiCall({Function:entry.Name, Values:{status:node.ProgressStatus, activity:activity}})
        }
    }
    return ""
}

Generator_BuildApiCall(node)
{
	entry := LLARS_CreatorAPIGet(node.Function)
	if !IsObject(entry)
		return node.Function . "()"
	args := ""
	for index, param in entry.Parameters
	{
		value := node.Values.HasKey(param.Name) ? node.Values[param.Name] : Generator_SuggestParamValue(param)
		encoded := Generator_EncodeParamValue(param.Type, value)
		args .= (index = 1 ? "" : ", ") . encoded
	}
	return entry.Name . "(" . args . ")"
}

Generator_EncodeParamValue(type, value)
{
	value := Trim(value)
	if (type = "boolean")
	{
		StringLower, value, value
		return value
	}
	if (type = "integer" || type = "number")
		return value
	if (type = "number_or_blank")
		return value = "" ? Generator_QuoteAHK("") : value
	if (type = "config_color_list" || type = "string_list")
	{
		value := StrReplace(value, "|", ",")
		items := ""
		Loop, Parse, value, `,
		{
			item := Trim(A_LoopField)
			if (item = "")
				continue
			items .= (items = "" ? "" : ", ") . Generator_QuoteAHK(item)
		}
		return "[" . items . "]"
	}
	if (type = "any")
	{
		lower := value
		StringLower, lower, lower
		if lower in true,false
			return lower
		if RegExMatch(value, "^-?(?:\d+(?:\.\d+)?|\.\d+)$")
			return value
	}
	return Generator_QuoteAHK(value)
}

Generator_QuoteAHK(value)
{
	quote := Chr(34)
	value := StrReplace(value, quote, quote . quote)
	return quote . value . quote
}

Generator_Indent(level)
{
	out := ""
	Loop, %level%
		out .= "`t"
	return out
}

Generator_ValidateSequenceStructure(ByRef error)
{
	global GeneratorSequence
	error := ""
	if !IsObject(GeneratorSequence) || GeneratorSequence.Length() = 0
	{
		error := "Add at least one action."
		return false
	}

	stack := []
	for index, node in GeneratorSequence
	{
		if (node.Kind = "condition")
			stack.Push({Type:"if", Index:index})
		else if (node.Kind = "flow")
		{
			if (node.FlowType = "repeat_n" || node.FlowType = "repeat_forever")
				stack.Push({Type:"loop", Index:index})
			else if (node.FlowType = "else")
			{
				if (stack.Length() = 0 || stack[stack.Length()].Type != "if")
				{
					error := "Else at item " . index . " must follow an open condition block."
					return false
				}
				stack[stack.Length()].Type := "else"
			}
			else if (node.FlowType = "end_block")
			{
				if (stack.Length() = 0)
				{
					error := "End Block at item " . index . " has no open block."
					return false
				}
				stack.Pop()
			}
			else if (node.FlowType = "break" || node.FlowType = "continue")
			{
				insideLoop := false
				for _, opened in stack
				{
					if (opened.Type = "loop")
					{
						insideLoop := true
						break
					}
				}
				if !insideLoop
				{
					error := Generator_FlowTypeLabel(node.FlowType) . " at item " . index . " must be inside a repeat block."
					return false
				}
			}
		}
	}
	if (stack.Length() > 0)
	{
		error := "Add End Block for every open condition or repeat block."
		return false
	}
	return true
}

Generator_SequenceHasTiming()
{
	global GeneratorSequence
	timingActions := []
	for _, entry in LLARS_CreatorAPIActions(true)
	{
		if (entry.Category = "Timing")
			timingActions.Push(entry.Name)
	}

	for _, node in GeneratorSequence
	{
		if (node.Kind = "api")
		{
			entry := LLARS_CreatorAPIGet(node.Function)
			if IsObject(entry) && entry.Category = "Timing"
				return true
		}
		else if (node.Kind = "custom")
		{
			for _, functionName in timingActions
			{
				if InStr(node.Code, functionName . "(")
					return true
			}
		}
	}
	return false
}

; ================================================================
; |     AUTOMATIC CONFIG GENERATION     -     CONFIG GENERATION  |
; ================================================================
Generator_NormalizeConfigName(name)
{
	name := Trim(name)
	StringLower, name, name
	return name
}

Generator_IsScriptScope(node)
{
	if !IsObject(node) || !IsObject(node.Values) || !node.Values.HasKey("scope")
		return true
	scope := Trim(node.Values["scope"])
	if (scope = "")
		return true
	StringLower, scope, scope
	return (scope = "script")
}

Generator_ParseConfigList(value)
{
	items := []
	value := StrReplace(value, "|", ",")
	Loop, Parse, value, `,
	{
		item := Trim(A_LoopField)
		if (item != "")
			items.Push(item)
	}
	return items
}

Generator_DiscoverConfigRequirements()
{
	global GeneratorSequence, GeneratorConfigSections
	requirements := {}
	for index, node in GeneratorSequence
	{
		if (node.Kind != "api" && node.Kind != "condition" && node.Kind != "value")
			continue
		if !Generator_IsScriptScope(node)
			continue
		entry := LLARS_CreatorAPIGet(node.Function)
		if !IsObject(entry)
			continue

		for _, param in entry.Parameters
		{
			configType := LLARS_CreatorConfigTypeForParameter(param.Type)
			if (configType = "")
				continue
			value := node.Values.HasKey(param.Name) ? Trim(node.Values[param.Name]) : Trim(Generator_SuggestParamValue(param))
			if (value = "")
				continue

			if (param.Type = "config_color_list")
				names := Generator_ParseConfigList(value)
			else
				names := [value]

			for _, sectionName in names
			{
				key := Generator_NormalizeConfigName(sectionName)
				if (key = "")
					continue
				isGeneric := (param.Type = "config_section")
				expectedType := configType
				if (isGeneric)
				{
					if requirements.HasKey(key)
						expectedType := requirements[key].Type
					else if GeneratorConfigSections.HasKey(key)
						expectedType := GeneratorConfigSections[key].Type
				}

				if !requirements.HasKey(key)
					requirements[key] := {Name:sectionName, Type:expectedType, Generic:isGeneric, RefCount:0, References:"", Conflict:"", ClickCoordinate:false, PixelCoordinate:false}
				req := requirements[key]
				if (!isGeneric && req.Generic)
				{
					req.Type := expectedType
					req.Generic := false
				}
				else if (!isGeneric && !req.Generic && req.Type != expectedType)
					req.Conflict := req.Type . " vs " . expectedType
				if (expectedType = "coordinate")
                {
                    if (entry.PerformsInput)
                        req.ClickCoordinate := true
                    else
                        req.PixelCoordinate := true
                }
                req.RefCount += 1
                refText := index . ". " . entry.DisplayName . " / " . param.Name
				req.References .= (req.References = "" ? "" : "`n") . refText
				requirements[key] := req
			}
		}
	}
	return requirements
}

; A click target should default to an area (xmin/xmax/ymin/ymax) so
; the user can configure a safe randomized region. Pixel sampling needs a
; precise point (x/y). Existing saved sections retain their chosen mode.
Generator_CreateRequirementConfigSection(req, source := "generated")
{
    section := Generator_CreateDefaultConfigSection(req.Name, req.Type, source)
    if IsObject(section) && req.Type = "coordinate" && req.ClickCoordinate && !req.PixelCoordinate
    {
        definition := LLARS_CreatorConfigGet("coordinate", "Area")
        section.Mode := "Area"
        section.Values := {}
        for _, field in definition.Fields
            section.Values[field.Name] := field.Default
    }
    return section
}

Generator_CreateDefaultConfigSection(name, configType, source := "generated")
{
	definition := LLARS_CreatorConfigGet(configType)
	if !IsObject(definition)
		return ""
	values := {}
	for _, field in definition.Fields
		values[field.Name] := field.Default
	return {Name:name, Type:definition.Name, Mode:definition.DefaultMode, Values:values, Description:"", Source:source, ReadOnly:false, Required:false, Orphan:false, RawText:""}
}

Generator_ReconcileConfigRequirements(promptChanges := false)
{
	global GeneratorConfigSections, GeneratorConfigRequirements, GeneratorConfigHWND
	requirements := Generator_DiscoverConfigRequirements()
	wasRequired := {}
	for key, section in GeneratorConfigSections
	{
		wasRequired[key] := section.Required ? true : false
		section.Required := false
		GeneratorConfigSections[key] := section
	}

	missing := []
	for key, req in requirements
	{
		if (req.Conflict != "")
			continue
		if !GeneratorConfigSections.HasKey(key)
			missing.Push(key)
	}

	if (promptChanges && missing.Length() > 0)
	{
		message := "The sequence now references Config.ini sections that do not exist in this Generator project:`n`n"
		for _, key in missing
		{
			req := requirements[key]
			definition := LLARS_CreatorConfigGet(req.Type)
			displayType := IsObject(definition) ? definition.DisplayName : req.Type
			message .= req.Name . "  -  " . displayType . "`n"
		}
		message .= "`nCreate these required sections now?"
		MsgBox, 0x40024, LLARS Config Generator, %message%
		IfMsgBox, Yes
		{
			for _, key in missing
			{
				req := requirements[key]
				section := Generator_CreateRequirementConfigSection(req, "generated")
				if IsObject(section)
					GeneratorConfigSections[key] := section
			}
		}
	}

	for key, req in requirements
	{
		if GeneratorConfigSections.HasKey(key)
		{
			section := GeneratorConfigSections[key]
			section.Required := true
			section.Orphan := false
			GeneratorConfigSections[key] := section
		}
	}

	orphanKeys := []
	for key, section in GeneratorConfigSections
	{
		if (wasRequired.HasKey(key) && wasRequired[key] && !section.Required && !section.ReadOnly)
		{
			section.Orphan := true
			GeneratorConfigSections[key] := section
			orphanKeys.Push(key)
		}
	}

	if (promptChanges && orphanKeys.Length() > 0)
	{
		message := "These Config.ini sections are no longer referenced by the generated sequence:`n`n"
		for _, key in orphanKeys
			message .= GeneratorConfigSections[key].Name . "`n"
		message .= "`nRemove them from the generated Config.ini? Choosing No keeps them as unreferenced sections."
		MsgBox, 0x40024, LLARS Config Generator, %message%
		IfMsgBox, Yes
		{
			for _, key in orphanKeys
				GeneratorConfigSections.Delete(key)
		}
	}

	GeneratorConfigRequirements := requirements
	if (GeneratorConfigHWND && WinExist("ahk_id " . GeneratorConfigHWND))
		Generator_RefreshConfigManager()
}

Generator_CreateMissingConfigSections()
{
	global GeneratorConfigSections
	requirements := Generator_DiscoverConfigRequirements()
	created := 0
	for key, req in requirements
	{
		if (req.Conflict != "" || GeneratorConfigSections.HasKey(key))
			continue
		section := Generator_CreateRequirementConfigSection(req, "generated")
		if IsObject(section)
		{
			GeneratorConfigSections[key] := section
			created += 1
		}
	}
	Generator_ReconcileConfigRequirements(false)
	Generator_RefreshConfigManager()
	Generator_UpdatePreview()
	if (created = 0)
		MsgBox, 0x40040, LLARS Config Generator, No missing generated Config.ini sections were found.
	else
		MsgBox, 0x40040, LLARS Config Generator, %created% required Config.ini section(s) created.
}

Generator_ConfigDisplayType(configType)
{
	definition := LLARS_CreatorConfigGet(configType)
	if IsObject(definition)
		return definition.DisplayName
	if (configType = "other")
		return "Imported / Other"
	return configType
}

Generator_ShowConfigManager()
{
	global GeneratorConfigList, GeneratorConfigUsedByDetail
	global GeneratorConfigHWND
	if (GeneratorConfigHWND && WinExist("ahk_id " . GeneratorConfigHWND))
	{
		WinShow, % "ahk_id " . GeneratorConfigHWND
		WinActivate, % "ahk_id " . GeneratorConfigHWND
		return
	}

	Gui, ConfigMgr:New, +OwnDialogs +HwndGeneratorConfigHWND +LabelGeneratorConfig +AlwaysOnTop +OwnerSequence
    LLARS_VisualPrepare("ConfigMgr", 11)
    LLARS_VisualBanner("ConfigMgr", 820, 92)
    LLARS_VisualCard("ConfigMgr", 16, 105, 788, 579)
    Gui, ConfigMgr:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, ConfigMgr:Add, Text, x24 y17 w772 h34 Center BackgroundTrans, SAVED SETUP VALUES
    Gui, ConfigMgr:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, ConfigMgr:Add, Text, x24 y56 w772 h24 Center BackgroundTrans, Locations, colors, hotkeys and waits needed by your script.
    Gui, ConfigMgr:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, ConfigMgr:Add, Text, x30 y119 w758 h52 +Wrap BackgroundTrans, Select a value to edit it. For waits, enter SECONDS (2 means 2 seconds). LLARS stores milliseconds for you. Missing values can be added using Add Missing Values.
    Gui, ConfigMgr:Add, ListView, x30 y175 w758 h278 vGeneratorConfigList Grid -Multi gGeneratorConfigSelected, Name|Kind|Source|Status|Used by steps
    Gui, ConfigMgr:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    ; Keep destructive actions and the Close action at consistent sizes.
    ; Two balanced action rows avoid seven uneven, cramped buttons.
    Gui, ConfigMgr:Add, Button, x30 y473 w176 h40 gGeneratorConfigAdd, Add Value
    Gui, ConfigMgr:Add, Button, x224 y473 w176 h40 gGeneratorConfigEdit, Edit Value
    Gui, ConfigMgr:Add, Button, x418 y473 w176 h40 gGeneratorConfigRename, Rename
    Gui, ConfigMgr:Add, Button, x612 y473 w176 h40 gGeneratorConfigRemove, Remove
    Gui, ConfigMgr:Add, Button, x30 y524 w240 h40 gGeneratorConfigCreateMissing, Add Missing Values
    Gui, ConfigMgr:Add, Button, x289 y524 w240 h40 gGeneratorConfigImport, Import Config
    Gui, ConfigMgr:Add, Button, x548 y524 w240 h40 gGeneratorConfigClose, Close
    Gui, ConfigMgr:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, ConfigMgr:Add, Text, x30 y581 w750 h24 BackgroundTrans, Used by — select a value to see its steps and parameters
    Gui, ConfigMgr:Add, Text, x30 y608 w750 h48 +Wrap BackgroundTrans vGeneratorConfigUsedByDetail, Select a value to see its consuming steps.
    Generator_RefreshConfigManager()
    Gui, ConfigMgr:Show, w820 h700, LLARS - Setup Values
	LLARS_VisualFinish("ConfigMgr")
}

Generator_RefreshConfigManager()
{
	global GeneratorConfigSections, GeneratorConfigRequirements, GeneratorConfigHWND
	if !(GeneratorConfigHWND && WinExist("ahk_id " . GeneratorConfigHWND))
		return
	Gui, ConfigMgr:Default
	LV_Delete()
	keyList := Generator_SortedConfigKeys()
	Loop, Parse, keyList, `n, `r
	{
		key := Trim(A_LoopField)
		if (key = "" || !GeneratorConfigSections.HasKey(key))
			continue
		section := GeneratorConfigSections[key]
		typeText := Generator_ConfigDisplayType(section.Type)
		sourceText := section.ReadOnly ? "Imported (read-only)" : (section.Source = "generated" ? "Generated" : "Creator")
		stateText := section.Required ? "Required" : (section.Orphan ? "Unreferenced" : "Extra")
		refText := "Not used by a step"
		if GeneratorConfigRequirements.HasKey(key)
		{
			refs := GeneratorConfigRequirements[key].References
			if (refs != "")
				refText := StrReplace(refs, "`n", " | ")
		}
		LV_Add("", section.Name, typeText, sourceText, stateText, refText)
	}
	LV_ModifyCol(1, 180)
	LV_ModifyCol(2, 120)
	LV_ModifyCol(3, 140)
	LV_ModifyCol(4, 100)
	LV_ModifyCol(5, 180)
	GuiControl, ConfigMgr:, GeneratorConfigUsedByDetail, Select a value to see its consuming steps.
}

Generator_SortedConfigKeys()
{
	global GeneratorConfigSections
	list := ""
	for key, _ in GeneratorConfigSections
		list .= (list = "" ? "" : "`n") . key
	Sort, list
	return list
}

GeneratorConfigSelected:
if (A_GuiEvent = "I" && InStr(ErrorLevel, "S", false))
    Generator_ConfigShowUses()
else if (A_GuiEvent = "Normal")
    Generator_ConfigShowUses()
else if (A_GuiEvent = "DoubleClick")
    Generator_EditSelectedConfig()
return

Generator_ConfigShowUses()
{
    global GeneratorConfigRequirements
    key := Generator_ConfigSelectedKey()
    if (key = "")
        text := "Select a value to see its consuming steps."
    else if (GeneratorConfigRequirements.HasKey(key) && GeneratorConfigRequirements[key].References != "")
        text := StrReplace(GeneratorConfigRequirements[key].References, "`n", " | ")
    else
        text := "Not used by a current Creator step."
    GuiControl, ConfigMgr:, GeneratorConfigUsedByDetail, %text%
}

Generator_ConfigSelectedKey()
{
	global GeneratorConfigSections
	Gui, ConfigMgr:Default
	row := LV_GetNext()
	if !row
		return ""
	LV_GetText(name, row, 1)
	key := Generator_NormalizeConfigName(name)
	return GeneratorConfigSections.HasKey(key) ? key : ""
}

Generator_EditSelectedConfig()
{
	global GeneratorConfigSections
	key := Generator_ConfigSelectedKey()
	if (key = "")
	{
		MsgBox, 0x40030, LLARS Config Generator, Select a saved Setup Value in the list first.
		return
	}
	section := GeneratorConfigSections[key]
	if section.ReadOnly
	{
		MsgBox, 0x40030, LLARS Config Generator, This value was imported from another file and is protected. Choose Add Value to create a new editable value instead.
		return
	}
	Generator_OpenConfigEditor(key)
}

Generator_RenameSelectedConfig()
{
	global GeneratorConfigSections
	key := Generator_ConfigSelectedKey()
	if (key = "")
	{
		MsgBox, 0x40030, LLARS Config Generator, Select a saved Setup Value in the list first.
		return
	}
	section := GeneratorConfigSections[key]
	if section.ReadOnly
	{
		MsgBox, 0x40030, LLARS Config Generator, Imported existing sections are read-only and cannot be renamed by the Generator.
		return
	}
	Gui, ConfigMgr:+OwnDialogs
	InputBox, newName, Rename Config.ini Section, Enter the new section name. Every Generator-managed action reference will be updated., , 430, 155, , , , , % section.Name
	if ErrorLevel
		return
	newName := Trim(newName)
	if !Generator_ValidateConfigSectionName(newName, nameError)
	{
		MsgBox, 0x40030, LLARS Config Generator, %nameError%
		return
	}
	newKey := Generator_NormalizeConfigName(newName)
	if (newKey != key && GeneratorConfigSections.HasKey(newKey))
	{
		MsgBox, 0x40030, LLARS Config Generator, A section with that name already exists. Reuse the existing section or choose another name.
		return
	}
	Generator_RenameConfigSection(key, newName)
}

Generator_RenameConfigSection(oldKey, newName)
{
	global GeneratorConfigSections, GeneratorSequence
	oldKey := Generator_NormalizeConfigName(oldKey)
	if !GeneratorConfigSections.HasKey(oldKey)
		return false
	section := GeneratorConfigSections[oldKey]
	oldName := section.Name
	newKey := Generator_NormalizeConfigName(newName)
	if (newKey != oldKey && GeneratorConfigSections.HasKey(newKey))
		return false

	customWarning := false
	for _, node in GeneratorSequence
	{
		if (node.Kind = "custom")
		{
			if InStr(node.Code, oldName)
				customWarning := true
			continue
		}
		if (node.Kind != "api" && node.Kind != "condition" && node.Kind != "value")
			continue
		entry := LLARS_CreatorAPIGet(node.Function)
		if !IsObject(entry)
			continue
		for _, param in entry.Parameters
		{
			if (LLARS_CreatorConfigTypeForParameter(param.Type) = "" || !node.Values.HasKey(param.Name))
				continue
			value := node.Values[param.Name]
			if (param.Type = "config_color_list")
			{
				items := Generator_ParseConfigList(value)
				changed := false
				out := ""
				for _, item in items
				{
					if (Generator_NormalizeConfigName(item) = oldKey)
					{
						item := newName
						changed := true
					}
					out .= (out = "" ? "" : ", ") . item
				}
				if changed
					node.Values[param.Name] := out
			}
			else if (Generator_NormalizeConfigName(value) = oldKey)
				node.Values[param.Name] := newName
		}
	}

	GeneratorConfigSections.Delete(oldKey)
	section.Name := newName
	GeneratorConfigSections[newKey] := section
	Generator_ReconcileConfigRequirements(false)
	Generator_RefreshConfigManager()
	Generator_RefreshSequence()
	if customWarning
		MsgBox, 0x40030, LLARS Config Generator, The managed references were renamed. A Custom AHK block also contains the old section text; review that raw code manually because the Generator will not rewrite arbitrary AHK.
	return true
}

Generator_RemoveSelectedConfig()
{
	global GeneratorConfigSections
	key := Generator_ConfigSelectedKey()
	if (key = "")
	{
		MsgBox, 0x40030, LLARS Config Generator, Select a saved Setup Value in the list first.
		return
	}
	section := GeneratorConfigSections[key]
	if section.ReadOnly
	{
		MsgBox, 0x40030, LLARS Config Generator, Imported existing sections are read-only in this phase.
		return
	}
	if section.Required
	{
		MsgBox, 0x40030, LLARS Config Generator, This section is still referenced by the generated action sequence. Rename it or remove/change those action references first.
		return
	}
	MsgBox, 0x40034, LLARS Config Generator, % "Remove [" . section.Name . "] from the generated Config.ini?"
	IfMsgBox, No
		return
	GeneratorConfigSections.Delete(key)
	Generator_RefreshConfigManager()
	Generator_UpdatePreview()
}

Generator_ValidateConfigSectionName(name, ByRef error)
{
	error := ""
	name := Trim(name)
	if (name = "")
	{
		error := "Enter a Config.ini section name."
		return false
	}
	if RegExMatch(name, "[\[\]`r`n]")
	{
		error := "Config.ini section names cannot contain brackets or line breaks."
		return false
	}
	return true
}

Generator_OpenConfigEditor(configKey := "")
{
	global GeneratorConfigModeLabel, GeneratorConfigPurpose
	global GeneratorConfigField1, GeneratorConfigField2, GeneratorConfigField3, GeneratorConfigField4
	global GeneratorConfigFieldLabel1, GeneratorConfigFieldLabel2, GeneratorConfigFieldLabel3, GeneratorConfigFieldLabel4
	global GeneratorConfigSections, GeneratorConfigEditorHWND, GeneratorConfigEditingKey, GeneratorConfigTypeLookup
	global GeneratorConfigSectionName, GeneratorConfigTypeChoice, GeneratorConfigModeChoice, GeneratorConfigDescription
    global GeneratorConfigTimingUnits, GeneratorConfigUnitsChoice, GeneratorConfigTimingHint, GeneratorConfigUnitsLabel
    global GeneratorConfigEditorTimingExact

    GeneratorConfigEditorTimingExact := {}
	GeneratorConfigEditingKey := configKey
	section := ""
	if (configKey != "" && GeneratorConfigSections.HasKey(configKey))
		section := GeneratorConfigSections[configKey]

	GeneratorConfigTypeLookup := {}
	typeList := ""
	for _, definition in LLARS_CreatorConfigTypes()
	{
		GeneratorConfigTypeLookup[definition.DisplayName] := definition.Name
		typeList .= (typeList = "" ? "" : "|") . definition.DisplayName
	}
	Sort, typeList, D|

	if IsObject(section)
	{
		sectionName := section.Name
		configType := section.Type
		description := section.Description
		mode := section.Mode
	}
	else
	{
		sectionName := ""
		configType := "coordinate"
		description := ""
		mode := "Point"
	}
	definition := LLARS_CreatorConfigGet(configType, mode)
	typeDisplay := IsObject(definition) ? definition.DisplayName : "Coordinate"

	Gui, ConfigEdit:New, +OwnDialogs +HwndGeneratorConfigEditorHWND +LabelGeneratorConfigEditor +AlwaysOnTop +OwnerConfigMgr
    LLARS_VisualPrepare("ConfigEdit", 11)
    Gui, ConfigEdit:Color, % LLARS_ThemeWindow("F2F6FA"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualBanner("ConfigEdit", 550, 89)
    LLARS_VisualCard("ConfigEdit", 14, 102, 522, 536)
    Gui, ConfigEdit:Font, % LLARS_ThemeFont("s16 Bold cFFFFFF"), Bahnschrift
    Gui, ConfigEdit:Add, Text, x15 y16 w520 h33 Center BackgroundTrans, EDIT A SETUP VALUE
    Gui, ConfigEdit:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, ConfigEdit:Add, Text, x20 y55 w510 h25 Center BackgroundTrans, Fill in what LLARS needs to perform this step.
    Gui, ConfigEdit:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
	Gui, ConfigEdit:Add, Text, x20 y129 w130 h22 BackgroundTrans, Value name
	nameOptions := IsObject(section) ? "ReadOnly" : ""
	Gui, ConfigEdit:Add, Edit, % "x160 y125 w360 h25 vGeneratorConfigSectionName " . nameOptions, %sectionName%
	Gui, ConfigEdit:Add, Text, x20 y165 w130 h22 BackgroundTrans, Value type
	typeOptions := IsObject(section) ? "Disabled" : ""
	Gui, ConfigEdit:Add, DropDownList, % "x160 y161 w360 vGeneratorConfigTypeChoice gGeneratorConfigEditorTypeChanged " . typeOptions, %typeList%
	GuiControl, ConfigEdit:ChooseString, GeneratorConfigTypeChoice, %typeDisplay%
	Gui, ConfigEdit:Add, Text, x20 y201 w130 h22 vGeneratorConfigModeLabel BackgroundTrans, Location kind
	Gui, ConfigEdit:Add, DropDownList, x160 y197 w360 vGeneratorConfigModeChoice gGeneratorConfigEditorModeChanged, Point|Area
	GuiControl, ConfigEdit:ChooseString, GeneratorConfigModeChoice, %mode%
	Gui, ConfigEdit:Add, Text, x20 y237 w130 h22 BackgroundTrans, Description
	Gui, ConfigEdit:Add, Edit, x160 y233 w360 h42 vGeneratorConfigDescription, %description%

	Loop, 4
	{
		y := 293 + ((A_Index - 1) * 36)
		Gui, ConfigEdit:Add, Text, % "x20 y" . y . " w130 h22 BackgroundTrans vGeneratorConfigFieldLabel" . A_Index,
		Gui, ConfigEdit:Add, Edit, % "x160 y" . (y - 4) . " w360 h25 vGeneratorConfigField" . A_Index,
	}
	Gui, ConfigEdit:Add, Text, x20 y440 w130 h24 vGeneratorConfigUnitsLabel BackgroundTrans, Time units
    Gui, ConfigEdit:Add, DropDownList, x160 y436 w360 vGeneratorConfigUnitsChoice gGeneratorConfigUnitsChanged, Seconds (recommended)|Milliseconds (advanced)
    GeneratorConfigTimingUnits := "Seconds"
    GuiControl, ConfigEdit:Choose, GeneratorConfigUnitsChoice, 1
    Gui, ConfigEdit:Add, Text, x20 y475 w500 h60 +Wrap BackgroundTrans vGeneratorConfigTimingHint,
    Gui, ConfigEdit:Add, Text, x20 y542 w500 h40 +Wrap BackgroundTrans vGeneratorConfigPurpose,
	Gui, ConfigEdit:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
	Gui, ConfigEdit:Add, Button, x150 y592 w110 h32 gGeneratorConfigEditorSave, Save Value
	Gui, ConfigEdit:Add, Button, x290 y592 w110 h32 gGeneratorConfigEditorCancel, Cancel
	values := IsObject(section) ? section.Values : ""
	Generator_RenderConfigEditorFields(configType, mode, values)
	Gui, ConfigEdit:Show, w550 h654, LLARS - Setup Value
	LLARS_VisualFinish("ConfigEdit")
}

Generator_ConfigEditorTypeChanged()
{
	global GeneratorConfigTypeChoice, GeneratorConfigTypeLookup
	Gui, ConfigEdit:Submit, NoHide
	if !GeneratorConfigTypeLookup.HasKey(GeneratorConfigTypeChoice)
		return
	configType := GeneratorConfigTypeLookup[GeneratorConfigTypeChoice]
	definition := LLARS_CreatorConfigGet(configType)
	mode := IsObject(definition) ? definition.DefaultMode : ""
	Generator_RenderConfigEditorFields(configType, mode)
}

Generator_ConfigEditorModeChanged()
{
	global GeneratorConfigTypeChoice, GeneratorConfigTypeLookup, GeneratorConfigModeChoice
	Gui, ConfigEdit:Submit, NoHide
	if !GeneratorConfigTypeLookup.HasKey(GeneratorConfigTypeChoice)
		return
	configType := GeneratorConfigTypeLookup[GeneratorConfigTypeChoice]
	Generator_RenderConfigEditorFields(configType, GeneratorConfigModeChoice)
}

Generator_RenderConfigEditorFields(configType, mode := "", existingValues := "")
{
    global GeneratorConfigEditingFieldCount, GeneratorConfigTimingUnits, GeneratorConfigEditorTimingExact
    GeneratorConfigEditorTimingExact := {}
	definition := LLARS_CreatorConfigGet(configType, mode)
	if !IsObject(definition)
		return
	if (definition.Modes != "")
	{
		GuiControl, ConfigEdit:Show, GeneratorConfigModeLabel
		GuiControl, ConfigEdit:Show, GeneratorConfigModeChoice
		GuiControl, ConfigEdit:ChooseString, GeneratorConfigModeChoice, % definition.Mode
	}
	else
	{
		GuiControl, ConfigEdit:Hide, GeneratorConfigModeLabel
		GuiControl, ConfigEdit:Hide, GeneratorConfigModeChoice
	}
	GuiControl, ConfigEdit:, GeneratorConfigPurpose, % definition.Purpose
    isTiming := (configType = "timing_range" || configType = "timer")
    if (isTiming)
    {
        GuiControl, ConfigEdit:Show, GeneratorConfigUnitsLabel
        GuiControl, ConfigEdit:Show, GeneratorConfigUnitsChoice
        GeneratorConfigTimingUnits := "Seconds"
        GuiControl, ConfigEdit:Choose, GeneratorConfigUnitsChoice, 1
        GuiControl, ConfigEdit:, GeneratorConfigTimingHint, Waits happen BEFORE the next step. Enter seconds (19 means 19 seconds); LLARS saves milliseconds automatically. Use Run Order to check placement.
    }
    else
    {
        GuiControl, ConfigEdit:Hide, GeneratorConfigUnitsLabel
        GuiControl, ConfigEdit:Hide, GeneratorConfigUnitsChoice
        GuiControl, ConfigEdit:, GeneratorConfigTimingHint, These settings are used by the named action. Return to Run Order to check when each action happens.
    }
	GeneratorConfigEditingFieldCount := definition.Fields.Length()
	Loop, 4
	{
		if (A_Index <= definition.Fields.Length())
		{
			field := definition.Fields[A_Index]
			value := field.Default
			if IsObject(existingValues) && existingValues.HasKey(field.Name)
				value := existingValues[field.Name]
			fieldLabel := field.DisplayName
            if (isTiming && (field.Name = "min" || field.Name = "max"))
            {
                fieldLabel := (field.Name = "min" ? "Minimum (seconds)" : "Maximum (seconds)")
                if (RegExMatch(value, "^-?(?:\d+(?:\.\d+)?|\.\d+)$"))
                {
                    displayed := Generator_FormatTime(value / 1000)
                    if (IsObject(existingValues) && existingValues.HasKey(field.Name))
                        GeneratorConfigEditorTimingExact[field.Name] := {Stored:value, Display:displayed}
                    value := displayed
                }
            }
			GuiControl, ConfigEdit:, % "GeneratorConfigFieldLabel" . A_Index, %fieldLabel%
			GuiControl, ConfigEdit:, % "GeneratorConfigField" . A_Index, %value%
			GuiControl, ConfigEdit:Show, % "GeneratorConfigFieldLabel" . A_Index
			GuiControl, ConfigEdit:Show, % "GeneratorConfigField" . A_Index
		}
		else
		{
			GuiControl, ConfigEdit:Hide, % "GeneratorConfigFieldLabel" . A_Index
			GuiControl, ConfigEdit:Hide, % "GeneratorConfigField" . A_Index
		}
	}
}

Generator_ConfigTimingUnitsChanged()
{
    global GeneratorConfigTypeChoice, GeneratorConfigTypeLookup, GeneratorConfigTimingUnits, GeneratorConfigEditorTimingExact
    GuiControlGet, requested, ConfigEdit:, GeneratorConfigUnitsChoice
    requested := InStr(requested, "Milliseconds") ? "Milliseconds" : "Seconds"
    if (requested = GeneratorConfigTimingUnits)
        return
    GuiControlGet, typeDisplay, ConfigEdit:, GeneratorConfigTypeChoice
    if !GeneratorConfigTypeLookup.HasKey(typeDisplay)
        return
    configType := GeneratorConfigTypeLookup[typeDisplay]
    if (configType != "timing_range" && configType != "timer")
        return
    definition := LLARS_CreatorConfigGet(configType)
    for index, field in definition.Fields
    {
        if (field.Name != "min" && field.Name != "max")
            continue
        controlName := "GeneratorConfigField" . index
        GuiControlGet, value, ConfigEdit:, %controlName%
        if (RegExMatch(value, "^-?(?:\d+(?:\.\d+)?|\.\d+)$"))
        {
            exact := GeneratorConfigEditorTimingExact.HasKey(field.Name) ? GeneratorConfigEditorTimingExact[field.Name] : ""
            unchanged := IsObject(exact) && (value = exact.Display)
            if (unchanged)
                converted := (requested = "Seconds") ? Generator_FormatTime(exact.Stored / 1000) : exact.Stored
            else
            {
                converted := (requested = "Seconds") ? Generator_FormatTime(value / 1000) : Generator_FormatTimingStorage(value * 1000)
                GeneratorConfigEditorTimingExact.Delete(field.Name)
            }
            GuiControl, ConfigEdit:, %controlName%, %converted%
            if (unchanged)
                GeneratorConfigEditorTimingExact[field.Name].Display := converted
        }
        fieldLabel := (field.Name = "min" ? "Minimum" : "Maximum") . (requested = "Seconds" ? " (seconds)" : " (milliseconds)")
        GuiControl, ConfigEdit:, % "GeneratorConfigFieldLabel" . index, %fieldLabel%
    }
    GeneratorConfigTimingUnits := requested
    hint := (requested = "Seconds") ? "Waits happen BEFORE the next step. Enter seconds (19 means 19 seconds); saved Config.ini uses milliseconds automatically." : "Advanced milliseconds: 1000 ms = 1 second; 19000 ms = 19 seconds. Check Run Order before generating."
    GuiControl, ConfigEdit:, GeneratorConfigTimingHint, %hint%
}

Generator_GetConfigEditorFieldValue(index)
{
	global GeneratorConfigField1, GeneratorConfigField2, GeneratorConfigField3, GeneratorConfigField4
	if (index = 1)
		return GeneratorConfigField1
	if (index = 2)
		return GeneratorConfigField2
	if (index = 3)
		return GeneratorConfigField3
	if (index = 4)
		return GeneratorConfigField4
	return ""
}

Generator_ValidateConfigField(field, value, ByRef error)
{
	error := ""
	value := Trim(value)
	if (field.ValueType = "boolean")
	{
		lower := value
		StringLower, lower, lower
		if lower not in true,false
		{
			error := field.DisplayName . " must be true or false."
			return false
		}
	}
	else if (field.ValueType = "number")
	{
		if !RegExMatch(value, "^-?(?:\d+(?:\.\d+)?|\.\d+)$")
		{
			error := field.DisplayName . " must be numeric."
			return false
		}
	}
	else if (field.ValueType = "integer_or_blank")
	{
		if (value != "" && !RegExMatch(value, "^-?\d+$"))
		{
			error := field.DisplayName . " must be a whole number or blank."
			return false
		}
	}
	else if (field.ValueType = "color")
	{
		if !RegExMatch(value, "i)^0x[0-9A-F]{6}$")
		{
			error := field.DisplayName . " must use 0xRRGGBB format."
			return false
		}
	}
	return true
}

Generator_SaveConfigEditor()
{
	global GeneratorConfigSections, GeneratorConfigEditingKey, GeneratorConfigTypeChoice, GeneratorConfigTypeLookup
	global GeneratorConfigSectionName, GeneratorConfigModeChoice, GeneratorConfigDescription, GeneratorConfigEditorHWND
    global GeneratorConfigTimingUnits, GeneratorConfigEditorTimingExact
	Gui, ConfigEdit:Submit, NoHide
	name := Trim(GeneratorConfigSectionName)
	if !Generator_ValidateConfigSectionName(name, nameError)
	{
		MsgBox, 0x40030, LLARS Config Generator, %nameError%
		return
	}
	if !GeneratorConfigTypeLookup.HasKey(GeneratorConfigTypeChoice)
		return
	configType := GeneratorConfigTypeLookup[GeneratorConfigTypeChoice]
	mode := (configType = "coordinate") ? GeneratorConfigModeChoice : ""
	definition := LLARS_CreatorConfigGet(configType, mode)
	if !IsObject(definition)
		return

	key := Generator_NormalizeConfigName(name)
	if (GeneratorConfigEditingKey = "" && GeneratorConfigSections.HasKey(key))
	{
		MsgBox, 0x40030, LLARS Config Generator, A section with that name already exists. Reuse it instead of creating a duplicate.
		return
	}

	values := {}
	for index, field in definition.Fields
	{
		value := Trim(Generator_GetConfigEditorFieldValue(index))
        if ((configType = "timing_range" || configType = "timer") && (field.Name = "min" || field.Name = "max"))
        {
            exact := GeneratorConfigEditorTimingExact.HasKey(field.Name) ? GeneratorConfigEditorTimingExact[field.Name] : ""
            if (IsObject(exact) && value = exact.Display)
                value := exact.Stored
            else if (GeneratorConfigTimingUnits = "Seconds" && RegExMatch(value, "^-?(?:\d+(?:\.\d+)?|\.\d+)$"))
                value := Generator_FormatTimingStorage(value * 1000)
        }
		if !Generator_ValidateConfigField(field, value, fieldError)
		{
			MsgBox, 0x40030, LLARS Config Generator, %fieldError%
			return
		}
		values[field.Name] := value
	}
	if ((configType = "timing_range" || configType = "timer") && values.HasKey("min") && values.HasKey("max") && (values.min + 0) > (values.max + 0))
	{
		MsgBox, 0x40030, LLARS Config Generator, Minimum timing value cannot be greater than maximum timing value.
		return
	}

	if (GeneratorConfigEditingKey != "" && GeneratorConfigSections.HasKey(GeneratorConfigEditingKey))
	{
		old := GeneratorConfigSections[GeneratorConfigEditingKey]
		if (old.HasKey("PreserveKey") && (old.Type != configType || old.Mode != definition.Mode))
		{
			MsgBox, 0x40030, LLARS Config Generator, The saved section's type and Point/Area mode cannot be changed in place because existing values could be lost. Create a new section instead.
			return
		}
		section := {Name:old.Name, Type:configType, Mode:definition.Mode, Values:values, Description:Trim(GeneratorConfigDescription), Source:old.Source, ReadOnly:false, Required:old.Required, Orphan:old.Orphan, RawText:""}
		if old.HasKey("PreserveKey")
			section.PreserveKey := old.PreserveKey
		GeneratorConfigSections[GeneratorConfigEditingKey] := section
	}
	else
	{
		section := {Name:name, Type:configType, Mode:definition.Mode, Values:values, Description:Trim(GeneratorConfigDescription), Source:"manual", ReadOnly:false, Required:false, Orphan:false, RawText:""}
		GeneratorConfigSections[key] := section
	}
	Gui, ConfigEdit:Destroy
	GeneratorConfigEditorHWND := 0
	Generator_ReconcileConfigRequirements(false)
	Generator_RefreshConfigManager()
	Generator_UpdatePreview()
}

Generator_ImportExistingConfig()
{
	global GeneratorConfigSections, GeneratorConfigImportedCount
	Gui, ConfigMgr:+OwnDialogs
	FileSelectFile, configPath, 3, , Select an existing Config.ini to import read-only, Config files (*.ini)
	if (ErrorLevel || configPath = "")
		return
	FileRead, contents, %configPath%
	if ErrorLevel
	{
		MsgBox, 0x40010, LLARS Config Generator, The selected Config.ini could not be read.
		return
	}
	contents := StrReplace(contents, Chr(0xFEFF))
	currentName := ""
	currentRaw := ""
	currentValues := {}
	imported := 0
	skipped := 0
	Loop, Parse, contents, `n, `r
	{
		line := A_LoopField
		trimmed := Trim(line)
		if RegExMatch(trimmed, "^\[(.*)\]$", match)
		{
			if (currentName != "")
			{
				if Generator_StoreImportedConfigSection(currentName, currentRaw, currentValues)
					imported += 1
				else
					skipped += 1
			}
			currentName := Trim(match1)
			currentRaw := "[" . currentName . "]`r`n"
			currentValues := {}
			continue
		}
		if (currentName = "")
			continue
		currentRaw .= line . "`r`n"
		if (trimmed = "" || SubStr(trimmed, 1, 1) = "#" || SubStr(trimmed, 1, 1) = ";")
			continue
		eq := InStr(line, "=")
		if !eq
			continue
		key := Trim(SubStr(line, 1, eq - 1))
		value := Trim(SubStr(line, eq + 1))
		StringLower, key, key
		if (key != "")
			currentValues[key] := value
	}
	if (currentName != "")
	{
		if Generator_StoreImportedConfigSection(currentName, currentRaw, currentValues)
			imported += 1
		else
			skipped += 1
	}
	GeneratorConfigImportedCount += imported
	Generator_ReconcileConfigRequirements(false)
	Generator_RefreshConfigManager()
	Generator_UpdatePreview()
	MsgBox, 0x40040, LLARS Config Generator, % "Imported " . imported . " section(s) read-only. Existing Generator sections skipped: " . skipped . "."
}

Generator_StoreImportedConfigSection(name, rawText, values)
{
	global GeneratorConfigSections
	key := Generator_NormalizeConfigName(name)
	if (key = "" || GeneratorConfigSections.HasKey(key))
		return false
	configType := Generator_InferImportedConfigType(name, values)
	mode := ""
	if (configType = "coordinate")
		mode := (values.HasKey("xmin") || values.HasKey("xmax") || values.HasKey("ymin") || values.HasKey("ymax")) ? "Area" : "Point"
	GeneratorConfigSections[key] := {Name:name, Type:configType, Mode:mode, Values:values, Description:"", Source:"imported", ReadOnly:true, Required:false, Orphan:false, RawText:rawText}
	return true
}

Generator_InferImportedConfigType(name, values)
{
	if values.HasKey("type")
	{
		type := Trim(values["type"])
		StringLower, type, type
		if type in coordinate,hotkey,color,timer
			return type
	}
	if (values.HasKey("min") || values.HasKey("max"))
	{
		lowerName := name
		StringLower, lowerName, lowerName
		if (lowerName = "timer")
			return "timer"
		return "timing_range"
	}
	if values.HasKey("option")
		return "option"
	return "other"
}

Generator_BuildConfigPreview()
{
	global GeneratorConfigSections
	if !Generator_ConfigHasSections()
		return "# No setup file needed for these actions.`r`n# Add an action that needs setup values to create Config.ini.`r`n"

	out := "# Generated by LLARS Script Generator.`r`n# Creator action requirements and section types come from the LLARS Creator catalog.`r`n"
    out .= "# Timing min/max values use MILLISECONDS (1000 = 1 second). A Wait runs BEFORE the next action.`r`n`r`n"
	keyList := Generator_SortedConfigKeys()
	Loop, Parse, keyList, `n, `r
	{
		key := Trim(A_LoopField)
		if (key = "" || !GeneratorConfigSections.HasKey(key))
			continue
		section := GeneratorConfigSections[key]
		if section.ReadOnly
		{
			out .= RTrim(section.RawText, "`r`n") . "`r`n`r`n"
			continue
		}
		if (section.Orphan)
			out .= "# Unreferenced section retained by creator.`r`n"
		if (Trim(section.Description) != "")
		{
			descriptionText := section.Description
			Loop, Parse, descriptionText, `n, `r
				out .= "# " . A_LoopField . "`r`n"
		}
		out .= "[" . section.Name . "]`r`n"
		definition := LLARS_CreatorConfigGet(section.Type, section.Mode)
		if !IsObject(definition)
		{
			out .= "# Unknown managed section type: " . section.Type . "`r`n`r`n"
			continue
		}
		if (definition.TypeLine != "")
			out .= "type=" . definition.TypeLine . "`r`n"
		for _, field in definition.Fields
		{
			value := section.Values.HasKey(field.Name) ? section.Values[field.Name] : field.Default
			out .= field.Name . "=" . value . "`r`n"
		}
		out .= "`r`n"
	}
	return RTrim(out, "`r`n") . "`r`n"
}

Generator_ConfigHasSections()
{
	global GeneratorConfigSections
	for key, section in GeneratorConfigSections
		return true
	return false
}

Generator_ValidateConfigRequirements(ByRef error)
{
	global GeneratorConfigSections
	error := ""
	requirements := Generator_DiscoverConfigRequirements()
	for key, req in requirements
	{
		if (req.Conflict != "")
		{
			error := "Config section " . req.Name . " is referenced as incompatible types (" . req.Conflict . ")."
			return false
		}
		if !GeneratorConfigSections.HasKey(key)
		{
			error := "Required Config.ini section is missing: " . req.Name . "."
			return false
		}
		section := GeneratorConfigSections[key]
		if (!req.Generic && section.Type != req.Type)
		{
			error := "Config section " . req.Name . " must be " . Generator_ConfigDisplayType(req.Type) . ", not " . Generator_ConfigDisplayType(section.Type) . "."
			return false
		}
	}

	for _, section in GeneratorConfigSections
	{
		if section.ReadOnly
			continue
		definition := LLARS_CreatorConfigGet(section.Type, section.Mode)
		if !IsObject(definition)
		{
			error := "Unknown managed Config.ini section type: " . section.Type . "."
			return false
		}
		for _, field in definition.Fields
		{
			value := section.Values.HasKey(field.Name) ? section.Values[field.Name] : field.Default
			if !Generator_ValidateConfigField(field, value, fieldError)
			{
				error := section.Name . ": " . fieldError
				return false
			}
		}
		if ((section.Type = "timing_range" || section.Type = "timer") && section.Values.HasKey("min") && section.Values.HasKey("max") && (section.Values.min + 0) > (section.Values.max + 0))
		{
			error := section.Name . ": minimum timing value cannot be greater than maximum timing value."
			return false
		}
	}
	return true
}


; Uses the exact runtime capability scanner on a transient, fully-rendered Config.ini.
; This is a shared Config API include, not a second Generator capability model.
; A private temporary INI is necessary because the runtime scanner accepts file paths.
Generator_ScanGeneratedCapabilities(ByRef error)
{
	error := ""
	if !Generator_ConfigHasSections()
		return LLARS_ConfigCapabilityScan("", "", false)

	tempPath := A_Temp . "\LLARS_Generator_Capabilities_" . DllCall("GetCurrentProcessId", "UInt") . ".ini"
	if FileExist(tempPath)
	{
		error := "A previous capability preview file is still present; no file was overwritten."
		return ""
	}

	; Windows IniRead recognizes UTF-16 BOM. UTF-8 BOM can mask the first section.
	file := FileOpen(tempPath, "w", "UTF-16")
	if !IsObject(file)
	{
		error := "Unable to create the temporary capability preview file."
		return ""
	}
	file.Write(Generator_BuildConfigPreview())
	file.Close()
	if !FileExist(tempPath)
	{
		error := "Unable to materialize the Config.ini capability preview."
		return ""
	}
	caps := LLARS_ConfigCapabilityScan(tempPath, "", false)
	FileDelete, %tempPath%
	if FileExist(tempPath)
	{
		error := "Unable to remove the temporary capability preview file."
		return ""
	}
	return caps
}

Generator_CapabilityFlagText(required)
{
	return required ? "Required" : "Not Required"
}

Generator_CapabilitySummary(caps)
{
	if !IsObject(caps)
		return "Setup preview unavailable"
	return "Hotkeys: " . Generator_CapabilityFlagText(caps.Hotkeys) . " | Coordinates: " . Generator_CapabilityFlagText(caps.Coordinates)
		. "`nColors: " . Generator_CapabilityFlagText(caps.Colors) . " | Timer: " . Generator_CapabilityFlagText(caps.Timer)
		. " | Script Config: " . Generator_CapabilityFlagText(caps.ScriptConfig)
}

Generator_CapabilityDetail(caps)
{
	if !IsObject(caps)
		return "Setup preview unavailable."
	out := "Hotkeys: " . Generator_CapabilityFlagText(caps.Hotkeys)
	out .= "`nCoordinates: " . Generator_CapabilityFlagText(caps.Coordinates)
	out .= "`nColors: " . Generator_CapabilityFlagText(caps.Colors)
	out .= "`nTimer: " . Generator_CapabilityFlagText(caps.Timer)
	out .= "`nScript Config: " . Generator_CapabilityFlagText(caps.ScriptConfig)
	return out
}

Generator_CapabilityParity(expected, actual, ByRef error)
{
	error := ""
	if !IsObject(expected) || !IsObject(actual)
	{
		error := "A capability scan was unavailable."
		return false
	}
	fields := ["Disabled", "ConfigExists", "RequiresLocalConfig", "Hotkeys", "Coordinates", "Colors", "Timer", "ScriptConfig", "SetupType", "SetupText"]
	for _, field in fields
	{
		if (expected[field] != actual[field])
		{
			error := field . " differs between the Generator preview and runtime config scan."
			return false
		}
	}
	return true
}

Generator_RefreshSetupRequirements()
{
	global GeneratorCapabilitySnapshot, GeneratorCapabilityError
	GeneratorCapabilitySnapshot := Generator_ScanGeneratedCapabilities(GeneratorCapabilityError)
	summary := (GeneratorCapabilityError != "") ? "Setup preview unavailable: " . GeneratorCapabilityError : Generator_CapabilitySummary(GeneratorCapabilitySnapshot)
	GuiControl, Sequence:, GeneratorSequenceCapabilitySummary, %summary%
}

Generator_ShowSetupRequirements()
{
    global GeneratorCapabilitySnapshot, GeneratorCapabilityError, GeneratorRequirementsText
    Generator_RefreshSetupRequirements()
    if (GeneratorCapabilityError != "")
        detail := "LLARS could not check the generated Setup requirements yet. Review your named values and run Check Script Now again.`n`n" . GeneratorCapabilityError
    else
    {
        detail := "These are the Setup categories your current script uses (Required means the script needs that category):`n`n"
        detail .= Generator_CapabilityDetail(GeneratorCapabilitySnapshot)
        detail .= "`n`nNEXT: Open Edit Setup Values to add missing coordinates, colors, keys or waits. Then choose Check Script Now in Creator Studio."
        detail .= "`n`nThis preview checks required categories, not whether RuneScape will successfully perform the actions."
    }
    Gui, Requirements:Destroy
    Gui, Requirements:New, +OwnDialogs +AlwaysOnTop +OwnerSequence +LabelGeneratorRequirements
    LLARS_VisualPrepare("Requirements", 11)
    LLARS_VisualBanner("Requirements", 680, 96)
    LLARS_VisualCard("Requirements", 16, 109, 648, 380)
    Gui, Requirements:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, Requirements:Add, Text, x24 y19 w632 h34 Center BackgroundTrans, WHAT DOES MY SCRIPT NEED?
    Gui, Requirements:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, Requirements:Add, Text, x22 y59 w636 h25 Center BackgroundTrans, Required setup, in plain English
    Gui, Requirements:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, Requirements:Add, Edit, x36 y131 w608 h279 ReadOnly +Wrap +VScroll -Tabstop vGeneratorRequirementsText, %detail%
    Gui, Requirements:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, Requirements:Add, Button, x36 y433 w295 h40 gGeneratorRequirementsEdit, Edit Setup Values
    Gui, Requirements:Add, Button, x346 y433 w298 h40 gGeneratorRequirementsClose, Close
    Gui, Requirements:Show, w680 h507, LLARS - What Do I Need?
    LLARS_VisualFinish("Requirements")
}


; ================================================================
; |     CREATOR PREFLIGHT     -     CREATOR PREFLIGHT            |
; ================================================================
; This is a pre-write validation of the Generator-owned model, not a parser
; for arbitrary Custom AHK. Shared validators and the authoritative Creator
; catalog remain the contracts for API, config, and capability correctness.
Generator_PreflightAdd(ByRef report, severity, code, message)
{
	report.Issues.Push({Severity:severity, Code:code, Text:message})
	if (severity = "Error")
		report.Errors += 1
	else if (severity = "Warning")
		report.Warnings += 1
	else
		report.Info += 1
}

Generator_RunCreatorPreflight(checkDestination := true)
{
	global GeneratorSequence, GeneratorConfigSections, GeneratorScriptName, GeneratorSequenceOutputParent, GeneratorSequenceFamily
	global GeneratorCapabilitySnapshot, GeneratorCapabilityError
    global GeneratorOpenProjectPath, GeneratorOpenProjectSource, GeneratorOpenProjectHash, GeneratorOpenConfigHash
	report := {Errors:0, Warnings:0, Info:0, Issues:[]}
    if (GeneratorOpenProjectPath != "" && checkDestination)
    {
        checkDestination := false
        if (Generator_ProjectFileHash(GeneratorOpenProjectSource) != GeneratorOpenProjectHash)
            Generator_PreflightAdd(report, "Error", "EXTERNAL_SOURCE", "The saved AHK changed outside Sequence Builder. Reopen after reviewing manual edits.")
    }

	if (checkDestination && !Generator_ValidateSequenceDestination(GeneratorScriptName, GeneratorSequenceOutputParent, dest, destAHK, identityError))
		Generator_PreflightAdd(report, "Error", "IDENTITY", identityError)

	if !IsObject(GeneratorSequence) || GeneratorSequence.Length() = 0
		Generator_PreflightAdd(report, "Error", "EMPTY_SEQUENCE", "Add at least one Creator action before generating.")
	else
	{
		Generator_PreflightValidateActions(report)
        Generator_PreflightTimingClarity(report)
		Generator_PreflightValidateFlow(report)
		if !Generator_SequenceHasTiming()
			Generator_PreflightAdd(report, "Error", "MISSING_TIMING", "The RunCount scaffold needs at least one LLARS timing action.")
		runtimeModel := Generator_BuildRuntimeModel()
		if (!runtimeModel.Emit)
			Generator_PreflightAdd(report, "Warning", "PARTIAL_RUNTIME_ESTIMATE", "Runtime estimate will use the existing source parser. " . runtimeModel.Reason)
	}

	Generator_ValidateBankingFamily(report)
	if !Generator_ValidateCreatorDetails(detailError)
		Generator_PreflightAdd(report, "Error", "SCRIPT_METADATA", detailError)
	if (checkDestination && IsObject(GeneratorSequence) && GeneratorSequence.Length() && Generator_ValidateSequenceDestination(GeneratorScriptName, GeneratorSequenceOutputParent, proposedDest, proposedAHK, proposedError))
	{
		if !Generator_ValidateRegistryTarget(proposedDest, GeneratorScriptName, registryError)
			Generator_PreflightAdd(report, "Error", "SELECTOR_REGISTRY", registryError)
	}
	if !Generator_ValidateConfigRequirements(configError)
		Generator_PreflightAdd(report, "Error", "CONFIG", configError)
	for key, section in GeneratorConfigSections
	{
		if (Generator_NormalizeConfigName(section.Name) != key)
			Generator_PreflightAdd(report, "Error", "CONFIG_NAME", "Config section " . section.Name . " has a mismatched normalized key.")
		if !Generator_ValidateConfigSectionName(section.Name, sectionError)
			Generator_PreflightAdd(report, "Error", "CONFIG_NAME", sectionError)
		if section.ReadOnly
			Generator_PreflightAdd(report, "Info", "IMPORTED_CONFIG", "Imported [" . section.Name . "] is preserved read-only; its arbitrary existing values are not fully validated.")
		if section.Orphan
			Generator_PreflightAdd(report, "Info", "ORPHAN_CONFIG", "Unreferenced [" . section.Name . "] is retained by choice.")
	}
	if (report.Errors = 0)
	{
		caps := Generator_ScanGeneratedCapabilities(scanError)
		if (scanError != "" || !IsObject(caps))
			Generator_PreflightAdd(report, "Error", "CAPABILITY_SCAN", "Shared Setup scanner could not validate the generated config: " . scanError)
	}

	; Match the actual source scaffold rather than reimplementing its include chain.
	scaffold := A_ScriptDir . "\RunCount\Basic Loop\Basic Loop Script Template.ahk"
	if !FileExist(scaffold)
		Generator_PreflightAdd(report, "Error", "SCAFFOLD", "Basic Loop template is missing.")
	else
	{
		FileRead, sourceText, %scaffold%
		if (ErrorLevel || Generator_InjectEditableBlock(sourceText, "Run(ctx)`r`n{`r`n}`r`n", injectError) = "")
			Generator_PreflightAdd(report, "Error", "DEPENDENCY_CLOSURE", "The required editable scaffold markers are unavailable: " . injectError)
	}
	return report
}

Generator_PreflightTimingClarity(ByRef report)
{
    global GeneratorSequence, GeneratorConfigSections
    for index, node in GeneratorSequence
    {
        if (node.Kind != "api" || !Generator_IsConfiguredWait(node) || !node.Values.HasKey("section"))
            continue
        name := node.Values.section
        key := Generator_NormalizeConfigName(name)
        if !GeneratorConfigSections.HasKey(key)
            continue
        section := GeneratorConfigSections[key]
        if !IsObject(section.Values) || !section.Values.HasKey("max")
            continue
        upper := section.Values.max
        if !RegExMatch(upper, "^-?(?:\d+(?:\.\d+)?|\.\d+)$")
            continue
        if (InStr(name, "short", false) && upper >= 5000)
            Generator_PreflightAdd(report, "Warning", "MISLEADING_WAIT_NAME", "Item " . index . ": [" . name . "] says short but lasts up to " . Generator_FormatTime(upper/1000) . " seconds. Review its position before the next action.")
        nextLabel := Generator_RunOrderNextAction(index)
        if (upper >= 15000 && InStr(nextLabel, "Press key ") = 1)
            Generator_PreflightAdd(report, "Warning", "WAIT_BEFORE_KEY", "Item " . index . ": " . Generator_TimingRangeLabel(name) . " passes BEFORE " . nextLabel . ". Read Run Order to confirm this is intended.")
    }
}

Generator_PreflightValidateActions(ByRef report)
{
	global GeneratorSequence
	hasStatus := false
	hasInput := false
	hasCustom := false
	for index, node in GeneratorSequence
	{
		if !IsObject(node) || !node.HasKey("Kind")
		{
			Generator_PreflightAdd(report, "Error", "ACTION_MODEL", "Item " . index . " is not a recognized action model.")
			continue
		}
		if (node.Kind = "custom")
		{
			hasCustom := true
			if !node.HasKey("Code") || Trim(node.Code) = ""
				Generator_PreflightAdd(report, "Error", "EMPTY_CUSTOM", "Custom AHK item " . index . " contains no code.")
			Generator_PreflightAdd(report, "Warning", "CUSTOM_UNVERIFIED", "Custom AHK item " . index . " cannot be checked for API signatures, dependencies, pause safety, or syntax.")
			continue
		}
		if (node.Kind = "flow")
			continue
		if (node.Kind != "api" && node.Kind != "condition" && node.Kind != "value")
		{
			Generator_PreflightAdd(report, "Error", "UNKNOWN_ACTION", "Item " . index . " has unknown kind " . node.Kind . ".")
			continue
		}
		entry := LLARS_CreatorAPIGet(node.Function)
		if !IsObject(entry) || !entry.GeneratorSafe || entry.Classification = "Framework Internal"
		{
			Generator_PreflightAdd(report, "Error", "UNKNOWN_API", "Item " . index . " references an unknown or non-Generator Creator API: " . node.Function . ".")
			continue
		}
		mode := Generator_ActionMode(entry)
		if ((node.Kind = "api" && mode != "statement") || (node.Kind != "api" && node.Kind != mode))
			Generator_PreflightAdd(report, "Error", "API_MODE", "Item " . index . " has a result/condition mode incompatible with " . entry.Name . ".")
		if !IsObject(node.Values)
		{
			Generator_PreflightAdd(report, "Error", "API_ARGUMENTS", "Item " . index . " is missing its argument values.")
			continue
		}
		if (entry.Parameters.Length() > 8)
			Generator_PreflightAdd(report, "Error", "API_ARITY", "Item " . index . " exceeds the supported editor argument count.")
		paramNames := {}
		for _, param in entry.Parameters
		{
			paramNames[param.Name] := true
			value := node.Values.HasKey(param.Name) ? Trim(node.Values[param.Name]) : (param.Required ? "" : Generator_SuggestParamValue(param))
			if (param.Required && value = "")
				Generator_PreflightAdd(report, "Error", "API_REQUIRED", "Item " . index . ": " . param.Name . " is required.")
			else if !Generator_ValidateParamValue(param, value, paramError)
				Generator_PreflightAdd(report, "Error", "API_TYPE", "Item " . index . ": " . paramError)
		}
		for paramName, value in node.Values
		{
			if !paramNames.HasKey(paramName)
				Generator_PreflightAdd(report, "Error", "API_ARITY", "Item " . index . " has an unknown argument " . paramName . ".")
		}
		if (node.Kind = "value")
		{
			if !RegExMatch(node.ResultVariable, "^[A-Za-z_][A-Za-z0-9_]*$")
				Generator_PreflightAdd(report, "Error", "RESULT_VARIABLE", "Item " . index . " needs a valid result variable.")
		}
        if (entry.Category = "Status" || (node.HasKey("ShowProgress") && node.ShowProgress))
            hasStatus := true
		if entry.PerformsInput
			hasInput := true
	}
	if !hasStatus
		Generator_PreflightAdd(report, "Info", "NO_STATUS", "No Creator Status action is present; consider adding a status message.")
	if !hasInput
		Generator_PreflightAdd(report, "Warning", "NO_INPUT", "No catalogued pause-aware input action is present; inspect any Custom AHK for safe input behavior.")
}

Generator_PreflightValidateFlow(ByRef report)
{
	global GeneratorSequence
	stack := []
	for index, node in GeneratorSequence
	{
		if !IsObject(node) || !node.HasKey("Kind")
			continue
		if (node.Kind = "api" || node.Kind = "value" || node.Kind = "condition" || node.Kind = "custom")
		{
			for level, frame in stack
			{
				frame.Items += 1
				if (node.Kind = "api" || node.Kind = "condition" || node.Kind = "value")
				{
					entry := LLARS_CreatorAPIGet(node.Function)
					if IsObject(entry) && entry.Category = "Timing"
						frame.Timing += 1
				}
				stack[level] := frame
			}
		}
		if (node.Kind = "condition")
			stack.Push({Type:"if", Index:index, Items:0, Timing:0})
		else if (node.Kind = "flow")
		{
			if (node.FlowType = "repeat_n" || node.FlowType = "repeat_forever")
			{
				if (node.FlowType = "repeat_n" && (!RegExMatch(node.Count, "^\d+$") || node.Count < 1))
					Generator_PreflightAdd(report, "Error", "LOOP_COUNT", "Repeat count at item " . index . " must be a positive integer.")
				stack.Push({Type:"loop", Index:index, Items:0, Timing:0})
			}
			else if (node.FlowType = "else")
			{
				if (stack.Length() = 0 || stack[stack.Length()].Type != "if")
					Generator_PreflightAdd(report, "Error", "ELSE", "Else at item " . index . " has no unmatched condition.")
				else
				{
					frame := stack[stack.Length()]
					if (frame.Items = 0)
						Generator_PreflightAdd(report, "Error", "EMPTY_BRANCH", "If at item " . frame.Index . " has an empty branch before Else.")
					frame.Type := "else"
					frame.Items := 0
					stack[stack.Length()] := frame
				}
			}
			else if (node.FlowType = "end_block")
			{
				if (stack.Length() = 0)
					Generator_PreflightAdd(report, "Error", "END_BLOCK", "End Block at item " . index . " has no matching opener.")
				else
				{
					frame := stack.Pop()
					if (frame.Items = 0)
						Generator_PreflightAdd(report, "Error", "EMPTY_BRANCH", "Block starting at item " . frame.Index . " has no action in its " . frame.Type . " branch.")
					if (frame.Type = "loop" && frame.Timing = 0)
						Generator_PreflightAdd(report, "Warning", "LOOP_NO_DELAY", "Repeat block at item " . frame.Index . " has no catalogued Timing action.")
				}
			}
			else if (node.FlowType = "break" || node.FlowType = "continue")
			{
				insideLoop := false
				for _, frame in stack
				{
					if (frame.Type = "loop")
						insideLoop := true
				}
				if !insideLoop
					Generator_PreflightAdd(report, "Error", "LOOP_CONTROL", "Item " . index . " uses " . node.FlowType . " outside a loop.")
				if (index < GeneratorSequence.Length())
				{
					nextNode := GeneratorSequence[index + 1]
					if IsObject(nextNode) && (nextNode.Kind != "flow" || (nextNode.FlowType != "end_block" && nextNode.FlowType != "else"))
						Generator_PreflightAdd(report, "Warning", "UNREACHABLE", "An action following unconditional " . node.FlowType . " at item " . index . " may be unreachable.")
				}
			}
			else
					Generator_PreflightAdd(report, "Error", "UNKNOWN_FLOW", "Unknown flow control at item " . index . ".")
		}
	}
	for _, frame in stack
		Generator_PreflightAdd(report, "Error", "UNCLOSED_BLOCK", "Block opened at item " . frame.Index . " has no End Block.")
}

Generator_PreflightFormat(report, maxLines := 0)
{
	out := ""
	shown := 0
	for _, severity in ["Error", "Warning", "Info"]
	{
		for _, item in report.Issues
		{
			if (item.Severity != severity)
				continue
			if (maxLines > 0 && shown >= maxLines)
				return out . "... additional issues are available in View Details."
			out .= item.Severity . ": " . item.Text . "`r`n"
			shown += 1
		}
	}
	return (out = "") ? "Your steps are ready for the next check. No problems found." : RTrim(out, "`r`n")
}

Generator_DisplayCreatorPreflight(report)
{
	global GeneratorPreflightReport, GeneratorSequenceHWND
	GeneratorPreflightReport := report
	if !(GeneratorSequenceHWND && WinExist("ahk_id " . GeneratorSequenceHWND))
		return
	state := report.Errors ? "Please fix the errors below before saving" : (report.Warnings ? "Review suggested - you can still save" : "Ready")
	summary := state . "  |  Errors: " . report.Errors . "  Warnings: " . report.Warnings . "  Info: " . report.Info
	GuiControl, Sequence:, GeneratorPreflightSummary, %summary%
	text := Generator_PreflightFormat(report, 7)
	GuiControl, Sequence:, GeneratorPreflightDetails, %text%
}

Generator_RefreshCreatorPreflight()
{
    report := Generator_RunCreatorPreflight(true)
    Generator_DisplayCreatorPreflight(report)
    Generator_UpdateReviewSummary(report)
}

Generator_ShowPreflightDetails()
{
	global GeneratorPreflightReport
	report := Generator_RunCreatorPreflight(true)
	Generator_DisplayCreatorPreflight(report)
	text := Generator_PreflightFormat(report)
	MsgBox, 0x40040, LLARS Script Check, % "Errors: " . report.Errors . " | Warnings: " . report.Warnings . " | Info: " . report.Info . "`n`n" . text
}

Generator_CreateSequenceScript()
{
	global GeneratorScriptName, GeneratorSequenceOutputParent, GeneratorSequence
    global GeneratorSequenceFamily, GeneratorSequenceFamilyParents, GeneratorScriptsRoot, GeneratorMESRoot
	global GeneratorCreatorCategory, GeneratorCreatorDifficulty, GeneratorCreatorAuthor, GeneratorRegisterSelector

    ; The Builder name is authoritative while it is open. Commit it BEFORE
    ; submitting the main GUI, whose Edit may still contain an older name.
    Generator_SyncScriptNameToMain()
	Gui, 1:Submit, NoHide
	Generator_ReconcileConfigRequirements(false)
	preflight := Generator_RunCreatorPreflight(true)
	Generator_DisplayCreatorPreflight(preflight)
	if (preflight.Errors > 0)
	{
        GuiControl, Sequence:Choose, GeneratorSequencePage, 2
		MsgBox, 0x40030, LLARS Script Check, % "Creation blocked: " . preflight.Errors . " error(s).`n`n" . Generator_PreflightFormat(preflight, 14) . "`n`nOpen Check & Save and fix the errors shown there."
		return
	}
	; Pre-save preview must be a successful invocation of the runtime scanner.
	expectedCapabilities := Generator_ScanGeneratedCapabilities(capabilityError)
	if (capabilityError != "")
	{
		MsgBox, 0x40030, LLARS Sequence Builder, % "Cannot verify Setup requirements: " . capabilityError
		return
	}
    ; Final save step is deliberate and cancellable; do not create any files
    ; or adopt an earlier choice before the creator selects a destination.
    outputRoot := GeneratorSequenceFamily = "MES" ? GeneratorMESRoot : GeneratorScriptsRoot
    Gui, Sequence:+OwnDialogs
    FileSelectFolder, finalParent, *%GeneratorSequenceOutputParent%, 3, Final step: choose a folder for your LLARS script
    if (ErrorLevel || finalParent = "")
        return
    if !Generator_IsInsideRoot(finalParent, outputRoot)
    {
        MsgBox, 0x40030, LLARS Sequence Builder, Choose a folder inside the selected Standard or MES script root.
        return
    }
    GeneratorSequenceOutputParent := RTrim(finalParent, "\")
    GeneratorSequenceFamilyParents[GeneratorSequenceFamily] := GeneratorSequenceOutputParent
	if !Generator_ValidateSequenceDestination(GeneratorScriptName, GeneratorSequenceOutputParent, destination, destinationAHK, validationError)
	{
		MsgBox, 0x40030, LLARS Sequence Builder, %validationError%
		return
	}

	; Final summary uses the same preflight, derived capabilities, timing model and
	; target identity as the actual file writer. No destination exists yet.
	summary := "Script: " . GeneratorScriptName . "`nFamily: " . GeneratorSequenceFamily
	summary .= "`nCategory: " . GeneratorCreatorCategory . "`nDifficulty: " . GeneratorCreatorDifficulty . "`nDescription: " . GeneratorCreatorDescription . "`nAuthor: " . (GeneratorCreatorAuthor = "" ? "Not specified" : GeneratorCreatorAuthor)
	summary .= "`nActions: " . GeneratorSequence.Length() . "`n" . Generator_CapabilitySummary(expectedCapabilities)
	summary .= "`nPreflight: " . preflight.Warnings . " warning(s), " . preflight.Info . " info item(s)`n`nFiles to create:`n" . destinationAHK
	summary .= Generator_ConfigHasSections() ? "`n" . destination . "\Config.ini" : "`n(No local Config.ini required)"
	summary .= "`nEditable Creator project record: " . destination . "\Creator Project.llars"
	summary .= "`nShow in Launcher: " . (GeneratorRegisterSelector ? "Yes (reopen Launcher after creation)" : "No (change in Script Information)")
	summary .= "`nRuntime metadata: " . (Generator_BuildRuntimeModel().Emit ? "Modeled" : "Parser fallback")
	summary .= "`n`nCreate these files now? Existing destinations will not be overwritten."
	MsgBox, 0x40024, LLARS Pre-Generation Summary, %summary%
	IfMsgBox, No
		return

	sourceFolder := A_ScriptDir . "\RunCount\Basic Loop"
	sourceAHK := sourceFolder . "\Basic Loop Script Template.ahk"
	if !FileExist(sourceAHK)
	{
		MsgBox, 0x40010, LLARS Sequence Builder, The Basic Loop scaffold is missing from the Templates folder.
		return
	}

	FileRead, templateText, %sourceAHK%
	if (ErrorLevel)
	{
		MsgBox, 0x40010, LLARS Sequence Builder, The Basic Loop scaffold could not be read.
		return
	}
	block := Generator_BuildEditableBlock()
	generatedText := Generator_InjectEditableBlock(templateText, block, injectError)
	if (generatedText = "")
	{
		MsgBox, 0x40010, LLARS Sequence Builder, %injectError%
		return
	}

	; Creator identity is readable in ordinary AHK without requiring the GUI.
	generatedText := "; Creator: " . GeneratorScriptName . " | " . GeneratorCreatorCategory . " | " . GeneratorCreatorDifficulty . "`r`n; Description: " . GeneratorCreatorDescription . "`r`n" . generatedText
	if (GeneratorCreatorAuthor != "")
		generatedText := "; Author: " . GeneratorCreatorAuthor . "`r`n" . generatedText
    generatedText := Generator_ApplyApplicationTarget(generatedText)

	; Atomic Windows CreateDirectoryW fails if another creator wins a race.
	; Never adopt or delete a directory that this creation did not own.
	if !DllCall("CreateDirectoryW", "WStr", destination, "Ptr", 0)
	{
		MsgBox, 0x40010, LLARS Sequence Builder, The destination already exists or could not be created. No existing files were changed.
		return
	}
	FileAppend, %generatedText%, %destinationAHK%, UTF-8
	if (ErrorLevel)
	{
		FileRemoveDir, %destination%, 1
		MsgBox, 0x40010, LLARS Sequence Builder, The generated script could not be written.
		return
	}
	configPath := destination . "\Config.ini"
	if Generator_ConfigHasSections()
	{
		configText := Generator_BuildConfigPreview()
		FileAppend, %configText%, %configPath%, UTF-16
		if (ErrorLevel)
		{
			FileRemoveDir, %destination%, 1
			MsgBox, 0x40010, LLARS Sequence Builder, The generated Config.ini could not be written.
			return
		}
		configResult := "Generated Config.ini: " . configPath
	}
	else
		configResult := "No script-local Config.ini is required by this sequence."

	; Verify the actual saved script/config pair, including Config.ini presence,
	; against the preview before reporting creation as successful.
	actualCapabilities := LLARS_ConfigCapabilityScan(configPath, destinationAHK)
	if !Generator_CapabilityParity(expectedCapabilities, actualCapabilities, parityError)
	{
		FileRemoveDir, %destination%, 1
		MsgBox, 0x40010, LLARS Sequence Builder, % "Generated Setup requirements did not match the preview; created files were rolled back.`n`n" . parityError
		return
	}

	; The saved source must still have the editable RunCount scaffold and
	; matching generated runtime metadata before being announced or registered.
	FileRead, verifiedText, %destinationAHK%
	if (ErrorLevel || !InStr(verifiedText, "; SCRIPT_EDIT_BEGIN_4C4C415253") || !InStr(verifiedText, "; SCRIPT_EDIT_END_4C4C415253") || !InStr(verifiedText, block))
	{
		FileRemoveDir, %destination%, 1
		MsgBox, 0x40010, LLARS Sequence Builder, Post-generation AHK scaffold verification failed. Created files were rolled back.
		return
	}
	projectPath := destination . "\Creator Project.llars"
	if !Generator_WriteCreatorProject(projectPath, destinationAHK, configPath, projectError)
	{
		FileRemoveDir, %destination%, 1
		MsgBox, 0x40010, LLARS Sequence Builder, % "Could not save editable Creator project; new script was rolled back. " . projectError
		return
	}
    if !Generator_WriteInstructionsDraft(destination, GeneratorScriptName, "Guided Builder")
    {
        FileRemoveDir, %destination%, 1
        MsgBox, 0x40010, LLARS Sequence Builder, Could not create the editable instructions draft. Creation was rolled back.
        return
    }
	if !Generator_RegisterCreatedScript(destination, GeneratorScriptName, registryError)
	{
		FileRemoveDir, %destination%, 1
		MsgBox, 0x40010, LLARS Sequence Builder, % "Selector registration failed; generated files were rolled back.`n`n" . registryError
		return
	}
	Generator_ShowCreatedOptions(destination, destinationAHK)
}

Generator_ValidateSequenceDestination(ByRef scriptName, ByRef outputParent, ByRef destination, ByRef destinationAHK, ByRef error)
{
	global GeneratorScriptsRoot, GeneratorMESRoot, GeneratorSequenceFamily
	error := ""
	root := GeneratorSequenceFamily = "MES" ? GeneratorMESRoot : GeneratorScriptsRoot
	if (GeneratorSequenceFamily != "Normal" && GeneratorSequenceFamily != "MES")
	{
		error := "Select the Normal or MES script family."
		return false
	}
	scriptName := Trim(scriptName)
	outputParent := RTrim(outputParent, "\")
	if (scriptName = "")
	{
		error := "Enter a script name in the main Script Generator window first."
		return false
	}
	if RegExMatch(scriptName, "[\\/:*?""<>|]")
	{
		error := "The script name contains a character Windows cannot use in a file or folder name."
		return false
	}
	if RegExMatch(scriptName, "[\. ]$")
	{
		error := "The script name cannot end with a period or space."
		return false
	}
	reservedName := scriptName
	StringUpper, reservedName, reservedName
	if RegExMatch(reservedName, "^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\..*)?$") || scriptName = "." || scriptName = ".."
	{
		error := "Choose a different script name."
		return false
	}
	if !FileExist(outputParent)
	{
		error := "The selected output folder no longer exists."
		return false
	}
	if !Generator_IsInsideRoot(outputParent, root)
	{
		error := "Choose an output folder inside the selected " . GeneratorSequenceFamily . " script family."
		return false
	}
	destination := outputParent . "\" . scriptName
	destinationAHK := destination . "\" . scriptName . ".ahk"
	if FileExist(destination)
	{
		error := "A folder with that script name already exists in the selected location."
		return false
	}
	return true
}

Generator_InjectEditableBlock(templateText, block, ByRef error)
{
	error := ""
	beginMarker := "; SCRIPT_EDIT_BEGIN_4C4C415253"
	endMarker := "; SCRIPT_EDIT_END_4C4C415253"
	beginPos := InStr(templateText, beginMarker)
	endPos := InStr(templateText, endMarker, false, beginPos + StrLen(beginMarker))
	if (!beginPos || !endPos || endPos <= beginPos)
	{
		error := "The Basic Loop scaffold does not contain the expected editable markers."
		return ""
	}
	prefix := SubStr(templateText, 1, beginPos - 1)
	suffix := SubStr(templateText, endPos + StrLen(endMarker))
	replacement := beginMarker . "`r`n; ================================================================`r`n`r`n" . block . "`r`n; ================================================================`r`n" . endMarker
	return prefix . replacement . suffix
}

; Loads the shared Config scanner and authoritative Creator metadata only.
; Gameplay runtime/input modules are not loaded into this standalone tool.
#Include %A_ScriptDir%\..\Core\LLARS_Config.ahk
#Include %A_ScriptDir%\..\Core\LLARS_CreatorCatalog.ahk



; ================================================================
; |     GENERATED RUNTIME METADATA     -     RUNCOUNT MODEL      |
; ================================================================
; Models only deterministic timing contributions. Unknown custom branches,
; unbounded loops, and unknown probabilities deliberately use the unchanged
; LLARS source parser rather than creating a misleading metadata total.
Generator_RuntimeEmpty()
{
	return {Entries:[], Fallback:false, Reason:""}
}

Generator_RuntimeAdd(ByRef model, kind, section, scope, final, count)
{
	for index, item in model.Entries
	{
		if (item.Kind = kind && item.Section = section && item.Scope = scope && item.Final = final)
		{
			model.Entries[index].Count += count
			return
		}
	}
	model.Entries.Push({Kind:kind, Section:section, Scope:scope, Final:final, Count:count})
}

Generator_RuntimeMerge(ByRef destination, source, multiplier := 1)
{
	for _, item in source.Entries
		Generator_RuntimeAdd(destination, item.Kind, item.Section, item.Scope, item.Final, item.Count * multiplier)
}

Generator_RuntimeEqual(left, right)
{
	if (left.Entries.Length() != right.Entries.Length())
		return false
	for _, a in left.Entries
	{
		found := false
		for _, b in right.Entries
		{
			if (a.Kind = b.Kind && a.Section = b.Section && a.Scope = b.Scope && a.Final = b.Final && a.Count = b.Count)
				found := true
		}
		if !found
			return false
	}
	return true
}

; Locates the matching End Block and optional Else, respecting nested blocks.
Generator_RuntimeFindBlock(start, last, ByRef closing, ByRef alternative)
{
	global GeneratorSequence
	closing := 0
	alternative := 0
	depth := 0
	i := start + 1
	while (i <= last)
	{
		node := GeneratorSequence[i]
		if (node.Kind = "condition" || (node.Kind = "flow" && (node.FlowType = "repeat_n" || node.FlowType = "repeat_forever")))
			depth += 1
		else if (node.Kind = "flow" && node.FlowType = "end_block")
		{
			if (depth = 0)
			{
				closing := i
				return true
			}
			depth -= 1
		}
		else if (node.Kind = "flow" && node.FlowType = "else" && depth = 0)
			alternative := i
		i += 1
	}
	return false
}

Generator_RuntimeAnalyze(first, last)
{
	global GeneratorSequence
	result := Generator_RuntimeEmpty()
	i := first
	while (i <= last)
	{
		node := GeneratorSequence[i]
		if (node.Kind = "custom")
		{
			result.Fallback := true
			result.Reason := "Custom AHK cannot be fully validated or timed."
			return result
		}
		if (node.Kind = "condition" || (node.Kind = "flow" && (node.FlowType = "repeat_n" || node.FlowType = "repeat_forever")))
		{
			if !Generator_RuntimeFindBlock(i, last, closing, alternative)
			{
				result.Fallback := true
				result.Reason := "An incomplete flow block cannot be timed."
				return result
			}
			if (node.Kind = "condition")
			{
				thenLast := alternative ? alternative - 1 : closing - 1
				thenModel := Generator_RuntimeAnalyze(i + 1, thenLast)
				elseModel := alternative ? Generator_RuntimeAnalyze(alternative + 1, closing - 1) : Generator_RuntimeEmpty()
				if (thenModel.Fallback || elseModel.Fallback || !Generator_RuntimeEqual(thenModel, elseModel))
				{
					result.Fallback := true
					result.Reason := "Conditional timing paths differ or depend on unknown branch probability."
					return result
				}
				; Identical branch timing is unconditional regardless of branch probability.
				Generator_RuntimeMerge(result, thenModel)
			}
			else
			{
				if (node.FlowType = "repeat_forever")
				{
					result.Fallback := true
					result.Reason := "Unbounded Repeat Forever has no finite per-loop timing model."
					return result
				}
				if !RegExMatch(node.Count, "^\d+$") || (node.Count + 0 < 1)
				{
					result.Fallback := true
					result.Reason := "Repeat count must be a positive integer."
					return result
				}
				child := Generator_RuntimeAnalyze(i + 1, closing - 1)
				if child.Fallback
					return child
				Generator_RuntimeMerge(result, child, node.Count + 0)
			}
			i := closing + 1
			continue
		}
		if (node.Kind = "flow")
		{
			; Break/Continue make the execution count of later actions dynamic.
			result.Fallback := true
			result.Reason := "Break/Continue or unexpected flow control changes timing dynamically."
			return result
		}
		if (node.Kind = "api" || node.Kind = "value")
		{
			entry := LLARS_CreatorAPIGet(node.Function)
			if !IsObject(entry)
			{
				result.Fallback := true
				result.Reason := "An unknown Creator action cannot be timed."
				return result
			}
			if (entry.RuntimeTiming = "configured_section")
			{
				section := node.Values.HasKey("section") ? Trim(node.Values.section) : ""
				scope := node.Values.HasKey("scope") ? Trim(node.Values.scope) : "script"
				isFinal := node.Values.HasKey("final") ? Trim(node.Values.final) : "false"
				StringLower, isFinal, isFinal
				if (section = "" || (scope != "script" && scope != "global") || (isFinal != "true" && isFinal != "false"))
				{
					result.Fallback := true
					result.Reason := "A configured sleep has unresolved parameters."
					return result
				}
				Generator_RuntimeAdd(result, "section", section, scope, isFinal, 1)
			}
			else if (entry.RuntimeTiming = "shared_random_sleep")
				Generator_RuntimeAdd(result, "random-sleep", "", "", "false", 1)
			else if (entry.Category = "Timing")
			{
				result.Fallback := true
				result.Reason := "The timing catalog does not describe this operation's contribution."
				return result
			}
		}
		i += 1
	}
	return result
}

Generator_BuildRuntimeModel()
{
	global GeneratorSequence
	if !IsObject(GeneratorSequence) || GeneratorSequence.Length() = 0
		return {Emit:false, Entries:[], Reason:"Add timing actions to estimate a RunCount cycle."}
	model := Generator_RuntimeAnalyze(1, GeneratorSequence.Length())
	model.Emit := !model.Fallback && model.Entries.Length() > 0
	if (!model.Emit && model.Reason = "")
		model.Reason := "No modeled timing contribution; use the existing source parser."
	if (model.Emit)
	{
		for _, item in model.Entries
		{
			; The unchanged runtime RandomSleep helper adds one occurrence at a time.
			; Avoid an enormous metadata-building loop at runtime.
			if (item.Kind = "random-sleep" && item.Count > 100)
			{
				model.Emit := false
				model.Reason := "More than 100 optional Random Sleep occurrences; parser fallback avoids an expensive metadata build."
				break
			}
		}
	}
	return model
}

Generator_GenerateRuntimeMetadata(model)
{
	out := "LLARS_RuntimeEstimateMetadata()`r`n{`r`n"
	out .= "`tmodel := LLARS_RuntimeMetadataCreate(" . Generator_QuoteAHK("modeled") . ")`r`n"
	for _, item in model.Entries
	{
		if (item.Kind = "section")
		{
			out .= "`tLLARS_RuntimeMetadataAddSection(model, " . Generator_QuoteAHK(item.Section)
			out .= ", " . item.Count . ", " . Generator_QuoteAHK("both") . ", 1.0, " . Generator_QuoteAHK(item.Scope) . ", " . item.Final . ")`r`n"
		}
		else if (item.Kind = "random-sleep")
		{
			if (item.Count = 1)
				out .= "`tLLARS_RuntimeMetadataAddRandomSleep(model)`r`n"
			else
				out .= "`tLoop, " . item.Count . "`r`n`t`tLLARS_RuntimeMetadataAddRandomSleep(model)`r`n"
		}
	}
	out .= "`treturn model`r`n}`r`n"
	return out
}

Generator_RuntimeDetails(model)
{
	out := "RunCount runtime estimate (per Run(ctx) invocation)`r`n"
	if !model.Emit
		return out . "Confidence: Partial; existing source-parser fallback`r`nReason: " . model.Reason . "`r`nCustom code/unknown conditional branches are not assigned invented probabilities."
	out .= "Source: generated LLARS_RuntimeEstimateMetadata()`r`nConfidence: Modeled (not exact wall-clock execution)`r`n"
	for _, item in model.Entries
	{
		if (item.Kind = "section")
			out .= item.Section . " x" . item.Count . " (" . item.Scope . (item.Final = "true" ? ", final" : "") . ")`r`n"
		else
			out .= "Optional Random Sleep x" . item.Count . " (shared LLARS chance/range)`r`n"
	}
	return out . "Sleep ranges are resolved by RunCount from live configuration. Input and OS scheduling time are not included."
}

; Read-only planning estimate: known configured sleep ranges, never game
; action time or an invented wall-clock guarantee. RunCount chooses the actual
; number of iterations at start, so ask how many the creator wants to model.
Generator_RuntimeTimeText(ms)
{
    secs := ms / 1000.0
    if (secs < 60)
        return Generator_FormatTime(secs) . " seconds"
    if (secs < 3600)
        return Generator_FormatTime(secs / 60.0) . " minutes"
    return Generator_FormatTime(secs / 3600.0) . " hours"
}

Generator_RuntimeNumericSummary(model, loops)
{
    global GeneratorConfigSections
    out := "PLANNING ESTIMATE (not actual elapsed time)`r`n"
    out .= "Requested RunCount iterations: " . loops . "`r`n`r`n"
    if (model.Fallback)
        return out . "Cannot safely calculate these steps: " . model.Reason . "`r`n" 
            . "A custom action, unequal conditional branch, or dynamic loop cannot be assigned an invented duration."
    if (!model.Entries.Length())
        return out . "No modeled wait actions were found. Add a named Wait, then set its minimum and maximum in Setup Values."

    minimum := 0.0, maximum := 0.0, optional := 0, named := 0
    details := "COUNTED WAIT ACTIONS (one RunCount iteration):`r`n"
    unknown := ""
    for _, item in model.Entries
    {
        if (item.Kind = "random-sleep")
        {
            optional += item.Count
            details .= "- " . item.Count . " optional shared Random Break(s): NOT included in numeric totals.`r`n"
            continue
        }
        key := Generator_NormalizeConfigName(item.Section)
        if (item.Scope != "script" || !GeneratorConfigSections.HasKey(key))
        {
            unknown .= "- " . item.Section . " is not a resolved script-local delay.`r`n"
            continue
        }
        section := GeneratorConfigSections[key]
        if (!IsObject(section.Values) || !section.Values.HasKey("min") || !section.Values.HasKey("max"))
        {
            unknown .= "- " . item.Section . " needs saved min/max delay values.`r`n"
            continue
        }
        lo := Trim(section.Values.min), hi := Trim(section.Values.max)
        if (!RegExMatch(lo, "^\d+(?:\.\d+)?$") || !RegExMatch(hi, "^\d+(?:\.\d+)?$") || lo + 0 > hi + 0)
        {
            unknown .= "- " . item.Section . " has invalid or reversed timing values.`r`n"
            continue
        }
        named += item.Count
        minimum += (lo + 0) * item.Count
        maximum += (hi + 0) * item.Count
        details .= "- " . item.Section . " x" . item.Count . ": " . Generator_RuntimeTimeText(lo + 0) . " to " . Generator_RuntimeTimeText(hi + 0) . " each`r`n"
    }
    if (unknown != "")
        return out . "Cannot give a complete numeric estimate because:`r`n" . unknown . "`r`nFix those Setup Values, then check again."
    if (named = 0)
        return out . "No fixed named Wait is available for numeric timing. The script uses optional/random actions whose timing cannot be predicted safely."
    out .= "Named waits per iteration:`r`n"
    out .= "  Minimum: " . Generator_RuntimeTimeText(minimum) . "`r`n"
    out .= "  Midpoint: " . Generator_RuntimeTimeText((minimum + maximum) / 2) . "`r`n"
    out .= "  Maximum: " . Generator_RuntimeTimeText(maximum) . "`r`n`r`n"
    out .= "Named waits across " . loops . " iterations:`r`n"
    out .= "  Minimum: " . Generator_RuntimeTimeText(minimum * loops) . "`r`n"
    out .= "  Midpoint: " . Generator_RuntimeTimeText((minimum + maximum) / 2 * loops) . "`r`n"
    out .= "  Maximum: " . Generator_RuntimeTimeText(maximum * loops) . "`r`n`r`n"
    out .= details . "`r`n"
    if (optional)
        out .= "Partial estimate: optional Random Breaks can add more time or be skipped.`r`n"
    out .= "IMPORTANT: This assumes the named waits stay enabled. It measures saved waits only, excluding clicks, loading, game responses, retries, focus waits, OS delays and pauses. Real runs can take longer or skip optional waits."
    return out
}

Generator_ShowRuntimeEstimate()
{
    global GeneratorRuntimeEstimateHWND, GeneratorRuntimeEstimateRuns, GeneratorRuntimeEstimateCloseButton
    global GeneratorRuntimeEstimateWaitList, GeneratorRuntimeEstimateStatus, GeneratorRuntimeEstimateTotalLabel
    global GeneratorRuntimeEstimateLoopMin, GeneratorRuntimeEstimateLoopMid, GeneratorRuntimeEstimateLoopMax
    global GeneratorRuntimeEstimateTotalMin, GeneratorRuntimeEstimateTotalMid, GeneratorRuntimeEstimateTotalMax
    if (GeneratorRuntimeEstimateHWND && WinExist("ahk_id " . GeneratorRuntimeEstimateHWND))
    {
        Generator_UpdateRuntimeEstimate()
        WinActivate, % "ahk_id " . GeneratorRuntimeEstimateHWND
        return
    }
    Gui, RuntimeEstimate:New, +OwnDialogs +AlwaysOnTop +OwnerSequence +LabelGeneratorRuntimeEstimate +HwndGeneratorRuntimeEstimateHWND
    LLARS_VisualPrepare("RuntimeEstimate", 11)
    LLARS_VisualBanner("RuntimeEstimate", 860, 91)
    LLARS_VisualCard("RuntimeEstimate", 16, 106, 828, 566)
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s17 Bold cFFFFFF"), Bahnschrift
    Gui, RuntimeEstimate:Add, Text, x20 y17 w820 h34 Center BackgroundTrans, RUNTIME ESTIMATE
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s11 Norm cFFFFFF"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x25 y56 w810 h24 Center BackgroundTrans, Understand the known waits in your RunCount script.

    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x30 y122 w550 h30 BackgroundTrans, How many times will the script repeat?
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, RuntimeEstimate:Add, Edit, x635 y117 w173 h33 vGeneratorRuntimeEstimateRuns Number gGeneratorRuntimeEstimateChanged, %GeneratorRuntimeEstimateRuns%
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x30 y153 w778 h24 BackgroundTrans, This is planning for saved waits, not a prediction of total game time.
    LLARS_VisualDivider("RuntimeEstimate", 30, 180, 778)

    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s12 Bold c183352"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x30 y192 w778 h27 BackgroundTrans, KNOWN WAIT TIME
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x32 y222 w340 h24 BackgroundTrans, ONE ITERATION
    Gui, RuntimeEstimate:Add, Text, x428 y222 w375 h24 vGeneratorRuntimeEstimateTotalLabel BackgroundTrans, ALL 10 ITERATIONS
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x32 y252 w86 h22 BackgroundTrans, Minimum
    Gui, RuntimeEstimate:Add, Text, x32 y278 w86 h22 BackgroundTrans, Midpoint
    Gui, RuntimeEstimate:Add, Text, x32 y304 w86 h22 BackgroundTrans, Maximum
    Gui, RuntimeEstimate:Add, Text, x428 y252 w86 h22 BackgroundTrans, Minimum
    Gui, RuntimeEstimate:Add, Text, x428 y278 w86 h22 BackgroundTrans, Midpoint
    Gui, RuntimeEstimate:Add, Text, x428 y304 w86 h22 BackgroundTrans, Maximum
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x129 y249 w243 h23 vGeneratorRuntimeEstimateLoopMin BackgroundTrans, —
    Gui, RuntimeEstimate:Add, Text, x129 y275 w243 h23 vGeneratorRuntimeEstimateLoopMid BackgroundTrans, —
    Gui, RuntimeEstimate:Add, Text, x129 y301 w243 h23 vGeneratorRuntimeEstimateLoopMax BackgroundTrans, —
    Gui, RuntimeEstimate:Add, Text, x529 y249 w274 h23 vGeneratorRuntimeEstimateTotalMin BackgroundTrans, —
    Gui, RuntimeEstimate:Add, Text, x529 y275 w274 h23 vGeneratorRuntimeEstimateTotalMid BackgroundTrans, —
    Gui, RuntimeEstimate:Add, Text, x529 y301 w274 h23 vGeneratorRuntimeEstimateTotalMax BackgroundTrans, —
    LLARS_VisualDivider("RuntimeEstimate", 30, 333, 778)

    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s12 Bold c183352"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x30 y344 w778 h27 BackgroundTrans, WAITS INCLUDED IN THIS PLAN
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, RuntimeEstimate:Add, ListView, x30 y375 w778 h152 vGeneratorRuntimeEstimateWaitList Grid -Multi -SortHdr, Saved wait / break|Count per loop|Minimum each|Maximum each
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s10 Bold c183352"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x30 y535 w778 h40 +Wrap vGeneratorRuntimeEstimateStatus BackgroundTrans, Select a repeat count to see your wait-time estimate.
    LLARS_VisualDivider("RuntimeEstimate", 30, 581, 778)
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s10 Norm c526885"), Segoe UI
    Gui, RuntimeEstimate:Add, Text, x30 y588 w778 h37 +Wrap BackgroundTrans, Excludes clicks, game responses, retries, OS delays and optional random breaks. Conditional or unbounded paths cannot have a guaranteed runtime.
    Gui, RuntimeEstimate:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, RuntimeEstimate:Add, Button, x650 y631 w158 h34 vGeneratorRuntimeEstimateCloseButton gGeneratorRuntimeEstimateClose, Close
    Gui, RuntimeEstimate:Show, w860 h683, LLARS - Runtime Estimate
    LLARS_VisualFinish("RuntimeEstimate")
    Generator_UpdateRuntimeEstimate()
    ; Keep the value legible on first open; avoid Windows auto-selecting the 10.
    GuiControl, RuntimeEstimate:Focus, GeneratorRuntimeEstimateCloseButton
}

; Display only. These values never feed the generated RunCount script.
; Only finite named waits with saved, valid min/max durations are summed;
; optional random breaks and dynamic flow are explicitly not assigned time.
Generator_RuntimeDisplayData(model, loops)
{
    global GeneratorConfigSections
    data := {Valid:false, LoopMin:"—", LoopMid:"—", LoopMax:"—"
        , TotalMin:"—", TotalMid:"—", TotalMax:"—", Rows:[], Status:""}
    if (model.Fallback)
    {
        data.Status := "Not enough information for a reliable wait estimate: " . model.Reason
        return data
    }
    if (!model.Entries.Length())
    {
        data.Status := "No modeled waits yet. Add a named Wait and set its duration in Setup Values."
        return data
    }
    minMs := 0.0, maxMs := 0.0, counted := 0, optional := 0, problems := []
    for _, item in model.Entries
    {
        if (item.Kind = "random-sleep")
        {
            optional += item.Count
            data.Rows.Push({Name:"Optional Random Break", Count:item.Count, Min:"Not counted", Max:"Variable"})
            continue
        }
        key := Generator_NormalizeConfigName(item.Section)
        if (item.Scope != "script" || !GeneratorConfigSections.HasKey(key))
        {
            problems.Push(item.Section . " needs script-local setup values")
            data.Rows.Push({Name:item.Section, Count:item.Count, Min:"Needs setup", Max:"Needs setup"})
            continue
        }
        section := GeneratorConfigSections[key]
        if (!IsObject(section.Values) || !section.Values.HasKey("min") || !section.Values.HasKey("max"))
        {
            problems.Push(item.Section . " needs a saved minimum and maximum")
            data.Rows.Push({Name:item.Section, Count:item.Count, Min:"Needs setup", Max:"Needs setup"})
            continue
        }
        lo := Trim(section.Values.min), hi := Trim(section.Values.max)
        if (!RegExMatch(lo, "^\d+(?:\.\d+)?$") || !RegExMatch(hi, "^\d+(?:\.\d+)?$") || lo + 0 > hi + 0)
        {
            problems.Push(item.Section . " has invalid or reversed timing values")
            data.Rows.Push({Name:item.Section, Count:item.Count, Min:"Invalid", Max:"Invalid"})
            continue
        }
        counted += item.Count
        minMs += (lo + 0) * item.Count
        maxMs += (hi + 0) * item.Count
        data.Rows.Push({Name:item.Section, Count:item.Count
            , Min:Generator_RuntimeTimeText(lo + 0), Max:Generator_RuntimeTimeText(hi + 0)})
    }
    if (problems.Length())
    {
        data.Status := "Complete Setup Values before estimating: " . problems[1]
        if (problems.Length() > 1)
            data.Status .= " (and " . (problems.Length() - 1) . " more)"
        return data
    }
    if (counted = 0)
    {
        data.Status := "There are no fixed named waits to total. Optional breaks have unpredictable durations."
        return data
    }
    data.Valid := true
    data.LoopMin := Generator_RuntimeTimeText(minMs)
    data.LoopMid := Generator_RuntimeTimeText((minMs + maxMs) / 2.0)
    data.LoopMax := Generator_RuntimeTimeText(maxMs)
    data.TotalMin := Generator_RuntimeTimeText(minMs * loops)
    data.TotalMid := Generator_RuntimeTimeText((minMs + maxMs) / 2.0 * loops)
    data.TotalMax := Generator_RuntimeTimeText(maxMs * loops)
    data.Status := "Modeled " . counted . " named wait occurrence(s) per iteration."
    if (optional)
        data.Status .= " " . optional . " optional break(s) are not included in totals."
    return data
}

Generator_UpdateRuntimeEstimate()
{
    global GeneratorRuntimeEstimateRuns, GeneratorRuntimeEstimateWaitList, GeneratorRuntimeEstimateStatus, GeneratorRuntimeEstimateTotalLabel
    global GeneratorRuntimeEstimateLoopMin, GeneratorRuntimeEstimateLoopMid, GeneratorRuntimeEstimateLoopMax
    global GeneratorRuntimeEstimateTotalMin, GeneratorRuntimeEstimateTotalMid, GeneratorRuntimeEstimateTotalMax
    GuiControlGet, count, RuntimeEstimate:, GeneratorRuntimeEstimateRuns
    if (!RegExMatch(count, "^\d+$") || count + 0 < 1 || count + 0 > 1000)
        data := {Valid:false, LoopMin:"—", LoopMid:"—", LoopMax:"—", TotalMin:"—", TotalMid:"—", TotalMax:"—"
            , Rows:[], Status:"Enter a whole-number RunCount from 1 to 1000."}
    else
    {
        GeneratorRuntimeEstimateRuns := count + 0
        data := Generator_RuntimeDisplayData(Generator_BuildRuntimeModel(), count + 0)
    }
    GuiControl, RuntimeEstimate:, GeneratorRuntimeEstimateTotalLabel, % "ALL " . (data.Valid || count + 0 >= 1 ? count : "—") . " ITERATIONS"
    for _, field in ["LoopMin", "LoopMid", "LoopMax", "TotalMin", "TotalMid", "TotalMax"]
    {
        control := "GeneratorRuntimeEstimate" . field
        value := data[field]
        GuiControl, RuntimeEstimate:, %control%, %value%
    }
    GuiControl, RuntimeEstimate:, GeneratorRuntimeEstimateStatus, % data.Status
    Gui, RuntimeEstimate:Default
    LV_Delete()
    for _, item in data.Rows
        LV_Add("", item.Name, item.Count, item.Min, item.Max)
    LV_ModifyCol(1, 334)
    LV_ModifyCol(2, 125)
    LV_ModifyCol(3, 150)
    LV_ModifyCol(4, 150)
    Gui, Sequence:Default
}

GeneratorRuntimeEstimateChanged:
Generator_UpdateRuntimeEstimate()
return

GeneratorRuntimeEstimateClose:
GeneratorRuntimeEstimateGuiClose:
GeneratorRuntimeEstimateGuiEscape:
Gui, RuntimeEstimate:Destroy
GeneratorRuntimeEstimateHWND := 0
return

#Include %A_ScriptDir%\..\Core\LLARS_CreatorRegistry.ahk

; A single read-only Creator validation entrypoint, independent of saving files.
Generator_ValidateCurrentProject()
{
    global GeneratorOpenProjectPath
    Generator_ReconcileConfigRequirements(false)
    report := Generator_RunCreatorPreflight(GeneratorOpenProjectPath = "")
    Generator_DisplayCreatorPreflight(report)
    summary := "Errors: " . report.Errors . " | Warnings: " . report.Warnings . " | Information: " . report.Info
    if (report.Errors = 0)
    {
        Generator_ScanGeneratedCapabilities(capabilityError)
        if (capabilityError != "")
            summary .= "`nConfiguration scan: " . capabilityError
        else
            summary .= "`nConfiguration scan: Passed"
    }
    summary .= "`n`n" . Generator_PreflightFormat(report, 14)
    MsgBox, 0x40040, LLARS Script Validation, %summary%
}

; Tests one catalogued action using the exact normal runtime and configuration.
; Flow blocks and custom code are deliberately not eligible for single-step execution.
Generator_TestSelectedAction()
{
    global GeneratorSequence, GeneratorRoot, GeneratorTargetExe
    Gui, Sequence:Default
    index := LV_GetNext()
    if (!index || index > GeneratorSequence.Length())
    {
        MsgBox, 0x40030, LLARS Test Step, Select an action in the run-order list first.
        return
    }
    node := GeneratorSequence[index]
    if (!IsObject(node) || node.Kind != "api")
    {
        MsgBox, 0x40030, LLARS Test Step, Only standalone Creator actions can be tested. Conditions, flow control, and custom code need a complete script.
        return
    }
    entry := LLARS_CreatorAPIGet(node.Function)
    if (!IsObject(entry) || !entry.GeneratorSafe || entry.RuntimeTiming = "configured_section")
    {
        MsgBox, 0x40030, LLARS Test Step, This action cannot be isolated safely. Use Timer Helper for waits, or test the completed script.
        return
    }
    if !Generator_ValidateConfigRequirements(configError)
    {
        MsgBox, 0x40030, LLARS Test Step, % "Set up the configuration first: " . configError
        return
    }
    if !Generator_ValidateCreatorDetails(detailsError)
    {
        MsgBox, 0x40030, LLARS Test Step, %detailsError%
        return
    }
    call := Generator_BuildApiCall(node)
    actionTitle := entry.DisplayName
    MsgBox, 0x40034, LLARS Test Step, % "This test will execute ONE real LLARS action: " . actionTitle . "`n`nThe standard LLARS window will open. Choose Start and enter 1 run after checking the target application and settings. Do not test on a screen where input could cause harm.`n`nContinue?"
    IfMsgBox, No
        return
    source := A_ScriptDir . "\RunCount\Basic Loop\Basic Loop Script Template.ahk"
    if !FileExist(source)
        return
    FileRead, scaffold, %source%
    if ErrorLevel
        return
    block := "Run(ctx)`r`n{`r`n    global`r`n    " . call . "`r`n    LLARS_Sleep(""LLARS Step Test Delay"", true)`r`n}`r`n"
    output := Generator_InjectEditableBlock(scaffold, block, injectError)
    if (output = "")
    {
        MsgBox, 0x40030, LLARS Test Step, %injectError%
        return
    }
    output := Generator_ApplyApplicationTarget(output)
    tempFolder := GeneratorRoot . "\Templates\Step Test " . DllCall("GetCurrentProcessId", "UInt") . " " . A_TickCount
    if !DllCall("CreateDirectoryW", "WStr", tempFolder, "Ptr", 0)
    {
        MsgBox, 0x40030, LLARS Test Step, Could not create an isolated temporary test folder.
        return
    }
    scriptFile := tempFolder . "\Step Test.ahk"
    configFile := tempFolder . "\Config.ini"
    FileAppend, %output%, %scriptFile%, UTF-8
    if ErrorLevel
    {
        FileRemoveDir, %tempFolder%, 1
        return
    }
    configText := Generator_BuildConfigPreview() . "`r`n[LLARS Step Test Delay]`r`ntype=timer`r`nmin=500`r`nmax=500`r`n"
    FileAppend, %configText%, %configFile%, UTF-16
    if ErrorLevel
    {
        FileRemoveDir, %tempFolder%, 1
        return
    }
    ; RunWait keeps the temporary test artifacts in place until the test window exits.
    ; Only the unique folder created by this invocation is ever deleted.
    RunWait, "%A_AhkPath%" "%scriptFile%", %tempFolder%, UseErrorLevel
    runError := ErrorLevel
    FileRemoveDir, %tempFolder%, 1
    if (runError = "ERROR")
        MsgBox, 0x40030, LLARS Test Step, The test script could not launch. No action was performed.
}
