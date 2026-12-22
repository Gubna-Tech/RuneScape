; Launcher-only preferences, appearance, reset and read-only system report.

LLARS_LauncherPrefDefaults()
{
    return {startup_page:"Home", last_page:"Home", remember_filters:0
        , remember_position:1, always_on_top:1, confirm_exit:0
        , library_category:"All Categories", library_difficulty:"All Difficulties"
        , library_family:"All Types", tools_type:"All Types"
        , reader_delta:0, list_delta:0}
}

LLARS_LauncherPref(key)
{
    defaults := LLARS_LauncherPrefDefaults()
    if !defaults.HasKey(key)
        return ""
    value := LLARS_ConfigReadFile(A_ScriptDir . "\LLARS Config.ini", "Launcher", key, defaults[key])
    if (key = "startup_page")
        return LLARS_LauncherChoice(value, "Home|Script Library|Favorites|My Scripts|My Tools|Settings|Last visited page", defaults[key])
    if (key = "last_page")
        return LLARS_LauncherChoice(value, "Home|Script Library|Favorites|My Scripts|My Tools|Settings", defaults[key])
    if (key = "reader_delta")
        return LLARS_LauncherChoice(value, "-1|0|2|4", defaults[key]) + 0
    if (key = "list_delta")
        return LLARS_LauncherChoice(value, "-1|0|1", defaults[key]) + 0
    if (key = "library_difficulty")
        return LLARS_LauncherChoice(value, "All Difficulties|Easy|Medium|Hard", defaults[key])
    if (key = "library_family")
        return LLARS_LauncherChoice(value, "All Types|Standard|MES", defaults[key])
    if (key = "tools_type")
        return LLARS_LauncherChoice(value, "All Types|Applications|Scripts|Documents|Images|Other Files", defaults[key])
    if (key = "library_category")
        return value
    return LLARS_LauncherChoice(value, "0|1", defaults[key]) + 0
}

LLARS_LauncherChoice(value, choices, fallback)
{
    for _, choice in StrSplit(choices, "|")
        if (value = choice && value != "")
            return choice
    return fallback
}

; Stage all changed keys in a sibling INI. A failed write never replaces the
; active configuration, nor does resetting preferences recreate the whole INI.
LLARS_LauncherCommitPreferences(changes, ByRef error)
{
    error := ""
    previousCritical := A_IsCritical
    Critical, On
    path := A_ScriptDir . "\LLARS Config.ini"
    stage := path . ".prefs-" . DllCall("GetCurrentProcessId", "UInt") . "-" . A_TickCount . ".ini"
    FileCopy, %path%, %stage%, 0
    if ErrorLevel
    {
        error := "Could not prepare the settings file. Check folder permissions."
        Critical, %previousCritical%
        return false
    }
    ok := true
    for _, item in changes
    {
        if (item.Delete)
        {
            marker := "__LLARS_PREF_MISSING__"
            if (LLARS_ConfigReadFile(stage, item.Section, item.Key, marker) != marker)
                ok := LLARS_ConfigDeleteFile(stage, item.Section, item.Key)
            if (ok)
                ok := (LLARS_ConfigReadFile(stage, item.Section, item.Key, marker) = marker)
        }
        else
        {
            ok := LLARS_ConfigWriteFile(stage, item.Section, item.Key, item.Value)
            if (ok)
                ok := (LLARS_ConfigReadFile(stage, item.Section, item.Key, "__LLARS_PREF_MISSING__") = item.Value)
        }
        if (!ok)
            break
    }
    if (ok)
    {
        ; Flush the Windows profile cache before replacing the file.
        DllCall("kernel32\WritePrivateProfileStringW", "Ptr", 0, "Ptr", 0, "Ptr", 0, "WStr", stage)
        ok := !!DllCall("kernel32\MoveFileExW", "WStr", stage, "WStr", path, "UInt", 0x9, "Int")
    }
    if (!ok)
    {
        FileDelete, %stage%
        error := "Settings could not be saved. The existing configuration was not replaced."
        Critical, %previousCritical%
        return false
    }
    DllCall("kernel32\WritePrivateProfileStringW", "Ptr", 0, "Ptr", 0, "Ptr", 0, "WStr", path)
    LLARS_ConfigEnsureSectionSpacing(path)
    LLARS_ConfigInvalidateSnapshot(path)
    Critical, %previousCritical%
    return true
}

LLARS_LauncherPrefChanges(values)
{
    changes := []
    for key, value in values
        changes.Push({Section:"Launcher", Key:key, Value:value})
    return changes
}

LLARS_LauncherRestoreFilters(forceDefaults := false)
{
    global LLARS_SelectorCategoryOptions
    remember := !forceDefaults && LLARS_LauncherPref("remember_filters")
    category := remember ? LLARS_LauncherPref("library_category") : "All Categories"
    category := LLARS_LauncherChoice(category, LLARS_SelectorCategoryOptions, "All Categories")
    difficulty := remember ? LLARS_LauncherPref("library_difficulty") : "All Difficulties"
    family := remember ? LLARS_LauncherPref("library_family") : "All Types"
    toolsType := remember ? LLARS_LauncherPref("tools_type") : "All Types"
    GuiControl, 1:ChooseString, SelectorCategory, %category%
    GuiControl, 1:ChooseString, SelectorDifficulty, %difficulty%
    GuiControl, 1:ChooseString, SelectorScriptFamily, %family%
    GuiControl, 1:ChooseString, HubToolsTypeFilter, %toolsType%
}

LLARS_LauncherStartPage()
{
    page := LLARS_LauncherPref("startup_page")
    if (page = "Last visited page")
        page := LLARS_LauncherPref("last_page")
    LLARS_LauncherRestoreFilters()
    view := "All Scripts"
    if (page = "Favorites" || page = "My Scripts")
        view := page
    GuiControl, 1:ChooseString, SelectorView, %view%
    if (page = "My Tools")
    {
        LLARS_HubPage("Tools")
        return "HubNavMyTools"
    }
    if (page = "Settings")
    {
        LLARS_HubPage("Settings")
        return "HubNavSettings"
    }
    if (page = "Home")
    {
        LLARS_HubPage("Home")
        return "HubNavHome"
    }
    LLARS_HubPage("Library")
    return (page = "Favorites") ? "HubNavFavorites" : ((page = "My Scripts") ? "HubNavMyScripts" : "HubNavLibrary")
}

LLARS_LauncherSaveSession()
{
    global LLARSSelectorHwnd, LLARS_HubCurrentPage, LLARS_SelectorCategoryOptions
    if (!LLARSSelectorHwnd || !DllCall("user32\IsWindow", "Ptr", LLARSSelectorHwnd))
        return true
    LLARS_SelectorSavePosition(LLARSSelectorHwnd)
    values := {}
    if (LLARS_LauncherPref("startup_page") = "Last visited page")
    {
        page := LLARS_HubCurrentPage
        if (page = "Library")
        {
            GuiControlGet, view, 1:, SelectorView
            page := (view = "Favorites" || view = "My Scripts") ? view : "Script Library"
        }
        else if (page = "Tools")
            page := "My Tools"
        values.last_page := LLARS_LauncherChoice(page, "Home|Script Library|Favorites|My Scripts|My Tools|Settings", "Home")
    }
    if LLARS_LauncherPref("remember_filters")
    {
        GuiControlGet, category, 1:, SelectorCategory
        GuiControlGet, difficulty, 1:, SelectorDifficulty
        GuiControlGet, family, 1:, SelectorScriptFamily
        GuiControlGet, toolsType, 1:, HubToolsTypeFilter
        values.library_category := LLARS_LauncherChoice(category, LLARS_SelectorCategoryOptions, "All Categories")
        values.library_difficulty := LLARS_LauncherChoice(difficulty, "All Difficulties|Easy|Medium|Hard", "All Difficulties")
        values.library_family := LLARS_LauncherChoice(family, "All Types|Standard|MES", "All Types")
        values.tools_type := LLARS_LauncherChoice(toolsType, "All Types|Applications|Scripts|Documents|Images|Other Files", "All Types")
    }
    changes := LLARS_LauncherPrefChanges(values)
    if (!changes.Length())
        return true
    if !LLARS_LauncherCommitPreferences(changes, error)
    {
        MsgBox, 262192, Launcher Preferences, %error%
        return false
    }
    return true
}

