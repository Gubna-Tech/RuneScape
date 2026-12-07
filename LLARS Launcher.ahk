#Requires AutoHotkey v1.1.37.02
#NoEnv
#SingleInstance Force

; LLARS ships the pinned AutoHotInterception runtime. The soft include keeps
; first launch working before AHI setup is complete and preserves fallback input.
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

LLARS_VisualEnsureIcon(A_ScriptDir)

; Loads the local release version used by update checks and GUI titles.
LLARS_GetVersion(A_ScriptDir)
if !LLARS_CheckConfigCompatibility(A_ScriptDir)
	ExitApp

; Close an older LLARS/script-selector window before any update prompt or Save As dialog.
CloseOtherLLARS()

; Keep the update indicator visible as a startup indicator through subsequent work.
; Selected scripts inherit the completed-check marker and do not check twice.
LLARS_StartupContinuation := true
LLARS_CheckForUpdates()
LLARS_StartupStage("Checking input setup...", "Checking keyboard and mouse input readiness.")

; Applies AHI input-backend setup/readiness checks before the selector opens.
; AHI is recommended; Standard AutoHotkey remains available as a fallback.
LLARS_AHI_StartupGate(A_ScriptDir, true)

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


; v2.4.0 native AHK launcher. No PS1, XAML, WPF or fallback selector.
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

HubBackResults:
; Return to the last filtered result list, not an unexpected all-scripts view.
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
return

HubShareScripts:
LLARS_ShareLibraryShow()
return

HubGoDetails:
LLARS_HubShowDetails()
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
; Double-click takes the selected Recent shortcut into the usual Library.
if (A_GuiEvent = "DoubleClick")
    LLARS_HubHomeViewInLibrary("Recent")
return

HubOpenFavorite:
if (A_GuiEvent = "DoubleClick")
    LLARS_HubHomeViewInLibrary("Favorite")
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
    LLARS_HubSortClick(A_EventInfo)
    return
}
Gui, 1:ListView, HubLibraryLV
selectedRow := LV_GetNext(0)
if (selectedRow > 0)
{
    LV_GetText(selectedName, selectedRow, 1)
    LLARS_HubSelect(selectedName)
    if (A_GuiEvent = "DoubleClick")
        LLARS_HubPreviewTabSwitch(2)
}
return

HubDetailsOverview:
LLARS_HubTab(1)
return

HubDetailsSetup:
LLARS_HubTab(2)
return

HubDetailsManage:
LLARS_HubTab(3)
return

HubBrowseSelected:
LLARS_HubShowDetails()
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
LLARS_HubDetailsUpdate()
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
    LLARS_HubTab(index)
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
Gui, LauncherAdd:Add, Text, x28 y298 w509 h52 +Wrap BackgroundTrans, Use this for an unpackaged .ahk, not a shared LLARS ZIP. Add its name, author, difficulty and description; then create or edit its Instructions.txt in your library.
Gui, LauncherAdd:Add, Button, x29 y357 w245 h34 gLauncherAddAHK hwndLLARSSelectorAddAHKHwnd, Add External .ahk...
Gui, LauncherAdd:Font, s10 Bold c152039, Segoe UI
Gui, LauncherAdd:Add, Text, x354 y355 w187 h38 +Border Disabled BackgroundF4F7FA
Gui, LauncherAdd:Add, Button, x356 y357 w183 h34 +0x800000 gLauncherAddGuiClose hwndLLARSSelectorAddCancelHwnd, Cancel
Gui, LauncherAdd:Show, w570 h410 Center, Add a Script to LLARS
LLARS_VisualFinish("LauncherAdd")
return

LauncherAddPackage:
Gosub, LauncherAddGuiClose
Gosub, SelectorImportPackage
return

LauncherAddAHK:
Gosub, LauncherAddGuiClose
Gosub, SelectorCustomScripts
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

