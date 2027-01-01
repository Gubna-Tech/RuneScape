LLARS_DeveloperDetectionAvailable()
{
    return IsFunc("EternalTree_IsNormalTreeColor") || IsFunc("Divination_IsResourceTrackingColor")
}

LLARS_DeveloperDetectionSupports(matcher)
{
    return !IsObject(matcher) && RegExMatch(matcher, "i)^(EternalTree_|Divination_)")
}

LLARS_DeveloperDetectionClusterMiss(capture, matcher)
{
    if (!LLARS_DeveloperDetectionSupports(matcher) || matcher = "Divination_IsDepositColor" || matcher = "Divination_IsWispSearchColor")
        return
    try
        LLARS_DeveloperDetectionPublish(capture, {Kind:"Acquisition", Name:matcher, State:"No accepted cluster", Points:[]})
    catch e
        return
}

LLARS_DeveloperDetectionCluster(capture, matcher, x, y, score, density, left, top, right, bottom, regions)
{
    if (!LLARS_DeveloperDetectionSupports(matcher) || matcher = "Divination_IsDepositColor" || matcher = "Divination_IsWispSearchColor")
        return
    try
    {
        points := []
        for _, candidates in regions
        {
            if (candidates.Length() && points.Length() < 64)
                points.Push({X:candidates[1].X, Y:candidates[1].Y, State:"sample"})
            if (points.Length() >= 64)
                break
        }
        LLARS_DeveloperDetectionPublish(capture, {Kind:"Acquisition", Name:matcher, State:density>0 ? "Cluster selected" : "Cluster rejected"
            , X:x, Y:y, Points:points, Bounds:[left,top,right,bottom], Detail:"Cluster samples " . score . " | Local density " . density})
    }
    catch e
        return
}

LLARS_DeveloperDetectionSelected(capture, name, x, y, score, density, bounds := "")
{
    try
        LLARS_DeveloperDetectionPublish(capture, {Kind:"Acquisition", Name:name, State:"Selected after validation", X:x, Y:y
            , Points:[], Bounds:bounds, Detail:"Reported samples " . score . " | Local density " . density})
    catch e
        return
}

LLARS_DeveloperDetectionSignature(capture, matcher, signature, mask, matched, ratio, state)
{
    if !LLARS_DeveloperDetectionSupports(matcher)
        return
    try
    {
        ox := state="built" ? 0 : signature.LastOffsetX
        oy := state="built" ? 0 : signature.LastOffsetY
        x := signature.AnchorX + ox, y := signature.AnchorY + oy
        points := []
        for index, point in signature.Points
        {
            status := state="built" || index>31 ? "sample" : ((mask & (1 << (index-1))) ? "match" : "miss")
            points.Push({X:x+point.DX, Y:y+point.DY, State:status})
        }
        detail := state="built" ? signature.PointCount . " signature points established"
            : matched . "/" . signature.PointCount . " matched (" . Round(ratio*100,1) . "%) | Coverage " . Round(signature.LastCoverage*100,1) . "%"
        name := InStr(matcher,"EternalTree_") ? "Canopy signature" : "Resource signature"
        LLARS_DeveloperDetectionPublish(capture, {Kind:"Signature", Name:name, State:state, X:x, Y:y, Points:points, Detail:detail, AnchorState:state="not matched" ? "miss" : ""})
    }
    catch e
        return
}

LLARS_DeveloperDetectionPublish(capture, data)
{
    global LLARS_RunStartTick, LLARS_DevDetectionRecords, LLARS_DevDetectionLatest, LLARS_DevDetectionRevision
    if (!IsObject(capture) || !capture.Hwnd)
        return
    if !IsObject(LLARS_DevDetectionRecords)
        LLARS_DevDetectionRecords := {}
    data.W := capture.Width, data.H := capture.Height, data.Hwnd := capture.Hwnd
    data.Tick := LLARS_NowMS(), data.Run := LLARS_RunStartTick
    data.Revision := ++LLARS_DevDetectionRevision
    acquisitionMiss := data.Kind="Acquisition" && !data.HasKey("X")
    if acquisitionMiss
    {
        last := LLARS_DevDetectionRecords["Acquisition"]
        if (IsObject(last) && last.HasKey("X") && last.Run=data.Run && last.Hwnd=data.Hwnd
            && last.W=data.W && last.H=data.H)
            data.X := last.X, data.Y := last.Y, data.AnchorState := "miss"
    }
    ; An anchor-only update carries no new samples. Retain the observed cluster
    ; only while the anchor, client and run still match.
    if (data.Kind="Acquisition" && (data.Tracking || acquisitionMiss) && data.HasKey("X"))
    {
        prior := LLARS_DevDetectionRecords["Acquisition"]
        if (IsObject(prior) && prior.HasKey("X") && prior.Run=data.Run && prior.Hwnd=data.Hwnd
            && prior.W=data.W && prior.H=data.H && prior.X=data.X && prior.Y=data.Y)
        {
            data.Points := prior.Points
            if IsObject(prior.Bounds)
                data.Bounds := prior.Bounds
        }
    }
    if (data.Kind="Acquisition" && data.HasKey("X") && !data.Tracking && !acquisitionMiss)
        LLARS_DevDetectionRecords.Delete("Signature")
    LLARS_DevDetectionRecords[data.Kind] := data
    signature := LLARS_DevDetectionRecords["Signature"]
    if ((!data.Tracking && !acquisitionMiss) || !IsObject(signature) || signature.Run!=data.Run || signature.Hwnd!=data.Hwnd
        || signature.W!=data.W || signature.H!=data.H)
        LLARS_DevDetectionLatest := data
    else
        LLARS_DevDetectionLatest := signature
    LLARS_DeveloperDetectionRefresh()
}

