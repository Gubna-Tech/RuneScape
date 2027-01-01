; LLARS native Help Center: all navigation, search and reading stay inside an
; AutoHotkey v1 GUI. The bundled Core/LLARS_HelpArticles.dat contains plain UTF-8 article text;
; there is no HTML engine, browser process, web server or remote dependency.

LLARS_HelpLoad(projectRoot)
{
    global LLARS_HelpArticles, LLARS_HelpById, LLARS_HelpSections
    dataFile := projectRoot . "\Core\LLARS_HelpArticles.dat"
    if !FileExist(dataFile)
        return false
    if (IsObject(LLARS_HelpArticles) && LLARS_HelpArticles.Length() > 0)
        return true
    LLARS_HelpArticles := []
    LLARS_HelpById := {}
    LLARS_HelpSections := []
    reader := FileOpen(dataFile, "r", "UTF-8")
    if !IsObject(reader)
        return false
    data := reader.Read()
    reader.Close()
    data := LTrim(data, Chr(0xFEFF))
    blocks := StrSplit(data, Chr(30))
    if (blocks.Length() < 2 || blocks[1] != "LLARS_HELP_V1")
        return false
    for index, block in blocks
    {
        if (index = 1 || block = "")
            continue
        fields := StrSplit(block, Chr(31))
        if (fields.Length() != 7 || fields[1] = "" || LLARS_HelpById.HasKey(fields[1]))
        {
            LLARS_HelpArticles := []
            LLARS_HelpById := {}
            return false
        }
        topic := {Id:fields[1], Title:fields[2], Section:fields[3]
                , Summary:fields[4], Keywords:fields[5], LinkIds:StrSplit(fields[6], ",")
                , Body:fields[7]}
        LLARS_HelpArticles.Push(topic)
        LLARS_HelpById[topic.Id] := topic
        foundSection := false
        for _, name in LLARS_HelpSections
            if (name = topic.Section)
            {
                foundSection := true
                break
            }
        if (!foundSection)
            LLARS_HelpSections.Push(topic.Section)
    }
    return LLARS_HelpArticles.Length() >= 279
}

LLARS_HelpFromInsights(topic,source)
{
    global LLARS_HelpHwnd, LLARS_HelpInsightsSource, LLARS_InsightsHwnd, LLARS_HistoryHwnd, LLARS_TimelineHwnd, LLARS_StatsHwnd
    origin := source="InsightsHistory" ? LLARS_HistoryHwnd : (source="InsightsTimeline" ? LLARS_TimelineHwnd : (source="PersonalStats" ? LLARS_StatsHwnd : LLARS_InsightsHwnd))
    if (!origin || !LLARS_HelpOpen(topic,source))
        return
    LLARS_HelpInsightsSource := origin
    Gui, %source%:Hide
    WinRestore, % "ahk_id " . LLARS_HelpHwnd
    LLARS_HelpRaiseForStudio()
}

