#Requires AutoHotkey v1.1.37.02
#NoEnv
#SingleInstance Force

; LLARS ships the pinned AutoHotInterception runtime. The soft include keeps
; first launch working before AHI setup is complete; Standard input remains explicit opt-in.
#Include *i %A_ScriptDir%\Vendor\AutoHotInterception\Lib\AutoHotInterception.ahk
#Include %A_ScriptDir%\Core\LLARS_Timing.ahk
#Include %A_ScriptDir%\Core\LLARS_Config.ahk
#Include %A_ScriptDir%\Core\LLARS_CreatorRegistry.ahk
#Include %A_ScriptDir%\Core\LLARS_Packages.ahk
#Include %A_ScriptDir%\Core\LLARS_AHI.ahk
#Include %A_ScriptDir%\Core\LLARS_Update.ahk
#Include %A_ScriptDir%\Core\LLARS_Targeting.ahk
#Include %A_ScriptDir%\Core\LLARS_Visual.ahk
#Include %A_ScriptDir%\Core\LLARS_LauncherGuideFormat.ahk
#Include %A_ScriptDir%\Core\LLARS_LauncherUI.ahk
LLARS_VisualEnsureIcon(A_ScriptDir)

; Confirms the complete LLARS project structure is available before the
; Launcher attempts to use project folders or launch scripts.
if (!FileExist(A_ScriptDir . "\Core")
|| !FileExist(A_ScriptDir . "\Scripts")
|| !FileExist(A_ScriptDir . "\Scripts - Menu Entry Swapper")
|| !FileExist(A_ScriptDir . "\LLARS Config.ini")
|| !FileExist(A_ScriptDir . "\VERSION"))
{
	Menu, Tray, NoIcon

	Gui Error: +LastFound +OwnDialogs +AlwaysOnTop
	LLARS_VisualPrepare("Error")
	Gui Error: Font, s13 Bold cEF4444, Segoe UI
	Gui Error: Add, Text, Center w220 x5, ERROR
	Gui Error: Add, Text, Center x5 w220,
	Gui Error: Font, s12 Bold c24324A, Segoe UI
	Gui Error: Add, Text, Center w220 x5, LLARS Project Files Missing
	Gui Error: Add, Text, Center x5 w220,
	Gui Error: Font, s10 Norm c24324A, Segoe UI
	Gui Error: Add, Text, Center w220 x5, The complete LLARS project could not be found.
	Gui Error: Add, Text, Center x5 w220,
	Gui Error: Add, Text, Center w220 x5, If you opened this file from a ZIP, RAR, or 7Z archive, extract the entire LLARS folder before running it.
	Gui Error: Font, s11 Bold c24324A, Segoe UI
	Gui Error: Add, Text, Center x5 w220,
	Gui Error: Add, Text, Center w220 x5, Author - Gubna
	Gui Error: Add, Button, gDiscordError w150 x40 Center, Discord
	Gui Error: Add, Button, gCloseError w150 x40 Center, Close Error

	Gui Error: -ToolWindow +E0x40000

	Gui Error: -caption
	Gui Error: Show, Center w230, File Error
	LLARS_VisualFinish("Error")

	return
}

; Loads the local release version used by update checks and GUI titles.
LLARS_GetVersion(A_ScriptDir)
OnExit("LLARS_GitHubOnExit")
if !LLARS_CheckConfigCompatibility(A_ScriptDir)
	ExitApp

; Close an older LLARS/script-selector window before any update prompt or Save As dialog.
CloseOtherLLARS()

; Keep the update indicator visible as a startup indicator through subsequent work.
; Selected scripts inherit the completed-check marker and do not check twice.
LLARS_StartupContinuation := true
LLARS_CheckForUpdates()
LLARS_StartupStage("Checking input setup...", "Checking keyboard and mouse input readiness.")

; The Launcher owns the root configuration path just as gameplay Core does.
; Without this assignment, fresh valid [Targeting] settings appear invalid.
LLARS_CONFIG_FILE := A_ScriptDir . "\LLARS Config.ini"

; The setup gate checks driver/runtime readiness, NOT the live device routes.
; Initialize routes in this launcher process before reporting Input Settings.
; Never silently enter Standard input if this fails.
if LLARS_AHI_StandardUnconfirmed(A_ScriptDir)
    MsgBox, 0x40030, LLARS Input Safety, LLARS found a previous Standard input setting that was not explicitly approved.`n`nThat setting has been rejected. AHI is required unless you deliberately choose Standard in Input Settings and acknowledge the warning.`n`nAutomation will not start if AHI is unavailable.
LLARS_AHI_GateStartTick := LLARS_NowMS()
LLARS_AHI_GateReady := LLARS_AHI_StartupGate(A_ScriptDir, true)
LLARS_AHI_GateElapsed := LLARS_NowMS() - LLARS_AHI_GateStartTick
if (LLARS_AHI_GateReady && LLARS_AHI_Mode(A_ScriptDir) = "ahi")
{
    LLARS_AHI_InitStartTick := LLARS_NowMS()
    LLARS_AHI_Initialize(A_ScriptDir)
    LLARS_AHI_InitElapsed := LLARS_NowMS() - LLARS_AHI_InitStartTick
    LLARS_AHI_FullyReady := (LLARS_AHI_IsReady("mouse") && LLARS_AHI_IsReady("keyboard"))
    if (!LLARS_AHI_FullyReady)
        LLARS_AHI_ShowRuntimeProblem(A_ScriptDir)
}

; =======================================================================
; |     LLARS PATH SETUP     -     LLARS PATH SETUP                     |
; =======================================================================

; Script roots used by the Selector.
LLARS_SCRIPTS_DIR := A_ScriptDir . "\Scripts"
LLARS_MENU_ENTRY_SWAPPER_DIR := A_ScriptDir . "\Scripts - Menu Entry Swapper"

; ===================================================================
; |     ARRAY SETUP     -     ARRAY SETUP     -     ARRAY SETUP     |
; ===================================================================

; Authoritative Selector registry. Every display name, info-panel title, setup
; difficulty, description, and launch target is defined exactly once here.
LLARS_StartupStage("Loading available scripts...", "Reading script entries and their Setup requirements.")
LLARS_SelectorRegistryLoadError := ""
LLARS_SelectorRegistry := LLARS_SelectorBuildRegistry()
if (LLARS_SelectorRegistryLoadError != "")
{
    LLARS_HideUpdateCheckSplash()
	MsgBox, 262192, Launcher Registry, % "Generated Creator registry is invalid. Existing entries were preserved.`n" . LLARS_SelectorRegistryLoadError
	ExitApp
}
LLARS_SelectorRegistryError := ""
if !LLARS_SelectorValidateRegistry(LLARS_SelectorRegistry, LLARS_SelectorRegistryError)
{
    LLARS_HideUpdateCheckSplash()
	MsgBox, 262192, Launcher Registry, The Launcher registry is invalid.`n`n%LLARS_SelectorRegistryError%
	ExitApp
}
LLARS_StartupStage("Preparing script choices...", "Restoring filters and preparing the script list.")
; Compatibility list generated from the registry for existing filter/preferences logic.
scriptArray := LLARS_SelectorRegistryNameList(LLARS_SelectorRegistry)
; Sort before creating the ListBox. The normal All Scripts filter would
; otherwise sort and fully replace the same 100+ entries immediately after Show.
Sort, scriptArray, D|
ScriptTotal := LLARS_SelectorRegistry.Entries.Length()
LLARS_SelectorCategoryList := LLARS_SelectorRegistryCategoryList(LLARS_SelectorRegistry)
LLARS_SelectorCategoryOptions := "All Categories" . (LLARS_SelectorCategoryList = "" ? "" : "|" . LLARS_SelectorCategoryList)

; Selector preferences reuse LLARS Config.ini so Favorites/Recent participate in
; the existing backup/restore workflow without introducing another state file.
LLARS_SelectorFavorites := ""
LLARS_SelectorRecent := ""
LLARS_SelectorFilteredCount := ScriptTotal
LLARS_SelectorVisibleList := scriptArray
; Explicit event state: the Library may emit both A and DoubleClick for one
; mouse gesture, and the launch name is captured independently of the hidden
; compatibility ListBox.
LLARS_HubLaunchRequestedName := ""
LLARS_HubLastActivationName := ""
LLARS_HubLastActivationTick := 0
LLARS_HubLastPointerName := ""
LLARS_HubLastPointerTick := 0
LLARS_HubLastPointerX := 0
LLARS_HubLastPointerY := 0
LLARS_SelectorLoadPreferences()

; ======================================================================
; |     HOTKEY SETUP     -     HOTKEY SETUP     -     HOTKEY SETUP     |
; ======================================================================

; The native default button handles Enter while the launcher has focus.
; Do not install a global Enter hotkey: it steals keyboard activation from
; navigation buttons, filtering controls and import dialogs.

; Ctrl+F jumps directly to selector search.
Hotkey, ^f, SelectorFocusSearch

; Escape closes the selector.
Hotkey, Esc, LauncherEscape


; Native AHK launcher. No PowerShell/XAML UI or independent selector.
; The validated LLARS catalog and existing action handlers remain authoritative.
LLARS_HubBuild()
return

HubGoHome:
LLARS_HubPage("Home")
return

HubGoLibrary:
GuiControl, 1:ChooseString, SelectorView, All Scripts
LLARS_HubFilter()
LLARS_HubPage("Library")
return

HubGoFavorites:
GuiControl, 1:ChooseString, SelectorView, Favorites
LLARS_HubFilter()
LLARS_HubPage("Library")
return

HubGoMyScripts:
GuiControl, 1:ChooseString, SelectorView, My Scripts
LLARS_HubFilter()
LLARS_HubPage("Library")
LLARS_HubPreviewTabSwitch(1)
return

HubShareScripts:
LLARS_ShareLibraryShow()
return

HubAddTool:
LLARS_ToolsShow("Add")
return

HubEditTools:
LLARS_ToolsShow("Edit")
return

HubMyTools:
LLARS_HubToolsOpen()
return

HubToolsSelected:
if (!LLARS_HubToolsUpdating && A_EventInfo > 0)
{
    if (A_GuiEvent = "I" && InStr(ErrorLevel, "S"))
        LLARS_HubToolsSelectVisibleRow(A_EventInfo)
    else if (A_GuiEvent = "Normal" || A_GuiEvent = "DoubleClick")
        LLARS_HubToolsSelectVisibleRow(A_EventInfo)
}
return

HubToolsSearchChanged:
LLARS_HubToolsRefresh()
return

HubToolsOverview:
LLARS_HubToolsTabSwitch(1)
return

HubToolsInstructions:
LLARS_HubToolsTabSwitch(2)
return

HubToolsEdit:
if (LLARS_HubToolsSelected > 0)
    LLARS_ToolsShow("Edit", LLARS_HubToolsSelected)
return

HubToolsCopyPath:
LLARS_HubToolsCopyPath()
return

HubToolsFolder:
LLARS_ToolsOpenFolder(LLARS_HubToolsSelected)
return

HubToolsLaunch:
LLARS_ToolsLaunchSelected(LLARS_HubToolsSelected)
return

; Edit registered personal scripts without routing through Add a Script.
; The picker is a single entry point for managed imports and Creator projects.
SelectorEditScripts:
LLARS_EditScriptsShow()
return

LLARS_EditScriptsShow()
{
    global LLARS_SelectorRegistry, LLARSEditScriptsHwnd, LLARSEditScriptChoices, LLARSEditImportedName
    LLARSEditImportedName := ""
    global LLARSEditScriptChoice, LLARSEditScriptHint
    global LLARSEditScriptOpenHwnd, LLARSEditScriptCloseHwnd, LLARSEditScriptGuideHwnd
    LLARSEditScriptChoices := []
    options := "Choose a script to edit"
    ; The Selector registry is authoritative; official bundled scripts cannot
    ; appear in this editing list. Preserve exact record names by selection index.
    for _, record in LLARS_SelectorRegistry.Entries
    {
        if (!IsObject(record) || !record.HasKey("Author") || (record.HasKey("Official") && record.Official))
            continue
        kind := LLARS_ImportIsManaged(record) ? "Imported" : "Creator"
        ; Creator entries come from LLARS' own generator identity, not an
        ; arbitrary record masquerading as a Creator script.
        if (kind = "Creator" && (!RegExMatch(record.Name, "^Creator - ") || (record.HasKey("Origin") && record.Origin != "")))
            continue
        scriptFile := LLARS_PackageSourceFolder(record) . "\" . record.FileName
        if (!FileExist(scriptFile) || InStr(FileExist(scriptFile), "D"))
            continue
        ; Registry names are already unique. A pipe is escaped in the visible
        ; label only, since it is an AHK DropDownList option separator.
        LLARSEditScriptChoices.Push({Name:record.Name, Kind:kind})
        options .= "|" . kind . " - " . StrReplace(record.Name, "|", "¦")
    }
    Gui, EditScripts:Destroy
    Gui, EditScripts:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSEditScriptsHwnd, Edit Scripts
    Gui, EditScripts:Margin, 0, 0
    LLARS_VisualPrepare("EditScripts")
    LLARS_VisualModalHeader("EditScripts", 600, "EDIT YOUR SCRIPTS")
    LLARS_VisualCard("EditScripts", 12, 84, 576, 283)
    Gui, EditScripts:Font, s12 Bold c152039, Segoe UI
    Gui, EditScripts:Add, Text, x30 y105 w540 h29 BackgroundTrans, Choose a script to edit
    Gui, EditScripts:Font, s10 Norm c40546A, Segoe UI
    Gui, EditScripts:Add, Text, x30 y140 w538 h47 +Wrap BackgroundTrans, Imported scripts open the Edit Scripts details form. Creator projects open in the Guided Builder. Nothing runs while editing.
    Gui, EditScripts:Font, s11 Bold c24324A, Segoe UI
    Gui, EditScripts:Add, Text, x30 y195 w536 h25 BackgroundTrans, My imported and Creator scripts
    Gui, EditScripts:Font, s11 Norm c24324A, Segoe UI
    Gui, EditScripts:Add, DropDownList, x30 y222 w540 r10 vLLARSEditScriptChoice AltSubmit gEditScriptsSelection Choose1, %options%
    Gui, EditScripts:Font, s10 Norm c40546A, Segoe UI
    Gui, EditScripts:Add, Text, x30 y264 w537 h43 vLLARSEditScriptHint +Wrap BackgroundTrans, Select a script above. Official LLARS scripts stay protected from editing.
    Gui, EditScripts:Font, s10 Bold c152039, Segoe UI
    Gui, EditScripts:Add, Button, x30 y316 w208 h38 gEditScriptsOpen +HwndLLARSEditScriptOpenHwnd, Edit Selected Script
    Gui, EditScripts:Add, Button, x247 y316 w170 h38 gEditScriptsInstructions +HwndLLARSEditScriptGuideHwnd, Edit Instructions
    Gui, EditScripts:Add, Button, x428 y316 w142 h38 gEditScriptsClose +HwndLLARSEditScriptCloseHwnd, Close
    LLARS_VisualRegisterButton(LLARSEditScriptOpenHwnd, "Edit Selected Script", true)
    LLARS_VisualRegisterButton(LLARSEditScriptCloseHwnd, "Close", true)
    LLARS_VisualStyleControls(LLARSEditScriptsHwnd)
    Gui, EditScripts:Show, w600 h382 Center, Edit Scripts
    LLARS_VisualFinish("EditScripts")
    LLARS_VisualPaintReady(LLARSEditScriptsHwnd)
}

LLARS_EditScriptsSelected()
{
    global LLARSEditScriptChoices
    GuiControlGet, selectedIndex, EditScripts:, LLARSEditScriptChoice
    if (selectedIndex < 2 || selectedIndex > LLARSEditScriptChoices.Length() + 1)
        return ""
    selected := LLARSEditScriptChoices[selectedIndex - 1]
    record := LLARS_SelectorGetRecord(selected.Name)
    if (!IsObject(record) || !record.HasKey("Author") || (record.HasKey("Official") && record.Official))
        return ""
    if ((LLARS_ImportIsManaged(record) ? "Imported" : "Creator") != selected.Kind)
        return ""
    if (selected.Kind = "Creator" && (!RegExMatch(record.Name, "^Creator - ") || (record.HasKey("Origin") && record.Origin != "")))
        return ""
    return record
}

EditScriptsSelection:
selectedRecord := LLARS_EditScriptsSelected()
if !IsObject(selectedRecord)
    hint := "Select an imported or Creator script to continue. Official LLARS scripts are read-only."
else if LLARS_ImportIsManaged(selectedRecord)
    hint := "Imported script: edit its details here, or open its setup instructions."
else if FileExist(LLARS_PackageSourceFolder(selectedRecord) . "\Creator Project.llars")
    hint := "Creator project: open its saved actions in the Guided Builder. Changes require Save Changes."
else
    hint := "Creator script without a saved Builder project: edit its .ahk source in Notepad."
GuiControl, EditScripts:, LLARSEditScriptHint, %hint%
return