LLARS_DeveloperDetectionClear()
{
    global LLARS_DevDetectionRecords, LLARS_DevDetectionLatest
    LLARS_DevDetectionRecords := {}, LLARS_DevDetectionLatest := ""
    try
        LLARS_DeveloperDetectionRefresh()
    catch e
        return
}

LLARS_DeveloperDetectionTrack(capture, matcher, x, y, tracked, score)
{
    global LLARS_DevDetectionRecords, LLARS_RunStartTick
    if !LLARS_DeveloperDetectionSupports(matcher)
        return
    try
    {
        data := {Kind:"Acquisition", Name:matcher, State:tracked ? "Tracking" : "Not matched", Tracking:true, Points:[]}
        if tracked
            data.X := x, data.Y := y, data.Detail := "Connected samples " . score
        else if IsObject(LLARS_DevDetectionRecords)
        {
            last := LLARS_DevDetectionRecords["Acquisition"]
            if (IsObject(last) && last.HasKey("X") && last.Run=LLARS_RunStartTick && last.Hwnd=capture.Hwnd
                && last.W=capture.Width && last.H=capture.Height)
                data.X := last.X, data.Y := last.Y, data.AnchorState := "miss"
        }
        LLARS_DeveloperDetectionPublish(capture,data)
    }
    catch e
        return
}

LLARS_DeveloperDetectionDefaults()
{
    return {PointSize:5, AnchorSize:15, RegionWidth:2, Outline:1, ShowRegion:1, ShowAnchor:1, ShowPoints:1
        , Anchor:"FFE077", Sample:"68DCF5", Match:"66F4A2", Miss:"FF7272", Region:"69BFFF", Edge:"101820"}
}

LLARS_DeveloperDetectionNormalize(style)
{
    defaults := LLARS_DeveloperDetectionDefaults()
    for key, fallback in defaults
    {
        value := style[key]
        if key in PointSize,AnchorSize,RegionWidth
        {
            maximum := key="RegionWidth" ? 5 : key="AnchorSize" ? 31 : 17
            minimum := key="RegionWidth" ? 1 : 3
            style[key] := RegExMatch(value,"^\d+$") ? Max(minimum,Min(maximum,value+0)) : fallback
        }
        else if key in Outline,ShowRegion,ShowAnchor,ShowPoints
            style[key] := value="0" ? 0 : value="1" ? 1 : fallback
        else
        {
            value := LLARS_DeveloperTrailNormalizeColor(value,fallback)
            ; The layered window's reserved transparent color cannot be a visible marker.
            style[key] := value="010203" ? fallback : value
        }
    }
    return style
}

LLARS_DeveloperDetectionControls()
{
    global LLARS_DevDetectionEnabled, LLARS_DevDetectionChoice, LLARS_DevDetectionStyle
    if IsObject(LLARS_DevDetectionStyle) || !LLARS_DeveloperDetectionAvailable()
        return
    path := LLARS_PreferencesFile(), style := LLARS_DeveloperDetectionDefaults()
    for key, fallback in style
        style[key] := LLARS_ConfigReadFile(path,"Detection Overlay",key,fallback)
    LLARS_DevDetectionStyle := LLARS_DeveloperDetectionNormalize(style)
    LLARS_DevDetectionEnabled := LLARS_ConfigReadFile(path,"Detection Overlay","Enabled",1)!=0
    choice := LLARS_ConfigReadFile(path,"Detection Overlay","View","Latest")
    LLARS_DevDetectionChoice := (choice="Acquisition" || choice="Signature") ? choice : "Latest"
}

LLARS_DeveloperDetectionSave(style, enabled, choice)
{
    changes := []
    for key,value in style
        changes.Push({Section:"Detection Overlay",Key:key,Value:value})
    changes.Push({Section:"Detection Overlay",Key:"Enabled",Value:enabled ? 1 : 0})
    changes.Push({Section:"Detection Overlay",Key:"View",Value:choice})
    return LLARS_PreferencesCommit(changes)
}