LLARS_HelpOpen(startTopic := "welcome", returnGui := "")
{
    global LLARS_HelpHwnd, LLARS_HelpRich, LLARS_HelpBodyHwnd, LLARS_ROOT, LLARS_HelpReturnGui
    global LLARS_HelpArticles, LLARS_HelpTreeNodes, LLARS_HelpNodeIds, LLARS_HelpById
    global LLARS_HelpCurrent, LLARS_HelpHistory, LLARS_HelpHistoryIndex
    global LLARS_HelpBusy, LLARS_HelpHomeHwnd
    global LLARS_HelpCloseHwnd
    global LLARSHelpSearch, LLARSHelpTree, LLARSHelpBack, LLARSHelpForward, LLARSHelpHome
    global LLARSHelpClear, LLARSHelpStatus, LLARSHelpBreadcrumb, LLARSHelpTitle
    global LLARSHelpSummary, LLARSHelpBody
    global LLARSHelpSearchLabel, LLARSHelpInstructions
    global LLARSHelpBanner, LLARSHelpLeftPanel, LLARSHelpRightPanel
    global LLARSHelpBannerTitle, LLARSHelpBannerSubtitle, LLARSHelpBannerDetail
    global LLARSHelpToolbarCaption, LLARSHelpToolbarDivider, LLARSHelpClose
    global LLARSHelpShortcutsLabel, LLARSHelpQuickStart, LLARSHelpQuickFix
    global LLARSHelpQuickAPI, LLARSHelpArticleDivider, LLARSHelpFooter
    global LLARSHelpFontDown, LLARSHelpFontUp, LLARSHelpBookmark, LLARSHelpShortcutsButton
    global LLARS_HelpSearchHwnd, LLARS_HelpLinkRanges, LLARS_HelpTreeHwnd
    global LLARS_HelpSearchTimer, LLARS_HelpLastSearchText
    global LLARS_HelpLastLinkTick, LLARS_HelpLastTreeClickTick, LLARS_HelpLastTreeClickNode
    global LLARS_HelpPreviewTopicId, LLARS_HelpSearchPreviewVisible, LLARSHelpSearchPreview
    global LLARS_HelpBookmarks, LLARS_HelpFontAdjust, LLARS_HelpScroll, LLARS_HelpRestored
    if (LLARS_HelpHwnd && DllCall("IsWindow", "Ptr", LLARS_HelpHwnd, "Int"))
    {
        LLARS_HelpReturnGui := returnGui
        if (returnGui = "20")
            Gui, 20:Hide
        else if (returnGui = "Combo")
            Gui, Combo:Hide
        else if (returnGui = "21")
            Gui, 21:Hide
        Gui, LLARSHelp:Show
        WinActivate, % "ahk_id " . LLARS_HelpHwnd
        if (startTopic = "script-context-information")
            startTopic := LLARS_HelpScriptTopic("information")
        else if (startTopic = "script-context-setup")
            startTopic := LLARS_HelpScriptTopic("setup")
        if (startTopic != "")
            LLARS_HelpNavigate(startTopic)
        if (returnGui = "Motion")
            LLARS_HelpRaiseForStudio()
        return true
    }
    helpRoot := (LLARS_ROOT != "" && FileExist(LLARS_ROOT . "\Core\LLARS_HelpArticles.dat")) ? LLARS_ROOT : A_ScriptDir
    if !LLARS_HelpLoad(helpRoot)
    {
        MsgBox, 0x40030, LLARS Help Center, The native Help Center article library is missing or invalid.`n`nRun Verify LLARS Files to check this installation.
        return false
    }
    if (startTopic = "script-context-information")
        startTopic := LLARS_HelpScriptTopic("information")
    else if (startTopic = "script-context-setup")
        startTopic := LLARS_HelpScriptTopic("setup")
    LLARS_HelpReturnGui := returnGui
    if (returnGui = "20")
        Gui, 20:Hide
    else if (returnGui = "Combo")
        Gui, Combo:Hide
    else if (returnGui = "21")
        Gui, 21:Hide
    LLARS_HelpTreeNodes := {}
    LLARS_HelpNodeIds := {}
    LLARS_HelpCurrent := ""
    LLARS_HelpHistory := []
    LLARS_HelpHistoryIndex := 0
    LLARS_HelpBusy := false
    LLARS_HelpLinkRanges := []
    LLARS_HelpLastSearchText := ""
    LLARS_HelpLastLinkTick := 0
    LLARS_HelpLastTreeClickTick := 0
    LLARS_HelpLastTreeClickNode := 0
    LLARS_HelpPreviewTopicId := ""
    LLARS_HelpSearchPreviewVisible := false
    LLARS_HelpBookmarks := LLARS_HelpReadBookmarks()
    LLARS_HelpFontAdjust := LLARS_HelpReadFont()
    LLARS_HelpScroll := {}
    LLARS_HelpRestored := false
    ; Resume the most recently viewed native article when opening from the
    ; Launcher. Script Setup/Information always opens its specific guide.
    if (startTopic = "welcome")
    {
        previous := LLARS_HelpReadPreference("LastTopic", "")
        if (LLARS_HelpById.HasKey(previous))
        {
            startTopic := previous
            LLARS_HelpRestored := true
        }
    }

    ; Script windows may hide their primary GUI: do not own Help to a hidden parent.
    if (returnGui = "Motion")
        Gui, LLARSHelp:New, +Owner1 +OwnDialogs +AlwaysOnTop +Resize +MinSize920x570 +HwndLLARS_HelpHwnd, LLARS Help Center
    else if (returnGui = "")
        Gui, LLARSHelp:New, +Owner1 +OwnDialogs +Resize +MinSize920x570 +HwndLLARS_HelpHwnd, LLARS Help Center
    else
        Gui, LLARSHelp:New, +OwnDialogs +Resize +MinSize920x570 +HwndLLARS_HelpHwnd, LLARS Help Center
    Gui, LLARSHelp:Margin, 0, 0
    LLARS_VisualPrepare("LLARSHelp")
    Gui, LLARSHelp:Color, % LLARS_ThemeWindow("F3F6FB"), % LLARS_ThemeWindow("FFFFFF",true)

    ; The same shared banner and panel artwork used across LLARS. The left rail
    ; owns navigation; the article card begins directly below the banner.
    global LLARS_HelpBannerWidth, LLARS_HelpBannerPath
    LLARS_HelpBannerWidth := 1180
    LLARS_HelpBannerPath := ""
    bannerAssetPath := LLARS_VisualHeaderAsset("banner")
    panelAssetPath := LLARS_VisualAsset("panel.png")
    if (bannerAssetPath != "" && FileExist(bannerAssetPath))
    {
        LLARS_HelpBannerPath := bannerAssetPath
        Gui, LLARSHelp:Add, Picture, x0 y0 w1180 h88 vLLARSHelpBanner, %bannerAssetPath%
    }
    if (panelAssetPath != "" && FileExist(panelAssetPath))
    {
        Gui, LLARSHelp:Add, Picture, x20 y99 w356 h600 vLLARSHelpLeftPanel, % LLARS_ThemeArtwork(panelAssetPath,356,600)
        Gui, LLARSHelp:Add, Picture, x392 y99 w768 h600 vLLARSHelpRightPanel, % LLARS_ThemeArtwork(panelAssetPath,768,600)
    }
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s18 Bold cFFFFFF"), Segoe UI
    Gui, LLARSHelp:Add, Text, x0 y7 w1180 h36 Center BackgroundTrans vLLARSHelpBannerTitle, LLARS
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s11 Bold cE5EEF8"), Segoe UI
    Gui, LLARSHelp:Add, Text, x0 y43 w1180 h26 Center BackgroundTrans vLLARSHelpBannerSubtitle, HELP CENTER
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s10 Norm cDBE9F5"), Segoe UI
    Gui, LLARSHelp:Add, Text, x0 y64 w1180 h22 Center BackgroundTrans vLLARSHelpBannerDetail, Your complete offline guide

    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s11 Bold c173E57"), Segoe UI
    Gui, LLARSHelp:Add, Text, x38 y109 w318 h25 BackgroundTrans vLLARSHelpInstructions, EXPLORE LLARS WITH CONFIDENCE
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Norm c526783"), Segoe UI
    Gui, LLARSHelp:Add, Text, x38 y137 w318 h30 +Wrap BackgroundTrans vLLARSHelpToolbarCaption, Start with a topic, search for a question, or follow a walkthrough.
    ; Native history sits in the library rail, before search and article topics.
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Bold c24324A"), Segoe UI
    Gui, LLARSHelp:Add, Button, x38 y175 w101 h36 vLLARSHelpHome gLLARSHelpHome +HwndLLARS_HelpHomeHwnd, Home
    Gui, LLARSHelp:Add, Button, x146 y175 w101 h36 vLLARSHelpBack gLLARSHelpBack, Back
    Gui, LLARSHelp:Add, Button, x254 y175 w102 h36 vLLARSHelpForward gLLARSHelpForward, Forward
    Gui, LLARSHelp:Add, Text, % LLARS_ThemeOptions("x38 y221 w318 h1 Disabled BackgroundE6ECF3 vLLARSHelpToolbarDivider hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"E6ECF3")

    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s10 Bold c173E57"), Segoe UI
    Gui, LLARSHelp:Add, Text, x38 y232 w318 h22 vLLARSHelpSearchLabel BackgroundTrans, FIND A TOPIC OR ANSWER
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    ; Search is driven by native EN_CHANGE (WM_COMMAND), independent of
    ; any GUI g-label delivery. This covers typing, paste and deletion.
    Gui, LLARSHelp:Add, Edit, x38 y257 w238 h32 vLLARSHelpSearch hwndLLARS_HelpSearchHwnd
    DllCall("SendMessageW", "Ptr", LLARS_HelpSearchHwnd, "UInt", 0x1501, "Ptr", 1, "WStr", "Try Creator API, LLARS_Click, AHI...", "Ptr") ; EM_SETCUEBANNER
    Gui, LLARSHelp:Add, Button, x284 y257 w72 h32 vLLARSHelpClear gLLARSHelpClear, Clear
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Bold c526783"), Segoe UI
    Gui, LLARSHelp:Add, Text, x38 y301 w318 h21 vLLARSHelpShortcutsLabel BackgroundTrans, START HERE OR GO DEEPER
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Bold c24324A"), Segoe UI
    Gui, LLARSHelp:Add, Button, x38 y324 w101 h34 vLLARSHelpQuickStart gLLARSHelpQuickStart, First Run
    Gui, LLARSHelp:Add, Button, x146 y324 w101 h34 vLLARSHelpQuickFix gLLARSHelpQuickFix, Troubleshoot
    Gui, LLARSHelp:Add, Button, x254 y324 w102 h34 vLLARSHelpQuickAPI gLLARSHelpQuickAPI, Creator API
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Norm c526783"), Segoe UI
    Gui, LLARSHelp:Add, Text, x38 y369 w318 h48 +Wrap Hidden vLLARSHelpSearchPreview gLLARSHelpSearchPreview,
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    ; Do not enable TVS_SINGLEEXPAND (0x0400). Windows otherwise collapses
    ; other library branches when a Quick Path selects a topic in a new section.
    ; The complete topic tree must remain browsable after every navigation.
    ; AltSubmit exposes real single left-clicks (Normal) even when an item was
    ; already selected. "S" alone reports selection changes, not every click
    ; on an existing section heading.
    Gui, LLARSHelp:Add, TreeView, x38 y370 w318 h294 vLLARSHelpTree gLLARSHelpTreeEvent AltSubmit -0x400 -0x800 +HwndLLARS_HelpTreeHwnd
    ; Keep the same Explorer tree treatment after the Help-only native-button
    ; exemption; ordinary native controls remain fully readable.
    DllCall("uxtheme\SetWindowTheme", "Ptr", LLARS_HelpTreeHwnd, "WStr", "Explorer", "Ptr", 0)
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Norm c526783"), Segoe UI
    Gui, LLARSHelp:Add, Text, x38 y673 w318 h19 vLLARSHelpStatus BackgroundTrans,

    ; The reader uses the upper-right card and extends to its bottom. There is
    ; intentionally no Related Topics panel or Open Topic action below it.
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Bold c526783"), Segoe UI
    Gui, LLARSHelp:Add, Text, x414 y115 w435 h21 vLLARSHelpBreadcrumb BackgroundTrans, HELP CENTER / START HERE
    ; Native article tools share the card header and never obscure the reader.
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Bold c24324A"), Segoe UI
    Gui, LLARSHelp:Add, Button, x854 y109 w40 h29 vLLARSHelpFontDown gLLARSHelpFontDown, A-
    Gui, LLARSHelp:Add, Button, x900 y109 w40 h29 vLLARSHelpFontUp gLLARSHelpFontUp, A+
    Gui, LLARSHelp:Add, Button, x946 y109 w95 h29 vLLARSHelpBookmark gLLARSHelpBookmark, Bookmark
    Gui, LLARSHelp:Add, Button, x1047 y109 w91 h29 vLLARSHelpShortcutsButton gLLARSHelpShortcutsButton, Shortcuts
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s18 Bold c173E57"), Segoe UI
    Gui, LLARSHelp:Add, Text, x414 y143 w724 h38 vLLARSHelpTitle BackgroundTrans, Welcome to LLARS
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s10 Norm c526783"), Segoe UI
    Gui, LLARSHelp:Add, Text, x414 y185 w724 h39 +Wrap vLLARSHelpSummary BackgroundTrans,
    Gui, LLARSHelp:Add, Text, % LLARS_ThemeOptions("x414 y233 w724 h1 Disabled BackgroundE6ECF3 vLLARSHelpArticleDivider hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"E6ECF3")
    richModule := DllCall("GetModuleHandleW", "WStr", "Msftedit.dll", "Ptr")
    if (!richModule)
        richModule := DllCall("LoadLibraryW", "WStr", "Msftedit.dll", "Ptr")
    LLARS_HelpRich := !!richModule
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    if (LLARS_HelpRich)
        Gui, LLARSHelp:Add, Custom, ClassRICHEDIT50W x414 y245 w724 h438 +0x844 +VScroll -HScroll vLLARSHelpBody hwndLLARS_HelpBodyHwnd
    else
        Gui, LLARSHelp:Add, Edit, x414 y245 w724 h438 ReadOnly +VScroll -WantReturn -HScroll vLLARSHelpBody hwndLLARS_HelpBodyHwnd
    if (LLARS_HelpRich)
    {
        ; White native reader surface, matching LLARS margins and colors.
        DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd, "UInt", 0x0443, "Ptr", 0, "Ptr", LLARS_ThemeEnabled() ? LLARS_ThemeRef(LLARS_Theme().panel) : 0x00FFFFFF)
        DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd, "UInt", 0x00D3, "Ptr", 3, "Ptr", (12 | (12 << 16)))
        ; Receive native link clicks on source-verified in-article references.
        eventMask := DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd, "UInt", 0x043B, "Ptr", 0, "Ptr", 0, "Ptr")
        DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd, "UInt", 0x0445, "Ptr", 0, "Ptr", eventMask | 0x04000000)
    }
    DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd, "UInt", 0x0435, "Ptr", 0, "Ptr", 750000)
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Norm c526783"), Segoe UI
    Gui, LLARSHelp:Add, Text, x24 y717 w940 h21 vLLARSHelpFooter BackgroundTrans, % "LLARS KNOWLEDGE BASE  |  Free and open source (MIT)  |  " . LLARS_HelpArticles.Length() . " searchable topics"
    Gui, LLARSHelp:Font, % LLARS_ThemeFont("s9 Bold c24324A"), Segoe UI
    Gui, LLARSHelp:Add, Button, x1050 y709 w108 h40 vLLARSHelpClose gLLARSHelpClose +HwndLLARS_HelpCloseHwnd, Close

    Gui, 1:+LastFound
    area := LLARS_DpiWorkArea(WinExist())
    helpW := Min(1180,Max(920,area.logicalW-36))
    helpH := Min(765,Max(570,area.logicalH-55))
    LLARS_HelpResize(helpW,helpH,0)
    Gui, LLARSHelp:Show, % "w" . helpW . " h" . helpH . " Center", LLARS Help Center
    WinRestore, % "ahk_id " . LLARS_HelpHwnd
    WinActivate, % "ahk_id " . LLARS_HelpHwnd
    LLARS_VisualFinish("LLARSHelp")
    LLARS_DpiViewportBind(LLARS_HelpHwnd,"Help Center")
    ; Register exactly the two themed actions. All other Help buttons remain
    ; ordinary Windows controls with OS-rendered captions, native focus and
    ; reliable mouse/keyboard events. Failed registration leaves a functional
    ; native button; it must never leave an empty owner-drawn control.
    LLARS_VisualRegisterButton(LLARS_HelpHomeHwnd, "Home", true)
    LLARS_VisualRegisterButton(LLARS_HelpCloseHwnd, "Close", true)
    ; Native WM_NOTIFY and WM_COMMAND are the authoritative paths for
    ; topic activation and live search, in both Launcher and script processes.
    OnMessage(0x004E, "LLARS_HelpNotify")
    OnMessage(0x0111, "LLARS_HelpCommand")
    ; A native RichEdit mouse hit-test is a secondary route for internal
    ; article links if a Windows theme fails to deliver EN_LINK.
    OnMessage(0x0202, "LLARS_HelpPointerUp")
    LLARS_HelpRegisterShortcuts()
    LLARS_HelpBuildTree()
    LLARS_HelpNavigate(startTopic)
    if (LLARS_HelpRestored)
    {
        savedX := LLARS_HelpReadPreference("ScrollX", 0)
        savedY := LLARS_HelpReadPreference("ScrollY", 0)
        LLARS_HelpSetScroll(savedX, savedY)
    }
    ; Search must continue to work even when a native EN_CHANGE message is
    ; intercepted by another AHK/Win32 handler. A bounded input watcher checks
    ; the actual Edit HWND and redraws only when its text has changed.
    LLARS_HelpSearchTimer := Func("LLARS_HelpSearchTick")
    SetTimer, % LLARS_HelpSearchTimer, 175
    GuiControl, LLARSHelp:Focus, LLARSHelpTree
    LLARS_VisualPaintReady(LLARS_HelpHwnd)
    if (returnGui = "Motion")
        LLARS_HelpRaiseForStudio()
    return true
}