LLARS_LauncherApplyBehavior()
{
    if LLARS_LauncherPref("always_on_top")
        Gui, 1:+AlwaysOnTop
    else
        Gui, 1:-AlwaysOnTop
}

LLARS_LauncherConfirmExit()
{
    if !LLARS_LauncherPref("confirm_exit")
        return true
    Gui, 1:+OwnDialogs
    MsgBox, 0x40124, Exit LLARS, Close the LLARS Launcher?
    IfMsgBox, Yes
        return true
    return false
}

; RichEdit uses a default character format as well as the GUI's native font.
; Only a non-default preference overrides the original reader format.
LLARS_LauncherReaderFormat(hwnd, size)
{
    VarSetCapacity(format, 92, 0)
    NumPut(92, format, 0, "UInt")
    NumPut(0x80000000, format, 4, "UInt")
    NumPut(size * 20, format, 12, "Int")
    DllCall("user32\SendMessageW", "Ptr", hwnd, "UInt", 0x0444, "Ptr", 0, "Ptr", &format)
}

LLARS_LauncherPrefsDialogActive()
{
    global LLARSLauncherPrefsHwnd
    return (LLARSLauncherPrefsHwnd && DllCall("user32\IsWindow", "Ptr", LLARSLauncherPrefsHwnd))
}

LLARS_LauncherPrefsClose()
{
    global LLARSLauncherPrefsHwnd, LLARSSelectorHwnd, LLARSThemeEditorHwnd, LLARS_ThemeEditorState
    if (LLARSThemeEditorHwnd)
    {
        Gui, ThemeEditor:Destroy
        LLARSThemeEditorHwnd := 0, LLARS_ThemeEditorState := ""
    }
    Gui, LauncherPrefs:Destroy
    LLARSLauncherPrefsHwnd := 0
    Gui, 1:-Disabled
    if (LLARSSelectorHwnd && WinExist("ahk_id " . LLARSSelectorHwnd))
        WinActivate, % "ahk_id " . LLARSSelectorHwnd
}

LLARS_LauncherPrefsBegin(title, width)
{
    global LLARSLauncherPrefsHwnd
    if LLARS_LauncherPrefsDialogActive()
        LLARS_LauncherPrefsClose()
    Gui, LauncherPrefs:New, +Owner1 +OwnDialogs +AlwaysOnTop +HwndLLARSLauncherPrefsHwnd, %title%
    Gui, LauncherPrefs:Margin, 0, 0
    LLARS_VisualPrepare("LauncherPrefs")
    Gui, LauncherPrefs:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualModalHeader("LauncherPrefs", width, title)
    Gui, 1:+Disabled
}

LLARS_LauncherPrefsShow()
{
    global LLARSPrefStart, LLARSPrefFilters, LLARSPrefPosition, LLARSPrefTop, LLARSPrefExit, LLARSPrefCloseHwnd
    LLARS_LauncherPrefsBegin("Launcher Preferences", 560)
    LLARS_VisualCard("LauncherPrefs", 12, 84, 536, 309)
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y99 w496 h24 BackgroundTrans, Startup and browsing
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y132 w175 h25 BackgroundTrans, Open Launcher to
    Gui, LauncherPrefs:Add, DropDownList, x211 y128 w305 r7 vLLARSPrefStart, Home|Script Library|Favorites|My Scripts|My Tools|Settings|Last visited page
    GuiControl, LauncherPrefs:ChooseString, LLARSPrefStart, % LLARS_LauncherPref("startup_page")
    Gui, LauncherPrefs:Add, Checkbox, x28 y169 w488 h25 BackgroundTrans vLLARSPrefFilters, Remember Library and My Tools filters
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x48 y196 w466 h22 BackgroundTrans, Saves category, difficulty, script type and tool type.
    Gui, LauncherPrefs:Add, Text, x48 y219 w466 h23 BackgroundTrans, Search text is cleared on startup.
    LLARS_VisualDivider("LauncherPrefs", 28, 249, 504)
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y261 w496 h24 BackgroundTrans, Window behavior
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Checkbox, x28 y294 w488 h25 BackgroundTrans vLLARSPrefPosition, Remember Launcher window position
    Gui, LauncherPrefs:Add, Checkbox, x28 y325 w488 h25 BackgroundTrans vLLARSPrefTop, Keep Launcher above other windows
    Gui, LauncherPrefs:Add, Checkbox, x28 y356 w488 h25 BackgroundTrans vLLARSPrefExit, Ask before closing Launcher
    GuiControl, LauncherPrefs:, LLARSPrefFilters, % LLARS_LauncherPref("remember_filters")
    GuiControl, LauncherPrefs:, LLARSPrefPosition, % LLARS_LauncherPref("remember_position")
    GuiControl, LauncherPrefs:, LLARSPrefTop, % LLARS_LauncherPref("always_on_top")
    GuiControl, LauncherPrefs:, LLARSPrefExit, % LLARS_LauncherPref("confirm_exit")
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x24 y405 w512 h42 BackgroundTrans, Startup choices apply next time. Window options are saved immediately.
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Button, x24 y455 w248 h38 gLLARSLauncherPrefsSave, Save Preferences
    Gui, LauncherPrefs:Add, Button, x288 y455 w248 h38 gLLARSLauncherPrefsClose hwndLLARSPrefCloseHwnd, Cancel
    Gui, LauncherPrefs:Show, w560 h508 Center, Launcher Preferences
    LLARS_VisualFinish("LauncherPrefs")
    DllCall("user32\SetFocus", "Ptr", LLARSPrefCloseHwnd)
}

LLARS_LauncherPrefsSave()
{
    GuiControlGet, page, LauncherPrefs:, LLARSPrefStart
    GuiControlGet, rememberFilters, LauncherPrefs:, LLARSPrefFilters
    GuiControlGet, rememberPosition, LauncherPrefs:, LLARSPrefPosition
    GuiControlGet, alwaysTop, LauncherPrefs:, LLARSPrefTop
    GuiControlGet, confirmExit, LauncherPrefs:, LLARSPrefExit
    values := {startup_page:LLARS_LauncherChoice(page, "Home|Script Library|Favorites|My Scripts|My Tools|Settings|Last visited page", "Home")
        , remember_filters:(rememberFilters ? 1 : 0), remember_position:(rememberPosition ? 1 : 0)
        , always_on_top:(alwaysTop ? 1 : 0), confirm_exit:(confirmExit ? 1 : 0)}
    if (!rememberFilters)
    {
        defaults := LLARS_LauncherPrefDefaults()
        for _, key in ["library_category", "library_difficulty", "library_family", "tools_type"]
            values[key] := defaults[key]
    }
    if (!rememberPosition)
    {
        values.window_x := ""
        values.window_y := ""
    }
    if !LLARS_LauncherCommitPreferences(LLARS_LauncherPrefChanges(values), error)
    {
        MsgBox, 262192, Launcher Preferences, %error%
        return
    }
    LLARS_LauncherApplyBehavior()
    LLARS_LauncherPrefsClose()
}