EditScriptsOpen:
record := LLARS_EditScriptsSelected()
if !IsObject(record)
{
    MsgBox, 0x40030, Edit Scripts, Select a script from the list first.
    return
}
; Only open an existing managed script, never the blank import screen.
if LLARS_ImportIsManaged(record)
{
    LLARS_EditImportedShow(record.Name)
    return
}
scriptFile := LLARS_PackageSourceFolder(record) . "\" . record.FileName
if (!FileExist(scriptFile) || InStr(FileExist(scriptFile), "D"))
{
    MsgBox, 0x40030, Edit Scripts, The selected Creator script file is missing.
    return
}
project := LLARS_PackageSourceFolder(record) . "\Creator Project.llars"
if !FileExist(project)
{
    ; Not all Creator entries are guided-builder projects. No automatic AHK
    ; reconstruction or unsafe overwrite is attempted for hand-written code.
    MsgBox, 0x40024, Edit Creator Script, This script has no saved Guided Builder project. You can edit its source in Notepad instead. No script will be run.`n`nOpen the .ahk file in Notepad?
    IfMsgBox, No
        return
    Run, % "notepad.exe """ . scriptFile . """",, UseErrorLevel
    if (ErrorLevel)
        MsgBox, 0x40030, Edit Scripts, Windows could not open Notepad.
    else
        Gosub, EditScriptsClose
    return
}
; Detect even a hidden Generator main window while its sequence editor is
; active. Never let #SingleInstance Force discard an unsaved Creator project.
previousHidden := A_DetectHiddenWindows
DetectHiddenWindows, On
existingGenerator := WinExist("LLARS Script Generator ahk_class AutoHotkeyGUI")
DetectHiddenWindows, %previousHidden%
if (existingGenerator)
{
    WinShow, % "ahk_id " . existingGenerator
    WinActivate, % "ahk_id " . existingGenerator
    MsgBox, 0x40030, Edit Scripts, The Script Generator is already open. To protect unsaved work, use its Open Existing Project control or close it and choose Edit Scripts again.
    return
}
creatorPath := A_ScriptDir . "\Templates\Script Generator.ahk"
if !FileExist(creatorPath)
{
    MsgBox, 0x40030, Edit Scripts, The LLARS Script Generator is missing.
    return
}
; Pass an inert path argument. The Generator checks that the selected script
; belongs to this LLARS installation and has a valid saved Creator project.
Run, % """" . A_AhkPath . """ """ . creatorPath . """ """ . scriptFile . """", %A_ScriptDir%, UseErrorLevel
if (ErrorLevel)
{
    MsgBox, 0x40030, Edit Scripts, Could not open the Script Generator.
    return
}
Gosub, EditScriptsClose
return


; The Edit Scripts window uses its dedicated managed-script metadata form.
LLARS_EditImportedShow(name)
{
    global LLARSEditScriptsHwnd, LLARSEditImportedName
    global LLARSEditManagedName, LLARSEditManagedCategory, LLARSEditManagedDifficulty
    global LLARSEditManagedAuthor, LLARSEditManagedDescription
    global LLARSEditManagedSaveHwnd, LLARSEditManagedCloseHwnd, LLARSEditGitHubHwnd
    record := LLARS_SelectorGetRecord(name)
    if !LLARS_ImportIsManaged(record)
    {
        MsgBox, 0x40030, Edit Scripts, Only registered imported scripts can be edited here.
        return
    }
    LLARSEditImportedName := record.Name
    Gui, EditScripts:Destroy
    Gui, EditScripts:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSEditScriptsHwnd, Edit Scripts
    Gui, EditScripts:Margin, 0, 0
    LLARS_VisualPrepare("EditScripts")
    LLARS_VisualModalHeader("EditScripts", 600, "EDIT IMPORTED SCRIPT")
    showGitHub := LLARS_GitHubUpdateCandidate(record)
    ; The GitHub-update action adds one extra row; include every button in
    ; the white card instead of letting the footer overlap its lower border.
    LLARS_VisualCard("EditScripts", 12, 84, 576, showGitHub ? 562 : 509)
    Gui, EditScripts:Font, s12 Bold c152039, Segoe UI
    Gui, EditScripts:Add, Text, x28 y101 w540 h28 BackgroundTrans, Edit script details
    Gui, EditScripts:Font, s10 Norm c40546A, Segoe UI
    Gui, EditScripts:Add, Text, x28 y135 w535 h43 +Wrap BackgroundTrans, Changes are saved only when you press Save Details. The .ahk source is not modified or executed.
    Gui, EditScripts:Font, s10 Norm c24324A, Segoe UI
    Gui, EditScripts:Add, Text, x28 y192 w122 h24 BackgroundTrans, Display name
    Gui, EditScripts:Add, Edit, x164 y188 w406 h30 vLLARSEditManagedName, % record.Name
    Gui, EditScripts:Add, Text, x28 y235 w120 h24 BackgroundTrans, Category
    Gui, EditScripts:Add, Edit, x164 y231 w209 h30 vLLARSEditManagedCategory, % record.Category
    Gui, EditScripts:Add, Text, x379 y235 w71 h24 BackgroundTrans, Difficulty
    difficulties := "Easy|Intermediate|Hard"
    Gui, EditScripts:Add, DropDownList, x457 y231 w113 r3 vLLARSEditManagedDifficulty, %difficulties%
    GuiControl, EditScripts:ChooseString, LLARSEditManagedDifficulty, % record.Difficulty
    Gui, EditScripts:Add, Text, x28 y278 w122 h24 BackgroundTrans, Author
    Gui, EditScripts:Add, Edit, x164 y274 w406 h30 vLLARSEditManagedAuthor, % record.Author
    Gui, EditScripts:Add, Text, x28 y321 w122 h24 BackgroundTrans, Description
    Gui, EditScripts:Add, Edit, x164 y317 w406 h96 +Multi vLLARSEditManagedDescription, % record.Description
    Gui, EditScripts:Font, s10 Norm c40546A, Segoe UI
    Gui, EditScripts:Add, Text, x28 y425 w541 h40 +Wrap BackgroundTrans, Imported files stay in their managed folder. View Folder opens that copy; Unregister keeps the files.
    topRow := showGitHub ? 525 : 474
    bottomRow := showGitHub ? 585 : 534
    if (showGitHub)
    {
        sourceFile := LLARS_PackageSourceFolder(record) . "\LLARS-GitHub-Source.ini"
        updateCaption := FileExist(sourceFile) ? "Check for GitHub Updates" : "Link GitHub Updates"
        Gui, EditScripts:Add, Button, x28 y473 w542 h37 +HwndLLARSEditGitHubHwnd gEditScriptsGitHub, %updateCaption%
        LLARS_VisualRegisterButton(LLARSEditGitHubHwnd, updateCaption, true)
    }
    Gui, EditScripts:Font, s10 Bold c152039, Segoe UI
    Gui, EditScripts:Add, Button, % "x28 y" . topRow . " w171 h34 gEditScriptsBack", Choose Another Script
    Gui, EditScripts:Add, Button, % "x215 y" . topRow . " w171 h34 gEditScriptsView", View Folder
    Gui, EditScripts:Add, Button, % "x402 y" . topRow . " w168 h34 gEditScriptsRemove", Unregister
    Gui, EditScripts:Add, Button, % "x28 y" . bottomRow . " w208 h38 +HwndLLARSEditManagedSaveHwnd gEditScriptsSave", Save Details
    Gui, EditScripts:Add, Button, % "x247 y" . bottomRow . " w170 h38 gEditScriptsInstructions", Edit Instructions
    Gui, EditScripts:Add, Button, % "x428 y" . bottomRow . " w142 h38 +HwndLLARSEditManagedCloseHwnd gEditScriptsClose", Close
    LLARS_VisualRegisterButton(LLARSEditManagedSaveHwnd, "Save Details", true)
    LLARS_VisualRegisterButton(LLARSEditManagedCloseHwnd, "Close", true)
    LLARS_VisualStyleControls(LLARSEditScriptsHwnd)
    height := showGitHub ? 660 : 608
    Gui, EditScripts:Show, % "w600 h" . height . " Center", Edit Scripts
    LLARS_VisualFinish("EditScripts")
    LLARS_VisualPaintReady(LLARSEditScriptsHwnd)
}

EditScriptsBack:
LLARSEditImportedName := ""
LLARS_EditScriptsShow()
return

EditScriptsSave:
record := LLARS_SelectorGetRecord(LLARSEditImportedName)
if !LLARS_ImportIsManaged(record)
{
    MsgBox, 0x40030, Edit Scripts, The imported script is no longer registered.
    return
}
GuiControlGet, editName, EditScripts:, LLARSEditManagedName
GuiControlGet, editCategory, EditScripts:, LLARSEditManagedCategory
GuiControlGet, editDifficulty, EditScripts:, LLARSEditManagedDifficulty
GuiControlGet, editAuthor, EditScripts:, LLARSEditManagedAuthor
GuiControlGet, editDescription, EditScripts:, LLARSEditManagedDescription
editVersion := record.HasKey("Version") && record.Version != "" ? record.Version : "1.0.0"
if !LLARS_ImportUpdateMetadata(A_ScriptDir, record, editName, editDifficulty, editDescription, editCategory, editError, editAuthor, editVersion)
{
    MsgBox, 0x40030, Edit Scripts, %editError%
    return
}
if (editName != LLARSEditImportedName)
{
    LLARS_SelectorFavorites := LLARS_SelectorReplacePreference(LLARS_SelectorFavorites, LLARSEditImportedName, editName)
    LLARS_SelectorRecent := LLARS_SelectorReplacePreference(LLARS_SelectorRecent, LLARSEditImportedName, editName)
    if !LLARS_SelectorSavePreferences()
        MsgBox, 0x40030, Edit Scripts, Details saved but Favorites/Recent could not be saved. Check LLARS Config.ini permissions.
}
if !LLARS_SelectorRefreshRegistry(editName)
{
    MsgBox, 0x40030, Edit Scripts, Details were saved but the Library could not refresh. Restart LLARS.
    Gosub, EditScriptsClose
    return
}
Gosub, EditScriptsClose
LLARS_SelectorShowImportedInMyScripts(editName)
return

EditScriptsGitHub:
LLARSGitHubQuickMode := false
record := LLARS_SelectorGetRecord(LLARSEditImportedName)
if LLARS_GitHubUpdateCandidate(record)
    LLARS_GitHubUpdateStart(record)
return

; Direct My Scripts action: use the already selected managed GitHub import.
; Never start code, change files, or force the user into Edit Scripts.
HubPreviewCheckGitHub:
record := LLARS_SelectorGetRecord(LLARS_HubSelected)
GuiControlGet, currentView, 1:, SelectorView
if (currentView != "My Scripts" || !LLARS_GitHubUpdateCandidate(record))
    return
LLARSGitHubQuickMode := true
LLARS_GitHubUpdateStart(record)
return

EditScriptsView:
record := LLARS_SelectorGetRecord(LLARSEditImportedName)
if !LLARS_ImportIsManaged(record)
    return
folder := LLARS_PackageSourceFolder(record)
if (FileExist(folder) && InStr(FileExist(folder), "D") && LLARS_ImportSafePath(folder))
    Run, % "explorer.exe """ . folder . """"
return

EditScriptsRemove:
record := LLARS_SelectorGetRecord(LLARSEditImportedName)
if !LLARS_ImportIsManaged(record)
    return
MsgBox, 0x40024, Unregister Imported Script, % "Remove '" . record.Name . "' from My Scripts?`n`nThe script folder and all its files will NOT be deleted."
IfMsgBox, No
    return
if !LLARS_ImportUnregister(A_ScriptDir, record, removeError)
{
    MsgBox, 0x40030, Edit Scripts, %removeError%
    return
}
if !LLARS_SelectorRefreshRegistry()
{
    MsgBox, 0x40030, Edit Scripts, The registration was removed but the Library could not refresh. Restart LLARS.
    Gosub, EditScriptsClose
    return
}
Gosub, EditScriptsClose
GuiControl, 1:ChooseString, SelectorView, My Scripts
LLARS_HubFilter()
LLARS_HubPage("Library")
return

EditScriptsInstructions:
record := (LLARSEditImportedName != "") ? LLARS_SelectorGetRecord(LLARSEditImportedName) : LLARS_EditScriptsSelected()
if !IsObject(record)
{
    MsgBox, 0x40030, Edit Instructions, Select a script from the list first.
    return
}
if LLARS_ImportIsManaged(record)
{
    ; Managed paths are validated by the existing instruction helper.
    if !LLARS_CustomInstructionsEnsure(record, guideError)
    {
        MsgBox, 0x40030, Edit Instructions, %guideError%
        return
    }
    guide := LLARS_PackageSourceFolder(record) . "\Instructions.txt"
}
else
{
    ; Never write into shipped scripts or outside the Creator project folder.
    folder := LLARS_PackageSourceFolder(record)
    guide := folder . "\Instructions.txt"
    ; LLARS_ImportSafePath requires existing components; for a brand-new
    ; Instructions.txt validate its parent, and validate the file if it exists.
    if (!LLARS_ImportSafePath(folder) || (FileExist(guide) && (InStr(FileExist(guide), "D") || !LLARS_ImportSafePath(guide))))
    {
        MsgBox, 0x40030, Edit Instructions, The Creator script's instruction path is not safe to edit.
        return
    }
    if !FileExist(guide)
    {
        ; Avoid touching source code: create only a missing setup guide.
        content := LLARS_CustomInstructionsTemplate(record.Name)
        file := FileOpen(guide, "w", "UTF-8")
        if !IsObject(file)
        {
            MsgBox, 0x40030, Edit Instructions, Could not create the setup instructions file.
            return
        }
        file.Write(content)
        file.Close()
    }
}
Run, % "notepad.exe """ . guide . """",, UseErrorLevel
if (ErrorLevel)
    MsgBox, 0x40030, Edit Instructions, Windows could not open the instructions in Notepad.
return

EditScriptsClose:
EditScriptsGuiClose:
EditScriptsGuiEscape:
LLARS_GitHubUpdateCleanup()
Gui, GitHubUpdate:Destroy
Gui, GitHubLink:Destroy
Gui, EditScripts:Destroy
LLARSEditImportedName := ""
LLARSEditScriptsHwnd := 0
LLARSEditScriptChoices := []
return


HubGoSettings:
LLARS_HubPage("Settings")
return

HubSettingsHeader:
Gosub, SelectorHeaderPreferences
return

HubSettingsInput:
LLARS_InputSettingsContext := "Launcher"
Gosub, InputSettings
return

HubSettingsTargeting:
LLARS_TargetingShow()
return

HubSettingsGlobalHotkeys:
LLARS_LauncherHotkeysShow()
return

HubSettingsConfig:
Run, % "notepad.exe """ . A_ScriptDir . "\LLARS Config.ini" . """"
return

HubSettingsBackup:
configBackupError := ""
if LLARS_RunConfigBackup(A_ScriptDir, true, configBackupError)
    MsgBox, 0x40040, LLARS Configuration, Backup completed. Existing backups were rotated by LLARS's standard backup tool.
else
    MsgBox, 0x40010, LLARS Configuration, % "Backup failed: " . configBackupError
return

HubSettingsVerify:
verifyResult := LLARS_VerifyInstallation(A_ScriptDir, true)
verifyMessage := LLARS_IntegrityResultText(verifyResult)
if (verifyResult.Status = "PASS")
    MsgBox, 0x40040, LLARS - Verify Files, %verifyMessage%
else
    MsgBox, 0x40030, LLARS - Verify Files, %verifyMessage%
return

HubSettingsUpdate:
; Startup already performs its one-time automatic check. This action
; intentionally opens the official release page rather than promising
; a second check that the updater would suppress in this session.
Run, https://github.com/Gubna-Tech/RuneScape/releases/latest
return

HubSettingsFolder:
Run, % "explorer.exe """ . A_ScriptDir . """"
return

HubSettingsDiscord:
Run, https://discord.gg/Wmmf65myPG
return

HubSettingsLicense:
licensePath := A_ScriptDir . "\LICENSE"
if FileExist(licensePath)
    Run, % "notepad.exe """ . licensePath . """"
else
    MsgBox, 0x40030, LLARS - Project Help, LICENSE is missing. Use Verify Files to check this installation.
return


LLARS_TargetingModeChanged:
LLARS_TargetingUpdateEdit()
return

LLARS_TargetingSaveButton:
LLARS_TargetingSave()
return

LLARS_TargetingCloseButton:
TargetingGuiClose:
TargetingGuiEscape:
Gui, Targeting:Destroy
return

#Include %A_ScriptDir%\Core\LLARS_InputSettingsUI.ahk
#Include %A_ScriptDir%\Core\LLARS_LauncherGlobalHotkeysUI.ahk

HubOpenRecent:
; ListBox A_EventInfo identifies the item actually double-clicked, even
; before Windows has committed a new single-click selection.
if (A_GuiEvent = "DoubleClick" && A_EventInfo > 0 && LLARS_HubHomeSelect("Recent", A_EventInfo))
    Gosub, Select
return

HubOpenFavorite:
if (A_GuiEvent = "DoubleClick" && A_EventInfo > 0 && LLARS_HubHomeSelect("Favorite", A_EventInfo))
    Gosub, Select
return

HubHomeRecentLibrary:
LLARS_HubHomeViewInLibrary("Recent")
return

HubHomeFavoriteLibrary:
LLARS_HubHomeViewInLibrary("Favorite")
return

HubHomeRecentOpen:
if LLARS_HubHomeSelect("Recent")
    Gosub, Select
return

HubHomeFavoriteOpen:
if LLARS_HubHomeSelect("Favorite")
    Gosub, Select
return

HubLibraryChanged:
LLARS_HubFilter()
LLARS_HubNavigationUpdate()
return

HubLibrarySelected:
if (A_GuiEvent = "ColClick")
{
    SetTimer, HubLibraryPreviewDeferred, Off
    LLARS_HubSortClick(A_EventInfo)
    return
}
; AHK v1 ListView dispatches BOTH the ordinary DoubleClick notification
; and (with AltSubmit) the alternative A/activation notification. Neither is
; guaranteed to be the only one emitted on every supported Windows build.
; Handle either notification without triggering duplicate launches.
; Keep first-click preview deferred, so expensive guide repaint never steals
; the second click from Windows.
if (A_GuiEvent != "A" && A_GuiEvent != "DoubleClick"
    && A_GuiEvent != "Normal"
    && !(A_GuiEvent = "I" && InStr(ErrorLevel, "S", true)))
    return
Gui, 1:ListView, HubLibraryLV
selectedRow := (A_EventInfo > 0) ? A_EventInfo : LV_GetNext(0)
if (selectedRow < 1 || selectedRow > LV_GetCount())
    return
LV_GetText(selectedName, selectedRow, 1)
if !IsObject(LLARS_SelectorGetRecord(selectedName))
    return
if (A_GuiEvent = "A" || A_GuiEvent = "DoubleClick")
{
    ; A_EventInfo=0 indicates background/empty space, not an actual row.
    if (A_EventInfo < 1)
        return
    LLARS_HubQueueLibraryOpen(selectedName)
    return
}
; Selection alone must never launch. Wait until the system doubleclick
; interval has elapsed to perform expensive preview work.
LLARS_HubPendingPreview := selectedName
previewWait := -(DllCall("GetDoubleClickTime", "UInt") + 40)
SetTimer, HubLibraryPreviewDeferred, Off
SetTimer, HubLibraryPreviewDeferred, %previewWait%
return

HubLibraryOpenQueued:
SetTimer, HubLibraryOpenQueued, Off
if (LLARS_HubLaunchRequestedName != "")
    Gosub, Select
return

HubLibraryPreviewDeferred:
SetTimer, HubLibraryPreviewDeferred, Off
if (LLARS_HubCurrentPage != "Library" || LLARS_HubPendingPreview = "")
    return
Gui, 1:ListView, HubLibraryLV
pendingRow := LV_GetNext(0)
if (pendingRow < 1)
    return
LV_GetText(pendingName, pendingRow, 1)
if (pendingName = LLARS_HubPendingPreview)
    LLARS_HubSelect(pendingName)
LLARS_HubPendingPreview := ""
return

HubPreviewOverview:
LLARS_HubPreviewTabSwitch(1)
return

HubPreviewShowGuide:
LLARS_HubPreviewTabSwitch(2)
return

HubPreviewShowInfo:
LLARS_HubPreviewTabSwitch(3)
return

; Personal notes are entirely separate from official guides and package metadata.
HubPersonalNotesOpen:
LLARS_HubPersonalNotesShow()
return

HubPersonalNotesSave:
GuiControlGet, personalNoteText, HubNotes:, LLARS_HubNotesInput
if LLARS_HubPersonalNotesSave(personalNoteText)
{
    Gosub, HubPersonalNotesClose
    ; Refresh only the notes filter so clearing/adding notes is immediately visible.
    GuiControlGet, notesView, 1:, SelectorView
    if (notesView = "With Notes" && LLARS_HubCurrentPage = "Library")
        LLARS_HubFilter()
}
return

HubPersonalNotesClose:
HubNotesGuiClose:
HubNotesGuiEscape:
Gui, HubNotes:Destroy
LLARS_HubNotesHwnd := 0
return

HubOpenScript:
Gosub, Select
return

HubReadDescription:
LLARS_HubDescriptionDialog()
return

HubDescriptionClose:
HubDescriptionGuiClose:
HubDescriptionGuiEscape:
Gui, HubDescription:Destroy
LLARS_HubDescriptionHwnd := 0
return

HubAddFavorite:
Gosub, SelectorToggleFavorite
return

; Click the E/M/H icon or its label to apply the existing difficulty filter.
; Clicking an already selected rank clears only the difficulty filter.
HubQuickDifficultyEasy:
LLARS_HubQuickDifficulty("Easy")
return

HubQuickDifficultyIntermediate:
LLARS_HubQuickDifficulty("Intermediate")
return

HubQuickDifficultyHard:
LLARS_HubQuickDifficulty("Hard")
return

HubClearSearch:
Gosub, SelectorClearFilters
return

LauncherEscape:
if (LLARSSetupReviewHwnd && DllCall("user32\IsWindow", "Ptr", LLARSSetupReviewHwnd))
{
    Gosub, SetupReviewClose
    return
}
if (LLARS_HubDescriptionHwnd && DllCall("user32\IsWindow", "Ptr", LLARS_HubDescriptionHwnd))
{
    Gui, HubDescription:Destroy
    LLARS_HubDescriptionHwnd := 0
    return
}
if (LLARSSelectorAddHwnd && DllCall("user32\IsWindow", "Ptr", LLARSSelectorAddHwnd))
{
    Gosub, LauncherAddGuiClose
    return
}
if (LLARSEditScriptsHwnd && DllCall("user32\IsWindow", "Ptr", LLARSEditScriptsHwnd))
{
    Gosub, EditScriptsClose
    return
}
if (LLARSPackageInventoryHwnd && DllCall("user32\IsWindow", "Ptr", LLARSPackageInventoryHwnd))
{
    Gosub, PackageInventoryClose
    return
}
if (LLARSPackageExportHwnd && DllCall("user32\IsWindow", "Ptr", LLARSPackageExportHwnd))
{
    Gosub, PackageExportCancel
    return
}
if WinExist("Instructions - ahk_class AutoHotkeyGUI")
{
    Gosub, LauncherGuideClose
    return
}
Gosub, Exit
return

SelectorShowOverview:
LLARS_SelectorTabChanged(1)
return

SelectorShowSetup:
LLARS_SelectorTabChanged(2)
return

SelectorShowManage:
LLARS_SelectorTabChanged(3)
return

LLARS_SelectorTabChanged(index)
{
    LLARS_HubPage("Library")
    LLARS_HubPreviewTabSwitch(index)
}

SelectorAddScript:
Gui, LauncherAdd:Destroy
Gui, LauncherAdd:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSSelectorAddHwnd, Add a Script to LLARS
Gui, LauncherAdd:Margin, 0, 0
LLARS_VisualPrepare("LauncherAdd")
Gui, LauncherAdd:Color, FFFFFF, FFFFFF
LLARS_VisualModalHeader("LauncherAdd", 570, "ADD A SCRIPT TO YOUR LIBRARY")
Gui, LauncherAdd:Font, s11 Bold c152039, Segoe UI
Gui, LauncherAdd:Add, Text, x28 y94 w512 h28 BackgroundTrans, Import an exported LLARS package (.zip)
Gui, LauncherAdd:Font, s10 Norm c24324A, Segoe UI
Gui, LauncherAdd:Add, Text, x28 y126 w510 h72 +Wrap BackgroundTrans, Use a ZIP made with LLARS Share Scripts (one script or a library of scripts). Each script package should contain its Instructions.txt, creator info, and required assets. Import preserves the shared setup information; review it before running.
Gui, LauncherAdd:Add, Button, x29 y203 w245 h35 gLauncherAddPackage hwndLLARSSelectorAddPackageHwnd, Import LLARS Package...
LLARS_VisualDivider("LauncherAdd", 29, 256, 508)
Gui, LauncherAdd:Font, s11 Bold c152039, Segoe UI
Gui, LauncherAdd:Add, Text, x28 y268 w512 h27 BackgroundTrans, Add a non-LLARS AutoHotkey script (.ahk)
Gui, LauncherAdd:Font, s10 Norm c24324A, Segoe UI
Gui, LauncherAdd:Add, Text, x28 y298 w509 h49 +Wrap BackgroundTrans, Choose a local .ahk file and its assets. Review the author and script details, and optionally write setup instructions before importing.
Gui, LauncherAdd:Add, Button, x29 y348 w245 h34 gLauncherAddAHK hwndLLARSSelectorAddAHKHwnd, Add External .ahk...
LLARS_VisualDivider("LauncherAdd", 29, 396, 508)
Gui, LauncherAdd:Font, s11 Bold c152039, Segoe UI
Gui, LauncherAdd:Add, Text, x28 y406 w512 h27 BackgroundTrans, Import a public GitHub script
Gui, LauncherAdd:Font, s10 Norm c24324A, Segoe UI
Gui, LauncherAdd:Add, Text, x28 y433 w510 h43 +Wrap BackgroundTrans, Paste a repository or .ahk file link. Choose a script, review its code and companion files, then confirm the import. Nothing is run or auto-updated.
Gui, LauncherAdd:Add, Button, x29 y482 w245 h34 gLauncherAddGitHub, From GitHub...
Gui, LauncherAdd:Font, s10 Bold c152039, Segoe UI
Gui, LauncherAdd:Add, Text, x354 y480 w187 h38 +Border Disabled BackgroundF4F7FA
Gui, LauncherAdd:Add, Button, x356 y482 w183 h34 +0x800000 gLauncherAddGuiClose hwndLLARSSelectorAddCancelHwnd, Cancel
Gui, LauncherAdd:Show, w570 h535 Center, Add a Script to LLARS
LLARS_VisualFinish("LauncherAdd")
return

LauncherAddPackage:
Gosub, LauncherAddGuiClose
Gosub, SelectorImportPackage
return

LauncherAddAHK:
; Select the local .ahk BEFORE opening the final Import Scripts details form.
; Cancel leaves the Add a Script chooser available instead of an empty form.
Gui, LauncherAdd:Default
Gui, +OwnDialogs
FileSelectFile, selectedSource, 3,, Choose an AutoHotkey script, AutoHotkey Script (*.ahk)
if (selectedSource = "")
    return
if (!FileExist(selectedSource) || InStr(FileExist(selectedSource), "D") || !RegExMatch(selectedSource, "i)\.ahk$") || !LLARS_ImportSafePath(selectedSource))
{
    MsgBox, 0x40030, Add a Script, Select an existing .ahk file to continue.
    return
}
Gosub, LauncherAddGuiClose
LLARS_CustomScriptsShow(true)
LLARS_CustomScriptsLoadLocal(selectedSource)
Gui, CustomScripts:Show, w480 h575 Center, Import Scripts
LLARS_VisualPaintReady(LLARSCustomHwnd)
return

LauncherAddGitHub:
Gosub, LauncherAddGuiClose
; The GitHub path builds the metadata form hidden. It stays invisible until
; the downloaded entry point has passed validation and been selected.
LLARS_CustomScriptsShow(true)
LLARS_GitHubUrlShow()
return

LauncherAddGuiClose:
LauncherAddGuiEscape:
Gui, LauncherAdd:Destroy
LLARSSelectorAddHwnd := 0
return

SelectorCreateScript:
; Focus an already-open Creator rather than replacing unsaved work.
IfWinExist, LLARS Script Generator ahk_class AutoHotkeyGUI
{
    WinRestore, LLARS Script Generator ahk_class AutoHotkeyGUI
    WinActivate, LLARS Script Generator ahk_class AutoHotkeyGUI
    ExitApp
}
creatorPath := A_ScriptDir . "\Templates\Script Generator.ahk"
if !FileExist(creatorPath)
{
    MsgBox, 16, LLARS Launcher, The Script Generator is missing from the Templates folder.
    return
}
Run, "%A_AhkPath%" "%creatorPath%", %A_ScriptDir%, UseErrorLevel
if (ErrorLevel)
{
    MsgBox, 16, LLARS Launcher, Could not open the Script Generator. Check that AutoHotkey and the Templates folder are available.
    return
}
ExitApp



; Builds the single authoritative in-code catalog used by list, info, and launch paths.
LLARS_SelectorBuildRegistry()
{
	registry := {Entries: [], ByName: {}}
	LLARS_SelectorRegistryAdd(registry, "AFK Combat", "AFK Combat", "Intermediate", "Uses Agro pots/flasks to stay in combat for a predetermined length of time. Other pots/flasks can be used by changing the Config.ini", "AFK Combat", "AFK Combat.ahk", "Combat")
	LLARS_SelectorRegistryAdd(registry, "Alchemy", "Alchemy", "Easy", "Low/High Alchs a selected item(s) in your inventory for a predetermined amount of times.", "Alchemy", "Alchemy.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Amulet Stringer", "Amulet Stringer", "Easy", "Strings amulets by using in-game bank preset to make a predetermined amount of inventories of jewellery.", "Amulet Stringer", "Amulet Stringer.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Anti-AFK", "Anti-AFK", "Easy", "Moves the mouse within the RuneScape client border, based on a random timer configured through Config.ini", "Anti-AFK", "Anti-AFK.ahk", "Utility")
	LLARS_SelectorRegistryAdd(registry, "Armour Crafter", "Armour Crafter", "Intermediate", "Crafts your selected armour for a predetermined amount of runs.", "Armour Crafter", "Armour Crafter.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Arrow Fletcher", "Arrow Fletcher", "Easy", "Adds the tip to a headless arrow. Can be used for darts and/or bolts.", "Arrow Fletcher", "Arrow Fletcher.ahk", "Fletching")
	LLARS_SelectorRegistryAdd(registry, "Ash to Incense", "Ash to Incense", "Easy", "Adds ash to an already crafted incense stick. Use this after 'Incense Crafter' and before 'Herb to Incense'.", "Incense\Ash to Incense", "Ash to Incense.ahk", "Firemaking")
	LLARS_SelectorRegistryAdd(registry, "AutoClicker", "AutoClicker", "Easy", "Clicks randomly within a predetermined coordinate range set by the user. Timer for the clicks can be changed in the Config.ini", "AutoClicker", "AutoClicker.ahk", "Utility")
	LLARS_SelectorRegistryAdd(registry, "AutoTele", "AutoTele", "Easy", "Casts the same Teleportation spell a set number of times using hotkeys.", "AutoTele", "AutoTele.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Bake Pie - Lunar Spell", "Bake Pie", "Easy", "Bakes all uncooked pies in your inventory.", "Lunar Spells\Bake Pie", "Bake Pie.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Bar Smelter", "Bar Smelter", "Intermediate", "Creates metal bars, type of bar is set by the user as is the run count.", "Bar Smelter", "Bar Smelter.ahk", "Smithing")
	LLARS_SelectorRegistryAdd(registry, "Bar Smelter - Smelting Gloves", "Smelting Glove", "Intermediate", "Uses the Smelting Gauntlets from Family Crest Quest to make Gold Bars. Smelted Gold Bars go to metal bank and not inventory.", "Bar Smelter", "Smelting Glove.ahk", "Smithing")
	LLARS_SelectorRegistryAdd(registry, "Agility - Barbarian - Advanced", "Barbarian Course", "Hard", "Runs laps of the Barbarian - Advanced agility course. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Barbarian\Advanced", "Barbarian Course.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Agility - Barbarian - Basic", "Barbarian Course", "Hard", "Runs laps of the Barbarian - Basic agility course. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Barbarian\Basic", "Barbarian Course.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Bones 2 Bananas", "Bones 2 Bananas", "Easy", "Turns all normal bones, big bones and monkey bones in your inventory into bananas.", "Bones 2 Bananas", "Bones 2 Bananas.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Bow Cutter", "Bow Cutter", "Intermediate", "Cuts logs into unstrung bows. Use 'Bow Stringer' to string the bows after.", "Bow Cutter", "Bow Cutter.ahk", "Fletching")
	LLARS_SelectorRegistryAdd(registry, "Bow Stringer", "Bow Stringer", "Easy", "Combines bowstring with unstrung bows using the in-game bank preset hotkey.", "Bow Stringer", "Bow Stringer.ahk", "Fletching")
	LLARS_SelectorRegistryAdd(registry, "Brick Maker - Fort Forinthry", "Limestone Brick", "Hard", "Cuts limtestone into limestone bricks using the stonecutter.", "Fort Forinthry\Limestone Brick", "Brick Maker.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Agility - Burthorpe", "Burthorpe", "Hard", "Runs laps of the Burthorpe agility course. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Burthorpe", "Burthorpe.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Candle Crafter", "Candle Crafter", "Easy", "Crafts candles for the Necromancy skill.", "Necromancy\Candle Crafter", "Candle Crafter.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Clay Form - Crafting Guild", "Clay Form", "Hard", "Walks from the unlocked Crafting Guild bank chest to a pottery wheel, forms the selected clay recipe, and returns to the bank each inventory.", "Crafting Guild\Clay\Clay Form", "Clay Form.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Clay Fire - Crafting Guild", "Clay Fire", "Hard", "Walks from the unlocked Crafting Guild bank chest to the pottery oven, fires pottery, and returns to the bank each inventory.", "Crafting Guild\Clay\Clay Fire", "Clay Fire.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Clay Fire + Form - Crafting Guild", "Clay Fire + Form", "Hard", "Forms pottery at the Crafting Guild pottery wheel, fires it at the pottery oven, and banks the finished items each inventory.", "Crafting Guild\Clay\Fire + Form", "Fire + Form.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Herb Cleaner - Skillcape", "Skillcape Cleaner", "Easy", "Uses the 99/120 Herblore Skillcape to instantly clean a full inventory of dirty herbs. Requires the Skillcape to be worn.", "Herb Cleaner - Skillcape", "Skillcape Cleaner.ahk", "Herblore")
	LLARS_SelectorRegistryAdd(registry, "Cooking - Burthorpe", "Cooking", "Hard", "Walks between the Range and main bank in Burthorpe to cook an inventory of food. Fort Forinthry cooking is recommended over this script.", "Cooking", "Cooking.ahk", "Cooking")
	LLARS_SelectorRegistryAdd(registry, "Cooking - Fort Forinthry", "Cooking", "Hard", "Cooks food at the Fort using the bank chest next to the Range.", "Fort Forinthry\Cooking", "Cooking.ahk", "Cooking")
	LLARS_SelectorRegistryAdd(registry, "Fire Urn - Lunar Spell", "Fire Urn", "Easy", "Uses the Lunar Spell 'Fire Urn' to fire an inventory of unfired urns.", "Lunar Spells\Fire Urn", "Fire Urn.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Frame Maker - Fort Forinthry", "Frame Maker", "Hard", "Walks between the bank chest and woodworking bench to make frames.", "Fort Forinthry\Frame Maker", "Frame Maker.ahk", "Construction")
	LLARS_SelectorRegistryAdd(registry, "Generic Action Bar - No Banking", "Generic Action Bar - No Banking", "Easy", "Original action-bar cycle without banking. Existing Generic Action Bar settings remain in their original folder.", "Generic Action Bar", "Generic Action Bar.ahk", "Utility")
	LLARS_SelectorRegistryAdd(registry, "Generic Action Bar - Banking", "Generic Action Bar - Banking", "Easy", "Clicks a bank, waits, presses a bank preset hotkey, waits, then runs the original action-bar cycle.", "Generic Action Bar - Banking", "Generic Action Bar - Banking.ahk", "Utility")
	LLARS_SelectorRegistryAdd(registry, "Generic Action Bar - MES", "Generic Action Bar - MES", "Easy", "One-click bank preset loading with Menu Entry Swapper, followed by the original action-bar cycle.", "Generic Action Bar", "Generic Action Bar - MES.ahk", "Utility", "Scripts - Menu Entry Swapper", "Menu Entry Swapper")
	LLARS_SelectorRegistryAdd(registry, "Gem Cutter", "Gem Cutter", "Easy", "Cuts an inventory of uncut gems, opens the bank, withdraws more, and repeats.", "Gem Cutter", "Gem Cutter.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Glassblowing", "Glassblowing", "Intermediate", "Turns molten glass into your selected glass item. Crafts full inventories, banks, and repeats.", "Glassblowing", "Glassblowing.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Agility - Gnome - Advanced", "Gnome Course", "Hard", "Runs laps of the Gnome - Advanced agility course. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Gnome\Advanced", "Gnome Course.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Agility - Gnome - Basic", "Gnome Course", "Hard", "Runs laps of the Gnome - Basic agility course. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Gnome\Basic", "Gnome Course.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Herb to Incense", "Herb to Incense", "Easy", "Adds a herb to an ashy incense stick. Use 'Ash to Incense' first or ashy incense sticks from the Grand Exchange.", "Incense\Herb to Incense", "Herb to Incense.ahk", "Firemaking")
	LLARS_SelectorRegistryAdd(registry, "Herb Cleaner", "Herb Cleaner", "Easy", "Cleans full inventories of dirty herbs.", "Herb Cleaner", "Herb Cleaner.ahk", "Herblore")
	LLARS_SelectorRegistryAdd(registry, "Agility - Het's Oasis", "Het's Oasis", "Hard", "Runs laps of the Het's Oasis agility course. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Het's Oasis", "Het's Oasis.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Incense Crafter", "Incense Crafter", "Easy", "Cuts logs into incense sticks. Use this before 'Ash to Incense'.", "Incense\Incense Crafter", "Incense Crafter.ahk", "Firemaking")
	LLARS_SelectorRegistryAdd(registry, "Ink Crafter", "Ink Crafter", "Easy", "Crafts ink for the Necromancy skill.", "Necromancy\Ink Crafter", "Ink Crafter.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Jewellery Crafter - Lumbridge", "Jewellery Crafter", "Hard", "Runs between the Combat Academy bank chest and Lumbridge Furnace to craft your selected Jewellery. Follow Instructions and complete Setup before starting.", "Jewellery Crafter", "Jewellery Crafter.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Jewellery Crafter - Fort Forinthry", "Jewellery Crafter", "Hard", "Runs between the bank chest and furnace at the Fort to craft your selected Jewellery. Follow Instructions and complete Setup before starting.", "Fort Forinthry\Jewellery Crafter", "Jewellery Crafter.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Jewellery Enchanter", "Jewel Enchant", "Easy", "Casts the selected 'Enchanted Cast' spell to enchant jewellery in your inventory.", "Jewellery Enchant", "Jewel Enchant.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Jewellery Stringer - Lunar Spell", "String Jewellery", "Easy", "String an inventory of jewellery using the Lunar Spell.", "Lunar Spells\String Jewellery", "Jewel Stringer.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Plank + Refined - Fort Forinthry", "Plank + Refined", "Hard", "Cuts and refines the plank at the Fort.", "Fort Forinthry\Plank + Refined", "Plank + Refined.ahk", "Construction")
	LLARS_SelectorRegistryAdd(registry, "Plank Maker - Fort Forinthry", "Plank Maker", "Hard", "Cuts logs into planks using the sawmill at the Fort.", "Fort Forinthry\Plank Maker", "Plank Maker.ahk", "Construction")
	LLARS_SelectorRegistryAdd(registry, "Potion Mixer", "Potion Mixer", "Easy", "Combines an inventory of ingredients to make potions.", "Potion Mixer", "Potion Mixer.ahk", "Herblore")
	LLARS_SelectorRegistryAdd(registry, "Prayer", "Prayer", "Easy", "Buries an inventory of bones or scatters an inventory of ashes. This is a bank-standing script and does not work with altars.", "Prayer", "Prayer.ahk", "Prayer")
	LLARS_SelectorRegistryAdd(registry, "Pyre Crafter", "Pyre Crafter", "Easy", "Adds Sacred Oil to logs to craft Pyre Logs.", "Pyre Crafter", "Pyre Crafter.ahk", "Firemaking")
	LLARS_SelectorRegistryAdd(registry, "Refined Plank - Fort Forinthry", "Refined Planks", "Hard", "Refines planks at the sawmill so they can be used to make frames.", "Fort Forinthry\Refined Plank", "Refined Plank.ahk", "Construction")
	LLARS_SelectorRegistryAdd(registry, "Rituals - Communion & Material - Focus Storage", "Rituals", "Hard", "Performs the Communion && Material ritual using the focus storage for material. Place materials for rituals into focus storage for this to work.", "Necromancy\Rituals\Communion & Material\Focus Storage", "Rituals.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Rituals - Communion & Material - Without Storage", "Rituals", "Hard", "Performs the Communion && Material ritual using the player inventory for material. Keep materials in your inventory and do not use the focus storage.", "Necromancy\Rituals\Communion & Material\Without Focus Storage", "Rituals.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Rituals - Ectoplasm - Focus Storage", "Rituals", "Hard", "Performs the Ectoplasm ritual using the focus storage for material. Place materials for rituals into focus storage for this to work.", "Necromancy\Rituals\Ectoplasm\Focus Storage", "Rituals.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Rituals - Ectoplasm - Without Storage", "Rituals", "Hard", "Performs the Ectoplasm ritual using the player inventory for material. Keep materials in your inventory and do not use the focus storage.", "Necromancy\Rituals\Ectoplasm\Without Focus Storage", "Rituals.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Rituals - Essence & Necroplasm - Focus Storage", "Rituals", "Hard", "Performs the Essence && Necroplasm ritual using the focus storage for material. Place materials for rituals into focus storage for this to work.", "Necromancy\Rituals\Essence & Necroplasm\Focus Storage", "Rituals.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Rituals - Essence & Necroplasm - Without Storage", "Rituals", "Hard", "Performs the Essence && Necroplasm ritual using the player inventory for material. Keep materials in your inventory and do not use the focus storage.", "Necromancy\Rituals\Essence & Necroplasm\Without Focus Storage", "Rituals.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Sift Soil - Lunar Spell", "Sift Soil", "Easy", "Uses the Lunar Spell Sift Soil to screen various soils.", "Lunar Spells\Sift Soil", "Sift Soil.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Slime Collector", "Slime Collector", "Easy", "Collects Buckets of Slime and uses them on magic/enchanted notepaper to note them before collecting more slime.", "Necromancy\Slime Collector - Notepaper", "Slime Collector.ahk", "Necromancy")
	LLARS_SelectorRegistryAdd(registry, "Smithing", "Smithing", "Intermediate", "An underpowered smithing script best used for making arrowheads and dart tips. Can be used to smith any item, but does not currently support reheating the forge.", "Smithing", "Smithing.ahk", "Smithing")
	LLARS_SelectorRegistryAdd(registry, "Stone Wall - Fort Forinthry", "Stone Wall", "Hard", "Turns limestone bricks into wall segments at the stonecutter in the Fort.", "Fort Forinthry\Stone Wall", "Stone Wall.ahk", "Construction")
	LLARS_SelectorRegistryAdd(registry, "Tele Grind - Lunar Spell - No Banking", "Tele Grind", "Easy", "Casts the Lunar Spell Telekinetic Grind to grind any eligible items in your inventory.", "Lunar Spells\Telekinetic Grind\Telekinetic Grind with No Banking", "Tele Grind.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Tele Grind - Lunar Spell - With Banking", "Tele Grind", "Easy", "Casts the Lunar Spell Telekinetic Grind to grind any eligible items in your inventory. Does not support banking, assumes items stack in inventory.", "Lunar Spells\Telekinetic Grind\Telekinetic Grind with Banking", "Tele Grind.ahk", "Magic")
	LLARS_SelectorRegistryAdd(registry, "Agility - Watchtower Shortcut", "Watchtower Shortcut", "Hard", "Runs laps of the Watchtower Shortcut. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Watchtower Shortcut", "Watchtower.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Agility - Wilderness", "Wilderness", "Hard", "Runs laps of the Wilderness agility course. Can be tricky to configure coordinates due to large amounts of walking.", "Agility\Wilderness", "Wilderness.ahk", "Agility")
	LLARS_SelectorRegistryAdd(registry, "Wine Maker", "Wine Maker", "Easy", "Combines jugs of water with grapes with make jugs of wine.", "Wine Maker", "Wine Maker.ahk", "Cooking")
	LLARS_SelectorRegistryAdd(registry, "Contract Binding", "Contract Binding", "Hard", "Creates Binding Contracts at the obelisk in Taverly.", "Contract Binding", "Contract Binding.ahk", "Summoning")
	LLARS_SelectorRegistryAdd(registry, "Fletching - Corrupted Magic Logs", "Fletching", "Easy", "Fletches corrupted magic logs. This method 'destroys' the log and leaves the inventory empty.", "Fletching - Corrupted Magic Logs", "Fletching.ahk", "Fletching")
	LLARS_SelectorRegistryAdd(registry, "Prifddinas - Cooking", "Cooking", "Hard", "Uses the bonfire in the Tower of Voices to cook.", "Prifddinas\Cooking", "Cooking.ahk", "Cooking")
	LLARS_SelectorRegistryAdd(registry, "Prifddinas - Firemaking", "Firemaking", "Hard", "Uses the bonfire in the Tower of Voices to burn logs.", "Prifddinas\Firemaking", "Firemaking.ahk", "Firemaking")
	LLARS_SelectorRegistryAdd(registry, "Spinning Wheel - Fort Forinthry", "Spinning Wheel", "Hard", "Crafts various items using the spinning wheel in the Rangers Workshop.", "Fort Forinthry\Spinning Wheel", "Spinning Wheel.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Spinning Wheel - Fungal Bowstring - Fort Forinthry", "Fungal Bowstring", "Easy", "Creates fungal bowstrings using the spinning wheel in the Rangers Workshop.", "Fort Forinthry\Spinning Wheel", "Fungal Bowstring.ahk", "Crafting")
	LLARS_SelectorRegistryAdd(registry, "Disassembly - Invention", "Disassembly", "Easy", "Disassembles items using a hotkey to gather materials for the Invention skill.", "Invention\Disassembly", "Disassembly.ahk", "Invention")
	LLARS_SelectorRegistryAdd(registry, "Sharp Shell Burning", "Sharp Shell Burning", "Easy", "Uses the Right-Click Ignite option on Sharp Shell Shards for Firemaking XP.", "Sharp Shell Burning", "Shell Burning.ahk", "Firemaking")
	LLARS_SelectorRegistryAdd(registry, "Archaeology - Excavate", "Archaeology - Excavate", "Hard", "Uses RuneScape Watchdog to monitor Archaeology XP and presses Space after the configured no-XP alert. Import its profile from Setup > Watchdog.", "Archaeology\Excavate", "Excavate.ahk", "Archaeology")
	LLARS_SelectorRegistryAdd(registry, "Croesus Front", "Croesus Front", "Hard", "Uses RuneScape Watchdog to monitor Hunter XP and clicks the configured Decaying Guard location after its no-XP alert. Import from Setup > Watchdog.", "Croesus Front", "Croesus Front.ahk", "Hunter")
	LLARS_SelectorRegistryAdd(registry, "Eternal Tree", "Eternal Tree", "Easy", "Finds and cuts Eternal Trees using built-in color detection, then tracks the selected tree until it is depleted before finding the next one.", "Eternal Tree", "Eternal Tree.ahk", "Woodcutting")
	LLARS_SelectorRegistryAdd(registry, "Waterfall Fishing", "Waterfall Fishing", "Hard", "Uses RuneScape Watchdog to monitor Fishing XP and clicks the configured fishing spot after its no-XP alert. Import from Setup > Watchdog.", "Waterfall Fishing", "Waterfall Fishing.ahk", "Fishing")
	LLARS_SelectorRegistryAdd(registry, "Divination - Divine Conversion - Monolith Power", "Divination - Divine Conversion - Monolith Power", "Easy", "Use RuneScape High Contrast Mode. Finds resources with enriched priority, tracks depletion, and handles full inventories using the Divine Conversion - Monolith Power.", "Divination\Divine Conversion - Monolith Power", "Divination - High Contrast.ahk", "Divination")
	LLARS_SelectorRegistryAdd(registry, "Divination - Normal - Non-Monolith Power", "Divination - Normal - Non-Monolith Power", "Easy", "Use RuneScape High Contrast Mode. Finds resources with enriched priority, tracks depletion, and handles full inventories using the Normal - Non-Monolith Power.", "Divination\Normal - Non-Monolith Power", "Divination - High Contrast.ahk", "Divination")
	; Menu Entry Swapper variants are separate launch targets and never replace the normal scripts.
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Amulet Stringer")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Armour Crafter")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Bones 2 Bananas")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Bow Cutter")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Bow Stringer")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Clay Form - Crafting Guild")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Clay Fire - Crafting Guild")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Clay Fire + Form - Crafting Guild")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Cooking - Burthorpe")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Fletching - Corrupted Magic Logs")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Cooking - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Frame Maker - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Jewellery Crafter - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Brick Maker - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Plank + Refined - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Plank Maker - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Refined Plank - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Spinning Wheel - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Stone Wall - Fort Forinthry")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Gem Cutter")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Glassblowing")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Herb Cleaner")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Herb Cleaner - Skillcape")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Ash to Incense")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Herb to Incense")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Incense Crafter")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Jewellery Crafter - Lumbridge")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Jewellery Enchanter")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Bake Pie - Lunar Spell")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Fire Urn - Lunar Spell")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Sift Soil - Lunar Spell")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Jewellery Stringer - Lunar Spell")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Tele Grind - Lunar Spell - With Banking")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Ink Crafter")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Potion Mixer")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Prayer")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Prifddinas - Cooking")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Prifddinas - Firemaking")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Pyre Crafter")
	LLARS_SelectorRegistryAddMenuEntrySwapper(registry, "Wine Maker")

	; Generator-managed entries join the one authoritative registry, rather
	; than maintaining a second independent Selector list or editing shipped rows.
	global LLARS_SelectorRegistryLoadError
	created := LLARS_CreatorRegistryRead(A_ScriptDir, LLARS_SelectorRegistryLoadError)
	if (LLARS_SelectorRegistryLoadError != "")
		return registry
	for _, item in created
	{
		; Deleted user scripts do not prevent the shipped Selector from opening.
		; If restored, their registered metadata becomes visible again.
		target := A_ScriptDir . "\" . item.RootDirectory . "\" . item.RelativeDirectory . "\" . item.FileName
		if !FileExist(target)
			continue
		added := LLARS_SelectorRegistryAdd(registry, item.Name, item.InfoTitle, item.Difficulty
			, item.Description, item.RelativeDirectory, item.FileName, item.Category
			, item.RootDirectory, item.ScriptFamily)
        added.Author := item.Author
        added.Origin := item.HasKey("Origin") ? item.Origin : ""
        added.Official := LLARS_OfficialDefaultMatch(target)
        added.OfficialMatch := added.Official
        added.Version := item.HasKey("Version") ? item.Version : ""
        added.PackageId := item.HasKey("PackageId") ? item.PackageId : ""
	}

	return registry
}

LLARS_SelectorRegistryAdd(ByRef registry, Name, InfoTitle, Difficulty, Description, RelativeDirectory, FileName, Category, RootDirectory := "Scripts", ScriptFamily := "Normal")
{
	scriptDir := A_ScriptDir . "\" . RootDirectory . "\" . RelativeDirectory
	scriptPath := scriptDir . "\" . FileName
	configPath := scriptDir . "\Config.ini"
    ; Startup-only one-pass scan; unusual INIs use the canonical shared scanner.
    capabilities := LLARS_SelectorCapabilitiesFast(configPath, scriptPath)
	record := {Name: Name, InfoTitle: InfoTitle, Difficulty: Difficulty, Description: Description, RelativeDirectory: RelativeDirectory, FileName: FileName, Category: Category
		, RootDirectory: RootDirectory, ScriptFamily: ScriptFamily
		, Capabilities: capabilities, SetupType: capabilities.SetupType, SetupText: capabilities.SetupText, RequiresLocalConfig: capabilities.RequiresLocalConfig, Official:true, OfficialMatch:false}
	registry.Entries.Push(record)
	registry.ByName[Name] := record
	return record
}


; Official scripts are the bundled catalog plus exact AHK byte matches to the
; shipping default-source manifest. Creator/package metadata is NOT authority.
; The manifest only authenticates code identity, not external download provenance.
LLARS_OfficialDefaultMatch(path)
{
    static sizes := {}, prepared := false
    if (!prepared)
    {
        prepared := true
        manifestPath := A_ScriptDir . "\Core\LLARS_OfficialScripts.manifest"
        FileRead, manifestData, %manifestPath%
        if (!ErrorLevel)
        {
            for _, line in StrSplit(manifestData, "`n")
            {
                line := Trim(line, "`r`n")
                if (line = "" || SubStr(line, 1, 1) = "#")
                    continue
                fields := StrSplit(line, A_Tab)
                if (fields.Length() != 3 || !RegExMatch(fields[2], "^\d+$") || !RegExMatch(fields[3], "i)^[a-f0-9]{64}$"))
                    continue
                key := fields[2]
                if !sizes.HasKey(key)
                    sizes[key] := {}
                sizes[key][fields[3]] := true
            }
        }
    }
    FileGetSize, byteCount, %path%
    if (ErrorLevel || !sizes.HasKey(byteCount))
        return false
    codeHash := LLARS_FileSHA256(path, hashError)
    return (codeHash != "" && sizes[byteCount].HasKey(codeHash))
}

; Startup-only capability discovery. The shared LLARS_ConfigCapabilityScan remains
; authoritative for editors, scripts, Creator, and unusual user configurations.
; Read each simple local INI once instead of performing a separate Windows INI
; lookup for every field/section. Any ambiguous section/key layout falls back
; to the canonical scanner rather than guessing about setup requirements.
LLARS_SelectorCapabilitiesFast(configPath, scriptPath)
{
    disabled := LLARS_ConfigScriptDisabled(scriptPath)
    if (disabled || !FileExist(configPath))
        return LLARS_ConfigCapabilityScan(configPath, scriptPath, disabled ? true : false)

    FileRead, contents, %configPath%
    if (ErrorLevel || contents = "")
        return LLARS_ConfigCapabilityScan(configPath, scriptPath, false)

    sections := {}
    order := []
    sectionName := ""
    Loop, Parse, contents, `n, `r
    {
        line := Trim(StrReplace(A_LoopField, Chr(0xFEFF)))
        if (line = "" || SubStr(line, 1, 1) = ";" || SubStr(line, 1, 1) = "#")
            continue
        if RegExMatch(line, "^\[(.*)\]$", header)
        {
            sectionName := Trim(header1)
            if (sectionName = "")
                continue
            sectionName := LLARS_ConfigCanonicalCoordinateSection(LLARS_ConfigCanonicalHotkeySection(LLARS_ConfigCanonicalBankSection(sectionName)))
            ; Duplicate or case-variant headings can follow Windows INI merging
            ; rules; delegate those files to the unchanged canonical scanner.
            key := sectionName
            StringLower, key, key
            if sections.HasKey(key)
                return LLARS_ConfigCapabilityScan(configPath, scriptPath, false)
            sections[key] := {Name: sectionName, Type: "", TypeSeen: false, Min: false, Max: false}
            order.Push(key)
            continue
        }
        if (sectionName = "")
            continue
        pos := InStr(line, "=")
        if (!pos)
            continue
        field := Trim(SubStr(line, 1, pos - 1))
        StringLower, field, field
        value := Trim(SubStr(line, pos + 1))
        sectionKey := sectionName
        StringLower, sectionKey, sectionKey
        item := sections[sectionKey]
        if (field = "type")
        {
            if (item.TypeSeen || InStr(value, ";"))
                return LLARS_ConfigCapabilityScan(configPath, scriptPath, false)
            item.TypeSeen := true
            StringLower, value, value
            item.Type := value
        }
        else if (field = "min")
            item.Min := true
        else if (field = "max")
            item.Max := true
    }
    if (!order.Length())
        return LLARS_ConfigCapabilityScan(configPath, scriptPath, false)

    caps := {ConfigPath: configPath, ScriptPath: scriptPath, Disabled: false
        , ConfigExists: true, RequiresLocalConfig: true, Hotkeys: false
        , Coordinates: false, Colors: false, Timer: false, ScriptConfig: true
        , SetupType: "None", SetupText: "None"}
    for _, key in order
    {
        item := sections[key]
        if !LLARS_ConfigSectionUsedByScript(configPath, scriptPath, item.Name)
            continue
        kind := item.Type
        if (kind != "hotkey" && kind != "coordinate" && kind != "color" && kind != "timer")
        {
            ; Legacy timer sections without type=timer keep their v2.3.6 meaning.
            label := item.Name
            StringLower, label, label
            if ((label = "timer" || RegExMatch(label, "^(sleep |timer )")) && (item.Min || item.Max))
                kind := "timer"
        }
        if (kind = "hotkey")
            caps.Hotkeys := true
        else if (kind = "coordinate")
            caps.Coordinates := true
        else if (kind = "color")
            caps.Colors := true
        else if (kind = "timer")
            caps.Timer := true
    }
    setup := ""
    if (caps.Hotkeys)
        setup .= "Hotkeys"
    if (caps.Coordinates)
        setup .= (setup = "" ? "" : " + ") . "Coordinates"
    if (caps.Colors)
        setup .= (setup = "" ? "" : " + ") . "Colors"
    if (caps.Timer)
        setup .= (setup = "" ? "" : " + ") . "Timer"
    caps.SetupText := (setup = "") ? "None" : setup
    if (caps.Hotkeys && !caps.Coordinates && !caps.Colors && !caps.Timer)
        caps.SetupType := "Hotkey"
    else if (caps.Coordinates && !caps.Hotkeys && !caps.Colors && !caps.Timer)
        caps.SetupType := "Coordinate"
    else if (caps.Colors && caps.Coordinates && !caps.Hotkeys && !caps.Timer)
        caps.SetupType := "Color+Coordinate"
    else if (caps.Timer && !caps.Hotkeys && !caps.Coordinates && !caps.Colors)
        caps.SetupType := "Timer"
    else if (!caps.Hotkeys && !caps.Coordinates && !caps.Colors && !caps.Timer)
        caps.SetupType := "None"
    else
        caps.SetupType := "Mixed"
    return caps
}


LLARS_SelectorRegistryAddMenuEntrySwapper(ByRef registry, SourceName)
{
	if !registry.ByName.HasKey(SourceName)
		return ""

	source := registry.ByName[SourceName]
	description := source.Description
	description := StrReplace(description, "by using in-game bank preset", "using Menu Entry Swapper banking")
	description := StrReplace(description, "using the in-game bank preset hotkey", "using Menu Entry Swapper banking")
	description .= " This version uses the bank interaction to load the last preset automatically and does not press a Bank Preset hotkey."
	return LLARS_SelectorRegistryAdd(registry
		, source.Name . " - MES"
		, source.InfoTitle . " - MES"
		, source.Difficulty
		, description
		, source.RelativeDirectory
		, source.FileName
		, source.Category
		, "Scripts - Menu Entry Swapper"
		, "Menu Entry Swapper")
}

LLARS_SelectorValidateRegistry(registry, ByRef errorDetail := "")
{
	errorDetail := ""
	if !IsObject(registry) || !IsObject(registry.Entries) || !IsObject(registry.ByName)
	{
		errorDetail := "Registry container is unavailable."
		return false
	}

	seenNames := {}
	seenTargets := {}
	for index, record in registry.Entries
	{
		if !IsObject(record)
		{
			errorDetail := "Registry entry " . index . " is not an object."
			return false
		}

		if (record.Name = "" || record.InfoTitle = "" || record.Description = "" || record.RelativeDirectory = "" || record.FileName = "" || record.RootDirectory = "" || record.ScriptFamily = "")
		{
			errorDetail := "Registry entry " . index . " has an empty required field."
			return false
		}

		if (record.Difficulty != "Easy" && record.Difficulty != "Intermediate" && record.Difficulty != "Hard")
		{
			errorDetail := "Registry entry " . record.Name . " has an invalid setup difficulty."
			return false
		}

		if (record.Category = "")
		{
			errorDetail := "Registry entry " . record.Name . " has an empty category."
			return false
		}

		if (record.ScriptFamily != "Normal" && record.ScriptFamily != "Menu Entry Swapper")
		{
			errorDetail := "Registry entry " . record.Name . " has an invalid script family."
			return false
		}

		if !IsObject(record.Capabilities)
		{
			errorDetail := "Registry entry " . record.Name . " has no derived setup capability object."
			return false
		}

		if (record.SetupType != record.Capabilities.SetupType || record.SetupText != record.Capabilities.SetupText || record.RequiresLocalConfig != record.Capabilities.RequiresLocalConfig)
		{
			errorDetail := "Registry entry " . record.Name . " does not match its derived setup capabilities."
			return false
		}

		nameKey := record.Name
		StringLower, nameKey, nameKey
		if seenNames.HasKey(nameKey)
		{
			errorDetail := "Duplicate Selector display name: " . record.Name
			return false
		}
		seenNames[nameKey] := true

		targetPath := A_ScriptDir . "\" . record.RootDirectory . "\" . record.RelativeDirectory . "\" . record.FileName
		if !FileExist(targetPath)
		{
			errorDetail := "Missing Selector target: " . record.Name . " -> " . targetPath
			return false
		}

		targetKey := targetPath
		StringLower, targetKey, targetKey
		if seenTargets.HasKey(targetKey)
		{
			errorDetail := "Duplicate Selector target: " . record.Name
			return false
		}
		seenTargets[targetKey] := true
	}

	return true
}

LLARS_SelectorRegistryNameList(registry)
{
	names := ""
	if !IsObject(registry) || !IsObject(registry.Entries)
		return names

	for _, record in registry.Entries
		names .= (names = "" ? "" : "|") . record.Name
	return names
}

LLARS_SelectorRegistryCategoryList(registry)
{
	categories := ""
	seen := {}
	if !IsObject(registry) || !IsObject(registry.Entries)
		return categories

	for _, record in registry.Entries
	{
		if (record.Category = "" || seen.HasKey(record.Category))
			continue
		seen[record.Category] := true
		categories .= (categories = "" ? "" : "|") . record.Category
	}
	if (categories != "")
		Sort, categories, D|
	return categories
}

LLARS_SelectorGetRecord(scriptName)
{
	global LLARS_SelectorRegistry
	if (scriptName = "" || !IsObject(LLARS_SelectorRegistry) || !IsObject(LLARS_SelectorRegistry.ByName))
		return ""
	if !LLARS_SelectorRegistry.ByName.HasKey(scriptName)
		return ""
	return LLARS_SelectorRegistry.ByName[scriptName]
}

; Migrates preferences on read without disturbing existing user settings.
; Older installations store these keys under [Script Selector]. New writes use
; [Launcher]; a deliberately empty new value must not reimport a legacy value.
LLARS_LauncherReadPreference(configPath, key)
{
    marker := "__LLARS_LAUNCHER_MISSING__"
    value := LLARS_ConfigReadFile(configPath, "Launcher", key, marker)
    if (value = marker)
        return LLARS_ConfigReadFile(configPath, "Script Selector", key, "")
    return value
}

; Loads persistent Launcher Favorites/Recent from LLARS Config.ini.
LLARS_SelectorLoadPreferences()
{
	global LLARS_SelectorFavorites, LLARS_SelectorRecent
	configPath := A_ScriptDir . "\LLARS Config.ini"

	favorites := LLARS_LauncherReadPreference(configPath, "favorites")
	recent := LLARS_LauncherReadPreference(configPath, "recent")

	LLARS_SelectorFavorites := LLARS_SelectorSanitizePreferenceList(favorites, 0)
	LLARS_SelectorRecent := LLARS_SelectorSanitizePreferenceList(recent, 5)
	return true
}

LLARS_SelectorLoadWindowPosition(ByRef x, ByRef y)
{
	configPath := A_ScriptDir . "\LLARS Config.ini"
	x := LLARS_LauncherReadPreference(configPath, "window_x")
	y := LLARS_LauncherReadPreference(configPath, "window_y")
	return RegExMatch(x, "^-?\d+$") && RegExMatch(y, "^-?\d+$")
}

LLARS_SelectorSavePosition(hwnd)
{
	if (!hwnd)
		return false
	WinGetPos, x, y,,, ahk_id %hwnd%
	if (x = "" || y = "")
		return false
	configPath := A_ScriptDir . "\LLARS Config.ini"
	if !LLARS_ConfigWriteFile(configPath, "Launcher", "window_x", x)
		return false
	return LLARS_ConfigWriteFile(configPath, "Launcher", "window_y", y)
}

; Keeps only current selector names and removes duplicates from persisted lists.
LLARS_SelectorSanitizePreferenceList(listText, maxItems := 0)
{
	if (listText = "" || listText = "ERROR")
		return ""

	clean := ""
	count := 0
	for _, item in StrSplit(listText, "|")
	{
		item := Trim(item)
		if (item = "" || !LLARS_SelectorScriptExists(item) || LLARS_SelectorListContains(clean, item))
			continue
		clean .= (clean = "" ? "" : "|") . item
		count++
		if (maxItems > 0 && count >= maxItems)
			break
	}
	return clean
}

LLARS_SelectorScriptExists(scriptName)
{
	return IsObject(LLARS_SelectorGetRecord(scriptName))
}

LLARS_SelectorListContains(listText, scriptName)
{
	if (listText = "" || scriptName = "")
		return false
	for _, item in StrSplit(listText, "|")
	{
		if (item = scriptName)
			return true
	}
	return false
}

; Stores only selector preferences in the existing root LLARS Config.ini.
LLARS_SelectorSavePreferences()
{
	global LLARS_SelectorFavorites, LLARS_SelectorRecent
	configPath := A_ScriptDir . "\LLARS Config.ini"
	if !LLARS_ConfigWriteFile(configPath, "Launcher", "favorites", LLARS_SelectorFavorites)
		return false
	return LLARS_ConfigWriteFile(configPath, "Launcher", "recent", LLARS_SelectorRecent)
}

; Records the last five successfully selected scripts, newest first.
LLARS_SelectorRememberRecent(scriptName)
{
	global LLARS_SelectorRecent
	if (scriptName = "" || !LLARS_SelectorScriptExists(scriptName))
		return false

	updated := scriptName
	count := 1
	for _, item in StrSplit(LLARS_SelectorRecent, "|")
	{
		if (item = "" || item = scriptName)
			continue
		updated .= "|" . item
		count++
		if (count >= 5)
			break
	}
	LLARS_SelectorRecent := updated
	LLARS_SelectorSavePreferences()
	return true
}

; Applies live Search plus All/Favorites/Recent without maintaining a second script catalog.
LLARS_SelectorApplyFilter()
{
    return LLARS_HubFilter()
}

LLARS_SelectorUpdateFavoriteButton()
{
    LLARS_HubFavoriteUpdate()
    return true
}

; Rebuild from the existing in-code and Creator/imported registry owners.
; The previous UI catalog remains untouched if a newly written registry fails validation.
LLARS_SelectorRefreshRegistry(selectName := "", showAll := false)
{
    global LLARS_SelectorRegistry, LLARS_SelectorRegistryLoadError, scriptArray, ScriptTotal, LLARSSelectorHwnd
    global LLARS_SelectorCategoryList, LLARS_SelectorCategoryOptions, LLARS_SelectorVisibleList
    LLARS_SelectorRegistryLoadError := ""
    refreshed := LLARS_SelectorBuildRegistry()
    if (LLARS_SelectorRegistryLoadError != "" || !LLARS_SelectorValidateRegistry(refreshed, validationError))
        return false
    LLARS_SelectorRegistry := refreshed
    scriptArray := LLARS_SelectorRegistryNameList(refreshed)
    ScriptTotal := refreshed.Entries.Length()
    LLARS_SelectorCategoryList := LLARS_SelectorRegistryCategoryList(refreshed)
    LLARS_SelectorCategoryOptions := "All Categories" . (LLARS_SelectorCategoryList = "" ? "" : "|" . LLARS_SelectorCategoryList)
    GuiControl, 1:, SelectorCategory, % "|" . LLARS_SelectorCategoryOptions
    GuiControl, 1:ChooseString, SelectorCategory, All Categories
    if (showAll)
    {
        GuiControl, 1:, SelectorSearch,
        GuiControl, 1:ChooseString, SelectorView, All Scripts
        GuiControl, 1:ChooseString, SelectorDifficulty, All Difficulties
        GuiControl, 1:ChooseString, SelectorScriptFamily, All Types
    }
    ; The hidden ListBox remains the compatibility source for established
    ; launch, favorite, import and export action handlers.
    GuiControl, 1:, ScriptListBox, % "|" . scriptArray
    LLARS_SelectorLoadPreferences()
    LLARS_SelectorSavePreferences()
    LLARS_HubFilter()
    LLARS_HubRecentRefresh()
    if (selectName != "")
    {
        LLARS_HubSelect(selectName)
        ; Registry refresh selects within the existing Library. The detached
        ; Script Details page has been removed from the launcher.
        LLARS_HubPage("Library")
        LLARS_HubLibraryHighlight(selectName)
    }
    return true
}

; Import completion stays in the ordinary launcher Library. Never open the
; standalone Details/Results view as a side effect of installing a script.
LLARS_SelectorShowImportedInMyScripts(importName := "")
{
    GuiControl, 1:ChooseString, SelectorView, My Scripts
    LLARS_HubFilter()
    LLARS_HubPage("Library")
    if (importName != "" && LLARS_HubSelect(importName))
    {
        LLARS_HubLibraryHighlight(importName)
        ; First presentation after import must be its readable Overview.
        LLARS_HubPreviewTabSwitch(1)
    }
}

; Header Appearance remains an optional Selector modal. No preview, Cancel or
; settings navigation changes the active session theme or launch cursor.
; Script imports are opt-in and never run code while importing. The folder
; chooser copies the selected script's entire directory, preserving local INI
; files, relative includes and assets; registration and copying are separate.
LLARS_CustomScriptsShow(openForGitHub := false)
{
    global LLARSCustomHwnd, LLARSCustomSource, LLARSCustomPath, LLARSCustomName, LLARSCustomCategory
    global LLARSCustomDifficulty, LLARSCustomDescription, LLARSCustomAuthor
    global LLARSCustomGuideStatus, LLARSCustomImportHwnd, LLARSCustomCloseHwnd
    ; This GUI creates NEW imports only. All registered-script editing lives
    ; under Build & Share > Edit Scripts in the separate EditScripts modal.
    LLARS_GitHubCleanup()
    LLARSCustomSource := ""
    Gui, Info:Destroy
    Gui, CustomScripts:Destroy
    Gui, CustomScripts:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSCustomHwnd, Import Scripts
    Gui, CustomScripts:Margin, 0, 0
    LLARS_VisualPrepare("CustomScripts")
    LLARS_VisualModalHeader("CustomScripts", 480, "ADD EXTERNAL .AHK SCRIPT")
    LLARS_VisualCard("CustomScripts", 10, 82, 460, 478)
    Gui, CustomScripts:Font, s11 Bold c152039, Segoe UI
    Gui, CustomScripts:Add, Text, x22 y91 w434 h29 BackgroundTrans, Ready to add your script
    Gui, CustomScripts:Font, s10 Norm c24324A, Segoe UI
    Gui, CustomScripts:Add, Text, x22 y124 w434 h76 +Wrap BackgroundTrans, 1. Review the script name, author, category, and description.`n2. Use Edit Instructions to add an optional setup guide.`n3. Select Import .ahk to add it to My Scripts. Nothing runs during import.
    Gui, CustomScripts:Font, s10 Norm c40546A, Segoe UI
    Gui, CustomScripts:Add, Text, x22 y201 w434 h39 vLLARSCustomPath +Wrap BackgroundTrans, No source selected
    Gui, CustomScripts:Font, s10 Norm c24324A, Segoe UI
    Gui, CustomScripts:Add, Text, x22 y246 w105 h22 BackgroundTrans, Display name
    Gui, CustomScripts:Add, Edit, x132 y243 w320 h27 vLLARSCustomName
    Gui, CustomScripts:Add, Text, x22 y279 w100 h22 BackgroundTrans, Category
    Gui, CustomScripts:Add, Edit, x132 y276 w148 h27 vLLARSCustomCategory, Custom
    Gui, CustomScripts:Add, Text, x286 y279 w64 h22 BackgroundTrans, Difficulty
    Gui, CustomScripts:Add, DropDownList, x348 y276 w106 vLLARSCustomDifficulty Choose2, Easy|Intermediate|Hard
    Gui, CustomScripts:Add, Text, x22 y313 w105 h22 BackgroundTrans, Author
    Gui, CustomScripts:Add, Edit, x132 y310 w320 h27 vLLARSCustomAuthor, Unknown creator
    Gui, CustomScripts:Add, Text, x22 y347 w105 h22 BackgroundTrans, Description
    Gui, CustomScripts:Add, Edit, x132 y344 w320 h69 +Multi vLLARSCustomDescription
    Gui, CustomScripts:Font, s10 Norm c40546A, Segoe UI
    Gui, CustomScripts:Add, Text, x22 y427 w434 h23 vLLARSCustomGuideStatus BackgroundTrans, Optional setup guide
    Gui, CustomScripts:Font, s10 Bold c152039, Segoe UI
    Gui, CustomScripts:Add, Button, x22 y453 w434 h34 gCustomInstructions, Edit Instructions...
    Gui, CustomScripts:Add, Button, x22 y506 w208 h38 +HwndLLARSCustomImportHwnd gCustomImport, Import .ahk
    Gui, CustomScripts:Add, Button, x245 y506 w211 h38 +HwndLLARSCustomCloseHwnd gCustomClose, Close
    LLARS_VisualRegisterButton(LLARSCustomImportHwnd, "Import .ahk", true)
    LLARS_VisualRegisterButton(LLARSCustomCloseHwnd, "Close", true)
    LLARS_VisualStyleControls(LLARSCustomHwnd)
    if (!openForGitHub)
        Gui, CustomScripts:Show, w480 h575 Center, Import Scripts
    LLARS_VisualFinish("CustomScripts")
    LLARS_CustomScriptsResetForm()
    if (!openForGitHub)
        LLARS_VisualPaintReady(LLARSCustomHwnd)
}

LLARS_CustomScriptsResetForm()
{
    global LLARSCustomSource, LLARSCustomGuideDraft, LLARSCustomGuideEdited
    LLARSCustomSource := ""
    LLARSCustomGuideDraft := ""
    LLARSCustomGuideEdited := false
    GuiControl, CustomScripts:, LLARSCustomGuideStatus, Optional setup guide
    GuiControl, CustomScripts:, LLARSCustomPath, No source selected
    GuiControl, CustomScripts:, LLARSCustomName,
    GuiControl, CustomScripts:, LLARSCustomCategory, Custom
    GuiControl, CustomScripts:ChooseString, LLARSCustomDifficulty, Intermediate
    GuiControl, CustomScripts:, LLARSCustomDescription,
    GuiControl, CustomScripts:, LLARSCustomAuthor, Unknown creator
}

LLARS_CustomScriptsAlert(iconOptions, title, message)
{
    global LLARSCustomHwnd
    if (LLARSCustomHwnd && DllCall("user32\IsWindow", "Ptr", LLARSCustomHwnd))
        Gui, CustomScripts:Default
    else
        Gui, 1:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, % (iconOptions | 0x40000), %title%, %message%
    ; Repaint after an owned dialog closes; the modal may have obscured an
    ; owner-drawn control. Do not leave Selector's default GUI switched.
    if (LLARSCustomHwnd && DllCall("user32\IsWindow", "Ptr", LLARSCustomHwnd))
        LLARS_VisualPaintReady(LLARSCustomHwnd)
    Gui, 1:Default
}

LLARS_CustomScriptsConfirm(title, message)
{
    global LLARSCustomHwnd
    Gui, CustomScripts:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, 0x40024, %title%, %message%
    IfMsgBox, Yes
        accepted := true
    else
        accepted := false
    if (LLARSCustomHwnd && DllCall("user32\IsWindow", "Ptr", LLARSCustomHwnd))
        LLARS_VisualPaintReady(LLARSCustomHwnd)
    Gui, 1:Default
    return accepted
}

; Require source selection before showing the import details form.
SelectorCustomScripts:
Gosub, SelectorAddScript
return

; Populate the final details form only with a file selected in Add a Script.
; The original local script and neighboring assets are never edited here.
LLARS_CustomScriptsLoadLocal(selectedSource)
{
    global LLARSCustomSource, LLARSCustomGuideDraft, LLARSCustomGuideEdited
    LLARS_GitHubCleanup()
    LLARSCustomSource := selectedSource
    LLARSCustomGuideDraft := ""
    LLARSCustomGuideEdited := false
    GuiControl, CustomScripts:, LLARSCustomGuideStatus, Optional setup guide
    SplitPath, selectedSource, sourceName, sourceFolder,, sourceBase
    GuiControl, CustomScripts:, LLARSCustomPath, % "From your PC: " . sourceName
    GuiControl, CustomScripts:, LLARSCustomName, % "Custom - " . sourceBase
}

LLARS_GitHubUrlShow()
{
    global LLARSGitHubUrlHwnd, LLARSGitHubVerifyHwnd, LLARSGitHubCancelHwnd, LLARSGitHubBusy
    ; AutoHotkey v1 GUI vNames inside a function must be global or static.
    global LLARSGitHubUrlInput, LLARSGitHubUrlStatus, LLARSGitHubVerifyButton, LLARSGitHubCancelButton
    LLARSGitHubBusy := false
    Gui, CustomScripts:Hide
    Gui, GitHubUrl:Destroy
    Gui, GitHubUrl:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSGitHubUrlHwnd, Import from GitHub
    Gui, GitHubUrl:Margin, 0, 0
    LLARS_VisualPrepare("GitHubUrl")
    LLARS_VisualModalHeader("GitHubUrl", 560, "IMPORT FROM GITHUB")
    LLARS_VisualCard("GitHubUrl", 12, 82, 536, 281)
    ; Use readable typography and balanced spacing in the URL dialog.
    Gui, GitHubUrl:Font, s12 Bold c173A61, Segoe UI
    Gui, GitHubUrl:Add, Text, x28 y97 w504 h29 BackgroundTrans, Download a public GitHub script
    Gui, GitHubUrl:Font, s10 Norm c24324A, Segoe UI
    Gui, GitHubUrl:Add, Text, x28 y129 w504 h46 +Wrap BackgroundTrans, Paste the repository link or a link directly to an .ahk file. LLARS checks and downloads the files before you choose what to import.
    Gui, GitHubUrl:Font, s10 Bold c24324A, Segoe UI
    Gui, GitHubUrl:Add, Text, x28 y181 w504 h21 BackgroundTrans, GitHub link
    Gui, GitHubUrl:Font, s11 Norm c24324A, Segoe UI
    Gui, GitHubUrl:Add, Edit, x28 y204 w504 h34 vLLARSGitHubUrlInput
    Gui, GitHubUrl:Font, s10 Norm c526783, Segoe UI
    Gui, GitHubUrl:Add, Text, x28 y246 w504 h22 BackgroundTrans, Example: https://github.com/xiloube/kBot
    Gui, GitHubUrl:Add, Text, x28 y273 w504 h37 +Wrap vLLARSGitHubUrlStatus BackgroundTrans, Only public github.com links are accepted. No scripts run during download.
    Gui, GitHubUrl:Font, s10 Bold c24324A, Segoe UI
    Gui, GitHubUrl:Add, Button, x28 y314 w243 h38 +HwndLLARSGitHubVerifyHwnd vLLARSGitHubVerifyButton gGitHubUrlVerify Default, Verify and Download
    Gui, GitHubUrl:Add, Button, x287 y314 w245 h38 +HwndLLARSGitHubCancelHwnd vLLARSGitHubCancelButton gGitHubUrlCancel, Cancel
    LLARS_VisualRegisterButton(LLARSGitHubVerifyHwnd, "Verify and Download", true)
    LLARS_VisualRegisterButton(LLARSGitHubCancelHwnd, "Cancel", true)
    LLARS_VisualStyleControls(LLARSGitHubUrlHwnd)
    Gui, GitHubUrl:Show, w560 h376 Center, Import from GitHub
    LLARS_VisualFinish("GitHubUrl")
    GuiControl, GitHubUrl:Focus, LLARSGitHubUrlInput
}

GitHubUrlCancel:
GitHubUrlGuiClose:
GitHubUrlGuiEscape:
; A synchronous PowerShell stage may still be returning status. Do not
; destroy its source dialog or resurrect the hidden form mid-transfer.
if (LLARSGitHubBusy)
    return
Gui, GitHubUrl:Destroy
LLARSGitHubUrlHwnd := 0
; The source was not chosen, so return to Add a Script rather than showing
; an import-only form with no file to import.
Gosub, CustomClose
Gosub, SelectorAddScript
return

GitHubUrlVerify:
GuiControlGet, githubUrl, GitHubUrl:, LLARSGitHubUrlInput
githubUrl := Trim(githubUrl)
if (githubUrl = "")
{
    GuiControl, GitHubUrl:, LLARSGitHubUrlStatus, Paste a GitHub link above to continue.
    GuiControl, GitHubUrl:Focus, LLARSGitHubUrlInput
    return
}
if !RegExMatch(githubUrl, "^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(/[A-Za-z0-9_./-]+)?/?$")
{
    GuiControl, GitHubUrl:, LLARSGitHubUrlStatus, Use a public github.com/owner/repository link (or an .ahk file link). Links with URL parameters or other hosts are not supported.
    return
}
LLARSGitHubBusy := true
GuiControl, GitHubUrl:Disable, LLARSGitHubVerifyButton
GuiControl, GitHubUrl:Disable, LLARSGitHubCancelButton
GuiControl, GitHubUrl:, LLARSGitHubUrlStatus, Verifying the link and downloading files. Nothing will be run.
LLARS_VisualPaintReady(LLARSGitHubUrlHwnd)
LLARS_GitHubCleanup()
LLARSCustomSource := ""
LLARSCustomGuideDraft := ""
LLARSCustomGuideEdited := false
GuiControl, CustomScripts:, LLARSCustomGuideStatus, Optional setup guide
LLARSGitHubResult := LLARS_PackageTemp("github_result") . ".ini"
helper := A_ScriptDir . "\Core\LLARS_GitHubImport.ps1"
powershell := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
if (!FileExist(helper) || !FileExist(powershell))
{
    LLARSGitHubBusy := false
    GuiControl, GitHubUrl:Enable, LLARSGitHubVerifyButton
    GuiControl, GitHubUrl:Enable, LLARSGitHubCancelButton
    GuiControl, GitHubUrl:, LLARSGitHubUrlStatus, GitHub import tools are missing. Re-extract the full LLARS installation.
    return
}
cmd := """" . powershell . """ -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File """ . helper . """ -Action Stage -Url """ . githubUrl . """ -Result """ . LLARSGitHubResult . """"
RunWait, %cmd%,, Hide UseErrorLevel
exitCode := ErrorLevel
status := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Status", "ERROR")
message := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Message", "GitHub could not be downloaded.")
if (exitCode != 0 || status != "OK")
{
    FileDelete, %LLARSGitHubResult%
    LLARSGitHubBusy := false
    GuiControl, GitHubUrl:Enable, LLARSGitHubVerifyButton
    GuiControl, GitHubUrl:Enable, LLARSGitHubCancelButton
    GuiControl, GitHubUrl:, LLARSGitHubUrlStatus, % "Could not download: " . message
    return
}
LLARSGitHubStage := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Stage", "")
LLARSGitHubFolder := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Folder", "")
LLARSGitHubOwner := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Owner", "")
LLARSGitHubRepo := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Repo", "")
LLARSGitHubSHA := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "SHA", "")
LLARSGitHubSourceUrl := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "SourceUrl", "")
LLARSGitHubPreferred := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Preferred", "")
LLARSGitHubCount := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Count", "0")
LLARSGitHubFiles := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Files", "0")
LLARSGitHubBytes := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Bytes", "0")
LLARSGitHubScripts := []
options := ""
Loop, %LLARSGitHubCount%
{
    rel := LLARS_ConfigReadFile(LLARSGitHubResult, "Result", "Script" . A_Index, "")
    LLARSGitHubScripts.Push(rel)
    options .= (options = "" ? "" : "|") . rel
}
FileDelete, %LLARSGitHubResult%
if !LLARS_GitHubStageValid()
{
    LLARS_GitHubCleanup()
    LLARSGitHubBusy := false
    GuiControl, GitHubUrl:Enable, LLARSGitHubVerifyButton
    GuiControl, GitHubUrl:Enable, LLARSGitHubCancelButton
    GuiControl, GitHubUrl:, LLARSGitHubUrlStatus, The downloaded files did not pass LLARS validation. Try a different public repository link.
    return
}
LLARSGitHubBusy := false
Gui, GitHubUrl:Destroy
LLARSGitHubUrlHwnd := 0
Gui, GitHubPick:Destroy
Gui, GitHubPick:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSGitHubPickHwnd, Select GitHub Script
Gui, GitHubPick:Margin, 0, 0
LLARS_VisualPrepare("GitHubPick")
LLARS_VisualModalHeader("GitHubPick", 558, "SELECT DOWNLOADED SCRIPT")
LLARS_VisualCard("GitHubPick", 12, 82, 534, 363)
Gui, GitHubPick:Font, s12 Bold c152039, Segoe UI
Gui, GitHubPick:Add, Text, x24 y95 w506 h30 BackgroundTrans, % LLARSGitHubOwner . "/" . LLARSGitHubRepo
Gui, GitHubPick:Font, s10 Norm c24324A, Segoe UI
Gui, GitHubPick:Add, Text, x24 y133 w505 h55 +Wrap BackgroundTrans, % "Commit: " . SubStr(LLARSGitHubSHA, 1, 12) . " | " . LLARSGitHubFiles . " files | " . Round(LLARSGitHubBytes / 1024) . " KB`nScripts can contain unsafe code. Inspect the repository before importing."
Gui, GitHubPick:Font, s10 Bold c24324A, Segoe UI
Gui, GitHubPick:Add, Text, x24 y196 w505 h24 BackgroundTrans, Choose a .ahk entry point:
Gui, GitHubPick:Font, s11 Norm c24324A, Segoe UI
Gui, GitHubPick:Add, DropDownList, x24 y225 w508 r8 vLLARSGitHubChoice Choose1, %options%
if (LLARSGitHubPreferred != "")
    GuiControl, GitHubPick:ChooseString, LLARSGitHubChoice, %LLARSGitHubPreferred%