; Studio hides itself while Help is open, but its Launcher owner stays
; topmost. Raise Help in that same band rather than just activating it.
LLARS_HelpRaiseForStudio()
{
    global LLARS_HelpHwnd
    if (!LLARS_HelpHwnd || !DllCall("user32\IsWindow","Ptr",LLARS_HelpHwnd))
        return
    Gui, LLARSHelp:+AlwaysOnTop
    DllCall("user32\SetWindowPos","Ptr",LLARS_HelpHwnd,"Ptr",-1,"Int",0,"Int",0,"Int",0,"Int",0,"UInt",0x43)
    WinActivate, % "ahk_id " . LLARS_HelpHwnd
}

; Quick paths use a verified article ID and reset a prior search filter so
; navigation always has an obvious selected topic in the left-side library.
; This is shared by Launcher and directly launched script processes.
LLARS_HelpQuickNavigate(topicId)
{
    global LLARS_HelpById, LLARS_HelpHwnd, LLARS_HelpCurrent
    if (!LLARS_HelpHwnd || !DllCall("IsWindow", "Ptr", LLARS_HelpHwnd))
        return false
    if (!IsObject(LLARS_HelpById) || !LLARS_HelpById.HasKey(topicId))
    {
        MsgBox, 0x40030, LLARS Help Center, This Help topic is missing from the installed article library. Try Verify LLARS Files in Settings.
        return false
    }
    searchText := LLARS_HelpGetSearchText()
    if (Trim(searchText) != "")
    {
        GuiControl, LLARSHelp:, LLARSHelpSearch,
        LLARS_HelpBuildTree()
    }
    LLARS_HelpNavigate(topicId)
    title := LLARS_HelpById[topicId].Title
    GuiControl, LLARSHelp:, LLARSHelpStatus, % "Viewing: " . title
    return LLARS_HelpCurrent = topicId
}