LLARS_DeveloperDetectionToolsOpen()
{
    global DeveloperGuiHwnd, LLARS_DevToolsHwnd, LLARS_DevDetectionEnabled, LLARS_DevDetectionChoice
    global LLARS_DevDetectionCheck, LLARS_DevDetectionView
    if (!DeveloperGuiHwnd || !DllCall("IsWindow","Ptr",DeveloperGuiHwnd))
        return
    if !LLARS_DeveloperDetectionAvailable()
    {
        LLARS_DeveloperTrailSettingsOpen()
        return
    }
    if (LLARS_DevToolsHwnd && DllCall("IsWindow","Ptr",LLARS_DevToolsHwnd))
    {
        Gui, DevTools:Show
        return
    }
    LLARS_DeveloperDetectionControls()
    Gui, DevTools:New, % "+Owner" . DeveloperGuiHwnd . " +AlwaysOnTop +OwnDialogs +HwndLLARS_DevToolsHwnd", LLARS - Debug Tools
    LLARS_VisualPrepare("DevTools")
    LLARS_VisualModalHeader("DevTools",420,"Debug Tools")
    Gui, DevTools:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, DevTools:Add, Button, x16 y84 w388 h38 gDeveloperDebugMousePaths, Mouse Path Settings
    Gui, DevTools:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, DevTools:Add, Text, x16 y133 w388 h42 BackgroundTrans, Mouse path recording, history and colors stay in their existing settings.
    Gui, DevTools:Add, Text, x16 y181 w388 h22 BackgroundTrans, Detection overlay
    checked := LLARS_DevDetectionEnabled ? "Checked" : ""
    Gui, DevTools:Add, Checkbox, x16 y208 w388 h24 %checked% BackgroundTrans vLLARS_DevDetectionCheck gDeveloperDebugOverlayChanged, Show detection markers on the game client
    Gui, DevTools:Add, DropDownList, x16 y242 w388 vLLARS_DevDetectionView gDeveloperDebugOverlayChanged, Latest|Acquisition|Signature
    GuiControl, DevTools:ChooseString, LLARS_DevDetectionView, %LLARS_DevDetectionChoice%
    Gui, DevTools:Add, Button, x16 y282 w388 h36 gDeveloperDetectionSettings, Detection Overlay Settings
    Gui, DevTools:Add, Text, x16 y333 w388 h55 BackgroundTrans, Latest follows new detections. Acquisition shows the selected region; Signature shows the current tracked pattern. Customize colors and sizes above.
    Gui, DevTools:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, DevTools:Add, Button, x130 y397 w160 h36 gDeveloperDebugToolsClose, Close
    Gui, DevTools:Show, w420 h449 Center
    LLARS_VisualFinish("DevTools")
}

LLARS_DeveloperDetectionToolsClose()
{
    global LLARS_DevToolsHwnd
    LLARS_DeveloperDetectionSettingsClose()
    if LLARS_DevToolsHwnd
        Gui, DevTools:Destroy
    LLARS_DevToolsHwnd := 0
}

LLARS_DeveloperDetectionToolsChanged()
{
    global LLARS_DevDetectionEnabled, LLARS_DevDetectionChoice, LLARS_DevDetectionCheck, LLARS_DevDetectionView, LLARS_DevDetectionStyle
    Gui, DevTools:Submit, NoHide
    if !LLARS_DeveloperDetectionSave(LLARS_DevDetectionStyle,LLARS_DevDetectionCheck,LLARS_DevDetectionView)
    {
        GuiControl, DevTools:, LLARS_DevDetectionCheck, % LLARS_DevDetectionEnabled ? 1 : 0
        GuiControl, DevTools:ChooseString, LLARS_DevDetectionView, %LLARS_DevDetectionChoice%
        MsgBox, 48, Detection overlay, Could not save the overlay preference. Please try again.
        return
    }
    LLARS_DevDetectionEnabled := !!LLARS_DevDetectionCheck
    LLARS_DevDetectionChoice := LLARS_DevDetectionView
    LLARS_DeveloperDetectionRefresh(true)
}

LLARS_DeveloperDetectionSettingsOpen()
{
    global LLARS_DevDetectionSettingsHwnd, LLARS_DevToolsHwnd, LLARS_DevDetectionStyle, LLARS_DevDetectionFields, LLARS_DevDetectionSwatches
    if (LLARS_DevDetectionSettingsHwnd && DllCall("IsWindow","Ptr",LLARS_DevDetectionSettingsHwnd))
    {
        Gui, DetectCfg:Show
        return
    }
    LLARS_DeveloperDetectionControls()
    LLARS_DevDetectionFields := {}, LLARS_DevDetectionSwatches := {}
    Gui, DetectCfg:New, % "+Owner" . LLARS_DevToolsHwnd . " +AlwaysOnTop +OwnDialogs +HwndLLARS_DevDetectionSettingsHwnd", LLARS - Detection Overlay Settings
    LLARS_VisualPrepare("DetectCfg")
    LLARS_VisualModalHeader("DetectCfg",420,"Detection Overlay Settings")
    Gui, DetectCfg:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, DetectCfg:Add, Text, x16 y83 w388 h42 BackgroundTrans, Adjust physical-pixel marker sizes and colors. Apply saves the settings for future runs.
    y := 132
    for _,row in [["PointSize","Sample / signature size",3,17],["AnchorSize","Anchor cross size",3,31],["RegionWidth","Region line width",1,5]]
    {
        key := row[1], value := LLARS_DevDetectionStyle[key]
        Gui, DetectCfg:Add, Text, x16 y%y% w220 h24 BackgroundTrans, % row[2]
        Gui, DetectCfg:Add, Edit, x246 y%y% w100 h24 Number hwndfield, %value%
        Gui, DetectCfg:Add, UpDown, % "Range" . row[3] . "-" . row[4], %value%
        LLARS_DevDetectionFields[key] := field
        Gui, DetectCfg:Add, Text, x354 y%y% w50 h24 BackgroundTrans, px
        y += 34
    }
    for _,row in [["Anchor","Anchor"],["Sample","Sample"],["Match","Matched"],["Miss","Missing"],["Region","Region"],["Edge","Outline"]]
    {
        key := row[1], rgb := LLARS_DevDetectionStyle[key], value := "#" . rgb
        Gui, DetectCfg:Add, Text, x16 y%y% w92 h24 BackgroundTrans, % row[2]
        Gui, DetectCfg:Add, Progress, % "x116 y" . (y+2) . " w24 h20 +Border -Theme c" . rgb . " Background" . rgb . " hwndswatch Range0-100", 100
        LLARS_DevDetectionSwatches[key] := swatch
        Gui, DetectCfg:Add, Edit, x150 y%y% w106 h24 Limit7 hwndfield gDeveloperDetectionColorEdited, %value%
        LLARS_DevDetectionFields[key] := field
        Gui, DetectCfg:Add, Button, x266 y%y% w138 h26 gDeveloperDetectionPick, % "Choose " . key
        y += 32
    }
    for _,row in [["Outline","Draw an outline around points and anchor"],["ShowRegion","Show region boundary"],["ShowAnchor","Show selected anchor"],["ShowPoints","Show sample / signature points"]]
    {
        key := row[1], checked := LLARS_DevDetectionStyle[key] ? "Checked" : ""
        Gui, DetectCfg:Add, Checkbox, x16 y%y% w388 h24 %checked% BackgroundTrans hwndfield, % row[2]
        LLARS_DevDetectionFields[key] := field
        y += 27
    }
    Gui, DetectCfg:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, DetectCfg:Add, Button, x16 y550 w122 h35 gDeveloperDetectionReset, Defaults
    Gui, DetectCfg:Add, Button, x149 y550 w122 h35 gDeveloperDetectionApply, Apply
    Gui, DetectCfg:Add, Button, x282 y550 w122 h35 gDeveloperDetectionSettingsClose, Close
    Gui, DetectCfg:Show, w420 h601 Center
    LLARS_VisualFinish("DetectCfg")
    LLARS_DeveloperDetectionSettingsPreview()
}