LLARS_SelectorFinalizeButtonPaint()
{
    global LLARSSelectorHwnd
    if (!LLARSSelectorHwnd || !DllCall("user32\IsWindowVisible", "Ptr", LLARSSelectorHwnd))
        return
    LLARS_SelectorRegisterButtons()
    LLARS_VisualPaintReady(LLARSSelectorHwnd)
}

; Every launcher action, including section navigation, is a native Button.
; The LLARS owner-draw system paints them consistently and preserves input.
LLARS_SelectorRegisterButtons()
{
    global LLARSSelectorSelectButtonHwnd, LLARSSelectorFavoriteButtonHwnd
    global LLARSSelectorAddButtonHwnd, LLARSSelectorCreateButtonHwnd
    global LLARSSelectorGuideButtonHwnd, LLARSSelectorExportButtonHwnd
    global LLARSSelectorFolderButtonHwnd, LLARSSelectorEditButtonHwnd, LLARSSelectorConfigButtonHwnd
    global LLARSSelectorNavOverviewHwnd, LLARSSelectorNavSetupHwnd, LLARSSelectorNavManageHwnd
    global LLARSSelectorClearButtonHwnd, LLARSSelectorOverviewNextHwnd
    LLARS_VisualRegisterButton(LLARSSelectorNavOverviewHwnd, "Overview")
    LLARS_VisualRegisterButton(LLARSSelectorNavSetupHwnd, "Setup Guide")
    LLARS_VisualRegisterButton(LLARSSelectorNavManageHwnd, "Manage")
    LLARS_VisualRegisterButton(LLARSSelectorClearButtonHwnd, "Clear Filters")
    LLARS_VisualRegisterButton(LLARSSelectorOverviewNextHwnd, "View Setup Guide")
    LLARS_VisualRegisterButton(LLARSSelectorSelectButtonHwnd, "Open Script / Setup")
    LLARS_VisualRegisterButton(LLARSSelectorFavoriteButtonHwnd, "Add Favorite")
    LLARS_VisualRegisterButton(LLARSSelectorCreateButtonHwnd, "Create Script")
    LLARS_VisualRegisterButton(LLARSSelectorAddButtonHwnd, "Add Script...")
    LLARS_VisualRegisterButton(LLARSSelectorGuideButtonHwnd, "Read Full Guide")
    LLARS_VisualRegisterButton(LLARSSelectorConfigButtonHwnd, "View Config.ini")
    LLARS_VisualRegisterButton(LLARSSelectorExportButtonHwnd, "Export ZIP")
    LLARS_VisualRegisterButton(LLARSSelectorFolderButtonHwnd, "Open Folder")
    LLARS_VisualRegisterButton(LLARSSelectorEditButtonHwnd, "Edit Import")
}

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

; The Selector highlights only the setup choices a player must configure.
; Timer availability remains derived from Config.ini and visible in Setup.
LLARS_SelectorVisibleSetupText(capabilities)
{
    if !IsObject(capabilities)
        return "None"

    summary := ""
    if (capabilities.Hotkeys)
        summary .= "Hotkeys"
    if (capabilities.Coordinates)
        summary .= (summary = "" ? "" : " + ") . "Coordinates"
    if (capabilities.Colors)
        summary .= (summary = "" ? "" : " + ") . "Colors"
    return (summary = "") ? "None" : summary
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
        LLARS_HubShowDetails()
    }
    return true
}

