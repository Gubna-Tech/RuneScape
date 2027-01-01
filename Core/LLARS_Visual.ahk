#Include %A_LineFile%\..\LLARS_Theme.ahk
#Include %A_LineFile%\..\LLARS_Dpi.ahk

LLARS_VisualConfigPath()
{
    return LLARS_PreferencesFile()
}

LLARS_VisualHeaderFolder()
{
    global LLARS_ROOT
    for _, root in [LLARS_ROOT, A_ScriptDir, A_ScriptDir . "\.."]
    {
        if (root != "" && FileExist(root . "\Assets\UI\banner.png"))
            return root . "\Assets\UI"
    }
    return ""
}

; The catalog is discovered once per process and shared by rotation and preview.
; Bundled themes are pinned first; user-added header_*.png files follow.
LLARS_VisualHeaderCatalog()
{
    global LLARS_VisualHeaderCatalogCache, LLARS_VisualHeaderCatalogIssues
    if IsObject(LLARS_VisualHeaderCatalogCache)
        return LLARS_VisualHeaderCatalogCache
    items := []
    seen := {}
    LLARS_VisualHeaderCatalogIssues := ""
    uiDir := LLARS_VisualHeaderFolder()
    for _, id in ["ribbon", "terrain", "topographic", "honeycomb", "mosaic", "spiral"
        , "digital_wave", "polygon_grid", "nebula_cloud", "shadow_botanica"
        , "wild_horses", "owl", "lotus", "mushrooms", "forest_naturescape"
        , "watercolor", "pointillism", "artisan_mosaic"]
    {
        path := LLARS_VisualAsset("header_" . id . ".png")
        reason := ""
        if LLARS_VisualHeaderValidateAsset(path, reason, w, h)
        {
            displayName := StrReplace(id, "_", " ")
            if InStr(id, "_")
                StringUpper, displayName, displayName, T
            items.Push({Id:id, Name:displayName, Path:path, Width:w, Height:h, Shipped:true})
            seen[id] := true
        }
        else
            LLARS_VisualHeaderCatalogIssues .= "Bundled header " . id . ": " . reason . "`n"
    }
    if (uiDir != "")
    {
        files := ""
        pattern := uiDir . "\header_*.png"
        Loop, Files, %pattern%, F
            files .= A_LoopFileName . "`n"
        Sort, files
        counts := {}
        Loop, Parse, files, `n, `r
        {
            if RegExMatch(A_LoopField, "i)^header_([a-z0-9][a-z0-9_-]{0,63})\.png$", candidate)
            {
                candidateId := candidate1
                StringLower, candidateId, candidateId
                counts[candidateId] := counts.HasKey(candidateId) ? counts[candidateId]+1 : 1
            }
        }
        Loop, Parse, files, `n, `r
        {
            fileName := A_LoopField
            if (fileName = "")
                continue
            if !RegExMatch(fileName, "i)^header_([a-z0-9][a-z0-9_-]{0,63})\.png$", match)
            {
                LLARS_VisualHeaderCatalogIssues .= "Skipped invalid header filename: " . fileName . "`n"
                continue
            }
            id := match1
            StringLower, id, id
            if (counts[id] > 1 && !seen.HasKey(id))
            {
                LLARS_VisualHeaderCatalogIssues .= "Skipped ambiguous case-colliding header: " . fileName . "`n"
                continue
            }
            if seen.HasKey(id)
            {
                ; Bundled header names are already registered; case-only duplicates
                ; and collisions cannot shadow a previously accepted entry.
                continue
            }
            path := uiDir . "\" . fileName
            attrs := DllCall("GetFileAttributesW", "WStr", path, "UInt")
            if (attrs = 0xFFFFFFFF || (attrs & 0x400) || (attrs & 0x10))
            {
                LLARS_VisualHeaderCatalogIssues .= "Skipped unsafe header file: " . fileName . "`n"
                continue
            }
            reason := ""
            if !LLARS_VisualHeaderValidateAsset(path, reason, w, h)
            {
                LLARS_VisualHeaderCatalogIssues .= "Skipped " . fileName . ": " . reason . "`n"
                continue
            }
            items.Push({Id:id, Name:StrReplace(SubStr(fileName, 8, StrLen(fileName)-11), "_", " ")
                , Path:path, Width:w, Height:h, Shipped:false})
            seen[id] := true
        }
    }
    LLARS_VisualHeaderCatalogCache := items
    return items
}

LLARS_VisualHeaderValidateAsset(path, ByRef reason, ByRef width := 0, ByRef height := 0)
{
    reason := ""
    width := 0
    height := 0
    if (path = "" || !FileExist(path))
    {
        reason := "file is missing"
        return false
    }
    FileGetSize, bytes, %path%
    if (ErrorLevel || bytes < 48 || bytes > 20000000)
    {
        reason := "file size is outside supported limits"
        return false
    }
    file := FileOpen(path, "r")
    if !IsObject(file)
    {
        reason := "cannot read the image"
        return false
    }
    VarSetCapacity(signature, 24, 0)
    count := file.RawRead(signature, 24)
    file.Close()
    if (count != 24 || NumGet(signature, 0, "UInt") != 0x474E5089
        || NumGet(signature, 4, "UInt") != 0x0A1A0A0D)
    {
        reason := "file is not a PNG"
        return false
    }
    if (NumGet(signature, 8, "UInt") != 0x0D000000 || NumGet(signature, 12, "UInt") != 0x52444849)
    {
        reason := "invalid PNG header"
        return false
    }
    declaredWidth := 0, declaredHeight := 0
    Loop, 4
    {
        declaredWidth := declaredWidth*256 + NumGet(signature, 15+A_Index, "UChar")
        declaredHeight := declaredHeight*256 + NumGet(signature, 19+A_Index, "UChar")
    }
    if (declaredWidth < 400 || declaredWidth > 4096 || declaredHeight < 60 || declaredHeight > 1024
        || declaredWidth < declaredHeight*4 || declaredWidth > declaredHeight*12 || declaredWidth*declaredHeight > 6000000)
    {
        reason := "header dimensions or aspect ratio are unsupported"
        return false
    }
    ; LoadPicture checks the actual decoded bitmap, not only the .png suffix.
    handle := LoadPicture(path, "", bitmapType)
    if (!handle || bitmapType != 0)
    {
        if (handle)
            DllCall("DeleteObject", "Ptr", handle)
        reason := "not a decodable PNG bitmap"
        return false
    }
    bitmapSize := (A_PtrSize = 8) ? 32 : 24
    VarSetCapacity(bitmap, bitmapSize, 0)
    result := DllCall("GetObjectW", "Ptr", handle, "Int", bitmapSize, "Ptr", &bitmap, "Int")
    if (result)
    {
        width := NumGet(bitmap, 4, "Int")
        height := NumGet(bitmap, 8, "Int")
    }
    DllCall("DeleteObject", "Ptr", handle)
    if (!result || width != declaredWidth || height != declaredHeight || width < 400 || width > 4096 || height < 60 || height > 1024
        || width < height*4 || width > height*12 || width*height > 6000000)
    {
        reason := "header dimensions or aspect ratio are unsupported"
        return false
    }
    return true
}

LLARS_VisualHeaderIndex(items, id)
{
    if (id = "")
        return 0
    StringLower, id, id
    for index, item in items
    {
        if (item.Id = id)
            return index
    }
    return 0
}

LLARS_VisualHeaderVariantName()
{
    global LLARS_VisualHeaderVariantSelected
    if (LLARS_VisualHeaderVariantSelected != "")
        return LLARS_VisualHeaderVariantSelected
    EnvGet, inheritedHeaderTheme, LLARS_HEADER_THEME
    if RegExMatch(inheritedHeaderTheme, "i)^[a-z0-9][a-z0-9_-]{0,63}$")
    {
        inheritedPath := LLARS_VisualAsset("header_" . inheritedHeaderTheme . ".png")
        if LLARS_VisualHeaderValidateAsset(inheritedPath, reason)
        {
            LLARS_VisualHeaderVariantSelected := inheritedHeaderTheme
            return inheritedHeaderTheme
        }
    }
    items := LLARS_VisualHeaderCatalog()
    total := items.Length()
    if (!total)
        return ""

    configPath := LLARS_VisualConfigPath()
    mode := LLARS_ConfigReadFile(configPath, "GUI Header", "mode", "sequential")
    StringLower, mode, mode
    lastVariant := LLARS_ConfigReadFile(configPath, "GUI Header", "last_variant", "0")
    if !RegExMatch(lastVariant, "^\d+$")
        lastVariant := 0
    if (lastVariant > total)
        lastVariant := 0
    lastName := LLARS_ConfigReadFile(configPath, "GUI Header", "last_name", "")
    previous := LLARS_VisualHeaderIndex(items, lastName)
    if (!previous)
        previous := lastVariant

    if (mode = "fixed")
    {
        fixedName := LLARS_ConfigReadFile(configPath, "GUI Header", "fixed_theme", "")
        index := LLARS_VisualHeaderIndex(items, fixedName)
        if (!index)
        {
            index := 1
        }
    }
    else if (mode = "random" && total > 1)
    {
        if (previous >= 1 && previous <= total)
        {
            maxChoice := total - 1
            Random, index, 1, %maxChoice%
            if (index >= previous)
                index += 1
        }
        else
            Random, index, 1, %total%
    }
    else
        index := Mod(previous, total) + 1

    LLARS_VisualHeaderVariantSelected := items[index].Id
    if (mode != "fixed" && configPath != "")
    {
        LLARS_PreferencesCommit([{Section:"GUI Header", Key:"last_variant", Value:index}
            , {Section:"GUI Header", Key:"last_name", Value:LLARS_VisualHeaderVariantSelected}])
    }
    return LLARS_VisualHeaderVariantSelected
}