LLARS_LauncherAppearanceShow()
{
    global LLARS_ThemeAppearanceDraft, LLARSAppearanceThemeLabelHwnd, LLARSAppearanceThemeStatusHwnd
    global LLARSAppearanceMode, LLARSAppearanceHeader, LLARSAppearancePicture, LLARSAppearanceReader, LLARSAppearanceList, LLARSAppearanceSample, LLARSAppearanceListSample, LLARSAppearanceCloseHwnd
    catalog := LLARS_VisualHeaderCatalog()
    names := ""
    for _, item in catalog
        names .= (names = "" ? "" : "|") . item.Name
    path := A_ScriptDir . "\LLARS Config.ini"
    mode := LLARS_LauncherChoice(LLARS_ConfigReadFile(path, "GUI Header", "mode", "sequential"), "sequential|random|fixed", "sequential")
    index := (mode = "fixed") ? LLARS_VisualHeaderIndex(catalog, LLARS_ConfigReadFile(path, "GUI Header", "fixed_theme", "")) : 0
    if (!index)
        index := LLARS_VisualHeaderIndex(catalog, LLARS_VisualHeaderVariantName())
    if (!index)
        index := 1
    readerDelta := LLARS_LauncherPref("reader_delta")
    listDelta := LLARS_LauncherPref("list_delta")
    readerChoice := (readerDelta = -1) ? 1 : ((readerDelta = 2) ? 3 : ((readerDelta = 4) ? 4 : 2))
    listChoice := listDelta + 2

    LLARS_ThemeAppearanceDraft := LLARS_ThemeRead()
    LLARS_LauncherPrefsBegin("Appearance Settings", 600)
    LLARS_VisualCard("LauncherPrefs", 12, 84, 576, 225)
    LLARS_VisualCard("LauncherPrefs", 12, 319, 576, 215)
    LLARS_VisualCard("LauncherPrefs", 12, 539, 576, 60)
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y98 w528 h24 BackgroundTrans, Header artwork
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y130 w144 h24 BackgroundTrans, Rotation
    Gui, LauncherPrefs:Add, DropDownList, x182 y126 w382 r3 vLLARSAppearanceMode, Sequential|Random|Fixed
    modeLabel := (mode = "fixed") ? "Fixed" : ((mode = "random") ? "Random" : "Sequential")
    GuiControl, LauncherPrefs:ChooseString, LLARSAppearanceMode, %modeLabel%
    Gui, LauncherPrefs:Add, Text, x28 y166 w144 h24 BackgroundTrans, Header design
    Gui, LauncherPrefs:Add, DropDownList, x182 y162 w382 r10 AltSubmit vLLARSAppearanceHeader gLLARSLauncherAppearanceHeader, %names%
    if (catalog.Length())
        GuiControl, LauncherPrefs:Choose, LLARSAppearanceHeader, %index%
    else
    {
        GuiControl, LauncherPrefs:Disable, LLARSAppearanceHeader
        GuiControl, LauncherPrefs:Disable, LLARSAppearanceMode
    }
    Gui, LauncherPrefs:Add, Picture, x28 y199 w536 h66 vLLARSAppearancePicture
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y276 w536 h30 BackgroundTrans, Selecting artwork switches to Fixed. Changes apply to new sessions.
    if (catalog.Length())
        LLARS_LauncherAppearancePreview(false)

    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y331 w528 h24 BackgroundTrans, Launcher text
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y367 w228 h25 BackgroundTrans, Script and tool reading panes
    Gui, LauncherPrefs:Add, DropDownList, x272 y363 w292 r4 AltSubmit vLLARSAppearanceReader gLLARSLauncherAppearanceText, Smaller|Default|Large|Extra large
    GuiControl, LauncherPrefs:Choose, LLARSAppearanceReader, %readerChoice%
    Gui, LauncherPrefs:Add, Text, x28 y403 w228 h25 BackgroundTrans, Script and tool lists
    Gui, LauncherPrefs:Add, DropDownList, x272 y399 w292 r3 AltSubmit vLLARSAppearanceList gLLARSLauncherAppearanceText, Smaller|Default|Large
    GuiControl, LauncherPrefs:Choose, LLARSAppearanceList, %listChoice%
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y436 w294 h22 BackgroundTrans, Reading preview
    Gui, LauncherPrefs:Add, Text, x336 y436 w228 h22 BackgroundTrans, List preview
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Edit, % LLARS_ThemeOptions("x28 y462 w294 h58 ReadOnly -Tabstop +Multi -VScroll -WantReturn BackgroundFFFFFF vLLARSAppearanceSample"), Review the setup guide.
    Gui, LauncherPrefs:Add, Edit, % LLARS_ThemeOptions("x336 y462 w228 h58 ReadOnly -Tabstop +Multi -VScroll -WantReturn BackgroundFFFFFF vLLARSAppearanceListSample"), Potion Mixer`r`nCalculator
    LLARS_LauncherAppearanceTextPreview()
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y545 w294 h22 BackgroundTrans hwndLLARSAppearanceThemeLabelHwnd,
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y571 w294 h21 BackgroundTrans hwndLLARSAppearanceThemeStatusHwnd,
    LLARS_LauncherAppearanceThemeStatus()
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Button, x332 y550 w244 h38 gLLARSThemeOpen, Theme and colors...
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Button, x24 y610 w268 h38 gLLARSLauncherAppearanceSave, Save Appearance
    Gui, LauncherPrefs:Add, Button, x308 y610 w268 h38 gLLARSLauncherPrefsClose hwndLLARSAppearanceCloseHwnd, Cancel
    Gui, LauncherPrefs:Show, w600 h660 Center, Appearance Settings
    LLARS_VisualFinish("LauncherPrefs")
    DllCall("user32\SetFocus", "Ptr", LLARSAppearanceCloseHwnd)
}

LLARS_LauncherAppearanceThemeStatus(message := "",selected := false)
{
    global LLARS_ThemeAppearanceDraft, LLARSAppearanceThemeLabelHwnd, LLARSAppearanceThemeStatusHwnd
    p := LLARS_ThemeAppearanceDraft
    if !IsObject(p)
        return
    if (message="")
        message := (p.id=LLARS_Theme().id && LLARS_ThemeEncode(p)=LLARS_ThemeEncode(LLARS_Theme())) ? "Currently applied" : "Saved. Restart to apply."
    parent := DllCall("user32\GetParent","Ptr",LLARSAppearanceThemeStatusHwnd,"Ptr")
    visible := parent && DllCall("user32\IsWindowVisible","Ptr",parent)
    if (visible)
    {
        ; Clear the old transparent text from its backing card before changing it.
        GuiControl, LauncherPrefs:Hide, %LLARSAppearanceThemeLabelHwnd%
        GuiControl, LauncherPrefs:Hide, %LLARSAppearanceThemeStatusHwnd%
        DllCall("user32\RedrawWindow","Ptr",parent,"Ptr",0,"Ptr",0,"UInt",0x185)
    }
    if (selected)
    {
        Gui, LauncherPrefs:Font, % "s10 Bold c" . LLARS_ThemeEditorColor(true), Segoe UI
        GuiControl, LauncherPrefs:Font, %LLARSAppearanceThemeStatusHwnd%
    }
    else
    {
        Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
        GuiControl, LauncherPrefs:Font, %LLARSAppearanceThemeStatusHwnd%
    }
    GuiControl, LauncherPrefs:, %LLARSAppearanceThemeLabelHwnd%, % "Color theme: " . p.id
    GuiControl, LauncherPrefs:, %LLARSAppearanceThemeStatusHwnd%, %message%
    ; Repaint the card underneath both transparent captions, not just the
    ; new glyphs. A previously longer caption must never remain visible.
    if (visible)
    {
        GuiControl, LauncherPrefs:Show, %LLARSAppearanceThemeLabelHwnd%
        GuiControl, LauncherPrefs:Show, %LLARSAppearanceThemeStatusHwnd%
        DllCall("user32\RedrawWindow","Ptr",parent,"Ptr",0,"Ptr",0,"UInt",0x185)
    }
}

LLARS_LauncherAppearancePreview(makeFixed := true)
{
    catalog := LLARS_VisualHeaderCatalog()
    GuiControlGet, index, LauncherPrefs:, LLARSAppearanceHeader
    if (index < 1 || index > catalog.Length())
        return
    if (makeFixed)
        GuiControl, LauncherPrefs:ChooseString, LLARSAppearanceMode, Fixed
    scale := A_ScreenDPI / 96.0
    picture := "*w" . Round(536 * scale) . " *h" . Round(66 * scale) . " " . catalog[index].Path
    GuiControl, LauncherPrefs:, LLARSAppearancePicture, %picture%
}

LLARS_LauncherListSize(delta)
{
    return (delta = -1) ? 9 : ((delta = 1) ? 12 : 10)
}