; Header Appearance remains an optional Selector modal. No preview, Cancel or
; settings navigation changes the active session theme or launch cursor.
; Script imports are opt-in and never run code while importing. The folder
; chooser copies the selected script's entire directory, preserving local INI
; files, relative includes and assets; registration and copying are separate.
LLARS_CustomScriptsShow()
{
    global LLARSCustomHwnd, LLARSCustomSelected, LLARSCustomSource, LLARSCustomLastImported, LLARSCustomPath, LLARSCustomName, LLARSCustomCategory
    global LLARSCustomDifficulty, LLARSCustomDescription, LLARSCustomManagedChoice, LLARSCustomViewButton, LLARS_SelectorRegistry
    global LLARSCustomAuthor, LLARSCustomInstructionsButton
    ; Do not inherit the selected main-Selector entry. Import Scripts always
    ; opens with the same clean default state, regardless of previous imports.
    LLARSCustomSource := ""
    ; Each opening begins with an unselected form, even if Selector highlights
    ; a previously imported script or there is only one managed import.
    LLARSCustomSelected := ""
    LLARSCustomLastImported := ""
    managedChoices := LLARS_CustomScriptsManagedChoices()
    Gui, Info:Destroy
    Gui, CustomScripts:Destroy
    Gui, CustomScripts:New, +Owner1 +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSCustomHwnd, Import Scripts
    Gui, CustomScripts:Margin, 0, 0
    LLARS_VisualPrepare("CustomScripts")
    LLARS_VisualModalHeader("CustomScripts", 480, "ADD EXTERNAL .AHK SCRIPT")
    LLARS_VisualCard("CustomScripts", 10, 82, 460, 392)
    Gui, CustomScripts:Font, s9 Norm c24324A, Segoe UI
    Gui, CustomScripts:Add, Text, x22 y91 w434 h45 +Wrap BackgroundTrans, For an unpackaged .ahk (not a shared LLARS ZIP). Supply script details below. After import, use Edit Instructions to write its setup guide. Nothing runs during import.
    Gui, CustomScripts:Add, Text, x22 y133 w434 h34 vLLARSCustomPath +Wrap BackgroundTrans, No source selected
    Gui, CustomScripts:Add, Button, x22 y170 w132 h30 gCustomBrowse, Choose .ahk File
    Gui, CustomScripts:Add, Text, x22 y210 w105 h18 BackgroundTrans, Display name
    Gui, CustomScripts:Add, Edit, x132 y207 w320 h24 vLLARSCustomName
    Gui, CustomScripts:Add, Text, x22 y241 w100 h18 BackgroundTrans, Category
    Gui, CustomScripts:Add, Edit, x132 y238 w148 h24 vLLARSCustomCategory, Custom
    Gui, CustomScripts:Add, Text, x286 y241 w64 h18 BackgroundTrans, Difficulty
    Gui, CustomScripts:Add, DropDownList, x348 y238 w106 vLLARSCustomDifficulty Choose2, Easy|Intermediate|Hard
    Gui, CustomScripts:Add, Text, x22 y272 w105 h18 BackgroundTrans, Author
    Gui, CustomScripts:Add, Edit, x132 y269 w320 h24 vLLARSCustomAuthor, Unknown creator
    Gui, CustomScripts:Add, Text, x22 y302 w105 h18 BackgroundTrans, Description
    ; Creator-supplied details follow the script into a portable ZIP.
    Gui, CustomScripts:Add, Edit, x132 y299 w320 h72 +Multi vLLARSCustomDescription
    Gui, CustomScripts:Font, s9 Norm c40546A, Segoe UI
    Gui, CustomScripts:Add, Text, x22 y397 w108 h18 BackgroundTrans, Manage existing
    Gui, CustomScripts:Add, DropDownList, x132 y391 w320 vLLARSCustomManagedChoice gCustomSelectManaged Choose1, %managedChoices%
    Gui, CustomScripts:Font, s9 Norm c24324A, Segoe UI
    Gui, CustomScripts:Add, Button, x22 y431 w104 h32 gCustomImport, Import .ahk
    Gui, CustomScripts:Add, Button, x136 y431 w100 h32 gCustomEdit, Edit Details
    Gui, CustomScripts:Add, Button, x246 y431 w101 h32 gCustomRemove, Unregister
    Gui, CustomScripts:Add, Button, x357 y431 w99 h32 vLLARSCustomViewButton gCustomView, View Folder
    Gui, CustomScripts:Add, Button, x22 y490 w165 h31 vLLARSCustomInstructionsButton gCustomInstructions, Edit Instructions...
    Gui, CustomScripts:Add, Button, x344 y490 w112 h31 gCustomClose, Close
    LLARS_VisualStyleControls(LLARSCustomHwnd)
    Gui, CustomScripts:Show, w480 h536 Center, Import Scripts
    LLARS_VisualFinish("CustomScripts")
    LLARS_CustomScriptsResetForm()
    LLARS_VisualPaintReady(LLARSCustomHwnd)
}