LLARS_VisualHeaderSavePreferences(mode, fixedTheme, ByRef error)
{
    global LLARS_VisualHeaderVariantSelected
    error := ""
    if (mode != "sequential" && mode != "random" && mode != "fixed")
    {
        error := "Unsupported header selection mode."
        return false
    }
    items := LLARS_VisualHeaderCatalog()
    if (mode = "fixed" && !LLARS_VisualHeaderIndex(items, fixedTheme))
    {
        error := "Select a valid fixed header before saving."
        return false
    }
    configPath := LLARS_VisualConfigPath()
    if (configPath = "")
    {
        error := "The shared settings file was not found."
        return false
    }
    previousMode := LLARS_ConfigReadFile(configPath, "GUI Header", "mode", "sequential")
    previousFixed := LLARS_ConfigReadFile(configPath, "GUI Header", "fixed_theme", "")
    changes := [{Section:"GUI Header", Key:"mode", Value:mode}]
    if (mode = "fixed")
        changes.Push({Section:"GUI Header", Key:"fixed_theme", Value:fixedTheme})
    if !LLARS_PreferencesCommit(changes, error)
        return false
    ; A saved change applies when a new script is launched from Selector.
    ; The already-created GUI keeps its current image.
    if (previousMode != mode || (mode = "fixed" && previousFixed != fixedTheme))
        LLARS_VisualHeaderVariantSelected := ""
    return true
}

LLARS_VisualHeaderAsset(kind, mode := "")
{
    variant := LLARS_VisualHeaderVariantName()
    if (kind = "banner")
    {
        themedName := "header_" . variant . ".png"
        assetFile := LLARS_VisualAsset(themedName)
        return (assetFile != "") ? assetFile : LLARS_VisualAsset("banner.png")
    }
    return LLARS_VisualAsset("dashboard_" . mode . ".png")
}

; LLARS visual system for AutoHotkey v1.1.
; Original LLARS visual surfaces and native Win32 controls; no external GUI libraries.
; Styling never alters script execution, keyboard hooks, or window positioning.

LLARS_VisualAsset(name)
{
    global LLARS_ROOT
    ; A distinct local name avoids legacy AHK v1 environment-variable fallback.
    assetFile := ""
    if (LLARS_ROOT != "")
    {
        assetFile := LLARS_ROOT . "\Assets\UI\" . name
        if (FileExist(assetFile))
            return assetFile
    }
    assetFile := A_ScriptDir . "\Assets\UI\" . name
    if (FileExist(assetFile))
        return assetFile
    assetFile := A_ScriptDir . "\..\Assets\UI\" . name
    if (FileExist(assetFile))
        return assetFile
    return ""
}

LLARS_VisualDashboard(guiName, mode := "setup")
{
    ; Runtime-composed dashboard: one rotating header asset plus one shared body asset.
    ; This avoids storing repeated full-window themed composites while preserving the same UI.
    dashboardAssetPath := LLARS_VisualHeaderAsset("dashboard", mode)
    w := (mode = "setup") ? 432 : 417
    h := (mode = "setup") ? 426 : (mode = "running") ? 448 : (mode = "timer") ? 371 : 285
    headerH := 72
    bodyH := h - headerH
    if (dashboardAssetPath = "")
    {
        LLARS_VisualBanner(guiName, w, headerH)
        return false
    }
    LLARS_VisualBanner(guiName, w, headerH)
    Gui, %guiName%:Add, Picture, % "x0 y" . headerH . " w" . w . " h" . bodyH, % LLARS_ThemeArtwork(dashboardAssetPath,w,bodyH)
    return true
}