LLARS_HelpScriptTopic(source := "setup")
{
    global LLARS_ROOT, LLARS_SCRIPT_DIR, LLARS_HelpArticles
    ; A local script and its official guide have the same project-relative path,
    ; except for the .ahk/.txt extension. Confirm against the *exact* bundled
    ; guide content to avoid choosing the wrong same-named script variant.
    if (LLARS_ROOT != "" && LLARS_SCRIPT_DIR != "" && InStr(LLARS_SCRIPT_DIR, LLARS_ROOT . "\", false) = 1)
    {
        relativeDir := SubStr(LLARS_SCRIPT_DIR, StrLen(LLARS_ROOT) + 2)
        guidePath := LLARS_ROOT . "\Documentation\Script Instructions\" . relativeDir . "\" . RegExReplace(A_ScriptName, "i)\.ahk$", ".txt")
        if FileExist(guidePath)
        {
            file := FileOpen(guidePath, "r", "UTF-8")
            if IsObject(file)
            {
                guideText := Trim(StrReplace(file.Read(), "`r`n", "`n"))
                file.Close()
                for _, topic in LLARS_HelpArticles
                    if (topic.Section = "Official Script Guides" && guideText != "" && InStr(topic.Body, guideText, true))
                        return topic.Id
            }
        }
    }
    return source = "information" ? "script-profile" : "setup-workflow"
}

LLARS_HelpClose()
{
    global LLARS_HelpHwnd, LLARS_HelpCurrent, LLARS_HelpReturnGui
    global LLARS_HelpSearchTimer, LLARS_HelpLastSearchText
    global LLARS_HelpBodyHwnd
    if (LLARS_HelpCurrent != "")
    {
        pos := LLARS_HelpGetScroll()
        LLARS_HelpSavePreference("LastTopic", LLARS_HelpCurrent)
        LLARS_HelpSavePreference("ScrollX", pos.x)
        LLARS_HelpSavePreference("ScrollY", pos.y)
    }
    global LLARS_HelpInsightsSource, LLARS_InsightsHwnd, LLARS_HistoryHwnd, LLARS_TimelineHwnd, LLARS_StatsHwnd
    origin := LLARS_HelpInsightsSource
    LLARS_HelpInsightsSource := 0
    restoreGui := LLARS_HelpReturnGui
    LLARS_HelpReturnGui := ""
    if (IsObject(LLARS_HelpSearchTimer))
        SetTimer, % LLARS_HelpSearchTimer, Delete
    LLARS_HelpSearchTimer := ""
    LLARS_HelpLastSearchText := ""
    OnMessage(0x004E, "LLARS_HelpNotify", 0)
    OnMessage(0x0111, "LLARS_HelpCommand", 0)
    OnMessage(0x0202, "LLARS_HelpPointerUp", 0)
    LLARS_HelpUnregisterShortcuts()
    Gui, LLARSHelp:Destroy
    ; Release the two explicitly styled button HWNDs from the shared registry.
    LLARS_VisualPruneButtonRegistry()
    LLARS_HelpHwnd := 0
    LLARS_HelpCurrent := ""
    if (origin && (origin=LLARS_InsightsHwnd || origin=LLARS_HistoryHwnd || origin=LLARS_TimelineHwnd || origin=LLARS_StatsHwnd) && DllCall("IsWindow","Ptr",origin))
    {
        DllCall("ShowWindow","Ptr",origin,"Int",5)
        WinActivate, % "ahk_id " . origin
    }
    else if (restoreGui = "Motion")
    {
        Gui, Motion:+AlwaysOnTop +LastFound
        Gui, Motion:Show
        WinActivate
    }
    else if (restoreGui = "20")
        Gui, 20:Show
    else if (restoreGui = "Combo")
        Gui, Combo:Show
    else if (restoreGui = "21")
        Gui, 21:Show
    else if (restoreGui = "RunSettings")
        Gui, RunSettings:Show
}

; Read search text from the native Edit HWND to avoid stale values when the
; Help window is opened in a script process or a different GUI context.
LLARS_HelpGetSearchText()
{
    global LLARS_HelpSearchHwnd
    if (!LLARS_HelpSearchHwnd || !DllCall("IsWindow", "Ptr", LLARS_HelpSearchHwnd))
        return ""
    size := DllCall("GetWindowTextLengthW", "Ptr", LLARS_HelpSearchHwnd, "Int")
    VarSetCapacity(searchBuffer, (size + 1) * 2, 0)
    DllCall("GetWindowTextW", "Ptr", LLARS_HelpSearchHwnd, "Ptr", &searchBuffer, "Int", size + 1)
    return StrGet(&searchBuffer, size, "UTF-16")
}

; WM_COMMAND EN_CHANGE reports text edits. The timer watcher also checks the
; Edit HWND so search is not dependent on this one notification path.
LLARS_HelpCommand(wParam, lParam, msg, hwnd)
{
    global LLARS_HelpHwnd, LLARS_HelpSearchHwnd
    if (!LLARS_HelpHwnd || hwnd != LLARS_HelpHwnd || lParam != LLARS_HelpSearchHwnd)
        return
    if (((wParam >> 16) & 0xFFFF) != 0x0300) ; EN_CHANGE
        return
    LLARS_HelpBuildTree()
}

; EN_CHANGE is the fast path. The timer is an independent fallback for
; Windows/AHK message-dispatch differences.
; It never changes the topic tree unless the real visible search text differs.
LLARS_HelpSearchTick()
{
    global LLARS_HelpHwnd, LLARS_HelpBusy, LLARS_HelpLastSearchText
    if (!LLARS_HelpHwnd || !DllCall("IsWindow", "Ptr", LLARS_HelpHwnd))
        return
    if (LLARS_HelpBusy)
        return
    currentText := LLARS_HelpGetSearchText()
    if (currentText != LLARS_HelpLastSearchText)
        LLARS_HelpBuildTree()
}

LLARS_HelpBuildTree()
{
    global LLARS_HelpArticles, LLARS_HelpSections, LLARS_HelpNodeIds
    global LLARS_HelpTreeNodes, LLARS_HelpCurrent, LLARS_HelpBusy
    global LLARS_HelpBookmarks, LLARS_HelpById
    global LLARSHelpTree, LLARS_HelpLastSearchText, LLARS_HelpPreviewTopicId
    global LLARS_HelpSearchPreviewVisible, LLARS_HelpRich, LLARS_HelpBodyHwnd
    global LLARS_HelpLastTreeClickNode, LLARS_HelpLastTreeClickTick
    if (LLARS_HelpBusy)
        return
    LLARS_HelpBusy := true
    rawQuery := LLARS_HelpGetSearchText()
    query := Trim(RegExReplace(rawQuery, "\s+", " "))
    priorQuery := LLARS_HelpLastSearchText
    LLARS_HelpPreviewTopicId := ""
    LLARS_HelpNodeIds := {}
    LLARS_HelpTreeNodes := {}
    LLARS_HelpLastTreeClickNode := 0
    LLARS_HelpLastTreeClickTick := 0
    Gui, LLARSHelp:Default
    Gui, TreeView, LLARSHelpTree
    TV_Delete()
    count := 0
    if (query != "")
    {
        ; A copied LLARS article reference can be pasted straight into Search.
        ; The entire ID is validated against the installed, trusted catalog.
        if RegExMatch(query, "i)^llars-help://article/([a-z0-9-]+)$", copied)
        {
            if (LLARS_HelpTreeNodes.HasKey(LLARS_HelpCurrent))
                TV_Modify(LLARS_HelpTreeNodes[LLARS_HelpCurrent], "Select Vis")
            if (LLARS_HelpById.HasKey(copied1))
            {
                GuiControl, LLARSHelp:, LLARSHelpSearch,
                LLARS_HelpBusy := false
                LLARS_HelpBuildTree()
                LLARS_HelpNavigate(copied1)
                return
            }
        }
        ; Rank article names and exact API signatures above casual mentions.
        ; A broad query like "api" must NOT dump 100+ unsorted text hits.
        ranked := []
        apiFunctions := []
        generalAPI := (query = "api" || query = "creator api" || query = "creator apis")
        for _, topic in LLARS_HelpArticles
        {
            relevance := LLARS_HelpSearchScore(topic, query)
            if (relevance < 0)
                continue
            count++
            row := {Topic:topic, Score:relevance}
            if (generalAPI && topic.Section = "Creator API")
                LLARS_HelpSearchInsert(apiFunctions, {Topic:topic, Score:0})
            else
                LLARS_HelpSearchInsert(ranked, row)
        }
        topLimit := Min(10, ranked.Length())
        top := TV_Add("Best matches (" . topLimit . ")", 0, "Expand")
        Loop, %topLimit%
        {
            row := ranked[A_Index]
            node := TV_Add(row.Topic.Title, top)
            LLARS_HelpNodeIds[node] := row.Topic.Id
            LLARS_HelpTreeNodes[row.Topic.Id] := node
        }
        if (apiFunctions.Length() > 0)
        {
            ; The 79 exact function entries remain reachable in one
            ; alphabetical group, initially collapsed for generic API searches.
            parent := TV_Add("Creator API functions (" . apiFunctions.Length() . ")")
            for _, row in apiFunctions
            {
                node := TV_Add(row.Topic.Title, parent)
                LLARS_HelpNodeIds[node] := row.Topic.Id
                LLARS_HelpTreeNodes[row.Topic.Id] := node
            }
        }
        if (ranked.Length() > topLimit)
        {
            parent := TV_Add("More matching articles (" . (ranked.Length() - topLimit) . ")")
            Loop, % ranked.Length() - topLimit
            {
                row := ranked[A_Index + topLimit]
                node := TV_Add(row.Topic.Title, parent)
                LLARS_HelpNodeIds[node] := row.Topic.Id
                LLARS_HelpTreeNodes[row.Topic.Id] := node
            }
        }
        if (count = 0)
            TV_Add("No results. Try a function name, tool or error message.")
        else
            TV_Modify(top, "Expand")
    }
    else
    {
        ; User bookmarks are local-only, never added to the shipped article
        ; library. The original 15 reference sections remain untouched.
        savedCount := 0
        for _, savedId in LLARS_HelpBookmarks
            if (LLARS_HelpById.HasKey(savedId))
                savedCount++
        if (savedCount > 0)
        {
            savedParent := TV_Add("Bookmarks (" . savedCount . ")")
            for _, savedId in LLARS_HelpBookmarks
                if (LLARS_HelpById.HasKey(savedId))
                {
                    bookmarkNode := TV_Add(LLARS_HelpById[savedId].Title, savedParent)
                    LLARS_HelpNodeIds[bookmarkNode] := savedId
                    LLARS_HelpTreeNodes[savedId] := bookmarkNode
                }
        }
        for _, name in LLARS_HelpSections
        {
            sectionCount := 0
            for _, topic in LLARS_HelpArticles
                if (topic.Section = name)
                    sectionCount++
            parent := TV_Add(name . " (" . sectionCount . ")")
            for _, topic in LLARS_HelpArticles
            {
                if (topic.Section != name)
                    continue
                node := TV_Add(topic.Title, parent)
                LLARS_HelpNodeIds[node] := topic.Id
                LLARS_HelpTreeNodes[topic.Id] := node
                count++
            }
            if (name = "Start Here")
                TV_Modify(parent, "Expand")
        }
    }
    ; When a search hides the current article, keep the reader intact and
    ; show the search results without jumping to an unrelated section.
    if (LLARS_HelpTreeNodes.HasKey(LLARS_HelpCurrent))
        TV_Modify(LLARS_HelpTreeNodes[LLARS_HelpCurrent], "Select Vis")
    if (query = "")
        statusText := "Browse " . count . " topics in " . LLARS_HelpSections.Length() . " sections."
    else if (count = 0)
        statusText := "No matches. Try a shorter phrase or exact function name."
    else if (generalAPI)
        statusText := count . " matches. API index first; expand functions or enter a name."
    else
        statusText := count . " matches, best first. Expand More matches for the rest."
    ; An actual two-line preview appears *beside the live search results*,
    ; instead of a clipped 45-character status at the bottom of the sidebar.
    if (query != "" && ranked.Length() > 0)
    {
        matchTopic := ranked[1].Topic
        LLARS_HelpPreviewTopicId := matchTopic.Id
        preview := "BEST MATCH: " . matchTopic.Title . "`n" . matchTopic.Summary
        GuiControl, LLARSHelp:, LLARSHelpSearchPreview, %preview%
        GuiControl, LLARSHelp:Show, LLARSHelpSearchPreview
        LLARS_HelpSearchPreviewVisible := true
    }
    else
    {
        GuiControl, LLARSHelp:Hide, LLARSHelpSearchPreview
        LLARS_HelpSearchPreviewVisible := false
    }
    global LLARS_HelpLayoutSize
    if IsObject(LLARS_HelpLayoutSize)
    {
        treeY := LLARS_HelpSearchPreviewVisible ? 424 : 370
        treeH := LLARS_HelpLayoutSize.h - 471 - (LLARS_HelpSearchPreviewVisible ? 54 : 0)
        LLARS_DpiGuiMove("LLARSHelp","LLARSHelpTree","y" . treeY . " h" . treeH)
    }
    GuiControl, LLARSHelp:, LLARSHelpStatus, %statusText%
    LLARS_HelpLastSearchText := rawQuery
    ; Changing a search only updates ranked navigation/results. It must not
    ; mutate, recolor, or unexpectedly scroll the article the user is reading.
    LLARS_HelpBusy := false
}

; Stable AHK v1 insertion sort. The catalog is small (279 records), so no
; v2-only Array.Sort or external PowerShell/search binary is required.
LLARS_HelpSearchInsert(ByRef rows, entry)
{
    position := 1
    while (position <= rows.Length())
    {
        other := rows[position]
        if (entry.Score > other.Score)
            break
        if (entry.Score = other.Score)
        {
            ; Deterministic ordering among equal-scored results.
            cmp := DllCall("Kernel32\lstrcmpiW", "WStr", entry.Topic.Title, "WStr", other.Topic.Title, "Int")
            if (cmp < 0)
                break
        }
        position++
    }
    rows.InsertAt(position, entry)
}

; Every term must match, but exact titles, API signatures, and keywords
; outrank broad incidental mentions in the original instruction guides.
LLARS_HelpSearchScore(topic, query)
{
    ; Generated "Continue exploring" links are navigation, NOT evidence
    ; that an article substantively covers the searched subject.
    content := topic.Body
    footerAt := InStr(content, "## Continue exploring", false)
    if (footerAt)
        content := SubStr(content, 1, footerAt - 1)
    ; A broad API query should return actual API reference/navigation pages,
    ; not general articles with one incidental "API" reference.
    if (query = "api" && !InStr(topic.Title . " " . topic.Section . " " . topic.Summary . " " . topic.Keywords, "api", false))
        return -1
    haystack := topic.Title . " " . topic.Section . " " . topic.Summary . " " . topic.Keywords . " " . content
    terms := StrSplit(query, " ")
    score := 0
    for _, term in terms
    {
        if (term = "")
            continue
        ; A beginner may search for "installation" instead of "install".
        if (term = "installation")
            term := "install"
        ; 1-3 letter queries (e.g. API, AHI) match entire words rather
        ; than pieces of unrelated words like 'capability'.
        if (StrLen(term) <= 3)
        {
            phrase := " " . term . " " 
            normalized := " " . RegExReplace(haystack, "[^\w]+", " ") . " "
            if (!InStr(normalized, phrase, false))
                return -1
        }
        else if (!InStr(haystack, term, false))
            return -1
        if (InStr(topic.Title, term, false))
            score += 100
        if (InStr(topic.Keywords, term, false))
            score += 45
        if (InStr(topic.Summary, term, false))
            score += 28
        if (InStr(topic.Section, term, false))
            score += 15
    }
    if (topic.Title = query)
        score += 900
    else if (InStr(topic.Title, query, false) = 1)
        score += 480
    else if (InStr(topic.Title, query, false))
        score += 210
    if (InStr(topic.Keywords, query, false))
        score += 80
    if (InStr(topic.Summary, query, false))
        score += 50
    if (InStr(content, query, false))
        score += 8
    if (topic.Id = "api-index" && InStr(query, "api", false))
        score += 1000
    if (topic.Id = "installation" && (query = "install" || query = "installation"))
        score += 1000
    return score
}

; Handle both selection changes and actual single clicks. Section headings
; toggle open/closed with one click on their text; selecting an article opens
; it immediately. Clicking the native arrow must NOT toggle twice.
LLARS_HelpTreeChosen(node := 0, eventType := "S")
{
    global LLARS_HelpNodeIds, LLARS_HelpBusy
    if (LLARS_HelpBusy || !node)
        return
    Gui, LLARSHelp:Default
    Gui, TreeView, LLARSHelpTree
    if (LLARS_HelpNodeIds.HasKey(node))
    {
        LLARS_HelpNavigate(LLARS_HelpNodeIds[node])
        return
    }
    ; Section roots (including Search Results) are not article IDs.
    ; "S" is also emitted by programmatic selection, and should not toggle.
    if (eventType = "NativeClick" && !TV_GetParent(node))
        TV_Modify(node, TV_Get(node, "Expand") ? "-Expand" : "Expand")
}

; Native TreeView NM_CLICK is emitted even when a user clicks the currently
; selected topic, avoiding any reliance on selection-change notifications.
; TVM_HITTEST identifies the actual clicked item and distinguishes its label
; from the +/- glyph. The control owns glyph expansion; we handle label clicks.
LLARS_HelpTreeNativeClick()
{
    global LLARS_HelpTreeHwnd, LLARS_HelpLastTreeClickTick, LLARS_HelpLastTreeClickNode
    if (!LLARS_HelpTreeHwnd || !DllCall("IsWindow", "Ptr", LLARS_HelpTreeHwnd))
        return
    VarSetCapacity(cursor, 8, 0)
    if (!DllCall("GetCursorPos", "Ptr", &cursor))
        return
    DllCall("ScreenToClient", "Ptr", LLARS_HelpTreeHwnd, "Ptr", &cursor)
    VarSetCapacity(hit, 16 + A_PtrSize, 0)
    NumPut(NumGet(cursor, 0, "Int"), hit, 0, "Int")
    NumPut(NumGet(cursor, 4, "Int"), hit, 4, "Int")
    DllCall("SendMessageW", "Ptr", LLARS_HelpTreeHwnd, "UInt", 0x1111, "Ptr", 0, "Ptr", &hit, "Ptr") ; TVM_HITTEST
    flags := NumGet(hit, 8, "UInt")
    clickedNode := NumGet(hit, A_PtrSize = 8 ? 16 : 12, "Ptr")
    ; TVHT_ONITEMICON=0x2, ONITEMLABEL=0x4; never manually toggle
    ; TVHT_ONITEMBUTTON=0x10 (native +/- glyph).
    if (clickedNode && (flags & 0x0006) && !(flags & 0x0010))
    {
        ; NM_CLICK and WM_LBUTTONUP can both report the same user gesture.
        ; Toggle a heading once only, even when both paths are delivered.
        if (clickedNode = LLARS_HelpLastTreeClickNode
            && A_TickCount - LLARS_HelpLastTreeClickTick < 180)
            return
        LLARS_HelpLastTreeClickNode := clickedNode
        LLARS_HelpLastTreeClickTick := A_TickCount
        LLARS_HelpTreeChosen(clickedNode, "NativeClick")
    }
}

LLARS_HelpNavigate(topicId, pushHistory := true)
{
    global LLARS_HelpById, LLARS_HelpHistory, LLARS_HelpHistoryIndex
    global LLARS_HelpCurrent, LLARS_HelpNodeIds, LLARS_HelpTreeNodes
    global LLARS_HelpBusy, LLARS_HelpBodyHwnd, LLARS_HelpRich
    global LLARS_HelpScroll
    if !LLARS_HelpById.HasKey(topicId)
        topicId := "welcome"
    if (LLARS_HelpCurrent = topicId)
    {
        ; Even when the article is already open, a Quick Path must repair a
        ; stale/collapsed tree selection without appending duplicate history.
        LLARS_HelpSelectTreeTopic(topicId)
        return
    }
    if (pushHistory)
    {
        while (LLARS_HelpHistory.Length() > LLARS_HelpHistoryIndex)
            LLARS_HelpHistory.Pop()
        LLARS_HelpHistory.Push(topicId)
        LLARS_HelpHistoryIndex := LLARS_HelpHistory.Length()
    }
    ; Capture scroll position before switching articles, so Back/Forward and
    ; bookmarks can resume long reference pages at the previous location.
    if (LLARS_HelpCurrent != "" && LLARS_HelpCurrent != topicId)
        LLARS_HelpScroll[LLARS_HelpCurrent] := LLARS_HelpGetScroll()
    LLARS_HelpCurrent := topicId
    topic := LLARS_HelpById[topicId]
    GuiControl, LLARSHelp:, LLARSHelpBreadcrumb, % "HELP CENTER / " . topic.Section
    GuiControl, LLARSHelp:, LLARSHelpTitle, % topic.Title
    GuiControl, LLARSHelp:, LLARSHelpSummary, % topic.Summary
    if (LLARS_HelpRich)
        LLARS_HelpRenderRich(LLARS_HelpBodyHwnd, topic.Body)
    else
        DllCall("SetWindowTextW", "Ptr", LLARS_HelpBodyHwnd, "WStr", LLARS_HelpPlainText(topic.Body))
    LLARS_HelpSelectTreeTopic(topicId)
    LLARS_HelpUpdateHistoryControls()
    LLARS_HelpBookmarkLabel()
    if (LLARS_HelpScroll.HasKey(topicId))
        LLARS_HelpSetScroll(LLARS_HelpScroll[topicId].x, LLARS_HelpScroll[topicId].y)
    else
        LLARS_HelpSetScroll(0, 0)
}

LLARS_HelpSelectTreeTopic(topicId)
{
    global LLARS_HelpTreeNodes, LLARS_HelpBusy
    ; Bind selection to the actual Help GUI TreeView, even when Help is opened
    ; from a script's Setup/Information window rather than the Launcher.
    ; Expand only the destination parent; NEVER collapse unrelated sections.
    Gui, LLARSHelp:Default
    Gui, TreeView, LLARSHelpTree
    if (!LLARS_HelpTreeNodes.HasKey(topicId))
        return
    LLARS_HelpBusy := true
    targetNode := LLARS_HelpTreeNodes[topicId]
    targetParent := TV_GetParent(targetNode)
    if (targetParent)
        TV_Modify(targetParent, "Expand")
    TV_Modify(targetNode, "Select Vis")
    LLARS_HelpBusy := false
}

LLARS_HelpUpdateHistoryControls()
{
    global LLARS_HelpHistory, LLARS_HelpHistoryIndex
    if (LLARS_HelpHistoryIndex > 1)
        GuiControl, LLARSHelp:Enable, LLARSHelpBack
    else
        GuiControl, LLARSHelp:Disable, LLARSHelpBack
    if (LLARS_HelpHistoryIndex < LLARS_HelpHistory.Length())
        GuiControl, LLARSHelp:Enable, LLARSHelpForward
    else
        GuiControl, LLARSHelp:Disable, LLARSHelpForward
}

LLARS_HelpOpenPreview()
{
    global LLARS_HelpPreviewTopicId
    if (LLARS_HelpPreviewTopicId != "")
        LLARS_HelpNavigate(LLARS_HelpPreviewTopicId)
}

LLARS_HelpShowShortcuts()
{
    global LLARS_HelpScroll, LLARS_HelpCurrent, LLARS_HelpById
    global LLARS_HelpRich, LLARS_HelpBodyHwnd
    ; A toolbar destination is a fresh entry point: always show its title and
    ; first instructions, even if the reader previously visited this topic.
    topicId := "help-reading-tools"
    if (!LLARS_HelpById.HasKey(topicId))
        return
    if (LLARS_HelpScroll.HasKey(topicId))
        LLARS_HelpScroll.Delete(topicId)
    if (!LLARS_HelpQuickNavigate(topicId))
        return
    if (LLARS_HelpRich)
        LLARS_HelpRenderRich(LLARS_HelpBodyHwnd, LLARS_HelpById[topicId].Body)
    else
        DllCall("SetWindowTextW", "Ptr", LLARS_HelpBodyHwnd, "WStr", LLARS_HelpPlainText(LLARS_HelpById[topicId].Body))
    LLARS_HelpSetScroll(0, 0)
    LLARS_HelpSelectTreeTopic(topicId)
}

LLARS_HelpStepHistory(delta)
{
    global LLARS_HelpHistory, LLARS_HelpHistoryIndex
    next := LLARS_HelpHistoryIndex + delta
    if (next < 1 || next > LLARS_HelpHistory.Length())
        return
    LLARS_HelpHistoryIndex := next
    LLARS_HelpNavigate(LLARS_HelpHistory[next], false)
}

LLARS_HelpPlainText(markdown)
{
    markdown := RegExReplace(markdown, "m)^#{1,4}[ \t]+", "")
    markdown := RegExReplace(markdown, "\[([^\]]+)\]\(#/article/[\w-]+\)", "$1")
    markdown := RegExReplace(markdown, "\[([^\]]+)\]\((https?://[^)]+)\)", "$1 ($2)")
    markdown := StrReplace(markdown, "**", "")
    markdown := StrReplace(markdown, Chr(96), "")
    readable := ""
    for _, line in StrSplit(StrReplace(markdown, "`r`n", "`n"), "`n")
    {
        trimmed := Trim(line)
        if (SubStr(trimmed, 1, 1) = "|" && SubStr(trimmed, 0) = "|")
        {
            if RegExMatch(trimmed, "^\|[\s\-:|]+\|$")
                continue
            cols := StrSplit(SubStr(trimmed, 2, StrLen(trimmed)-2), "|")
            if (cols.Length() >= 2)
            {
                line := Trim(cols[1]) . ": " . Trim(cols[2])
                if (cols.Length() >= 3)
                    line .= " / " . Trim(cols[3])
            }
        }
        readable .= line . "`r`n"
    }
    return readable
}

LLARS_HelpRenderRich(hwnd, markdown)
{
    global LLARS_HelpLinkRanges
    if (!hwnd)
        return
    LLARS_HelpLinkRanges := []
    ; AHK v1, RichEdit 5: formatted native text, never HTML and never an embedded browser.
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x000B, "Ptr", 0, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00CF, "Ptr", 0, "Ptr", 0)
    DllCall("SetWindowTextW", "Ptr", hwnd, "WStr", "")
    markdown := StrReplace(StrReplace(markdown, "`r`n", "`n"), "`r", "`n")
    insideCode := false
    insideTable := false
    for _, line in StrSplit(markdown, "`n")
    {
        trimmed := Trim(line)
        if (!insideCode && SubStr(trimmed, 1, 1) = "|" && SubStr(trimmed, 0) = "|")
        {
            ; Native RichEdit cannot lay out Markdown tables. Convert each
            ; source row into a calm, readable reference entry instead of
            ; showing distracting | --- | syntax. Links remain active.
            if RegExMatch(trimmed, "^\|[\s\-:|]+\|$")
                continue
            cols := StrSplit(SubStr(trimmed, 2, StrLen(trimmed)-2), "|")
            if (cols.Length() >= 2)
            {
                left := Trim(cols[1])
                right := Trim(cols[2])
                if (cols.Length() >= 3)
                    right .= "  •  " . Trim(cols[3])
                if (!insideTable)
                    LLARS_HelpAppendLinkedLine(hwnd, left . ": " . right, true, 10, 0x573E17)
                else
                    LLARS_HelpAppendLinkedLine(hwnd, "• " . left . " — " . right, false, 10, 0x4A3224)
            }
            insideTable := true
            continue
        }
        insideTable := false
        if (SubStr(Trim(line), 1, 3) = Chr(96) . Chr(96) . Chr(96))
        {
            insideCode := !insideCode
            continue
        }
        heading := RegExMatch(line, "^(#{1,4})[ \t]+", header)
        if (heading)
        {
            text := SubStr(line, StrLen(header) + 1)
            level := StrLen(Trim(header))
            size := level = 1 ? 17 : level = 2 ? 14 : level = 3 ? 12 : 11
            LLARS_HelpAppendLinkedLine(hwnd, text, true, size, 0x573E17)
        }
        else if (insideCode)
            LLARS_HelpAppendRich(hwnd, "    " . line . "`r`n", false, 9, 0x746B60)
        else
        {
            ; Preserve native article links until the link-aware writer has
            ; resolved and styled their destinations.
            text := line
            if (RegExMatch(text, "^[-*] "))
                text := "• " . SubStr(text, 3)
            if (RegExMatch(text, "^[-=]{3,}$"))
                text := "─────────────────────────────────"
            warning := RegExMatch(text, "i)^\s*(WARNING|IMPORTANT|CAUTION|NOTE):")
            LLARS_HelpAppendLinkedLine(hwnd, text, !!warning, 10, warning ? 0x245CA6 : 0x4A3224)
        }
    }
    ; A CHARFORMAT2W selection pass makes links explicit in the saved text;
    ; insertion-point formatting alone is not consistent across RichEdit
    ; versions. Only verified local article destinations are styled.
    for _, item in LLARS_HelpLinkRanges
        LLARS_HelpApplyLinkFormat(hwnd, item.First, item.Last)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00CF, "Ptr", 1, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00B1, "Ptr", 0, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x0115, "Ptr", 6, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x000B, "Ptr", 1, "Ptr", 0)
    DllCall("InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 1)
}