LLARS_DeveloperDetectionSettingsClose()
{
    global LLARS_DevDetectionSettingsHwnd, LLARS_DevDetectionFields, LLARS_DevDetectionSwatches
    if LLARS_DevDetectionSettingsHwnd
        Gui, DetectCfg:Destroy
    LLARS_DevDetectionSettingsHwnd := 0, LLARS_DevDetectionFields := {}, LLARS_DevDetectionSwatches := {}
}

LLARS_DeveloperDetectionSettingsReset()
{
    global LLARS_DevDetectionFields
    for key,value in LLARS_DeveloperDetectionDefaults()
    {
        field := LLARS_DevDetectionFields[key]
        GuiControl, DetectCfg:, %field%, % StrLen(value)=6 ? "#" . value : value
    }
    LLARS_DeveloperDetectionSettingsPreview()
}

LLARS_DeveloperDetectionSettingsPreview()
{
    global LLARS_DevDetectionFields, LLARS_DevDetectionSwatches
    if !IsObject(LLARS_DevDetectionSwatches)
        return
    for key,swatch in LLARS_DevDetectionSwatches
    {
        field := LLARS_DevDetectionFields[key]
        if !field
            continue
        GuiControlGet, typed, DetectCfg:, %field%
        if !RegExMatch(typed,"i)^#?[0-9a-f]{6}$")
            continue
        rgb := LLARS_DeveloperTrailNormalizeColor(typed)
        ref := LLARS_DeveloperTrailColorRef(rgb)
        DllCall("user32\SendMessageW","Ptr",swatch,"UInt",0x409,"Ptr",0,"Ptr",ref)
        DllCall("user32\SendMessageW","Ptr",swatch,"UInt",0x2001,"Ptr",0,"Ptr",ref)
        GuiControl, DetectCfg:, %swatch%, 100
    }
}

LLARS_DeveloperDetectionSettingsApply()
{
    global LLARS_DevDetectionFields, LLARS_DevDetectionStyle, LLARS_DevDetectionEnabled, LLARS_DevDetectionChoice
    style := {}
    for key,field in LLARS_DevDetectionFields
    {
        GuiControlGet, value, DetectCfg:, %field%
        if key in Anchor,Sample,Match,Miss,Region,Edge
        {
            if !RegExMatch(value,"i)^#?[0-9a-f]{6}$") || RegExReplace(value,"^#")="010203"
            {
                MsgBox, 48, Detection overlay, Enter a valid six-digit color. #010203 is reserved for transparency.
                return
            }
        }
        style[key] := value
    }
    style := LLARS_DeveloperDetectionNormalize(style)
    if !LLARS_DeveloperDetectionSave(style,LLARS_DevDetectionEnabled,LLARS_DevDetectionChoice)
    {
        MsgBox, 48, Detection overlay, Could not save the overlay settings. Please try again.
        return
    }
    LLARS_DevDetectionStyle := style
    LLARS_DeveloperDetectionSettingsClose()
    LLARS_DeveloperDetectionRefresh(true)
}

LLARS_DeveloperDetectionSettingsPick()
{
    global LLARS_DevDetectionSettingsHwnd, LLARS_DevDetectionFields
    key := SubStr(A_GuiControl,8), field := LLARS_DevDetectionFields[key]
    if !field
        return
    GuiControlGet, current, DetectCfg:, %field%
    rgb := LLARS_DeveloperTrailNormalizeColor(current,LLARS_DeveloperDetectionDefaults()[key])
    VarSetCapacity(customColors,64,0)
    bytes := A_PtrSize=8 ? 72 : 36
    VarSetCapacity(choose,bytes,0)
    NumPut(bytes,choose,0,"UInt"), NumPut(LLARS_DevDetectionSettingsHwnd,choose,A_PtrSize=8 ? 8 : 4,"Ptr")
    offset := A_PtrSize=8 ? 24 : 12
    NumPut(LLARS_DeveloperTrailColorRef(rgb),choose,offset,"UInt")
    NumPut(&customColors,choose,A_PtrSize=8 ? 32 : 16,"Ptr"), NumPut(0x3,choose,A_PtrSize=8 ? 40 : 20,"UInt")
    if DllCall("comdlg32\ChooseColorW","Ptr",&choose,"Int")
    {
        ref := NumGet(choose,offset,"UInt")
        GuiControl, DetectCfg:, %field%, % Format("#{:02X}{:02X}{:02X}",ref&255,(ref>>8)&255,(ref>>16)&255)
        LLARS_DeveloperDetectionSettingsPreview()
    }
}