LLARS_VisualPrepare(guiName := "1", textSize := 10)
{
    global LLARS_VisualButtons, LLARS_VisualButtonCaptions, LLARS_VisualHookInstalled, LLARS_VisualHoverHwnd, LLARS_VisualShowHookInstalled, LLARS_ThemeDialogsReady
    if (!IsObject(LLARS_VisualButtons))
        LLARS_VisualButtons := {}
    ; A button's HWND can outlive changes in GUI focus/default GUI. Store its
    ; native caption when styling; never depend on WinGetTitle inside WM_DRAWITEM.
    if (!IsObject(LLARS_VisualButtonCaptions))
        LLARS_VisualButtonCaptions := {}
    if (!LLARS_VisualHookInstalled)
    {
        OnMessage(0x2B, "LLARS_VisualDrawButton") ; WM_DRAWITEM
        OnMessage(0x200, "LLARS_VisualMouseMove") ; WM_MOUSEMOVE
        OnMessage(0x2A3, "LLARS_VisualMouseLeave") ; WM_MOUSELEAVE
        LLARS_VisualHookInstalled := true
    }
    if (!LLARS_VisualShowHookInstalled)
    {
        OnMessage(0x18, "LLARS_VisualOnShowWindow")
        LLARS_VisualShowHookInstalled := true
    }
    LLARS_VisualEnsureIcon()
    Gui, %guiName%:Color, % LLARS_ThemeWindow("F3F6FB"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_ThemeDialogsReady := true
    Gui, %guiName%:Font, % LLARS_ThemeFont("s" . textSize . " Norm c24324A"), Segoe UI
}

; Shared modal geometry. All measurements are in AHK GUI logical pixels.
; Render decorations first; add native focusable controls afterwards.
; Compact stacked setup/config dialogs: the Close action is the final row
; inside one panel. Other dialogs continue to use the original two-card layout.
LLARS_VisualCompactStackLayout(rows, width := 300)
{
    if (rows < 1)
        rows := 1
    bodyY := 88
    buttonTop := bodyY + 20
    buttonHeight := 36
    buttonStep := 46
    lastBottom := buttonTop + (rows-1)*buttonStep + buttonHeight
    return {width:width, rows:rows, cardX:14, cardW:width-28, buttonX:36
        , buttonW:width-72, buttonY:buttonTop, buttonH:buttonHeight
        , step:buttonStep, bodyY:bodyY, bodyH:lastBottom+18-bodyY
        , footerButtonY:buttonTop+(rows-1)*buttonStep
        , height:lastBottom+32}
}

LLARS_VisualCompactStackCard(guiName, layout)
{
    LLARS_VisualCard(guiName, layout.cardX, layout.bodyY, layout.cardW, layout.bodyH)
}

; Small read-only confirmation for successful config edits and resets.
; Saving, capture timing, window focus and callers' return paths are unchanged.
LLARS_VisualConfigNotice(title, detail, context := "", duration := 1500)
{
    ; AHK v1 GUI v-variables created in functions must be global or static.
    global LLARSNoticeMeasure
    width := 444
    innerWidth := width - 24
    textWidth := width - 84

    ; Measure wrapped detail with the real Segoe UI font before making the card.
    ; This prevents long color-match lists or section names from clipping.
    Gui, 19:Destroy
    Gui, 19:+ToolWindow -Caption
    Gui, 19:Margin, 0, 0
    Gui, 19:Font, % LLARS_ThemeFont("s13 Bold c173A61"), Segoe UI
    Gui, 19:Add, Text, % "x0 y0 w" . textWidth . " vLLARSNoticeMeasure Center", %detail%
    Gui, 19:Show, Hide AutoSize, LLARSNoticeMeasure
    GuiControlGet, textPos, 19:Pos, LLARSNoticeMeasure
    Gui, 19:Destroy
    textHeight := textPosH
    if (textHeight < 27)
        textHeight := 27

    detailY := 104
    contextY := detailY + textHeight + 10
    contentBottom := (context != "") ? (contextY + 23) : (detailY + textHeight)
    height := contentBottom + 19
    cardHeight := height - 62

    Gui, 13u:Destroy
    Gui, 13:Destroy
    Gui, 13:+LastFound +AlwaysOnTop +ToolWindow -Caption +Disabled
    Gui, 13:Margin, 0, 0
    LLARS_VisualPrepare("13")
    LLARS_VisualBanner("13", width, 44)
    LLARS_VisualCard("13", 12, 52, innerWidth, cardHeight)
    Gui, 13:Font, % LLARS_ThemeFont("s10 Bold cFFFFFF"), Segoe UI
    Gui, 13:Add, Text, % "x14 y9 w" . (width-28) . " h25 Center BackgroundTrans", LLARS  |  SETTINGS SAVED
    Gui, 13:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, 13:Add, Text, % "x25 y64 w" . (width-50) . " h25 Center BackgroundTrans", %title%
    LLARS_VisualDivider("13", 30, 94, width - 60)
    Gui, 13:Font, % LLARS_ThemeFont("s13 Bold c173A61"), Segoe UI
    Gui, 13:Add, Text, % "x42 y" . detailY . " w" . textWidth . " h" . textHeight . " Center BackgroundTrans", %detail%
    if (context != "")
    {
        Gui, 13:Font, % LLARS_ThemeFont("s10 Bold c526783"), Segoe UI
        Gui, 13:Add, Text, % "x30 y" . contextY . " w" . (width-60) . " h23 Center BackgroundTrans", %context%
    }
    Gui, 13:Show, % "NoActivate xCenter y24 w" . width . " h" . height, LLARS Settings Confirmation
    Sleep, %duration%
    Gui, 13:Destroy
}

LLARS_VisualColorNotice(sectionName, rgb, matches, context := "", duration := 1800)
{
    if (!RegExMatch(rgb, "i)^0x[0-9a-f]{6}$"))
    {
        LLARS_VisualConfigNotice("COLOR UPDATED", sectionName . " = " . rgb, context, duration)
        return
    }
    StringUpper, rgb, rgb
    width := 444
    sectionHeight := LLARS_VisualNoticeTextHeight(sectionName, 13, width - 84)
    matchesText := (matches = "") ? "Unique" : "Matches: " . matches
    matchesHeight := LLARS_VisualNoticeTextHeight(matchesText, 10, width - 70)
    sectionY := 104
    rgbY := sectionY + sectionHeight + 7
    matchesY := rgbY + 32
    contextY := matchesY + matchesHeight + 9
    height := contextY + (context != "" ? 23 : 0) + 19

    Gui, 13u:Destroy
    Gui, 13:Destroy
    Gui, 13:+LastFound +AlwaysOnTop +ToolWindow -Caption +Disabled
    Gui, 13:Margin, 0, 0
    LLARS_VisualPrepare("13")
    LLARS_VisualBanner("13", width, 44)
    LLARS_VisualCard("13", 12, 52, width - 24, height - 62)
    Gui, 13:Font, % LLARS_ThemeFont("s10 Bold cFFFFFF"), Segoe UI
    Gui, 13:Add, Text, % "x14 y9 w" . (width - 28) . " h25 Center BackgroundTrans", LLARS  |  SETTINGS SAVED
    Gui, 13:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, 13:Add, Text, % "x25 y64 w" . (width - 50) . " h25 Center BackgroundTrans", COLOR UPDATED
    LLARS_VisualDivider("13", 30, 94, width - 60)
    Gui, 13:Font, % LLARS_ThemeFont("s13 Bold c173A61"), Segoe UI
    Gui, 13:Add, Text, % "x42 y" . sectionY . " w" . (width - 84) . " h" . sectionHeight . " Center BackgroundTrans", %sectionName%
    Gui, 13:Add, Text, % "x147 y" . rgbY . " w124 h27 Center BackgroundTrans", %rgb%
    swatchColor := SubStr(rgb, 3)
    Gui, 13:Add, Progress, % "x276 y" . (rgbY + 1) . " w24 h24 +Border -Theme c" . swatchColor . " BackgroundE1E7EF Range0-100", 100
    Gui, 13:Font, % LLARS_ThemeFont("s10 Bold c526783"), Segoe UI
    Gui, 13:Add, Text, % "x35 y" . matchesY . " w" . (width - 70) . " h" . matchesHeight . " Center BackgroundTrans", %matchesText%
    if (context != "")
        Gui, 13:Add, Text, % "x30 y" . contextY . " w" . (width - 60) . " h23 Center BackgroundTrans", %context%
    Gui, 13:Show, % "NoActivate xCenter y24 w" . width . " h" . height, LLARS Settings Confirmation
    Sleep, %duration%
    Gui, 13:Destroy
}

LLARS_VisualNoticeTextHeight(text, size, width)
{
    global LLARSNoticeMeasure
    Gui, 19:Destroy
    Gui, 19:+ToolWindow -Caption
    Gui, 19:Margin, 0, 0
    Gui, 19:Font, % LLARS_ThemeFont("s" . size . " Bold c173A61"), Segoe UI
    Gui, 19:Add, Text, % "x0 y0 w" . width . " vLLARSNoticeMeasure Center", %text%
    Gui, 19:Show, Hide AutoSize, LLARSNoticeMeasure
    GuiControlGet, textPos, 19:Pos, LLARSNoticeMeasure
    Gui, 19:Destroy
    return (textPosH > 27) ? textPosH : 27
}

LLARS_VisualCapturePrompt(guiName, title, detail, width := 540)
{
    global LLARSCapturePromptDetail, LLARSCapturePromptMeasure
    textWidth := width - 56

    Gui, 18:Destroy
    Gui, 18:+ToolWindow -Caption
    Gui, 18:Margin, 0, 0
    Gui, 18:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, 18:Add, Text, % "x0 y0 w" . textWidth . " vLLARSCapturePromptMeasure Center", %detail%
    Gui, 18:Show, Hide AutoSize, LLARSCapturePromptMeasure
    GuiControlGet, capturePos, 18:Pos, LLARSCapturePromptMeasure
    Gui, 18:Destroy
    textHeight := capturePosH
    if (textHeight < 24)
        textHeight := 24

    headerHeight := 64
    cardY := 74
    cardX := 10
    cardW := width - 20
    cardH := textHeight + 26
    textY := cardY + Floor((cardH - textHeight) / 2)
    height := cardY + cardH + 10

    Gui, %guiName%:Destroy
    Gui, %guiName%:+LastFound +AlwaysOnTop +ToolWindow -Caption +Disabled
    Gui, %guiName%:Margin, 0, 0
    LLARS_VisualPrepare(guiName)
    LLARS_VisualBanner(guiName, width, headerHeight)
    Gui, %guiName%:Font, % LLARS_ThemeFont("s14 Bold cFFFFFF"), Segoe UI
    Gui, %guiName%:Add, Text, % "x12 y8 w" . (width-24) . " h24 Center BackgroundTrans", LLARS
    Gui, %guiName%:Font, % LLARS_ThemeFont("s10 Bold cDCE7F4"), Segoe UI
    Gui, %guiName%:Add, Text, % "x12 y34 w" . (width-24) . " h18 Center BackgroundTrans", %title%
    LLARS_VisualCard(guiName, cardX, cardY, cardW, cardH)
    Gui, %guiName%:Font, % LLARS_ThemeFont("s11 Bold c173A61"), Segoe UI
    Gui, %guiName%:Add, Text, % "x28 y" . textY . " w" . textWidth . " h" . textHeight . " Center +0x200 BackgroundTrans vLLARSCapturePromptDetail", %detail%
    Gui, %guiName%:Show, % "NoActivate xCenter y0 w" . width . " h" . height, LLARS Capture Prompt
}

LLARS_VisualCapturePromptUpdate(guiName, detail)
{
    GuiControl, %guiName%:, LLARSCapturePromptDetail, %detail%
}

LLARS_VisualModalHeader(guiName, width, title)
{
    LLARS_VisualBanner(guiName, width, 73)
    Gui, %guiName%:Font, % LLARS_ThemeFont("s14 Bold cFFFFFF"), Segoe UI
    Gui, %guiName%:Add, Text, % "x12 y9 w" . (width-24) . " h27 Center BackgroundTrans", LLARS
    Gui, %guiName%:Font, % LLARS_ThemeFont("s10 Bold cDCE7F4"), Segoe UI
    Gui, %guiName%:Add, Text, % "x12 y38 w" . (width-24) . " h21 Center BackgroundTrans", %title%
    Gui, %guiName%:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
}

; Solid-color native surfaces avoid the disabled/themed progress-bar treatment.
; Decorations are created before content, so controls retain their hit targets.
LLARS_VisualCard(guiName, x, y, width, height, kind := "white")
{
    if (width < 4 || height < 4)
        return
    asset := "panel.png"
    exact := "panel_" . width . "x" . height . ".png"
    panelAssetPath := LLARS_VisualAsset(exact)
    if (panelAssetPath = "")
        panelAssetPath := LLARS_VisualAsset(asset)
    if (panelAssetPath != "")
    {
        Gui, %guiName%:Add, Picture, % "x" . x . " y" . y . " w" . width . " h" . height . " hwndllarsCardHwnd", % LLARS_ThemeArtwork(panelAssetPath,width,height)
        LLARS_ThemeRegisterCard(llarsCardHwnd)
    }
}

LLARS_VisualDivider(guiName, x, y, width)
{
    Gui, %guiName%:Add, Text, % LLARS_ThemeOptions("x" . x . " y" . y . " w" . width . " h1 Disabled BackgroundE6ECF3 hwndllarsThemeFillHwnd")
    LLARS_ThemeRegisterFill(llarsThemeFillHwnd,"E6ECF3")
}

LLARS_VisualAccent(guiName, width)
{
    ; The accent is already built into the shared banner/surface artwork.
    return
}

LLARS_VisualBanner(guiName, width, height)
{
    bannerAssetPath := LLARS_VisualHeaderAsset("banner")
    if (bannerAssetPath != "" && FileExist(bannerAssetPath))
    {
        Gui, %guiName%:Add, Picture, % "x0 y0 w" . width . " h" . height . " hwndbannerHwnd", %bannerAssetPath%
        LLARS_VisualBannerControl(DllCall("user32\GetParent","Ptr",bannerHwnd,"Ptr"),bannerHwnd)
    }
}

; Store the actual picture control, not a guessed solid header color.
LLARS_VisualBannerControl(parent,control := 0)
{
    static banners := {}
    if (control && parent)
    {
        stale := []
        for hwnd,child in banners
            if (!DllCall("user32\IsWindow","Ptr",child) || DllCall("user32\GetParent","Ptr",child,"Ptr")!=hwnd)
                stale.Push(hwnd)
        for _,hwnd in stale
            banners.Delete(hwnd)
        banners[parent] := control
    }
    if !banners.HasKey(parent)
        return 0
    child := banners[parent]
    if (!DllCall("user32\IsWindow","Ptr",child) || DllCall("user32\GetParent","Ptr",child,"Ptr")!=parent)
    {
        banners.Delete(parent)
        return 0
    }
    return child
}

; Copy the exact portion of the displayed artwork underneath a header button.
; Return 0 for ordinary buttons, 1 for a successful copy, -1 for a header
; button whose bitmap could not be accessed. Never read pixels from the desktop.
LLARS_VisualBannerBacking(parent,control,dc,left,top,right,bottom)
{
    banner := LLARS_VisualBannerControl(parent)
    if (!banner)
        return 0
    VarSetCapacity(b,16,0), VarSetCapacity(c,16,0)
    if (!DllCall("user32\GetWindowRect","Ptr",banner,"Ptr",&b) || !DllCall("user32\GetWindowRect","Ptr",control,"Ptr",&c))
        return 0
    bx := NumGet(b,0,"Int"), by := NumGet(b,4,"Int")
    bw := NumGet(b,8,"Int")-bx, bh := NumGet(b,12,"Int")-by
    cx := NumGet(c,0,"Int"), cy := NumGet(c,4,"Int")
    cr := NumGet(c,8,"Int"), cb := NumGet(c,12,"Int")
    if (bw<=0 || bh<=0 || cx<bx || cy<by || cr>bx+bw || cb>by+bh)
        return 0
    bitmap := DllCall("user32\SendMessageW","Ptr",banner,"UInt",0x173,"Ptr",0,"Ptr",0,"Ptr")
    if (!bitmap)
        return -1
    bytes := A_PtrSize=8 ? 32 : 24
    VarSetCapacity(info,bytes,0)
    if !DllCall("gdi32\GetObjectW","Ptr",bitmap,"Int",bytes,"Ptr",&info,"Int")
        return -1
    iw := NumGet(info,4,"Int"), ih := Abs(NumGet(info,8,"Int"))
    if (iw<=0 || ih<=0 || right<=left || bottom<=top)
        return -1
    sx := Floor((cx-bx)*iw/bw), sy := Floor((cy-by)*ih/bh)
    sw := Max(1,Ceil((cr-bx)*iw/bw)-sx), sh := Max(1,Ceil((cb-by)*ih/bh)-sy)
    sw := Min(iw-sx,sw), sh := Min(ih-sy,sh)
    src := DllCall("gdi32\CreateCompatibleDC","Ptr",dc,"Ptr")
    if (!src)
        return -1
    previous := DllCall("gdi32\SelectObject","Ptr",src,"Ptr",bitmap,"Ptr")
    ok := false
    if (previous && previous!=-1)
    {
        ok := DllCall("gdi32\StretchBlt","Ptr",dc,"Int",left,"Int",top,"Int",right-left,"Int",bottom-top
            ,"Ptr",src,"Int",sx,"Int",sy,"Int",sw,"Int",sh,"UInt",0xCC0020,"Int")
        DllCall("gdi32\SelectObject","Ptr",src,"Ptr",previous,"Ptr")
    }
    DllCall("gdi32\DeleteDC","Ptr",src)
    ; The picture owns its bitmap. Do not delete that handle.
    return ok ? 1 : -1
}

; Finish the first GUI paint before synchronous input initialization. This does
; not introduce a timer or claim input readiness; it only flushes native painting.
; A hidden dashboard can miss an owner-draw button or transparent text paint
; when setup/capture windows are destroyed. Restore the existing GUI rather
; than rebuilding it: preserve every control handle, label, and current value.
LLARS_VisualRestoreMain()
{
    global LLARSMainGuiHwnd
    hwnd := LLARSMainGuiHwnd
    if (!hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd))
        return false
    Gui, 1:Show
    ; Reconcile owner-draw controls, then synchronously redraw all children.
    ; The same full paint is used after the original dashboard creation.
    LLARS_VisualStyleControls(hwnd)
    return LLARS_VisualPaintReady(hwnd)
}