LLARS_HelpStripInline(line)
{
    line := RegExReplace(line, "\[([^\]]+)\]\(#/article/[\w-]+\)", "$1")
    line := RegExReplace(line, "\[([^\]]+)\]\((https?://[^)]+)\)", "$1 ($2)")
    return StrReplace(StrReplace(line, "**", ""), Chr(96), "")
}

LLARS_HelpCaretPos(hwnd)
{
    VarSetCapacity(range, 8, 0)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x0434, "Ptr", 0, "Ptr", &range)
    return NumGet(range, 4, "Int")
}

LLARS_HelpAppendLinkedLine(hwnd, line, bold, size, color)
{
    global LLARS_HelpById, LLARS_HelpLinkRanges
    ; The visible labels remain in the native RichEdit body. Only links to
    ; actual bundled article IDs receive a clickable, underlined text span.
    cursor := 1
    while (offset := RegExMatch(line, "O)\[([^\]]+)\]\(#/article/([\w-]+)\)", match, cursor))
    {
        prefix := SubStr(line, cursor, offset - cursor)
        if (prefix != "")
            LLARS_HelpAppendRich(hwnd, LLARS_HelpStripInline(prefix), bold, size, color)
        label := match.Value(1)
        topicId := match.Value(2)
        if (LLARS_HelpById.HasKey(topicId))
        {
            start := LLARS_HelpCaretPos(hwnd)
            ; Use a recognizable blue, underlined link (not the normal article
            ; text color) and set CFE_LINK for native EN_LINK activation.
            LLARS_HelpAppendRich(hwnd, label, true, size, 0xA66514, true)
            finish := LLARS_HelpCaretPos(hwnd)
            LLARS_HelpLinkRanges.Push({First:start, Last:finish, Id:topicId})
        }
        else
            LLARS_HelpAppendRich(hwnd, label, bold, size, color)
        cursor := offset + match.Len()
    }
    remainder := SubStr(line, cursor)
    LLARS_HelpAppendRich(hwnd, LLARS_HelpStripInline(remainder) . "`r`n", bold, size, color)
}