LLARS_DeveloperDetectionHide()
{
    global LLARS_DevDetectionOverlay
    if LLARS_DeveloperDetectionVisible()
        DllCall("user32\ShowWindow","Ptr",LLARS_DevDetectionOverlay,"Int",0)
}

LLARS_DeveloperDetectionDetach()
{
    global LLARS_DevDetectionOverlay, LLARS_DevDetectionFrame, LLARS_DevDetectionPainted
    global LLARS_DevDetectionPending
    LLARS_DevDetectionPending := false
    LLARS_DeveloperDetectionToolsClose()
    LLARS_DeveloperDetectionHide()
    if LLARS_DevDetectionOverlay
        Gui, LLARSDetect:Destroy
    LLARS_DevDetectionOverlay := 0
    LLARS_DevDetectionFrame := "", LLARS_DevDetectionPainted := ""
}

LLARS_DeveloperDetectionCurrent()
{
    global LLARS_DevDetectionRecords, LLARS_DevDetectionChoice, LLARS_DevDetectionLatest, LLARS_RunStartTick
    if !IsObject(LLARS_DevDetectionRecords)
        return ""
    data := LLARS_DevDetectionChoice = "Latest" ? LLARS_DevDetectionLatest : LLARS_DevDetectionRecords[LLARS_DevDetectionChoice]
    if !IsObject(data) || !LLARS_RunStartTick || data.Run != LLARS_RunStartTick
        return ""
    return data
}

LLARS_DeveloperDetectionFrameKey(data,sx,sy,w,h)
{
    global LLARS_DevDetectionStyle
    key := data.Run . ":" . data.Hwnd . ":" . sx . ":" . sy . ":" . w . ":" . h . ":" . data.X . ":" . data.Y . ":" . data.AnchorState
    if IsObject(data.Bounds)
        for _,v in data.Bounds
            key .= ":" . v
    key .= "|"
    for _,p in data.Points
        key .= p.X . ":" . p.Y . ":" . p.State . ";"
    for k,v in LLARS_DevDetectionStyle
        key .= "|" . k . ":" . v
    return key
}

LLARS_DeveloperDetectionFocus(target)
{
    global DeveloperGuiHwnd, LLARSMainGuiHwnd, LLARS_DevToolsHwnd, LLARS_DevDetectionSettingsHwnd
    active := DllCall("user32\GetForegroundWindow","Ptr")
    if (!active || !DllCall("user32\IsWindowVisible","Ptr",target))
        return false
    if (active=target)
        return true
    if (active!=DeveloperGuiHwnd && active!=LLARSMainGuiHwnd && active!=LLARS_DevToolsHwnd && active!=LLARS_DevDetectionSettingsHwnd)
        return false
    DllCall("user32\GetWindowThreadProcessId","Ptr",active,"UIntP",ownerPID)
    return ownerPID=DllCall("GetCurrentProcessId","UInt")
}

LLARS_DeveloperDetectionCanShow(data, ByRef sx, ByRef sy, ByRef w, ByRef h)
{
    global DeveloperGuiHwnd, LLARS_DevDetectionEnabled, LLARS_DevDetectionDepth, LLARS_RUNNING
    return LLARS_DevDetectionEnabled && !LLARS_DevDetectionDepth && LLARS_RUNNING
        && DeveloperGuiHwnd && DllCall("IsWindowVisible","Ptr",DeveloperGuiHwnd)
        && IsObject(data) && data.HasKey("X") && data.Hwnd
        && LLARS_DeveloperDetectionFocus(data.Hwnd)
        && !DllCall("IsIconic","Ptr",data.Hwnd)
        && LLARS_DeveloperTrailGeometry(data.Hwnd,sx,sy,w,h)
        && w=data.W && h=data.H
}

LLARS_DeveloperDetectionVisible()
{
    global LLARS_DevDetectionOverlay
    return LLARS_DevDetectionOverlay && DllCall("IsWindow","Ptr",LLARS_DevDetectionOverlay)
        && DllCall("IsWindowVisible","Ptr",LLARS_DevDetectionOverlay)
}

LLARS_DeveloperDetectionLayered(hwnd)
{
    return hwnd && DllCall("IsWindow","Ptr",hwnd)
        && !!(DllCall("user32\GetWindowLongW","Ptr",hwnd,"Int",-20,"UInt") & 0x80000)
}