Gui, GitHubPick:Font, s10 Norm c24324A, Segoe UI
Gui, GitHubPick:Add, Text, x24 y275 w506 h63 +Wrap BackgroundTrans, LLARS imports this script's containing folder and its assets. Parent-level dependencies are NOT copied. No network updates or code execution are enabled.
Gui, GitHubPick:Font, s10 Bold c24324A, Segoe UI
Gui, GitHubPick:Add, Button, x24 y349 w240 h36 +HwndLLARSGitHubUseHwnd gGitHubPickUse, Use Selected Script
Gui, GitHubPick:Add, Button, x280 y349 w250 h36 +HwndLLARSGitHubPickCancelHwnd gGitHubPickCancel, Cancel Download
Gui, GitHubPick:Add, Button, x24 y400 w240 h33 gGitHubPickView, View Downloaded Files
Gui, GitHubPick:Add, Button, x280 y400 w250 h33 gGitHubPickOpen, Open GitHub Repository
LLARS_VisualRegisterButton(LLARSGitHubUseHwnd, "Use Selected Script", true)
LLARS_VisualRegisterButton(LLARSGitHubPickCancelHwnd, "Cancel Download", true)
LLARS_VisualStyleControls(LLARSGitHubPickHwnd)
Gui, GitHubPick:Show, w558 h457 Center, Select GitHub Script
LLARS_VisualFinish("GitHubPick")
return