LLARS_HelpNotify(wParam, lParam, msg, hwnd)
{
    global LLARS_HelpHwnd, LLARS_HelpTreeHwnd, LLARS_HelpBodyHwnd, LLARS_HelpLinkRanges
    global LLARS_HelpLastLinkTick
    if (!LLARS_HelpHwnd || !lParam || hwnd != LLARS_HelpHwnd)
        return
    notificationHwnd := NumGet(lParam + 0, 0, "Ptr")
    notificationCode := NumGet(lParam + 0, A_PtrSize * 2, "UInt")
    if (notificationHwnd = LLARS_HelpTreeHwnd)
    {
        if (notificationCode = 0xFFFFFFFE) ; NM_CLICK = -2
            LLARS_HelpTreeNativeClick()
        ; Do not swallow TreeView's default notifications (expansion,
        ; keyboard selection, focus). Native +/- remains Windows-owned.
        return
    }
    if (notificationHwnd != LLARS_HelpBodyHwnd || notificationCode != 0x070B) ; EN_LINK
        return
    headerBytes := A_PtrSize = 8 ? 24 : 12
    msgOffset := headerBytes
    if (NumGet(lParam + 0, msgOffset, "UInt") != 0x0202) ; WM_LBUTTONUP
        return
    rangeOffset := A_PtrSize = 8 ? 48 : 24
    first := NumGet(lParam + 0, rangeOffset, "Int")
    for _, entry in LLARS_HelpLinkRanges
    {
        if (first >= entry.First && first < entry.Last)
        {
            if (A_TickCount - LLARS_HelpLastLinkTick < 80)
                return 1
            LLARS_HelpLastLinkTick := A_TickCount
            LLARS_HelpNavigate(entry.Id)
            return 1
        }
    }
}
LLARS_HelpAppendRich(hwnd, part, bold := false, points := 10, color := 0x4E3924, link := false)
{
    global LLARS_HelpFontAdjust
    points := Max(8, Min(23, points + LLARS_HelpFontAdjust))
    ; CHARFORMAT2W is 116 bytes; 92 is the old CHARFORMATW layout.
    ; The extended layout is necessary for consistent CFE_LINK styling.
    VarSetCapacity(cf, 116, 0)
    NumPut(116, cf, 0, "UInt")
    ; Always mask link+underline, including plain text. Otherwise RichEdit
    ; inherits CFE_LINK from a preceding hyperlink, turning unrelated text
    ; blue/underlined and making hit-testing misleading.
    NumPut(0xC0000025, cf, 4, "UInt") ; CFM_SIZE|COLOR|BOLD|UNDERLINE|LINK
    NumPut((bold ? 1 : 0) | (link ? 0x24 : 0), cf, 8, "UInt") ; CFE_LINK + CFE_UNDERLINE
    NumPut(points * 20, cf, 12, "Int")
    NumPut(LLARS_ThemeEnabled() ? LLARS_ThemeRef(link ? LLARS_Theme().accent : LLARS_Theme().text) : color, cf, 20, "UInt")
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00B1, "Ptr", -1, "Ptr", -1)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x0444, "Ptr", 1, "Ptr", &cf)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x00C2, "Ptr", 1, "WStr", part)
}

