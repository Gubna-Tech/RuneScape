; LLARS native AutoHotkey v1 launcher.
; This file is the entire launcher front end. It uses only AHK/Win32 controls.
; Script catalog, launch, favorites, setup and package operations remain owned by
; the existing Launcher and Core modules. No independent script database.

LLARS_HubBuild()
{
    global LLARSSelectorHwnd, LLARSSelectorSearchHwnd, LLARS_SelectorMoving
    global LLARS_SelectorRegistry, ScriptTotal, scriptArray, LLARS_SelectorCategoryOptions
    global LLARS_HubSelected, LLARS_HubCurrentPage, LLARS_HubCurrentTab, LLARS_HubIcons
    global LLARS_HubPreviewTab, LLARS_HubPreviewReaderHwnd, LLARS_HubPreviewReaderDocument
    global LLARS_HubPreviewReaderRich
    global LLARS_HubPreviewReaderText, LLARS_HubPreviewReaderScroll, LLARS_HubPreviewInfoText
    global LLARS_HubSortByDifficulty, LLARS_HubSortDescending, LLARS_HubSortBySource, LLARS_HubSortSourceUsersFirst
    global LLARS_SelectorRecent, LLARSSelectorCloseHwnd, LLARSSelectorHeaderButtonHwnd
    global LLARSSelectorAddHwnd, LLARS_SelectorPaintCallback, LLARS_HubGuideHwnd, LLARS_HubGuideRich
    ; AHK v1 requires global or static bindings for named GUI controls
    ; created inside a function. These controls are shared with GUI actions.
    global HubRailHome, HubNavHome, HubRailLibrary, HubNavLibrary, HubRailFavorites
    global HubNavFavorites, HubRailMyScripts, HubNavMyScripts, HubBackLibrary
    global HubRailSettings, HubNavSettings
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
    global HubLibrarySurface, HubDetailsSurface, HubSettingsSurface
    global HubLibraryTitle, HubLibrarySubtitle, SelectorSearch, HubLibraryClear
    global SelectorView, SelectorCategory, SelectorDifficulty, SelectorScriptFamily, HubLibraryLV, LLARS_HubLibraryListHwnd
    global HubLibraryCount, HubDifficultyLegendTitle, HubLibraryLegendEasy, HubLibraryLegendIntermediate, HubLibraryLegendHard
    global HubLegendMarkerEasy, HubLegendMarkerIntermediate, HubLegendMarkerHard
    global HubLibraryEmpty, HubLibraryViewButton, HubDetailsCrumb, HubDetailsNavOverview, HubDetailsNavSetup
    global HubDetailsNavManage, HubDetailsLineOverview, HubDetailsLineSetup, HubDetailsLineManage, HubDetailName
    global HubDetailCategory, HubDifficultyEasy, HubDifficultyIntermediate, HubDifficultyHard, HubDetailAuthor
    global HubDetailSeparator, HubOverviewHeading, HubFullDescriptionButton, HubOverviewDescription, HubOverviewLong
    global HubOverviewSettingsHead, HubOverviewSettings, HubOverviewHint, HubDetailFavorite
    global HubDetailRunButton, HubSetupHeader, HubSetupSummary, HubSetupGuide, HubSetupGuidePlain, HubSetupRead
    global HubSetupConfig, HubSetupLaunch, HubManageHeader, HubManageSource, HubManagePathLabel
    global HubManagePath, HubManageNote, HubManageExport, HubManageFolder, HubManageEdit
    global HubSettingsTitle, HubSettingsIntro, HubSettingsLine
    global HubSettingsPersonalTitle, HubSettingsAppearance, HubSettingsAppearanceNote
    global HubSettingsInputTitle, HubSettingsInputButton, HubSettingsInputNote
    global HubSettingsMaintainTitle, HubSettingsVerifyButton, HubSettingsUpdateButton, HubSettingsFolderButton
    global HubSettingsHelpTitle, HubSettingsDiscordButton, HubSettingsLicenseButton
    global HubSettingsSharedTitle, HubSettingsHotkeysButton, HubSettingsTargetingWideButton, HubSettingsConfigButton, HubSettingsBackupButton
    global HubSettingsAboutPanel, HubSettingsAboutBorder, HubSettingsAboutTop, HubSettingsAboutDivider
    global HubSettingsAboutTitle, HubSettingsAboutAccent, HubSettingsAboutText, HubSettingsAboutText2, HubSettingsAboutLine3, HubSettingsAboutLine4
    global HubPreviewDivider, HubPreviewName, HubPreviewDifficultyEasy, HubPreviewDifficultyIntermediate
    global HubPreviewDifficultyHard, HubPreviewAuthor, HubPreviewSource, HubPreviewRequiresLabel, HubPreviewTabOverview, HubPreviewTabGuide
    global HubPreviewLineOverview, HubPreviewLineGuide, HubPreviewCategory, HubPreviewDividerTop, HubPreviewDescHead, HubPreviewGuideHead, HubPreviewDescription
    global HubPreviewConfig, HubPreviewReader, HubPreviewInfoHead
    global HubPreviewTabInfo, HubPreviewLineInfo, HubPreviewLaunch
    global HubPreviewLaunchHwnd, HubDetailRunButtonHwnd, HubSetupLaunchHwnd
    global HubPreviewExport, HubPreviewEdit, HubPreviewFavorite, HubPreviewNotes, HubPreviewReviewConfig, HubManagePersonalNotes
    LLARS_HubSelected := ""
    LLARS_HubCurrentPage := "Home"
    LLARS_HubCurrentTab := 1
    LLARS_HubPreviewTab := 1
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
    LLARS_VisualPrepare("1")
    ; The launcher workspace is deliberately one white reading surface.
    ; VisualPrepare supplies default LLARS theme colors, so white must follow.
    Gui, Color, FFFFFF, FFFFFF
    LLARS_VisualBanner("1", 1040, 95)
    Gui, Font, s22 Bold cFFFFFF, Segoe UI
    Gui, Add, Text, x259 y4 w522 h40 Center BackgroundTrans, LLARS
    Gui, Font, s10 Bold cFFFFFF, Segoe UI
    Gui, Add, Text, x189 y45 w662 h21 Center BackgroundTrans, Local Library of Automated Routines and Scripts
    ; The mountain artwork is brand space, not a cluster of window controls.
    ; Navigation, creation and window actions all live in the same usable rail.
    ; Using dark text on a pale rail is intentional: disabled Static controls
    ; do not reliably paint a dark background under some Windows themes.
    Gui, Add, Text, x0 y95 w181 h729 Disabled BackgroundF2F6FA
    Gui, Add, Text, x180 y95 w1 h729 Disabled BackgroundD7E0EB
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Add, Text, x13 y126 w156 h26 +0x1 BackgroundF2F6FA, NAVIGATE
    Gui, Font, s10 Norm c15253E, Segoe UI
    Gui, Add, Text, x6 y169 w4 h39 Disabled Background3A9966 vHubRailHome
    Gui, Font, s10 Bold c152039, Segoe UI
    ; Selected state is a separate non-interactive border, so native button
    ; captions remain visible even if custom WM_DRAWITEM rendering fails.
    Gui, Add, Text, x11 y167 w160 h43 Hidden Disabled BackgroundA5D98A vHubNavBorderHome
    Gui, Add, Button, x13 y169 w156 h39 gHubGoHome +0xB hwndHubNavHomeHwnd vHubNavHome, Home
    LLARS_VisualRegisterButton(HubNavHomeHwnd, "Home", true)
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, Text, x6 y217 w4 h39 Disabled Background3A9966 vHubRailLibrary
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Text, x11 y215 w160 h43 Hidden Disabled BackgroundA5D98A vHubNavBorderLibrary
    Gui, Add, Button, x13 y217 w156 h39 gHubGoLibrary vHubNavLibrary, Script Library
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, Text, x6 y265 w4 h39 Disabled Background3A9966 vHubRailFavorites
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Text, x11 y263 w160 h43 Hidden Disabled BackgroundA5D98A vHubNavBorderFavorites
    Gui, Add, Button, x13 y265 w156 h39 gHubGoFavorites vHubNavFavorites, Favorites
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, Text, x6 y313 w4 h39 Disabled Background3A9966 vHubRailMyScripts
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Text, x11 y311 w160 h43 Hidden Disabled BackgroundA5D98A vHubNavBorderMyScripts
    Gui, Add, Button, x13 y313 w156 h39 gHubGoMyScripts vHubNavMyScripts, My Scripts
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, Text, x13 y378 w156 h1 Disabled BackgroundD7E0EB
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Add, Text, x13 y392 w156 h24 +0x1 BackgroundF2F6FA, BUILD && SHARE
    Gui, Font, s10 Norm c15253E, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x13 y429 w156 h40 gSelectorAddScript, Add a Script
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x13 y479 w156 h40 gSelectorCreateScript, Create a Script
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x13 y529 w156 h40 gHubShareScripts, Share Scripts
    Gui, Add, Text, x13 y589 w156 h1 Disabled BackgroundD7E0EB
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Add, Text, x13 y602 w156 h23 +0x1 BackgroundF2F6FA, PREFERENCES
    Gui, Font, s10 Norm c15253E, Segoe UI
    Gui, Add, Text, x6 y641 w4 h39 Disabled Background3A9966 vHubRailSettings
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Text, x11 y639 w160 h43 Hidden Disabled BackgroundA5D98A vHubNavBorderSettings
    Gui, Add, Button, x13 y641 w156 h39 gHubGoSettings vHubNavSettings hwndLLARSSelectorHeaderButtonHwnd, Settings
    Gui, Font, s10 Norm c152039, Segoe UI
    ; Use the same native owner-drawn danger button as other LLARS dialogs.
    ; This real Button retains keyboard focus, gExit routing and the red
    ; treatment from LLARS_Visual without a single-purpose image asset.
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x13 y758 w156 h42 +0xB gExit hwndLLARSSelectorCloseHwnd, Exit LLARS
    LLARS_VisualRegisterButton(LLARSSelectorCloseHwnd, "Exit LLARS", true)
    Gui, Font, s10 Norm c152039, Segoe UI

    ; Compatibility data source for the existing setup, launch, favorite,
    ; Creator import, and package actions. Hidden—not the visible library UI.
    Gui, Add, ListBox, x0 y0 w1 h1 Hidden vScriptListBox, %scriptArray%
    Gui, Add, Text, x0 y0 w1 h1 Hidden vTS,

    ; HOME — intentional landing page, not a second navigation rail.
    ; A single stable image-backed composition makes gradients/panel outlines
    ; look identical under Windows themes. All content remains accessible AHK
    ; controls: live collection counts and usable Recent/Favorites lists.
    ; No action buttons duplicate the actual navigation and creator rail.
    Gui, Add, Picture, x205 y123 w812 h677 vHubHomeSurface, % A_ScriptDir . "\Assets\UI\launcher_home_surface.png"
    Gui, Font, s26 Bold cFFFFFF, Segoe UI
    Gui, Add, Text, x235 y154 w752 h49 Center BackgroundTrans vHubHomeTitle, Welcome to LLARS
    Gui, Font, s11 Norm cE2EBF0, Segoe UI
    Gui, Add, Text, x275 y208 w672 h56 Center +Wrap BackgroundTrans vHubHomeSubtitle, Browse official LLARS scripts alongside scripts you create or import. Review instructions, manage your library, and configure scripts when you're ready.
    Gui, Font, s21 Bold cFFFFFF, Segoe UI
    Gui, Add, Text, x245 y291 w177 h39 Center BackgroundTrans vHubHomeOfficialValue,
    Gui, Add, Text, x524 y291 w177 h39 Center BackgroundTrans vHubHomePersonalValue,
    Gui, Add, Text, x800 y291 w177 h39 Center BackgroundTrans vHubHomeFavoriteValue,
    Gui, Font, s9 Bold cADDE8A, Segoe UI
    Gui, Add, Text, x239 y332 w190 h17 Center BackgroundTrans vHubHomeOfficialLabel, OFFICIAL LLARS
    Gui, Add, Text, x518 y332 w190 h17 Center BackgroundTrans vHubHomePersonalLabel, PERSONAL / SHARED
    Gui, Add, Text, x794 y332 w190 h17 Center BackgroundTrans vHubHomeFavoriteLabel, FAVORITES
    Gui, Font, s13 Bold c152039, Segoe UI
    Gui, Add, Text, x234 y423 w340 h30 BackgroundTrans vHubHomeRecentTitle, RECENTLY VIEWED
    Gui, Add, Text, x646 y423 w340 h30 BackgroundTrans vHubHomeFavoritesTitle, SAVED FAVORITES
    Gui, Font, s10 Norm c40546A, Segoe UI
    Gui, Add, Text, x234 y459 w341 h27 BackgroundTrans vHubHomeRecentHint, Pick up where you left off.
    Gui, Add, Text, x646 y459 w341 h27 BackgroundTrans vHubHomeFavoritesHint, Keep your most-used scripts close.
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, ListBox, x234 y496 w342 h146 +VScroll gHubOpenRecent vHubRecentList,
    Gui, Add, ListBox, x646 y496 w342 h146 +VScroll gHubOpenFavorite vHubHomeFavoritesList,
    ; Contextual actions appear only for populated Recent/Favorites lists.
    ; They do not repeat the rail's general navigation or expose Details.
    Gui, Font, s9 Bold cFFFFFF, Segoe UI
    Gui, Add, Button, x237 y651 w162 h34 +0xB gHubHomeRecentOpen hwndHubHomeRecentOpenHwnd vHubHomeRecentOpen, Open Script / Setup
    LLARS_VisualRegisterButton(HubHomeRecentOpenHwnd, "Open Script / Setup", true)
    Gui, Add, Button, x649 y651 w162 h34 +0xB gHubHomeFavoriteOpen hwndHubHomeFavoriteOpenHwnd vHubHomeFavoriteOpen, Open Script / Setup
    LLARS_VisualRegisterButton(HubHomeFavoriteOpenHwnd, "Open Script / Setup", true)
    Gui, Font, s9 Bold c152039, Segoe UI
    Gui, Add, Button, x407 y651 w162 h34 gHubHomeRecentLibrary vHubHomeRecentLibrary, View in Library
    Gui, Add, Button, x819 y651 w162 h34 gHubHomeFavoriteLibrary vHubHomeFavoriteLibrary, View in Library
    Gui, Font, s11 Norm c40546A, Segoe UI
    Gui, Add, Text, x254 y574 w302 h90 +Wrap Center BackgroundTrans vHubHomeRecentEmpty, No scripts viewed yet.`nYour recent reviews will appear here.
    Gui, Add, Text, x666 y574 w302 h90 +Wrap Center BackgroundTrans vHubHomeFavoritesEmpty, Nothing saved yet.`nFavorite a script to keep it close.
    Gui, Font, s12 Bold c152039, Segoe UI
    Gui, Add, Text, x277 y729 w402 h26 BackgroundTrans vHubHomeSafeTitle, Review first. Run when ready.
    Gui, Font, s10 Norm c40546A, Segoe UI
    Gui, Add, Text, x277 y757 w418 h29 +Wrap BackgroundTrans vHubHomeSafeDescription, Browsing and reading instructions never start a script.
    Gui, Font, s10 Bold c08734E, Segoe UI
    Gui, Add, Text, x731 y730 w258 h25 Center BackgroundTrans vHubHomeLocalTitle, YOUR PC. YOUR LIBRARY.
    Gui, Font, s10 Norm c40546A, Segoe UI
    Gui, Add, Text, x711 y754 w298 h25 Center BackgroundTrans vHubHomeLocalDescription, Scripts stay local until shared.
    Gui, Font, s10 Norm c152039, Segoe UI

    ; SHARED PAGE DESIGN — one restrained surface language across Launcher pages.
    ; Three noninteractive art surfaces carry the same rounded panels, subtle
    ; outline/shadow treatment and navy/green accents used on Home. Native
    ; controls, scrolling readers and Windows buttons remain above the art.
    ; Favorites/My Scripts reuse Library and therefore inherit its surface.
    Gui, Add, Picture, x185 y95 w855 h729 vHubLibrarySurface, % A_ScriptDir . "\Assets\UI\launcher_page_library.png"
    Gui, Add, Picture, x185 y95 w855 h729 vHubDetailsSurface, % A_ScriptDir . "\Assets\UI\launcher_page_details.png"
    Gui, Add, Picture, x185 y95 w855 h729 vHubSettingsSurface, % A_ScriptDir . "\Assets\UI\launcher_page_settings.png"

    ; LIBRARY — one searchable script column and a full-height reading pane.
    ; Search/filter controls occupy ONLY the list column. The reading pane
    ; starts beside search, not below the filters, giving the guide more room.
    Gui, Font, s20 Bold c15253E, Segoe UI
    Gui, Add, Text, x190 y113 w419 h43 +0x1 vHubLibraryTitle BackgroundFFFFFF, Script Library
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x190 y154 w419 h37 +0x1 +Wrap vHubLibrarySubtitle BackgroundFFFFFF, Browse scripts and read their complete instructions.
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, Edit, x190 y195 w302 h32 vSelectorSearch gHubLibraryChanged hwndLLARSSelectorSearchHwnd
    DllCall("SendMessageW", "Ptr", LLARSSelectorSearchHwnd, "UInt", 0x1501, "Ptr", 1, "WStr", "Search script names...")
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x500 y195 w109 h32 gHubClearSearch vHubLibraryClear, Clear
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, DropDownList, x190 y235 w201 r8 vSelectorView gHubLibraryChanged Choose1, All Scripts|Official LLARS|Community|Favorites|Recent|My Scripts|Imported|With Notes
    Gui, Add, DropDownList, x400 y235 w209 r12 vSelectorCategory gHubLibraryChanged Choose1, %LLARS_SelectorCategoryOptions%
    Gui, Add, DropDownList, x190 y269 w201 r4 vSelectorDifficulty gHubLibraryChanged Choose1, All Difficulties|Easy|Medium|Hard
    Gui, Add, DropDownList, x400 y269 w209 r3 vSelectorScriptFamily gHubLibraryChanged Choose1, All Types|Standard|MES
    ; LVS_EX_LABELTIP (0x4000) lets Windows reveal the rare very long
    ; script name on hover without making the Setup column disappear.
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
    Gui, Font, s10 Norm c253952, Segoe UI
    Gui, Add, Text, x190 y754 w419 h21 vHubLibraryCount BackgroundFFFFFF,
    Gui, Font, s10 Bold c253952, Segoe UI
    Gui, Add, Text, x190 y775 w419 h20 +0x1 vHubDifficultyLegendTitle BackgroundFFFFFF, SETUP DIFFICULTY
    ; Legend group is horizontally centered under the entire list width.
    Gui, Add, Picture, x236 y798 w18 h18 vHubLegendMarkerEasy gHubQuickDifficultyEasy, % A_ScriptDir . "\Assets\UI\difficulty-clear-easy.ico"
    Gui, Font, s10 Bold c08734E, Segoe UI
    Gui, Add, Text, x259 y792 w47 h27 +0x200 vHubLibraryLegendEasy gHubQuickDifficultyEasy BackgroundFFFFFF, Easy
    Gui, Add, Picture, x342 y798 w18 h18 vHubLegendMarkerIntermediate gHubQuickDifficultyIntermediate, % A_ScriptDir . "\Assets\UI\difficulty-clear-intermediate.ico"
    Gui, Font, s10 Bold c98530A, Segoe UI
    Gui, Add, Text, x365 y792 w72 h27 +0x200 vHubLibraryLegendIntermediate gHubQuickDifficultyIntermediate BackgroundFFFFFF, Medium
    Gui, Add, Picture, x462 y798 w18 h18 vHubLegendMarkerHard gHubQuickDifficultyHard, % A_ScriptDir . "\Assets\UI\difficulty-clear-hard.ico"
    Gui, Font, s10 Bold cB83232, Segoe UI
    Gui, Add, Text, x485 y792 w66 h27 +0x200 vHubLibraryLegendHard gHubQuickDifficultyHard BackgroundFFFFFF, Hard
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x621 y485 w402 h64 Center +Wrap vHubLibraryEmpty BackgroundFFFFFF, Select a script to read its complete Overview and Setup Guide.
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x621 y772 w194 h40 gHubAddFavorite vHubPreviewFavorite, Add Favorite
    Gui, Add, Button, x829 y772 w194 h40 gHubOpenScript +0xB hwndHubPreviewLaunchHwnd vHubPreviewLaunch, Open Script / Setup
    LLARS_VisualRegisterButton(HubPreviewLaunchHwnd, "Open Script / Setup", true)
    Gui, Font, s10 Norm c152039, Segoe UI

    ; DETAILS — the selected script owns the whole content workspace.
    Gui, Font, s10 Norm c15253E, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y109 w142 h32 gHubBackResults vHubBackLibrary, Back to Results
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x389 y116 w480 h26 vHubDetailsCrumb BackgroundFFFFFF, SCRIPT DETAILS
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y152 w201 h41 gHubDetailsOverview vHubDetailsNavOverview, Overview
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x450 y152 w201 h41 gHubDetailsSetup vHubDetailsNavSetup, Setup Guide
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x670 y152 w201 h41 gHubDetailsManage vHubDetailsNavManage, Share / Manage
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, Text, x230 y197 w201 h4 Disabled BackgroundADDE8A vHubDetailsLineOverview
    Gui, Add, Text, x450 y197 w201 h4 Disabled BackgroundADDE8A vHubDetailsLineSetup
    Gui, Add, Text, x670 y197 w201 h4 Disabled BackgroundADDE8A vHubDetailsLineManage
    Gui, Font, s18 Bold c15253E, Segoe UI
    Gui, Add, Text, x230 y218 w640 h42 +Wrap vHubDetailName BackgroundFFFFFF,
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y265 w440 h24 vHubDetailCategory BackgroundFFFFFF,
    Gui, Font, s10 Bold c0B765C, Segoe UI
    Gui, Add, Text, x681 y265 w190 h25 vHubDifficultyEasy BackgroundFFFFFF,
    Gui, Font, s10 Bold c98530A, Segoe UI
    Gui, Add, Text, x681 y265 w190 h25 vHubDifficultyIntermediate BackgroundFFFFFF,
    Gui, Font, s10 Bold cC13939, Segoe UI
    Gui, Add, Text, x681 y265 w190 h25 vHubDifficultyHard BackgroundFFFFFF,
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y294 w640 h23 vHubDetailAuthor BackgroundFFFFFF,
    Gui, Add, Text, x230 y324 w641 h1 Disabled BackgroundDCE4ED vHubDetailSeparator

    ; OVERVIEW: natural reading order and no fixed-height empty description box.
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y340 w430 h22 +0x200 vHubOverviewHeading BackgroundFFFFFF, WHAT THIS SCRIPT DOES
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x670 y340 w201 h28 gHubReadDescription vHubFullDescriptionButton, Read Full Description
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s11 Norm c152039, Segoe UI
    Gui, Add, Text, x230 y371 w640 h60 +Wrap vHubOverviewDescription BackgroundFFFFFF,
    Gui, Add, Edit, x230 y371 w640 h94 ReadOnly +VScroll -WantReturn -E0x200 vHubOverviewLong BackgroundFFFFFF,
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y468 w640 h22 +0x200 vHubOverviewSettingsHead BackgroundFFFFFF, REQUIRES AREAS
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y497 w640 h28 vHubOverviewSettings BackgroundFFFFFF,
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y537 w640 h30 vHubOverviewHint BackgroundFFFFFF, Review the Setup Guide before using a script for the first time.
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y706 w201 h42 gHubAddFavorite vHubDetailFavorite, Add Favorite
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x670 y706 w201 h42 gHubOpenScript +0xB hwndHubDetailRunButtonHwnd vHubDetailRunButton, Open Script / Setup
    LLARS_VisualRegisterButton(HubDetailRunButtonHwnd, "Open Script / Setup", true)
    Gui, Font, s10 Norm c152039, Segoe UI

    ; SETUP: a large single guide plus related actions.
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y344 w635 h22 +0x200 vHubSetupHeader BackgroundFFFFFF, SCRIPT REQUIREMENTS & INSTRUCTIONS
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y376 w640 h28 +Wrap vHubSetupSummary BackgroundFFFFFF,
    Gui, Font, s10 Norm c152039, Segoe UI
    richModule := DllCall("GetModuleHandleW", "WStr", "Msftedit.dll", "Ptr")
    if (!richModule)
        richModule := DllCall("LoadLibraryW", "WStr", "Msftedit.dll", "Ptr")
    LLARS_HubGuideRich := !!richModule
    if (LLARS_HubGuideRich)
        Gui, Add, Custom, ClassRICHEDIT50W x230 y409 w640 h164 +0x844 +VScroll vHubSetupGuide hwndLLARS_HubGuideHwnd
    else
        Gui, Add, Edit, x230 y409 w640 h164 ReadOnly +VScroll -WantReturn vHubSetupGuidePlain hwndLLARS_HubGuideHwnd,
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y706 w183 h42 gSelectorReadGuide vHubSetupRead, Open Full Guide
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x457 y706 w183 h42 gSelectorOpenConfig vHubSetupConfig, Review Configuration
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x686 y706 w185 h42 gHubOpenScript +0xB hwndHubSetupLaunchHwnd vHubSetupLaunch, Open Script / Setup
    LLARS_VisualRegisterButton(HubSetupLaunchHwnd, "Open Script / Setup", true)
    Gui, Font, s10 Norm c152039, Segoe UI

    ; MANAGE: provenance and sharing tools with no nested settings dialog.
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y344 w640 h23 vHubManageHeader BackgroundFFFFFF, SCRIPT SOURCE & OWNERSHIP
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y376 w640 h40 +Wrap vHubManageSource BackgroundFFFFFF,
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y439 w640 h23 vHubManagePathLabel BackgroundFFFFFF, FILE LOCATION
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y465 w640 h45 +Wrap vHubManagePath BackgroundFFFFFF,
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y518 w640 h50 +Wrap vHubManageNote BackgroundFFFFFF,
    ; Private per-script notes live outside script directories and exports.
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y625 w183 h38 gHubPersonalNotesOpen vHubManagePersonalNotes, Personal Notes
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y706 w183 h42 gSelectorExportPackage vHubManageExport, Export Script ZIP
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x457 y706 w183 h42 gSelectorOpenFolder vHubManageFolder, Open Folder
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x686 y706 w185 h42 gSelectorEditManaged vHubManageEdit, Edit Imported Script
    Gui, Font, s10 Norm c152039, Segoe UI

    ; SETTINGS — one consistent hub for installation-wide tools. Script-local
    ; configuration remains in each script's own Setup window.
    Gui, Font, s20 Bold c15253E, Segoe UI
    Gui, Add, Text, x230 y120 w770 h43 vHubSettingsTitle BackgroundFFFFFF, Settings && Support
    Gui, Font, s11 Norm c253952, Segoe UI
    Gui, Add, Text, x230 y165 w770 h58 +Wrap vHubSettingsIntro BackgroundFFFFFF, Personalize the Launcher, review shared settings and maintain your installation. Global hotkey changes take effect when scripts restart.
    Gui, Add, Text, x230 y229 w770 h1 Disabled BackgroundDCE4ED vHubSettingsLine
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y243 w770 h25 vHubSettingsPersonalTitle BackgroundFFFFFF, APPEARANCE
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y276 w218 h42 gHubSettingsHeader vHubSettingsAppearance, Header Appearance
    Gui, Font, s11 Norm c152039, Segoe UI
    Gui, Add, Text, x468 y277 w525 h42 +Wrap vHubSettingsAppearanceNote BackgroundFFFFFF, Choose a banner or rotate the 15 approved header designs.
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y339 w770 h24 vHubSettingsInputTitle BackgroundFFFFFF, INPUT && CONTROLS
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y372 w218 h42 gHubSettingsInput vHubSettingsInputButton, Input Settings
    Gui, Font, s11 Norm c152039, Segoe UI
    Gui, Add, Text, x468 y371 w525 h48 +Wrap vHubSettingsInputNote BackgroundFFFFFF, Natural movement is built in. Use Input Settings to inspect AHI device routing or select Standard AutoHotkey compatibility input.
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y432 w770 h24 vHubSettingsSharedTitle BackgroundFFFFFF, LLARS-WIDE CONFIGURATION
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y465 w184 h42 gHubSettingsGlobalHotkeys vHubSettingsHotkeysButton, Global Hotkeys
    Gui, Add, Button, x424 y465 w184 h42 gHubSettingsTargeting vHubSettingsTargetingWideButton, Window Targeting
    Gui, Add, Button, x618 y465 w184 h42 gHubSettingsConfig vHubSettingsConfigButton, View LLARS Config
    Gui, Add, Button, x812 y465 w184 h42 gHubSettingsBackup vHubSettingsBackupButton, Backup Config + Notes
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y534 w770 h24 vHubSettingsMaintainTitle BackgroundFFFFFF, MAINTENANCE
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y568 w218 h42 gHubSettingsVerify vHubSettingsVerifyButton, Verify LLARS Files
    Gui, Add, Button, x468 y568 w218 h42 gHubSettingsUpdate vHubSettingsUpdateButton, Latest Releases
    Gui, Add, Button, x706 y568 w218 h42 gHubSettingsFolder vHubSettingsFolderButton, Project Folder
    Gui, Font, s11 Bold c253952, Segoe UI
    Gui, Add, Text, x230 y644 w770 h24 vHubSettingsHelpTitle BackgroundFFFFFF, COMMUNITY && LICENSE
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x230 y676 w218 h42 gHubSettingsDiscord vHubSettingsDiscordButton, Discord Support
    Gui, Add, Button, x468 y676 w218 h42 gHubSettingsLicense vHubSettingsLicenseButton, MIT License
    ; Color-accented, text-first About strip, below (not inside) Community & License.
    ; Native controls supply the subtle color; no giant background illustration.
    Gui, Add, Text, x214 y740 w795 h82 Disabled BackgroundEFF8F4 vHubSettingsAboutPanel
    Gui, Add, Text, x214 y740 w5 h82 Disabled Background26896D vHubSettingsAboutBorder
    Gui, Add, Text, x219 y740 w790 h3 Disabled Background9DDAC3 vHubSettingsAboutTop
    Gui, Add, Text, x481 y753 w1 h55 Disabled BackgroundC2DDD2 vHubSettingsAboutDivider
    Gui, Font, s16 Bold c173E57, Segoe UI
    Gui, Add, Text, x234 y747 w230 h30 vHubSettingsAboutTitle BackgroundEFF8F4, ABOUT LLARS
    Gui, Add, Text, x234 y780 w100 h3 Disabled Background32A979 vHubSettingsAboutAccent
    Gui, Font, s10 Bold c287960, Segoe UI
    Gui, Add, Text, x234 y793 w236 h23 vHubSettingsAboutText BackgroundEFF8F4, Created by Gubna  ·  Since 2023
    Gui, Font, s13 Bold c13536B, Segoe UI
    Gui, Add, Text, x503 y745 w490 h29 vHubSettingsAboutText2 BackgroundEFF8F4, YOUR SCRIPTS. YOUR MACHINE.
    Gui, Font, s10 Norm c287960, Segoe UI
    Gui, Add, Text, x503 y777 w490 h21 vHubSettingsAboutLine3 BackgroundEFF8F4, Free and open-source under the MIT License.
    Gui, Font, s10 Norm c315D70, Segoe UI
    Gui, Add, Text, x503 y797 w490 h23 vHubSettingsAboutLine4 BackgroundEFF8F4, Your scripts stay local unless you choose to share them.
    Gui, Font, s10 Norm c152039, Segoe UI

    ; IN-LIBRARY PROFILE — centered identity and a full-height document.
    ; Every identity line uses the identical 402px centerline. Category and
    ; difficulty are centered on their own lines, not uneven half-columns.
    ; Requirements have a real label and a separate centered value.
    Gui, Add, Text, x615 y197 w1 h563 Disabled BackgroundD7E0EB vHubPreviewDivider
    Gui, Font, s16 Bold c152039, Segoe UI
    Gui, Add, Text, x621 y105 w402 h46 +0x1 +Wrap vHubPreviewName BackgroundFFFFFF,
    Gui, Font, s9 Bold c08734E, Segoe UI
    Gui, Add, Text, x621 y154 w402 h19 +0x1 vHubPreviewSource BackgroundFFFFFF,
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Add, Text, x621 y177 w402 h22 +0x1 vHubPreviewAuthor BackgroundFFFFFF,
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Text, x621 y200 w402 h22 +0x1 vHubPreviewCategory BackgroundFFFFFF,
    Gui, Font, s10 Bold c08734E, Segoe UI
    Gui, Add, Text, x621 y223 w402 h22 +0x1 vHubPreviewDifficultyEasy BackgroundFFFFFF,
    Gui, Font, s10 Bold c98530A, Segoe UI
    Gui, Add, Text, x621 y223 w402 h22 +0x1 vHubPreviewDifficultyIntermediate BackgroundFFFFFF,
    Gui, Font, s10 Bold cB83232, Segoe UI
    Gui, Add, Text, x621 y223 w402 h22 +0x1 vHubPreviewDifficultyHard BackgroundFFFFFF,
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Add, Text, x621 y247 w402 h20 +0x1 vHubPreviewRequiresLabel BackgroundFFFFFF, REQUIRED CONFIGURATION
    Gui, Font, s10 Norm c152039, Segoe UI
    Gui, Add, Text, x621 y269 w402 h26 +0x1 +Wrap vHubPreviewConfig BackgroundFFFFFF,
    Gui, Add, Text, x621 y298 w402 h1 Disabled BackgroundDCE4ED vHubPreviewDividerTop
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x621 y306 w126 h35 gHubPreviewOverview vHubPreviewTabOverview, Overview
    Gui, Add, Button, x759 y306 w126 h35 gHubPreviewShowGuide vHubPreviewTabGuide, Setup Checklist
    Gui, Add, Button, x897 y306 w126 h35 gHubPreviewShowInfo vHubPreviewTabInfo, Script Info
    Gui, Add, Text, x621 y345 w126 h3 Disabled BackgroundADDE8A vHubPreviewLineOverview
    Gui, Add, Text, x759 y345 w126 h3 Disabled BackgroundADDE8A vHubPreviewLineGuide
    Gui, Add, Text, x897 y345 w126 h3 Disabled BackgroundADDE8A vHubPreviewLineInfo
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Add, Text, x621 y359 w402 h23 vHubPreviewDescHead BackgroundFFFFFF, COMPLETE OVERVIEW
    Gui, Add, Text, x621 y359 w402 h23 vHubPreviewInfoHead BackgroundFFFFFF, SCRIPT INFORMATION && SHARING
    ; An additive action, without changing the existing Info heading/bolding.
    Gui, Font, s9 Bold c152039, Segoe UI
    Gui, Add, Button, x906 y356 w117 h27 gHubPersonalNotesOpen vHubPreviewNotes, Personal Notes
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Add, Text, x621 y359 w402 h23 vHubPreviewGuideHead BackgroundFFFFFF, SETUP CHECKLIST
    ; The main Library is the usual browsing path. Put its configuration
    ; review here rather than only in the separately navigated full Details.
    ; Only one compact action occupies this heading's right edge at a time:
    ; Review Configuration on Overview/Checklist, Personal Notes on Info.
    Gui, Font, s9 Bold c152039, Segoe UI
    Gui, Add, Button, x855 y356 w168 h27 gSelectorOpenConfig vHubPreviewReviewConfig, Review Configuration
    Gui, Font, s10 Bold c40546A, Segoe UI
    Gui, Font, s11 Norm c152039, Segoe UI
    ; One scrollable reader keeps the original Setup text emphasis across tabs.
    LLARS_HubPreviewReaderRich := !!richModule
    if (LLARS_HubPreviewReaderRich)
        Gui, Add, Custom, ClassRICHEDIT50W x621 y385 w402 h379 +0x844 +VScroll vHubPreviewReader hwndLLARS_HubPreviewReaderHwnd
    else
        Gui, Add, Edit, x621 y385 w402 h379 ReadOnly +VScroll -WantReturn -E0x200 vHubPreviewReader hwndLLARS_HubPreviewReaderHwnd BackgroundFFFFFF,
    ; Accept full imported instructions in both reader types.
    DllCall("user32\SendMessageW", "Ptr", LLARS_HubPreviewReaderHwnd, "UInt", 0x00C5, "Ptr", 500000, "Ptr", 0)
    Gui, Font, s10 Bold c152039, Segoe UI
    Gui, Add, Button, x621 y724 w194 h34 gSelectorExportPackage vHubPreviewExport, Export Script ZIP
    Gui, Add, Button, x829 y724 w194 h34 gSelectorEditManaged vHubPreviewEdit, Edit Imported Script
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
    LLARS_HubRecentRefresh()
    LLARS_HubFilter()
    LLARS_HubPage("Home")
    if LLARS_SelectorLoadWindowPosition(posX, posY)
        showWhere := "w1040 h824 x" . posX . " y" . posY
    else
        showWhere := "w1040 h824 Center"
    ; The launcher deliberately retains Windows-native button painting.
    launcherWindowTitle := "LLARS Launcher v" . LLARS_GetVersion()
    Gui, Show, %showWhere%, %launcherWindowTitle%
    LLARS_VisualWindow(LLARSSelectorHwnd)
    LLARS_HideUpdateCheckSplash()
    LLARS_VisualMainIcon(LLARSSelectorHwnd, A_ScriptDir)
    CheckPOS(LLARSSelectorHwnd)
    LLARS_SelectorSavePosition(LLARSSelectorHwnd)
    GuiControl, 1:Focus, HubNavHome
    LLARS_HubPaintActionButtons()
    LLARS_VisualPaintReady(LLARSSelectorHwnd)
}