GitHubPickUse:
GuiControlGet, selectedRel, GitHubPick:, LLARSGitHubChoice
selectedValid := false
for _, rel in LLARSGitHubScripts
    if (rel = selectedRel)
        selectedValid := true
if (!selectedValid || !LLARS_GitHubStageValid())
{
    LLARS_GitHubPickerAlert("The selected script is no longer available. Choose another entry or cancel the download.")
    return
}
selectedSource := LLARSGitHubFolder . "\" . selectedRel
if (!FileExist(selectedSource) || InStr(FileExist(selectedSource), "D") || !LLARS_ImportSafePath(selectedSource))
{
    LLARS_GitHubPickerAlert("That script could not be opened safely. Choose another entry or cancel the download.")
    return
}
Gui, GitHubPick:Destroy
LLARSGitHubPickHwnd := 0
LLARSCustomSource := selectedSource
LLARSGitHubEntry := selectedRel
LLARSCustomGuideDraft := ""
LLARSCustomGuideEdited := false
GuiControl, CustomScripts:, LLARSCustomGuideStatus, Optional setup guide
SplitPath, selectedSource, sourceFile, sourceDirectory,, sourceBase
GuiControl, CustomScripts:, LLARSCustomPath, % "GitHub: " . LLARSGitHubOwner . "/" . LLARSGitHubRepo . " / " . selectedRel
GuiControl, CustomScripts:, LLARSCustomName, % "Custom - " . sourceBase
GuiControl, CustomScripts:, LLARSCustomCategory, Custom
GuiControl, CustomScripts:ChooseString, LLARSCustomDifficulty, Intermediate
GuiControl, CustomScripts:, LLARSCustomAuthor, %LLARSGitHubOwner%
GuiControl, CustomScripts:, LLARSCustomDescription, % "GitHub: " . LLARSGitHubOwner . "/" . LLARSGitHubRepo . " at " . SubStr(LLARSGitHubSHA, 1, 12) . ". Review the code and included files before opening."
; The external details form is not made visible until validation and
; script selection have both succeeded.
Gui, CustomScripts:Show, w480 h575 Center, Import Scripts
LLARS_VisualPaintReady(LLARSCustomHwnd)
return