LLARS_LauncherApplyListFont(delta)
{
    size := LLARS_LauncherListSize(delta)
    Gui, 1:Font, % LLARS_ThemeFont("Norm s" . size . " c152039"), Segoe UI
    GuiControl, 1:Font, HubLibraryLV
    GuiControl, 1:Font, HubToolsLV
    Gui, 1:Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    for _, control in ["HubLibraryLV", "HubToolsLV"]
    {
        GuiControlGet, listHwnd, 1:Hwnd, %control%
        if (listHwnd)
            DllCall("user32\RedrawWindow", "Ptr", listHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185)
    }
}

LLARS_LauncherAppearanceTextPreview()
{
    GuiControlGet, choice, LauncherPrefs:, LLARSAppearanceReader
    sizes := [10, 11, 13, 15]
    size := (choice >= 1 && choice <= sizes.Length()) ? sizes[choice] : 11
    LLARS_LauncherPreviewFont("LLARSAppearanceSample", size)
    GuiControlGet, listChoice, LauncherPrefs:, LLARSAppearanceList
    LLARS_LauncherPreviewFont("LLARSAppearanceListSample", LLARS_LauncherListSize(listChoice - 2))
}

LLARS_LauncherPreviewFont(control, size)
{
    GuiControlGet, sampleHwnd, LauncherPrefs:Hwnd, %control%
    if (!sampleHwnd || !DllCall("user32\IsWindow", "Ptr", sampleHwnd))
        return
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s" . size . " Norm c24324A"), Segoe UI
    GuiControl, LauncherPrefs:Font, %control%
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    DllCall("user32\SendMessageW", "Ptr", sampleHwnd, "UInt", 0xB1, "Ptr", 0, "Ptr", 0)
    DllCall("user32\RedrawWindow", "Ptr", sampleHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x105)
}

LLARS_LauncherAppearanceSave()
{
    global LLARS_ThemeAppearanceDraft
    GuiControlGet, readerChoice, LauncherPrefs:, LLARSAppearanceReader
    GuiControlGet, listChoice, LauncherPrefs:, LLARSAppearanceList
    deltas := [-1, 0, 2, 4]
    if (readerChoice < 1 || readerChoice > deltas.Length() || listChoice < 1 || listChoice > 3)
        return
    changes := LLARS_LauncherPrefChanges({reader_delta:deltas[readerChoice], list_delta:listChoice - 2})
    if (!IsObject(LLARS_ThemeAppearanceDraft) || !LLARS_ThemeValidate(LLARS_ThemeAppearanceDraft,why))
    {
        MsgBox, 262192, Appearance Settings, %why%
        return
    }
    p := LLARS_ThemeAppearanceDraft
    themeChanged := p.id!=LLARS_Theme().id || LLARS_ThemeEncode(p)!=LLARS_ThemeEncode(LLARS_Theme())
    changes.Push({Section:"Appearance",Key:"Theme",Value:p.id})
    if (p.id="Custom")
        changes.Push({Section:"Appearance",Key:"CustomPalette",Value:LLARS_ThemeEncode(p)})
    catalog := LLARS_VisualHeaderCatalog()
    if (catalog.Length())
    {
        GuiControlGet, mode, LauncherPrefs:, LLARSAppearanceMode
        StringLower, mode, mode
        GuiControlGet, index, LauncherPrefs:, LLARSAppearanceHeader
        if (index < 1 || index > catalog.Length() || (mode != "sequential" && mode != "random" && mode != "fixed"))
        {
            MsgBox, 262192, Appearance Settings, Select an available header and rotation mode.
            return
        }
        fixed := catalog[index].Id
        changes.Push({Section:"GUI Header", Key:"mode", Value:mode})
        if (mode = "fixed")
            changes.Push({Section:"GUI Header", Key:"fixed_theme", Value:fixed})
    }
    if !LLARS_LauncherCommitPreferences(changes, error)
    {
        MsgBox, 262192, Appearance Settings, %error%
        return
    }
    ; Keep the session banner cached so opening a dialog cannot advance rotation.
    LLARS_LauncherApplyListFont(listChoice - 2)
    LLARS_LauncherPrefsClose()
    if (themeChanged)
    {
        MsgBox, 0x40124, Appearance Settings, Appearance saved. Restart Launcher now to apply the theme? The selected theme will also be used by scripts launched afterward.
        IfMsgBox, Yes
        {
            LLARS_LauncherSaveSession()
            Reload
        }
    }
    else
        MsgBox, 262208, Appearance Settings, Appearance saved. List text has been updated. Reading panes update when Launcher reopens.
}

LLARS_LauncherResetShow()
{
    global LLARSResetBehavior, LLARSResetAppearance, LLARSResetPositions, LLARSResetCloseHwnd
    LLARS_LauncherPrefsBegin("Reset Preferences", 580)
    LLARS_VisualCard("LauncherPrefs", 12, 84, 556, 260)
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x28 y101 w520 h26 BackgroundTrans, Choose what to restore to defaults
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Checkbox, x28 y136 w520 h25 BackgroundTrans Checked vLLARSResetBehavior, Launcher behavior and saved filters
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x48 y163 w500 h40 BackgroundTrans, Startup page, filters, always-on-top, window position memory and exit confirmation.
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Checkbox, x28 y207 w520 h25 BackgroundTrans Checked vLLARSResetAppearance, Appearance settings
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x48 y234 w500 h28 BackgroundTrans, Header rotation, color theme and Launcher text sizes.
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Checkbox, x28 y267 w520 h25 BackgroundTrans Checked vLLARSResetPositions, Saved window positions
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x48 y294 w500 h42 BackgroundTrans, Center Launcher and restore default script and Developer Mode positions.
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Bold c173A61"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x24 y356 w532 h24 BackgroundTrans, Your data stays intact
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x24 y385 w532 h49 BackgroundTrans, Scripts, script settings, global hotkeys, input settings, favorites, recent scripts, notes, tools, and Help Center bookmarks are not reset.
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Button, x24 y450 w258 h38 gLLARSLauncherResetApply, Reset Selected
    Gui, LauncherPrefs:Add, Button, x298 y450 w258 h38 gLLARSLauncherPrefsClose hwndLLARSResetCloseHwnd, Cancel
    Gui, LauncherPrefs:Show, w580 h504 Center, Reset Preferences
    LLARS_VisualFinish("LauncherPrefs")
    DllCall("user32\SetFocus", "Ptr", LLARSResetCloseHwnd)
}

LLARS_LauncherResetApply()
{
    global LLARSSelectorHwnd
    GuiControlGet, behavior, LauncherPrefs:, LLARSResetBehavior
    GuiControlGet, appearance, LauncherPrefs:, LLARSResetAppearance
    GuiControlGet, positions, LauncherPrefs:, LLARSResetPositions
    if (!behavior && !appearance && !positions)
    {
        MsgBox, 262192, Reset Preferences, Select at least one group to reset.
        return
    }
    MsgBox, 0x40124, Reset Preferences, Restore the selected preference groups to their defaults? Your scripts and saved script configurations will not be changed.
    IfMsgBox, No
        return
    changes := []
    defaults := LLARS_LauncherPrefDefaults()
    if (behavior)
    {
        for _, key in ["startup_page", "last_page", "remember_filters", "remember_position", "always_on_top", "confirm_exit", "library_category", "library_difficulty", "library_family", "tools_type"]
            changes.Push({Section:"Launcher", Key:key, Value:defaults[key]})
    }
    if (appearance)
    {
        for _, key in ["reader_delta", "list_delta"]
            changes.Push({Section:"Launcher", Key:key, Value:defaults[key]})
        changes.Push({Section:"Appearance",Key:"Theme",Value:"Classic"})
        changes.Push({Section:"Appearance",Key:"CustomPalette",Delete:true})
        changes.Push({Section:"GUI Header", Key:"mode", Value:"sequential"})
        changes.Push({Section:"GUI Header", Key:"last_variant", Value:1})
        changes.Push({Section:"GUI Header", Key:"last_name", Delete:true})
        changes.Push({Section:"GUI Header", Key:"fixed_theme", Delete:true})
    }
    if (positions)
    {
        changes.Push({Section:"Launcher", Key:"window_x", Value:""})
        changes.Push({Section:"Launcher", Key:"window_y", Value:""})
        for _, section in ["GUI POS", "Developer Mode GUI POS"]
        {
            changes.Push({Section:section, Key:"guix", Value:0})
            changes.Push({Section:section, Key:"guiy", Value:0})
        }
    }
    if !LLARS_LauncherCommitPreferences(changes, error)
    {
        MsgBox, 262192, Reset Preferences, %error%
        return
    }
    if (behavior)
    {
        LLARS_LauncherApplyBehavior()
        LLARS_LauncherRestoreFilters(true)
        GuiControl, 1:, SelectorSearch,
        GuiControl, 1:, HubToolsSearch,
        GuiControl, 1:ChooseString, SelectorView, All Scripts
        LLARS_HubFilter()
        LLARS_HubPage("Settings")
    }
    if (appearance)
        LLARS_LauncherApplyListFont(defaults.list_delta)
    LLARS_LauncherPrefsClose()
    if (positions)
    {
        Gui, 1:Show, Center
        CheckPOS(LLARSSelectorHwnd)
    }
    MsgBox, 262208, Reset Preferences, Selected preferences restored. Startup, reading pane and theme changes apply when Launcher reopens. Scripts launched afterward use the saved theme.
}