LLARS_HelpApplyLinkFormat(hwnd, first, last)
{
    if (first < 0 || last <= first)
        return
    VarSetCapacity(chars, 8, 0)
    NumPut(first, chars, 0, "Int")
    NumPut(last, chars, 4, "Int")
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x0437, "Ptr", 0, "Ptr", &chars) ; EM_EXSETSEL
    VarSetCapacity(cf, 116, 0)
    NumPut(116, cf, 0, "UInt")
    NumPut(0x40000025, cf, 4, "UInt") ; CFM_COLOR|LINK|UNDERLINE|BOLD
    NumPut(0x25, cf, 8, "UInt") ; CFE_BOLD|LINK|UNDERLINE
    NumPut(0xA66514, cf, 20, "UInt") ; clear LLARS blue (COLORREF)
    DllCall("SendMessageW", "Ptr", hwnd, "UInt", 0x0444, "Ptr", 1, "Ptr", &cf)
}

; Hit-test fallback if this Windows RichEdit version does not send EN_LINK.
; Coordinates and ranges stay in UTF-16 character positions. The click
; never opens external sites or executes anything from the article corpus.
LLARS_HelpPointerUp(wParam, lParam, msg, hwnd)
{
    global LLARS_HelpHwnd, LLARS_HelpBodyHwnd, LLARS_HelpLinkRanges, LLARS_HelpTreeHwnd
    global LLARS_HelpLastLinkTick
    if (!LLARS_HelpHwnd)
        return
    if (hwnd = LLARS_HelpTreeHwnd)
    {
        LLARS_HelpTreeNativeClick()
        return
    }
    if (hwnd != LLARS_HelpBodyHwnd)
        return
    if (A_TickCount - LLARS_HelpLastLinkTick < 80)
        return
    VarSetCapacity(point, 8, 0)
    if (!DllCall("GetCursorPos", "Ptr", &point))
        return
    DllCall("ScreenToClient", "Ptr", LLARS_HelpBodyHwnd, "Ptr", &point)
    char := DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd
                    , "UInt", 0x0427, "Ptr", 0, "Ptr", &point, "Ptr") ; EM_CHARFROMPOS
    for _, item in LLARS_HelpLinkRanges
        if (char >= item.First && char < item.Last)
        {
            LLARS_HelpLastLinkTick := A_TickCount
            LLARS_HelpNavigate(item.Id)
            break
        }
}

; These preferences are personal, optional, and outside the installed LLARS
; directory. They never alter the default public configuration or scripts.
LLARS_HelpPreferenceFile()
{
    folder := LLARS_StorageRoot()
    return folder . "\HelpCenter.ini"
}

LLARS_HelpReadPreference(key, default := "")
{
    filename := LLARS_HelpPreferenceFile()
    IniRead, value, %filename%, Reading, %key%, %default%
    return value
}

LLARS_HelpSavePreference(key, value)
{
    filename := LLARS_HelpPreferenceFile()
    IniWrite, %value%, %filename%, Reading, %key%
}

LLARS_HelpReadBookmarks()
{
    global LLARS_HelpById
    entries := []
    raw := LLARS_HelpReadPreference("Bookmarks", "")
    for _, id in StrSplit(raw, ",")
        if (id != "" && LLARS_HelpById.HasKey(id))
            entries.Push(id)
    return entries
}

LLARS_HelpReadFont()
{
    value := LLARS_HelpReadPreference("FontDelta", 0)
    return Max(-2, Min(3, value + 0))
}

LLARS_HelpBookmarkLabel()
{
    global LLARS_HelpCurrent, LLARS_HelpBookmarks
    marked := false
    for _, id in LLARS_HelpBookmarks
        if (id = LLARS_HelpCurrent)
            marked := true
    label := marked ? "Unbookmark" : "Bookmark"
    GuiControl, LLARSHelp:, LLARSHelpBookmark, %label%
}

LLARS_HelpToggleBookmark()
{
    global LLARS_HelpCurrent, LLARS_HelpBookmarks
    if (LLARS_HelpCurrent = "")
        return
    found := 0
    for i, id in LLARS_HelpBookmarks
        if (id = LLARS_HelpCurrent)
            found := i
    if (found)
        LLARS_HelpBookmarks.RemoveAt(found)
    else if (LLARS_HelpBookmarks.Length() < 50)
        LLARS_HelpBookmarks.Push(LLARS_HelpCurrent)
    saved := ""
    for _, id in LLARS_HelpBookmarks
        saved .= (saved = "" ? "" : ",") . id
    LLARS_HelpSavePreference("Bookmarks", saved)
    LLARS_HelpBookmarkLabel()
    if (LLARS_HelpGetSearchText() = "")
        LLARS_HelpBuildTree()
}

LLARS_HelpGetScroll()
{
    global LLARS_HelpRich, LLARS_HelpBodyHwnd
    if (!LLARS_HelpRich || !LLARS_HelpBodyHwnd)
        return {x:0, y:0}
    VarSetCapacity(position, 8, 0)
    DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd, "UInt", 0x04DD, "Ptr", 0, "Ptr", &position)
    return {x:NumGet(position, 0, "Int"), y:NumGet(position, 4, "Int")}
}