LLARS_GitHubPickerAlert(message)
{
    global LLARSGitHubPickHwnd
    Gui, GitHubPick:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, 0x40030, GitHub Import, %message%
    LLARS_VisualPaintReady(LLARSGitHubPickHwnd)
    Gui, 1:Default
}

GitHubPickView:
if LLARS_GitHubStageValid()
    Run, % "explorer.exe """ . LLARSGitHubFolder . """"
return

GitHubPickOpen:
if (LLARSGitHubSourceUrl != "")
    Run, %LLARSGitHubSourceUrl%
return

GitHubPickCancel:
GitHubPickGuiClose:
GitHubPickGuiEscape:
Gui, GitHubPick:Destroy
LLARSGitHubPickHwnd := 0
LLARS_GitHubCleanup()
LLARSCustomSource := ""
LLARSCustomGuideDraft := ""
LLARSCustomGuideEdited := false
GuiControl, CustomScripts:, LLARSCustomGuideStatus, Optional setup guide
GuiControl, CustomScripts:, LLARSCustomPath, No source selected
; The user canceled selecting a downloaded file. Restore the source chooser,
; not an empty final import form, and safely discard the temporary download.
Gosub, CustomClose
Gosub, SelectorAddScript
return

; GitHub downloads are temporary files only. The existing local importer
; performs the final validation/copy/registration after user confirmation.
LLARS_GitHubStageValid()
{
    global LLARSGitHubStage, LLARSGitHubFolder, LLARSGitHubSHA, LLARSGitHubCount, LLARSGitHubScripts
    if (!RegExMatch(LLARSGitHubSHA, "i)^[0-9a-f]{40}$") || LLARSGitHubCount < 1 || LLARSGitHubCount > 75 || LLARSGitHubScripts.Length() != LLARSGitHubCount)
        return false
    prefix := RTrim(A_Temp, "\") . "\LLARS_GitHub_Stage_"
    stageLower := LLARSGitHubStage
    prefixLower := prefix
    StringLower, stageLower, stageLower
    StringLower, prefixLower, prefixLower
    if (SubStr(stageLower, 1, StrLen(prefixLower)) != prefixLower || !RegExMatch(SubStr(stageLower, StrLen(prefixLower) + 1), "i)^[a-f0-9]{32}$"))
        return false
    folderLower := LLARSGitHubFolder
    StringLower, folderLower, folderLower
    if (SubStr(folderLower, 1, StrLen(stageLower) + 1) != stageLower . "\" || !LLARS_ImportSafePath(LLARSGitHubFolder))
        return false
    for _, script in LLARSGitHubScripts
        if (script = "" || InStr(script, "|") || InStr(script, "..") || !RegExMatch(script, "i)\.ahk$") || !FileExist(LLARSGitHubFolder . "\" . script))
            return false
    return true
}

LLARS_GitHubOnExit(reason, code)
{
    LLARS_GitHubCleanup()
    LLARS_GitHubUpdateCleanup()
}

LLARS_GitHubCleanup()
{
    global LLARSGitHubStage, LLARSGitHubFolder, LLARSGitHubSourceUrl, LLARSGitHubScripts, LLARSGitHubEntry
    if (LLARSGitHubStage != "")
    {
        prefix := RTrim(A_Temp, "\") . "\LLARS_GitHub_Stage_"
        stageLower := LLARSGitHubStage
        prefixLower := prefix
        StringLower, stageLower, stageLower
        StringLower, prefixLower, prefixLower
        if (SubStr(stageLower, 1, StrLen(prefixLower)) = prefixLower && RegExMatch(SubStr(stageLower, StrLen(prefixLower) + 1), "i)^[a-f0-9]{32}$") && LLARS_ImportSafePath(LLARSGitHubStage))
            FileRemoveDir, %LLARSGitHubStage%, 1
    }
    LLARSGitHubStage := ""
    LLARSGitHubFolder := ""
    LLARSGitHubSourceUrl := ""
    LLARSGitHubEntry := ""
    LLARSGitHubScripts := []
}

; Managed GitHub imports keep an explicit upstream file inventory. Source files
; are never executed by an update check, and local modifications block updates.
LLARS_GitHubUpdateCandidate(record)
{
    if !LLARS_ImportIsManaged(record)
        return false
    folder := LLARS_PackageSourceFolder(record)
    if FileExist(folder . "\LLARS-GitHub-Source.ini")
        return true
    return RegExMatch(record.Description, "i)GitHub: [A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+") != 0
}

LLARS_GitHubUpdateRun(action, managed, folder, owner, repo, entry, sha, ByRef error, ByRef result, digest := "")
{
    error := "", result := ""
    helper := A_ScriptDir . "\Core\LLARS_GitHubUpdate.ps1"
    powershell := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
    if (!FileExist(helper) || !FileExist(powershell))
    {
        error := "GitHub update tools are missing. Re-extract the complete LLARS folder."
        return false
    }
    result := LLARS_PackageTemp("github_update") . ".ini"
    cmd := """" . powershell . """ -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File """ . helper . """ -Action " . action
    cmd .= " -Root """ . A_ScriptDir . """ -Managed """ . managed . """ -StageFolder """ . folder . """"
    cmd .= " -Owner """ . owner . """ -Repo """ . repo . """ -Entry """ . entry . """ -SHA """ . sha . """"
    cmd .= " -Result """ . result . """"
    if (digest != "")
        cmd .= " -ExpectedDigest """ . digest . """"
    RunWait, %cmd%,, Hide UseErrorLevel
    exitCode := ErrorLevel
    status := LLARS_ConfigReadFile(result, "Result", "Status", "ERROR")
    message := LLARS_ConfigReadFile(result, "Result", "Message", "Update check failed.")
    if (exitCode != 0 || status != "OK")
    {
        error := message
        FileDelete, %result%
        result := ""
        return false
    }
    return true
}

LLARS_GitHubInitializeTracking(record, ByRef error)
{
    global LLARSGitHubStage, LLARSGitHubFolder, LLARSGitHubOwner, LLARSGitHubRepo, LLARSGitHubSHA, LLARSGitHubEntry
    error := ""
    if (!IsObject(record) || LLARSGitHubStage = "" || LLARSGitHubEntry = "" || !LLARS_GitHubStageValid())
    {
        error := "GitHub staging information is incomplete."
        return false
    }
    folder := LLARS_PackageSourceFolder(record)
    if !LLARS_ImportSafePath(folder)
    {
        error := "The managed import folder could not be verified."
        return false
    }
    ok := LLARS_GitHubUpdateRun("Initialize", folder, LLARSGitHubFolder, LLARSGitHubOwner, LLARSGitHubRepo, LLARSGitHubEntry, LLARSGitHubSHA, error, result)
    if (result != "")
        FileDelete, %result%
    return ok
}

LLARS_GitHubUpdateStart(record)
{
    global LLARSGitHubUpdateRecord
    LLARSGitHubUpdateRecord := record.Name
    folder := LLARS_PackageSourceFolder(record)
    sourceFile := folder . "\LLARS-GitHub-Source.ini"
    if !FileExist(sourceFile)
    {
        LLARS_GitHubLinkShow(record)
        return
    }
    owner := LLARS_ConfigReadFile(sourceFile, "Source", "Owner", "")
    repo := LLARS_ConfigReadFile(sourceFile, "Source", "Repo", "")
    entry := LLARS_ConfigReadFile(sourceFile, "Source", "Entry", "")
    if (!RegExMatch(owner, "^[A-Za-z0-9_.-]+$") || !RegExMatch(repo, "^[A-Za-z0-9_.-]+$") || !RegExMatch(entry, "i)\.ahk$"))
    {
        LLARS_GitHubUpdateAlert("The saved GitHub link is invalid. No files were changed.")
        return
    }
    LLARS_GitHubUpdateFetch(record, owner, repo, entry, false)
}

LLARS_GitHubLinkShow(record)
{
    global LLARSGitHubLinkHwnd, LLARSGitHubLinkUrl, LLARSGitHubLinkButton, LLARSGitHubQuickMode
    suggestion := ""
    if RegExMatch(record.Description, "i)GitHub: ([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)", found)
        suggestion := "https://github.com/" . found1 . "/" . found2
    Gui, GitHubLink:Destroy
    if (LLARSGitHubQuickMode)
        Gui, GitHubLink:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSGitHubLinkHwnd, Link GitHub Updates
    else
        Gui, GitHubLink:New, +OwnerEditScripts +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSGitHubLinkHwnd, Link GitHub Updates
    Gui, GitHubLink:Margin, 0, 0
    LLARS_VisualPrepare("GitHubLink")
    LLARS_VisualModalHeader("GitHubLink", 590, "LINK EXISTING GITHUB SCRIPT")
    LLARS_VisualCard("GitHubLink", 12, 82, 566, 270)
    Gui, GitHubLink:Font, s11 Bold c183352, Segoe UI
    Gui, GitHubLink:Add, Text, x28 y102 w534 h26 BackgroundTrans, Connect this managed import to its repository
    Gui, GitHubLink:Font, s10 Norm c40546A, Segoe UI
    Gui, GitHubLink:Add, Text, x28 y135 w531 h73 +Wrap BackgroundTrans, Older GitHub imports lack the file history needed for safe updating. LLARS will compare your current files with GitHub before changing anything. A backup is kept when you approve an update; review any local edits first.
    Gui, GitHubLink:Font, s10 Bold c24324A, Segoe UI
    Gui, GitHubLink:Add, Text, x28 y213 w530 h23 BackgroundTrans, Public GitHub repository
    Gui, GitHubLink:Font, s11 Norm c24324A, Segoe UI
    Gui, GitHubLink:Add, Edit, x28 y239 w533 h33 vLLARSGitHubLinkUrl, %suggestion%
    Gui, GitHubLink:Font, s10 Norm c526783, Segoe UI
    Gui, GitHubLink:Add, Text, x28 y280 w530 h22 BackgroundTrans, Example: https://github.com/xiloube/kBot
    Gui, GitHubLink:Font, s10 Bold c24324A, Segoe UI
    Gui, GitHubLink:Add, Button, x28 y307 w258 h34 +HwndLLARSGitHubLinkButton gGitHubLinkContinue, Check and Link
    Gui, GitHubLink:Add, Button, x304 y307 w256 h34 gGitHubLinkClose, Cancel
    LLARS_VisualRegisterButton(LLARSGitHubLinkButton, "Check and Link", true)
    LLARS_VisualStyleControls(LLARSGitHubLinkHwnd)
    Gui, GitHubLink:Show, w590 h365 Center, Link GitHub Updates
    LLARS_VisualFinish("GitHubLink")
    GuiControl, GitHubLink:Focus, LLARSGitHubLinkUrl
}

GitHubLinkContinue:
GuiControlGet, url, GitHubLink:, LLARSGitHubLinkUrl
if !RegExMatch(url, "i)^https://github\.com/([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)/?$", repoMatch)
{
    LLARS_GitHubUpdateAlert("Enter the public GitHub repository URL, for example https://github.com/xiloube/kBot.")
    return
}
record := LLARS_SelectorGetRecord(LLARSGitHubUpdateRecord)
if !LLARS_ImportIsManaged(record)
    return
Gui, GitHubLink:Destroy
LLARSGitHubLinkHwnd := 0
LLARS_GitHubUpdateFetch(record, repoMatch1, repoMatch2, "", true)
return

GitHubLinkClose:
GitHubLinkGuiClose:
GitHubLinkGuiEscape:
LLARSGitHubQuickMode := false
Gui, GitHubLink:Destroy
LLARSGitHubLinkHwnd := 0
return

LLARS_GitHubUpdateAlert(message)
{
    global LLARSEditScriptsHwnd, LLARSGitHubLinkHwnd, LLARSGitHubUpdateHwnd, LLARSGitHubQuickMode
    if (LLARSGitHubLinkHwnd && DllCall("user32\IsWindow", "Ptr", LLARSGitHubLinkHwnd))
        Gui, GitHubLink:Default
    else if (LLARSGitHubUpdateHwnd && DllCall("user32\IsWindow", "Ptr", LLARSGitHubUpdateHwnd))
        Gui, GitHubUpdate:Default
    else if (LLARSGitHubQuickMode)
        Gui, 1:Default
    else
        Gui, EditScripts:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, 0x40030, GitHub Updates, %message%
    LLARS_VisualPaintReady(LLARSEditScriptsHwnd)
    Gui, 1:Default
}

; No automatic download checks: the user must explicitly request one.
LLARS_GitHubUpdateFetch(record, owner, repo, entry, legacy)
{
    global LLARSGitHubQuickMode
    global LLARSGitHubUpdateStage, LLARSGitHubUpdateFolder, LLARSGitHubUpdateManaged
    global LLARSGitHubUpdateOwner, LLARSGitHubUpdateRepo, LLARSGitHubUpdateEntry, LLARSGitHubUpdateSHA
    global LLARSGitHubUpdateDigest, LLARSGitHubUpdateRecord, LLARSGitHubUpdateCanApply
    LLARS_GitHubUpdateCleanup()
    helper := A_ScriptDir . "\Core\LLARS_GitHubImport.ps1"
    powershell := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
    if (!FileExist(helper) || !FileExist(powershell))
    {
        LLARS_GitHubUpdateAlert("GitHub download components are missing. Re-extract LLARS.")
        return
    }
    result := LLARS_PackageTemp("github_update_stage") . ".ini"
    url := "https://github.com/" . owner . "/" . repo
    cmd := """" . powershell . """ -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File """ . helper . """ -Action Stage -Url """ . url . """ -Result """ . result . """"
    RunWait, %cmd%,, Hide UseErrorLevel
    exitCode := ErrorLevel
    status := LLARS_ConfigReadFile(result, "Result", "Status", "ERROR")
    message := LLARS_ConfigReadFile(result, "Result", "Message", "The repository could not be downloaded.")
    if (exitCode != 0 || status != "OK")
    {
        FileDelete, %result%
        LLARS_GitHubUpdateAlert("Could not check GitHub: " . message)
        return
    }
    LLARSGitHubUpdateStage := LLARS_ConfigReadFile(result, "Result", "Stage", "")
    LLARSGitHubUpdateFolder := LLARS_ConfigReadFile(result, "Result", "Folder", "")
    LLARSGitHubUpdateOwner := LLARS_ConfigReadFile(result, "Result", "Owner", "")
    LLARSGitHubUpdateRepo := LLARS_ConfigReadFile(result, "Result", "Repo", "")
    LLARSGitHubUpdateSHA := LLARS_ConfigReadFile(result, "Result", "SHA", "")
    count := LLARS_ConfigReadFile(result, "Result", "Count", "0")
    if (!RegExMatch(count, "^\d+$") || count < 1 || count > 75)
    {
        FileDelete, %result%
        LLARS_GitHubUpdateCleanup()
        LLARS_GitHubUpdateAlert("GitHub returned an invalid script inventory. Nothing was changed.")
        return
    }
    scripts := []
    Loop, %count%
        scripts.Push(LLARS_ConfigReadFile(result, "Result", "Script" . A_Index, ""))
    FileDelete, %result%
    if (owner != LLARSGitHubUpdateOwner || repo != LLARSGitHubUpdateRepo || !LLARS_GitHubUpdateStageValid())
    {
        LLARS_GitHubUpdateCleanup()
        LLARS_GitHubUpdateAlert("GitHub returned an unexpected repository or unsafe staging folder.")
        return
    }
    if (legacy)
    {
        candidates := []
        for _, candidate in scripts
        {
            SplitPath, candidate, leaf
            if (leaf = record.FileName)
                candidates.Push(candidate)
        }
        if (candidates.Length() != 1)
        {
            LLARS_GitHubUpdateCleanup()
            LLARS_GitHubUpdateAlert("Cannot safely link this older import: GitHub must have exactly one script named '" . record.FileName . "'. Choose a script manually in the repository if filenames were changed.")
            return
        }
        entry := candidates[1]
        if (LLARSGitHubQuickMode)
            Gui, 1:Default
        else
            Gui, EditScripts:Default
        Gui, +OwnDialogs +AlwaysOnTop
        MsgBox, 0x40024, Link GitHub Import, % "Link '" . record.Name . "' to the current public GitHub repository?`n`nThis identifies your existing files as the starting baseline. LLARS cannot tell which were edited before linking. Review all differences before updating; a complete backup is retained. Nothing is executed.`n`nContinue?"
        IfMsgBox, No
        {
            LLARS_GitHubUpdateCleanup()
            return
        }
    }
    selected := false
    for _, candidate in scripts
        if (candidate = entry)
            selected := true
    if (!selected)
    {
        LLARS_GitHubUpdateCleanup()
        LLARS_GitHubUpdateAlert("The original .ahk entry point no longer exists at the repository's current revision. No files were changed.")
        return
    }
    LLARSGitHubUpdateEntry := entry
    LLARSGitHubUpdateManaged := LLARS_PackageSourceFolder(record)
    if !LLARS_ImportSafePath(LLARSGitHubUpdateManaged)
    {
        LLARS_GitHubUpdateCleanup()
        LLARS_GitHubUpdateAlert("The managed script folder failed safety validation.")
        return
    }
    if (legacy)
    {
        if !LLARS_GitHubUpdateRun("Adopt", LLARSGitHubUpdateManaged, LLARSGitHubUpdateFolder, owner, repo, entry, LLARSGitHubUpdateSHA, runError, initResult)
        {
            LLARS_GitHubUpdateCleanup()
            LLARS_GitHubUpdateAlert("Could not link this older import: " . runError)
            return
        }
        FileDelete, %initResult%
    }
    if !LLARS_GitHubUpdateRun("Compare", LLARSGitHubUpdateManaged, LLARSGitHubUpdateFolder, owner, repo, entry, LLARSGitHubUpdateSHA, runError, compareResult)
    {
        LLARS_GitHubUpdateCleanup()
        LLARS_GitHubUpdateAlert("Could not compare the script folders: " . runError)
        return
    }
    LLARS_GitHubUpdateShow(record, compareResult)
    FileDelete, %compareResult%
}