; Read-only snapshot. The copyable report omits device identifiers, usernames,
; machine names and installation paths.
LLARS_LauncherSystemReport()
{
    global LLARS_OpenTimes
    global ScriptTotal
    regPath := "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
    RegRead, build, %regPath%, CurrentBuildNumber
    if ErrorLevel
        build := "Unavailable"
    RegRead, release, %regPath%, DisplayVersion
    if ErrorLevel
        release := "Unavailable"
    RegRead, edition, %regPath%, EditionID
    if ErrorLevel
        edition := "Unavailable"
    osArch := A_Is64bitOS ? "64-bit" : "32-bit"
    processArch := (A_PtrSize = 8) ? "64-bit" : "32-bit"
    admin := A_IsAdmin ? "Yes" : "No"
    report := "LLARS INSTALLATION`r`n"
    report .= "LLARS version: " . LLARS_GetVersion() . "`r`n"
    report .= "Script library entries: " . ScriptTotal . "`r`n"
    report .= "AutoHotkey: " . A_AhkVersion . " (" . processArch . ")`r`n"
    report .= "Required AutoHotkey: v1.1.37.02`r`n"
    report .= "Running as administrator: " . admin . "`r`n"
    t := LLARS_OpenTimes
    if (IsObject(t) && t.ready)
    {
        report .= "`r`nLAUNCHER STARTUP`r`n"
        report .= "Total initialization: " . (t.ready-t.start) . " ms (includes prompts)`r`n"
        report .= "Local setup: " . (t.input-t.start) . " ms`r`n"
        report .= "Input setup and update start: " . (t.catalog-t.input) . " ms`r`n"
        report .= "Catalog and preferences: " . (t.check-t.catalog) . " ms`r`n"
        report .= "Update wait and prompts: " . (t.draw-t.check) . " ms`r`n"
        report .= "Window and artwork: " . (t.ready-t.draw) . " ms`r`n"
    }
    report .= "`r`nWINDOWS`r`n"
    report .= "OS version: " . A_OSVersion . " (" . osArch . ")`r`n"
    report .= "Build: " . build . " | Release: " . release . "`r`n"
    report .= "Edition: " . edition . "`r`n"
    processors := DllCall("kernel32\GetActiveProcessorCount", "UShort", 0xFFFF, "UInt")
    if (processors)
        report .= "Logical processors: " . processors . "`r`n"
    VarSetCapacity(memory, 64, 0)
    NumPut(64, memory, 0, "UInt")
    if DllCall("kernel32\GlobalMemoryStatusEx", "Ptr", &memory)
        report .= "Physical memory: " . Round(NumGet(memory, 8, "UInt64") / 1073741824, 1) . " GiB`r`n"
    report .= "`r`nDISPLAYS`r`n"
    report .= "System DPI: " . A_ScreenDPI . " (" . Round(A_ScreenDPI / 96 * 100) . "% scale)`r`n"
    SysGet, monitorCount, MonitorCount
    SysGet, primary, MonitorPrimary
    report .= "Connected monitors: " . monitorCount . "`r`n"
    Loop, %monitorCount%
    {
        SysGet, monitor, Monitor, %A_Index%
        width := monitorRight - monitorLeft
        height := monitorBottom - monitorTop
        report .= "Monitor " . A_Index . (A_Index = primary ? " (primary)" : "") . ": " . width . " x " . height . "`r`n"
        report .= "  Desktop bounds: (" . monitorLeft . ", " . monitorTop . ") to (" . monitorRight . ", " . monitorBottom . ")`r`n"
    }
    report .= "`r`nINPUT BACKEND`r`n"
    mode := LLARS_AHI_Mode(A_ScriptDir)
    configured := LLARS_AHI_StandardUnconfirmed(A_ScriptDir) ? "AHI required (unconfirmed Standard ignored)" : ((mode = "ahi") ? "AutoHotInterception" : "Standard AutoHotkey (explicit)")
    mouseReady := LLARS_AHI_IsReady("mouse")
    keyboardReady := LLARS_AHI_IsReady("keyboard")
    active := (mode != "ahi") ? "Standard AutoHotkey" : ((mouseReady && keyboardReady) ? "AutoHotInterception" : ((mouseReady || keyboardReady) ? "AHI (partial route)" : "AHI (route unavailable)"))
    driver := LLARS_AHI_DriverRegistered() ? "Installed" : (LLARS_AHI_DriverPresent() ? "Repair required" : "Not installed")
    if LLARS_AHI_UninstallPending(A_ScriptDir)
        driver .= " (restart marker present; see Input Settings)"
    runtime := LLARS_AHI_LibraryReady(A_ScriptDir) ? "Required files present" : "Required files missing"
    report .= "Configured: " . configured . "`r`n"
    report .= "Active in Launcher: " . active . "`r`n"
    report .= "Interception driver: " . driver . "`r`n"
    report .= "AHI runtime: " . runtime . "`r`n"
    report .= "Input fallback: " . ((mode = "ahi") ? "Disabled in AHI mode" : "Standard explicitly selected") . "`r`n"
    report .= "`r`nLAUNCHER PREFERENCES`r`n"
    report .= "Startup page: " . LLARS_LauncherPref("startup_page") . "`r`n"
    for _, field in [{Key:"always_on_top", Label:"Always on top"}, {Key:"remember_position", Label:"Remember position"}, {Key:"remember_filters", Label:"Remember filters"}, {Key:"confirm_exit", Label:"Confirm exit"}]
        report .= field.Label . ": " . (LLARS_LauncherPref(field.Key) ? "Yes" : "No") . "`r`n"
    report .= "`r`nSystem DPI is the Launcher process's reported DPI, not a per-monitor measurement. Use Verify LLARS Files for a full installation integrity check."
    return report
}