LLARS_DeveloperDetectionSuspendForCapture(mode := "screen", x := "", y := "", ByRef snapshot := "")
{
    global LLARS_DevDetectionDepth, LLARS_DevDetectionOverlay, LLARS_DevDetectionPainted
    snapshot := ""
    wasCritical := A_IsCritical
    Critical, On
    LLARS_DevDetectionDepth += 1
    try
    {
        hwnd := LLARS_DevDetectionOverlay
        if (hwnd && DllCall("IsWindowVisible","Ptr",hwnd))
        {
            painted := LLARS_DevDetectionPainted
            if (mode="target")
                return 1
            if (mode="inspector")
            {
                ; A periodic read must not hide the overlay just because the cursor lies on it.
                if LLARS_DeveloperDetectionLayered(hwnd)
                {
                    snapshot := {Overlay:hwnd}
                    return 1
                }
                LLARS_DevDetectionDepth -= 1
                return -1
            }
            if IsObject(painted)
            {
                if (mode="frame" && LLARS_DeveloperDetectionLayered(hwnd) && painted.Overlay=hwnd
                    && painted.Hwnd=x && LLARS_DeveloperTrailGeometry(x,sx,sy,w,h)
                    && sx=painted.SX && sy=painted.SY && w=painted.W && h=painted.H)
                {
                    snapshot := painted
                    return 1
                }
                if (mode="point" && x!="" && y!="")
                {
                    hit := false
                    for _,p in painted.Box.Rects
                        if (x>=painted.SX+p.X && x<painted.SX+p.X+p.W && y>=painted.SY+p.Y && y<painted.SY+p.Y+p.H)
                        {
                            hit := true
                            break
                        }
                    if !hit
                        return 1
                }
            }
            LLARS_DeveloperDetectionHide()
            if DllCall("IsWindowVisible","Ptr",hwnd)
            {
                LLARS_DevDetectionDepth -= 1
                return -1
            }
            DllCall("dwmapi\DwmFlush")
        }
        return 1
    }
    finally
        Critical, % wasCritical ? wasCritical : "Off"
}

LLARS_DeveloperDetectionClientPoint(x,y)
{
    hwnd := DllCall("GetForegroundWindow","Ptr")
    if LLARS_DeveloperTrailGeometry(hwnd,sx,sy,w,h)
        return LLARS_DeveloperDetectionSuspendForCapture("point",sx+x,sy+y)
    return LLARS_DeveloperDetectionSuspendForCapture()
}

LLARS_DeveloperDetectionFrameUnsafe(capture,snapshot)
{
    global LLARS_DevDetectionOverlay
    if !IsObject(snapshot)
        return false
    ; The visible frame is copied with SRCCOPY, without CAPTUREBLT. Layered windows
    ; are excluded by that raster operation. A matching scene color is not evidence
    ; of inclusion. Retry hidden only if the validated window or geometry changed.
    return !capture.Bits || snapshot.Overlay!=LLARS_DevDetectionOverlay
        || !LLARS_DeveloperDetectionLayered(snapshot.Overlay)
        || capture.Hwnd!=snapshot.Hwnd || capture.Width!=snapshot.W || capture.Height!=snapshot.H
        || capture.ScreenX!=snapshot.SX || capture.ScreenY!=snapshot.SY
}

LLARS_DeveloperDetectionInspectPixel(x,y)
{
    ; Use the same non-layered SRCCOPY operation for the live inspector when the
    ; detection window is visible. Ordinary inspector reads retain GetPixel.
    token := LLARS_DeveloperDetectionSuspendForCapture("inspector",x,y,snapshot)
    if (token=-1)
        return 0xFFFFFFFF
    screen := 0, dc := 0, bmp := 0, old := 0
    try
    {
        screen := DllCall("GetDC","Ptr",0,"Ptr")
        if !screen
            return 0xFFFFFFFF
        if !IsObject(snapshot)
            return DllCall("gdi32\GetPixel","Ptr",screen,"Int",x,"Int",y,"UInt")
        dc := DllCall("gdi32\CreateCompatibleDC","Ptr",screen,"Ptr")
        bmp := dc ? DllCall("gdi32\CreateCompatibleBitmap","Ptr",screen,"Int",1,"Int",1,"Ptr") : 0
        old := bmp ? DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr") : 0
        if (!old || old=-1)
            return 0xFFFFFFFF
        if !DllCall("gdi32\BitBlt","Ptr",dc,"Int",0,"Int",0,"Int",1,"Int",1
            , "Ptr",screen,"Int",x,"Int",y,"UInt",0x00CC0020)
            return 0xFFFFFFFF
        if !LLARS_DeveloperDetectionLayered(snapshot.Overlay)
            return 0xFFFFFFFF
        return DllCall("gdi32\GetPixel","Ptr",dc,"Int",0,"Int",0,"UInt")
    }
    finally
    {
        if (old && old!=-1)
            DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        if bmp
            DllCall("gdi32\DeleteObject","Ptr",bmp)
        if dc
            DllCall("gdi32\DeleteDC","Ptr",dc)
        if screen
            DllCall("ReleaseDC","Ptr",0,"Ptr",screen)
        LLARS_DeveloperDetectionResumeAfterCapture(token)
    }
}

LLARS_DeveloperDetectionResumeAfterCapture(token)
{
    global LLARS_DevDetectionDepth, LLARS_DevDetectionOverlay, LLARS_DevDetectionFrame, LLARS_DevDetectionPending
    if (token != 1)
        return
    wasCritical := A_IsCritical
    Critical, On
    try
    {
        LLARS_DevDetectionDepth := Max(0,LLARS_DevDetectionDepth-1)
        if (!LLARS_DevDetectionDepth && LLARS_DevDetectionPending)
        {
            LLARS_DevDetectionPending := false
            LLARS_DeveloperDetectionRefresh(true)
            return
        }
        if (LLARS_DevDetectionDepth || !LLARS_DevDetectionOverlay || DllCall("IsWindowVisible","Ptr",LLARS_DevDetectionOverlay))
            return
        data := LLARS_DeveloperDetectionCurrent()
        if LLARS_DeveloperDetectionCanShow(data,sx,sy,w,h)
        {
            frame := LLARS_DeveloperDetectionFrameKey(data,sx,sy,w,h)
            if (frame=LLARS_DevDetectionFrame)
                DllCall("user32\ShowWindow","Ptr",LLARS_DevDetectionOverlay,"Int",8)
        }
    }
    finally
        Critical, % wasCritical ? wasCritical : "Off"
}

