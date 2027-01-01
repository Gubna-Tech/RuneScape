; LLARS native AutoHotkey v1 launcher.
; This file is the entire launcher front end. It uses only AHK/Win32 controls.
; Script catalog, launch, favorites, setup and package operations remain owned by
; the existing Launcher and Core modules. No independent script database.

LLARS_HubBuild()
{
    global LLARSSelectorHwnd, LLARSSelectorSearchHwnd, LLARS_SelectorMoving
    global LLARS_SelectorRegistry, ScriptTotal, scriptArray, LLARS_SelectorCategoryOptions
    global LLARS_HubSelected, LLARS_HubCurrentPage, LLARS_HubIcons
    global LLARS_HubPreviewTab, LLARS_HubPreviewReaderHwnd, LLARS_HubPreviewReaderDocument
    global LLARS_HubPreviewReaderRich, LLARS_HubReaderDelta
    global LLARS_HubPreviewReaderText, LLARS_HubPreviewReaderScroll, LLARS_HubPreviewInfoText
    global LLARS_HubSortByDifficulty, LLARS_HubSortDescending, LLARS_HubSortBySource, LLARS_HubSortSourceUsersFirst
    global LLARS_SelectorRecent, LLARSSelectorCloseHwnd, LLARSSelectorHeaderButtonHwnd
    ; AHK v1 requires global or static bindings for named GUI controls
    ; created inside a function. These controls are shared with GUI actions.
    global LLARS_HubRailControls
    global HubRailHome, HubNavHome, HubRailLibrary, HubNavLibrary, HubRailFavorites
    global HubNavFavorites, HubRailMyScripts, HubNavMyScripts
    global HubRailSettings, HubNavSettings, HubNavMyTools, HubRailMyTools, HubNavBorderMyTools
    global HubNavBorderHome, HubNavBorderLibrary, HubNavBorderFavorites
    global HubNavBorderMyScripts, HubNavBorderSettings
    global ScriptListBox, TS, HubHomeTitle, HubHomeSubtitle
    global HubHomeSurface, HubHomeTitle, HubHomeSubtitle
    global HubHomeOfficialValue, HubHomePersonalValue, HubHomeFavoriteValue
    global HubHomeOfficialLabel, HubHomePersonalLabel, HubHomeFavoriteLabel
    global HubHomeRecentTitle, HubHomeRecentHint, HubRecentList, HubHomeRecentEmpty
    global HubHomeFavoritesTitle, HubHomeFavoritesHint, HubHomeFavoritesList, HubHomeFavoritesEmpty
    global HubHomeRecentOpen, HubHomeRecentLibrary, HubHomeFavoriteOpen, HubHomeFavoriteLibrary
    global HubHomeRecentOpenHwnd, HubHomeFavoriteOpenHwnd, HubNavHomeHwnd
    global HubHomeSafeTitle, HubHomeSafeDescription, HubHomeLocalTitle, HubHomeLocalDescription
    global HubLibrarySurface, HubSettingsSurface, HubSettingsCard1, HubSettingsCard2, HubSettingsCard3, HubSettingsCard4, HubSettingsCard5, HubSettingsCard6
    global HubLibraryTitle, HubLibrarySubtitle, SelectorSearch, HubLibraryClear
    global SelectorView, SelectorCategory, SelectorDifficulty, SelectorScriptFamily, HubLibraryLV, LLARS_HubLibraryListHwnd
    global HubLibraryCount, HubDifficultyLegendTitle, HubLibraryLegendEasy, HubLibraryLegendIntermediate, HubLibraryLegendHard
    global HubLegendMarkerEasy, HubLegendMarkerIntermediate, HubLegendMarkerHard
    global HubLibraryEmpty
    global HubSettingsTitle, HubSettingsIntro, HubSettingsLine, LLARS_HubSettingsSection
    global HubSettingsTab1, HubSettingsTab2, HubSettingsTab3, HubSettingsTab4
    global HubSettingsHint1, HubSettingsHint2, HubSettingsHint3, HubSettingsHint4, HubSettingsHint5, HubSettingsHint6
    global HubSettingsAppearance, HubSettingsPreferencesButton, HubSettingsResetButton, HubSettingsSystemButton
    global HubSettingsHealthButton, HubSettingsWizardButton
    global HubSettingsInputButton, HubMotionButton, HubSettingsInsightsButton, HubSettingsConfigStudioButton, HubSettingsStatsButton
    global HubSettingsWorkspaceButton, HubWizardReturnHwnd
    global HubSettingsVerifyButton, HubSettingsUpdateButton, HubSettingsFolderButton
    global HubSettingsDiscordButton, HubSettingsLicenseButton, HubSettingsHistoryButton, HubSettingsHelpCenterButton, HubSettingsHelpCardButton
    global HubSettingsHotkeysButton, HubSettingsTargetingWideButton, HubSettingsConfigButton, HubSettingsBackupButton
    global HubSettingsAboutPanel, HubSettingsAboutBorder, HubSettingsAboutTop, HubSettingsAboutDivider
    global HubSettingsAboutTitle, HubSettingsAboutAccent, HubSettingsAboutText, HubSettingsAboutText2, HubSettingsAboutLine3, HubSettingsAboutLine4
    global HubPreviewDivider, HubPreviewName, HubPreviewDifficultyEasy, HubPreviewDifficultyIntermediate
    global HubPreviewDifficultyHard, HubPreviewAuthor, HubPreviewSource, HubPreviewRequiresLabel, HubPreviewTabOverview, HubPreviewTabGuide
    global HubPreviewLineOverview, HubPreviewLineGuide, HubPreviewCategory, HubPreviewDividerTop, HubPreviewDescHead, HubPreviewGuideHead, HubPreviewDescription
    global HubPreviewConfig, HubPreviewReader, HubPreviewInfoHead
    global HubPreviewTabInfo, HubPreviewLineInfo, HubPreviewLaunch
    global HubPreviewLaunchHwnd
    global HubPreviewExport, HubPreviewEdit, HubPreviewCheckGitHub, HubPreviewCheckGitHubHwnd, HubPreviewFavorite, HubPreviewNotes, HubPreviewReviewConfig
    global HubToolsTitle, HubToolsIntro, HubToolsCount, HubToolsLV, HubToolsEmpty, HubToolsSearch, HubToolsFilterLabel, HubToolsClear, HubToolsTypeFilter
    global HubToolsName, HubToolsType, HubToolsStatus, HubToolsPath, HubToolsPathLabel, HubToolsTabOverview, HubToolsTabInstructions, HubToolsTabFileInfo
    global HubToolsTabLineOverview, HubToolsTabLineInstructions, HubToolsTabLineFileInfo, HubToolsHeading, HubToolsReader
    global HubToolsLaunch, HubToolsEdit, HubToolsOpenFolder, HubToolsCopyPath, HubToolsDivider
    global LLARS_HubToolsSelected, LLARS_HubToolsTab, LLARS_HubToolsRowMap, LLARS_HubToolsUpdating, LLARS_HubToolsSortColumn, LLARS_HubToolsSortDescending
    LLARS_HubSelected := ""
    global LLARS_LibraryPopulated
    LLARS_LibraryPopulated := false
    LLARS_HubCurrentPage := "Home"
    LLARS_HubSettingsSection := 1
    LLARS_HubPreviewTab := 1
    LLARS_HubToolsSelected := 0
    LLARS_HubToolsTab := 1
    LLARS_HubToolsRowMap := []
    LLARS_HubToolsUpdating := false
    LLARS_HubToolsSortColumn := 1
    LLARS_HubToolsSortDescending := false
    LLARS_HubPreviewReaderDocument := ""
    LLARS_HubPreviewReaderText := ""
    LLARS_HubPreviewInfoText := ""
    LLARS_HubPreviewReaderScroll := {1:0, 2:0, 3:0}
    LLARS_HubSortByDifficulty := false
    LLARS_HubSortDescending := false
    LLARS_HubSortBySource := false
    LLARS_HubSortSourceUsersFirst := false
    Gui, 1:Default
    Gui, +LastFound +OwnDialogs +AlwaysOnTop -Caption +HwndLLARSSelectorHwnd +E0x40000
    Gui, Margin, 0, 0
    LLARS_LauncherApplyBehavior()
    readerDelta := LLARS_LauncherPref("reader_delta")
    LLARS_HubReaderDelta := readerDelta
    LLARS_VisualPrepare("1")
    ; The launcher workspace is deliberately one white reading surface.
    ; VisualPrepare supplies default LLARS theme colors, so white must follow.
    Gui, Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualBanner("1", 1040, 95)
    Gui, Font, % LLARS_ThemeFont("s22 Bold cFFFFFF"), Segoe UI
    Gui, Add, Text, x259 y10 w522 h40 Center BackgroundTrans, LLARS
    Gui, Font, % LLARS_ThemeFont("s13 Bold cFFFFFF"), Segoe UI
    Gui, Add, Text, x189 y50 w662 h25 Center BackgroundTrans, Launcher
    ; The mountain artwork is brand space, not a cluster of window controls.
    ; Navigation, creation and window actions all live in the same usable rail.
    ; The themed GUI already has the rail's surface color; do not place a
    ; full-height Static window over the navigation area. Classic retains its
    ; pale rail with sibling clipping and an explicit background z-order.
    LLARS_HubRailControls := []
    railDecorations := [], railBackground := 0
    if !LLARS_ThemeEnabled()
        Gui, Add, Text, x0 y95 w181 h729 Disabled BackgroundF2F6FA +0x04000000 hwndrailBackground
    Gui, Add, Text, % LLARS_ThemeOptions("x180 y95 w1 h729 Disabled BackgroundD7E0EB hwndllarsThemeFillHwnd")
    LLARS_HubRailControls.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D7E0EB")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Font, % LLARS_ThemeFont("s10 Norm c15253E"), Segoe UI
    ; Evenly sized navigation buttons and consistent spacing within each group.
    Gui, Add, Text, % LLARS_ThemeOptions("x6 y111 w4 h38 Hidden Disabled +0x04000000 Background3A9966 vHubRailHome hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3A9966")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x11 y109 w160 h42 Hidden Disabled +0x04000000 BackgroundA5D98A vHubNavBorderHome hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"A5D98A")
    Gui, Add, Button, x13 y111 w156 h38 gHubGoHome +0xB hwndHubNavHomeHwnd vHubNavHome, Home
    LLARS_HubRailControls.Push(HubNavHomeHwnd)
    LLARS_VisualRegisterButton(HubNavHomeHwnd, "Home", true)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x6 y153 w4 h38 Hidden Disabled +0x04000000 Background3A9966 vHubRailLibrary hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3A9966")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x11 y151 w160 h42 Hidden Disabled +0x04000000 BackgroundA5D98A vHubNavBorderLibrary hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"A5D98A")
    Gui, Add, Button, x13 y153 w156 h38 gHubGoLibrary +0xB vHubNavLibrary hwndhubRailItem, Script Library
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x6 y195 w4 h38 Hidden Disabled +0x04000000 Background3A9966 vHubRailFavorites hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3A9966")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x11 y193 w160 h42 Hidden Disabled +0x04000000 BackgroundA5D98A vHubNavBorderFavorites hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"A5D98A")
    Gui, Add, Button, x13 y195 w156 h38 gHubGoFavorites +0xB vHubNavFavorites hwndhubRailItem, Favorites
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x6 y237 w4 h38 Hidden Disabled +0x04000000 Background3A9966 vHubRailMyScripts hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3A9966")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x11 y235 w160 h42 Hidden Disabled +0x04000000 BackgroundA5D98A vHubNavBorderMyScripts hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"A5D98A")
    Gui, Add, Button, x13 y237 w156 h38 gHubGoMyScripts +0xB vHubNavMyScripts hwndhubRailItem, My Scripts
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x13 y290 w156 h1 Disabled BackgroundD7E0EB hwndllarsThemeFillHwnd")
    LLARS_HubRailControls.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D7E0EB")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x13 y298 w156 h21 +0x1 BackgroundF2F6FA hwndllarsThemeFillHwnd"), BUILD && SHARE
    LLARS_HubRailControls.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"F2F6FA")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x13 y322 w156 h38 gSelectorAddScript hwndhubRailItem, Add a Script
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Add, Button, x13 y364 w156 h38 gSelectorCreateScript hwndhubRailItem, Create a Script
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Add, Button, x13 y406 w156 h38 gSelectorEditScripts hwndhubRailItem, Edit Scripts
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Add, Button, x13 y448 w156 h38 gHubShareScripts hwndhubRailItem, Share Scripts
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Add, Text, % LLARS_ThemeOptions("x13 y503 w156 h1 Disabled BackgroundD7E0EB hwndllarsThemeFillHwnd")
    LLARS_HubRailControls.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D7E0EB")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x13 y511 w156 h21 +0x1 BackgroundF2F6FA hwndllarsThemeFillHwnd"), TOOLS && APPS
    LLARS_HubRailControls.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"F2F6FA")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x13 y536 w156 h38 gHubAddTool hwndhubRailItem, Add a Tool
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Add, Button, x13 y578 w156 h38 gHubEditTools hwndhubRailItem, Edit Tools
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x6 y620 w4 h38 Hidden Disabled +0x04000000 Background3A9966 vHubRailMyTools hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3A9966")
    Gui, Add, Text, % LLARS_ThemeOptions("x11 y618 w160 h42 Hidden Disabled +0x04000000 BackgroundA5D98A vHubNavBorderMyTools hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"A5D98A")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x13 y620 w156 h38 gHubMyTools +0xB vHubNavMyTools hwndhubRailItem, My Tools
    LLARS_HubRailControls.Push(hubRailItem)
    Gui, Add, Text, % LLARS_ThemeOptions("x13 y674 w156 h1 Disabled BackgroundD7E0EB hwndllarsThemeFillHwnd")
    LLARS_HubRailControls.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D7E0EB")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x13 y682 w156 h20 +0x1 BackgroundF2F6FA hwndllarsThemeFillHwnd"), PREFERENCES
    LLARS_HubRailControls.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"F2F6FA")
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x6 y707 w4 h38 Hidden Disabled +0x04000000 Background3A9966 vHubRailSettings hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"3A9966")
    Gui, Add, Text, % LLARS_ThemeOptions("x11 y705 w160 h42 Hidden Disabled +0x04000000 BackgroundA5D98A vHubNavBorderSettings hwndllarsThemeFillHwnd")
    railDecorations.Push(llarsThemeFillHwnd)
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"A5D98A")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x13 y707 w156 h38 gHubGoSettings +0xB vHubNavSettings hwndLLARSSelectorHeaderButtonHwnd, Settings
    LLARS_HubRailControls.Push(LLARSSelectorHeaderButtonHwnd)
    Gui, Add, Button, x13 y774 w156 h38 +0xB gExit hwndLLARSSelectorCloseHwnd, Exit LLARS
    LLARS_HubRailControls.Push(LLARSSelectorCloseHwnd)
    LLARS_VisualRegisterButton(LLARSSelectorCloseHwnd, "Exit LLARS", true)
    Gui, Add, Button, x13 y774 w156 h38 Hidden +0xB gHubReturnWizard hwndHubWizardReturnHwnd, Return to wizard
    LLARS_HubRailControls.Push(HubWizardReturnHwnd)
    LLARS_VisualRegisterButton(HubWizardReturnHwnd,"Return to wizard",true)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI

    ; Send the background/selection accents behind the actual interactive
    ; controls, retaining the original position and size.
    for _, decoration in railDecorations
        DllCall("user32\SetWindowPos","Ptr",decoration,"Ptr",1,"Int",0,"Int",0,"Int",0,"Int",0,"UInt",0x13)
    if (railBackground)
        DllCall("user32\SetWindowPos","Ptr",railBackground,"Ptr",1,"Int",0,"Int",0,"Int",0,"Int",0,"UInt",0x13)

    ; Compatibility data source for the existing setup, launch, favorite,
    ; Creator import, and package actions. Hidden—not the visible library UI.
    Gui, Add, ListBox, x0 y0 w1 h1 Hidden vScriptListBox, %scriptArray%
    Gui, Add, Text, x0 y0 w1 h1 Hidden vTS,

    ; HOME — intentional landing page, not a second navigation rail.
    ; A single stable image-backed composition makes gradients/panel outlines
    ; look identical under Windows themes. All content remains accessible AHK
    ; controls: live collection counts and usable Recent/Favorites lists.
    ; No action buttons duplicate the actual navigation and creator rail.
    Gui, Add, Picture, x205 y123 w812 h677 vHubHomeSurface, % LLARS_ThemeArtwork(A_ScriptDir . "\Assets\UI\launcher_home_surface.png",812,677)
    Gui, Font, % LLARS_ThemeFont("s26 Bold cFFFFFF"), Segoe UI
    Gui, Add, Text, x235 y154 w752 h49 Center BackgroundTrans vHubHomeTitle, Welcome to LLARS
    Gui, Font, % LLARS_ThemeFont("s11 Norm cE2EBF0"), Segoe UI
    Gui, Add, Text, x275 y208 w672 h56 Center +Wrap BackgroundTrans vHubHomeSubtitle, Browse official LLARS scripts alongside scripts you create or import. Review instructions, manage your library, and configure scripts when you're ready.
    Gui, Font, % LLARS_ThemeFont("s21 Bold cFFFFFF"), Segoe UI
    Gui, Add, Text, x245 y291 w177 h39 Center BackgroundTrans vHubHomeOfficialValue,
    Gui, Add, Text, x524 y291 w177 h39 Center BackgroundTrans vHubHomePersonalValue,
    Gui, Add, Text, x800 y291 w177 h39 Center BackgroundTrans vHubHomeFavoriteValue,
    Gui, Font, % LLARS_ThemeFont("s9 Bold cADDE8A"), Segoe UI
    Gui, Add, Text, x239 y332 w190 h17 Center BackgroundTrans vHubHomeOfficialLabel, OFFICIAL LLARS
    Gui, Add, Text, x518 y332 w190 h17 Center BackgroundTrans vHubHomePersonalLabel, PERSONAL / SHARED
    Gui, Add, Text, x794 y332 w190 h17 Center BackgroundTrans vHubHomeFavoriteLabel, FAVORITES
    Gui, Font, % LLARS_ThemeFont("s13 Bold c152039"), Segoe UI
    Gui, Add, Text, x234 y423 w340 h30 BackgroundTrans vHubHomeRecentTitle, RECENTLY VIEWED
    Gui, Add, Text, x646 y423 w340 h30 BackgroundTrans vHubHomeFavoritesTitle, SAVED FAVORITES
    Gui, Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, Add, Text, x234 y459 w341 h27 BackgroundTrans vHubHomeRecentHint, Pick up where you left off.
    Gui, Add, Text, x646 y459 w341 h27 BackgroundTrans vHubHomeFavoritesHint, Keep your most-used scripts close.
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, ListBox, x234 y496 w342 h146 +VScroll gHubOpenRecent vHubRecentList,
    Gui, Add, ListBox, x646 y496 w342 h146 +VScroll gHubOpenFavorite vHubHomeFavoritesList,
    ; Contextual actions appear only for populated Recent/Favorites lists.
    ; They do not repeat the rail's general navigation or expose Details.
    Gui, Font, % LLARS_ThemeFont("s9 Bold cFFFFFF"), Segoe UI
    Gui, Add, Button, x237 y651 w162 h34 +0xB gHubHomeRecentOpen hwndHubHomeRecentOpenHwnd vHubHomeRecentOpen, Open Script / Setup
    LLARS_VisualRegisterButton(HubHomeRecentOpenHwnd, "Open Script / Setup", true)
    Gui, Add, Button, x649 y651 w162 h34 +0xB gHubHomeFavoriteOpen hwndHubHomeFavoriteOpenHwnd vHubHomeFavoriteOpen, Open Script / Setup
    LLARS_VisualRegisterButton(HubHomeFavoriteOpenHwnd, "Open Script / Setup", true)
    Gui, Font, % LLARS_ThemeFont("s9 Bold c152039"), Segoe UI
    Gui, Add, Button, x407 y651 w162 h34 gHubHomeRecentLibrary vHubHomeRecentLibrary, View in Library
    Gui, Add, Button, x819 y651 w162 h34 gHubHomeFavoriteLibrary vHubHomeFavoriteLibrary, View in Library
    Gui, Font, % LLARS_ThemeFont("s11 Norm c40546A"), Segoe UI
    ; Match the two cards: increase breathing room below the clock/star
    ; icons without shifting list controls or the compact Home panel.
    Gui, Add, Text, x254 y591 w302 h73 +Wrap Center BackgroundTrans vHubHomeRecentEmpty, No scripts viewed yet.`nYour recent reviews will appear here.
    Gui, Add, Text, x666 y591 w302 h73 +Wrap Center BackgroundTrans vHubHomeFavoritesEmpty, Nothing saved yet.`nFavorite a script to keep it close.
    Gui, Font, % LLARS_ThemeFont("s12 Bold c152039"), Segoe UI
    Gui, Add, Text, x277 y729 w402 h26 BackgroundTrans vHubHomeSafeTitle, Review first. Run when ready.
    Gui, Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, Add, Text, x277 y757 w402 h29 +Wrap BackgroundTrans vHubHomeSafeDescription, Browsing and reading instructions never start a script.
    Gui, Font, % LLARS_ThemeFont("s10 Bold c08734E"), Segoe UI
    Gui, Add, Text, x731 y730 w258 h25 Center BackgroundTrans vHubHomeLocalTitle, YOUR PC. YOUR LIBRARY.
    Gui, Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, Add, Text, x711 y754 w298 h25 Center BackgroundTrans vHubHomeLocalDescription, Scripts stay local until shared.
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI

    ; SHARED PAGE DESIGN — one restrained surface language across Launcher pages.
    ; Three noninteractive art surfaces carry the same rounded panels, subtle
    ; outline/shadow treatment and navy/green accents used on Home. Native
    ; controls, scrolling readers and Windows buttons remain above the art.
    ; Favorites/My Scripts reuse Library and therefore inherit its surface.
    Gui, Add, Picture, x185 y95 w855 h729 vHubLibrarySurface, % LLARS_ThemeArtwork(A_ScriptDir . "\Assets\UI\launcher_page_library.png",855,729)
    ; Settings pages share six spacious card positions and one compact header.
    panelAsset := LLARS_VisualAsset("panel.png")
    Gui, Add, Picture, x203 y108 w820 h158 vHubSettingsSurface hwndsettingsCardHwnd, % LLARS_ThemeArtwork(panelAsset,820,158)
    LLARS_ThemeRegisterCard(settingsCardHwnd)
    Gui, Add, Picture, x203 y277 w403 h138 vHubSettingsCard1 hwndsettingsCardHwnd Hidden, % LLARS_ThemeArtwork(panelAsset,403,138)
    LLARS_ThemeRegisterCard(settingsCardHwnd)
    Gui, Add, Picture, x620 y277 w403 h138 vHubSettingsCard2 hwndsettingsCardHwnd Hidden, % LLARS_ThemeArtwork(panelAsset,403,138)
    LLARS_ThemeRegisterCard(settingsCardHwnd)
    Gui, Add, Picture, x203 y428 w403 h138 vHubSettingsCard3 hwndsettingsCardHwnd Hidden, % LLARS_ThemeArtwork(panelAsset,403,138)
    LLARS_ThemeRegisterCard(settingsCardHwnd)
    Gui, Add, Picture, x620 y428 w403 h138 vHubSettingsCard4 hwndsettingsCardHwnd Hidden, % LLARS_ThemeArtwork(panelAsset,403,138)
    LLARS_ThemeRegisterCard(settingsCardHwnd)
    Gui, Add, Picture, x203 y579 w403 h138 vHubSettingsCard5 hwndsettingsCardHwnd Hidden, % LLARS_ThemeArtwork(panelAsset,403,138)
    LLARS_ThemeRegisterCard(settingsCardHwnd)
    Gui, Add, Picture, x620 y579 w403 h138 vHubSettingsCard6 hwndsettingsCardHwnd Hidden, % LLARS_ThemeArtwork(panelAsset,403,138)
    LLARS_ThemeRegisterCard(settingsCardHwnd)

    ; LIBRARY — one searchable script column and a full-height reading pane.
    ; Search/filter controls occupy ONLY the list column. The reading pane
    ; starts beside search, not below the filters, giving the guide more room.
    Gui, Font, % LLARS_ThemeFont("s20 Bold c15253E"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y113 w419 h43 +0x1 vHubLibraryTitle BackgroundFFFFFF hwndllarsThemeFillHwnd"), Script Library
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s11 Norm c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y154 w419 h37 +0x1 +Wrap vHubLibrarySubtitle BackgroundFFFFFF hwndllarsThemeFillHwnd"), Browse scripts and read their complete instructions.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Edit, x190 y195 w302 h32 vSelectorSearch gHubLibraryChanged hwndLLARSSelectorSearchHwnd
    DllCall("SendMessageW", "Ptr", LLARSSelectorSearchHwnd, "UInt", 0x1501, "Ptr", 1, "WStr", "Search script names...")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x500 y195 w109 h32 gHubClearSearch vHubLibraryClear, Clear
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, DropDownList, x190 y235 w201 r8 vSelectorView gHubLibraryChanged Choose1, All Scripts|Official LLARS|Community|Favorites|Recent|My Scripts|Imported|With Notes
    Gui, Add, DropDownList, x400 y235 w209 r12 vSelectorCategory gHubLibraryChanged Choose1, %LLARS_SelectorCategoryOptions%
    Gui, Add, DropDownList, x190 y269 w201 r4 vSelectorDifficulty gHubLibraryChanged Choose1, All Difficulties|Easy|Medium|Hard
    Gui, Add, DropDownList, x400 y269 w209 r3 vSelectorScriptFamily gHubLibraryChanged Choose1, All Types|Standard|MES
    ; LVS_EX_LABELTIP (0x4000) lets Windows reveal the rare very long
    ; script name on hover without making the Setup column disappear.
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, ListView, x190 y307 w419 h444 vHubLibraryLV hwndLLARS_HubLibraryListHwnd gHubLibrarySelected AltSubmit -Multi NoSort +LV0x4000, Script Name|Setup|Source
    Gui, 1:ListView, HubLibraryLV
    LV_ModifyCol(1, 267)
    LV_ModifyCol(2, 69)
    LV_ModifyCol(3, 64)
    LLARS_HubIcons := IL_Create(3, 1, true)
    if (LLARS_HubIcons)
    {
        IL_Add(LLARS_HubIcons, A_ScriptDir . "\Assets\UI\difficulty-clear-easy.ico")
        IL_Add(LLARS_HubIcons, A_ScriptDir . "\Assets\UI\difficulty-clear-intermediate.ico")
        IL_Add(LLARS_HubIcons, A_ScriptDir . "\Assets\UI\difficulty-clear-hard.ico")
        LV_SetImageList(LLARS_HubIcons, 1)
    }
    Gui, Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y754 w419 h21 vHubLibraryCount BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y775 w419 h20 +0x1 vHubDifficultyLegendTitle BackgroundFFFFFF hwndllarsThemeFillHwnd"), SETUP DIFFICULTY
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    ; Legend group is horizontally centered under the entire list width.
    Gui, Add, Picture, x236 y798 w18 h18 vHubLegendMarkerEasy gHubQuickDifficultyEasy, % A_ScriptDir . "\Assets\UI\difficulty-clear-easy.ico"
    Gui, Font, % LLARS_ThemeFont("s10 Bold c08734E"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x259 y792 w47 h27 +0x200 vHubLibraryLegendEasy gHubQuickDifficultyEasy BackgroundFFFFFF hwndllarsThemeFillHwnd"), Easy
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Picture, x342 y798 w18 h18 vHubLegendMarkerIntermediate gHubQuickDifficultyIntermediate, % A_ScriptDir . "\Assets\UI\difficulty-clear-intermediate.ico"
    Gui, Font, % LLARS_ThemeFont("s10 Bold c98530A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x365 y792 w72 h27 +0x200 vHubLibraryLegendIntermediate gHubQuickDifficultyIntermediate BackgroundFFFFFF hwndllarsThemeFillHwnd"), Medium
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Picture, x462 y798 w18 h18 vHubLegendMarkerHard gHubQuickDifficultyHard, % A_ScriptDir . "\Assets\UI\difficulty-clear-hard.ico"
    Gui, Font, % LLARS_ThemeFont("s10 Bold cB83232"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x485 y792 w66 h27 +0x200 vHubLibraryLegendHard gHubQuickDifficultyHard BackgroundFFFFFF hwndllarsThemeFillHwnd"), Hard
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s11 Norm c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y485 w402 h64 Center +Wrap vHubLibraryEmpty BackgroundFFFFFF hwndllarsThemeFillHwnd"), Select a script to read its complete Overview and Setup Guide.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x621 y772 w194 h40 gHubAddFavorite vHubPreviewFavorite, Add Favorite
    Gui, Add, Button, x829 y772 w194 h40 gHubOpenScript +0xB hwndHubPreviewLaunchHwnd vHubPreviewLaunch, Open Script / Setup
    LLARS_VisualRegisterButton(HubPreviewLaunchHwnd, "Open Script / Setup", true)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI

    ; MY TOOLS — in the Launcher, with the same list/detail reading pattern
    ; as My Scripts. Registration and editing remain separate subdialogs.
    ; TOOLS — mirror the Script Library list, filters and three-tab profile.
    Gui, Font, % LLARS_ThemeFont("s20 Bold c15253E"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y113 w419 h43 vHubToolsTitle BackgroundFFFFFF hwndllarsThemeFillHwnd"), My Tools
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y155 w419 h37 +Wrap vHubToolsIntro BackgroundFFFFFF hwndllarsThemeFillHwnd"), Find registered files, inspect their notes, and open them only when you choose.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Edit, x190 y195 w302 h32 vHubToolsSearch gHubToolsSearchChanged
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x500 y195 w109 h32 gHubToolsClearSearch vHubToolsClear, Clear
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y238 w75 h25 +0x200 vHubToolsFilterLabel BackgroundFFFFFF hwndllarsThemeFillHwnd"), File type
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, DropDownList, x266 y238 w343 r7 vHubToolsTypeFilter gHubToolsFilterChanged Choose1, All Types|Applications|Scripts|Documents|Images|Other Files
    Gui, Font, % LLARS_ThemeFont("s10 Bold c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y272 w419 h23 vHubToolsCount BackgroundFFFFFF hwndllarsThemeFillHwnd"), REGISTERED TOOLS
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, ListView, x190 y307 w419 h444 -Multi AltSubmit NoSort +LV0x4000 vHubToolsLV gHubToolsSelected, Tool Name|Type|Status
    Gui, 1:ListView, HubToolsLV
    LV_ModifyCol(1, 256)
    LV_ModifyCol(2, 79)
    LV_ModifyCol(3, 69)
    Gui, Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x190 y757 w419 h58 +Wrap vHubToolsEmpty BackgroundFFFFFF hwndllarsThemeFillHwnd"), Add a Tool to register your first program or file. Nothing opens automatically.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Text, % LLARS_ThemeOptions("x620 y224 w1 h536 Disabled BackgroundD7E0EB vHubToolsDivider hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D7E0EB")
    Gui, Font, % LLARS_ThemeFont("s16 Bold c15253E"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x633 y225 w387 h43 +Wrap vHubToolsName BackgroundFFFFFF hwndllarsThemeFillHwnd"), Select a tool
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x633 y270 w387 h22 vHubToolsType BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Text, % LLARS_ThemeOptions("x633 y293 w387 h25 +Wrap vHubToolsStatus BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s9 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x633 y321 w387 h17 vHubToolsPathLabel BackgroundFFFFFF hwndllarsThemeFillHwnd"), REGISTERED FILE LOCATION
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s9 Norm c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x633 y342 w387 h36 +Wrap +0x80 vHubToolsPath BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x633 y385 w123 h36 gHubToolsOverview vHubToolsTabOverview, Overview
    Gui, Add, Button, x764 y385 w123 h36 gHubToolsInstructions vHubToolsTabInstructions, Instructions
    Gui, Add, Button, x895 y385 w125 h36 gHubToolsFileInfo vHubToolsTabFileInfo, File Info
    Gui, Add, Text, % LLARS_ThemeOptions("x633 y423 w123 h3 Disabled BackgroundADDE8A vHubToolsTabLineOverview hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"ADDE8A")
    Gui, Add, Text, % LLARS_ThemeOptions("x764 y423 w123 h3 Disabled BackgroundADDE8A vHubToolsTabLineInstructions hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"ADDE8A")
    Gui, Add, Text, % LLARS_ThemeOptions("x895 y423 w125 h3 Disabled BackgroundADDE8A vHubToolsTabLineFileInfo hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"ADDE8A")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x633 y436 w387 h24 vHubToolsHeading BackgroundFFFFFF hwndllarsThemeFillHwnd"), TOOL OVERVIEW
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s" . (10 + readerDelta) . " Norm c152039"), Segoe UI
    Gui, Add, Edit, % LLARS_ThemeOptions("x633 y463 w387 h249 ReadOnly +Wrap +VScroll BackgroundFFFFFF vHubToolsReader"),
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x633 y724 w187 h37 gHubToolsEdit vHubToolsEdit, Edit Tool
    Gui, Add, Button, x833 y724 w187 h37 gHubToolsFolder vHubToolsOpenFolder, Open Folder
    Gui, Add, Button, x633 y771 w187 h41 gHubToolsCopyPath vHubToolsCopyPath, Copy File Path
    Gui, Add, Button, x833 y771 w187 h41 gHubToolsLaunch +0xB vHubToolsLaunch, Open Tool / File

    ; SETTINGS — categories keep all destinations available without crowding the page.
    Gui, Font, % LLARS_ThemeFont("s20 Bold c15253E"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x230 y120 w545 h39 vHubSettingsTitle BackgroundFFFFFF hwndllarsThemeFillHwnd"), Settings && Support
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s11 Norm c253952"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x230 y169 w770 h31 +Wrap vHubSettingsIntro BackgroundFFFFFF hwndllarsThemeFillHwnd"), Choose a category to manage your scripts or LLARS installation.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Text, % LLARS_ThemeOptions("x230 y208 w770 h1 Disabled BackgroundDCE4ED vHubSettingsLine hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"DCE4ED")
    Gui, Font, % LLARS_ThemeFont("s11 Bold c152039"), Segoe UI
    Gui, Add, Button, x812 y123 w184 h36 gHubSettingsHelpCenter +0xB hwndhelpCenterHwnd vHubSettingsHelpCenterButton, Help Center
    LLARS_VisualRegisterButton(helpCenterHwnd, "Help Center", true)
    Gui, Add, Button, x230 y217 w184 h37 +0xB gHubSettingsCategory vHubSettingsTab1, Script setup
    Gui, Add, Button, x424 y217 w184 h37 +0xB gHubSettingsCategory vHubSettingsTab2, App and input
    Gui, Add, Button, x618 y217 w184 h37 +0xB gHubSettingsCategory vHubSettingsTab3, Maintenance
    Gui, Add, Button, x812 y217 w184 h37 +0xB gHubSettingsCategory vHubSettingsTab4, Help and about
    Gui, Font, % LLARS_ThemeFont("s11 Bold c152039"), Segoe UI
    Gui, Add, Button, x230 y292 w349 h47 Hidden gHubConfigurationStudio vHubSettingsConfigStudioButton, Configuration Studio
    Gui, Add, Button, x647 y292 w349 h47 Hidden gHubWorkspaceProfiles vHubSettingsWorkspaceButton, Workspace Profiles
    Gui, Add, Button, x230 y443 w349 h47 Hidden gLLARS_HistoryOpenLabel vHubSettingsInsightsButton, Script Insights
    Gui, Add, Button, x647 y443 w349 h47 Hidden gHubPersonalStatistics vHubSettingsStatsButton, Personal Statistics
    Gui, Add, Button, x230 y594 w349 h47 Hidden gHubSettingsGlobalHotkeys vHubSettingsHotkeysButton, Global Hotkeys
    Gui, Add, Button, x647 y594 w349 h47 Hidden gHubSettingsConfig vHubSettingsConfigButton, Run Settings
    Gui, Add, Button, x230 y292 w349 h47 Hidden gHubSettingsHeader vHubSettingsAppearance, Appearance Settings
    Gui, Add, Button, x647 y292 w349 h47 Hidden gHubSettingsPreferences vHubSettingsPreferencesButton, Launcher Preferences
    Gui, Add, Button, x230 y443 w349 h47 Hidden gHubSettingsInput vHubSettingsInputButton, Input Settings
    Gui, Add, Button, x647 y443 w349 h47 Hidden gHubSettingsTargeting vHubSettingsTargetingWideButton, Window Targeting
    Gui, Add, Button, x230 y594 w349 h47 Hidden gHubMotion vHubMotionButton, Movement Studio
    Gui, Add, Button, x230 y292 w349 h47 Hidden gHubSettingsBackup vHubSettingsBackupButton, Backup Config + Notes
    Gui, Add, Button, x647 y292 w349 h47 Hidden gHubSettingsVerify vHubSettingsVerifyButton, Verify LLARS Files
    Gui, Add, Button, x230 y443 w349 h47 Hidden gHubSettingsUpdate vHubSettingsUpdateButton, Updates and Recovery
    Gui, Add, Button, x647 y443 w349 h47 Hidden gHubHealthCenter vHubSettingsHealthButton, Health and Diagnostics
    Gui, Add, Button, x230 y594 w349 h47 Hidden gHubSettingsSystem vHubSettingsSystemButton, System Information
    Gui, Add, Button, x647 y594 w349 h47 Hidden gHubSetupWizard vHubSettingsWizardButton, Setup Wizard
    Gui, Add, Button, x230 y594 w349 h47 Hidden gHubSettingsFolder vHubSettingsFolderButton, Project Folder
    Gui, Add, Button, x647 y594 w349 h47 Hidden gHubSettingsReset vHubSettingsResetButton, Reset Preferences
    Gui, Add, Button, x230 y292 w349 h47 Hidden gHubSettingsHelpCenter vHubSettingsHelpCardButton, Help Center
    Gui, Add, Button, x647 y292 w349 h47 Hidden gHubSettingsDiscord vHubSettingsDiscordButton, Discord Support
    Gui, Add, Button, x230 y443 w349 h47 Hidden gHubSettingsHistory vHubSettingsHistoryButton, History of LLARS
    Gui, Add, Button, x647 y443 w349 h47 Hidden gHubSettingsLicense vHubSettingsLicenseButton, MIT License
    Gui, Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, Add, Text, x230 y349 w349 h54 +Wrap BackgroundTrans Hidden vHubSettingsHint1
    Gui, Add, Text, x647 y349 w349 h54 +Wrap BackgroundTrans Hidden vHubSettingsHint2
    Gui, Add, Text, x230 y500 w349 h54 +Wrap BackgroundTrans Hidden vHubSettingsHint3
    Gui, Add, Text, x647 y500 w349 h54 +Wrap BackgroundTrans Hidden vHubSettingsHint4
    Gui, Add, Text, x230 y651 w349 h54 +Wrap BackgroundTrans Hidden vHubSettingsHint5
    Gui, Add, Text, x647 y651 w349 h54 +Wrap BackgroundTrans Hidden vHubSettingsHint6
    ; The About footer remains stable on every settings category.
    Gui, Add, Text, % LLARS_ThemeOptions("x214 y741 w795 h77 Disabled BackgroundEFF8F4 vHubSettingsAboutPanel hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EFF8F4")
    Gui, Add, Text, % LLARS_ThemeOptions("x214 y741 w5 h77 Disabled Background26896D vHubSettingsAboutBorder hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"26896D")
    Gui, Add, Text, % LLARS_ThemeOptions("x219 y741 w790 h2 Disabled Background9DDAC3 vHubSettingsAboutTop hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"9DDAC3")
    Gui, Add, Text, % LLARS_ThemeOptions("x507 y746 w1 h66 Disabled BackgroundC2DDD2 vHubSettingsAboutDivider hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"C2DDD2")
    Gui, Font, % LLARS_ThemeFont("s17 Bold c173E57"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x224 y745 w278 h30 Center +0x200 vHubSettingsAboutTitle BackgroundEFF8F4 hwndllarsThemeFillHwnd"), ABOUT LLARS
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EFF8F4")
    Gui, Add, Text, % LLARS_ThemeOptions("x313 y777 w100 h2 Disabled Background32A979 vHubSettingsAboutAccent hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"32A979")
    Gui, Font, % LLARS_ThemeFont("s11 Bold c287960"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x224 y784 w278 h27 Center +0x200 vHubSettingsAboutText BackgroundEFF8F4 hwndllarsThemeFillHwnd"), Created by Gubna  ·  Released 2023
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EFF8F4")
    Gui, Font, % LLARS_ThemeFont("s14 Bold c13536B"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x515 y745 w486 h25 Center +0x200 vHubSettingsAboutText2 BackgroundEFF8F4 hwndllarsThemeFillHwnd"), YOUR SCRIPTS. YOUR MACHINE.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EFF8F4")
    Gui, Font, % LLARS_ThemeFont("s11 Bold c287960"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x515 y772 w486 h20 Center +0x200 vHubSettingsAboutLine3 BackgroundEFF8F4 hwndllarsThemeFillHwnd"), Free and open-source under the MIT License.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EFF8F4")
    Gui, Font, % LLARS_ThemeFont("s11 Bold c315D70"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x515 y794 w486 h20 Center +0x200 vHubSettingsAboutLine4 BackgroundEFF8F4 hwndllarsThemeFillHwnd"), Runs locally. No telemetry or data collection.
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"EFF8F4")
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI

    ; Load rich editing for the only script profile: the inline Library.
    richModule := DllCall("GetModuleHandleW", "WStr", "Msftedit.dll", "Ptr")
    if (!richModule)
        richModule := DllCall("LoadLibraryW", "WStr", "Msftedit.dll", "Ptr")

    ; IN-LIBRARY PROFILE — centered identity and a full-height document.
    ; Every identity line uses the identical 402px centerline. Category and
    ; difficulty are centered on their own lines, not uneven half-columns.
    ; Requirements have a real label and a separate centered value.
    Gui, Add, Text, % LLARS_ThemeOptions("x615 y197 w1 h563 Disabled BackgroundD7E0EB vHubPreviewDivider hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"D7E0EB")
    Gui, Font, % LLARS_ThemeFont("s16 Bold c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y105 w402 h46 +0x1 +Wrap vHubPreviewName BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s9 Bold c08734E"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y154 w402 h19 +0x1 vHubPreviewSource BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y177 w402 h22 +0x1 vHubPreviewAuthor BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y200 w402 h22 +0x1 vHubPreviewCategory BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c08734E"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y223 w402 h22 +0x1 vHubPreviewDifficultyEasy BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c98530A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y223 w402 h22 +0x1 vHubPreviewDifficultyIntermediate BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold cB83232"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y223 w402 h22 +0x1 vHubPreviewDifficultyHard BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y247 w402 h20 +0x1 vHubPreviewRequiresLabel BackgroundFFFFFF hwndllarsThemeFillHwnd"), REQUIRED CONFIGURATION
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y269 w402 h26 +0x1 +Wrap vHubPreviewConfig BackgroundFFFFFF hwndllarsThemeFillHwnd"),
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y298 w402 h1 Disabled BackgroundDCE4ED vHubPreviewDividerTop hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"DCE4ED")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x621 y306 w126 h35 gHubPreviewOverview vHubPreviewTabOverview, Overview
    Gui, Add, Button, x759 y306 w126 h35 gHubPreviewShowGuide vHubPreviewTabGuide, Setup Checklist
    Gui, Add, Button, x897 y306 w126 h35 gHubPreviewShowInfo vHubPreviewTabInfo, Script Info
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y345 w126 h3 Disabled BackgroundADDE8A vHubPreviewLineOverview hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"ADDE8A")
    Gui, Add, Text, % LLARS_ThemeOptions("x759 y345 w126 h3 Disabled BackgroundADDE8A vHubPreviewLineGuide hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"ADDE8A")
    Gui, Add, Text, % LLARS_ThemeOptions("x897 y345 w126 h3 Disabled BackgroundADDE8A vHubPreviewLineInfo hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"ADDE8A")
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y359 w402 h23 vHubPreviewDescHead BackgroundFFFFFF hwndllarsThemeFillHwnd"), COMPLETE OVERVIEW
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y359 w402 h23 vHubPreviewInfoHead BackgroundFFFFFF hwndllarsThemeFillHwnd"), SCRIPT INFORMATION && SHARING
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    ; An additive action, without changing the existing Info heading/bolding.
    Gui, Font, % LLARS_ThemeFont("s9 Bold c152039"), Segoe UI
    Gui, Add, Button, x906 y356 w117 h27 gHubPersonalNotesOpen vHubPreviewNotes, Personal Notes
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Add, Text, % LLARS_ThemeOptions("x621 y359 w402 h23 vHubPreviewGuideHead BackgroundFFFFFF hwndllarsThemeFillHwnd"), SETUP CHECKLIST
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"FFFFFF")
    ; The main Library is the usual browsing path. Put its configuration
    ; review here rather than only in the separately navigated full Details.
    ; Only one compact action occupies this heading's right edge at a time:
    ; Check Setup on Overview/Checklist, Personal Notes on Info.
    Gui, Font, % LLARS_ThemeFont("s9 Bold c152039"), Segoe UI
    Gui, Add, Button, x855 y356 w168 h27 gHubReadinessCenter vHubPreviewReviewConfig, Check Setup
    Gui, Font, % LLARS_ThemeFont("s10 Bold c40546A"), Segoe UI
    Gui, Font, % LLARS_ThemeFont("s" . (11 + readerDelta) . " Norm c152039"), Segoe UI
    ; One scrollable reader keeps the original Setup text emphasis across tabs.
    LLARS_HubPreviewReaderRich := !!richModule
    if (LLARS_HubPreviewReaderRich)
        Gui, Add, Custom, ClassRICHEDIT50W x621 y385 w402 h379 +0x844 +VScroll vHubPreviewReader hwndLLARS_HubPreviewReaderHwnd
    else
        Gui, Add, Edit, % LLARS_ThemeOptions("x621 y385 w402 h379 ReadOnly +VScroll -WantReturn -E0x200 vHubPreviewReader hwndLLARS_HubPreviewReaderHwnd BackgroundFFFFFF"),
    if (LLARS_HubPreviewReaderRich && readerDelta != 0)
        LLARS_LauncherReaderFormat(LLARS_HubPreviewReaderHwnd, 11 + readerDelta)
    ; Accept full imported instructions in both reader types.
    DllCall("user32\SendMessageW", "Ptr", LLARS_HubPreviewReaderHwnd, "UInt", 0x00C5, "Ptr", 500000, "Ptr", 0)
    Gui, Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, Add, Button, x621 y724 w194 h34 gSelectorExportPackage vHubPreviewExport, Export Script ZIP
    Gui, Add, Button, x829 y724 w194 h34 gSelectorEditManaged vHubPreviewEdit, Edit Imported Script
    ; Only for GitHub imports in My Scripts; no Edit Scripts detour required.
    Gui, Add, Button, x621 y683 w402 h33 gHubPreviewCheckGitHub vHubPreviewCheckGitHub +HwndHubPreviewCheckGitHubHwnd, Check GitHub Updates
    ; The reading surface is independently scrollable. The action row below
    ; remains fixed, and choosing a script never executes it automatically.

    OnMessage(0x0201, "WM_LBUTTONDOWN")
    ; Native hit-testing handles a physical double-click even if ListView
    ; selection/activation notifications are delayed by preview work.
    OnMessage(0x0202, "LLARS_HubLibraryPointerUp")
    OnMessage(0x0203, "LLARS_HubLibraryPointerDoubleClick")
    OnMessage(0x0231, "WM_ENTERSIZEMOVE")
    OnMessage(0x0232, "WM_EXITSIZEMOVE")
    OnMessage(0x007E, "WM_DISPLAYCHANGE")
    LLARS_LauncherApplyListFont(LLARS_LauncherPref("list_delta"))
    startFocus := LLARS_LauncherStartPage()
    if LLARS_SelectorLoadWindowPosition(posX, posY)
        showWhere := "w1040 h824 x" . posX . " y" . posY
    else
        showWhere := "w1040 h824 Center"
    ; Register the themed buttons and synchronous native draw handler while
    ; the window is still hidden. Avoid converting controls on first paint.
    LLARS_VisualAttachStudioPaint(LLARSSelectorHwnd)
    LLARS_VisualStyleControls(LLARSSelectorHwnd)
    launcherWindowTitle := "LLARS Launcher v" . LLARS_GetVersion()
    Gui, Show, %showWhere%, %launcherWindowTitle%
    LLARS_VisualWindow(LLARSSelectorHwnd)
    LLARS_HideUpdateCheckSplash()
    LLARS_VisualMainIcon(LLARSSelectorHwnd, A_ScriptDir)
    LLARS_DpiViewportBind(LLARSSelectorHwnd,"Launcher")
    CheckPOS(LLARSSelectorHwnd)
    LLARS_SelectorSavePosition(LLARSSelectorHwnd)
    LLARS_HubPaintActionButtons()
    LLARS_VisualPaintReady(LLARSSelectorHwnd)
    ; A direct Library startup must render the reader after the first visible
    ; window paint, just like navigation from Home.
    if (LLARS_HubCurrentPage = "Library")
        LLARS_HubPage("Library")
    GuiControl, 1:Focus, %startFocus%
    LLARS_HubPaintRail()
}

LLARS_HubPage(page)
{
    global LLARS_HubCurrentPage, LLARS_HubSelected
    global LLARS_HubPreviewReaderDocument, LLARSTools
    ; Only left-rail pages exist. No script selection or save operation may
    ; create a standalone Script Details/Results page.
    if (page != "Home" && page != "Library" && page != "Settings" && page != "Tools")
        page := "Library"
    global LLARS_LibraryPopulated
    if (page = "Library" && !LLARS_LibraryPopulated)
        LLARS_HubFilter()
    LLARS_HubCurrentPage := page
    if (page = "Library")
    {
        GuiControlGet, chosenLibraryView, 1:, SelectorView
        LLARS_HubLibraryHeading(chosenLibraryView)
        if !LLARS_HubLibraryHighlight(LLARS_HubSelected)
        {
            Gui, 1:ListView, HubLibraryLV
            if (LV_GetCount() > 0)
            {
                LV_Modify(1, "Select Focus")
                LV_GetText(firstItem, 1, 1)
                LLARS_HubSelect(firstItem)
            }
        }
    }
    home := ["HubHomeSurface", "HubHomeTitle", "HubHomeSubtitle"
        , "HubHomeOfficialValue", "HubHomePersonalValue", "HubHomeFavoriteValue"
        , "HubHomeOfficialLabel", "HubHomePersonalLabel", "HubHomeFavoriteLabel"
        , "HubHomeRecentTitle", "HubHomeRecentHint", "HubRecentList", "HubHomeRecentEmpty"
        , "HubHomeFavoritesTitle", "HubHomeFavoritesHint", "HubHomeFavoritesList", "HubHomeFavoritesEmpty"
        , "HubHomeRecentOpen", "HubHomeRecentLibrary", "HubHomeFavoriteOpen", "HubHomeFavoriteLibrary"
        , "HubHomeSafeTitle", "HubHomeSafeDescription", "HubHomeLocalTitle", "HubHomeLocalDescription"]
    library := ["HubLibrarySurface", "HubLibraryTitle", "HubLibrarySubtitle", "SelectorSearch", "HubLibraryClear", "SelectorView", "SelectorCategory", "SelectorDifficulty", "SelectorScriptFamily", "HubLibraryLV", "HubLibraryCount", "HubDifficultyLegendTitle", "HubLibraryLegendEasy", "HubLibraryLegendIntermediate", "HubLibraryLegendHard", "HubLegendMarkerEasy", "HubLegendMarkerIntermediate", "HubLegendMarkerHard", "HubLibraryEmpty", "HubPreviewFavorite", "HubPreviewLaunch", "HubPreviewDivider", "HubPreviewDividerTop", "HubPreviewName", "HubPreviewSource", "HubPreviewCategory", "HubPreviewRequiresLabel", "HubPreviewDifficultyEasy", "HubPreviewDifficultyIntermediate", "HubPreviewDifficultyHard", "HubPreviewAuthor", "HubPreviewTabOverview", "HubPreviewTabGuide", "HubPreviewTabInfo", "HubPreviewLineOverview", "HubPreviewLineGuide", "HubPreviewLineInfo", "HubPreviewDescHead", "HubPreviewGuideHead", "HubPreviewInfoHead", "HubPreviewExport", "HubPreviewEdit", "HubPreviewCheckGitHub", "HubPreviewNotes", "HubPreviewReviewConfig", "HubPreviewReader", "HubPreviewConfig"]
    tools := ["HubToolsTitle", "HubToolsIntro", "HubToolsCount", "HubToolsFilterLabel", "HubToolsSearch", "HubToolsClear", "HubToolsTypeFilter", "HubToolsLV", "HubToolsEmpty", "HubToolsName", "HubToolsType", "HubToolsStatus", "HubToolsPathLabel", "HubToolsPath", "HubToolsTabOverview", "HubToolsTabInstructions", "HubToolsTabFileInfo", "HubToolsTabLineOverview", "HubToolsTabLineInstructions", "HubToolsTabLineFileInfo", "HubToolsHeading", "HubToolsReader", "HubToolsEdit", "HubToolsOpenFolder", "HubToolsCopyPath", "HubToolsLaunch", "HubToolsDivider"]

    for _, item in home
    {
        if (page = "Home")
            GuiControl, 1:Show, %item%
        else
            GuiControl, 1:Hide, %item%
    }
    if (page = "Home")
        LLARS_HubRecentRefresh()
    for _, item in library
    {
        if (page = "Library")
            GuiControl, 1:Show, %item%
        else
            GuiControl, 1:Hide, %item%
    }
    for _, item in tools
    {
        if (page = "Tools")
            GuiControl, 1:Show, %item%
        else
            GuiControl, 1:Hide, %item%
    }
    LLARS_HubSettingsRender(page="Settings")
    LLARS_HubNavigationUpdate()
    LLARS_HubRefreshButtons()
    LLARS_HubPaintActionButtons()
    if (page = "Tools")
        LLARS_HubToolsRefresh()
    if (page = "Library")
    {
        ; Rebind the reader after the final page paint.
        LLARS_HubPreviewReaderDocument := ""
        LLARS_HubPreviewUpdate()
    }
}

LLARS_HubSettingsGroups()
{
    static groups := ""
    if !IsObject(groups)
        groups := [ {Title:"Script setup", Items:[{Control:"HubSettingsConfigStudioButton",Hint:"Check setup, use Needs attention to find issues, and recover saved configurations."}
            , {Control:"HubSettingsWorkspaceButton",Hint:"Organize saved settings for each device, resolution or DPI layout."}
            , {Control:"HubSettingsInsightsButton",Hint:"Open individual saved run reports and compare session measurements."}
            , {Control:"HubSettingsStatsButton",Hint:"Explore your total usage, completed runs, active time and trends across saved history."}
            , {Control:"HubSettingsHotkeysButton",Hint:"Set shared start, pause, resume and exit shortcuts."}
            , {Control:"HubSettingsConfigButton",Hint:"Manage optional timed logout and random sleep."}]}
        , {Title:"App and input", Items:[{Control:"HubSettingsAppearance",Hint:"Choose a theme, header artwork and reading text sizes."}
            , {Control:"HubSettingsPreferencesButton",Hint:"Set startup page, remembered filters and window behavior."}
            , {Control:"HubSettingsInputButton",Hint:"Inspect and configure the supported input backend."}
            , {Control:"HubSettingsTargetingWideButton",Hint:"Choose the application window used by scripts."}
            , {Control:"HubMotionButton",Hint:"Preview and compare movement profiles and adjust settings."}]}
        , {Title:"Maintenance", Items:[{Control:"HubSettingsBackupButton",Hint:"Protect your preferences, script configurations and notes."}
            , {Control:"HubSettingsVerifyButton",Hint:"Check the installation for missing or unreadable required files."}
            , {Control:"HubSettingsUpdateButton",Hint:"Check releases, verify a ZIP, back up saved data and install into a separate folder."}
            , {Control:"HubSettingsHealthButton",Hint:"Review local health findings, input readiness and a private support report."}
            , {Control:"HubSettingsFolderButton",Hint:"Open the current LLARS installation in File Explorer."}
            , {Control:"HubSettingsResetButton",Hint:"Restore selected preference groups without deleting script data."}]}
        , {Title:"Help and about", Items:[{Control:"HubSettingsHelpCardButton",Hint:"Learn LLARS, find setup walkthroughs and troubleshoot problems."}
            , {Control:"HubSettingsDiscordButton",Hint:"Visit the community for questions, discussion and support."}
            , {Control:"HubSettingsHistoryButton",Hint:"Read how the project developed from its early scripts."}
            , {Control:"HubSettingsLicenseButton",Hint:"Read the project's open-source license."}
            , {Control:"HubSettingsSystemButton",Hint:"Review your installation and local diagnostic information."}
            , {Control:"HubSettingsWizardButton",Hint:"Follow a guided first-time setup and resume where you left off."}]}]
    return groups
}

LLARS_HubSettingsRender(visible := true)
{
    global LLARS_HubSettingsSection
    groups := LLARS_HubSettingsGroups()
    if (!groups.HasKey(LLARS_HubSettingsSection))
        LLARS_HubSettingsSection := 1
    shared := ["HubSettingsSurface","HubSettingsTitle","HubSettingsIntro","HubSettingsLine","HubSettingsHelpCenterButton"
        ,"HubSettingsAboutPanel","HubSettingsAboutBorder","HubSettingsAboutTop","HubSettingsAboutDivider","HubSettingsAboutTitle"
        ,"HubSettingsAboutAccent","HubSettingsAboutText","HubSettingsAboutText2","HubSettingsAboutLine3","HubSettingsAboutLine4"]
    command := visible ? "1:Show" : "1:Hide"
    for _, control in shared
        GuiControl, %command%, %control%
    ; Hide every action before displaying the active category's actions in
    ; those same positions. Hidden buttons are also excluded from Tab order.
    for groupIndex, group in groups
    {
        tab := "HubSettingsTab" . groupIndex
        GuiControl, %command%, %tab%
        if visible
        {
            GuiControlGet, hwnd, 1:Hwnd, %tab%
            LLARS_VisualRegisterButton(hwnd,group.Title,true)
            LLARS_VisualSetButtonActive(hwnd,groupIndex=LLARS_HubSettingsSection)
            DllCall("user32\RedrawWindow","Ptr",hwnd,"Ptr",0,"Ptr",0,"UInt",0x105)
        }
        for _, entry in group.Items
            GuiControl, 1:Hide, % entry.Control
    }
    entries := groups[LLARS_HubSettingsSection].Items
    Loop, 6
    {
        backdrop := "HubSettingsCard" . A_Index, hint := "HubSettingsHint" . A_Index
        slotVisible := visible && entries.HasKey(A_Index)
        slotCommand := slotVisible ? "1:Show" : "1:Hide"
        GuiControl, %slotCommand%, %backdrop%
        if !slotVisible
            GuiControl, 1:Hide, %hint%
        if slotVisible
        {
            entry := entries[A_Index]
            GuiControl, 1:, %hint%, % entry.Hint
            GuiControl, 1:Show, %hint%
            GuiControl, 1:Show, % entry.Control
        }
    }
}

; Register only opted-in launcher actions on their actual visible HWNDs.
; This is called after the GUI is shown and after page transitions, because
; some Windows themes defer drawing hidden owner-drawn controls until show.
LLARS_HubPaintActionButtons()
{
    global LLARSSelectorCloseHwnd
    ; Repaint the danger action and explicitly styled page actions.
    if (LLARSSelectorCloseHwnd && DllCall("user32\IsWindow", "Ptr", LLARSSelectorCloseHwnd))
    {
        LLARS_VisualRegisterButton(LLARSSelectorCloseHwnd, "Exit LLARS", true)
        if (DllCall("user32\IsWindowVisible", "Ptr", LLARSSelectorCloseHwnd))
            DllCall("user32\RedrawWindow", "Ptr", LLARSSelectorCloseHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x105)
    }
    for _, control in ["HubSettingsHelpCenterButton", "HubPreviewLaunch", "HubHomeRecentOpen", "HubHomeFavoriteOpen"]
    {
        GuiControlGet, target, 1:Hwnd, %control%
        if (!target || !DllCall("user32\IsWindow", "Ptr", target))
            continue
        caption := (control = "HubSettingsHelpCenterButton") ? "Help Center" : "Open Script / Setup"
        LLARS_VisualRegisterButton(target, caption, true)
        if (DllCall("user32\IsWindowVisible", "Ptr", target))
            DllCall("user32\RedrawWindow", "Ptr", target, "Ptr", 0, "Ptr", 0, "UInt", 0x105)
    }
}

; Tools share the Launcher page, not a second My Tools window. Data is read
; from the Local AppData Tools & Apps.ini file and not mixed with AHK scripts.
LLARS_HubToolsOpen(pick := 0)
{
    global LLARS_HubToolsSelected, LLARS_HubToolsTab
    LLARS_HubToolsTab := 1
    if (pick > 0)
    {
        LLARS_HubToolsSelected := pick
        ; A newly saved or edited registration must not be hidden by an old filter.
        GuiControl, 1:, HubToolsSearch,
        GuiControl, 1:Choose, HubToolsTypeFilter, 1
    }
    LLARS_HubPage("Tools")
}

LLARS_HubToolsFilterCategory(path)
{
    ext := LLARS_ToolsExtension(path)
    if (ext = "exe" || ext = "lnk" || ext = "msi" || ext = "bat" || ext = "cmd")
        return "Applications"
    if (ext = "py" || ext = "pyw" || ext = "ps1" || ext = "jar" || ext = "vbs" || ext = "js")
        return "Scripts"
    if ext in pdf,txt,doc,docx,rtf,odt,xls,xlsx,ppt,pptx,csv,md
        return "Documents"
    if ext in png,jpg,jpeg,gif,bmp,webp,tif,tiff,ico,svg
        return "Images"
    return "Other Files"
}

; Sorting operates on the registry indices, never on visible row positions.
; Equal values fall back to Name then original index for stable behavior.
LLARS_HubToolsCompare(leftIndex, rightIndex)
{
    global LLARSTools, LLARS_HubToolsSortColumn, LLARS_HubToolsSortDescending
    left := LLARSTools[leftIndex], right := LLARSTools[rightIndex]
    column := LLARS_HubToolsSortColumn
    if (column = 2)
    {
        a := LLARS_ToolsExtension(left.Path), b := LLARS_ToolsExtension(right.Path)
    }
    else if (column = 3)
    {
        a := LLARS_ToolsValidPath(left.Path) ? "Found" : (LLARS_PersonalToolCopy(left.Path) != "" ? "Saved" : "Missing")
        b := LLARS_ToolsValidPath(right.Path) ? "Found" : (LLARS_PersonalToolCopy(right.Path) != "" ? "Saved" : "Missing")
    }
    else
        a := left.Name, b := right.Name
    ; Native Windows Unicode compare: compatible with AutoHotkey v1.1.
    diff := DllCall("Kernel32\lstrcmpiW", "WStr", a, "WStr", b, "Int")
    if (diff = 0)
        diff := DllCall("Kernel32\lstrcmpiW", "WStr", left.Name, "WStr", right.Name, "Int")
    if (diff = 0)
        diff := (leftIndex < rightIndex) ? -1 : (leftIndex > rightIndex ? 1 : 0)
    return LLARS_HubToolsSortDescending ? -diff : diff
}

LLARS_HubToolsSortClick(column)
{
    global LLARS_HubToolsSortColumn, LLARS_HubToolsSortDescending
    if (column < 1 || column > 3)
        return
    LLARS_HubToolsSortDescending := (LLARS_HubToolsSortColumn = column) ? !LLARS_HubToolsSortDescending : false
    LLARS_HubToolsSortColumn := column
    LLARS_HubToolsRefresh()
}

LLARS_HubToolsRefresh(pick := 0)
{
    global LLARSTools, LLARS_HubToolsSelected, LLARS_HubToolsTab, LLARS_HubCurrentPage
    global LLARS_HubToolsRowMap, LLARS_HubToolsUpdating, LLARS_HubToolsSortColumn, LLARS_HubToolsSortDescending
    registryOK := LLARS_ToolsLoad()
    count := LLARSTools.Length()
    GuiControlGet, query, 1:, HubToolsSearch
    query := Trim(query)
    StringLower, query, query
    GuiControlGet, category, 1:, HubToolsTypeFilter
    if (category = "")
        category := "All Types"
    LLARS_HubToolsUpdating := true
    LLARS_HubToolsRowMap := []
    Gui, 1:Default
    Gui, 1:ListView, HubToolsLV
    LV_Delete()
    visibleIndices := []
    for index, tool in LLARSTools
    {
        searchable := tool.Name . " " . tool.Path . " " . tool.Description . " " . tool.Instructions
        StringLower, searchable, searchable
        if (query != "" && !InStr(searchable, query))
            continue
        if (category != "All Types" && LLARS_HubToolsFilterCategory(tool.Path) != category)
            continue
        ; Bounded to the 100 saved registrations. A stable insertion sort
        ; avoids ListView auto-sort invalidating the index map.
        position := visibleIndices.Length() + 1
        while (position > 1 && LLARS_HubToolsCompare(index, visibleIndices[position-1]) < 0)
        {
            visibleIndices[position] := visibleIndices[position-1]
            position--
        }
        visibleIndices[position] := index
    }
    for _, index in visibleIndices
    {
        tool := LLARSTools[index]
        ext := LLARS_ToolsExtension(tool.Path)
        StringUpper, ext, ext
        available := LLARS_ToolsValidPath(tool.Path) ? "Found" : (LLARS_PersonalToolCopy(tool.Path) != "" ? "Saved" : "Missing")
        row := LV_Add("", tool.Name, ext, available)
        if (row)
            LLARS_HubToolsRowMap.Push(index)
    }
    LV_ModifyCol(1, 256)
    LV_ModifyCol(2, 79)
    LV_ModifyCol(3, 69)
    if (pick > 0)
        LLARS_HubToolsSelected := pick
    selectedRow := 0
    for rowIndex, actualIndex in LLARS_HubToolsRowMap
        if (actualIndex = LLARS_HubToolsSelected)
            selectedRow := rowIndex
    if (!selectedRow && LLARS_HubToolsRowMap.Length())
    {
        selectedRow := 1
        LLARS_HubToolsSelected := LLARS_HubToolsRowMap[1]
    }
    if (!selectedRow)
        LLARS_HubToolsSelected := 0
    if (selectedRow)
        LV_Modify(selectedRow, "Select Focus Vis")
    visible := LLARS_HubToolsRowMap.Length()
    LLARS_HubToolsUpdating := false
    heading := "REGISTERED TOOLS  ·  " . count
    if (query != "" || category != "All Types")
        heading .= "  (showing " . visible . ")"
    heading .= "    ·    Sort: " . (LLARS_HubToolsSortColumn = 1 ? "Name" : (LLARS_HubToolsSortColumn = 2 ? "Type" : "Status")) . (LLARS_HubToolsSortDescending ? " ↓" : " ↑")
    GuiControl, 1:, HubToolsCount, %heading%
    if (!visible)
    {
        message := !registryOK ? "Tool registry could not be read. Existing registrations were kept. See Help Center > My Tools troubleshooting."
            : count ? "No matching tools. Clear the search or choose All Types." : "No tools yet. Choose Add a Tool on the left to register your first file."
        GuiControl, 1:, HubToolsEmpty, %message%
    }
    if (LLARS_HubCurrentPage = "Tools" && !visible)
        GuiControl, 1:Show, HubToolsEmpty
    else
        GuiControl, 1:Hide, HubToolsEmpty
    if (!LLARS_HubToolsTab)
        LLARS_HubToolsTab := 1
    LLARS_HubToolsShowSelected()
}

; A filtered ListView row is not necessarily the saved registry index.
LLARS_HubToolsSelectVisibleRow(row)
{
    global LLARS_HubToolsRowMap, LLARS_HubToolsSelected, LLARS_HubToolsTab
    if (!IsObject(LLARS_HubToolsRowMap) || row < 1 || row > LLARS_HubToolsRowMap.Length())
        return
    LLARS_HubToolsSelected := LLARS_HubToolsRowMap[row]
    LLARS_HubToolsTab := 1
    LLARS_HubToolsShowSelected()
}

LLARS_HubToolsCopyPath()
{
    global LLARSTools, LLARS_HubToolsSelected
    if (!IsObject(LLARSTools) || LLARS_HubToolsSelected < 1 || LLARS_HubToolsSelected > LLARSTools.Length())
        return false
    Clipboard := LLARSTools[LLARS_HubToolsSelected].Path
    GuiControl, 1:, HubToolsStatus, File location copied to clipboard
    return true
}

LLARS_HubToolsShowSelected()
{
    global LLARSTools, LLARS_HubToolsSelected, LLARS_HubToolsTab
    if (!IsObject(LLARSTools) || LLARS_HubToolsSelected < 1 || LLARS_HubToolsSelected > LLARSTools.Length())
    {
        for _, control in ["HubToolsTabLineOverview", "HubToolsTabLineInstructions", "HubToolsTabLineFileInfo"]
            GuiControl, 1:Hide, %control%
        GuiControl, 1:, HubToolsHeading, TOOL OVERVIEW
        GuiControl, 1:, HubToolsName, No tools registered
        GuiControl, 1:, HubToolsType,
        GuiControl, 1:, HubToolsStatus,
        GuiControl, 1:, HubToolsPath,
        GuiControl, 1:, HubToolsReader, % (IsObject(LLARSTools) && LLARSTools.Length() ? "No matching tool selected. Clear the search to choose a registered tool." : "Add a Tool from the left sidebar to register a program or file. Nothing is automatically opened.")
        for _, control in ["HubToolsLaunch", "HubToolsEdit", "HubToolsOpenFolder", "HubToolsCopyPath"]
            GuiControl, 1:Disable, %control%
        return
    }
    tool := LLARSTools[LLARS_HubToolsSelected]
    for _, control in ["HubToolsLaunch", "HubToolsEdit", "HubToolsOpenFolder", "HubToolsCopyPath"]
        GuiControl, 1:Enable, %control%
    ext := LLARS_ToolsExtension(tool.Path)
    StringUpper, ext, ext
    GuiControl, 1:, HubToolsName, % tool.Name
    GuiControl, 1:, HubToolsType, % "File type: " . ext
    GuiControl, 1:, HubToolsStatus, % (LLARS_ToolsValidPath(tool.Path) ? "File found - runtime/association not checked" : (LLARS_PersonalToolCopy(tool.Path) != "" ? "Original missing - saved copy available" : "File missing - use Edit Tools to update the path"))
    GuiControl, 1:, HubToolsPath, % tool.Path
    LLARS_HubToolsTabSwitch(LLARS_HubToolsTab)
}

LLARS_HubToolsTabSwitch(tab)
{
    global LLARSTools, LLARS_HubToolsSelected, LLARS_HubToolsTab, LLARS_HubCurrentPage
    LLARS_HubToolsTab := (tab >= 1 && tab <= 3) ? tab : 1
    for _, control in ["HubToolsTabLineOverview", "HubToolsTabLineInstructions", "HubToolsTabLineFileInfo"]
        GuiControl, 1:Hide, %control%
    lines := ["HubToolsTabLineOverview", "HubToolsTabLineInstructions", "HubToolsTabLineFileInfo"]
    selectedLine := lines[LLARS_HubToolsTab]
    if (LLARS_HubCurrentPage = "Tools" && IsObject(LLARSTools) && LLARS_HubToolsSelected > 0 && LLARS_HubToolsSelected <= LLARSTools.Length())
        GuiControl, 1:Show, %selectedLine%
    headings := ["TOOL OVERVIEW", "SETUP AND USAGE INSTRUCTIONS", "REGISTERED FILE INFORMATION"]
    heading := headings[LLARS_HubToolsTab]
    GuiControl, 1:, HubToolsHeading, %heading%
    if (!IsObject(LLARSTools) || LLARS_HubToolsSelected < 1 || LLARS_HubToolsSelected > LLARSTools.Length())
        return
    tool := LLARSTools[LLARS_HubToolsSelected]
    if (LLARS_HubToolsTab = 1)
        info := (tool.Description != "") ? tool.Description : "No description yet. Choose Edit Tool to explain what this program or file does."
    else if (LLARS_HubToolsTab = 2)
        info := (tool.Instructions != "") ? tool.Instructions : "No instructions have been added yet.`r`n`r`nChoose Edit Tool to document installation requirements, file associations and usage steps."
    else
    {
        registeredPath := tool.Path
        SplitPath, registeredPath, fileName, dir, ext
        info := "Registered name: " . tool.Name . "`r`nFile name: " . fileName
        info .= "`r`nExtension: " . (ext = "" ? "(none)" : ext)
        info .= "`r`nCategory: " . LLARS_HubToolsFilterCategory(tool.Path)
        info .= "`r`nAvailability: " . (LLARS_ToolsValidPath(tool.Path) ? "Path exists" : "File not found")
        info .= "`r`nDirectory: " . dir
        if (tool.PreviousPath != "")
            info .= "`r`nPrevious registered path: " . tool.PreviousPath
        info .= "`r`n`r`nSaved local copy: " . (LLARS_PersonalToolCopy(tool.Path) != "" ? "Available (verified before opening)" : "Not available yet") . "`r`nOnly the selected file is protected; installed programs may require other files or runtimes."
    }
    GuiControl, 1:, HubToolsReader, %info%
    GuiControlGet, readerHwnd, 1:Hwnd, HubToolsReader
    if (readerHwnd)
    {
        DllCall("SendMessageW", "Ptr", readerHwnd, "UInt", 0xB1, "Ptr", 0, "Ptr", 0)
        DllCall("SendMessageW", "Ptr", readerHwnd, "UInt", 0x115, "Ptr", 6, "Ptr", 0)
    }
}

LLARS_HubRefreshButtons()
{
    global LLARSSelectorHwnd
    if (LLARSSelectorHwnd && DllCall("user32\IsWindowVisible", "Ptr", LLARSSelectorHwnd))
    {
        ; Native buttons keep their captions when pages are hidden/shown.
        ; A redraw is still useful for non-button header and detail controls.
        LLARS_VisualPaintReady(LLARSSelectorHwnd)
        LLARS_HubPaintRail()
    }
}

LLARS_HubPaintRail()
{
    global LLARS_HubRailControls, LLARSSelectorHwnd
    if (!IsObject(LLARS_HubRailControls) || !LLARSSelectorHwnd || !DllCall("user32\IsWindowVisible","Ptr",LLARSSelectorHwnd))
        return
    ; Repaint the actual foreground controls after the parent's full paint.
    ; This includes category labels/dividers, not only owner-drawn buttons.
    for _, control in LLARS_HubRailControls
        if (DllCall("user32\IsWindow","Ptr",control)
            && DllCall("user32\GetParent","Ptr",control,"Ptr")=LLARSSelectorHwnd
            && DllCall("user32\IsWindowVisible","Ptr",control))
            DllCall("user32\RedrawWindow","Ptr",control,"Ptr",0,"Ptr",0,"UInt",0x105)
}

LLARS_HubNavigationUpdate()
{
    global LLARS_HubCurrentPage
    page := LLARS_HubCurrentPage
    ; Navigation is always a real button. The filled accent role makes the
    ; current destination obvious even when Windows changes its theme.
    GuiControlGet, currentView, 1:, SelectorView
    activeNav := page = "Tools" ? "MyTools" : (page = "Home" ? "Home" : (page = "Settings" ? "Settings" : (currentView = "Favorites" ? "Favorites" : (currentView = "My Scripts" ? "MyScripts" : "Library"))))
    for name, label in {Home:"Home", Library:"Script Library", Favorites:"Favorites", MyScripts:"My Scripts", MyTools:"My Tools", Settings:"Settings"}
    {
        control := "HubNav" . name
        accent := "HubRail" . name
        border := "HubNavBorder" . name
        GuiControl, 1:, %control%, %label%
        GuiControlGet, navHwnd, 1:Hwnd, %control%
        LLARS_VisualRegisterButton(navHwnd, label, true)
        LLARS_VisualSetButtonActive(navHwnd, name = activeNav)
        ; Classic uses the separate navigation indicator. Other themes use
        ; the owner-drawn active fill and its integrated focus outline.
        if (name = activeNav && !LLARS_ThemeEnabled())
        {
            GuiControl, 1:Show, %accent%
            GuiControl, 1:Show, %border%
        }
        else
        {
            GuiControl, 1:Hide, %accent%
            GuiControl, 1:Hide, %border%
        }
    }
    LLARS_HubPaintRail()
}

LLARS_HubRecentRefresh()
{
    global LLARS_SelectorRecent, ScriptTotal, LLARS_SelectorFavorites, LLARS_SelectorRegistry
    global LLARS_HubCurrentPage
    recent := ""
    favorites := ""
    favoriteCount := 0
    recentCount := 0
    ; Keep history truthful: do not silently substitute an Easy-script catalog.
    for _, name in StrSplit(LLARS_SelectorRecent, "|")
    {
        if (name != "" && IsObject(LLARS_SelectorGetRecord(name)))
        {
            recent .= (recent = "" ? "" : "|") . name
            recentCount++
        }
    }
    for _, name in StrSplit(LLARS_SelectorFavorites, "|")
    {
        if (name != "" && IsObject(LLARS_SelectorGetRecord(name)))
        {
            favorites .= (favorites = "" ? "" : "|") . name
            favoriteCount++
        }
    }
    ; Keep a valid selected entry when preferences refresh. The first item
    ; is selected by default so the adjacent contextual actions have a clear target.
    GuiControlGet, priorRecent, 1:, HubRecentList
    GuiControlGet, priorFavorite, 1:, HubHomeFavoritesList
    GuiControl, 1:, HubRecentList, % "|" . (recentCount ? recent : "")
    GuiControl, 1:, HubHomeFavoritesList, % "|" . (favoriteCount ? favorites : "")
    if (recentCount)
    {
        if (priorRecent != "" && LLARS_SelectorListContains(recent, priorRecent))
            GuiControl, 1:ChooseString, HubRecentList, %priorRecent%
        else
            GuiControl, 1:Choose, HubRecentList, 1
    }
    if (favoriteCount)
    {
        if (priorFavorite != "" && LLARS_SelectorListContains(favorites, priorFavorite))
            GuiControl, 1:ChooseString, HubHomeFavoritesList, %priorFavorite%
        else
            GuiControl, 1:Choose, HubHomeFavoritesList, 1
    }
    GuiControl, 1:, HubHomeRecentHint, % recentCount ? "Double-click to open, or select for Library." : "Pick up where you left off."
    GuiControl, 1:, HubHomeFavoritesHint, % favoriteCount ? "Double-click to open, or select for Library." : "Keep your most-used scripts close."
    officialCount := 0
    personalCount := 0
    ; Iterate the actual registry: imported/community scripts can be added or
    ; removed at runtime, and authorship claims never determine official status.
    if (IsObject(LLARS_SelectorRegistry) && IsObject(LLARS_SelectorRegistry.Entries))
    {
        for _, record in LLARS_SelectorRegistry.Entries
        {
            if (LLARS_HubOfficial(record))
                officialCount++
            else
                personalCount++
        }
    }
    GuiControl, 1:, HubHomeOfficialValue, %officialCount%
    GuiControl, 1:, HubHomePersonalValue, %personalCount%
    GuiControl, 1:, HubHomeFavoriteValue, %favoriteCount%
    ; Empty states are meaningful prose, not oversized empty ListBox frames.
    ; Only the actual Home page may reveal Home actions. Avoid overlaying
    ; Library if Favorites or Recent are updated while another page is open.
    if (LLARS_HubCurrentPage = "Home")
    {
        for _, control in ["HubRecentList", "HubHomeRecentOpen", "HubHomeRecentLibrary"]
            LLARS_HubHomeSetVisible(control, recentCount > 0)
        for _, control in ["HubHomeFavoritesList", "HubHomeFavoriteOpen", "HubHomeFavoriteLibrary"]
            LLARS_HubHomeSetVisible(control, favoriteCount > 0)
        LLARS_HubHomeSetVisible("HubHomeRecentEmpty", recentCount = 0)
        LLARS_HubHomeSetVisible("HubHomeFavoritesEmpty", favoriteCount = 0)
    }
}

LLARS_HubHomeSetVisible(control, show)
{
    if (show)
        GuiControl, 1:Show, %control%
    else
        GuiControl, 1:Hide, %control%
}

; Home shortcuts use the same selection and launch checks as the Library.
LLARS_HubHomeSelect(source, clickedRow := 0)
{
    control := (source = "Recent") ? "HubRecentList" : "HubHomeFavoritesList"
    ; A ListBox double-click supplies the clicked 1-based row in A_EventInfo.
    ; Align the control's selection before resolving the existing launch path.
    if (clickedRow > 0)
        GuiControl, 1:Choose, %control%, %clickedRow%
    GuiControlGet, selectedName, 1:, %control%
    if (selectedName = "" || !IsObject(LLARS_SelectorGetRecord(selectedName)))
        return false
    return LLARS_HubSelect(selectedName)
}

LLARS_HubHomeViewInLibrary(source)
{
    global LLARS_HubSelected
    if !LLARS_HubHomeSelect(source)
        return false
    ; A previous hidden filter must never conceal the user's chosen script.
    GuiControl, 1:, SelectorSearch,
    GuiControl, 1:ChooseString, SelectorView, All Scripts
    GuiControl, 1:ChooseString, SelectorCategory, All Categories
    GuiControl, 1:ChooseString, SelectorDifficulty, All Difficulties
    GuiControl, 1:ChooseString, SelectorScriptFamily, All Types
    LLARS_HubFilter()
    LLARS_HubPage("Library")
    LLARS_HubLibraryHighlight(LLARS_HubSelected)
    return true
}

; Quick-filter links are ordinary AHK v1 Picture/Text g-label controls.
; They reuse the canonical filter and retain the current Favorites/My Scripts view.
LLARS_HubQuickDifficulty(rank)
{
    if (rank != "Easy" && rank != "Intermediate" && rank != "Hard")
        return
    GuiControlGet, current, 1:, SelectorDifficulty
    shown := rank = "Intermediate" ? "Medium" : rank
    chosen := current = shown ? "All Difficulties" : shown
    GuiControl, 1:ChooseString, SelectorDifficulty, %chosen%
    LLARS_HubFilter()
}

; Each Library-derived page keeps the same layout, page heading and type scale.
; Only its source/filter context changes. This avoids duplicate screens drifting
; apart in design or hiding the complete inline instructions.
LLARS_HubLibraryHeading(view)
{
    global LLARS_GuideBrowsing
    if (view = "Favorites")
    {
        heading := "Favorites"
        subtitle := "Saved scripts, with instructions ready when you need them."
    }
    else if (view = "My Scripts")
    {
        heading := "My Scripts"
        subtitle := "Review, manage and share scripts you've added to LLARS."
    }
    else if (view = "Official LLARS")
    {
        heading := "Official LLARS"
        subtitle := "Browse official scripts and review their complete instructions."
    }
    else if (view = "Community")
    {
        heading := "Community Scripts"
        subtitle := "Explore scripts you've created or imported from other users."
    }
    else if (view = "Recent")
    {
        heading := "Recently Viewed"
        subtitle := "Return to scripts you've already explored."
    }
    else if (view = "Imported")
    {
        heading := "Imported Scripts"
        subtitle := "Review scripts brought into this LLARS installation."
    }
    else if (view = "With Notes")
    {
        heading := "Scripts with Notes"
        subtitle := "Find scripts for which you have saved private notes."
    }
    else
    {
        heading := "Script Library"
        subtitle := "Browse scripts and read their complete instructions."
    }
    GuiControl, 1:, HubLibraryTitle, %heading%
    if LLARS_GuideBrowsing
        subtitle := "Read a script guide. Choose Return to wizard when ready."
    GuiControl, 1:, HubLibrarySubtitle, %subtitle%
}

; A title query must start at a script-name word boundary. Consecutive
; words are matched as a phrase; arbitrary interior substrings (including
; metadata and category descriptions) never qualify as Library results.
LLARS_HubScriptNameMatches(name, query)
{
    normalizedName := Trim(RegExReplace(name, "[^[:alnum:]]+", " "))
    normalizedQuery := Trim(RegExReplace(query, "[^[:alnum:]]+", " "))
    if (normalizedQuery = "")
        return 0
    if (InStr(normalizedName, normalizedQuery, false) = 1)
        return 1
    if (InStr(" " . normalizedName, " " . normalizedQuery, false))
        return 2
    return 0
}

LLARS_HubFilter()
{
    global LLARS_SelectorRegistry, LLARS_SelectorFavorites, LLARS_SelectorRecent
    global LLARS_SelectorFilteredCount, LLARS_SelectorVisibleList, ScriptTotal, LLARS_HubSelected, LLARS_HubCurrentPage
    global LLARS_HubSortByDifficulty, LLARS_HubSortDescending, LLARS_HubSortBySource, LLARS_HubSortSourceUsersFirst
    GuiControlGet, q, 1:, SelectorSearch
    GuiControlGet, view, 1:, SelectorView
    LLARS_HubLibraryHeading(view)
    GuiControlGet, category, 1:, SelectorCategory
    GuiControlGet, difficulty, 1:, SelectorDifficulty
    GuiControlGet, family, 1:, SelectorScriptFamily
    q := Trim(q)
    displayList := []
    names := []
    for _, rec in LLARS_SelectorRegistry.Entries
    {
        if (view = "Official LLARS" && !LLARS_HubOfficial(rec))
            continue
        if (view = "Community" && LLARS_HubOfficial(rec))
            continue
        if (view = "Favorites" && !LLARS_SelectorListContains(LLARS_SelectorFavorites, rec.Name))
            continue
        if (view = "Recent" && !LLARS_SelectorListContains(LLARS_SelectorRecent, rec.Name))
            continue
        if (view = "My Scripts" && !LLARS_PackageShareable(rec))
            continue
        if (view = "Imported" && !LLARS_ImportIsManaged(rec))
            continue
        if (view = "With Notes" && !FileExist(LLARS_HubPersonalNotesPath(rec)))
            continue
        if (category != "" && category != "All Categories" && rec.Category != category)
            continue
        if (difficulty != "" && difficulty != "All Difficulties" && LLARS_HubDifficultyLabel(rec.Difficulty) != difficulty)
            continue
        if (family = "Standard" && rec.ScriptFamily != "Normal")
            continue
        if (family = "MES" && rec.ScriptFamily != "Menu Entry Swapper")
            continue
        ; Match script NAME words/phrases, never interior-of-word fragments.
        ; Prevent unrelated matches while a user types a title.
        if (q != "" && !LLARS_HubScriptNameMatches(rec.Name, q))
            continue
        names.Push(rec.Name)
    }
    if (view = "Recent")
    {
        for _, name in StrSplit(LLARS_SelectorRecent, "|")
            if (name != "" && IsObject(LLARS_SelectorGetRecord(name)))
                for _, match in names
                    if (match = name)
                        displayList.Push(name)
    }
    else
    {
        listString := ""
        for _, name in names
            listString .= (listString = "" ? "" : "|") . name
        Sort, listString, D|
        for _, name in StrSplit(listString, "|")
            if (name != "")
                displayList.Push(name)
    }
    ; Name-prefix matches first, then contiguous word-start phrase matches.
    if (q != "" && view != "Recent")
    {
        ranked := []
        for _, name in displayList
            if (LLARS_HubScriptNameMatches(name, q) = 1)
                ranked.Push(name)
        for _, name in displayList
            if (LLARS_HubScriptNameMatches(name, q) = 2)
                ranked.Push(name)
        displayList := ranked
    }
    ; ListView column-click sorting is explicit: setup is a semantic rank,
    ; not lexical sorting of the labels Easy/Intermediate/Hard.
    if (LLARS_HubSortByDifficulty)
    {
        ranked := []
        ranks := LLARS_HubSortDescending ? ["Hard", "Intermediate", "Easy", "Unknown"] : ["Easy", "Intermediate", "Hard", "Unknown"]
        for _, rankName in ranks
        {
            for _, itemName in displayList
            {
                itemRec := LLARS_SelectorGetRecord(itemName)
                if (IsObject(itemRec) && LLARS_HubDifficultyCanonical(itemRec.Difficulty) = rankName)
                    ranked.Push(itemName)
            }
        }
        displayList := ranked
    }
    ; Source sorting preserves the current order inside Official and User groups.
    ; It reuses the existing ListView Source header, with no additional controls.
    if (LLARS_HubSortBySource)
    {
        sorted := []
        for _, wantOfficial in (LLARS_HubSortSourceUsersFirst ? [false, true] : [true, false])
        {
            for _, itemName in displayList
            {
                itemRec := LLARS_SelectorGetRecord(itemName)
                if (IsObject(itemRec) && (LLARS_HubOfficial(itemRec) = wantOfficial))
                    sorted.Push(itemName)
            }
        }
        displayList := sorted
    }
    global LLARS_LibraryPopulated
    LLARS_LibraryPopulated := true
    Gui, 1:ListView, HubLibraryLV
    LV_Delete()
    LLARS_SelectorVisibleList := ""
    count := 0
    for _, name in displayList
    {
        rec := LLARS_SelectorGetRecord(name)
        if !IsObject(rec)
            continue
        rank := LLARS_HubDifficultyCanonical(rec.Difficulty)
        color := rank = "Easy" ? 1 : (rank = "Intermediate" ? 2 : (rank = "Hard" ? 3 : 0))
        ; The readable text is authoritative; the E/M/H color icon is an
        ; additional at-a-glance cue, NOT a replacement for difficulty text.
        setupLabel := LLARS_HubDifficultyLabel(rec.Difficulty)
        LV_Add(color ? "Icon" . color : "", rec.Name, setupLabel, LLARS_HubSourceLabel(rec))
        LLARS_SelectorVisibleList .= (LLARS_SelectorVisibleList = "" ? "" : "|") . name
        count++
    }
    LLARS_SelectorFilteredCount := count
    GuiControl, 1:, HubLibraryCount, % "Showing " . count . " of " . ScriptTotal . " scripts"
    if (count)
    {
        if !LLARS_HubLibraryHighlight(LLARS_HubSelected)
        {
            LV_Modify(1, "Select Focus")
            LV_GetText(name, 1, 1)
            LLARS_HubSelect(name)
        }
    }
    else
    {
        LLARS_HubSelected := ""
    }
    if (LLARS_HubCurrentPage = "Library")
        LLARS_HubPreviewUpdate()
    return count
}


; Script setup difficulty uses the separately labeled E/M/H icons.

LLARS_HubLibraryHighlight(name)
{
    if (name = "")
        return false
    Gui, 1:ListView, HubLibraryLV
    rows := LV_GetCount()
    Loop, %rows%
    {
        LV_GetText(rowName, A_Index, 1)
        if (rowName = name)
        {
            LV_Modify(A_Index, "Select Focus Vis")
            return true
        }
    }
    return false
}

; Double-click launch must never wait for a guide repaint. Keep the existing
; Select label as the sole file-validation/import-confirmation/launch owner.
LLARS_HubStageLaunch(name)
{
    global LLARS_HubSelected, scriptArray, LLARS_HubLaunchRequestedName
    ; The registry is authoritative. A hidden compatibility ListBox may be
    ; stale after a Library filter; it must not veto a valid activated script.
    if !IsObject(LLARS_SelectorGetRecord(name))
        return false
    LLARS_HubSelected := name
    LLARS_HubLaunchRequestedName := name
    for pos, item in StrSplit(scriptArray, "|")
    {
        if (name = item)
        {
            GuiControl, 1:Choose, ScriptListBox, %pos%
            break
        }
    }
    return true
}

; Queue a single validated launch outside the native mouse notification.
; Every entry route (ListView g-label, double-click, second physical mouse-up)
; uses the same duplicate guard and the same Select security checks.
LLARS_HubQueueLibraryOpen(name)
{
    global LLARS_HubLastActivationName, LLARS_HubLastActivationTick, LLARS_HubPendingPreview
    if !IsObject(LLARS_SelectorGetRecord(name))
        return false
    elapsed := A_TickCount - LLARS_HubLastActivationTick
    if (LLARS_HubLastActivationName = name && elapsed >= 0 && elapsed < 500)
        return true
    if !LLARS_HubStageLaunch(name)
        return false
    LLARS_HubLastActivationName := name
    LLARS_HubLastActivationTick := A_TickCount
    LLARS_HubPendingPreview := ""
    SetTimer, HubLibraryPreviewDeferred, Off
    SetTimer, HubLibraryOpenQueued, -1
    return true
}

; Return the exact visible row under the physical pointer, never a stale
; focused/selected row. LVM_HITTEST ignores the header and blank whitespace.
LLARS_HubListNameAtPointer(hwnd, lParam)
{
    global LLARS_HubLibraryListHwnd, LLARS_HubCurrentPage
    if (hwnd != LLARS_HubLibraryListHwnd || LLARS_HubCurrentPage != "Library")
        return ""
    px := lParam & 0xFFFF
    py := (lParam >> 16) & 0xFFFF
    if (px > 32767)
        px -= 65536
    if (py > 32767)
        py -= 65536
    VarSetCapacity(hit, 24, 0)
    NumPut(px, hit, 0, "Int")
    NumPut(py, hit, 4, "Int")
    SendMessage, 0x1012, 0, % &hit,, ahk_id %hwnd%  ; LVM_HITTEST
    row := NumGet(hit, 12, "Int") + 1
    flags := NumGet(hit, 8, "UInt")
    if (row < 1 || !(flags & 0xE))  ; LVHT_ONITEM
        return ""
    Gui, 1:ListView, HubLibraryLV
    if (row > LV_GetCount())
        return ""
    LV_GetText(name, row, 1)
    return IsObject(LLARS_SelectorGetRecord(name)) ? name : ""
}

; Direct Windows double-click notifications bypass fragile g-label timing.
LLARS_HubLibraryPointerDoubleClick(wParam, lParam, msg, hwnd)
{
    name := LLARS_HubListNameAtPointer(hwnd, lParam)
    if (name != "")
        LLARS_HubQueueLibraryOpen(name)
    ; Do not return a non-empty value: native ListView still processes click.
}

; Backup route: recognize two actual click releases on the same visible row
; within Windows' double-click interval, even when the ListView does not emit
; an A/DoubleClick g-event. This never opens a script on a single click.
LLARS_HubLibraryPointerUp(wParam, lParam, msg, hwnd)
{
    global LLARS_HubLastPointerName, LLARS_HubLastPointerTick
    global LLARS_HubLastPointerX, LLARS_HubLastPointerY, LLARS_HubLibraryListHwnd
    name := LLARS_HubListNameAtPointer(hwnd, lParam)
    if (name = "")
    {
        if (hwnd = LLARS_HubLibraryListHwnd)
            LLARS_HubLastPointerName := ""
        return
    }
    px := lParam & 0xFFFF
    py := (lParam >> 16) & 0xFFFF
    elapsed := A_TickCount - LLARS_HubLastPointerTick
    dblTime := DllCall("GetDoubleClickTime", "UInt")
    dblWidth := DllCall("GetSystemMetrics", "Int", 36, "Int")
    dblHeight := DllCall("GetSystemMetrics", "Int", 37, "Int")
    if (name = LLARS_HubLastPointerName && elapsed >= 0 && elapsed <= dblTime
        && Abs(px - LLARS_HubLastPointerX) <= Max(2, Floor(dblWidth / 2))
        && Abs(py - LLARS_HubLastPointerY) <= Max(2, Floor(dblHeight / 2)))
    {
        LLARS_HubLastPointerName := ""
        LLARS_HubQueueLibraryOpen(name)
        return
    }
    LLARS_HubLastPointerName := name
    LLARS_HubLastPointerTick := A_TickCount
    LLARS_HubLastPointerX := px
    LLARS_HubLastPointerY := py
}

LLARS_HubSelect(name)
{
    global LLARS_HubSelected, LLARS_HubCurrentPage, LLARS_HubPreviewTab, scriptArray
    global LLARS_HubPreviewReaderDocument, LLARS_HubPreviewReaderText, LLARS_HubPreviewReaderScroll
    if !IsObject(LLARS_SelectorGetRecord(name))
        return false
    if (LLARS_HubSelected != name)
    {
        LLARS_HubPreviewTab := 1
        LLARS_HubPreviewReaderDocument := ""
        LLARS_HubPreviewReaderText := ""
        LLARS_HubPreviewReaderScroll := {1:0, 2:0, 3:0}
    }
    LLARS_HubSelected := name
    ; All existing LLARS action labels resolve their selection here. Exact
    ; index matching prevents names ending in - MES from resolving incorrectly.
    for pos, item in StrSplit(scriptArray, "|")
    {
        if (name = item)
        {
            GuiControl, 1:Choose, ScriptListBox, %pos%
            break
        }
    }
    LLARS_HubFavoriteUpdate()
    if (LLARS_HubCurrentPage = "Library")
        LLARS_HubPreviewUpdate()
    return true
}

LLARS_HubFavoriteUpdate()
{
    global LLARS_HubSelected, LLARS_SelectorFavorites
    if (LLARS_HubSelected = "")
        return
    text := LLARS_SelectorListContains(LLARS_SelectorFavorites, LLARS_HubSelected) ? "Remove Favorite" : "Add Favorite"
    GuiControl, 1:, HubPreviewFavorite, %text%
}

; The in-library preview is shared by All Scripts, Favorites, and My Scripts.
; It never calls Select/Run, so exploration cannot start gameplay.
LLARS_HubPreviewUpdate()
{
    global LLARS_HubCurrentPage, LLARS_HubPreviewTab, LLARS_HubSelected
    global LLARS_HubPreviewInfoText
    global LLARS_SelectorFilteredCount
    if (LLARS_HubCurrentPage != "Library")
        return
    rec := LLARS_SelectorGetRecord(LLARS_HubSelected)
    if (!LLARS_SelectorFilteredCount || !IsObject(rec) || !LLARS_HubLibraryContains(rec.Name))
    {
        GuiControl, 1:Show, HubLibraryEmpty
        for _, control in ["HubPreviewName", "HubPreviewSource", "HubPreviewAuthor", "HubPreviewRequiresLabel", "HubPreviewCategory", "HubPreviewDifficultyEasy", "HubPreviewDifficultyIntermediate", "HubPreviewDifficultyHard", "HubPreviewTabOverview", "HubPreviewTabGuide", "HubPreviewTabInfo", "HubPreviewLineOverview", "HubPreviewLineGuide", "HubPreviewLineInfo", "HubPreviewDescHead", "HubPreviewGuideHead", "HubPreviewInfoHead", "HubPreviewExport", "HubPreviewEdit", "HubPreviewCheckGitHub", "HubPreviewNotes", "HubPreviewReviewConfig", "HubPreviewReader", "HubPreviewConfig", "HubPreviewFavorite", "HubPreviewLaunch"]
            GuiControl, 1:Hide, %control%
        return
    }
    GuiControl, 1:Hide, HubLibraryEmpty
    GuiControl, 1:, HubPreviewName, % StrReplace(rec.Name, "&", "&&")
    LLARS_HubPreviewArrange(rec)
    GuiControl, 1:+Center, HubPreviewName
    GuiControl, 1:+Center, HubPreviewSource
    GuiControl, 1:+Center, HubPreviewAuthor
    GuiControl, 1:+Center, HubPreviewConfig
    GuiControl, 1:+Center, HubPreviewCategory
    for _, diff in ["Easy", "Intermediate", "Hard"]
    {
        control := "HubPreviewDifficulty" . diff
        if (rec.Difficulty = diff)
        {
            typ := rec.ScriptFamily = "Menu Entry Swapper" ? "  |  Menu Entry Swapper" : ""
            GuiControl, 1:, %control%, % LLARS_HubDifficultyLabel(diff) . " setup" . typ
            GuiControl, 1:Show, %control%
        }
        else
            GuiControl, 1:Hide, %control%
    }
    author := rec.HasKey("Author") ? (Trim(rec.Author) != "" ? rec.Author : "Unknown creator") : "Gubna"
    GuiControl, 1:, HubPreviewCategory, % rec.Category
    GuiControl, 1:, HubPreviewSource, % LLARS_HubSourceDetail(rec)
    GuiControl, 1:, HubPreviewAuthor, % "Author - " . author
    ; The active document is selected in LLARS_HubPreviewLoadReader.
    ; No hidden RichEdit is populated or invalidated during catalog changes.
    GuiControl, 1:, HubPreviewConfig, % LLARS_HubConfigurationSummary(rec)
    ; The local preview has the same script provenance and configuration
    ; contracts as full Details, without requiring a second navigation step.
    family := rec.ScriptFamily = "Menu Entry Swapper" ? "Menu Entry Swapper (MES)" : "Standard"
    source := LLARS_HubOfficial(rec) ? (rec.HasKey("OfficialMatch") && rec.OfficialMatch ? "Official default source match" : "Official bundled LLARS") : (rec.HasKey("Origin") && rec.Origin = "Package" ? "Community package" : "Personal script")
    guide := LLARS_PackageGuidePath(rec) != "" ? "Available" : "Not provided"
    profile := "Name: " . rec.Name . "`r`n"
    profile .= "Author: " . author . "`r`nCategory: " . rec.Category . "`r`n"
    profile .= "Setup difficulty: " . LLARS_HubDifficultyLabel(rec.Difficulty) . "`r`nType: " . family . "`r`nSource: " . source . "`r`nInstructions: " . guide
    profile .= "`r`n`r`n" . LLARS_PackageDescribe(rec)
    LLARS_HubPreviewInfoText := profile
    LLARS_HubPreviewActivate()
    LLARS_HubFavoriteUpdate()
}


; The Overview already contains the entire original guide. This tab is a distinct,
; honest preparation summary derived from actual script capability metadata.
; It does not imply any control has been configured or passed validation.
LLARS_HubSetupChecklist(rec)
{
    if !IsObject(rec)
        return "Select a script to review its setup."
    caps := LLARS_SelectorCapabilities(rec)
    content := "BEFORE YOU START`r`n`r`n"
    content .= "1. Read the complete original instructions in the Overview tab.`r`n"
    content .= "2. Open Script / Setup and inspect the settings listed below.`r`n"
    content .= "3. Verify the in-game position, equipment and any special requirements described in the instructions.`r`n"
    content .= "4. Start only when you have confirmed the settings for your own environment.`r`n`r`n"
    content .= "DETECTED CONFIGURATION AREAS`r`n`r`n"
    any := false
    for _, item in [{name:"Hotkeys", enabled:caps.Hotkeys}
                  , {name:"Coordinates", enabled:caps.Coordinates}
                  , {name:"Colors", enabled:caps.Colors}
                  , {name:"Timers", enabled:caps.Timer}]
    {
        if (item.enabled)
        {
            content .= "- " . item.name . ": review in Script / Setup`r`n"
            any := true
        }
    }
    if (!any)
        content .= "- No configurable areas detected in the script metadata.`r`n"
    content .= "`r`nCONFIGURATION FILE`r`n`r`n"
    content .= caps.ConfigExists ? "Local Config.ini: present`r`n" : "Local Config.ini: not detected`r`n"
    content .= "`r`nFor script-specific setup details, refer to the original instructions."
    return content
}

; A real in-library Overview, not merely the short catalog description.
; Include the full original setup guide beneath the author-supplied description.
; Users may scroll through all source instructions in the same right pane.
LLARS_HubCompleteOverview(rec)
{
    description := Trim(rec.Description)
    if (description = "")
        description := "No description provided by the script creator."
    guide := LLARS_PackageGuideText(rec)
    ; Preserve all guide text; only normalize its paragraph boundaries.
    guide := Trim(StrReplace(StrReplace(guide, "`r`n", "`n"), "`r", "`n"))
    if (guide = "")
        guide := "No setup instructions provided."
    return description . "`r`n`r`nSETUP INSTRUCTIONS`r`n`r`n" . guide
}

LLARS_HubLibraryContains(name)
{
    Gui, 1:ListView, HubLibraryLV
    Loop, % LV_GetCount()
    {
        LV_GetText(item, A_Index, 1)
        if (item = name)
            return true
    }
    return false
}

LLARS_HubPreviewTabSwitch(tab)
{
    global LLARS_HubPreviewTab, LLARS_HubPreviewReaderHwnd
    global LLARS_HubPreviewReaderDocument, LLARS_HubPreviewReaderScroll
    nextTab := (tab >= 1 && tab <= 3) ? tab : 1
    if (LLARS_HubPreviewTab != nextTab && LLARS_HubPreviewReaderDocument != "" && LLARS_HubPreviewReaderHwnd)
    {
        ; Preserve each tab's first visible line for this selected script.
        line := DllCall("user32\SendMessageW", "Ptr", LLARS_HubPreviewReaderHwnd, "UInt", 0x00CE, "Ptr", 0, "Ptr", 0)
        LLARS_HubPreviewReaderScroll[LLARS_HubPreviewTab] := Max(0, line)
    }
    LLARS_HubPreviewTab := nextTab
    LLARS_HubPreviewActivate()
}

LLARS_HubPreviewActivate()
{
    global LLARS_HubCurrentPage, LLARS_HubPreviewTab, LLARS_HubSelected, HubPreviewCheckGitHubHwnd
    if (LLARS_HubCurrentPage != "Library")
        return
    rec := LLARS_SelectorGetRecord(LLARS_HubSelected)
    if (!IsObject(rec) || !LLARS_HubLibraryContains(rec.Name))
        return
    for i, name in ["HubPreviewDescHead", "HubPreviewGuideHead", "HubPreviewInfoHead"]
    {
        if (i = LLARS_HubPreviewTab)
            GuiControl, 1:Show, %name%
        else
            GuiControl, 1:Hide, %name%
    }
    for i, button in ["HubPreviewTabOverview", "HubPreviewTabGuide", "HubPreviewTabInfo"]
        LLARS_VisualSetLauncherActive(button, i = LLARS_HubPreviewTab)
    for i, name in ["HubPreviewLineOverview", "HubPreviewLineGuide", "HubPreviewLineInfo"]
    {
        if (i = LLARS_HubPreviewTab)
            GuiControl, 1:Show, %name%
        else
            GuiControl, 1:Hide, %name%
    }
    if (LLARS_HubPreviewTab = 3)
    {
        GuiControl, 1:Show, HubPreviewNotes
        GuiControl, 1:Hide, HubPreviewReviewConfig
        if (LLARS_PackageShareable(rec))
            GuiControl, 1:Show, HubPreviewExport
        else
            GuiControl, 1:Hide, HubPreviewExport
        if (LLARS_ImportIsManaged(rec))
            GuiControl, 1:Show, HubPreviewEdit
        else
            GuiControl, 1:Hide, HubPreviewEdit
    }
    else
    {
        GuiControl, 1:Hide, HubPreviewExport
        GuiControl, 1:Hide, HubPreviewEdit
        GuiControl, 1:Hide, HubPreviewNotes
        GuiControl, 1:Show, HubPreviewReviewConfig
    }
    GuiControlGet, currentView, 1:, SelectorView
    isGitHubMyScript := (currentView = "My Scripts" && LLARS_GitHubUpdateCandidate(rec))
    if (isGitHubMyScript)
    {
        sourceFile := LLARS_PackageSourceFolder(rec) . "\LLARS-GitHub-Source.ini"
        caption := FileExist(sourceFile) ? "Check GitHub Updates" : "Link GitHub Updates"
        GuiControl, 1:, HubPreviewCheckGitHub, %caption%
        LLARS_VisualRegisterButton(HubPreviewCheckGitHubHwnd, caption, true)
        GuiControl, 1:Show, HubPreviewCheckGitHub
    }
    else
        GuiControl, 1:Hide, HubPreviewCheckGitHub
    for _, name in ["HubPreviewName", "HubPreviewSource", "HubPreviewCategory"
        , "HubPreviewConfig", "HubPreviewRequiresLabel", "HubPreviewDividerTop"
        , "HubPreviewAuthor", "HubPreviewTabOverview", "HubPreviewTabGuide"
        , "HubPreviewTabInfo", "HubPreviewFavorite", "HubPreviewLaunch"]
        GuiControl, 1:Show, %name%
    LLARS_HubPreviewLoadReader(rec)
}

; One read-only document viewer for all Library tabs, with a plain fallback.
LLARS_HubPreviewLoadReader(rec)
{
    global LLARS_HubPreviewTab, LLARS_HubPreviewReaderHwnd, LLARS_HubPreviewReaderRich, LLARS_HubReaderDelta
    global LLARS_HubPreviewReaderDocument, LLARS_HubPreviewReaderText
    global LLARS_HubPreviewReaderScroll, LLARS_HubPreviewInfoText, LLARS_HubCurrentPage
    if (LLARS_HubCurrentPage != "Library" || !IsObject(rec) || !LLARS_HubPreviewReaderHwnd)
        return
    titleHeight := Max(46, Min(76, LLARS_SelectorDescriptionHeight(rec.Name, 395, 16, 700)))
    delta := titleHeight - 46
    GuiControlGet, currentView, 1:, SelectorView
    ; Keep space between the reader and footer for the GitHub quick action.
    isGitHubMyScript := (currentView = "My Scripts" && LLARS_GitHubUpdateCandidate(rec))
    readerHeight := isGitHubMyScript ? 289 : (LLARS_HubPreviewTab = 3 ? 333 : 379)
    LLARS_DpiGuiMove("1","HubPreviewReader","x621 y" . (385 + delta) . " w402 h" . Max(190, readerHeight - delta))
    GuiControl, 1:Show, HubPreviewReader
    doc := rec.Name . "|" . LLARS_HubPreviewTab
    if (LLARS_HubPreviewTab = 1)
        text := LLARS_HubCompleteOverview(rec)
    else if (LLARS_HubPreviewTab = 2)
        text := LLARS_HubSetupChecklist(rec)
    else
        text := LLARS_HubPreviewInfoText
    if (doc != LLARS_HubPreviewReaderDocument || text != LLARS_HubPreviewReaderText)
    {
        if (LLARS_HubPreviewReaderRich)
        {
            ; Clear the previous document before formatting the selected one.
            DllCall("user32\SetWindowTextW", "Ptr", LLARS_HubPreviewReaderHwnd, "WStr", "")
            if (LLARS_HubReaderDelta != 0)
                LLARS_LauncherReaderFormat(LLARS_HubPreviewReaderHwnd, 11 + LLARS_HubReaderDelta)
            if (LLARS_HubPreviewTab = 3)
                LLARS_LauncherInfoFormat(LLARS_HubPreviewReaderHwnd, text)
            else
                LLARS_LauncherGuideFormat(LLARS_HubPreviewReaderHwnd, text)
        }
        else
            GuiControl, 1:, HubPreviewReader, %text%
        ; A different script starts at the beginning; returning to an earlier
        ; tab of the SAME script restores its independent reader position.
        DllCall("user32\SendMessageW", "Ptr", LLARS_HubPreviewReaderHwnd, "UInt", 0x00B1, "Ptr", 0, "Ptr", 0)
        DllCall("user32\SendMessageW", "Ptr", LLARS_HubPreviewReaderHwnd, "UInt", 0x0115, "Ptr", 6, "Ptr", 0)
        line := LLARS_HubPreviewReaderScroll[LLARS_HubPreviewTab]
        if (line > 0)
            DllCall("user32\SendMessageW", "Ptr", LLARS_HubPreviewReaderHwnd, "UInt", 0x00B6, "Ptr", 0, "Ptr", line)
        LLARS_HubPreviewReaderDocument := doc
        LLARS_HubPreviewReaderText := text
    }
    ; Keep the one document above the decorative background surface in the
    ; sibling z-order without changing layout or stealing keyboard focus.
    DllCall("user32\SetWindowPos", "Ptr", LLARS_HubPreviewReaderHwnd, "Ptr", 0
        , "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)
    ; Refresh the active reader without invalidating the parent window.
    if (LLARS_HubPreviewReaderRich)
    {
        DllCall("user32\InvalidateRect", "Ptr", LLARS_HubPreviewReaderHwnd, "Ptr", 0, "Int", 1)
        DllCall("user32\UpdateWindow", "Ptr", LLARS_HubPreviewReaderHwnd)
    }
}

; A single canonical difficulty value drives filters, icons, list text and details.
; Never substitute the visual abbreviation Medium for the canonical Intermediate.
LLARS_HubDifficultyCanonical(value)
{
    value := Trim(value)
    if (value = "Easy" || value = "Intermediate" || value = "Hard")
        return value
    return "Unknown"
}

; Explicit source classification never trusts ZIP/Creator claims about authorship.
LLARS_HubOfficial(rec)
{
    return IsObject(rec) && rec.HasKey("Official") && rec.Official
}

LLARS_HubSourceLabel(rec)
{
    return LLARS_HubOfficial(rec) ? "Official" : "User"
}

LLARS_HubSourceDetail(rec)
{
    if (LLARS_HubOfficial(rec))
        return rec.HasKey("OfficialMatch") && rec.OfficialMatch ? "OFFICIAL LLARS SOURCE MATCH" : "OFFICIAL LLARS  -  GUBNA"
    return rec.HasKey("Origin") && rec.Origin = "Package" ? "SHARED BY A LLARS USER" : "PERSONAL / COMMUNITY SCRIPT"
}

LLARS_HubDifficultyLabel(value)
{
    return LLARS_HubDifficultyCanonical(value) = "Intermediate" ? "Medium" : LLARS_HubDifficultyCanonical(value)
}

; Present a compact, human-readable configuration list, not punctuation artifacts.
LLARS_HubConfigurationSummary(rec)
{
    raw := LLARS_SelectorOverviewOptions(rec)
    raw := StrReplace(raw, Chr(0x2022), "  |  ")
    raw := RegExReplace(raw, "\s*\|\s*", "  |  ")
    return raw = "" ? "No configuration areas listed" : raw
}

; The ListView Setup header sorts by defined difficulty rank, not string order.
LLARS_HubSortClick(column)
{
    global LLARS_HubSortByDifficulty, LLARS_HubSortDescending, LLARS_HubSortBySource, LLARS_HubSortSourceUsersFirst
    if (column = 2)
    {
        LLARS_HubSortDescending := LLARS_HubSortByDifficulty ? !LLARS_HubSortDescending : false
        LLARS_HubSortByDifficulty := true
        LLARS_HubSortBySource := false
    }
    else if (column = 3)
    {
        LLARS_HubSortSourceUsersFirst := LLARS_HubSortBySource ? !LLARS_HubSortSourceUsersFirst : false
        LLARS_HubSortBySource := true
        LLARS_HubSortByDifficulty := false
    }
    else if (column = 1)
    {
        LLARS_HubSortByDifficulty := false
        LLARS_HubSortBySource := false
        LLARS_HubSortDescending := false
    }
    else
        return
    LLARS_HubFilter()
}

; Long imported script titles may wrap. Move the whole profile grid together and
; take any extra height from the scrollable reader, not the bottom actions.
LLARS_HubPreviewArrange(rec)
{
    ; All metadata shares one centerline, even for a wrapped creator title.
    ; The long-title delta is borrowed from the scrollable document only.
    titleHeight := Max(46, Min(76, LLARS_SelectorDescriptionHeight(rec.Name, 395, 16, 700)))
    delta := titleHeight - 46
    LLARS_DpiGuiMove("1","HubPreviewName","x621 y105 w402 h" . titleHeight)
    positions := [{name:"HubPreviewSource", y:154, h:19}
        , {name:"HubPreviewAuthor", y:177, h:22}
        , {name:"HubPreviewCategory", y:200, h:22}
        , {name:"HubPreviewDifficultyEasy", y:223, h:22}
        , {name:"HubPreviewDifficultyIntermediate", y:223, h:22}
        , {name:"HubPreviewDifficultyHard", y:223, h:22}
        , {name:"HubPreviewRequiresLabel", y:247, h:20}
        , {name:"HubPreviewConfig", y:269, h:26}
        , {name:"HubPreviewDividerTop", y:298, h:1}
        , {name:"HubPreviewTabOverview", y:306, h:35, x:621, w:126}
        , {name:"HubPreviewTabGuide", y:306, h:35, x:759, w:126}
        , {name:"HubPreviewTabInfo", y:306, h:35, x:897, w:126}
        , {name:"HubPreviewLineOverview", y:345, h:3, x:621, w:126}
        , {name:"HubPreviewLineGuide", y:345, h:3, x:759, w:126}
        , {name:"HubPreviewLineInfo", y:345, h:3, x:897, w:126}
        , {name:"HubPreviewDescHead", y:359, h:23}
        , {name:"HubPreviewGuideHead", y:359, h:23}
        , {name:"HubPreviewInfoHead", y:359, h:23}
        , {name:"HubPreviewNotes", y:356, h:27, x:906, w:117}
         , {name:"HubPreviewReviewConfig", y:356, h:27, x:855, w:168}
        , {name:"HubPreviewReader", y:385, h:379}]
    for _, rect in positions
    {
        h := rect.h
        if (rect.name = "HubPreviewReader")
            h := Max(190, h - delta)
        x := rect.HasKey("x") ? rect.x : 621
        w := rect.HasKey("w") ? rect.w : 402
        LLARS_DpiGuiMove("1",rect.name,"x" . x . " y" . (rect.y + delta) . " w" . w . " h" . h)
    }
}


; LOCAL PERSONAL NOTES
; Notes are not official instructions, script metadata, or exported LLARS
; package contents. Keep the original overview, rich guide, and Info bolding
; untouched. The selected script's root/relative/file path identifies notes,
; so official and user scripts with matching display names cannot collide.
LLARS_HubPersonalNotesPath(rec)
{
    if !IsObject(rec)
        return ""
    key := rec.RootDirectory . "\" . rec.RelativeDirectory . "\" . rec.FileName . "|" . rec.ScriptFamily
    StringLower, key, key
    bytes := StrPut(key, "UTF-8") - 1
    VarSetCapacity(buffer, bytes + 1, 0)
    StrPut(key, &buffer, bytes + 1, "UTF-8")
    ; Two independent CRC32 seeds yield a deterministic 64-bit local file name.
    ; The derived name is fixed hex, never an untrusted path component.
    a := DllCall("ntdll\RtlComputeCrc32", "UInt", 0, "Ptr", &buffer, "UInt", bytes, "UInt")
    b := DllCall("ntdll\RtlComputeCrc32", "UInt", 0xA5A5A5A5, "Ptr", &buffer, "UInt", bytes, "UInt")
    return LLARS_StorageRoot() . "\Personal Notes\" . Format("{:08X}{:08X}", a, b) . ".txt"
}

LLARS_HubPersonalNotesShow()
{
    global LLARS_HubSelected, LLARS_HubNotesHwnd, LLARS_HubNotesPath, LLARS_HubNotesName
    global LLARS_HubNotesInput, LLARS_HubNotesEditHwnd
    rec := LLARS_SelectorGetRecord(LLARS_HubSelected)
    if !IsObject(rec)
        return
    LLARS_HubNotesPath := LLARS_HubPersonalNotesPath(rec)
    LLARS_HubNotesName := rec.Name
    noteText := ""
    if FileExist(LLARS_HubNotesPath)
    {
        reader := FileOpen(LLARS_HubNotesPath, "r", "UTF-8")
        if !IsObject(reader)
        {
            MsgBox, 0x40010, Personal Notes, The saved notes could not be opened. No files were changed.
            return
        }
        noteText := reader.Read(20000)
        reader.Close()
    }
    Gui, HubNotes:Destroy
    Gui, HubNotes:New, +Owner1 +OwnDialogs +ToolWindow +HwndLLARS_HubNotesHwnd, Personal Notes
    Gui, HubNotes:Margin, 0, 0
    Gui, HubNotes:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    Gui, HubNotes:Font, % LLARS_ThemeFont("s15 Bold c15253E"), Segoe UI
    Gui, HubNotes:Add, Text, x22 y18 w616 h34, Personal Notes
    Gui, HubNotes:Font, % LLARS_ThemeFont("s11 Bold c08734E"), Segoe UI
    Gui, HubNotes:Add, Text, x22 y53 w616 h28, % StrReplace(LLARS_HubNotesName, "&", "&&")
    Gui, HubNotes:Font, % LLARS_ThemeFont("s9 Norm c40546A"), Segoe UI
    Gui, HubNotes:Add, Text, x22 y86 w616 h42 +Wrap, Private notes for your own use. They do not change the script or its official setup instructions and are never included in Share Scripts packages.
    Gui, HubNotes:Font, % LLARS_ThemeFont("s11 Norm c152039"), Segoe UI
    Gui, HubNotes:Add, Edit, x22 y134 w616 h292 +VScroll -WantReturn vLLARS_HubNotesInput hwndLLARS_HubNotesEditHwnd, %noteText%
    Gui, HubNotes:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, HubNotes:Add, Button, x370 y442 w128 h39 gHubPersonalNotesSave Default, Save Notes
    Gui, HubNotes:Add, Button, x510 y442 w128 h39 gHubPersonalNotesClose, Cancel
    Gui, HubNotes:Show, w660 h500 Center, Personal Notes
    ; Avoid Windows selecting all existing notes on the first Edit focus.
    GuiControl, HubNotes:Focus, LLARS_HubNotesInput
    DllCall("user32\SendMessageW", "Ptr", LLARS_HubNotesEditHwnd, "UInt", 0x00B1, "Ptr", 0, "Ptr", 0)
    DllCall("user32\SendMessageW", "Ptr", LLARS_HubNotesEditHwnd, "UInt", 0x00B7, "Ptr", 0, "Ptr", 0)
}

LLARS_HubPersonalNotesSave(text)
{
    global LLARS_HubNotesPath
    path := LLARS_HubNotesPath
    if (path = "")
        return false
    if (StrLen(text) > 16000)
    {
        MsgBox, 0x40030, Personal Notes, Notes are limited to 16000 characters per script. Shorten the text and save again.
        return false
    }
    if (Trim(text, " `t`r`n") = "")
    {
        if FileExist(path)
        {
            MsgBox, 0x40024, Clear Personal Notes, Remove the saved personal notes for this script? The script and original instructions will not change.
            IfMsgBox, No
                return false
            FileDelete, %path%
            if (ErrorLevel)
            {
                MsgBox, 0x40010, Personal Notes, Could not remove the notes file. Nothing else was changed.
                return false
            }
        }
        return true
    }
    SplitPath, path, , notesDir
    if !FileExist(notesDir)
    {
        FileCreateDir, %notesDir%
        if (ErrorLevel)
        {
            MsgBox, 0x40010, Personal Notes, Could not create the local notes folder. No script files were changed.
            return false
        }
    }
    if !LLARS_WriteTextAtomic(path,text,"UTF-8-RAW",true)
    {
        MsgBox, 0x40010, Personal Notes, The notes could not be saved. Previous notes were preserved.
        return false
    }
    return true
}


; The Settings readers share the same native window and layout. The MIT
; license remains an exact read of the installed LICENSE file; project history
; comes from a separate, read-only local document.
LLARS_HubHistoryOpen()
{
    return LLARS_HubLicenseOpen("history")
}

LLARS_HubLicenseOpen(view := "license")
{
    global LLARS_HubLicenseHwnd, LLARS_HubLicenseCloseHwnd, LLARS_HubLicenseTextHwnd, LLARS_HubInfoMode
    if (LLARS_HubLicenseHwnd && DllCall("user32\IsWindow", "Ptr", LLARS_HubLicenseHwnd))
    {
        if (LLARS_HubInfoMode = view)
        {
            Gui, LicenseView:Show
            WinActivate, % "ahk_id " . LLARS_HubLicenseHwnd
            DllCall("user32\SetFocus", "Ptr", LLARS_HubLicenseCloseHwnd, "Ptr")
            return true
        }
        ; Switching topics must not accidentally show the other document.
        LLARS_HubLicenseClose()
    }
    if (view = "history")
    {
        documentPath := A_ScriptDir . "\Documentation\History of LLARS.txt"
        readerTitle := "History of LLARS"
        readerNote := "From personal scripts to the LLARS framework and Launcher."
        windowTitle := "About & History of LLARS"
    }
    else
    {
        documentPath := A_ScriptDir . "\LICENSE"
        readerTitle := "MIT License"
        readerNote := "The full license included with this LLARS installation."
        windowTitle := "LLARS MIT License"
    }
    if !FileExist(documentPath)
    {
        if (view = "history")
            MsgBox, 0x40030, LLARS - History, History of LLARS is missing. Use Verify Files to check this installation.
        else
            MsgBox, 0x40030, LLARS - License, LICENSE is missing. Use Verify Files to check this installation.
        return false
    }
    FileRead, readerText, %documentPath%
    if (ErrorLevel || readerText = "")
    {
        if (view = "history")
            MsgBox, 0x40030, LLARS - History, The installed History of LLARS could not be read.
        else
            MsgBox, 0x40030, LLARS - License, The installed LICENSE could not be read.
        return false
    }
    ; Keep the installed document intact; style only its reading surface.
    displayText := LLARS_LauncherDocumentText(readerText,view)
    layout := LLARS_LauncherDocumentLayout()
    width := layout.w, height := layout.h
    closeX := Floor((width-124)/2), footerY := height-49, readerH := height-236
    Gui, LicenseView:New, +Owner1 +AlwaysOnTop +HwndLLARS_HubLicenseHwnd +OwnDialogs
    Gui, LicenseView:Margin, 0, 0
    LLARS_VisualPrepare("LicenseView")
    LLARS_VisualBanner("LicenseView", width, 84)
    Gui, LicenseView:Font, % LLARS_ThemeFont("s20 Bold cFFFFFF"), Segoe UI
    Gui, LicenseView:Add, Text, % "x16 y8 w" . (width-32) . " h34 Center BackgroundTrans", LLARS
    Gui, LicenseView:Font, % LLARS_ThemeFont("s11 Bold cFFFFFF"), Segoe UI
    Gui, LicenseView:Add, Text, % "x16 y43 w" . (width-32) . " h26 Center BackgroundTrans", %readerTitle%
    LLARS_VisualCard("LicenseView",18,98,width-36,height-158)
    Gui, LicenseView:Font, % LLARS_ThemeFont("s10 Norm c526783"), Segoe UI
    Gui, LicenseView:Add, Text, % "x38 y113 w" . (width-76) . " h38 +Wrap BackgroundTrans", %readerNote%
    LLARS_VisualDivider("LicenseView",38,155,width-76)
    richModule := DllCall("GetModuleHandleW","WStr","Msftedit.dll","Ptr")
    if (!richModule)
        richModule := DllCall("LoadLibraryW","WStr","Msftedit.dll","Ptr")
    bodySize := 11+LLARS_LauncherPref("reader_delta")
    Gui, LicenseView:Font, % LLARS_ThemeFont("s" . bodySize . " Norm c24324A"), Segoe UI
    if (richModule)
        Gui, LicenseView:Add, Custom, % "ClassRICHEDIT50W x30 y166 w" . (width-60) . " h" . readerH . " +0x844 +VScroll -HScroll -E0x200 -0x800000 hwndLLARS_HubLicenseTextHwnd"
    else
        Gui, LicenseView:Add, Edit, % LLARS_ThemeOptions("x38 y166 w" . (width-76) . " h" . readerH . " ReadOnly +VScroll -HScroll -WantReturn -E0x200 -0x800000 hwndLLARS_HubLicenseTextHwnd BackgroundFFFFFF"), %displayText%
    Gui, LicenseView:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, LicenseView:Add, Button, % "x" . closeX . " y" . footerY . " w124 h38 gLLARSLicenseClose +HwndLLARS_HubLicenseCloseHwnd", Close
    LLARS_HubInfoMode := view
    if (richModule)
        LLARS_LauncherDocumentFormat(LLARS_HubLicenseTextHwnd,displayText,view,bodySize)
    Gui, LicenseView:Show, % "w" . width . " h" . height . " Center", %windowTitle%
    LLARS_VisualFinish("LicenseView")
    LLARS_VisualRegisterButton(LLARS_HubLicenseCloseHwnd, "Close", true)
    ; Do not leave the reader text selected on opening. Focus Close instead.
    DllCall("user32\SendMessageW", "Ptr", LLARS_HubLicenseTextHwnd, "UInt", 0xB1, "Ptr", 0, "Ptr", 0)
    DllCall("user32\SendMessageW", "Ptr", LLARS_HubLicenseTextHwnd, "UInt", 0x115, "Ptr", 6, "Ptr", 0)
    WinActivate, % "ahk_id " . LLARS_HubLicenseHwnd
    DllCall("user32\SetFocus", "Ptr", LLARS_HubLicenseCloseHwnd, "Ptr")
    return true
}

LLARS_HubLicenseClose()
{
    global LLARS_HubLicenseHwnd, LLARS_HubLicenseCloseHwnd, LLARS_HubLicenseTextHwnd, LLARS_HubInfoMode
    Gui, LicenseView:Destroy
    LLARS_HubLicenseHwnd := 0
    LLARS_HubLicenseCloseHwnd := 0
    LLARS_HubLicenseTextHwnd := 0
    LLARS_HubInfoMode := ""
    LLARS_VisualPruneButtonRegistry()
}