LLARS_LauncherSystemShow()
{
    global LLARSSystemReportText, LLARSSystemCloseHwnd
    LLARS_LauncherPrefsBegin("System Information", 690)
    LLARS_VisualCard("LauncherPrefs", 12, 84, 666, 476)
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    Gui, LauncherPrefs:Add, Text, x26 y98 w638 h44 +Wrap BackgroundTrans, Local system and LLARS information. User names, device identifiers and installation paths are omitted.
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Consolas
    report := LLARS_LauncherSystemReport()
    Gui, LauncherPrefs:Add, Edit, % LLARS_ThemeOptions("x26 y149 w638 h394 ReadOnly +VScroll -WantReturn BackgroundFFFFFF vLLARSSystemReportText"), %report%
    Gui, LauncherPrefs:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, LauncherPrefs:Add, Button, x24 y575 w206 h38 gLLARSLauncherSystemRefresh, Refresh
    Gui, LauncherPrefs:Add, Button, x242 y575 w206 h38 gLLARSLauncherSystemCopy, Copy Report
    Gui, LauncherPrefs:Add, Button, x460 y575 w206 h38 gLLARSLauncherPrefsClose hwndLLARSSystemCloseHwnd, Close
    Gui, LauncherPrefs:Show, w690 h630 Center, System Information
    LLARS_VisualFinish("LauncherPrefs")
    GuiControlGet, readerHwnd, LauncherPrefs:Hwnd, LLARSSystemReportText
    DllCall("user32\SendMessageW", "Ptr", readerHwnd, "UInt", 0xB1, "Ptr", 0, "Ptr", 0)
    DllCall("user32\SendMessageW", "Ptr", readerHwnd, "UInt", 0x115, "Ptr", 6, "Ptr", 0)
    DllCall("user32\SetFocus", "Ptr", LLARSSystemCloseHwnd)
}

LLARS_LauncherSystemRefresh()
{
    GuiControl, LauncherPrefs:, LLARSSystemReportText, % LLARS_LauncherSystemReport()
    GuiControlGet, readerHwnd, LauncherPrefs:Hwnd, LLARSSystemReportText
    DllCall("user32\SendMessageW", "Ptr", readerHwnd, "UInt", 0xB1, "Ptr", 0, "Ptr", 0)
    DllCall("user32\SendMessageW", "Ptr", readerHwnd, "UInt", 0x115, "Ptr", 6, "Ptr", 0)
}

LLARS_LauncherSystemCopy()
{
    GuiControlGet, report, LauncherPrefs:, LLARSSystemReportText
    Clipboard := ""
    Clipboard := report
    ClipWait, 1
    if ErrorLevel
        MsgBox, 262192, System Information, Could not copy the report.
    else
        MsgBox, 262208, System Information, Report copied to the clipboard.
}

; Palette editing is staged until Save Appearance. HWND-based control access
; keeps rendering and status updates independent of the current default GUI.
LLARS_ThemeEditorShow()
{
    global LLARSThemeEditorHwnd, LLARS_ThemeAppearanceDraft, LLARS_ThemeEditorState
    global LLARSThemePick1, LLARSThemePick2, LLARSThemePick3, LLARSThemePick4, LLARSThemePick5, LLARSThemePick6, LLARSThemePick7
    if !LLARS_ThemeEngineCheck(why)
    {
        Gui, LauncherPrefs:+OwnDialogs
        MsgBox, 0x40030, Theme and colors, %why%
        return
    }
    if !IsObject(LLARS_ThemeAppearanceDraft)
        LLARS_ThemeAppearanceDraft := LLARS_ThemeRead()
    p := LLARS_ThemeAppearanceDraft.Clone()
    Gui, ThemeEditor:Destroy
    state := {palette:p,custom:(p.id="Custom" ? p.Clone() : LLARS_ThemeCustom()),busy:true,rows:[],invalid:[]}
    LLARS_ThemeEditorState := state
    Gui, ThemeEditor:New, +OwnerLauncherPrefs +OwnDialogs +AlwaysOnTop +HwndLLARSThemeEditorHwnd, Theme and colors
    Gui, ThemeEditor:Margin, 0, 0
    LLARS_VisualPrepare("ThemeEditor")
    LLARS_VisualModalHeader("ThemeEditor",864,"Theme and colors")
    LLARS_VisualCard("ThemeEditor",12,84,840,74)
    LLARS_VisualCard("ThemeEditor",12,168,508,300)
    LLARS_VisualCard("ThemeEditor",12,478,840,89)

    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, ThemeEditor:Add, Text, x28 y108 w87 h27 BackgroundTrans, Theme
    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, ThemeEditor:Add, DropDownList, x116 y103 w282 r11 hwndpicker gLLARSThemePreset, % LLARS_ThemePresetChoices()
    state.picker := picker
    GuiControl, ThemeEditor:ChooseString, %picker%, % p.id
    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Norm c40546A"), Segoe UI
    Gui, ThemeEditor:Add, Text, x417 y97 w417 h48 BackgroundTrans +Wrap, Choose a contrast-checked preset. Select Custom or edit any color to make it your own.

    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, ThemeEditor:Add, Text, x28 y179 w180 h24 BackgroundTrans, Interface colors
    Gui, ThemeEditor:Add, Text, x221 y179 w78 h24 Center BackgroundTrans, Hex
    Gui, ThemeEditor:Add, Text, x412 y179 w92 h24 Center BackgroundTrans, Contrast
    for i,item in LLARS_ThemeFields()
    {
        y := 207+(i-1)*35
        Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
        Gui, ThemeEditor:Add, Text, % "x28 y" . (y+4) . " w153 h27 BackgroundTrans", % item.name
        Gui, ThemeEditor:Add, Progress, % "x184 y" . y . " w30 h29 +Border -Theme c" . p[item.key] . " Background" . p[item.key] . " Range0-100 hwndswatch", 100
        Gui, ThemeEditor:Add, Edit, % "x222 y" . y . " w78 h29 Limit7 Center hwndhex gLLARSThemeEdit", % p[item.key]
        Gui, ThemeEditor:Add, Button, % "x308 y" . y . " w96 h29 vLLARSThemePick" . i . " gLLARSThemeChooseColor", Choose...
        Gui, ThemeEditor:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
        Gui, ThemeEditor:Add, Text, % "x411 y" . (y+4) . " w94 h24 Center BackgroundTrans hwndrating",
        state.rows.Push({hex:hex,swatch:swatch,rating:rating,key:item.key})
    }
    ; This complete card is one native picture. Neither a sibling card nor
    ; a separate custom paint callback can erase its contents.
    Gui, ThemeEditor:Add, Picture, x532 y168 w320 h300 +0x04000000 hwndpreview, % LLARS_VisualAsset("panel.png")
    state.preview := preview
    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, ThemeEditor:Add, Text, x28 y487 w617 h40 +Wrap BackgroundTrans hwndstatus,
    state.status := status
    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Norm c40546A"), Segoe UI
    Gui, ThemeEditor:Add, Text, x28 y529 w617 h33 +Wrap BackgroundTrans hwndguidance,
    state.guidance := guidance
    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, ThemeEditor:Add, Button, x666 y499 w166 h44 hwndfix gLLARSThemeFix, Fix contrast
    state.fix := fix
    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Norm c40546A"), Segoe UI
    Gui, ThemeEditor:Add, Text, x24 y575 w816 h37 +Wrap BackgroundTrans, Use this theme selects the palette. Save Appearance saves it. Reopen Launcher to apply the colors. Scripts use the saved theme when launched.
    Gui, ThemeEditor:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, ThemeEditor:Add, Button, x24 y619 w398 h42 hwndaccept gLLARSThemeAccept, Use this theme
    Gui, ThemeEditor:Add, Button, x442 y619 w398 h42 gLLARSThemeCancel, Cancel
    state.accept := accept

    Gui, LauncherPrefs:+Disabled
    LLARS_VisualAttachStudioPaint(LLARSThemeEditorHwnd)
    LLARS_VisualStyleControls(LLARSThemeEditorHwnd)
    state.busy := false
    ; Build the first image before showing the window. Native Picture keeps
    ; its owned bitmap across every later window paint, including cover/restore.
    LLARS_ThemeEditorUpdate()
    Gui, ThemeEditor:Show, w864 h674 Center, Theme and colors
    LLARS_VisualFinish("ThemeEditor")
}