; Build the current choices from the single authoritative Creator/import registry.
; Names are already validated against the DropDownList separator by that owner.
LLARS_CustomScriptsManagedChoices()
{
    global LLARS_SelectorRegistry
    choices := "Select existing import"
    for _, item in LLARS_SelectorRegistry.Entries
        if LLARS_ImportIsManaged(item)
            choices .= "|" . item.Name
    return choices
}

; Rebuild the picker after a successful import. This is deliberately separate
; from form reset so a newly added entry is immediately available for editing.
LLARS_CustomScriptsRefreshManagedPicker()
{
    choices := LLARS_CustomScriptsManagedChoices()
    GuiControl, CustomScripts:, LLARSCustomManagedChoice, % "|" . choices
    GuiControl, CustomScripts:Choose, LLARSCustomManagedChoice, 1
}

; Opening the dialog, choosing the default picker item, or completing Import
; Copy must all produce the same neutral state; do not preselect last import.
LLARS_CustomScriptsResetForm()
{
    global LLARSCustomSelected, LLARSCustomSource
    LLARSCustomSelected := ""
    LLARSCustomSource := ""
    GuiControl, CustomScripts:, LLARSCustomPath, No source selected
    GuiControl, CustomScripts:, LLARSCustomName,
    GuiControl, CustomScripts:, LLARSCustomCategory, Custom
    GuiControl, CustomScripts:ChooseString, LLARSCustomDifficulty, Intermediate
    GuiControl, CustomScripts:, LLARSCustomDescription,
    GuiControl, CustomScripts:, LLARSCustomAuthor, Unknown creator
    GuiControl, CustomScripts:Choose, LLARSCustomManagedChoice, 1
}