LLARS_VisualPaintReady(hwnd)
{
    if (!hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd))
        return false
    ; RDW_INVALIDATE | RDW_ERASE | RDW_ALLCHILDREN | RDW_UPDATENOW.
    DllCall("user32\RedrawWindow", "Ptr", hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185)
    Sleep, -1
    return true
}

; Movement Studio is a critical-thread GUI that also paints while its
; simulation or a modal child is active. Handle WM_DRAWITEM synchronously
; at the window procedure, without relying on an interruptible OnMessage
; thread or on a hover-triggered repaint. Other LLARS GUIs are unchanged.
LLARS_VisualAttachStudioPaint(hwnd)
{
    static callback := 0
    if (!hwnd || !DllCall("user32\IsWindow","Ptr",hwnd))
        return false
    if (!callback)
        callback := RegisterCallback("LLARS_VisualStudioSubclass","Fast",6)
    if (!callback)
        return false
    return LLARS_VisualInstallSubclass(hwnd,callback,1)
}

LLARS_VisualInstallSubclass(hwnd,callback,id)
{
    global LLARS_VisualSubclasses, LLARS_VisualShuttingDown
    if (LLARS_VisualShuttingDown || !hwnd || !callback || !DllCall("user32\IsWindow","Ptr",hwnd))
        return false
    if !DllCall("comctl32\SetWindowSubclass","Ptr",hwnd,"Ptr",callback,"UPtr",id,"UPtr",callback,"Int")
        return false
    if !IsObject(LLARS_VisualSubclasses)
        LLARS_VisualSubclasses := {}
    key := hwnd . ":" . callback . ":" . id
    LLARS_VisualSubclasses[key] := {hwnd:hwnd,callback:callback,id:id}
    return true
}

LLARS_VisualRemoveSubclass(hwnd,callback,id)
{
    global LLARS_VisualSubclasses
    removed := DllCall("comctl32\RemoveWindowSubclass","Ptr",hwnd,"Ptr",callback,"UPtr",id,"Int")
    if IsObject(LLARS_VisualSubclasses)
        LLARS_VisualSubclasses.Delete(hwnd . ":" . callback . ":" . id)
    return removed
}

; Uninstall native callbacks while the interpreter and GUI handles are valid.
; ExitApp and Reload both pass through OnExit, including Creator and runtime GUIs.
LLARS_VisualOnExit(reason,code)
{
    global LLARS_VisualShuttingDown, LLARS_VisualSubclasses, LLARS_VisualIconCbtHook
    global LLARS_VisualIconTimerCallback, LLARS_VisualPostShowPending
    global LLARS_VisualHookInstalled, LLARS_VisualShowHookInstalled
    if (LLARS_VisualShuttingDown)
        return 0
    LLARS_VisualShuttingDown := true
    if IsObject(LLARS_VisualIconTimerCallback)
        SetTimer, % LLARS_VisualIconTimerCallback, Delete
    if IsObject(LLARS_VisualPostShowPending)
        for _, timer in LLARS_VisualPostShowPending
            if IsObject(timer)
                SetTimer, % timer, Delete
    LLARS_VisualPostShowPending := {}
    if (LLARS_VisualHookInstalled)
    {
        OnMessage(0x2B,"LLARS_VisualDrawButton",0)
        OnMessage(0x200,"LLARS_VisualMouseMove",0)
        OnMessage(0x2A3,"LLARS_VisualMouseLeave",0)
    }
    if (LLARS_VisualShowHookInstalled)
        OnMessage(0x18,"LLARS_VisualOnShowWindow",0)
    if (LLARS_VisualIconCbtHook)
    {
        DllCall("user32\UnhookWindowsHookEx","Ptr",LLARS_VisualIconCbtHook,"Int")
        LLARS_VisualIconCbtHook := 0
    }
    if IsObject(LLARS_VisualSubclasses)
    {
        ; Do not free callback pointers here. A native dispatch already on the
        ; stack may still unwind. Removing the registrations prevents new calls.
        for _, item in LLARS_VisualSubclasses
            if DllCall("user32\IsWindow","Ptr",item.hwnd)
                DllCall("comctl32\RemoveWindowSubclass","Ptr",item.hwnd,"Ptr",item.callback,"UPtr",item.id,"Int")
        LLARS_VisualSubclasses := {}
    }
    if IsFunc("LLARS_LabStopWork")
        Func("LLARS_LabStopWork").Call()
    return 0
}

LLARS_VisualStudioSubclass(hwnd,msg,wParam,lParam,subclassId,callback)
{
    savedError := ErrorLevel
    if (msg=0x2B && LLARS_VisualDrawButton(wParam,lParam,msg,hwnd)=1)
    {
        ErrorLevel := savedError
        return 1
    }
    if ((msg=0x138 || msg=0x135 || msg=0x133 || msg=0x134) && LLARS_ThemeEnabled())
    {
        ; Let AHK set the HDC's existing foreground and font first. Replace
        ; only the backing brush for registered labels/decoration and checks.
        originalBrush := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
        brush := LLARS_ThemeControlBrush(hwnd,msg,wParam,lParam)
        ErrorLevel := savedError
        return brush ? brush : originalBrush
    }
    if (msg=0x111 && LLARS_ThemeEnabled() && lParam && ((wParam>>16)=1 || (wParam>>16)=8) && LLARS_ThemeClass(lParam)="ComboBox")
        DllCall("user32\InvalidateRect","Ptr",lParam,"Ptr",0,"Int",0)
    if (msg=0x82)
    {
        LLARS_ThemeSurfaceState(hwnd,"remove")
        LLARS_VisualRemoveSubclass(hwnd,callback,subclassId)
    }
    result := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
    ErrorLevel := savedError
    return result
}

LLARS_VisualFinish(guiName)
{
    Gui, %guiName%:+LastFound
    hwnd := WinExist()
    if (hwnd)
    {
        LLARS_VisualWindow(hwnd)
        ; Only presentation windows opt into the scroll fallback; screen
        ; coordinate overlays and pixel-based movement canvases never do.
        if guiName in LauncherPrefs,ThemeEditor,RunSettings,LicenseView,CreatorFlow,FVLog,InsightsHistory,PersonalStats,ScriptInsights,StatsDate,InsightsCycles,InsightsTimeline,TimelineBudget,HealthCenter,HealthReport,SetupWizard,PersonalLibrary,PersonalSnapshots,ReleaseRecovery,Dev,DevTools,DetectCfg,PathCfg,HeaderPrefs,LauncherHotkeys,SetupCheck,Targeting,ShareLibrary,ToolsHub,TimerHelper,TimerSetup,ConfigSettings,ScriptBackups,ScriptBackupPreview,ConfigStudio,CSCopies,CSCompare,CSWorkspace,WorkspaceReview,WorkspaceShared,DisplayReview,CSProfileEdit,Combo,20,21,Audit,Instructions,SetupReview,LauncherAdd,EditScripts,GitHubUrl,GitHubPick,GitHubLink,GitHubUpdate,CustomGuide,Identity,Guide,Preview,Banking,Starter,APIHelp,ActionEdit,FlowEdit,CustomEdit,KeyPick,ConfigMgr,ConfigEdit,Requirements,RuntimeEstimate
            LLARS_DpiViewportBind(hwnd,guiName)
    }
}

; The selector normally uses Windows-native buttons so captions never depend
; on WM_DRAWITEM. Navigation and selected primary actions explicitly opt
; into the LLARS owner-draw role by HWND.
; Gameplay and Creator windows retain their existing owner-draw appearance.
LLARS_VisualNativeLauncherWindow(hwnd)
{
    global LLARSSelectorHwnd
    return (hwnd && LLARSSelectorHwnd && hwnd = LLARSSelectorHwnd)
}

; The import dialog uses native buttons for caption/render reliability at
; different DPI scales. Its green Import action is registered explicitly.
LLARS_VisualNativeButtonWindow(hwnd)
{
    global LLARSCustomHwnd, LLARSCustomGuideHwnd, LLARSGitHubUrlHwnd, LLARSGitHubPickHwnd
    global LLARS_HelpHwnd
    ; The Help Center's six ordinary navigation/search buttons must stay native:
    ; owner-draw conversion left some controls as unlabeled rectangles on Windows.
    ; Home and Close are the only Help controls explicitly styled by HWND.
    if (hwnd && LLARS_HelpHwnd && hwnd = LLARS_HelpHwnd)
        return true
    return LLARS_VisualNativeLauncherWindow(hwnd) || (hwnd && ((LLARSCustomHwnd && hwnd = LLARSCustomHwnd) || (LLARSCustomGuideHwnd && hwnd = LLARSCustomGuideHwnd) || (LLARSGitHubUrlHwnd && hwnd = LLARSGitHubUrlHwnd) || (LLARSGitHubPickHwnd && hwnd = LLARSGitHubPickHwnd)))
}