LLARS_ThemeEditorLoad(p)
{
    global LLARS_ThemeEditorState
    state := LLARS_ThemeEditorState
    state.busy := true
    state.palette := p.Clone()
    GuiControl, ThemeEditor:ChooseString, % state.picker, % p.id
    for i,row in state.rows
        GuiControl, ThemeEditor:, % row.hex, % p[row.key]
    state.busy := false
    LLARS_ThemeEditorUpdate()
}
LLARS_ThemeEditorPreset()
{
    global LLARS_ThemeEditorState
    state := LLARS_ThemeEditorState
    if (!IsObject(state) || state.busy)
        return
    GuiControlGet, name, ThemeEditor:, % state.picker
    if (name=state.palette.id)
        return
    presets := LLARS_ThemePresets()
    if (name!="Custom" && !presets.HasKey(name))
        return
    p := name="Custom" ? state.custom.Clone() : presets[name].Clone()
    LLARS_ThemeEditorLoad(p)
}
LLARS_ThemeEditorEdit()
{
    global LLARS_ThemeEditorState
    state := LLARS_ThemeEditorState
    if (!IsObject(state) || state.busy)
        return
    ; GuiControl updates can queue edit notifications until after busy clears.
    ; Only switch a preset to Custom when the displayed colors actually differ.
    if LLARS_ThemeBuiltIn(state.palette)
    {
        changed := false
        for _, row in state.rows
        {
            GuiControlGet, value, ThemeEditor:, % row.hex
            if (LLARS_ThemeRgb(value)!=state.palette[row.key])
            {
                changed := true
                break
            }
        }
        if (!changed)
            return
    }
    state.palette.id := "Custom"
    state.busy := true
    GuiControl, ThemeEditor:ChooseString, % state.picker, Custom
    state.busy := false
    LLARS_ThemeEditorUpdate()
}
LLARS_ThemeEditorColor(ok)
{
    if LLARS_ThemeEnabled()
        return LLARS_ThemeSemantic(ok ? "success" : "danger")
    return ok ? "096237" : "9C2424"
}
LLARS_ThemeEditorSetText(hwnd,caption,color := "",size := 10)
{
    GuiControl, ThemeEditor:, %hwnd%, %caption%
    if (color!="")
    {
        Gui, ThemeEditor:Font, % "s" . size . " Bold c" . color, Segoe UI
        GuiControl, ThemeEditor:Font, %hwnd%
    }
}
LLARS_ThemeEditorUpdate()
{
    global LLARS_ThemeEditorState
    state := LLARS_ThemeEditorState
    if (!IsObject(state) || state.busy)
        return false
    previousCritical := A_IsCritical
    Critical, On
    p := state.palette.Clone(), invalid := [], incomplete := {}
    fields := LLARS_ThemeFields()
    selectedBuiltIn := LLARS_ThemeBuiltIn(p)
    for i,row in state.rows
    {
        if (selectedBuiltIn)
            normalized := p[row.key]
        else
        {
            GuiControlGet, value, ThemeEditor:, % row.hex
            normalized := LLARS_ThemeRgb(value)
        }
        if (normalized="")
        {
            invalid.Push(fields[i].name)
            incomplete[row.key] := true
        }
        else
            p[row.key] := normalized
        ; A half-typed hex does not erase the last complete color in preview.
        ref := LLARS_ThemeRef(p[row.key])
        DllCall("user32\SendMessageW","Ptr",row.swatch,"UInt",0x409,"Ptr",0,"Ptr",ref)
        DllCall("user32\SendMessageW","Ptr",row.swatch,"UInt",0x2001,"Ptr",0,"Ptr",ref)
        DllCall("user32\InvalidateRect","Ptr",row.swatch,"Ptr",0,"Int",1)
    }
    state.palette := p, state.invalid := invalid
    if (p.id="Custom" && !invalid.Length())
        state.custom := p.Clone()

    ; Always render, even if the selected colors are hard to read.
    rendered := LLARS_ThemePreviewDraw(p,state.preview)
    checks := LLARS_ThemeChecks(p), minima := {}, worst := checks[1], failures := 0
    for _, check in checks
    {
        for _, key in [check.ink,check.bg]
            minima[key] := minima.HasKey(key) ? Min(minima[key],check.ratio) : check.ratio
        if (check.ratio<worst.ratio)
            worst := check
        if (check.ratio<4.5)
            failures++
    }
    for i,row in state.rows
    {
        ratio := minima[row.key]
        caption := incomplete.HasKey(row.key) ? "Invalid hex" : (ratio>=4.5 ? "OK " : "Low ") . LLARS_ThemeRatioText(ratio) . ":1"
        LLARS_ThemeEditorSetText(row.rating,caption,LLARS_ThemeEditorColor(!incomplete.HasKey(row.key) && ratio>=4.5))
    }
    builtIn := LLARS_ThemeBuiltIn(p)
    valid := builtIn || (!invalid.Length() && !failures)
    if (invalid.Length())
    {
        headline := invalid[1] . ": enter six hex digits (e.g. 77D7C5)."
        guide := "Preview retains the last complete color while you type."
    }
    else if (builtIn)
    {
        headline := p.id . " is ready to use. Lowest contrast: " . LLARS_ThemeRatioText(worst.ratio) . ":1."
        guide := "This built-in palette is prechecked. Select Use this theme without changing colors."
    }
    else if (failures)
    {
        headline := LLARS_ThemeFieldName(worst.ink) . " / " . LLARS_ThemeFieldName(worst.bg) . ": " . LLARS_ThemeRatioText(worst.ratio) . ":1 (need 4.5:1)."
        guide := "Choose lighter or darker text, or click Fix contrast to adjust it automatically."
    }
    else
    {
        headline := "Ready to use. Lowest contrast: " . LLARS_ThemeRatioText(worst.ratio) . ":1."
        guide := "All text and button colors meet the 4.5:1 readability target."
    }
    if (!rendered)
        guide := "Preview could not be drawn. Close and reopen the editor to retry."
    LLARS_ThemeEditorSetText(state.status,headline,LLARS_ThemeEditorColor(valid),11)
    LLARS_ThemeEditorSetText(state.guidance,guide)
    GuiControl, % "ThemeEditor:" . (valid ? "Enable" : "Disable"), % state.accept
    GuiControl, % "ThemeEditor:" . (!builtIn && !invalid.Length() && failures ? "Enable" : "Disable"), % state.fix
    ; The ratings and guidance are transparent captions over picture cards.
    ; Repaint their backing surfaces together after updating the whole palette.
    parent := DllCall("user32\GetParent","Ptr",state.status,"Ptr")
    if (parent && DllCall("user32\IsWindowVisible","Ptr",parent))
        DllCall("user32\RedrawWindow","Ptr",parent,"Ptr",0,"Ptr",0,"UInt",0x185)
    Critical, %previousCritical%
    return valid
}