; Load a managed entry explicitly, independently of the main list box's
; selection or the current default GUI (which may be a modal dialog).
LLARS_CustomScriptsLoadManaged(name)
{
    global LLARSCustomSelected, LLARSCustomSource
    record := LLARS_SelectorGetRecord(name)
    if !LLARS_ImportIsManaged(record)
    {
        LLARSCustomSelected := ""
        return false
    }
    LLARSCustomSelected := record.Name
    LLARSCustomSource := ""
    GuiControl, CustomScripts:, LLARSCustomPath, % "Managed script: " . record.RelativeDirectory
    GuiControl, CustomScripts:, LLARSCustomName, % record.Name
    GuiControl, CustomScripts:, LLARSCustomCategory, % record.Category
    GuiControl, CustomScripts:, LLARSCustomDescription, % record.Description
    GuiControl, CustomScripts:, LLARSCustomAuthor, % record.Author
    GuiControl, CustomScripts:ChooseString, LLARSCustomDifficulty, % record.Difficulty
    return true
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

SelectorCustomScripts:
LLARS_CustomScriptsShow()
return

CustomSelectManaged:
GuiControlGet, managedChoice, CustomScripts:, LLARSCustomManagedChoice
if (managedChoice = "Select existing import")
{
    LLARS_CustomScriptsResetForm()
    return
}
LLARS_CustomScriptsLoadManaged(managedChoice)
return

CustomBrowse:
Gui, CustomScripts:Default
Gui, +OwnDialogs
FileSelectFile, selectedSource, 3,, Choose an LLARS-compatible script, AutoHotkey Script (*.ahk)
if (selectedSource != "")
{
    if (LLARSCustomSelected != "")
        LLARS_CustomScriptsResetForm()
    LLARSCustomSource := selectedSource
    SplitPath, selectedSource, sourceName, sourceFolder,, sourceBase
    GuiControl, CustomScripts:, LLARSCustomPath, %selectedSource%
    ; Preserve a manually typed display name/description when browsing.
    GuiControlGet, existingName, CustomScripts:, LLARSCustomName
    if (Trim(existingName) = "")
        GuiControl, CustomScripts:, LLARSCustomName, % "Custom - " . sourceBase
}
return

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
if !LLARS_CustomScriptsConfirm("Import Custom Script", "Copy this script into managed imports?`n" . LLARSCustomSource . "`n`nA root-level .ahk is copied alone; other imports copy the containing folder. Review source before running it.`n`nContinue?")
    return
if !LLARS_ImportScript(A_ScriptDir, LLARSCustomSource, importName, importDifficulty, importDescription, importCategory, importError, importAuthor, importVersion)
{
    LLARS_CustomScriptsAlert(48, "Custom Script Import", importError)
    return
}
if !LLARS_SelectorRefreshRegistry(importName, true)
{
    LLARS_CustomScriptsAlert(48, "Custom Script Import", "The copied script was registered but the Selector could not refresh. Restart LLARS to reload the catalog.")
    return
}
; Keep the Import Scripts dialog open and reset it, so each new import begins
; with the same empty form and the default managed-selection placeholder.
LLARS_CustomScriptsRefreshManagedPicker()
LLARSCustomLastImported := importName
importedRecord := LLARS_SelectorGetRecord(importName)
createdGuide := LLARS_CustomInstructionsEnsure(importedRecord, guideError)
LLARS_CustomScriptsResetForm()
; A neutral import form can still open the last successful import's folder.
; Keep the native button caption and visibility after the picker is rebuilt.
GuiControl, CustomScripts:, LLARSCustomViewButton, View Folder
GuiControl, CustomScripts:Show, LLARSCustomViewButton
LLARS_VisualPaintReady(LLARSCustomHwnd)
if (!createdGuide)
    LLARS_CustomScriptsAlert(48, "Imported - Instructions Needed", "Imported without running code, but Instructions.txt could not be prepared: " . guideError . "`nChoose the new script under Manage existing, then try Edit Instructions.")
else
    LLARS_CustomScriptsAlert(64, "Custom Script Imported", "Added to My Scripts without running code. Its Instructions.txt is ready to edit. Click Edit Instructions to document required settings, steps and safety notes before sharing.")
return

CustomInstructions:
; Editing instructions is distinct from editing catalog metadata or running code.
GuiControlGet, managedChoice, CustomScripts:, LLARSCustomManagedChoice
if (managedChoice != "Select existing import")
    guideName := managedChoice
else if (LLARSCustomSelected != "")
    guideName := LLARSCustomSelected
else
    guideName := LLARSCustomLastImported
if (guideName = "")
{
    LLARS_CustomScriptsAlert(48, "Edit Instructions", "Import an .ahk first or choose one under Manage existing.")
    return
}
record := LLARS_SelectorGetRecord(guideName)
if !LLARS_CustomInstructionsEnsure(record, guideError)
{
    LLARS_CustomScriptsAlert(48, "Edit Instructions", guideError)
    return
}
guidePath := LLARS_PackageSourceFolder(record) . "\Instructions.txt"
Run, % "notepad.exe """ . guidePath . """",, UseErrorLevel
if (ErrorLevel)
    LLARS_CustomScriptsAlert(48, "Edit Instructions", "Instructions.txt was created or found, but Windows could not open Notepad. Use View Folder to edit the file manually.")
return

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
    content := "DRAFT - REVIEW BEFORE SHARING`r`n`r`n"
    content .= record.Name . "`r`n`r`n"
    content .= "BEFORE YOU START`r`n- [Explain the purpose and prerequisites.]`r`n- [List the game/application and any dependencies.]`r`n`r`n"
    content .= "SETUP REQUIREMENTS`r`n- [Document hotkeys, coordinates, colors, timers and required settings.]`r`n`r`n"
    content .= "STEPS TO USE`r`n1. [Where to begin.]`r`n2. [What to configure.]`r`n3. [How to start, monitor and stop safely.]`r`n`r`n"
    content .= "TROUBLESHOOTING / NOTES`r`n- [Known limitations and what to check if it fails.]`r`n"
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

CustomEdit:
GuiControlGet, managedChoice, CustomScripts:, LLARSCustomManagedChoice
if (managedChoice != "Select existing import")
    LLARSCustomSelected := managedChoice
if (LLARSCustomSelected = "")
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", "Choose an imported script under Manage existing before editing.")
    return
}
selectedRecord := LLARS_SelectorGetRecord(LLARSCustomSelected)
GuiControlGet, editName, CustomScripts:, LLARSCustomName
GuiControlGet, editCategory, CustomScripts:, LLARSCustomCategory
GuiControlGet, editDescription, CustomScripts:, LLARSCustomDescription
GuiControlGet, editDifficulty, CustomScripts:, LLARSCustomDifficulty
GuiControlGet, editAuthor, CustomScripts:, LLARSCustomAuthor
; Preserve metadata in older imports without asking creators to edit a version.
editVersion := selectedRecord.HasKey("Version") && selectedRecord.Version != "" ? selectedRecord.Version : "1.0.0"
if !LLARS_ImportUpdateMetadata(A_ScriptDir, selectedRecord, editName, editDifficulty, editDescription, editCategory, editError, editAuthor, editVersion)
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", editError)
    return
}
; Keep Favorites and Recent entries when an imported display name is edited.
if (editName != LLARSCustomSelected)
{
    LLARS_SelectorFavorites := LLARS_SelectorReplacePreference(LLARS_SelectorFavorites, LLARSCustomSelected, editName)
    LLARS_SelectorRecent := LLARS_SelectorReplacePreference(LLARS_SelectorRecent, LLARSCustomSelected, editName)
    ; Refresh reloads Favorites/Recent from disk. Persist the rename BEFORE
    ; refreshing, or the old name gets sanitized away and both lists lose it.
    if !LLARS_SelectorSavePreferences()
        LLARS_CustomScriptsAlert(48, "Custom Scripts", "Details were updated but Favorites/Recent could not be saved. Check LLARS Config.ini write permissions.")
}
if !LLARS_SelectorRefreshRegistry(editName, true)
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", "Details saved but refresh failed. Restart Selector.")
    Gui, CustomScripts:Destroy
    return
}
Gui, CustomScripts:Destroy
LLARS_CustomScriptsAlert(64, "Custom Scripts", "Imported script details updated.")
return

CustomRemove:
GuiControlGet, managedChoice, CustomScripts:, LLARSCustomManagedChoice
if (managedChoice != "Select existing import")
    LLARSCustomSelected := managedChoice
if (LLARSCustomSelected = "")
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", "Choose an imported script under Manage existing before unregistering.")
    return
}
selectedRecord := LLARS_SelectorGetRecord(LLARSCustomSelected)
if !LLARS_CustomScriptsConfirm("Unregister Custom Script", "Remove '" . LLARSCustomSelected . "' from the Selector?`n`nIts folder, scripts, settings and assets will NOT be deleted.")
    return
if !LLARS_ImportUnregister(A_ScriptDir, selectedRecord, removeError)
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", removeError)
    return
}
if !LLARS_SelectorRefreshRegistry()
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", "Registration removed but refresh failed. Restart Selector.")
    Gui, CustomScripts:Destroy
    return
}
Gui, CustomScripts:Destroy
LLARS_CustomScriptsAlert(64, "Custom Scripts", "Registration removed. The original and copied files remain on disk.")
return

CustomView:
GuiControlGet, managedChoice, CustomScripts:, LLARSCustomManagedChoice
; The folder shortcut must NOT secretly select an entry for Edit/Unregister.
; Keep the import form's placeholder and neutral selected state intact.
if (managedChoice != "Select existing import")
    viewName := managedChoice
else if (LLARSCustomSelected != "")
    viewName := LLARSCustomSelected
else
    viewName := LLARSCustomLastImported
if (viewName = "")
{
    LLARS_CustomScriptsAlert(48, "Custom Scripts", "Choose an imported script under Manage existing before viewing its folder.")
    return
}
selectedRecord := LLARS_SelectorGetRecord(viewName)
if LLARS_ImportIsManaged(selectedRecord)
{
    importFolder := A_ScriptDir . "\" . selectedRecord.RootDirectory . "\" . selectedRecord.RelativeDirectory
    Run, % "explorer.exe """ . importFolder . """"
}
return

CustomClose:
CustomScriptsGuiClose:
CustomScriptsGuiEscape:
Gui, CustomScripts:Destroy
LLARSCustomHwnd := 0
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

GuiReset()
{
    Gui Info: Destroy
}

 ; The title and description share a content-driven vertical stack. The built-in
; library has both one-word and 50-character names; fixed generous title rows
; made short names feel detached from the metadata and left unnecessary gaps.
LLARS_SelectorTitleSet(displayName)
{
    global LLARS_SelectorOverviewDescriptionY
    name := Trim(StrReplace(displayName, "&&", "&"))
    if (name = "")
        name := "Choose a script"
    titleHeight := Max(37, Min(62, LLARS_SelectorDescriptionHeight(name, 499, 16, 700)))
    titleY := 273
    metaY := titleY + titleHeight + 2
    authorY := metaY + 25
    dividerY := authorY + 34
    aboutY := dividerY + 12
    LLARS_SelectorOverviewDescriptionY := aboutY + 25
    GuiControl, 1:Move, LauncherOverviewTitle, % "x390 y" . titleY . " w506 h" . titleHeight
    GuiControl, 1:Move, LauncherOverviewMeta, % "x390 y" . metaY . " w506 h24"
    GuiControl, 1:Move, LauncherOverviewAuthor, % "x390 y" . authorY . " w506 h23"
    GuiControl, 1:Move, LauncherOverviewDivider, % "x390 y" . dividerY . " w506 h1"
    GuiControl, 1:Move, LauncherAboutHeading, % "x390 y" . aboutY . " w506 h22"
    ; AHK Static treats an unescaped ampersand as a keyboard mnemonic.
    GuiControl, 1:, LauncherOverviewTitle, % StrReplace(name, "&", "&&")
}

; A description occupies only its measured height unless it would collide
; with the persistent setup summary. Longer text scrolls in the available
; space; no arbitrary first-sentence emphasis, empty panel or clipped text.
LLARS_SelectorDescriptionSet(description)
{
    global LLARS_SelectorDescriptionLong, LLARS_SelectorActiveTab, LLARS_SelectorOverviewDescriptionY
    descriptionY := LLARS_SelectorOverviewDescriptionY ? LLARS_SelectorOverviewDescriptionY : 421
    description := Trim(StrReplace(description, "&&", "&"))
    if (description = "")
        description := "No description supplied."
    available := Max(45, 530 - descriptionY)
    measured := LLARS_SelectorDescriptionHeight(description, 498)
    LLARS_SelectorDescriptionLong := (measured > available)
    visibleHeight := LLARS_SelectorDescriptionLong ? available : Max(26, measured)
    GuiControl, 1:, LauncherOverviewDescription, % StrReplace(description, "&", "&&")
    GuiControl, 1:, LauncherOverviewLongDescription, %description%
    GuiControl, 1:Move, LauncherOverviewDescription, % "x390 y" . descriptionY . " w506 h" . visibleHeight
    GuiControl, 1:Move, LauncherOverviewLongDescription, % "x390 y" . descriptionY . " w506 h" . visibleHeight
    ; The settings summary immediately follows the description instead of
    ; occupying the bottom of an oversized fixed-height text panel.
    settingsY := Min(543, descriptionY + visibleHeight + 22)
    GuiControl, 1:Move, LauncherOverviewSetupDivider, % "x390 y" . (settingsY - 13) . " w506 h1"
    GuiControl, 1:Move, LauncherOverviewSetupLabel, % "x390 y" . settingsY . " w310 h22"
    GuiControl, 1:Move, LauncherOverviewOptions, % "x390 y" . (settingsY + 25) . " w328 h37"
    GuiControl, 1:Move, LauncherOverviewNext, % "x738 y" . (settingsY + 7) . " w158 h37"
    LLARS_SelectorDescriptionRestore()
}

LLARS_SelectorDescriptionRestore()
{
    global LLARS_SelectorDescriptionLong, LLARS_SelectorActiveTab
    if (LLARS_SelectorActiveTab != 1)
    {
        GuiControl, 1:Hide, LauncherOverviewDescription
        GuiControl, 1:Hide, LauncherOverviewLongDescription
    }
    else if (LLARS_SelectorDescriptionLong)
    {
        GuiControl, 1:Hide, LauncherOverviewDescription
        GuiControl, 1:Show, LauncherOverviewLongDescription
    }
    else
    {
        GuiControl, 1:Hide, LauncherOverviewLongDescription
        GuiControl, 1:Show, LauncherOverviewDescription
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

; Keep the guide as one readable document. PackageDescribe metadata is rendered
; above the guide, not repeated inside its scrollable text area.
LLARS_SelectorSetupDocument(record)
{
    if !IsObject(record)
        return "Choose a script to view instructions."
    guide := LLARS_PackageGuideText(record)
    return Trim(guide) = "" ? "No instructions are available for this script." : guide
}

LLARS_SelectorUpdateDetails()
{
    LLARS_HubDetailsUpdate()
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
LLARS_CustomScriptsShow()
LLARS_CustomScriptsLoadManaged(selectedScript)
GuiControl, CustomScripts:ChooseString, LLARSCustomManagedChoice, %selectedScript%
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
    LLARS_SelectorRefreshRegistry("", true)
    GuiControl, 1:ChooseString, SelectorView, My Scripts
    LLARS_HubFilter()
    LLARS_HubPage("Library")
    MsgBox, 0x40040, Library Imported, % "Installed " . importedNames.Length() . " personal scripts. Review their instructions and configuration before opening."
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
if !LLARS_SelectorRefreshRegistry(importedName, true)
{
    MsgBox, 0x40030, Package Import, Package installed but the launcher could not refresh. Restart LLARS to see the new entry.
    return
}
LLARS_SelectorTabChanged(1)
MsgBox, 0x40040, Package Imported, % "'" . importedName . "' is installed. Review its instructions and configuration before opening."
return

; Place the Script Info popup near the top of the same monitor as Selector.
; Monitor work areas support secondary monitors and top-docked taskbars.
LLARS_SelectorInfoTop()
{
    global LLARSSelectorHwnd
    if (!LLARSSelectorHwnd || !DllCall("user32\IsWindow", "Ptr", LLARSSelectorHwnd))
        return 8
    monitor := DllCall("user32\MonitorFromWindow", "Ptr", LLARSSelectorHwnd, "UInt", 2, "Ptr")
    if (!monitor)
        return 8
    VarSetCapacity(monitorInfo, 40, 0)
    NumPut(40, monitorInfo, 0, "UInt")
    if (!DllCall("user32\GetMonitorInfoW", "Ptr", monitor, "Ptr", &monitorInfo))
        return 8
    return NumGet(monitorInfo, 24, "Int") + 2
}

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

LLARS_SelectorSetDifficultyFont(Difficulty)
{
	if (Difficulty = "Easy")
		Gui Info: Font, s12 Bold c128C79, Segoe UI
	else if (Difficulty = "Intermediate")
		Gui Info: Font, s12 Bold cB66B20, Segoe UI
	else
		Gui Info: Font, s12 Bold cEF4444, Segoe UI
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
        Gui, CustomScripts:Destroy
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