LLARS_GitHubUpdateStageValid()
{
    global LLARSGitHubUpdateStage, LLARSGitHubUpdateFolder, LLARSGitHubUpdateSHA
    if !RegExMatch(LLARSGitHubUpdateSHA, "i)^[a-f0-9]{40}$")
        return false
    prefix := RTrim(A_Temp, "\") . "\LLARS_GitHub_Stage_"
    if (SubStr(LLARSGitHubUpdateStage, 1, StrLen(prefix)) != prefix || !RegExMatch(SubStr(LLARSGitHubUpdateStage, StrLen(prefix)+1), "i)^[a-f0-9]{32}$"))
        return false
    if (SubStr(LLARSGitHubUpdateFolder, 1, StrLen(LLARSGitHubUpdateStage)+1) != LLARSGitHubUpdateStage . "\")
        return false
    return LLARS_ImportSafePath(LLARSGitHubUpdateStage) && LLARS_ImportSafePath(LLARSGitHubUpdateFolder)
}

LLARS_GitHubUpdateShow(record, result)
{
    global LLARSGitHubQuickMode
    global LLARSGitHubUpdateHwnd, LLARSGitHubUpdateDigest, LLARSGitHubUpdateCanApply
    global LLARSGitHubUpdateReview, LLARSGitHubUpdateStatus, LLARSGitHubUpdateApplyButton
    global LLARSGitHubUpdateOwner, LLARSGitHubUpdateRepo, LLARSGitHubUpdateSHA, LLARSGitHubApplyHwnd
    count := LLARS_ConfigReadFile(result, "Result", "Count", "0")
    conflicts := LLARS_ConfigReadFile(result, "Result", "ConflictCount", "0")
    LLARSGitHubUpdateDigest := LLARS_ConfigReadFile(result, "Result", "Digest", "")
    LLARSGitHubUpdateCanApply := LLARS_ConfigReadFile(result, "Result", "CanApply", "0") = "1"
    oldSha := LLARS_ConfigReadFile(result, "Result", "PreviousSHA", "unknown")
    message := LLARS_ConfigReadFile(result, "Result", "Message", "Review the changes below.")
    review := "Repo: " . LLARSGitHubUpdateOwner . "/" . LLARSGitHubUpdateRepo . "`r`n"
    review .= "Previously installed: " . SubStr(oldSha, 1, 12) . "`r`n"
    review .= "Available now: " . SubStr(LLARSGitHubUpdateSHA, 1, 12) . "`r`n`r`n"
    if (count = 0)
        review .= "No upstream file changes found in this script's folder.`r`n"
    Loop, %count%
        review .= LLARS_ConfigReadFile(result, "Result", "Change" . A_Index, "") . "`r`n"
    if (conflicts > 0)
    {
        review .= "`r`nLOCAL FILE CONFLICTS - UPDATE BLOCKED`r`n"
        Loop, %conflicts%
            review .= LLARS_ConfigReadFile(result, "Result", "Conflict" . A_Index, "") . "`r`n"
    }
    review .= "`r`nPersonal Config.ini, Instructions.txt and local-only files are preserved.`r`n"
    review .= "An entire original-folder backup is retained before applying. No script is run."
    Gui, GitHubUpdate:Destroy
    if (LLARSGitHubQuickMode)
        Gui, GitHubUpdate:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSGitHubUpdateHwnd, GitHub Script Updates
    else
        Gui, GitHubUpdate:New, +OwnerEditScripts +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSGitHubUpdateHwnd, GitHub Script Updates
    Gui, GitHubUpdate:Margin, 0, 0
    LLARS_VisualPrepare("GitHubUpdate")
    LLARS_VisualModalHeader("GitHubUpdate", 700, "REVIEW GITHUB SCRIPT UPDATE")
    LLARS_VisualCard("GitHubUpdate", 12, 82, 676, 498)
    Gui, GitHubUpdate:Font, s12 Bold c173A61, Segoe UI
    Gui, GitHubUpdate:Add, Text, x28 y98 w645 h30 BackgroundTrans, % record.Name
    Gui, GitHubUpdate:Font, s10 Norm c40546A, Segoe UI
    Gui, GitHubUpdate:Add, Text, x28 y130 w645 h43 +Wrap vLLARSGitHubUpdateStatus BackgroundTrans, %message%
    Gui, GitHubUpdate:Font, s10 Norm c24324A, Segoe UI
    Gui, GitHubUpdate:Add, Edit, x28 y181 w644 h295 +ReadOnly +VScroll +Wrap -HScroll vLLARSGitHubUpdateReview, %review%
    Gui, GitHubUpdate:Font, s10 Norm c40546A, Segoe UI
    Gui, GitHubUpdate:Add, Text, x28 y485 w642 h23 BackgroundTrans, Review the repository code and affected files before updating.
    Gui, GitHubUpdate:Font, s10 Bold c24324A, Segoe UI
    Gui, GitHubUpdate:Add, Button, x28 y521 w202 h36 +HwndLLARSGitHubApplyHwnd vLLARSGitHubUpdateApplyButton gGitHubUpdateApply, Apply Reviewed Update
    Gui, GitHubUpdate:Add, Button, x249 y521 w201 h36 gGitHubUpdateChangelog, Open Changelog
    Gui, GitHubUpdate:Add, Button, x470 y521 w202 h36 gGitHubUpdateClose, Close
    LLARS_VisualRegisterButton(LLARSGitHubApplyHwnd, "Apply Reviewed Update", true)
    if (!LLARSGitHubUpdateCanApply)
        GuiControl, GitHubUpdate:Disable, LLARSGitHubUpdateApplyButton
    LLARS_VisualStyleControls(LLARSGitHubUpdateHwnd)
    Gui, GitHubUpdate:Show, w700 h596 Center, GitHub Script Updates
    LLARS_VisualFinish("GitHubUpdate")
    GuiControl, GitHubUpdate:Focus, LLARSGitHubUpdateApplyButton
}

GitHubUpdateApply:
if (!LLARSGitHubUpdateCanApply || !LLARS_GitHubUpdateStageValid())
{
    LLARS_GitHubUpdateAlert("This update has expired. Check GitHub again before applying.")
    return
}
Gui, GitHubUpdate:Default
Gui, +OwnDialogs +AlwaysOnTop
MsgBox, 0x40024, Apply GitHub Update, % "Replace the reviewed GitHub files for '" . LLARSGitHubUpdateRecord . "'?`n`nLLARS keeps a complete backup of your current imported folder and writes an update changelog. Config.ini, Instructions.txt and other personal files are preserved. No imported code runs during updating."
IfMsgBox, No
    return
GuiControl, GitHubUpdate:Disable, LLARSGitHubUpdateApplyButton
if !LLARS_GitHubUpdateRun("Apply", LLARSGitHubUpdateManaged, LLARSGitHubUpdateFolder, LLARSGitHubUpdateOwner, LLARSGitHubUpdateRepo, LLARSGitHubUpdateEntry, LLARSGitHubUpdateSHA, runError, applyResult, LLARSGitHubUpdateDigest)
{
    GuiControl, GitHubUpdate:, LLARSGitHubUpdateStatus, % "Update stopped: " . runError
    GuiControl, GitHubUpdate:Enable, LLARSGitHubUpdateApplyButton
    return
}
backupPath := LLARS_ConfigReadFile(applyResult, "Result", "Backup", "")
FileDelete, %applyResult%
GuiControl, GitHubUpdate:, LLARSGitHubUpdateStatus, Updated successfully. A changelog is saved in the imported script folder, and a complete backup was retained.
LLARSGitHubUpdateCanApply := false
LLARS_GitHubUpdateCleanup()
return

GitHubUpdateChangelog:
if (LLARSGitHubUpdateManaged != "")
{
    path := LLARSGitHubUpdateManaged . "\LLARS-GitHub-Update-Log.md"
    if FileExist(path)
        Run, % "notepad.exe """ . path . """"
    else
        LLARS_GitHubUpdateAlert("The update changelog will be created when you apply an update.")
}
return

GitHubUpdateClose:
GitHubUpdateGuiClose:
GitHubUpdateGuiEscape:
LLARSGitHubQuickMode := false
Gui, GitHubUpdate:Destroy
LLARSGitHubUpdateHwnd := 0
LLARS_GitHubUpdateCleanup()
return

LLARS_GitHubUpdateCleanup()
{
    global LLARSGitHubUpdateStage, LLARSGitHubUpdateFolder, LLARSGitHubUpdateManaged
    global LLARSGitHubUpdateSHA, LLARSGitHubUpdateEntry, LLARSGitHubUpdateDigest, LLARSGitHubUpdateCanApply
    if (LLARSGitHubUpdateStage != "")
    {
        prefix := RTrim(A_Temp, "\") . "\LLARS_GitHub_Stage_"
        stage := LLARSGitHubUpdateStage
        StringLower, stage, stage
        StringLower, prefix, prefix
        if (SubStr(stage, 1, StrLen(prefix)) = prefix && RegExMatch(SubStr(stage, StrLen(prefix)+1), "i)^[a-f0-9]{32}$") && LLARS_ImportSafePath(LLARSGitHubUpdateStage))
            FileRemoveDir, %LLARSGitHubUpdateStage%, 1
    }
    LLARSGitHubUpdateStage := ""
    LLARSGitHubUpdateFolder := ""
    LLARSGitHubUpdateSHA := ""
    LLARSGitHubUpdateEntry := ""
    LLARSGitHubUpdateDigest := ""
    LLARSGitHubUpdateCanApply := false
}

CustomImport:
if (LLARSCustomSource = "")
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", "Choose an .ahk file first.")
    return
}
GuiControlGet, importName, CustomScripts:, LLARSCustomName
GuiControlGet, importCategory, CustomScripts:, LLARSCustomCategory
GuiControlGet, importDescription, CustomScripts:, LLARSCustomDescription
GuiControlGet, importDifficulty, CustomScripts:, LLARSCustomDifficulty
GuiControlGet, importAuthor, CustomScripts:, LLARSCustomAuthor
; Package schema retains an internal legacy compatibility value, not a creator form field.
importVersion := "1.0.0"
SplitPath, LLARSCustomSource, importFile
importSource := (LLARSGitHubStage != "") ? ("GitHub: " . LLARSGitHubOwner . "/" . LLARSGitHubRepo) : ("Your PC: " . importFile)
importGuide := LLARSCustomGuideEdited ? "Your written instructions" : "Included or starter instructions"
importSummary := "Add this script to My Scripts?`n`n"
importSummary .= "Name: " . importName . "`nAuthor: " . importAuthor . "`nFrom: " . importSource . "`n"
importSummary .= "Setup guide: " . importGuide . "`n`n"
importSummary .= "LLARS will copy the script and files in its folder. Files outside that folder are not included.`n`n"
importSummary .= "Nothing will run during import. Only open scripts from authors you trust, after reviewing their code."
if !LLARS_CustomScriptsConfirm("Add Script to LLARS", importSummary)
    return
if !LLARS_ImportScript(A_ScriptDir, LLARSCustomSource, importName, importDifficulty, importDescription, importCategory, importError, importAuthor, importVersion)
{
    LLARS_CustomScriptsAlert(48, "Custom Script Import", importError)
    return
}
if !LLARS_SelectorRefreshRegistry("", true)
{
    LLARS_GitHubCleanup()
    LLARS_CustomScriptsAlert(48, "Custom Script Import", "The copied script was registered but the Launcher could not refresh. Restart LLARS to reload the catalog.")
    return
}
importedRecord := LLARS_SelectorGetRecord(importName)
createdGuide := LLARSCustomGuideEdited ? LLARS_CustomInstructionsWrite(importedRecord, LLARSCustomGuideDraft, guideError) : LLARS_CustomInstructionsEnsure(importedRecord, guideError)
; Record the exact commit and upstream file hashes while the validated download
; is still staged. An update can then refuse to overwrite local modifications.
trackOK := true
if (LLARSGitHubStage != "")
    trackOK := LLARS_GitHubInitializeTracking(importedRecord, trackError)
; Close the complete import stack after a successful copy. The existing
; My Scripts list is the only destination; no extra results/details screen,
; reset form, or success MsgBox is shown.
Gosub, CustomClose
LLARS_SelectorShowImportedInMyScripts(importName)
if (!createdGuide)
    LLARS_CustomScriptsAlert(48, "Imported - Instructions Needed", "The script was imported, but Instructions.txt could not be prepared: " . guideError . "`nUse My Scripts to edit its instructions.")
if (!trackOK)
    LLARS_CustomScriptsAlert(48, "GitHub Update Tracking", "The script was imported, but update tracking could not be saved: " . trackError . "`nYou may link it later using Edit Scripts.")
return

CustomInstructions:
if (LLARSCustomSource = "")
{
    LLARS_CustomScriptsAlert(48, "Setup Instructions", "Choose a script from your PC or GitHub before writing its setup instructions.")
    return
}
LLARS_CustomInstructionsDraftShow()
return

; Optional pre-import guide editor. The draft exists only in Launcher memory until
; the user confirms Import .ahk. The source folder and GitHub staging area stay
; byte-for-byte unchanged, including any original Instructions.txt.
LLARS_CustomInstructionsDraftShow()
{
    global LLARSCustomSource, LLARSCustomGuideEdited, LLARSCustomGuideDraft, LLARSCustomGuideHwnd
    global LLARSCustomGuideEditor
    if (LLARSCustomSource = "" || !FileExist(LLARSCustomSource))
    {
        LLARS_CustomScriptsAlert(48, "Setup Instructions", "Choose an .ahk file first.")
        return
    }
    SplitPath, LLARSCustomSource,, sourceFolder
    sourceGuide := sourceFolder . "\Instructions.txt"
    if (LLARSCustomGuideEdited)
        content := LLARSCustomGuideDraft
    else if FileExist(sourceGuide)
    {
        if (InStr(FileExist(sourceGuide), "D") || !LLARS_ImportSafePath(sourceGuide))
        {
            LLARS_CustomScriptsAlert(48, "Setup Instructions", "The source has an invalid Instructions.txt. Review the folder before importing.")
            return
        }
        FileGetSize, guideBytes, %sourceGuide%
        if (guideBytes > 65536)
        {
            LLARS_CustomScriptsAlert(48, "Setup Instructions", "The existing guide is too large for this editor. You can keep it unchanged and edit it after importing.")
            return
        }
        FileRead, content, %sourceGuide%
        if (ErrorLevel)
        {
            LLARS_CustomScriptsAlert(48, "Setup Instructions", "Could not read the source instructions.")
            return
        }
    }
    else
    {
        GuiControlGet, draftName, CustomScripts:, LLARSCustomName
        content := LLARS_CustomInstructionsTemplate(Trim(draftName) = "" ? "My Script" : draftName)
    }
    Gui, CustomGuide:Destroy
    Gui, CustomGuide:New, +OwnerCustomScripts +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSCustomGuideHwnd, Setup Instructions
    Gui, CustomGuide:Margin, 0, 0
    LLARS_VisualPrepare("CustomGuide")
    LLARS_VisualModalHeader("CustomGuide", 590, "SETUP INSTRUCTIONS")
    LLARS_VisualCard("CustomGuide", 12, 82, 566, 406)
    Gui, CustomGuide:Font, s10 Norm c24324A, Segoe UI
    Gui, CustomGuide:Add, Text, x24 y93 w542 h36 +Wrap BackgroundTrans, Optional: Describe setup, hotkeys, dependencies and how to stop the script. Save here before you import; the downloaded source is not changed.
    Gui, CustomGuide:Add, Edit, x24 y138 w542 h296 +Multi +VScroll +WantTab vLLARSCustomGuideEditor, %content%
    Gui, CustomGuide:Add, Button, x24 y448 w250 h31 gCustomGuideSave, Save for Import
    Gui, CustomGuide:Add, Button, x293 y448 w273 h31 gCustomGuideCancel, Cancel
    ; Keep Save and Cancel as native keyboard-accessible controls.
    LLARS_VisualStyleControls(LLARSCustomGuideHwnd)
    Gui, CustomGuide:Show, w590 h500 Center, Setup Instructions
    LLARS_VisualFinish("CustomGuide")
    ; AHK can select all pre-filled Edit text on initial focus. Leave the
    ; guide intact and the caret at the beginning, ready for deliberate edits.
    GuiControl, CustomGuide:Focus, LLARSCustomGuideEditor
    GuiControlGet, guideEditHwnd, CustomGuide:Hwnd, LLARSCustomGuideEditor
    if (guideEditHwnd)
    {
        DllCall("user32\SendMessageW", "Ptr", guideEditHwnd, "UInt", 0xB1, "Ptr", 0, "Ptr", 0, "Ptr") ; EM_SETSEL: no selection
        DllCall("user32\SendMessageW", "Ptr", guideEditHwnd, "UInt", 0xB7, "Ptr", 0, "Ptr", 0, "Ptr") ; EM_SCROLLCARET
    }
}

LLARS_CustomGuideAlert(message)
{
    global LLARSCustomGuideHwnd
    Gui, CustomGuide:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, 0x40030, Setup Instructions, %message%
    LLARS_VisualPaintReady(LLARSCustomGuideHwnd)
    Gui, 1:Default
}

CustomGuideSave:
GuiControlGet, guideText, CustomGuide:, LLARSCustomGuideEditor
if (Trim(guideText) = "")
{
    LLARS_CustomGuideAlert("Add at least one instruction or choose Cancel to leave the guide unchanged.")
    return
}
if (StrLen(guideText) > 32768)
{
    LLARS_CustomGuideAlert("Please shorten the setup guide to 32,768 characters or fewer.")
    return
}
LLARSCustomGuideDraft := guideText
LLARSCustomGuideEdited := true
Gui, CustomGuide:Destroy
LLARSCustomGuideHwnd := 0
GuiControl, CustomScripts:, LLARSCustomGuideStatus, Guide ready to import
LLARS_VisualPaintReady(LLARSCustomHwnd)
return

CustomGuideCancel:
CustomGuideGuiClose:
CustomGuideGuiEscape:
Gui, CustomGuide:Destroy
LLARSCustomGuideHwnd := 0
LLARS_VisualPaintReady(LLARSCustomHwnd)
return

; Exactly the same starter text is used in the pre-import editor and for a
; managed import without a supplied guide.
LLARS_CustomInstructionsTemplate(name)
{
    content := "DRAFT - REVIEW BEFORE SHARING`r`n`r`n"
    content .= name . "`r`n`r`n"
    content .= "BEFORE YOU START`r`n- [Explain the purpose and prerequisites.]`r`n- [List the game/application and any dependencies.]`r`n`r`n"
    content .= "SETUP REQUIREMENTS`r`n- [Document hotkeys, coordinates, colors, timers and required settings.]`r`n`r`n"
    content .= "STEPS TO USE`r`n1. [Where to begin.]`r`n2. [What to configure.]`r`n3. [How to start, monitor and stop safely.]`r`n`r`n"
    content .= "TROUBLESHOOTING / NOTES`r`n- [Known limitations and what to check if it fails.]`r`n"
    return content
}

; Only write a user-approved draft into the newly registered managed copy.
LLARS_CustomInstructionsWrite(record, content, ByRef error)
{
    error := ""
    if !LLARS_ImportIsManaged(record)
    {
        error := "The imported script entry could not be found."
        return false
    }
    folder := LLARS_PackageSourceFolder(record)
    guide := folder . "\Instructions.txt"
    ; A new Instructions.txt does not exist yet; validate the containing folder
    ; and check the file itself only if it is already present.
    if (!LLARS_ImportSafePath(folder) || (FileExist(guide) && (InStr(FileExist(guide), "D") || !LLARS_ImportSafePath(guide))))
    {
        error := "The copied instructions path is unsafe or not a file."
        return false
    }
    file := FileOpen(guide, "w", "UTF-8")
    if !IsObject(file)
    {
        error := "Could not save setup instructions to the imported script."
        return false
    }
    file.Write(content)
    file.Close()
    return FileExist(guide) ? true : false
}

; Create a guide only for a managed import. Keep an existing guide exactly as-is.
; This never runs, parses, or changes the imported script source.
LLARS_CustomInstructionsEnsure(record, ByRef error)
{
    error := ""
    if !LLARS_ImportIsManaged(record)
    {
        error := "Choose a managed imported script before editing instructions."
        return false
    }
    folder := LLARS_PackageSourceFolder(record)
    if !LLARS_ImportSafePath(folder)
    {
        error := "The imported script folder is missing or unsafe."
        return false
    }
    guide := folder . "\Instructions.txt"
    if FileExist(guide)
    {
        if InStr(FileExist(guide), "D")
        {
            error := "Instructions.txt is a folder, not a file."
            return false
        }
        if !LLARS_ImportSafePath(guide)
        {
            error := "The instructions path is unsafe."
            return false
        }
        return true
    }
    content := LLARS_CustomInstructionsTemplate(record.Name)
    file := FileOpen(guide, "w", "UTF-8")
    if !IsObject(file)
    {
        error := "Could not create Instructions.txt in the imported script folder."
        return false
    }
    file.Write(content)
    file.Close()
    return FileExist(guide) ? true : false
}

CustomClose:
CustomScriptsGuiClose:
CustomScriptsGuiEscape:
Gui, GitHubUrl:Destroy
LLARSGitHubUrlHwnd := 0
Gui, GitHubPick:Destroy
LLARSGitHubPickHwnd := 0
Gui, CustomGuide:Destroy
LLARSCustomGuideHwnd := 0
LLARS_GitHubCleanup()
Gui, CustomScripts:Destroy
LLARSCustomHwnd := 0
LLARSCustomGuideDraft := ""
LLARSCustomGuideEdited := false
return

LLARS_SelectorReplacePreference(list, oldName, newName)
{
    result := ""
    for _, item in StrSplit(list, "|")
    {
        if (item = "")
            continue
        if (item = oldName)
            item := newName
        result .= (result = "" ? "" : "|") . item
    }
    return result
}

SelectorHeaderPreferences:
LLARS_HeaderPrefsShow()
return

HeaderPrefsPrevious:
headerCatalog := LLARS_VisualHeaderCatalog()
LLARSHeaderPrefsIndex := (LLARSHeaderPrefsIndex <= 1) ? headerCatalog.Length() : LLARSHeaderPrefsIndex - 1
LLARS_HeaderPrefsPreviewChosen()
return

HeaderPrefsNext:
headerCatalog := LLARS_VisualHeaderCatalog()
LLARSHeaderPrefsIndex := Mod(LLARSHeaderPrefsIndex, headerCatalog.Length()) + 1
LLARS_HeaderPrefsPreviewChosen()
return

HeaderPrefsSave:
GuiControlGet, headerMode, HeaderPrefs:, LLARSHeaderPrefsMode
StringLower, headerMode, headerMode
headerItems := LLARS_VisualHeaderCatalog()
if (LLARSHeaderPrefsIndex < 1 || LLARSHeaderPrefsIndex > headerItems.Length())
{
    Gui, HeaderPrefs:Default
    Gui, +OwnDialogs +AlwaysOnTop
    MsgBox, 262192, Header Appearance, The selected header is unavailable. Please reopen Header Style.
    return
}
headerName := headerItems[LLARSHeaderPrefsIndex].Id
if !LLARS_VisualHeaderSavePreferences(headerMode, headerName, preferenceError)
{
    MsgBox, 262192, Header Appearance, %preferenceError%
    return
}
Gui, HeaderPrefs:Destroy
Gui, 1:Default
Gui, +OwnDialogs
MsgBox, 262208, Header Appearance, Preference saved. Your active session keeps its current header; the next launch uses the new setting.
return

HeaderPrefsCancel:
HeaderPrefsGuiClose:
HeaderPrefsGuiEscape:
Gui, HeaderPrefs:Destroy
return

SelectorFilterChanged:
LLARS_SelectorApplyFilter()
return

SelectorFocusSearch:
; Modal file pickers and confirmation boxes may own the focus. Never
; let the global Enter/Ctrl+F hotkeys launch a script while either dialog exists.
if ((LLARSSelectorAddHwnd && DllCall("user32\IsWindow", "Ptr", LLARSSelectorAddHwnd))
    || (LLARSHeaderPrefsHwnd && DllCall("user32\IsWindow", "Ptr", LLARSHeaderPrefsHwnd))
    || (LLARSCustomHwnd && DllCall("user32\IsWindow", "Ptr", LLARSCustomHwnd))
    || (LLARSPackageExportHwnd && DllCall("user32\IsWindow", "Ptr", LLARSPackageExportHwnd))
    || WinExist("Instructions - ahk_class AutoHotkeyGUI"))
    return
; Search is a Library action. Bring its field into view before focusing it.
LLARS_HubPage("Library")
GuiControl, 1:Focus, SelectorSearch
return

SelectorToggleFavorite:
GuiControlGet, selectedScript, 1:, ScriptListBox
if (selectedScript = "")
	return
if LLARS_SelectorListContains(LLARS_SelectorFavorites, selectedScript)
{
	updated := ""
	for _, item in StrSplit(LLARS_SelectorFavorites, "|")
	{
		if (item = "" || item = selectedScript)
			continue
		updated .= (updated = "" ? "" : "|") . item
	}
	LLARS_SelectorFavorites := updated
}
else
{
	LLARS_SelectorFavorites .= (LLARS_SelectorFavorites = "" ? "" : "|") . selectedScript
}
LLARS_SelectorSavePreferences()
GuiControlGet, selectorView, 1:, SelectorView
if (selectorView = "Favorites")
	LLARS_SelectorApplyFilter()
else
	LLARS_SelectorUpdateFavoriteButton()
return

SelectorClearFilters:
GuiControl, 1:, SelectorSearch,
GuiControl, 1:ChooseString, SelectorView, All Scripts
GuiControl, 1:ChooseString, SelectorCategory, All Categories
GuiControl, 1:ChooseString, SelectorDifficulty, All Difficulties
GuiControl, 1:ChooseString, SelectorScriptFamily, All Types
LLARS_SelectorApplyFilter()
GuiControl, 1:Focus, SelectorSearch
return

; ==================================================================================
; |     FUNCTION STORAGE     -     FUNCTION STORAGE     -     FUNCTION STORAGE     |
; ==================================================================================

; Allows the borderless Selector to be dragged from its background/header
; without stealing clicks from interactive controls. The move is intentionally
; unclamped until Windows ends the drag so crossing monitor boundaries works.
WM_LBUTTONDOWN(wParam := 0, lParam := 0, msg := 0, hwnd := 0) {
	global LLARSSelectorHwnd, LLARS_SelectorMoving, LLARSSelectorCloseHwnd, LLARSSelectorHeaderButtonHwnd
	if (!LLARSSelectorHwnd || !hwnd)
		return

	rootHwnd := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
	if (rootHwnd != LLARSSelectorHwnd)
		return

	WinGetClass, clickedClass, ahk_id %hwnd%
	if (hwnd != LLARSSelectorHwnd && clickedClass != "Static")
		return
	; Static controls now include clickable navigation and quiet text links.
	; Only the actual banner can initiate dragging; never swallow their clicks.
	if (hwnd = LLARSSelectorCloseHwnd || hwnd = LLARSSelectorHeaderButtonHwnd)
		return
	VarSetCapacity(cursor, 8, 0)
	DllCall("user32\GetCursorPos", "Ptr", &cursor)
	DllCall("user32\ScreenToClient", "Ptr", LLARSSelectorHwnd, "Ptr", &cursor)
	if (NumGet(cursor, 4, "Int") > 85)
		return

	LLARS_SelectorMoving := true
	PostMessage, 0xA1, 2,,, ahk_id %LLARSSelectorHwnd%
}

WM_ENTERSIZEMOVE(wParam := 0, lParam := 0, msg := 0, hwnd := 0) {
	global LLARSSelectorHwnd, LLARS_SelectorMoving
	if (hwnd = LLARSSelectorHwnd)
		LLARS_SelectorMoving := true
}

WM_EXITSIZEMOVE(wParam := 0, lParam := 0, msg := 0, hwnd := 0) {
	global LLARSSelectorHwnd, LLARS_SelectorMoving
	if (hwnd = LLARSSelectorHwnd)
	{
		LLARS_SelectorMoving := false
		CheckPOS(hwnd)
		LLARS_SelectorSavePosition(hwnd)
	}
}

; Recover the Selector after monitor attach/detach or desktop topology changes
; without continuously clamping the window during a user drag.
WM_DISPLAYCHANGE(wParam := 0, lParam := 0, msg := 0, hwnd := 0) {
	global LLARSSelectorHwnd, LLARS_SelectorMoving
	if (!LLARS_SelectorMoving && LLARSSelectorHwnd)
	{
		CheckPOS(LLARSSelectorHwnd)
		LLARS_SelectorSavePosition(LLARSSelectorHwnd)
	}
}

; Keeps the Selector inside the work area of the monitor nearest the window.
; This supports negative desktop coordinates and monitor removal without assuming
; the primary display dimensions.
CheckPOS(hwnd := "")
{
	global LLARSSelectorHwnd
	if (hwnd = "")
		hwnd := LLARSSelectorHwnd
	if (!hwnd || hwnd != LLARSSelectorHwnd)
		return

	WinGetPos, GUIx, GUIy, GUIw, GUIh, ahk_id %hwnd%
	if (GUIw = "" || GUIh = "")
		return

	hMonitor := DllCall("MonitorFromWindow", "Ptr", hwnd, "UInt", 2, "Ptr")
	if (hMonitor)
	{
		VarSetCapacity(monitorInfo, 40, 0)
		NumPut(40, monitorInfo, 0, "UInt")
		if DllCall("GetMonitorInfo", "Ptr", hMonitor, "Ptr", &monitorInfo)
		{
			workLeft := NumGet(monitorInfo, 20, "Int")
			workTop := NumGet(monitorInfo, 24, "Int")
			workRight := NumGet(monitorInfo, 28, "Int")
			workBottom := NumGet(monitorInfo, 32, "Int")
		}
	}

	if (workRight = "" || workBottom = "")
	{
		SysGet, workLeft, 76
		SysGet, workTop, 77
		SysGet, virtualWidth, 78
		SysGet, virtualHeight, 79
		workRight := workLeft + virtualWidth
		workBottom := workTop + virtualHeight
	}

	X := GUIx
	Y := GUIy
	maxX := workRight - GUIw
	maxY := workBottom - GUIh
	if (maxX < workLeft)
		maxX := workLeft
	if (maxY < workTop)
		maxY := workTop

	if (X < workLeft)
		X := workLeft
	if (Y < workTop)
		Y := workTop
	if (X > maxX)
		X := maxX
	if (Y > maxY)
		Y := maxY

	if (X != GUIx || Y != GUIy)
		WinMove, ahk_id %hwnd%,, X, Y
}

; Finds existing LLARS AutoHotkey windows and closes them
; to prevent multiple active LLARS instances from running simultaneously.
CloseOtherLLARS()
{
	WinGet, hWndList, List, LLARS
	WinGet, hWndList2, List, Script Selector
	
	Loop, %hWndList%
	{
		hWnd := hWndList%A_Index%
		
		WinGet, processName, ProcessName, ahk_id %hWnd%
		
		if (processName = "AutoHotkey.exe" || processName = "AutoHotkeyU64.exe" || processName = "AutoHotkeyU32.exe")
		{
			WinClose, % "ahk_id " hWnd
		}
	}
	
	Loop, %hWndList2%
	{
		hWnd := hWndList2%A_Index%
		
		WinGet, processName, ProcessName, ahk_id %hWnd%
		
		if (processName = "AutoHotkey.exe" || processName = "AutoHotkeyU64.exe" || processName = "AutoHotkeyU32.exe")
		{
			WinClose, % "ahk_id " hWnd
		}
	}
}





; Show only the configuration types actually detected from this script's INI.
; Do not imply calibration or execution readiness.
LLARS_SelectorOverviewOptions(record)
{
    caps := record.Capabilities
    options := ""
    for _, field in [{key:"Hotkeys", label:"Hotkeys"}, {key:"Coordinates", label:"Coordinates"}
        , {key:"Colors", label:"Colors"}, {key:"Timer", label:"Timers"}]
    {
        if (caps[field.key])
            options .= (options = "" ? "" : "   " . Chr(0x2022) . "   ") . field.label
    }
    return options = "" ? "No standard setup controls detected" : options
}


LLARS_SelectorUpdateDetails()
{
    ; Library owns the only script preview; the removed Details GUI is never built.
    global LLARS_HubCurrentPage
    if (LLARS_HubCurrentPage = "Library")
        LLARS_HubPreviewUpdate()
}

ScriptSelect:
if (A_GuiEvent = "DoubleClick")
{
    Gosub, Select
    return
}
LLARS_SelectorUpdateFavoriteButton()
LLARS_SelectorUpdateDetails()
return

SelectorReadGuide:
GuiControlGet, selectedScript, 1:, ScriptListBox
record := LLARS_SelectorGetRecord(selectedScript)
if !IsObject(record)
    return
guideText := LLARS_PackageGuideText(record)
Gui, LauncherGuide:Destroy
Gui, LauncherGuide:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow, Script Instructions
Gui, LauncherGuide:Color, FFFFFF, FFFFFF
Gui, LauncherGuide:Font, s11 Norm c20334E, Segoe UI
richModule := DllCall("GetModuleHandleW", "WStr", "Msftedit.dll", "Ptr")
if (!richModule)
    richModule := DllCall("LoadLibraryW", "WStr", "Msftedit.dll", "Ptr")
if (richModule)
{
    Gui, LauncherGuide:Add, Custom, ClassRICHEDIT50W x16 y16 w610 h458 +0x844 +VScroll hwndLLARSLauncherGuideTextHwnd
    LLARS_LauncherGuideFormat(LLARSLauncherGuideTextHwnd, guideText)
}
else
    Gui, LauncherGuide:Add, Edit, x16 y16 w610 h458 ReadOnly +VScroll -WantReturn hwndLLARSLauncherGuideTextHwnd, %guideText%
Gui, LauncherGuide:Font, s10 Bold c20334E, Segoe UI
Gui, LauncherGuide:Add, Button, x264 y483 w110 h32 gLauncherGuideClose vLLARSLauncherGuideClose, Close
Gui, LauncherGuide:Show, w642 h528 Center, % "Instructions - " . record.Name
GuiControl, LauncherGuide:Focus, LLARSLauncherGuideClose
; RichEdit must not show a selected blue document after initial show/focus.
DllCall("SendMessageW", "Ptr", LLARSLauncherGuideTextHwnd, "UInt", 0x00B1, "Ptr", 0, "Ptr", 0)
DllCall("SendMessageW", "Ptr", LLARSLauncherGuideTextHwnd, "UInt", 0x0115, "Ptr", 6, "Ptr", 0)
return

LauncherGuideClose:
LauncherGuideGuiClose:
LauncherGuideGuiEscape:
Gui, LauncherGuide:Destroy
return

; Shows the selected script's real setup sections before opening its Config.ini.
; The Launcher does not instantiate gameplay-only editors or modify the INI.
SelectorOpenConfig:
; The visible Library selection is authoritative. A legacy hidden ListBox
; can be out of sync or absent after browsing other Library filters.
record := LLARS_SelectorGetRecord(LLARS_HubSelected)
if !IsObject(record)
    return
LLARS_LauncherSetupReviewShow(record)
return

SetupReviewSelectSection:
; AltSubmit sends a selected-row event on the FIRST click (and for keyboard
; selection), not just on a double click. Ignore deselection notifications.
if (A_GuiEvent = "Normal" || A_GuiEvent = "DoubleClick"
    || (A_GuiEvent = "I" && InStr(ErrorLevel, "S", true)))
{
    Gui, SetupReview:Default
    Gui, SetupReview:ListView, LLARSReviewSections
    row := (A_EventInfo > 0) ? A_EventInfo : LV_GetNext()
    if (row > 0 && IsObject(LLARSReviewRows) && row <= LLARSReviewRows.Length())
        LLARS_LauncherSetupReviewSelectRow(row)
    Gui, 1:Default
}
return

SetupReviewOpenConfig:
if (LLARSSetupReviewConfig != "" && FileExist(LLARSSetupReviewConfig))
{
    ; Let the external editor appear above this read-only review.
    Gui, SetupReview:-AlwaysOnTop
    Run, % "notepad.exe """ . LLARSSetupReviewConfig . """",, UseErrorLevel
    if (ErrorLevel)
        MsgBox, 0x40030, LLARS - Script Configuration, Could not open the script's Config.ini.
}
return

; The script's existing Setup remains the sole editor. The handoff uses the
; same source-aware consent as the main Launcher: only third-party imports
; prompt, while official LLARS files take the standard launch path.
SetupReviewLaunch:
record := LLARS_SelectorGetRecord(LLARSSetupReviewScriptName)
if !IsObject(record)
    return
reviewTarget := LLARS_LauncherSetupReviewCollect(record)
if (!FileExist(reviewTarget.ScriptPath) || reviewTarget.ScriptPath = "")
{
    MsgBox, 0x40030, LLARS - Script Setup, The selected script is missing or outside the supported script folders.
    return
}
if !LLARS_SelectorConfirmImportedLaunch(record)
    return
scriptDir := LLARS_PackageSourceFolder(record)
scriptFile := record.FileName
scriptName := record.Name
Gosub, SetupReviewClose
LaunchSelectedScript(scriptDir, scriptFile, scriptName)
return

SetupReviewClose:
SetupReviewGuiClose:
SetupReviewGuiEscape:
Gui, SetupReview:Destroy
LLARSSetupReviewHwnd := 0
LLARSSetupReviewConfig := ""
LLARSSetupReviewScriptName := ""
LLARSReviewRows := []
return

; Uses the existing shared configuration reader and section/type classifier.
; This is a read-only DISPLAY of saved fields, not a second settings editor.
; Blank, "ERROR", and other INI missing-value sentinels are never shown as coordinates.
LLARS_LauncherSetupReviewClean(value)
{
    value := Trim(value)
    if (value = "" || value = "ERROR" || value = "__LLARS_MISSING__")
        return "Not set"
    return value
}

LLARS_LauncherSetupReviewFieldName(key, kind)
{
    if (key = "xmin")
        return "X minimum"
    if (key = "xmax")
        return "X maximum"
    if (key = "ymin")
        return "Y minimum"
    if (key = "ymax")
        return "Y maximum"
    if (key = "x")
        return "X position"
    if (key = "y")
        return "Y position"
    if (key = "hotkey")
        return "Hotkey"
    if (key = "option")
        return "Optional"
    if (key = "min")
        return (kind = "Timer") ? "Minimum (ms)" : (kind = "Hotkey" ? "Minimum interval (ms)" : "Minimum")
    if (key = "max")
        return (kind = "Timer") ? "Maximum (ms)" : (kind = "Hotkey" ? "Maximum interval (ms)" : "Maximum")
    if (key = "minx")
        return "X offset minimum"
    if (key = "maxx")
        return "X offset maximum"
    if (key = "miny")
        return "Y offset minimum"
    if (key = "maxy")
        return "Y offset maximum"
    if (key = "red")
        return "Saved color"
    if (key = "depends")
        return "Depends on"
    if (key = "scroll")
        return "Scrolling"
    return key
}

; Retain True/False distinctly from On/Off, accepting legacy 1/0 and Yes/No.
; Unknown non-empty option strings stay visible exactly as saved.
LLARS_LauncherSetupReviewOption(value)
{
    value := LLARS_LauncherSetupReviewClean(value)
    if (value = "Not set")
        return ""
    lower := value
    StringLower, lower, lower
    if (lower = "true")
        return "True"
    if (lower = "false")
        return "False"
    if (lower = "on")
        return "On"
    if (lower = "off")
        return "Off"
    if (lower = "yes")
        return "Yes"
    if (lower = "no")
        return "No"
    if (lower = "1")
        return "Enabled"
    if (lower = "0")
        return "Disabled"
    return value
}

; A field array drives the polished, two-column native details table.
; Coordinate bounds are always ordered X min, X max, Y min, Y max; even
; an incomplete rectangle displays all FOUR saved/missing values.
LLARS_LauncherSetupReviewValue(configPath, section, kind, ByRef fields, ByRef selectionHint)
{
    fields := []
    selectionHint := ""
    rawSection := LLARS_ConfigReadSection(configPath, section, "")
    values := {}
    order := []
    Loop, Parse, rawSection, `n, `r
    {
        line := Trim(A_LoopField)
        pos := InStr(line, "=")
        if (pos < 2)
            continue
        key := Trim(SubStr(line, 1, pos - 1))
        value := Trim(SubStr(line, pos + 1))
        StringLower, key, key
        if (key = "" || key = "type")
            continue
        if !values.HasKey(key)
            order.Push(key)
        values[key] := value
    }
    if (kind = "Coordinate")
    {
        isBounds := (values.HasKey("xmin") || values.HasKey("xmax")
            || values.HasKey("ymin") || values.HasKey("ymax"))
        isPoint := (values.HasKey("x") || values.HasKey("y"))
        if (isBounds)
        {
            setCount := 0
            for _, key in ["xmin", "xmax", "ymin", "ymax"]
            {
                v := LLARS_LauncherSetupReviewClean(values.HasKey(key) ? values[key] : "")
                fields.Push({Label:LLARS_LauncherSetupReviewFieldName(key, kind), Value:v})
                if (v != "Not set")
                    setCount++
            }
            selectionHint := setCount . " of 4 coordinates saved"
            if (setCount = 0)
                preview := "Coordinates: Not set"
            else if (setCount < 4)
                preview := "Coordinates: " . setCount . "/4 set"
            else
                preview := "Coordinates: X " . LLARS_LauncherSetupReviewClean(values["xmin"]) . "-" . LLARS_LauncherSetupReviewClean(values["xmax"])
                    . ", Y " . LLARS_LauncherSetupReviewClean(values["ymin"]) . "-" . LLARS_LauncherSetupReviewClean(values["ymax"])
        }
        else if (isPoint)
        {
            setCount := 0
            for _, key in ["x", "y"]
            {
                v := LLARS_LauncherSetupReviewClean(values.HasKey(key) ? values[key] : "")
                fields.Push({Label:LLARS_LauncherSetupReviewFieldName(key, kind), Value:v})
                if (v != "Not set")
                    setCount++
            }
            selectionHint := setCount . " of 2 coordinates saved"
            if (setCount = 2)
                preview := "Coordinates: " . LLARS_LauncherSetupReviewClean(values["x"]) . ", " . LLARS_LauncherSetupReviewClean(values["y"])
            else if (setCount = 0)
                preview := "Coordinates: Not set"
            else
                preview := "Coordinates: 1/2 set"
        }
        else
        {
            selectionHint := "No coordinate values saved"
            preview := "Coordinates: Not set"
        }
    }
    ; Include extra settings (option, timers, dependencies, etc.) in file
    ; order, without duplicating coordinate fields already added above.
    for _, key in order
    {
        if (kind = "Coordinate" && (key = "x" || key = "y" || key = "xmin"
            || key = "xmax" || key = "ymin" || key = "ymax"))
            continue
        value := (key = "option") ? LLARS_LauncherSetupReviewOption(values[key])
            : LLARS_LauncherSetupReviewClean(values[key])
        fields.Push({Label:LLARS_LauncherSetupReviewFieldName(key, kind), Value:(value = "" ? "Not set" : value)})
    }
    if (fields.Length() = 0)
        fields.Push({Label:"Saved fields", Value:"None"})
    if (kind = "Coordinate")
        return preview
    if (kind = "Hotkey")
    {
        key := values.HasKey("hotkey") ? LLARS_LauncherSetupReviewClean(values["hotkey"]) : "Not set"
        selectionHint := "Saved hotkey and any associated settings"
        return "Hotkey: " . key
    }
    if (kind = "Timer")
    {
        lo := values.HasKey("min") ? LLARS_LauncherSetupReviewClean(values["min"]) : "Not set"
        hi := values.HasKey("max") ? LLARS_LauncherSetupReviewClean(values["max"]) : "Not set"
        selectionHint := "Saved timer interval"
        return "Range: " . lo . " - " . hi . " ms"
    }
    if (kind = "Color")
    {
        red := values.HasKey("red") ? LLARS_LauncherSetupReviewClean(values["red"]) : "Not set"
        selectionHint := "Saved color settings"
        return "Color: " . red
    }
    selectionHint := "Saved configuration fields"
    return "See saved fields below"
}

; The single-click and keyboard-selection paths call the same table renderer.
LLARS_LauncherSetupReviewSelectRow(row)
{
    global LLARSReviewRows
    if (!IsObject(LLARSReviewRows) || row < 1 || row > LLARSReviewRows.Length())
        return
    selected := LLARSReviewRows[row]
    heading := selected.Name . "  |  " . selected.Kind
    GuiControl, SetupReview:, LLARSReviewSelectionHeader, %heading%
    hint := selected.Hint
    GuiControl, SetupReview:, LLARSReviewSelectionHint, %hint%
    ; ListView built-ins use the CURRENT DEFAULT GUI, even when the GUI
    ; named in GuiControl was explicit. Never let this edit Launcher (GUI 1).
    Gui, SetupReview:Default
    Gui, SetupReview:ListView, LLARSReviewFields
    LV_Delete()
    for _, field in selected.Fields
        LV_Add("", field.Label, field.Value)
    Gui, SetupReview:ListView, LLARSReviewSections
    Gui, 1:Default
}

LLARS_LauncherSetupReviewCollect(record)
{
    result := {ConfigPath:"", ScriptPath:"", Sections:[], Status:"", ConfigExists:false, HasOptions:false}
    if !IsObject(record)
    {
        result.Status := "No script is selected."
        return result
    }
    ; Restrict review to the two registered LLARS script roots, even for
    ; imported records. Never resolve arbitrary paths supplied as metadata.
    if (record.RootDirectory != "Scripts" && record.RootDirectory != "Scripts - Menu Entry Swapper")
    {
        result.Status := "Unrecognized script folder."
        return result
    }
    if (InStr(record.RelativeDirectory, "..") || InStr(record.RelativeDirectory, ":")
        || InStr(record.FileName, "\") || InStr(record.FileName, "/") || InStr(record.FileName, ".."))
    {
        result.Status := "Unsafe script location."
        return result
    }
    folder := LLARS_PackageSourceFolder(record)
    result.ScriptPath := folder . "\" . record.FileName
    result.ConfigPath := folder . "\Config.ini"
    if !FileExist(result.ScriptPath)
    {
        result.Status := "The selected .ahk script is not present."
        return result
    }
    if !FileExist(result.ConfigPath)
    {
        result.Status := "No local Config.ini. Setup may be available inside the script."
        return result
    }
    result.ConfigExists := true
    if LLARS_ConfigScriptDisabled(result.ScriptPath)
    {
        result.Status := "This script opts out of LLARS configuration."
        return result
    }
    sectionText := LLARS_ConfigSectionList(result.ConfigPath)
    if (sectionText = "ERROR" || sectionText = "")
    {
        result.Status := "Config.ini exists but has no readable sections."
        return result
    }
    for _, name in StrSplit(sectionText, "`n")
    {
        name := Trim(name, "`r`n")
        if (name = "" || !LLARS_ConfigSectionUsedByScript(result.ConfigPath, result.ScriptPath, name))
            continue
        kind := LLARS_ConfigCapabilitySectionType(result.ConfigPath, name)
        if (kind = "hotkey")
            label := "Hotkey"
        else if (kind = "coordinate")
            label := "Coordinate"
        else if (kind = "color")
            label := "Color"
        else if (kind = "timer")
            label := "Timer"
        else
            label := "Other"
        ; The 'option' flag is only a saved switch; it is not a proof that
        ; the player configured the value or that a script is ready to run.
        option := LLARS_ConfigReadFile(result.ConfigPath, name, "option", "")
        optionText := LLARS_LauncherSetupReviewOption(option)
        if (optionText != "")
            result.HasOptions := true
        valueText := LLARS_LauncherSetupReviewValue(result.ConfigPath, name, label, fields, hint)
        result.Sections.Push({Name:name, Kind:label, Option:optionText, Value:valueText, Fields:fields, Hint:hint})
    }
    count := result.Sections.Length()
    result.Status := count . " configuration section" . (count = 1 ? "" : "s") . " for this script"
    return result
}

LLARS_LauncherSetupReviewShow(record)
{
    global LLARSSetupReviewHwnd, LLARSSetupReviewConfig, LLARSSetupReviewScriptName
    global LLARSReviewSetup
    global LLARSReviewSections, LLARSReviewOpen, LLARSReviewFields, LLARSReviewRows
    global LLARSReviewSelectionHeader, LLARSReviewSelectionHint
    review := LLARS_LauncherSetupReviewCollect(record)
    LLARSSetupReviewScriptName := IsObject(record) ? record.Name : ""
    LLARSSetupReviewConfig := review.ConfigExists ? review.ConfigPath : ""
    LLARSReviewRows := review.Sections
    Gui, SetupReview:Destroy
    Gui, SetupReview:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSSetupReviewHwnd, LLARS - Review Configuration
    Gui, SetupReview:Margin, 0, 0
    LLARS_VisualPrepare("SetupReview")
    Gui, SetupReview:Color, FFFFFF, FFFFFF
    LLARS_VisualModalHeader("SetupReview", 520, "REVIEW CONFIGURATION")
    Gui, SetupReview:Font, s15 Bold c152039, Segoe UI
    displayName := StrReplace(record.Name, "&", "&&")
    Gui, SetupReview:Add, Text, x20 y95 w480 h32 Center BackgroundTrans, %displayName%
    Gui, SetupReview:Font, s10 Norm c40546A, Segoe UI
    Gui, SetupReview:Add, Text, x20 y133 w480 h27 Center +Wrap BackgroundTrans, % review.Status
    kindCounts := {Hotkey:0, Coordinate:0, Color:0, Timer:0, Other:0}
    for _, item in review.Sections
        kindCounts[item.Kind] := kindCounts[item.Kind] + 1
    summary := ""
    for _, entry in [{Key:"Hotkey", Plural:"Hotkeys"}, {Key:"Coordinate", Plural:"Coordinates"}
        , {Key:"Color", Plural:"Colors"}, {Key:"Timer", Plural:"Timers"}, {Key:"Other", Plural:"Other"}]
    {
        count := kindCounts[entry.Key]
        if (count)
            summary .= (summary = "" ? "" : "   |   ") . count . " " . (count = 1 ? entry.Key : entry.Plural)
    }
    if (summary != "")
        Gui, SetupReview:Add, Text, x20 y163 w480 h20 Center BackgroundTrans, %summary%
    Gui, SetupReview:Font, s10 Bold c152039, Segoe UI
    Gui, SetupReview:Add, Text, x25 y186 w305 h22 BackgroundTrans, SAVED SETTINGS
    Gui, SetupReview:Font, s10 Norm c152039, Segoe UI
    headings := review.HasOptions ? "Section|Saved value|Optional" : "Section|Saved value"
    Gui, SetupReview:Add, ListView, x25 y211 w470 h135 -Multi Grid NoSortHdr AltSubmit gSetupReviewSelectSection vLLARSReviewSections, %headings%
    Gui, SetupReview:Default
    Gui, SetupReview:ListView, LLARSReviewSections
    for _, item in review.Sections
    {
        if (review.HasOptions)
            LV_Add("", item.Name, item.Value, item.Option)
        else
            LV_Add("", item.Name, item.Value)
    }
    LV_ModifyCol(1, review.HasOptions ? 148 : 171)
    LV_ModifyCol(2, review.HasOptions ? 218 : 276)
    if (review.HasOptions)
        LV_ModifyCol(3, 79)
    Gui, 1:Default
    Gui, SetupReview:Font, s10 Bold c152039, Segoe UI
    Gui, SetupReview:Add, Text, x25 y350 w470 h20 BackgroundTrans, SELECTED SETTING
    Gui, SetupReview:Font, s11 Bold c152039, Segoe UI
    Gui, SetupReview:Add, Text, x25 y373 w470 h23 vLLARSReviewSelectionHeader BackgroundTrans,
    Gui, SetupReview:Font, s9 Norm c40546A, Segoe UI
    Gui, SetupReview:Add, Text, x25 y397 w470 h19 vLLARSReviewSelectionHint BackgroundTrans,
    Gui, SetupReview:Font, s10 Norm c152039, Segoe UI
    Gui, SetupReview:Add, ListView, x25 y419 w470 h161 -Multi Grid NoSortHdr vLLARSReviewFields, Field|Saved value
    ; Rebind the dialog before applying ListView column widths. Without
    ; SetupReview:Default these commands unexpectedly target the Library.
    Gui, SetupReview:Default
    Gui, SetupReview:ListView, LLARSReviewFields
    LV_ModifyCol(1, 154)
    LV_ModifyCol(2, 268)
    Gui, SetupReview:ListView, LLARSReviewSections
    ; Populate after every selected-section control exists. A single click
    ; or keyboard selection uses the identical LLARS_LauncherSetupReviewSelectRow.
    if (review.Sections.Length())
    {
        LV_Modify(1, "Select Focus Vis")
        LLARS_LauncherSetupReviewSelectRow(1)
    }
    else
    {
        GuiControl, SetupReview:, LLARSReviewSelectionHeader, % review.Status
    }
    Gui, 1:Default
    Gui, SetupReview:Font, s10 Norm c40546A, Segoe UI
    Gui, SetupReview:Add, Text, x25 y585 w470 h29 +Wrap BackgroundTrans, Saved values only. Use the script's existing Setup window to change settings.
    Gui, SetupReview:Font, s10 Bold c152039, Segoe UI
    Gui, SetupReview:Add, Button, x25 y622 w150 h37 gSetupReviewOpenConfig vLLARSReviewOpen, Open Config.ini
    Gui, SetupReview:Add, Button, x185 y622 w190 h37 gSetupReviewLaunch vLLARSReviewSetup, Open Script / Setup
    Gui, SetupReview:Add, Button, x385 y622 w110 h37 gSetupReviewClose, Close
    if !review.ConfigExists
        GuiControl, SetupReview:Disable, LLARSReviewOpen
    if (review.ScriptPath = "" || !FileExist(review.ScriptPath))
        GuiControl, SetupReview:Disable, LLARSReviewSetup
    Gui, SetupReview:Show, w520 h674 Center, LLARS - Review Configuration
    LLARS_VisualFinish("SetupReview")
}

SelectorOpenFolder:
GuiControlGet, selectedScript, 1:, ScriptListBox
record := LLARS_SelectorGetRecord(selectedScript)
if !IsObject(record)
    return
folder := LLARS_PackageSourceFolder(record)
if FileExist(folder)
    Run, % "explorer.exe """ . folder . """"
return

SelectorEditManaged:
GuiControlGet, selectedScript, 1:, ScriptListBox
record := LLARS_SelectorGetRecord(selectedScript)
if !LLARS_ImportIsManaged(record)
{
    MsgBox, 0x40040, Script Launcher, Edit Import is available for managed imports. The Script Generator manages Creator project metadata.
    return
}
LLARS_EditImportedShow(selectedScript)
return

SelectorExportPackage:
GuiControlGet, selectedScript, 1:, ScriptListBox
record := LLARS_SelectorGetRecord(selectedScript)
if !LLARS_PackageShareable(record)
    return
LLARSPackageExportName := selectedScript
LLARSPackageReviewHash := ""
Gui, PackageExport:Destroy
Gui, PackageExport:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSPackageExportHwnd, Export Script Package
Gui, PackageExport:Color, FFFFFF, FFFFFF
Gui, PackageExport:Font, s13 Bold c15253E, Segoe UI
Gui, PackageExport:Add, Text, x22 y18 w515 h30, Prepare a Shareable Script
Gui, PackageExport:Font, s10 Norm c334761, Segoe UI
Gui, PackageExport:Add, Text, x22 y53 w530 h40 +Wrap, % "Review the information others will see after importing '" . selectedScript . "'. These edits apply to this ZIP, not your installed script."
Gui, PackageExport:Add, Text, x22 y106 w130 h22, Author
Gui, PackageExport:Add, Edit, x167 y102 w367 h26 vLLARSPackageAuthor, % record.Author
Gui, PackageExport:Add, Text, x22 y146 w130 h22, Category
Gui, PackageExport:Add, Edit, x167 y142 w367 h26 vLLARSPackageCategory, % record.Category
Gui, PackageExport:Add, Text, x22 y184 w133 h22, Setup difficulty
Gui, PackageExport:Add, DropDownList, x167 y180 w172 vLLARSPackageDifficulty, Easy|Intermediate|Hard
GuiControl, PackageExport:ChooseString, LLARSPackageDifficulty, % record.Difficulty
Gui, PackageExport:Add, Text, x22 y229 w512 h22, Script description
Gui, PackageExport:Add, Edit, x22 y252 w512 h118 Multi vLLARSPackageDescription, % record.Description
Gui, PackageExport:Font, s9 Norm c40546A, Segoe UI
Gui, PackageExport:Add, Text, x22 y382 w510 h31 +Wrap, Difficulty is the setup rating (Easy / Intermediate / Hard), not a community star review.
Gui, PackageExport:Add, Checkbox, x22 y415 w510 h23 vLLARSPackageIncludeSettings, Include my configured settings (not recommended)
Gui, PackageExport:Add, Text, x22 y445 w510 h55 +Wrap, The ZIP includes your script folder, instructions and assets. Review Files is required before Save Package. Known Config.ini fields are sanitized by default; inspect all files for private data.
Gui, PackageExport:Font, s10 Bold c20334E, Segoe UI
Gui, PackageExport:Add, Button, x22 y510 w125 h38 gPackageExportReview, Review Files
Gui, PackageExport:Add, Button, x165 y510 w170 h38 gPackageExportConfirm, Save Package...
Gui, PackageExport:Add, Button, x355 y510 w170 h38 gPackageExportCancel, Cancel
Gui, PackageExport:Show, w555 h565 Center, Export Script Package
return

PackageExportReview:
record := LLARS_SelectorGetRecord(LLARSPackageExportName)
if !IsObject(record)
    return
; Review the creator-entered fields and source/guide inventory before
; creating a shareable ZIP. This preview is read-only.
GuiControlGet, reviewAuthor, PackageExport:, LLARSPackageAuthor
reviewVersion := record.HasKey("Version") && record.Version != "" ? record.Version : "1.0.0"
GuiControlGet, reviewCategory, PackageExport:, LLARSPackageCategory
GuiControlGet, reviewDifficulty, PackageExport:, LLARSPackageDifficulty
GuiControlGet, reviewDescription, PackageExport:, LLARSPackageDescription
GuiControlGet, reviewSettings, PackageExport:, LLARSPackageIncludeSettings
reviewDraft := {}
for reviewKey, reviewValue in record
    reviewDraft[reviewKey] := reviewValue
if !LLARS_ImportMetadata(reviewDraft.Name, reviewDifficulty, reviewDescription, reviewCategory, reviewError)
{
    MsgBox, 0x40030, Invalid Package Details, %reviewError%
    return
}
if !LLARS_ImportCreatorFields(reviewAuthor, reviewVersion, reviewError)
{
    MsgBox, 0x40030, Invalid Package Details, %reviewError%
    return
}
reviewDraft.Author := Trim(reviewAuthor)
reviewDraft.Version := Trim(reviewVersion)
reviewDraft.Category := Trim(reviewCategory)
reviewDraft.Difficulty := reviewDifficulty
reviewDraft.Description := Trim(reviewDescription)
; The export engine returns the actual filtered/sanitized file manifest and
; a content+metadata fingerprint required during Save Package.
reviewFiles := LLARS_PackagePreviewFiles(reviewDraft, reviewSettings, reviewHash, reviewError)
if (reviewError != "")
{
    LLARSPackageReviewHash := ""
    MsgBox, 0x40030, Package Review Failed, %reviewError%
    return
}
LLARSPackageReviewHash := reviewHash
reviewFamily := record.ScriptFamily = "Menu Entry Swapper" ? "Menu Entry Swapper (MES)" : "Normal"
reviewGuide := LLARS_PackageGuidePath(record) != "" ? "Included if available" : "No guide found"
reviewSettingsText := reviewSettings ? "Yes - review Config.ini carefully" : "No - known private fields sanitized (recommended)"
reviewSummary := "PACKAGE DETAILS - CURRENT DRAFT`r`n"
reviewSummary .= "Name: " . record.Name . "`r`nAuthor: " . Trim(reviewAuthor) . "`r`n"
reviewSummary .= "Category: " . Trim(reviewCategory) . "`r`nSetup difficulty: " . reviewDifficulty . "`r`n"
reviewSummary .= "Type: " . reviewFamily . "`r`nGuide: " . reviewGuide . "`r`n"
reviewSummary .= "Include configured settings: " . reviewSettingsText . "`r`n"
reviewSummary .= "Description: " . Trim(reviewDescription) . "`r`n`r`n"
inventory := reviewSummary . "FILES AND PRIVACY REVIEW`r`n" . reviewFiles
Gui, PackageInventory:Destroy
Gui, PackageInventory:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSPackageInventoryHwnd, Review Script Package Files
Gui, PackageInventory:Color, FFFFFF, FFFFFF
Gui, PackageInventory:Font, s13 Bold c15253E, Segoe UI
Gui, PackageInventory:Add, Text, x18 y16 w604 h32, Package Details and File Review
Gui, PackageInventory:Font, s10 Norm c253952, Segoe UI
Gui, PackageInventory:Add, Text, x18 y50 w604 h49 +Wrap, Read-only preview of the metadata, script files, guide and settings choice. This never runs the script. Review the finished ZIP for private data before sharing.
Gui, PackageInventory:Add, Edit, x18 y109 w604 h383 ReadOnly +VScroll -WantReturn, %inventory%
Gui, PackageInventory:Font, s10 Bold c152039, Segoe UI
Gui, PackageInventory:Add, Button, x484 y503 w138 h36 gPackageInventoryClose, Close Review
Gui, PackageInventory:Show, w640 h558 Center, Review Package Files
return

PackageInventoryClose:
PackageInventoryGuiClose:
PackageInventoryGuiEscape:
Gui, PackageInventory:Destroy
LLARSPackageInventoryHwnd := 0
return

PackageExportConfirm:
GuiControlGet, includeSettings, PackageExport:, LLARSPackageIncludeSettings
GuiControlGet, author, PackageExport:, LLARSPackageAuthor
version := "1.0.0"
GuiControlGet, category, PackageExport:, LLARSPackageCategory
GuiControlGet, difficulty, PackageExport:, LLARSPackageDifficulty
GuiControlGet, description, PackageExport:, LLARSPackageDescription
record := LLARS_SelectorGetRecord(LLARSPackageExportName)
if !IsObject(record)
    return
; Never mutate the shared registry record while preparing a portable package.
draft := {}
for field, value in record
    draft[field] := value
if !LLARS_ImportMetadata(draft.Name, difficulty, description, category, exportError)
{
    MsgBox, 0x40030, Invalid Package Details, %exportError%
    return
}
if !LLARS_ImportCreatorFields(author, version, exportError)
{
    MsgBox, 0x40030, Invalid Package Details, %exportError%
    return
}
draft.Author := Trim(author)
draft.Version := record.HasKey("Version") && record.Version != "" ? record.Version : "1.0.0"
draft.Category := Trim(category)
draft.Difficulty := difficulty
draft.Description := Trim(description)
if (LLARSPackageReviewHash = "")
{
    MsgBox, 0x40030, Review Required, Click Review Files and inspect the exact package contents before saving.
    return
}
suggested := RegExReplace(record.Name, "[\/:*?""<>|]", "-") . ".llars-script.zip"
Gui, PackageExport:Default
Gui, +OwnDialogs
FileSelectFile, exportPath, S16, % A_Desktop . "\" . suggested, Save LLARS Script Package, LLARS Script Packages (*.zip)
if (exportPath = "")
    return
if !RegExMatch(exportPath, "i)\.zip$")
    exportPath .= ".zip"
if FileExist(exportPath)
{
    MsgBox, 0x40030, Package Exists, Choose a new filename. Existing package files are never overwritten.
    return
}
if !LLARS_PackageExport(draft, exportPath, includeSettings, LLARSPackageReviewHash, exportError)
{
    MsgBox, 0x40030, Package Export Failed, %exportError%
    return
}
Gui, PackageExport:Destroy
LLARSPackageExportHwnd := 0
LLARSPackageReviewHash := ""
MsgBox, 0x40040, Script Package Exported, % "Portable script package created:`n`n" . exportPath . "`n`nReview the ZIP before distributing it."
return

PackageExportCancel:
PackageExportGuiClose:
PackageExportGuiEscape:
if (LLARSPackageInventoryHwnd)
    Gui, PackageInventory:Destroy
LLARSPackageInventoryHwnd := 0
Gui, PackageExport:Destroy
LLARSPackageExportHwnd := 0
LLARSPackageReviewHash := ""
return

ShareLibrarySelectAll:
Gui, ShareLibrary:ListView, LLARSShareList
LV_Modify(0, "Check")
return

ShareLibrarySelectNone:
Gui, ShareLibrary:ListView, LLARSShareList
LV_Modify(0, "-Check")
return

ShareLibraryReview:
records := LLARS_ShareLibrarySelected()
if (!records.Length())
{
    MsgBox, 0x40030, Share Scripts, Select at least one personal script to share.
    return
}
GuiControlGet, shareSettings, ShareLibrary:, LLARSShareIncludeSettings
LLARSShareReviewRecords := []
LLARSShareReviewSettings := shareSettings
reviewText := "SHAREABLE SCRIPT LIBRARY - FILE REVIEW`r`n`r`n"
for index, scriptRecord in records
{
    copy := LLARS_ShareRecordForExport(scriptRecord)
    individual := LLARS_PackagePreviewFiles(copy, shareSettings, digest, shareError)
    if (shareError != "")
    {
        LLARSShareReviewRecords := []
        MsgBox, 0x40030, Share Scripts, % "Could not review '" . scriptRecord.Name . "':`n" . shareError
        return
    }
    LLARSShareReviewRecords.Push({Name:scriptRecord.Name, Digest:digest})
    reviewText .= "===== " . index . ". " . scriptRecord.Name . " =====`r`n" . individual . "`r`n`r`n"
}
reviewText .= "Script count: " . records.Length() . "`r`n"
reviewText .= "Each selected script is stored as a standalone, hash-verified LLARS package. No official bundled scripts are included.`r`n"
reviewText .= "Always review sources, assets and files for personal data before giving this ZIP to anyone."
Gui, ShareReview:Destroy
Gui, ShareReview:New, +OwnerShareLibrary +OwnDialogs +ToolWindow, Review Files to Share
Gui, ShareReview:Color, FFFFFF
Gui, ShareReview:Font, s12 Bold c15253E, Segoe UI
Gui, ShareReview:Add, Text, x18 y15 w700 h32, Review Selected Scripts and Files
Gui, ShareReview:Font, s10 Norm c253952, Segoe UI
Gui, ShareReview:Add, Edit, x18 y54 w700 h476 ReadOnly +VScroll -WantReturn, %reviewText%
Gui, ShareReview:Add, Button, x568 y541 w150 h36 gShareReviewClose, Close Review
Gui, ShareReview:Show, w736 h595 Center
return

ShareReviewClose:
ShareReviewGuiClose:
ShareReviewGuiEscape:
Gui, ShareReview:Destroy
return

ShareLibraryExport:
records := LLARS_ShareLibrarySelected()
if (!records.Length())
{
    MsgBox, 0x40030, Share Scripts, Select at least one script.
    return
}
GuiControlGet, shareSettings, ShareLibrary:, LLARSShareIncludeSettings
if !LLARS_ShareReviewMatches(records, shareSettings)
{
    MsgBox, 0x40030, Review Required, Select Review Files and inspect your current selection before exporting.
    return
}
filename := records.Length() = 1 ? LLARS_PackageSafeFolder(records[1].Name) . ".llars-script.zip" : "My-LLARS-Scripts.llars-library.zip"
Gui, ShareLibrary:Default
Gui, +OwnDialogs
FileSelectFile, target, S16, % A_Desktop . "\" . filename, Save Shareable LLARS Scripts, LLARS ZIP (*.zip)
if (target = "")
    return
if !RegExMatch(target, "i)\.zip$")
    target .= ".zip"
if FileExist(target)
{
    MsgBox, 0x40030, Package Exists, Choose a new file name. LLARS does not overwrite existing ZIP files.
    return
}
if !LLARS_ShareLibraryExportRecords(records, shareSettings, LLARSShareReviewRecords, target, shareError)
{
    MsgBox, 0x40030, Share Scripts, % "Export failed: " . shareError
    return
}
LLARSShareReviewRecords := []
Gui, ShareReview:Destroy
Gui, ShareLibrary:Destroy
MsgBox, 0x40040, Share Scripts, % records.Length() . " script(s) exported:`n`n" . target . "`n`nCheck the ZIP for private information before sharing."
return

ShareLibraryCancel:
ShareLibraryGuiClose:
ShareLibraryGuiEscape:
Gui, ShareReview:Destroy
Gui, ShareLibrary:Destroy
LLARSShareReviewRecords := []
return

SelectorImportPackage:
Gui, 1:Default
Gui, +OwnDialogs
FileSelectFile, archivePath, 3,, Choose LLARS Script Package, LLARS Script Packages (*.zip)
if (archivePath = "")
    return
libraryResult := LLARS_PackageTemp("library_probe") . ".ini"
if LLARS_LibraryBundleRun("Inspect", archivePath, "", "", libraryResult, probeError)
{
    FileDelete, %libraryResult%
    if !LLARS_PackageImportLibrary(A_ScriptDir, archivePath, importedNames, importError)
    {
        if (importError != "")
            MsgBox, 0x40030, Library Import, %importError%
        return
    }
    if !LLARS_SelectorRefreshRegistry("", true)
    {
        MsgBox, 0x40030, Library Import, Scripts were copied but the Launcher could not refresh. Restart LLARS to reload the catalog.
        return
    }
    LLARS_SelectorShowImportedInMyScripts()
    return
}
FileDelete, %libraryResult%
if (probeError != "NOT_LIBRARY")
{
    MsgBox, 0x40030, Import Shared ZIP, %probeError%
    return
}
if !LLARS_PackageImport(A_ScriptDir, archivePath, importedName, importError)
{
    if (importError != "")
        MsgBox, 0x40030, Package Import, %importError%
    return
}
if !LLARS_SelectorRefreshRegistry("", true)
{
    MsgBox, 0x40030, Package Import, Package installed but the Launcher could not refresh. Restart LLARS to see the new entry.
    return
}
LLARS_SelectorShowImportedInMyScripts(importedName)
return


; Measure Segoe UI 10pt with native Windows word-wrap metrics. All values
; returned to the GUI use AHK logical units so 100/125/150% DPI stays aligned.
; The old fixed frame was oversized for short descriptions and tempting to
; shrink the text; this keeps the text size and fits the frame instead.
LLARS_SelectorDescriptionHeight(description, logicalWidth, pointSize := 10, fontWeight := 400)
{
    dpi := A_ScreenDPI ? A_ScreenDPI : 96
    fontHeight := -Round(pointSize * dpi / 72)
    hFont := DllCall("gdi32\CreateFontW", "Int", fontHeight, "Int", 0
        , "Int", 0, "Int", 0, "Int", fontWeight, "UInt", 0, "UInt", 0
        , "UInt", 0, "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 5
        , "UInt", 0, "WStr", "Segoe UI", "Ptr")
    hdc := DllCall("user32\GetDC", "Ptr", 0, "Ptr")
    if (!hFont || !hdc)
    {
        if (hdc)
            DllCall("user32\ReleaseDC", "Ptr", 0, "Ptr", hdc)
        if (hFont)
            DllCall("gdi32\DeleteObject", "Ptr", hFont)
        return 76
    }
    oldFont := DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", hFont, "Ptr")
    VarSetCapacity(rect, 16, 0)
    NumPut(Round(logicalWidth * dpi / 96), rect, 8, "Int")
    ; DT_WORDBREAK | DT_CALCRECT. Explicit CR/LF remain respected.
    pixelHeight := DllCall("user32\DrawTextW", "Ptr", hdc, "WStr", description
        , "Int", -1, "Ptr", &rect, "UInt", 0x410, "Int")
    DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", oldFont, "Ptr")
    DllCall("user32\ReleaseDC", "Ptr", 0, "Ptr", hdc)
    DllCall("gdi32\DeleteObject", "Ptr", hFont)
    return Max(26, Ceil(pixelHeight * 96 / dpi) + 9)
}


; =================================================================
; |     SCRIPT LAUNCH MAPPING     -     SCRIPT LAUNCH MAPPING     |
; =================================================================

; Selection, information, and launch all resolve from the same registry record.
; One source-aware launch consent rule for both Launcher and Review Configuration.
; Bundled LLARS and exact official-code matches are treated as Official.
; New Creator projects are local work; LocalImport and Package originate from
; untrusted external sources and require explicit consent, regardless of author.
LLARS_SelectorConfirmImportedLaunch(record)
{
    if !IsObject(record)
        return false
    if (record.HasKey("Official") && record.Official)
        return true
    origin := record.HasKey("Origin") ? record.Origin : ""
    if (origin != "LocalImport" && origin != "Package")
        return true
    MsgBox, 0x40024, LLARS - Imported Script, % "'" . record.Name . "' is an imported third-party script.`n`nAutoHotkey scripts can run commands on your computer. Only open imports you trust.`n`nOpen Script / Setup?"
    IfMsgBox, Yes
        return true
    return false
}

Select:
; Capture and clear the exact activated name before any modal guard can
; return. Double-click launches must not depend on the hidden legacy ListBox
; still holding the clicked item when a delayed GUI event reaches this label.
stagedScript := LLARS_HubLaunchRequestedName
LLARS_HubLaunchRequestedName := ""
; Do not launch while the read-only setup review dialog is open.
if (LLARSSetupReviewHwnd && DllCall("user32\IsWindow", "Ptr", LLARSSetupReviewHwnd))
    return
; Modal file pickers and confirmation boxes may own the focus. Never
; let the global Enter/Ctrl+F hotkeys launch a script while either dialog exists.
if ((LLARSSelectorAddHwnd && DllCall("user32\IsWindow", "Ptr", LLARSSelectorAddHwnd))
    || (LLARSHeaderPrefsHwnd && DllCall("user32\IsWindow", "Ptr", LLARSHeaderPrefsHwnd))
    || (LLARSCustomHwnd && DllCall("user32\IsWindow", "Ptr", LLARSCustomHwnd))
    || (LLARSPackageExportHwnd && DllCall("user32\IsWindow", "Ptr", LLARSPackageExportHwnd))
    || WinExist("Instructions - ahk_class AutoHotkeyGUI"))
    return
if (stagedScript != "")
    selectedScript := stagedScript
else
    GuiControlGet, selectedScript, 1:, ScriptListBox

if (selectedScript = "")
	return

record := LLARS_SelectorGetRecord(selectedScript)
if !IsObject(record)
{
	MsgBox, 262192, Script Missing, No registry entry is configured for:`n%selectedScript%
	return
}

if !LLARS_SelectorConfirmImportedLaunch(record)
    return
scriptDir := A_ScriptDir . "\" . record.RootDirectory . "\" . record.RelativeDirectory
scriptFile := record.FileName

if !LaunchSelectedScript(scriptDir, scriptFile, selectedScript)
	return
Goto, exit
return

; Validates the selected script before launch.
ValidateSelectedScript(ScriptDirectory, ScriptFile, ByRef FullDiskPath, ByRef DisplayPath)
{
	ScriptDirectory := RTrim(ScriptDirectory, "\")
	FullDiskPath := ScriptDirectory . "\" . ScriptFile

	RootPrefix := RTrim(A_ScriptDir, "\") . "\"
	StringLower, LowerFullDiskPath, FullDiskPath
	StringLower, LowerRootPrefix, RootPrefix

	if (SubStr(LowerFullDiskPath, 1, StrLen(LowerRootPrefix)) = LowerRootPrefix)
		DisplayPath := SubStr(FullDiskPath, StrLen(RootPrefix) + 1)
	else
		DisplayPath := FullDiskPath

	if !FileExist(FullDiskPath)
	{
		Gui, Hide
		MsgBox, 262192, Script Missing
			, The selected script could not be found.`n`nExpected Location:`nLLARS\%DisplayPath%
		return false
	}

	return true
}

; Launches a validated script using its own directory as the working directory.
LaunchSelectedScript(ScriptDirectory, ScriptFile, ScriptDisplayName := "")
{
	if (ScriptDirectory = "" || ScriptFile = "")
		return false

	if !ValidateSelectedScript(ScriptDirectory, ScriptFile, FullDiskPath, DisplayPath)
	{
		Reload
		return false
	}

	LLARS_SelectorRememberRecent(ScriptDisplayName)

	; Keep one header theme across selector and selected script.
	sessionHeaderTheme := LLARS_VisualHeaderVariantName()
	EnvSet, LLARS_HEADER_THEME, %sessionHeaderTheme%

	Gui, TopGUI:Destroy
	Gui, BottomGUI:Destroy
	Gui, Info:Cancel
	Gui, Info:Destroy
	Gui, Border:Destroy
	Gui, Destroy

	Run, %FullDiskPath%, %ScriptDirectory%

	exitapp
	return true
}

Clear:
Gosub, SelectorClearFilters
return

Exit:
GuiClose:
if (LLARSHeaderPrefsHwnd && DllCall("user32\IsWindow", "Ptr", LLARSHeaderPrefsHwnd))
{
    if WinActive("ahk_id " . LLARSHeaderPrefsHwnd)
        Gui, HeaderPrefs:Destroy
    return
}
if (LLARSCustomHwnd && DllCall("user32\IsWindow", "Ptr", LLARSCustomHwnd))
{
    if WinActive("ahk_id " . LLARSCustomHwnd)
    {
        LLARS_GitHubCleanup()
        Gui, CustomScripts:Destroy
    }
    return
}
ExitApp

GitLink:
run, https://github.com/Gubna-Tech/RuneScape
Exitapp

DiscordError:
Run, https://discord.gg/Wmmf65myPG
Exitapp

CloseError:	
ExitApp

#Include %A_ScriptDir%\Core\LLARS_ToolHub.ahk