LLARS_HubPage(page)
{
    global LLARS_HubCurrentPage, LLARS_HubSelected, LLARS_HubGuideRich
    global LLARS_HubPreviewReaderDocument
    if (page = "Details")
    {
        if (!IsObject(LLARS_SelectorGetRecord(LLARS_HubSelected)))
            page := "Library"
    }
    LLARS_HubCurrentPage := page
    if (page = "Home")
        LLARS_HubRecentRefresh()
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
    library := ["HubLibrarySurface", "HubLibraryTitle", "HubLibrarySubtitle", "SelectorSearch", "HubLibraryClear", "SelectorView", "SelectorCategory", "SelectorDifficulty", "SelectorScriptFamily", "HubLibraryLV", "HubLibraryCount", "HubDifficultyLegendTitle", "HubLibraryLegendEasy", "HubLibraryLegendIntermediate", "HubLibraryLegendHard", "HubLegendMarkerEasy", "HubLegendMarkerIntermediate", "HubLegendMarkerHard", "HubLibraryEmpty", "HubPreviewFavorite", "HubPreviewLaunch", "HubPreviewDivider", "HubPreviewDividerTop", "HubPreviewName", "HubPreviewSource", "HubPreviewCategory", "HubPreviewRequiresLabel", "HubPreviewDifficultyEasy", "HubPreviewDifficultyIntermediate", "HubPreviewDifficultyHard", "HubPreviewAuthor", "HubPreviewTabOverview", "HubPreviewTabGuide", "HubPreviewTabInfo", "HubPreviewLineOverview", "HubPreviewLineGuide", "HubPreviewLineInfo", "HubPreviewDescHead", "HubPreviewGuideHead", "HubPreviewInfoHead", "HubPreviewExport", "HubPreviewEdit", "HubPreviewNotes", "HubPreviewReviewConfig", "HubPreviewReader", "HubPreviewConfig"]
    settings := ["HubSettingsSurface", "HubSettingsTitle", "HubSettingsIntro", "HubSettingsLine", "HubSettingsPersonalTitle", "HubSettingsAppearance", "HubSettingsAppearanceNote", "HubSettingsInputTitle", "HubSettingsInputButton", "HubSettingsInputNote", "HubSettingsSharedTitle", "HubSettingsHotkeysButton", "HubSettingsTargetingWideButton", "HubSettingsConfigButton", "HubSettingsBackupButton", "HubSettingsMaintainTitle", "HubSettingsVerifyButton", "HubSettingsUpdateButton", "HubSettingsFolderButton", "HubSettingsHelpTitle", "HubSettingsDiscordButton", "HubSettingsLicenseButton", "HubSettingsAboutPanel", "HubSettingsAboutBorder", "HubSettingsAboutTop", "HubSettingsAboutDivider", "HubSettingsAboutTitle", "HubSettingsAboutAccent", "HubSettingsAboutText", "HubSettingsAboutText2", "HubSettingsAboutLine3", "HubSettingsAboutLine4"]
    details := ["HubDetailsSurface", "HubBackLibrary", "HubDetailsCrumb", "HubDetailsNavOverview", "HubDetailsNavSetup", "HubDetailsNavManage", "HubDetailsLineOverview", "HubDetailsLineSetup", "HubDetailsLineManage", "HubDetailName", "HubDetailCategory", "HubDifficultyEasy", "HubDifficultyIntermediate", "HubDifficultyHard", "HubDetailAuthor", "HubDetailSeparator", "HubOverviewHeading", "HubFullDescriptionButton", "HubOverviewDescription", "HubOverviewLong", "HubOverviewSettingsHead", "HubOverviewSettings", "HubOverviewHint", "HubDetailFavorite", "HubDetailRunButton", "HubSetupHeader", "HubSetupSummary", "HubSetupGuide", "HubSetupRead", "HubSetupConfig", "HubSetupLaunch", "HubManageHeader", "HubManageSource", "HubManagePathLabel", "HubManagePath", "HubManageNote", "HubManagePersonalNotes", "HubManageExport", "HubManageFolder", "HubManageEdit"]
    if (!LLARS_HubGuideRich)
    {
        for i, item in details
            if (item = "HubSetupGuide")
                details[i] := "HubSetupGuidePlain"
    }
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
    for _, item in details
    {
        if (page = "Details")
            GuiControl, 1:Show, %item%
        else
            GuiControl, 1:Hide, %item%
    }
    for _, item in settings
    {
        if (page = "Settings")
            GuiControl, 1:Show, %item%
        else
            GuiControl, 1:Hide, %item%
    }
    if (page = "Details")
    {
        LLARS_HubDetailsUpdate()
        LLARS_HubTabActivate()
    }
    LLARS_HubNavigationUpdate()
    LLARS_HubRefreshButtons()
    LLARS_HubPaintActionButtons()
    if (page = "Library")
    {
        ; Full-window LLARS_VisualPaintReady uses RDW_ERASE|RDW_ALLCHILDREN.
        ; Loading a hidden/newly shown reader BEFORE that paint caused its
        ; first visible document to remain white until a tab was clicked.
        ; Rebind the active tab AFTER the page's final paint, even when its
        ; name/tab text match the reader cache from a previous page visit.
        ; This is the SAME native Edit path used by working tab clicks.
        LLARS_HubPreviewReaderDocument := ""
        LLARS_HubPreviewUpdate()
    }
}