LLARS_ThemeEditorFix()
{
    global LLARS_ThemeEditorState
    state := LLARS_ThemeEditorState
    if (!IsObject(state) || state.busy)
        return
    if LLARS_ThemeEditorUpdate()
        return
    if (state.invalid.Length())
        return
    p := state.palette.Clone()
    if !LLARS_ThemeRepair(p)
    {
        Gui, ThemeEditor:+OwnDialogs
        MsgBox, 0x40131, Fix contrast, The window and panel backgrounds are too different for one readable text color. Match the panel to the window background and then fix the text colors?
        IfMsgBox, Cancel
            return
        p := state.palette.Clone(), p.panel := p.surface
        if !LLARS_ThemeRepair(p)
            return
    }
    p.id := "Custom"
    LLARS_ThemeEditorLoad(p)
    LLARS_ThemeEditorSetText(state.guidance,"Contrast corrected. Review the preview and select Use this theme.")
    parent := DllCall("user32\GetParent","Ptr",state.guidance,"Ptr")
    if (parent)
        DllCall("user32\RedrawWindow","Ptr",parent,"Ptr",0,"Ptr",0,"UInt",0x185)
}
LLARS_ThemePreviewRect(dc,x,y,w,h,color,sx,sy)
{
    VarSetCapacity(rect,16,0)
    NumPut(Round(x*sx),rect,0,"Int"), NumPut(Round(y*sy),rect,4,"Int")
    NumPut(Round((x+w)*sx),rect,8,"Int"), NumPut(Round((y+h)*sy),rect,12,"Int")
    brush := DllCall("gdi32\CreateSolidBrush","UInt",LLARS_ThemeRef(color),"Ptr")
    if (!brush)
        return false
    ok := DllCall("user32\FillRect","Ptr",dc,"Ptr",&rect,"Ptr",brush)
    DllCall("gdi32\DeleteObject","Ptr",brush)
    return !!ok
}
LLARS_ThemePreviewText(dc,x,y,txt,rgb,size,sx,sy,bold := false)
{
    font := DllCall("gdi32\CreateFontW","Int",-Round(size*sy),"Int",0,"Int",0,"Int",0,"Int",bold ? 700 : 400
        ,"UInt",0,"UInt",0,"UInt",0,"UInt",1,"UInt",0,"UInt",0,"UInt",5,"UInt",0,"WStr","Segoe UI","Ptr")
    if (!font)
        return false
    old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr")
    if (!old || old=-1)
    {
        DllCall("gdi32\DeleteObject","Ptr",font)
        return false
    }
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",1)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(rgb))
    ok := DllCall("gdi32\TextOutW","Ptr",dc,"Int",Round(x*sx),"Int",Round(y*sy),"WStr",txt,"Int",StrLen(txt))
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
    DllCall("gdi32\DeleteObject","Ptr",font)
    return !!ok
}
LLARS_ThemePreviewPaint(dc,w,h,p)
{
    if (!dc || !IsObject(p) || w<=0 || h<=0)
        return false
    sx := w/320.0, sy := h/300.0
    outer := LLARS_Theme()
    edge := LLARS_ThemeEnabled() ? LLARS_ThemeBlend(outer.surface,outer.text,0.18) : "DDE3EC"
    ; The frame and its heading use the current interface palette; the
    ; contents use the selected draft, including invalid custom colors.
    if !LLARS_ThemePreviewRect(dc,0,0,320,300,edge,sx,sy)
        return false
    if !LLARS_ThemePreviewRect(dc,1,1,318,298,outer.panel,sx,sy)
        return false
    if !LLARS_ThemePreviewText(dc,14,10,"Live preview",LLARS_ThemeEnabled() ? outer.text : "173A61",15,sx,sy,true)
        return false
    x := 14, y := 38
    if !LLARS_ThemePreviewRect(dc,x,y,292,247,p.surface,sx,sy)
        return false
    if !LLARS_ThemePreviewText(dc,x+13,y+8,"LLARS  /  " . p.id,p.text,17,sx,sy,true)
        return false
    if !LLARS_ThemePreviewText(dc,x+13,y+31,"Window background",p.muted,14,sx,sy)
        return false
    if !LLARS_ThemePreviewText(dc,x+13,y+49,"Accent and link",p.accent,14,sx,sy,true)
        return false
    if !LLARS_ThemePreviewRect(dc,x+11,y+70,270,166,p.panel,sx,sy)
        return false
    if !LLARS_ThemePreviewText(dc,x+22,y+79,"Panel and main text",p.text,16,sx,sy,true)
        return false
    if !LLARS_ThemePreviewText(dc,x+22,y+101,"Secondary information",p.muted,14,sx,sy)
        return false
    if !LLARS_ThemePreviewText(dc,x+22,y+120,"Accent and link",p.accent,14,sx,sy,true)
        return false
    if !LLARS_ThemePreviewRect(dc,x+22,y+143,248,37,p.button,sx,sy)
        return false
    if !LLARS_ThemePreviewText(dc,x+33,y+153,"Standard button",p.buttonText,15,sx,sy,true)
        return false
    if !LLARS_ThemePreviewRect(dc,x+22,y+187,248,37,p.accent,sx,sy)
        return false
    if !LLARS_ThemePreviewText(dc,x+33,y+197,"Primary action",LLARS_ThemeInk(p.accent),15,sx,sy,true)
        return false
    return true
}
LLARS_ThemePreviewDraw(p,hwnd)
{
    if (!hwnd || !DllCall("user32\IsWindow","Ptr",hwnd))
        return false
    VarSetCapacity(rc,16,0)
    if !DllCall("user32\GetClientRect","Ptr",hwnd,"Ptr",&rc)
        return false
    w := NumGet(rc,8,"Int"), h := NumGet(rc,12,"Int")
    if (w<=0 || h<=0)
        return false
    screen := DllCall("user32\GetDC","Ptr",0,"Ptr")
    if (!screen)
        return false
    dc := DllCall("gdi32\CreateCompatibleDC","Ptr",screen,"Ptr")
    ; An opaque 24-bit DIB avoids undefined alpha on GDI-generated images.
    VarSetCapacity(info,40,0)
    NumPut(40,info,0,"UInt"), NumPut(w,info,4,"Int"), NumPut(-h,info,8,"Int")
    NumPut(1,info,12,"UShort"), NumPut(24,info,14,"UShort")
    bmp := DllCall("gdi32\CreateDIBSection","Ptr",screen,"Ptr",&info,"UInt",0,"Ptr*",pixels,"Ptr",0,"UInt",0,"Ptr")
    DllCall("user32\ReleaseDC","Ptr",0,"Ptr",screen)
    rendered := false
    if (dc && bmp)
    {
        old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
        if (old && old!=-1)
        {
            rendered := LLARS_ThemePreviewPaint(dc,w,h,p)
            DllCall("gdi32\GdiFlush")
            DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        }
        if (rendered)
        {
            ; HBITMAP:* copies the image into AHK ownership. Free only our
            ; temporary bitmap; the Picture retains and releases its own.
            GuiControl, ThemeEditor:, %hwnd%, % "HBITMAP:*" . bmp
            rendered := !ErrorLevel && !!DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x173,"Ptr",0,"Ptr",0,"Ptr")
        }
    }
    if (bmp)
        DllCall("gdi32\DeleteObject","Ptr",bmp)
    if (dc)
        DllCall("gdi32\DeleteDC","Ptr",dc)
    return rendered
}
LLARS_ThemeEditorChooseColor(control)
{
    global LLARSThemeEditorHwnd, LLARS_ThemeEditorState
    state := LLARS_ThemeEditorState
    if (!IsObject(state) || !RegExMatch(control,"^LLARSThemePick(\d+)$",m))
        return
    index := m1+0
    if (index<1 || index>state.rows.Length())
        return
    row := state.rows[index]
    GuiControlGet, value, ThemeEditor:, % row.hex
    value := LLARS_ThemeRgb(value)
    if (value="")
        value := state.palette[row.key]
    static customColors
    if (!VarSetCapacity(customColors))
        VarSetCapacity(customColors,64,0xFF)
    size := A_PtrSize=8 ? 72 : 36
    VarSetCapacity(cc,size,0)
    NumPut(size,cc,0,"UInt")
    NumPut(LLARSThemeEditorHwnd,cc,A_PtrSize=8 ? 8 : 4,"Ptr")
    NumPut(LLARS_ThemeRef(value),cc,A_PtrSize=8 ? 24 : 12,"UInt")
    NumPut(&customColors,cc,A_PtrSize=8 ? 32 : 16,"Ptr")
    NumPut(3,cc,A_PtrSize=8 ? 40 : 20,"UInt")
    if DllCall("comdlg32\ChooseColorW","Ptr",&cc,"Int")
    {
        picked := LLARS_ThemeFromRef(NumGet(cc,A_PtrSize=8 ? 24 : 12,"UInt"))
        GuiControl, ThemeEditor:, % row.hex, %picked%
        LLARS_ThemeEditorEdit()
    }
}
LLARS_ThemeEditorAccept()
{
    global LLARS_ThemeEditorState, LLARS_ThemeAppearanceDraft
    if !LLARS_ThemeEditorUpdate()
        return
    LLARS_ThemeAppearanceDraft := LLARS_ThemeEditorState.palette.Clone()
    LLARS_ThemeEditorClose()
    LLARS_LauncherAppearanceThemeStatus("Selected. Save Appearance to apply.",true)
}
LLARS_ThemeEditorClose()
{
    global LLARS_ThemeEditorState, LLARSThemeEditorHwnd
    Gui, ThemeEditor:Destroy
    LLARS_ThemeEditorState := "", LLARSThemeEditorHwnd := 0
    Gui, LauncherPrefs:-Disabled
    Gui, LauncherPrefs:+LastFound
    WinActivate
}