LLARS_HelpSetScroll(x, y)
{
    global LLARS_HelpRich, LLARS_HelpBodyHwnd
    if (!LLARS_HelpRich || !LLARS_HelpBodyHwnd)
        return
    VarSetCapacity(position, 8, 0)
    NumPut(x, position, 0, "Int")
    NumPut(y, position, 4, "Int")
    DllCall("SendMessageW", "Ptr", LLARS_HelpBodyHwnd, "UInt", 0x04DE, "Ptr", 0, "Ptr", &position)
}

LLARS_HelpChangeFont(delta)
{
    global LLARS_HelpFontAdjust, LLARS_HelpById, LLARS_HelpCurrent
    global LLARS_HelpRich, LLARS_HelpBodyHwnd
    updated := Max(-2, Min(3, LLARS_HelpFontAdjust + delta))
    if (updated = LLARS_HelpFontAdjust)
        return
    position := LLARS_HelpGetScroll()
    LLARS_HelpFontAdjust := updated
    LLARS_HelpSavePreference("FontDelta", updated)
    if (LLARS_HelpRich && LLARS_HelpById.HasKey(LLARS_HelpCurrent))
    {
        LLARS_HelpRenderRich(LLARS_HelpBodyHwnd, LLARS_HelpById[LLARS_HelpCurrent].Body)
        LLARS_HelpSetScroll(position.x, position.y)
    }
}

; Search finds and ranks articles without painting over reader text.

; These keyboard shortcuts are registered at runtime after Help exists.
; IMPORTANT: never put static :: hotkey definitions in this included module.
; The Launcher includes HelpCenter.ahk BEFORE its auto-execute startup code,
; and the first static hotkey would silently terminate that startup section.
LLARS_HelpShortcutNames()
{
    return ["^f", "^l", "!Left", "!Right", "^d", "^NumpadAdd", "^NumpadSub"]
}

LLARS_HelpRegisterShortcuts()
{
    global LLARS_HelpHwnd
    if (!LLARS_HelpHwnd)
        return
    context := "ahk_id " . LLARS_HelpHwnd
    callback := Func("LLARS_HelpShortcutAction")
    Hotkey, IfWinActive, %context%
    for _, shortcut in LLARS_HelpShortcutNames()
        Hotkey, %shortcut%, %callback%, On UseErrorLevel
    Hotkey, IfWinActive
}

LLARS_HelpUnregisterShortcuts()
{
    global LLARS_HelpHwnd
    if (!LLARS_HelpHwnd)
        return
    context := "ahk_id " . LLARS_HelpHwnd
    Hotkey, IfWinActive, %context%
    for _, shortcut in LLARS_HelpShortcutNames()
        Hotkey, %shortcut%, Off, UseErrorLevel
    Hotkey, IfWinActive
}

LLARS_HelpShortcutAction(key := "")
{
    global LLARS_HelpHwnd
    if (!LLARS_HelpHwnd || !WinActive("ahk_id " . LLARS_HelpHwnd))
        return
    if (key = "")
        key := A_ThisHotkey
    if (key = "^f" || key = "^l")
        GuiControl, LLARSHelp:Focus, LLARSHelpSearch
    else if (key = "!Left")
        LLARS_HelpStepHistory(-1)
    else if (key = "!Right")
        LLARS_HelpStepHistory(1)
    else if (key = "^d")
        LLARS_HelpToggleBookmark()
    else if (key = "^NumpadAdd")
        LLARS_HelpChangeFont(1)
    else if (key = "^NumpadSub")
        LLARS_HelpChangeFont(-1)
}

LLARS_HelpResize(width, height, eventInfo)
{
    global LLARS_HelpLayoutSize, LLARS_HelpHwnd
    viewport := LLARS_DpiViewportState(LLARS_HelpHwnd)
    if (eventInfo = 1 || width < 920 || height < 570 || (IsObject(viewport) && (viewport.busy || viewport.needX || viewport.needY)))
        return
    LLARS_HelpLayoutSize := {w:width,h:height}
    if IsObject(viewport)
        viewport.contentW := Round(width*A_ScreenDPI/96), viewport.contentH := Round(height*A_ScreenDPI/96)
    leftW := Max(318, Min(398, Floor(width * 0.302)))
    rightX := leftW + 36
    rightW := width - rightX - 20
    innerX := rightX + 22
    innerW := rightW - 44
    panelH := height - 166
    leftInner := leftW - 38
    smallGap := 7
    navW := Floor((leftInner - smallGap * 2) / 3)
    searchW := leftW - 118
    treeH := height - 471
    bodyH := height - 327
    statusY := height - 92
    footerY := height - 48
    closeY := height - 56
    GuiControl, LLARSHelp:Move, LLARSHelpBanner, % "w" . width
    ; Reload the banner raster at its new native size rather than clipping a
    ; fixed-width bitmap when the Help window grows or shrinks.
    global LLARS_HelpBannerWidth, LLARS_HelpBannerPath
    if (LLARS_HelpBannerWidth!=width && LLARS_HelpBannerPath!="")
    {
        GuiControl, LLARSHelp:, LLARSHelpBanner, % "*w" . Round(width*A_ScreenDPI/96) . " *h" . Round(88*A_ScreenDPI/96) . " " . LLARS_HelpBannerPath
        LLARS_HelpBannerWidth := width
    }
    GuiControl, LLARSHelp:Move, LLARSHelpBannerTitle, % "w" . width
    GuiControl, LLARSHelp:Move, LLARSHelpBannerSubtitle, % "w" . width
    GuiControl, LLARSHelp:Move, LLARSHelpBannerDetail, % "w" . width
    GuiControl, LLARSHelp:Move, LLARSHelpLeftPanel, % "w" . leftW . " h" . panelH
    GuiControl, LLARSHelp:Move, LLARSHelpRightPanel, % "x" . rightX . " w" . rightW . " h" . panelH
    GuiControl, LLARSHelp:Move, LLARSHelpInstructions, % "w" . leftInner
    GuiControl, LLARSHelp:Move, LLARSHelpToolbarCaption, % "w" . leftInner
    GuiControl, LLARSHelp:Move, LLARSHelpHome, % "x38 w" . navW
    GuiControl, LLARSHelp:Move, LLARSHelpBack, % "x" . (38 + navW + smallGap) . " w" . navW
    GuiControl, LLARSHelp:Move, LLARSHelpForward, % "x" . (38 + (navW + smallGap) * 2) . " w" . (leftInner - (navW + smallGap) * 2)
    GuiControl, LLARSHelp:Move, LLARSHelpToolbarDivider, % "w" . leftInner
    GuiControl, LLARSHelp:Move, LLARSHelpSearchLabel, % "w" . leftInner
    GuiControl, LLARSHelp:Move, LLARSHelpSearch, % "w" . searchW
    GuiControl, LLARSHelp:Move, LLARSHelpClear, % "x" . (leftW - 72)
    GuiControl, LLARSHelp:Move, LLARSHelpShortcutsLabel, % "w" . leftInner
    GuiControl, LLARSHelp:Move, LLARSHelpQuickStart, % "w" . navW
    GuiControl, LLARSHelp:Move, LLARSHelpQuickFix, % "x" . (38 + navW + smallGap) . " w" . navW
    GuiControl, LLARSHelp:Move, LLARSHelpQuickAPI, % "x" . (38 + (navW + smallGap) * 2) . " w" . (leftInner - (navW + smallGap) * 2)
    global LLARS_HelpSearchPreviewVisible
    GuiControl, LLARSHelp:Move, LLARSHelpSearchPreview, % "w" . leftInner
    treeY := LLARS_HelpSearchPreviewVisible ? 424 : 370
    if (LLARS_HelpSearchPreviewVisible)
        treeH -= 54
    GuiControl, LLARSHelp:Move, LLARSHelpTree, % "y" . treeY . " w" . leftInner . " h" . treeH
    GuiControl, LLARSHelp:Move, LLARSHelpStatus, % "y" . statusY . " w" . leftInner
    GuiControl, LLARSHelp:Move, LLARSHelpBreadcrumb, % "x" . innerX . " w" . Max(170, innerW - 290)
    GuiControl, LLARSHelp:Move, LLARSHelpFontDown, % "x" . (width - 326)
    GuiControl, LLARSHelp:Move, LLARSHelpFontUp, % "x" . (width - 280)
    GuiControl, LLARSHelp:Move, LLARSHelpBookmark, % "x" . (width - 234)
    GuiControl, LLARSHelp:Move, LLARSHelpShortcutsButton, % "x" . (width - 133)
    GuiControl, LLARSHelp:Move, LLARSHelpTitle, % "x" . innerX . " w" . innerW
    GuiControl, LLARSHelp:Move, LLARSHelpSummary, % "x" . innerX . " w" . innerW
    GuiControl, LLARSHelp:Move, LLARSHelpArticleDivider, % "x" . innerX . " w" . innerW
    GuiControl, LLARSHelp:Move, LLARSHelpBody, % "x" . innerX . " w" . innerW . " h" . bodyH
    GuiControl, LLARSHelp:Move, LLARSHelpFooter, % "y" . footerY . " w" . (width - 180)
    GuiControl, LLARSHelp:Move, LLARSHelpClose, % "x" . (width - 130) . " y" . closeY
}