; Register only opted-in launcher actions on their actual visible HWNDs.
; This is called after the GUI is shown and after page transitions, because
; some Windows themes defer drawing hidden owner-drawn controls until show.
LLARS_HubPaintActionButtons()
{
    global LLARSSelectorCloseHwnd
    ; Repaint the native danger action on page changes just like the primary
    ; open/setup buttons. The registry is HWND-scoped: no other rail buttons
    ; inherit this style.
    if (LLARSSelectorCloseHwnd && DllCall("user32\IsWindow", "Ptr", LLARSSelectorCloseHwnd))
    {
        LLARS_VisualRegisterButton(LLARSSelectorCloseHwnd, "Exit LLARS", true)
        if (DllCall("user32\IsWindowVisible", "Ptr", LLARSSelectorCloseHwnd))
            DllCall("user32\RedrawWindow", "Ptr", LLARSSelectorCloseHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x105)
    }
    for _, control in ["HubNavHome", "HubPreviewLaunch", "HubDetailRunButton"
                     , "HubSetupLaunch", "HubHomeRecentOpen", "HubHomeFavoriteOpen"]
    {
        GuiControlGet, target, 1:Hwnd, %control%
        if (!target || !DllCall("user32\IsWindow", "Ptr", target))
            continue
        caption := (control = "HubNavHome") ? "Home" : "Open Script / Setup"
        LLARS_VisualRegisterButton(target, caption, true)
        if (DllCall("user32\IsWindowVisible", "Ptr", target))
            DllCall("user32\RedrawWindow", "Ptr", target, "Ptr", 0, "Ptr", 0, "UInt", 0x105)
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
    }
}