LLARS_DeveloperDetectionRefresh(force := false)
{
    global LLARS_DevDetectionPainting, LLARS_DevDetectionOverlay, LLARS_DevDetectionFrame, LLARS_DevDetectionDepth
    global LLARS_DevDetectionPending
    if (force && LLARS_DevDetectionDepth)
        LLARS_DevDetectionPending := true
    if LLARS_DevDetectionDepth
        return
    data := LLARS_DeveloperDetectionCurrent()
    if !LLARS_DeveloperDetectionCanShow(data,sx,sy,w,h)
    {
        LLARS_DeveloperDetectionHide()
        return
    }
    frame := LLARS_DeveloperDetectionFrameKey(data,sx,sy,w,h)
    if (!force && LLARS_DevDetectionFrame=frame && LLARS_DevDetectionOverlay && DllCall("IsWindow","Ptr",LLARS_DevDetectionOverlay))
    {
        ; Recheck under the same exclusion used by capture before showing a cached frame.
        wasCritical := A_IsCritical
        Critical, On
        current := LLARS_DeveloperDetectionCurrent()
        if LLARS_DeveloperDetectionCanShow(current,cx,cy,cw,ch) && cx=sx && cy=sy && cw=w && ch=h && LLARS_DeveloperDetectionFrameKey(current,cx,cy,cw,ch)=frame && !DllCall("IsWindowVisible","Ptr",LLARS_DevDetectionOverlay)
            DllCall("user32\ShowWindow","Ptr",LLARS_DevDetectionOverlay,"Int",8)
        Critical, % wasCritical ? wasCritical : "Off"
        return
    }
    wasCritical := A_IsCritical
    Critical, On
    if LLARS_DevDetectionPainting
    {
        Critical, % wasCritical ? wasCritical : "Off"
        return
    }
    LLARS_DevDetectionPainting := true
    Critical, % wasCritical ? wasCritical : "Off"
    try
    {
        ; An interrupted repaint is retried; a genuinely failed replacement must not leave an old target.
        if !LLARS_DeveloperDetectionRender(data,sx,sy,w,h,frame)
        {
            current := LLARS_DeveloperDetectionCurrent()
            if (!LLARS_DevDetectionDepth && IsObject(current) && current.Revision=data.Revision
                && LLARS_DevDetectionFrame!=frame)
                LLARS_DeveloperDetectionHide()
        }
    }
    finally
        LLARS_DevDetectionPainting := false
}

; Allocate only the region containing visible marker primitives, not a frame or screenshot.
LLARS_DeveloperDetectionRect(rects,x,y,w,h,color,width,height)
{
    l := Max(0,Round(x)), t := Max(0,Round(y))
    r := Min(width,Round(x+w)), b := Min(height,Round(y+h))
    if (r>l && b>t)
        rects.Push({X:l,Y:t,W:r-l,H:b-t,Color:color})
}

LLARS_DeveloperDetectionBounds(data,w,h)
{
    global LLARS_DevDetectionStyle
    style := LLARS_DevDetectionStyle, rects := []
    if (style.ShowRegion && IsObject(data.Bounds))
    {
        l := Max(0,data.Bounds[1]), t := Max(0,data.Bounds[2]), r := Min(w-1,data.Bounds[3]), b := Min(h-1,data.Bounds[4])
        if (r>=l && b>=t)
        {
            q := Min(style.RegionWidth,r-l+1,b-t+1)
            LLARS_DeveloperDetectionRect(rects,l,t,r-l+1,q,style.Region,w,h)
            LLARS_DeveloperDetectionRect(rects,l,b-q+1,r-l+1,q,style.Region,w,h)
            LLARS_DeveloperDetectionRect(rects,l,t,q,b-t+1,style.Region,w,h)
            LLARS_DeveloperDetectionRect(rects,r-q+1,t,q,b-t+1,style.Region,w,h)
        }
    }
    if style.ShowPoints
        for _,p in data.Points
        {
            q := style.PointSize, x := p.X-Floor(q/2), y := p.Y-Floor(q/2)
            if style.Outline
                LLARS_DeveloperDetectionRect(rects,x-1,y-1,q+2,q+2,style.Edge,w,h)
            color := p.State="match" ? style.Match : p.State="miss" ? style.Miss : style.Sample
            LLARS_DeveloperDetectionRect(rects,x,y,q,q,color,w,h)
        }
    if style.ShowAnchor
    {
        q := style.AnchorSize, half := Floor(q/2), x := data.X, y := data.Y
        if style.Outline
        {
            LLARS_DeveloperDetectionRect(rects,x-half-1,y-2,q+2,4,style.Edge,w,h)
            LLARS_DeveloperDetectionRect(rects,x-2,y-half-1,4,q+2,style.Edge,w,h)
        }
        color := data.AnchorState="miss" ? style.Miss : style.Anchor
        LLARS_DeveloperDetectionRect(rects,x-half,y-1,q,2,color,w,h)
        LLARS_DeveloperDetectionRect(rects,x-1,y-half,2,q,color,w,h)
    }
    if !rects.Length()
        return ""
    l := w, t := h, r := 0, b := 0
    for _,p in rects
        l := Min(l,p.X), t := Min(t,p.Y), r := Max(r,p.X+p.W), b := Max(b,p.Y+p.H)
    return {X:l,Y:t,W:r-l,H:b-t,Rects:rects}
}