LLARS_VisualWindow(hwnd)
{
    if (!hwnd)
        return
    caption := LLARS_ThemeEnabled() ? LLARS_ThemeRef(LLARS_Theme().surface) : 0x00FBF6F3
    ink := LLARS_ThemeEnabled() ? LLARS_ThemeRef(LLARS_Theme().text) : 0x004A3224
    if (LLARS_ThemeEnabled())
        LLARS_VisualAttachStudioPaint(hwnd)
    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 35, "UInt*", caption, "UInt", 4, "Int")
    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 36, "UInt*", ink, "UInt", 4, "Int")
    corner := 2
    DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 33, "UInt*", corner, "UInt", 4, "Int")
    LLARS_VisualMainIcon(hwnd)
    if (LLARS_ThemeEnabled() || !LLARS_VisualNativeButtonWindow(hwnd))
        LLARS_VisualStyleControls(hwnd)
    ; Updating a control to BS_OWNERDRAW after creation only invalidates it.
    ; Force a full synchronous first paint so no caption, icon or control can
    ; be left blank until hover, focus or a later window activation.
    LLARS_VisualPaintReady(hwnd)
}

; Read child-button captions using the native HWND instead of window-title
; matching, which can return no text for a child during nested GUI/MsgBox paint.
LLARS_VisualControlCaption(hwnd)
{
    if (!hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd))
        return ""
    length := DllCall("user32\GetWindowTextLengthW", "Ptr", hwnd, "Int")
    if (length <= 0 || length > 1024)
        return ""
    VarSetCapacity(buffer, (length + 1) * 2, 0)
    written := DllCall("user32\GetWindowTextW", "Ptr", hwnd, "Ptr", &buffer, "Int", length + 1, "Int")
    return written > 0 ? StrGet(&buffer, written, "UTF-16") : ""
}

; Turn ordinary push buttons into original LLARS-drawn rounded controls.
; Keep the real HWND/button class, accelerator, g-label, tab order, and clicks.
; Skip radio buttons, checkboxes, group boxes, and graphical/icon buttons.
; Drop captions and roles for controls whose Win32 handles were destroyed.
; A long-running LLARS session opens and closes many modal dialogs. The
; retained caption fallback must not accumulate dead entries indefinitely.
LLARS_VisualPruneButtonRegistry()
{
    global LLARS_VisualButtons, LLARS_VisualButtonCaptions, LLARS_VisualHoverHwnd, LLARS_VisualActiveButtons
    if !IsObject(LLARS_VisualButtons)
        return
    stale := []
    for controlHwnd, role in LLARS_VisualButtons
    {
        if !DllCall("user32\IsWindow", "Ptr", controlHwnd)
            stale.Push(controlHwnd)
    }
    for _, controlHwnd in stale
    {
        LLARS_VisualButtons.Delete(controlHwnd)
        if (IsObject(LLARS_VisualActiveButtons) && LLARS_VisualActiveButtons.HasKey(controlHwnd))
            LLARS_VisualActiveButtons.Delete(controlHwnd)
        if (IsObject(LLARS_VisualButtonCaptions) && LLARS_VisualButtonCaptions.HasKey(controlHwnd))
            LLARS_VisualButtonCaptions.Delete(controlHwnd)
        if (LLARS_VisualHoverHwnd = controlHwnd)
            LLARS_VisualHoverHwnd := 0
    }
}

LLARS_VisualRegisterButton(hwnd, caption, allowLauncher := false)
{
    global LLARS_VisualButtons, LLARS_VisualButtonCaptions
    if (!allowLauncher && LLARS_VisualNativeButtonWindow(DllCall("user32\GetParent", "Ptr", hwnd, "Ptr")))
        return false
    if (!hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd))
        return false
    VarSetCapacity(className, 64, 0)
    DllCall("user32\GetClassNameW", "Ptr", hwnd, "Ptr", &className, "Int", 32)
    if (StrGet(&className, "UTF-16") != "Button")
        return false
    style := DllCall("user32\GetWindowLong" . (A_PtrSize = 8 ? "PtrW" : "W"), "Ptr", hwnd, "Int", -16, "Ptr")
    buttonType := style & 0xF
    if (buttonType != 0xB)
    {
        if ((buttonType != 0 && buttonType != 1) || (style & 0xC0))
            return false
        newStyle := (style & ~0xF) | 0xB
        DllCall("user32\SetWindowLong" . (A_PtrSize = 8 ? "PtrW" : "W"), "Ptr", hwnd, "Int", -16, "Ptr", newStyle, "Ptr")
        style := DllCall("user32\GetWindowLong" . (A_PtrSize = 8 ? "PtrW" : "W"), "Ptr", hwnd, "Int", -16, "Ptr")
        if ((style & 0xF) != 0xB)
            return false
    }
    if (!IsObject(LLARS_VisualButtons))
        LLARS_VisualButtons := {}
    if (!IsObject(LLARS_VisualButtonCaptions))
        LLARS_VisualButtonCaptions := {}
    actualCaption := LLARS_VisualControlCaption(hwnd)
    if (actualCaption != "")
        caption := actualCaption
    LLARS_VisualButtonCaptions[hwnd] := caption
    LLARS_VisualButtons[hwnd] := LLARS_VisualButtonRole(caption)
    DllCall("user32\InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 1)
    return true
}

LLARS_VisualStyleControls(hwnd)
{
    global LLARS_VisualButtons, LLARS_VisualButtonCaptions
    ; AHK native pushbuttons are an intentional reliability requirement in
    ; the launcher. Never rewrite their BS_PUSHBUTTON style as BS_OWNERDRAW.
    if (!LLARS_ThemeEnabled() && LLARS_VisualNativeButtonWindow(hwnd))
        return
    LLARS_VisualPruneButtonRegistry()
    ; Pre-show control lookup must also discover buttons on hidden GUIs.
    wasDetectHidden := A_DetectHiddenWindows
    DetectHiddenWindows, On
    WinGet, controls, ControlListHwnd, ahk_id %hwnd%
    DetectHiddenWindows, %wasDetectHidden%
    Loop, Parse, controls, `n, `r
    {
        control := A_LoopField
        if (!control)
            continue
        VarSetCapacity(className, 96, 0)
        DllCall("user32\GetClassNameW", "Ptr", control, "Ptr", &className, "Int", 48)
        class := StrGet(&className, "UTF-16")
        if (class = "Button")
        {
            style := DllCall("user32\GetWindowLong" . (A_PtrSize = 8 ? "PtrW" : "W"), "Ptr", control, "Int", -16, "Ptr")
            buttonType := style & 0xF
            if ((buttonType != 0 && buttonType != 0xB) || (style & 0xC0))
                continue
            caption := LLARS_VisualControlCaption(control)
            if (caption = "")
                continue
            LLARS_VisualButtonCaptions[control] := caption
            LLARS_VisualButtons[control] := LLARS_VisualButtonRole(caption)
            if (buttonType != 0xB)
            {
                newStyle := (style & ~0xF) | 0xB ; BS_OWNERDRAW
                DllCall("user32\SetWindowLong" . (A_PtrSize = 8 ? "PtrW" : "W"), "Ptr", control, "Int", -16, "Ptr", newStyle, "Ptr")
            }
            DllCall("user32\InvalidateRect", "Ptr", control, "Ptr", 0, "Int", 1)
        }
        else if (LLARS_ThemeEnabled())
            LLARS_ThemeNative(control,class)
        else if (class = "SysListView32" || class = "SysTreeView32" || class = "Edit" || class = "ComboBox" || class = "ListBox")
            DllCall("uxtheme\SetWindowTheme", "Ptr", control, "WStr", "Explorer", "Ptr", 0)
    }
}

LLARS_VisualIsGuiWindow(hwnd)
{
    if (!hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd))
        return false
    VarSetCapacity(className, 64, 0)
    DllCall("user32\GetClassNameW", "Ptr", hwnd, "Ptr", &className, "Int", 32)
    return StrGet(&className, "UTF-16") = "AutoHotkeyGUI"
}

LLARS_VisualOnShowWindow(isShowing, lParam, msg, hwnd)
{
    global LLARS_VisualButtons, LLARS_VisualPostShowPending
    if (!isShowing || !LLARS_VisualIsGuiWindow(hwnd))
        return
    ; Apply the process icon before the first visible GUI paint.
    LLARS_VisualMainIcon(hwnd)
    if (LLARS_ThemeEnabled())
        LLARS_VisualAttachStudioPaint(hwnd)
    if (!LLARS_ThemeEnabled() && LLARS_VisualNativeButtonWindow(hwnd))
        return
    LLARS_VisualStyleControls(hwnd)
    if (!IsObject(LLARS_VisualButtons))
        return
    hasButtons := false
    for buttonHwnd, role in LLARS_VisualButtons
    {
        if (DllCall("user32\GetParent", "Ptr", buttonHwnd, "Ptr") = hwnd)
        {
            hasButtons := true
            break
        }
    }
    if (!hasButtons)
        return
    if (!IsObject(LLARS_VisualPostShowPending))
        LLARS_VisualPostShowPending := {}
    if (LLARS_VisualPostShowPending.HasKey(hwnd))
        return
    paintCallback := Func("LLARS_VisualPostShowPaint").Bind(hwnd)
    LLARS_VisualPostShowPending[hwnd] := paintCallback
    SetTimer, % paintCallback, -80
}

LLARS_VisualPostShowPaint(hwnd)
{
    global LLARS_VisualButtons, LLARS_VisualPostShowPending
    if (IsObject(LLARS_VisualPostShowPending))
        LLARS_VisualPostShowPending.Delete(hwnd)
    if (!LLARS_VisualIsGuiWindow(hwnd) || !DllCall("user32\IsWindowVisible", "Ptr", hwnd))
        return
    if (!LLARS_ThemeEnabled() && LLARS_VisualNativeButtonWindow(hwnd))
        return
    LLARS_VisualStyleControls(hwnd)
    for buttonHwnd, role in LLARS_VisualButtons
    {
        if (DllCall("user32\GetParent", "Ptr", buttonHwnd, "Ptr") = hwnd
            && DllCall("user32\IsWindowVisible", "Ptr", buttonHwnd))
            DllCall("user32\RedrawWindow", "Ptr", buttonHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x105)
    }
}