LLARS_HubNavigationUpdate()
{
    global LLARS_HubCurrentPage
    page := LLARS_HubCurrentPage
    ; Navigation is always a real button. The filled accent role makes the
    ; current destination obvious even when Windows changes its theme.
    GuiControlGet, currentView, 1:, SelectorView
    activeNav := page = "Home" ? "Home" : (page = "Settings" ? "Settings" : (currentView = "Favorites" ? "Favorites" : (currentView = "My Scripts" ? "MyScripts" : "Library")))
    for name, label in {Home:"Home", Library:"Script Library", Favorites:"Favorites", MyScripts:"My Scripts", Settings:"Settings"}
    {
        control := "HubNav" . name
        accent := "HubRail" . name
        border := "HubNavBorder" . name
        GuiControl, 1:, %control%, %label%
        LLARS_VisualSetLauncherActive(control, name = activeNav)
        if (name = activeNav)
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

; Home lists are shortcuts into the accepted Library, not an alternate
; Script Details surface. The existing launch guard remains authoritative.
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
        GuiControl, 1:Show, HubPreviewFavorite
        GuiControl, 1:Hide, HubLibraryEmpty
        if !LLARS_HubLibraryHighlight(LLARS_HubSelected)
        {
            LV_Modify(1, "Select Focus")
            LV_GetText(name, 1, 1)
            if (LLARS_HubCurrentPage != "Details")
                LLARS_HubSelect(name)
        }
    }
    else
    {
        if (LLARS_HubCurrentPage != "Details")
            LLARS_HubSelected := ""
        GuiControl, 1:Hide, HubPreviewFavorite
        GuiControl, 1:Show, HubLibraryEmpty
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
    global LLARS_HubSelected, LLARS_HubCurrentTab, LLARS_HubCurrentPage, LLARS_HubPreviewTab, scriptArray
    global LLARS_HubPreviewReaderDocument, LLARS_HubPreviewReaderText, LLARS_HubPreviewReaderScroll
    if !IsObject(LLARS_SelectorGetRecord(name))
        return false
    if (LLARS_HubSelected != name)
    {
        LLARS_HubCurrentTab := 1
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

LLARS_HubShowDetails()
{
    global LLARS_HubSelected
    if (!IsObject(LLARS_SelectorGetRecord(LLARS_HubSelected)))
    {
        LLARS_HubPage("Library")
        return
    }
    LLARS_HubPage("Details")
}

LLARS_HubTab(index)
{
    global LLARS_HubCurrentTab
    if (index < 1 || index > 3)
        index := 1
    LLARS_HubCurrentTab := index
    LLARS_HubTabActivate()
}

LLARS_HubTabActivate()
{
    global LLARS_HubCurrentPage, LLARS_HubCurrentTab, LLARS_HubLong, LLARS_HubHideHint, LLARS_HubGuideHwnd, LLARS_HubGuideRich
    if (LLARS_HubCurrentPage != "Details")
        return
    overview := ["HubOverviewHeading", "HubFullDescriptionButton", "HubOverviewDescription", "HubOverviewLong", "HubOverviewSettingsHead", "HubOverviewSettings", "HubOverviewHint", "HubDetailFavorite", "HubDetailRunButton"]
    setup := ["HubSetupHeader", "HubSetupSummary", "HubSetupGuide", "HubSetupRead", "HubSetupConfig", "HubSetupLaunch"]
    manage := ["HubManageHeader", "HubManageSource", "HubManagePathLabel", "HubManagePath", "HubManageNote", "HubManagePersonalNotes", "HubManageExport", "HubManageFolder", "HubManageEdit"]
    if (!LLARS_HubGuideRich)
    {
        for i, item in setup
            if (item = "HubSetupGuide")
                setup[i] := "HubSetupGuidePlain"
    }
    for pane, controls in [overview, setup, manage]
    {
        for _, name in controls
        {
            if (pane = LLARS_HubCurrentTab)
                GuiControl, 1:Show, %name%
            else
                GuiControl, 1:Hide, %name%
        }
    }
    for num, label in ["Overview", "Setup", "Manage"]
    {
        name := "HubDetailsLine" . label
        button := "HubDetailsNav" . label
        caption := num = 1 ? "Overview" : (num = 2 ? "Setup Guide" : "Share / Manage")
        GuiControl, 1:, %button%, %caption%
        LLARS_VisualSetLauncherActive(button, num = LLARS_HubCurrentTab)
        if (num = LLARS_HubCurrentTab)
            GuiControl, 1:Show, %name%
        else
            GuiControl, 1:Hide, %name%
    }
    if (LLARS_HubCurrentTab = 1)
    {
        if (LLARS_HubLong)
            GuiControl, 1:Hide, HubOverviewDescription
        else
            GuiControl, 1:Hide, HubOverviewLong
        if (LLARS_HubHideHint)
            GuiControl, 1:Hide, HubOverviewHint
        if (!LLARS_HubLong)
            GuiControl, 1:Hide, HubFullDescriptionButton
    }
    if (LLARS_HubCurrentTab = 2 && LLARS_HubGuideHwnd)
    {
        ; Keep the guide at the start with no auto-selected text.
        DllCall("SendMessageW", "Ptr", LLARS_HubGuideHwnd, "UInt", 0x00B1, "Ptr", 0, "Ptr", 0)
        DllCall("SendMessageW", "Ptr", LLARS_HubGuideHwnd, "UInt", 0x0115, "Ptr", 6, "Ptr", 0)
    }
    LLARS_HubRefreshButtons()
}

LLARS_HubDetailsUpdate()
{
    global LLARS_HubSelected, LLARS_HubLong, LLARS_HubHideHint, LLARS_HubCurrentPage, LLARS_HubCurrentTab, LLARS_HubGuideRich, LLARS_HubGuideHwnd
    rec := LLARS_SelectorGetRecord(LLARS_HubSelected)
    if !IsObject(rec)
        return
    title := StrReplace(rec.Name, "&", "&&")
    GuiControl, 1:, HubDetailsCrumb, SCRIPT DETAILS
    GuiControl, 1:, HubDetailName, %title%
    nameHeight := Max(42, Min(73, LLARS_SelectorDescriptionHeight(rec.Name, 632, 18, 700)))
    metaY := 218 + nameHeight + 4
    authorY := metaY + 29
    dividerY := authorY + 30
    sectionY := dividerY + 15
    descriptionY := sectionY + 31
    GuiControl, 1:Move, HubDetailName, % "x230 y218 w640 h" . nameHeight
    GuiControl, 1:Move, HubDetailCategory, % "x230 y" . metaY . " w440 h24"
    for _, rank in ["Easy", "Intermediate", "Hard"]
    {
        name := "HubDifficulty" . rank
        GuiControl, 1:Move, %name%, % "x681 y" . metaY . " w190 h25"
    }
    GuiControl, 1:Move, HubDetailAuthor, % "x230 y" . authorY . " w640 h23"
    GuiControl, 1:Move, HubDetailSeparator, % "x230 y" . dividerY . " w641 h1"
    GuiControl, 1:Move, HubOverviewHeading, % "x230 y" . sectionY . " w420 h24"
    GuiControl, 1:Move, HubFullDescriptionButton, % "x687 y" . (sectionY - 4) . " w184 h30"
    GuiControl, 1:Move, HubSetupHeader, % "x230 y" . sectionY . " w640 h25"
    GuiControl, 1:Move, HubSetupSummary, % "x230 y" . (sectionY + 31) . " w640 h27"
    guideY := sectionY + 67
    guideControl := LLARS_HubGuideRich ? "HubSetupGuide" : "HubSetupGuidePlain"
    GuiControl, 1:Move, %guideControl%, % "x230 y" . guideY . " w640 h" . Max(130, 698 - guideY)
    GuiControl, 1:Move, HubManageHeader, % "x230 y" . sectionY . " w640 h25"
    GuiControl, 1:Move, HubManageSource, % "x230 y" . (sectionY + 32) . " w640 h48"
    GuiControl, 1:Move, HubManagePathLabel, % "x230 y" . (sectionY + 82) . " w640 h25"
    GuiControl, 1:Move, HubManagePath, % "x230 y" . (sectionY + 109) . " w640 h40"
    GuiControl, 1:Move, HubManageNote, % "x230 y" . (sectionY + 157) . " w640 h45"
    kind := rec.ScriptFamily = "Menu Entry Swapper" ? "  |  Menu Entry Swapper" : ""
    GuiControl, 1:, HubDetailCategory, % rec.Category . kind
    for _, rank in ["Easy", "Intermediate", "Hard"]
    {
        control := "HubDifficulty" . rank
        if (rec.Difficulty = rank)
        {
            GuiControl, 1:, %control%, % LLARS_HubDifficultyLabel(rank) . " setup"
            GuiControl, 1:Show, %control%
        }
        else
            GuiControl, 1:Hide, %control%
    }
    author := rec.HasKey("Author") ? (Trim(rec.Author) != "" ? rec.Author : "Unknown creator") : "Gubna"
    origin := LLARS_HubOfficial(rec) ? (rec.HasKey("OfficialMatch") && rec.OfficialMatch ? "Official LLARS code match" : "Official LLARS (Gubna)") : (rec.HasKey("Origin") && rec.Origin = "Package" ? "Community package" : "User-created script")
    GuiControl, 1:, HubDetailAuthor, % "Author - " . author . "   |   " . origin
    info := Trim(rec.Description)
    height := LLARS_SelectorDescriptionHeight(info, 622, 11)
    LLARS_HubLong := height > 188
    if (LLARS_HubLong && LLARS_HubCurrentTab = 1 && LLARS_HubCurrentPage = "Details")
        GuiControl, 1:Show, HubFullDescriptionButton
    else
        GuiControl, 1:Hide, HubFullDescriptionButton
    GuiControl, 1:, HubOverviewDescription, % StrReplace(info, "&", "&&")
    GuiControl, 1:, HubOverviewLong, %info%
    if (LLARS_HubLong)
        height := 188
    else
        height := Max(30, height)
    GuiControl, 1:Move, HubOverviewDescription, % "x230 y" . descriptionY . " w640 h" . height
    GuiControl, 1:Move, HubOverviewLong, % "x230 y" . descriptionY . " w640 h" . height
    summaryY := Min(615, descriptionY + height + 21)
    GuiControl, 1:Move, HubOverviewSettingsHead, % "x230 y" . summaryY . " w640 h23"
    GuiControl, 1:Move, HubOverviewSettings, % "x230 y" . (summaryY + 28) . " w640 h28"
    GuiControl, 1:Move, HubOverviewHint, % "x230 y" . (summaryY + 61) . " w640 h22"
    LLARS_HubHideHint := summaryY + 61 >= 699
    if (LLARS_HubHideHint)
        GuiControl, 1:Hide, HubOverviewHint
    else if (LLARS_HubCurrentPage = "Details" && LLARS_HubCurrentTab = 1)
        GuiControl, 1:Show, HubOverviewHint
    GuiControl, 1:, HubOverviewSettings, % LLARS_SelectorOverviewOptions(rec)
    GuiControl, 1:, HubSetupSummary, % LLARS_HubDifficultyLabel(rec.Difficulty) . " setup  |  " . LLARS_SelectorOverviewOptions(rec)
    guideText := LLARS_PackageGuideText(rec)
    if (LLARS_HubGuideRich)
    {
        ; Gameplay opens a fresh RichEdit per guide. The launcher reuses one,
        ; so clear its previous contents before appending formatted segments.
        DllCall("user32\SetWindowTextW", "Ptr", LLARS_HubGuideHwnd, "WStr", "")
        LLARS_LauncherGuideFormat(LLARS_HubGuideHwnd, guideText)
    }
    else
        GuiControl, 1:, HubSetupGuidePlain, %guideText%
    GuiControl, 1:, HubManageSource, % "Author - " . author . "   |   " . origin
    GuiControl, 1:, HubManagePath, % rec.RootDirectory . "\" . rec.RelativeDirectory . "\" . rec.FileName
    note := LLARS_PackageShareable(rec) ? "Share one or more scripts with Share Scripts. Review all files and private settings before sharing." : "Bundled LLARS scripts are not separately exportable. Use Create a Script for your own shareable projects."
    GuiControl, 1:, HubManageNote, %note%
    if LLARS_PackageShareable(rec)
    {
        GuiControl, 1:Show, HubManageExport
        GuiControl, 1:Move, HubManageFolder, x457 y706 w183 h42
    }
    else
    {
        GuiControl, 1:Hide, HubManageExport
        GuiControl, 1:Move, HubManageFolder, x230 y706 w183 h42
    }
    if LLARS_ImportIsManaged(rec)
        GuiControl, 1:Show, HubManageEdit
    else
        GuiControl, 1:Hide, HubManageEdit
    LLARS_HubFavoriteUpdate()
    if (LLARS_HubCurrentPage = "Details")
        LLARS_HubTabActivate()
}

LLARS_HubFavoriteUpdate()
{
    global LLARS_HubSelected, LLARS_SelectorFavorites
    if (LLARS_HubSelected = "")
        return
    text := LLARS_SelectorListContains(LLARS_SelectorFavorites, LLARS_HubSelected) ? "Remove Favorite" : "Add Favorite"
    GuiControl, 1:, HubDetailFavorite, %text%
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
        for _, control in ["HubPreviewName", "HubPreviewSource", "HubPreviewAuthor", "HubPreviewRequiresLabel", "HubPreviewCategory", "HubPreviewDifficultyEasy", "HubPreviewDifficultyIntermediate", "HubPreviewDifficultyHard", "HubPreviewTabOverview", "HubPreviewTabGuide", "HubPreviewTabInfo", "HubPreviewLineOverview", "HubPreviewLineGuide", "HubPreviewLineInfo", "HubPreviewDescHead", "HubPreviewGuideHead", "HubPreviewInfoHead", "HubPreviewExport", "HubPreviewEdit", "HubPreviewNotes", "HubPreviewReviewConfig", "HubPreviewReader", "HubPreviewConfig", "HubPreviewFavorite", "HubPreviewLaunch"]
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
    caps := rec.Capabilities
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
    global LLARS_HubCurrentPage, LLARS_HubPreviewTab, LLARS_HubSelected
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
    global LLARS_HubPreviewTab, LLARS_HubPreviewReaderHwnd, LLARS_HubPreviewReaderRich
    global LLARS_HubPreviewReaderDocument, LLARS_HubPreviewReaderText
    global LLARS_HubPreviewReaderScroll, LLARS_HubPreviewInfoText
    if (!IsObject(rec) || !LLARS_HubPreviewReaderHwnd)
        return
    titleHeight := Max(46, Min(76, LLARS_SelectorDescriptionHeight(rec.Name, 395, 16, 700)))
    delta := titleHeight - 46
    readerHeight := (LLARS_HubPreviewTab = 3 ? 333 : 379)
    GuiControl, 1:Move, HubPreviewReader, % "x621 y" . (385 + delta) . " w402 h" . Max(190, readerHeight - delta)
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

LLARS_HubDescriptionDialog()
{
    global LLARS_HubSelected, LLARS_HubDescriptionHwnd
    rec := LLARS_SelectorGetRecord(LLARS_HubSelected)
    if !IsObject(rec)
        return
    Gui, HubDescription:Destroy
    Gui, HubDescription:New, +Owner1 +OwnDialogs +ToolWindow +HwndLLARS_HubDescriptionHwnd, Script Description
    Gui, HubDescription:Margin, 18, 18
    Gui, HubDescription:Color, FFFFFF, FFFFFF
    Gui, HubDescription:Font, s14 Bold c15253E, Segoe UI
    Gui, HubDescription:Add, Text, x22 y22 w624 h42 +Wrap, % StrReplace(rec.Name, "&", "&&")
    Gui, HubDescription:Font, s10 Norm c152039, Segoe UI
    Gui, HubDescription:Add, Edit, x22 y73 w616 h320 +ReadOnly +VScroll -WantReturn, % rec.Description
    Gui, HubDescription:Add, Button, x508 y413 w130 h37 gHubDescriptionClose, Close
    Gui, HubDescription:Show, w660 h468 Center, Script Description
}


; Input Settings is shared with gameplay in LLARS_InputSettingsUI.ahk.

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
    GuiControl, 1:Move, HubPreviewName, % "x621 y105 w402 h" . titleHeight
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
        GuiControl, 1:Move, % rect.name, % "x" . x . " y" . (rect.y + delta) . " w" . w . " h" . h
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
    return A_AppData . "\LLARS\Personal Notes\" . Format("{:08X}{:08X}", a, b) . ".txt"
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
    Gui, HubNotes:Color, FFFFFF, FFFFFF
    Gui, HubNotes:Font, s15 Bold c15253E, Segoe UI
    Gui, HubNotes:Add, Text, x22 y18 w616 h34, Personal Notes
    Gui, HubNotes:Font, s11 Bold c08734E, Segoe UI
    Gui, HubNotes:Add, Text, x22 y53 w616 h28, % StrReplace(LLARS_HubNotesName, "&", "&&")
    Gui, HubNotes:Font, s9 Norm c40546A, Segoe UI
    Gui, HubNotes:Add, Text, x22 y86 w616 h42 +Wrap, Private notes for your own use. They do not change the script or its official setup instructions and are never included in Share Scripts packages.
    Gui, HubNotes:Font, s11 Norm c152039, Segoe UI
    Gui, HubNotes:Add, Edit, x22 y134 w616 h292 +VScroll -WantReturn vLLARS_HubNotesInput hwndLLARS_HubNotesEditHwnd, %noteText%
    Gui, HubNotes:Font, s10 Bold c152039, Segoe UI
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
    ; Write a neighboring temporary file before replacing the previous note.
    temp := path . ".pending"
    file := FileOpen(temp, "w", "UTF-8-RAW")
    if !IsObject(file)
    {
        MsgBox, 0x40010, Personal Notes, Could not save the notes file. The previous notes remain unchanged.
        return false
    }
    file.Write(text)
    file.Close()
    checkFile := FileOpen(temp, "r", "UTF-8")
    verified := IsObject(checkFile) ? checkFile.Read() : ""
    if IsObject(checkFile)
        checkFile.Close()
    if (verified != text)
    {
        FileDelete, %temp%
        MsgBox, 0x40010, Personal Notes, The notes were not completely written. Previous notes were preserved.
        return false
    }
    FileMove, %temp%, %path%, 1
    if (ErrorLevel)
    {
        FileDelete, %temp%
        MsgBox, 0x40010, Personal Notes, The notes could not be saved. Previous notes were preserved.
        return false
    }
    return true
}