LLARS_DeveloperDetectionStableBox(box,previous,hwnd,w,h)
{
    if (IsObject(previous) && previous.Hwnd=hwnd && previous.W=w && previous.H=h)
    {
        old := previous.Box
        if (box.X>=old.X && box.Y>=old.Y && box.X+box.W<=old.X+old.W && box.Y+box.H<=old.Y+old.H
            && old.W*old.H<=Max(4096,4*box.W*box.H))
            return {X:old.X,Y:old.Y,W:old.W,H:old.H,Rects:box.Rects}
    }
    pad := 16
    l := Max(0,box.X-pad), t := Max(0,box.Y-pad)
    r := Min(w,box.X+box.W+pad), b := Min(h,box.Y+box.H+pad)
    return {X:l,Y:t,W:r-l,H:b-t,Rects:box.Rects}
}

LLARS_DeveloperDetectionRender(data,sx,sy,w,h,frame)
{
    global LLARS_DevDetectionOverlay, LLARS_DevDetectionFrame, DeveloperGuiHwnd, LLARS_DevDetectionPainted
    box := LLARS_DeveloperDetectionBounds(data,w,h)
    if !IsObject(box)
    {
        LLARS_DeveloperDetectionHide()
        return false
    }
    box := LLARS_DeveloperDetectionStableBox(box,LLARS_DevDetectionPainted,data.Hwnd,w,h)
    screen := DllCall("GetDC","Ptr",0,"Ptr"), dc := 0, bitmap := 0, old := 0, brush := 0
    if !screen
        return false
    try
    {
        dc := DllCall("gdi32\CreateCompatibleDC","Ptr",screen,"Ptr")
        bitmap := dc ? DllCall("gdi32\CreateCompatibleBitmap","Ptr",screen,"Int",box.W,"Int",box.H,"Ptr") : 0
        old := bitmap ? DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bitmap,"Ptr") : 0
        if (!old || old=-1)
            return false
        key := 0x00030201
        brush := DllCall("gdi32\CreateSolidBrush","UInt",key,"Ptr")
        VarSetCapacity(rc,16,0), NumPut(box.W,rc,8,"Int"), NumPut(box.H,rc,12,"Int")
        if (!brush || !DllCall("user32\FillRect","Ptr",dc,"Ptr",&rc,"Ptr",brush))
            return false
        for _,p in box.Rects
            LLARS_ReportRect(dc,p.X-box.X,p.Y-box.Y,p.W,p.H,p.Color)
        VarSetCapacity(dst,8,0), VarSetCapacity(size,8,0), VarSetCapacity(src,8,0)
        NumPut(sx+box.X,dst,0,"Int"), NumPut(sy+box.Y,dst,4,"Int")
        NumPut(box.W,size,0,"Int"), NumPut(box.H,size,4,"Int")
        wasCritical := A_IsCritical
        Critical, On
        try
        {
            current := LLARS_DeveloperDetectionCurrent()
            if !IsObject(current) || LLARS_DeveloperDetectionFrameKey(current,sx,sy,w,h)!=frame
                return false
            if !LLARS_DeveloperDetectionCanShow(data,cx,cy,cw,ch) || cx!=sx || cy!=sy || cw!=w || ch!=h
                return false
            if (!LLARS_DevDetectionOverlay || !DllCall("IsWindow","Ptr",LLARS_DevDetectionOverlay))
            {
                Gui, LLARSDetect:New, +AlwaysOnTop -Caption -Border +ToolWindow +E0x08080020 +HwndLLARS_DevDetectionOverlay
                Gui, LLARSDetect:-DPIScale
                Gui, LLARSDetect:Show, % "Hide NoActivate x" . (sx+box.X) . " y" . (sy+box.Y) . " w" . box.W . " h" . box.H
            }
            if !DllCall("user32\UpdateLayeredWindow","Ptr",LLARS_DevDetectionOverlay,"Ptr",screen,"Ptr",&dst,"Ptr",&size,"Ptr",dc,"Ptr",&src,"UInt",key,"Ptr",0,"UInt",1,"Int")
                return false
            ; Update the visible layered bitmap atomically. Do not toggle its visibility
            ; or z-order on every tracker observation.
            if !LLARS_DeveloperDetectionVisible()
            {
                DllCall("user32\SetWindowPos","Ptr",LLARS_DevDetectionOverlay,"Ptr",DeveloperGuiHwnd,"Int",0,"Int",0,"Int",0,"Int",0,"UInt",0x13)
                DllCall("user32\ShowWindow","Ptr",LLARS_DevDetectionOverlay,"Int",8)
            }
            LLARS_DevDetectionFrame := frame
            LLARS_DevDetectionPainted := {Overlay:LLARS_DevDetectionOverlay,Hwnd:data.Hwnd,SX:sx,SY:sy,W:w,H:h,Box:box}
            return true
        }
        finally
            Critical, % wasCritical ? wasCritical : "Off"
    }
    finally
    {
        if brush
            DllCall("gdi32\DeleteObject","Ptr",brush)
        if (old && old!=-1)
            DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        if bitmap
            DllCall("gdi32\DeleteObject","Ptr",bitmap)
        if dc
            DllCall("gdi32\DeleteDC","Ptr",dc)
        DllCall("ReleaseDC","Ptr",0,"Ptr",screen)
    }
}