; The active launcher state is a style property, not a bullet prepended to text.
; Using HWND state keeps native button labels centered and accessible.
LLARS_VisualSetLauncherActive(controlName, active)
{
    GuiControlGet, buttonHwnd, 1:Hwnd, %controlName%
    return LLARS_VisualSetButtonActive(buttonHwnd, active)
}

LLARS_VisualSetButtonActive(buttonHwnd, active)
{
    global LLARS_VisualActiveButtons
    if (!buttonHwnd || !DllCall("user32\IsWindow", "Ptr", buttonHwnd))
        return false
    if !IsObject(LLARS_VisualActiveButtons)
        LLARS_VisualActiveButtons := {}
    if (active)
        LLARS_VisualActiveButtons[buttonHwnd] := true
    else if (LLARS_VisualActiveButtons.HasKey(buttonHwnd))
        LLARS_VisualActiveButtons.Delete(buttonHwnd)
    DllCall("user32\InvalidateRect", "Ptr", buttonHwnd, "Ptr", 0, "Int", 1)
    return true
}

LLARS_VisualButtonRole(caption)
{
    if (caption = "Help Center")
        return "launcher-home"
    ; A selected AHK launcher tab/rail button is still a native Button,
    ; but uses a persistent high-contrast active treatment.
    if (SubStr(caption, 1, 2) = "● ")
        return "launcher-active"
    if (caption = "Import .ahk" || caption = "Verify and Download" || caption = "Use Selected Script")
        return "launcher-home"
    if (caption = "Launch App" || caption = "Add to Tools & Apps" || caption = "Add Tool")
        return "launcher-home"
    if (caption = "Change Version")
        return "primary"
    if (caption = "Remove Shortcut")
        return "danger"
    if (caption = "Edit Selected Script" || caption = "Save Details" || caption = "Save Step" || caption = "Start With an Example" || caption = "Add This Step" || caption = "Create My Script" || caption = "Use This Example" || caption = "Show Me This Step" || caption = "Check & Save" || caption = "Check Script Now")
        return "launcher-home"
    if (caption = "Open Script / Setup" || caption = "Browse Scripts" || caption = "View Script Details")
        return "launcher-primary"
    if (caption = "Live Code" || caption = "Hide Live Code" || caption = "Check for GitHub Updates" || caption = "Link GitHub Updates" || caption = "Check and Link")
        return "primary"
    if (caption = "Apply Reviewed Update")
        return "launcher-home"
    if (RegExMatch(caption, "i)^(Start|Run|Select Script|Open Guided Builder|Save( Changes)?|Create|Confirm|OK|Apply|Next|Finish|Continue|Add Step|Generate|Open Project)$"))
        return "primary"
    if (RegExMatch(caption, "i)^(Exit LLARS|Close Selector|Close Setup|Close Config Settings|Close Coordinates|Close Colors|Close Hotkeys|Close Input Settings|Close Information|Close Error|Close|Cancel|Cancel Download|Delete|Remove|Stop)$"))
        return "danger"
    return "secondary"
}

; Native owner-drawn buttons retain Windows mouse and click routing.
; Hover tracking changes paint state only; it never intercepts user input.
LLARS_VisualMouseMove(wParam, lParam, msg, hwnd)
{
    global LLARS_VisualButtons, LLARS_VisualHoverHwnd
    if (!IsObject(LLARS_VisualButtons))
        return
    if (!LLARS_VisualButtons.HasKey(hwnd))
    {
        MouseGetPos, , , , childHwnd, 2
        if (!LLARS_VisualButtons.HasKey(childHwnd))
            return
        hwnd := childHwnd
    }
    if (!DllCall("user32\IsWindowEnabled", "Ptr", hwnd))
        return
    if (LLARS_VisualHoverHwnd = hwnd)
        return
    prior := LLARS_VisualHoverHwnd
    LLARS_VisualHoverHwnd := hwnd
    if (prior && DllCall("user32\IsWindow", "Ptr", prior))
        DllCall("user32\InvalidateRect", "Ptr", prior, "Ptr", 0, "Int", 0)
    DllCall("user32\InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 0)
    size := (A_PtrSize = 8 ? 24 : 16)
    VarSetCapacity(tme, size, 0)
    NumPut(size, tme, 0, "UInt")
    NumPut(0x2, tme, 4, "UInt")
    NumPut(hwnd, tme, 8, "Ptr")
    DllCall("user32\TrackMouseEvent", "Ptr", &tme)
}

LLARS_VisualMouseLeave(wParam, lParam, msg, hwnd)
{
    global LLARS_VisualHoverHwnd
    if (LLARS_VisualHoverHwnd != hwnd)
        return
    LLARS_VisualHoverHwnd := 0
    DllCall("user32\InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 0)
}

; Native owner-drawn buttons retain Windows mouse and click routing.
; Hover tracking changes paint state only; it never intercepts user input.

; WM_DRAWITEM is scoped to only the button HWNDs registered above.
LLARS_VisualDrawButton(wParam, lParam, msg, parentHwnd)
{
    global LLARS_Lab
    global LLARS_VisualButtons, LLARS_VisualButtonCaptions, LLARS_VisualHoverHwnd
    if (!IsObject(LLARS_VisualButtons) || !lParam)
        return
    if (NumGet(lParam + 0, 0, "UInt") != 4) ; ODT_BUTTON
        return
    ; Actual Win32 DRAWITEMSTRUCT (winuser.h), NOT a custom/abbreviated struct:
    ;   UINT CtlType (+0), CtlID (+4), itemID (+8), itemAction (+12),
    ;   itemState (+16), [pointer alignment on x64], HWND hwndItem,
    ;   HDC hDC, RECT rcItem, ULONG_PTR itemData.
    ; Offsets      hwndItem  hDC  itemState  rcItem
    ;   32-bit         20     24      16       28
    ;   64-bit         24     32      16       40
    ; itemID is an integer; use hwndItem to look up the registered button.
    hwndOffset := (A_PtrSize = 8 ? 24 : 20)
    hdcOffset := (A_PtrSize = 8 ? 32 : 24)
    stateOffset := 16
    rectOffset := (A_PtrSize = 8 ? 40 : 28)
    control := NumGet(lParam + 0, hwndOffset, "Ptr")
    if (!LLARS_VisualButtons.HasKey(control) || !DllCall("user32\IsWindow", "Ptr", control))
        return
    VarSetCapacity(buttonClass, 64, 0)
    DllCall("user32\GetClassNameW", "Ptr", control, "Ptr", &buttonClass, "Int", 32)
    if (StrGet(&buttonClass, "UTF-16") != "Button")
        return

    state := NumGet(lParam + 0, stateOffset, "UInt")
    hdc := NumGet(lParam + 0, hdcOffset, "Ptr")
    if (!hdc)
        return
    rect := lParam + rectOffset
    left := NumGet(rect + 0, 0, "Int")
    top := NumGet(rect + 0, 4, "Int")
    right := NumGet(rect + 0, 8, "Int")
    bottom := NumGet(rect + 0, 12, "Int")
    ; AHK controls can update their text (e.g. Add/Remove Favorite). Refresh
    ; a valid caption, but preserve the last known caption during a transient
    ; empty Win32 read so the button never paints as an unlabelled rectangle.
    caption := LLARS_VisualControlCaption(control)
    if (caption != "")
    {
        LLARS_VisualButtonCaptions[control] := caption
        LLARS_VisualButtons[control] := LLARS_VisualButtonRole(caption)
    }
    else if (IsObject(LLARS_VisualButtonCaptions) && LLARS_VisualButtonCaptions.HasKey(control))
        caption := LLARS_VisualButtonCaptions[control]
    role := LLARS_VisualButtons[control]
    if (IsObject(LLARS_Lab) && parentHwnd=LLARS_Lab.hwnd && caption="Apply to Scripts")
        role := "primary"
    global LLARS_VisualActiveButtons
    if (IsObject(LLARS_VisualActiveButtons) && LLARS_VisualActiveButtons.HasKey(control))
        role := "launcher-active"
    selected := (state & 0x1) != 0
    hovered := (LLARS_VisualHoverHwnd = control)
    disabled := ((state & 0x4) != 0 || !DllCall("user32\IsWindowEnabled", "Ptr", control))
    focused := (state & 0x10) != 0

    ; These RGB values are original LLARS theme tokens.
    ; GDI COLORREF is BGR, not HTML RGB. Use one intentional palette.
    if (role = "launcher-home" || role = "launcher-active")
    {
        fill := selected ? 0x92D894 : (hovered ? 0xB9F0BA : 0xA6E8AD)
        border := focused ? 0x27754A : 0x65AF78
        ink := 0x392015
    }
    else if (role = "launcher-primary")
    {
        ; Selector-only primary action uses the LLARS navy with a restrained
        ; green focus edge; do not recolor existing gameplay/setup buttons.
        fill := selected ? 0x29170F : (hovered ? 0x4A3223 : 0x392015)
        border := focused ? 0x8ADEAD : 0x392015
        ink := 0xFFFFFF
    }
    else if (role = "primary")
    {
        fill := selected ? 0xD84E1D : (hovered ? 0xEB6325 : 0xE87636) ; blue
        border := focused ? 0xA4471A : (hovered ? 0xC55A23 : 0xB65420)
        ink := 0xFFFFFF
    }
    else if (role = "danger")
    {
        fill := selected ? 0xE5E5FF : (hovered ? 0xF1F1FF : 0xFFFFFF) ; pale red
        border := (focused || hovered) ? 0x2626DC : 0x4444EF ; only bright red
        ink := 0x4444EF
    }
    else
    {
        fill := selected ? 0xF6EEE4 : (hovered ? 0xFFF7EF : 0xFFFFFF)
        border := focused ? 0xD69448 : (hovered ? 0xDDB494 : 0xE6D9CE)
        ink := 0x4A3224
    }
    if (disabled)
    {
        fill := 0xF1F1F1
        border := 0xDEDEDE
        ink := 0xA0A0A0
    }
    if (LLARS_ThemeEnabled())
        LLARS_ThemeButton(role,selected,hovered,disabled,focused,fill,border,ink)
    if (disabled && caption = "Start" && !LLARS_ThemeEnabled())
    {
        ; Erase the entire former button outline, including stale focus edges.
        ; Disabled Start is muted text on the card, not an interactive border.
        backgroundBrush := DllCall("gdi32\CreateSolidBrush", "UInt", 0xFFFFFF, "Ptr")
        DllCall("user32\FillRect", "Ptr", hdc, "Ptr", rect, "Ptr", backgroundBrush)
        DllCall("gdi32\DeleteObject", "Ptr", backgroundBrush)
    }
    else
    {
        ; A header button sits over artwork rather than a solid panel.
        header := LLARS_VisualBannerBacking(parentHwnd,control,hdc,left,top,right,bottom)
        if (header)
        {
            if (header<0)
            {
                ; A valid flat button is preferable to mismatched pale corners.
                backgroundBrush := DllCall("gdi32\CreateSolidBrush","UInt",fill,"Ptr")
                DllCall("user32\FillRect","Ptr",hdc,"Ptr",rect,"Ptr",backgroundBrush)
                DllCall("gdi32\DeleteObject","Ptr",backgroundBrush)
            }
            ; Keep a clear focus state, but avoid a bright ring around the
            ; idle button over the picture.
            if (!focused)
                border := LLARS_ThemeRef(LLARS_ThemeBlend(LLARS_ThemeFromRef(fill),LLARS_ThemeFromRef(ink),hovered ? 0.48 : 0.25))
        }
        else if (LLARS_ThemeEnabled() || (IsObject(LLARS_Lab) && (parentHwnd=LLARS_Lab.hwnd || parentHwnd=LLARS_Lab.wideHwnd)))
        {
            background := LLARS_ThemeEnabled() ? LLARS_ThemeRef(LLARS_Theme().panel) : (parentHwnd=LLARS_Lab.wideHwnd ? 0xFBF6F3 : 0xFFFFFF)
            if (LLARS_ThemeEnabled() && LLARS_VisualNativeLauncherWindow(parentHwnd))
            {
                VarSetCapacity(position,16,0)
                DllCall("user32\GetWindowRect","Ptr",control,"Ptr",&position)
                DllCall("user32\MapWindowPoints","Ptr",0,"Ptr",parentHwnd,"Ptr",&position,"UInt",2)
                if (NumGet(position,0,"Int")<181*A_ScreenDPI/96)
                    background := LLARS_ThemeRef(LLARS_Theme().surface)
            }
            backgroundBrush := DllCall("gdi32\CreateSolidBrush", "UInt", background, "Ptr")
            DllCall("user32\FillRect", "Ptr", hdc, "Ptr", rect, "Ptr", backgroundBrush)
            DllCall("gdi32\DeleteObject", "Ptr", backgroundBrush)
        }
        brush := DllCall("gdi32\CreateSolidBrush", "UInt", fill, "Ptr")
        penWidth := header ? (focused ? 2 : 1) : ((focused || hovered) ? 3 : 2)
        pen := DllCall("gdi32\CreatePen", "Int", 0, "Int", penWidth, "UInt", border, "Ptr")
        oldBrush := DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", brush, "Ptr")
        oldPen := DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", pen, "Ptr")
        if (header<0)
            DllCall("gdi32\Rectangle","Ptr",hdc,"Int",left,"Int",top,"Int",right,"Int",bottom)
        else
            DllCall("gdi32\RoundRect", "Ptr", hdc, "Int", left+1, "Int", top+1, "Int", right-1, "Int", bottom-1, "Int", 12, "Int", 12)
        DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", oldPen, "Ptr")
        DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", oldBrush, "Ptr")
        DllCall("gdi32\DeleteObject", "Ptr", pen)
        DllCall("gdi32\DeleteObject", "Ptr", brush)
    }

    if (caption != "")
    {
        DllCall("gdi32\SetBkMode", "Ptr", hdc, "Int", 1)
        DllCall("gdi32\SetTextColor", "Ptr", hdc, "UInt", ink)
        ; Preserve each native button's face and size, but render every caption bold.
        ; The temporary GDI font is released after drawing; no per-window font leak.
        controlFont := DllCall("user32\SendMessageW", "Ptr", control, "UInt", 0x31, "Ptr", 0, "Ptr", 0, "Ptr")
        if (!controlFont)
            controlFont := DllCall("gdi32\GetStockObject", "Int", 17, "Ptr") ; DEFAULT_GUI_FONT
        boldFont := 0
        if (controlFont)
        {
            VarSetCapacity(logFont, 92, 0) ; LOGFONTW, including its 32 WCHAR face.
            if (DllCall("gdi32\GetObjectW", "Ptr", controlFont, "Int", 92, "Ptr", &logFont, "Int") = 92)
            {
                NumPut(700, logFont, 16, "Int") ; FW_BOLD; keep face, size, charset.
                boldFont := DllCall("gdi32\CreateFontIndirectW", "Ptr", &logFont, "Ptr")
            }
        }
        drawFont := boldFont ? boldFont : controlFont
        oldFont := drawFont ? DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", drawFont, "Ptr") : 0
        VarSetCapacity(textRect, 16, 0)
        NumPut(left+5, textRect, 0, "Int")
        NumPut(top+(selected ? 1 : 0), textRect, 4, "Int")
        NumPut(right-5, textRect, 8, "Int")
        NumPut(bottom+(selected ? 1 : 0), textRect, 12, "Int")
        ; Center, vertically center, single line, ellipsize at narrow widths.
        textFlags := InStr(caption, "`n") ? 0x8011 : 0x8025
        ; Captions such as Check & Save must display their actual ampersand,
        ; not treat it as a Windows keyboard mnemonic (DT_NOPREFIX = 0x800).
        if InStr(caption, "&")
            textFlags |= 0x800
        DllCall("user32\DrawTextW", "Ptr", hdc, "WStr", caption, "Int", -1, "Ptr", &textRect, "UInt", textFlags)
        if (oldFont)
            DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", oldFont, "Ptr")
        if (boldFont)
            DllCall("gdi32\DeleteObject", "Ptr", boldFont)
    }
    return 1
}

; Runtime status remains in the activity sections; the header no longer duplicates it.
LLARS_VisualSetHeaderStatus(status)
{
    return
}

; Keep one selected state pair visible. All status controls remain addressable by scripts.
LLARS_VisualSetStatusText(controlName, value)
{
    GuiControlGet, existing, 1:, %controlName%
    if (existing != value)
        GuiControl, 1:, %controlName%, %value%
}

LLARS_VisualShowStatus(mode := "red")
{
    global LLARS_CONFIG_READY, LLARS_PAUSED
    global LLARS_VisualCurrentStatusMode, LLARS_VisualCurrentStatusHwnd
    Gui, 1:+LastFoundExist
    currentHwnd := WinExist()
    if (currentHwnd && LLARS_VisualCurrentStatusHwnd = currentHwnd && LLARS_VisualCurrentStatusMode = mode)
        return
    LLARS_VisualCurrentStatusHwnd := currentHwnd
    LLARS_VisualCurrentStatusMode := mode
    for _, group in ["ScriptGreen|State1", "ScriptBlue|State3", "ScriptRed|State2"]
    {
        current := (InStr(group, "Green") ? "green" : InStr(group, "Blue") ? "blue" : "red")
        action := current = mode ? "Show" : "Hide"
        Loop, Parse, group, |
        {
            target := A_LoopField
            controlHwnd := 0
            try
            {
                GuiControlGet, controlHwnd, 1:Hwnd, %target%
                if (controlHwnd)
                    GuiControl, 1:%action%, %target%
            }
            catch error
            {
                if (error.Message != 1)
                    throw error
            }
        }
    }
}

LLARS_VisualIconPath(root := "")
{
    global LLARS_ROOT
    if (root != "" && FileExist(root . "\Assets\Logo\LLARS\LLARS Logo.ico"))
        return root . "\Assets\Logo\LLARS\LLARS Logo.ico"
    if (LLARS_ROOT != "" && FileExist(LLARS_ROOT . "\Assets\Logo\LLARS\LLARS Logo.ico"))
        return LLARS_ROOT . "\Assets\Logo\LLARS\LLARS Logo.ico"
    candidate := A_ScriptDir
    Loop, 9
    {
        path := candidate . "\Assets\Logo\LLARS\LLARS Logo.ico"
        if FileExist(path)
            return path
        SplitPath, candidate, , parent
        if (parent = "" || parent = candidate)
            break
        candidate := parent
    }
    return ""
}

LLARS_VisualEnsureIcon(root := "")
{
    global LLARS_VisualCurrentIconPath, LLARS_VisualIconTimerStarted, LLARS_VisualIconTimerCallback
    global LLARS_VisualExitRegistered, LLARS_VisualShuttingDown
    if (LLARS_VisualShuttingDown)
        return false
    if (!LLARS_VisualExitRegistered)
    {
        OnExit("LLARS_VisualOnExit")
        LLARS_VisualExitRegistered := true
    }
    path := LLARS_VisualIconPath(root)
    if (path = "")
        return false
    if (LLARS_VisualCurrentIconPath != path || A_IconFile != path)
    {
        Menu, Tray, Icon, %path%,, 1
        LLARS_VisualCurrentIconPath := path
    }
    ; Cache the exact same icon for ordinary GUIs and native Windows dialogs.
    ; Message boxes can open before the first LLARS GUI is shown.
    LLARS_VisualLoadIconHandles(path)
    LLARS_VisualEnsureDialogIconHook()
    if (!LLARS_VisualIconTimerStarted)
    {
        LLARS_VisualIconTimerCallback := Func("LLARS_VisualSyncProcessIcons")
        SetTimer, % LLARS_VisualIconTimerCallback, 500
        LLARS_VisualIconTimerStarted := true
    }
    return true
}

LLARS_VisualLoadIconHandles(path)
{
    global LLARS_VisualIconSmall, LLARS_VisualIconLarge, LLARS_VisualIconHandlePath
    if (LLARS_VisualIconHandlePath = path && LLARS_VisualIconSmall && LLARS_VisualIconLarge)
        return
    LLARS_VisualIconSmall := DllCall("user32\LoadImageW", "Ptr", 0, "WStr", path
        , "UInt", 1, "Int", 16, "Int", 16, "UInt", 0x10, "Ptr")
    LLARS_VisualIconLarge := DllCall("user32\LoadImageW", "Ptr", 0, "WStr", path
        , "UInt", 1, "Int", 32, "Int", 32, "UInt", 0x10, "Ptr")
    LLARS_VisualIconHandlePath := path
}

LLARS_VisualApplyIconHandles(hwnd)
{
    global LLARS_VisualIconSmall, LLARS_VisualIconLarge
    if (LLARS_VisualIconSmall)
    {
        currentSmall := DllCall("user32\SendMessageW", "Ptr", hwnd, "UInt", 0x7F, "Ptr", 0, "Ptr", 0, "Ptr")
        if (currentSmall != LLARS_VisualIconSmall)
            DllCall("user32\SendMessageW", "Ptr", hwnd, "UInt", 0x80, "Ptr", 0, "Ptr", LLARS_VisualIconSmall)
    }
    if (LLARS_VisualIconLarge)
    {
        currentLarge := DllCall("user32\SendMessageW", "Ptr", hwnd, "UInt", 0x7F, "Ptr", 1, "Ptr", 0, "Ptr")
        if (currentLarge != LLARS_VisualIconLarge)
            DllCall("user32\SendMessageW", "Ptr", hwnd, "UInt", 0x80, "Ptr", 1, "Ptr", LLARS_VisualIconLarge)
    }
}

LLARS_VisualEnsureDialogIconHook()
{
    global LLARS_VisualIconCbtCallback, LLARS_VisualIconCbtHook, LLARS_VisualIconCbtAttempted
    if (LLARS_VisualIconCbtAttempted)
        return
    LLARS_VisualIconCbtAttempted := true
    ; A thread-local CBT activation hook reaches native #32770 message boxes
    ; before they appear. The periodic process-window pass remains a fallback.
    LLARS_VisualIconCbtCallback := RegisterCallback("LLARS_VisualIconCbt", "Fast", 3)
    if (LLARS_VisualIconCbtCallback)
    {
        threadId := DllCall("kernel32\GetCurrentThreadId", "UInt")
        LLARS_VisualIconCbtHook := DllCall("user32\SetWindowsHookExW", "Int", 5
            , "Ptr", LLARS_VisualIconCbtCallback, "Ptr", 0, "UInt", threadId, "Ptr")
    }
}

LLARS_VisualIconCbt(code, hwnd, eventInfo)
{
    global LLARS_VisualIconCbtHook, LLARS_VisualShuttingDown
    if (!LLARS_VisualShuttingDown && code = 5 && hwnd)
    {
        VarSetCapacity(className, 96, 0)
        if DllCall("user32\GetClassNameW", "Ptr", hwnd, "Ptr", &className, "Int", 48)
        {
            className := StrGet(&className, "UTF-16")
            if (className = "#32770" || className = "AutoHotkeyGUI")
                LLARS_VisualApplyIconHandles(hwnd)
            if (className = "#32770")
                LLARS_ThemeMessageBox(hwnd)
        }
    }
    return DllCall("user32\CallNextHookEx", "Ptr", LLARS_VisualIconCbtHook
        , "Int", code, "Ptr", hwnd, "Ptr", eventInfo, "Ptr")
}

LLARS_VisualMainIcon(hwnd, root := "")
{
    if (!hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd))
        return false
    if !LLARS_VisualEnsureIcon(root)
        return false
    LLARS_VisualApplyIconHandles(hwnd)
    return true
}

LLARS_VisualSyncProcessIcons()
{
    global LLARS_VisualIconEnumCallback
    if (!LLARS_VisualIconEnumCallback)
        LLARS_VisualIconEnumCallback := RegisterCallback("LLARS_VisualIconEnumWindow", "", 2)
    if (LLARS_VisualIconEnumCallback)
        DllCall("user32\EnumWindows", "Ptr", LLARS_VisualIconEnumCallback, "Ptr", 0)
}

LLARS_VisualIconEnumWindow(hwnd, unused)
{
    ownerPid := 0
    threadId := DllCall("user32\GetWindowThreadProcessId", "Ptr", hwnd, "UInt*", ownerPid, "UInt")
    if (ownerPid != DllCall("kernel32\GetCurrentProcessId", "UInt") || threadId != DllCall("kernel32\GetCurrentThreadId", "UInt"))
        return true
    VarSetCapacity(className, 128, 0)
    if (!DllCall("user32\GetClassNameW", "Ptr", hwnd, "Ptr", &className, "Int", 64, "Int"))
        return true
    className := StrGet(&className, "UTF-16")
    if (className = "AutoHotkeyGUI" || className = "#32770")
        LLARS_VisualMainIcon(hwnd)
    return true
}

; Shared Header Appearance modal is available from Selector and a running
; script's Setup window. It previews only; active artwork stays unchanged.
LLARS_HeaderPrefsShow(ownerGui := "1")
{
    global LLARSHeaderPrefsIndex, LLARSHeaderPrefsMode, LLARSHeaderPrefsPicture
    global LLARSHeaderPrefsName, LLARSHeaderPrefsHwnd, LLARS_VisualHeaderCatalogIssues
    items := LLARS_VisualHeaderCatalog()
    if (!items.Length())
    {
        MsgBox, 262192, Header Appearance, No valid header images are available. Restore the bundled Assets\UI headers.
        return
    }
    mode := LLARS_ConfigReadFile(LLARS_VisualConfigPath(), "GUI Header", "mode", "sequential")
    StringLower, mode, mode
    if (mode != "random" && mode != "fixed")
        mode := "sequential"
    selected := LLARS_VisualHeaderVariantName()
    if (mode = "fixed")
    {
        savedFixed := LLARS_ConfigReadFile(LLARS_VisualConfigPath(), "GUI Header", "fixed_theme", "")
        if LLARS_VisualHeaderIndex(items, savedFixed)
            selected := savedFixed
    }
    LLARSHeaderPrefsIndex := LLARS_VisualHeaderIndex(items, selected)
    if (!LLARSHeaderPrefsIndex)
        LLARSHeaderPrefsIndex := 1

    Gui, HeaderPrefs:Destroy
    Gui, HeaderPrefs:New, % "+Owner" . ownerGui . " +OwnDialogs +AlwaysOnTop +ToolWindow +HwndLLARSHeaderPrefsHwnd", Header Appearance
    Gui, HeaderPrefs:Margin, 0, 0
    LLARS_VisualPrepare("HeaderPrefs")
    LLARS_VisualModalHeader("HeaderPrefs", 440, "HEADER APPEARANCE")
    LLARS_VisualCard("HeaderPrefs", 10, 82, 420, 220)
    Gui, HeaderPrefs:Font, % LLARS_ThemeFont("s10 Bold c173A61"), Segoe UI
    Gui, HeaderPrefs:Add, Text, x22 y94 w390 h21 BackgroundTrans, Header rotation
    Gui, HeaderPrefs:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, HeaderPrefs:Add, DropDownList, x22 y117 w390 h120 vLLARSHeaderPrefsMode, Sequential|Random|Fixed
    modeTitle := (mode = "random") ? "Random" : (mode = "fixed") ? "Fixed" : "Sequential"
    GuiControl, HeaderPrefs:ChooseString, LLARSHeaderPrefsMode, %modeTitle%
    Gui, HeaderPrefs:Font, % LLARS_ThemeFont("s9 Norm c526783"), Segoe UI
    Gui, HeaderPrefs:Add, Text, x22 y151 w390 h36 BackgroundTrans, Previous/Next selects Fixed. Changes take effect on the next launch.
    Gui, HeaderPrefs:Add, Picture, x22 y190 w396 h53 vLLARSHeaderPrefsPicture
    Gui, HeaderPrefs:Font, % LLARS_ThemeFont("s11 Bold cFFFFFF"), Segoe UI
    Gui, HeaderPrefs:Add, Text, x32 y195 w376 h24 Center BackgroundTrans, LLARS
    Gui, HeaderPrefs:Font, % LLARS_ThemeFont("s9 Bold c173A61"), Segoe UI
    Gui, HeaderPrefs:Add, Text, x22 y253 w396 h20 Center BackgroundTrans vLLARSHeaderPrefsName
    Gui, HeaderPrefs:Add, Button, x99 y311 w114 h35 gHeaderPrefsPrevious, Previous
    Gui, HeaderPrefs:Add, Button, x227 y311 w114 h35 gHeaderPrefsNext, Next
    Gui, HeaderPrefs:Add, Button, x23 y361 w190 h36 gHeaderPrefsSave, Save preference
    Gui, HeaderPrefs:Add, Button, x227 y361 w190 h36 gHeaderPrefsCancel, Cancel
    Gui, HeaderPrefs:Show, w440 h412 Center, Header Appearance
    LLARS_VisualFinish("HeaderPrefs")
    LLARS_HeaderPrefsRedraw()
    if (LLARS_VisualHeaderCatalogIssues != "")
        MsgBox, 262192, Header Appearance, % "Some images were skipped:`n" . SubStr(LLARS_VisualHeaderCatalogIssues, 1, 600)
}

LLARS_HeaderPrefsPreviewChosen()
{
    ; Browsing an image is a request to select that image. The mode control
    ; visibly switches to Fixed; users may still choose Sequential or Random.
    GuiControl, HeaderPrefs:ChooseString, LLARSHeaderPrefsMode, Fixed
    LLARS_HeaderPrefsRedraw()
}

LLARS_HeaderPrefsRedraw()
{
    global LLARSHeaderPrefsIndex
    items := LLARS_VisualHeaderCatalog()
    if (!items.Length())
        return
    if (LLARSHeaderPrefsIndex < 1 || LLARSHeaderPrefsIndex > items.Length())
        LLARSHeaderPrefsIndex := 1
    item := items[LLARSHeaderPrefsIndex]
    imagePath := item.Path
    previewScale := A_ScreenDPI / 96.0
    previewW := Round(396 * previewScale)
    previewH := Round(53 * previewScale)
    GuiControl, HeaderPrefs:, LLARSHeaderPrefsPicture, % "*w" . previewW . " *h" . previewH . " " . imagePath
    titleText := item.Name . "  (" . LLARSHeaderPrefsIndex . " of " . items.Length() . ")"
    GuiControl, HeaderPrefs:, LLARSHeaderPrefsName, %titleText%
}

