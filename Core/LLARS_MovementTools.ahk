; View and test controls for Movement Studio. All analysis remains in memory.
LLARS_StudioToolsMenu()
{
    groups := [{title:"Analyze and inspect",items:[["Movement analysis","Movement analysis..."],["Batch analysis","Batch analysis..."],["Path inspector","Path inspector..."],["Validate movement","Validate movement..."]]}
        ,{title:"Configure and compare",items:[["Graph settings","Graph settings..."],["Test conditions","Test conditions..."],["Profile comparison","Profile comparison..."]]}
        ,{title:"Export results",items:[["Preview image (PNG)","Preview image (PNG)..."],["Measurements (CSV)","Measurements (CSV)..."],["Test data (JSON)","Test data (JSON)..."],["Comparison report (Markdown)","Comparison report (Markdown)..."]],wide:true}]
    LLARS_StudioActionChooser("tools",groups)
}

; Use an owned window rather than the script's native popup menu, whose
; hidden menu owner can fall behind the always-on-top preview.
LLARS_StudioActionChooser(kind,groups)
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || IsObject(lab.chooser) || IsObject(lab.tool) || IsObject(lab.analysis) || IsObject(lab.review) || IsObject(lab.validation))
        return
    LLARS_LabTransport("pause")
    ToolTip,,,, 19
    owner := lab.wide ? lab.wideHwnd : lab.hwnd
    ownerGui := lab.wide ? "LabWide" : "Motion"
    if (!DllCall("user32\IsWindow","Ptr",owner) || !DllCall("user32\IsWindowEnabled","Ptr",owner))
        return
    title := kind="tools" ? "Movement tools" : "Profile actions"
    width := 680
    height := 480
    state := {owner:owner,ownerGui:ownerGui,kind:kind,actions:{},captions:{}}
    lab.chooser := state
    Gui, StudioChooser:New, % "+Owner" . owner . " +OwnDialogs +AlwaysOnTop -DPIScale +HwndchooserHwnd", % "Movement Studio - " . title
    state.hwnd := chooserHwnd
    Gui, StudioChooser:Margin, 0, 0
    LLARS_VisualPrepare("StudioChooser")
    LLARS_VisualBanner("StudioChooser",width,73)
    Gui, StudioChooser:Font, % LLARS_ThemeFont("s" . Max(8,Round(1440/A_ScreenDPI)) . " Bold cFFFFFF"), Segoe UI
    Gui, StudioChooser:Add, Text, x12 y8 w656 h28 Center BackgroundTrans, LLARS
    Gui, StudioChooser:Font, % LLARS_ThemeFont("s" . Max(7,Round(1056/A_ScreenDPI)) . " Bold cDCE7F4"), Segoe UI
    Gui, StudioChooser:Add, Text, x12 y39 w656 h25 Center BackgroundTrans, %title%
    body := Max(6,Round(1152/A_ScreenDPI))
    for i,group in groups
    {
        x := i=2 ? 348 : 20
        y := group.wide ? 294 : 87
        if (group.wide)
            LLARS_VisualDivider("StudioChooser",20,285,640)
        Gui, StudioChooser:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
        Gui, StudioChooser:Add, Text, % "x" . x . " y" . y . " w312 h25", % group.title
        Gui, StudioChooser:Font, % LLARS_ThemeFont("s" . body . " Bold c24324A"), Segoe UI
        for j,item in group.items
        {
            bx := group.wide ? (Mod(j-1,2) ? 348 : 20) : x
            by := y+30+(group.wide ? Floor((j-1)/2) : j-1)*42
            opts := "x" . bx . " y" . by . " w312 h34 hwndactionHwnd gStudioChooserSelect"
            if (item.Length()>=3 && !item[3])
                opts .= " Disabled"
            Gui, StudioChooser:Add, Button, %opts%, % item[1]
            state.actions[actionHwnd] := item[2]
            state.captions[item[1]] := actionHwnd
        }
    }
    Gui, StudioChooser:Font, % LLARS_ThemeFont("s" . body . " Bold c24324A"), Segoe UI
    Gui, StudioChooser:Add, Button, x522 y430 w138 h36 gStudioChooserClose, Close
    Gui, %ownerGui%:+Disabled
    LLARS_VisualAttachStudioPaint(chooserHwnd)
    LLARS_VisualStyleControls(chooserHwnd)
    Gui, StudioChooser:Show, % "w" . width . " h" . height . " Center"
    LLARS_VisualFinish("StudioChooser")
    WinActivate, % "ahk_id " . chooserHwnd
}

LLARS_StudioChooserSelect(control)
{
    global LLARS_Lab
    Critical
    state := LLARS_Lab.chooser
    if !IsObject(state)
        return
    button := state.captions[control]
    if (!button)
        GuiControlGet, button, StudioChooser:Hwnd, %control%
    if (!button || !state.actions.HasKey(button) || !DllCall("user32\IsWindowEnabled","Ptr",button))
        return
    action := state.actions[button]
    kind := state.kind
    LLARS_StudioChooserClose()
    Critical, Off
    if (kind="profile")
        LLARS_StudioProfileAction(action)
    else
        LLARS_StudioToolAction(action)
}

LLARS_StudioChooserClose()
{
    global LLARS_Lab
    Critical
    state := LLARS_Lab.chooser
    if !IsObject(state)
        return
    LLARS_Lab.chooser := ""
    Gui, StudioChooser:Destroy
    LLARS_VisualPruneButtonRegistry()
    if DllCall("user32\IsWindow","Ptr",state.owner)
    {
        ownerGui := state.ownerGui
        Gui, %ownerGui%:-Disabled
        Gui, %ownerGui%:Default
        WinActivate, % "ahk_id " . state.owner
    }
}

LLARS_StudioToolAction(item)
{
    if (item="Movement analysis...")
        LLARS_StudioAnalysisOpen()
    else if (item="Graph settings...")
        LLARS_StudioToolOpen("graphs")
    else if (item="Test conditions...")
        LLARS_StudioToolOpen("conditions")
    else if (item="Batch analysis...")
        LLARS_StudioToolOpen("batch")
    else if (item="Profile comparison...")
        LLARS_StudioToolOpen("profiles")
    else if (item="Path inspector...")
        LLARS_ReviewOpen()
    else if (item="Validate movement...")
        LLARS_ValidationOpen()
    else
        LLARS_StudioExport(item)
}

LLARS_StudioToolOpen(kind)
{
    global LLARS_Lab, StudioToolSeed, StudioToolLock, StudioToolViewport, StudioToolWidth, StudioToolHeight
    global StudioToolGraph1, StudioToolGraph2, StudioToolAxis, StudioToolZoom, StudioToolDescription
    global StudioBatchDistances, StudioBatchDirection, StudioBatchCount, StudioBatchStatus, StudioBatchRun
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || IsObject(lab.chooser) || IsObject(lab.tool) || IsObject(lab.analysis) || IsObject(lab.review) || IsObject(lab.validation))
        return
    LLARS_LabTransport("pause")
    owner := lab.wide ? lab.wideHwnd : lab.hwnd
    ownerGui := lab.wide ? "LabWide" : "Motion"
    title := kind="graphs" ? "Graph settings" : kind="conditions" ? "Test conditions" : kind="batch" ? "Batch analysis" : "Profile comparison"
    if (kind="profiles" || kind="batch")
    {
        draft := LLARS_LabDraft()
        if !IsObject(draft)
            return
    }
    lab.tool := {kind:kind,owner:owner,ownerGui:ownerGui}
    Gui, StudioTool:New, % "+Owner" . owner . " +OwnDialogs +AlwaysOnTop -DPIScale +HwndtoolHwnd", % "Movement Studio - " . title
    lab.tool.hwnd := toolHwnd
    Gui, StudioTool:Margin, 0, 0
    LLARS_VisualPrepare("StudioTool")
    body := Max(6,Round(1152/A_ScreenDPI))
    small := Max(6,Round(1056/A_ScreenDPI))
    width := kind="profiles" ? 720 : kind="batch" ? 900 : 540
    height := kind="profiles" ? 596 : kind="batch" ? 592 : kind="conditions" ? 452 : 426
    LLARS_VisualBanner("StudioTool",width,73)
    Gui, StudioTool:Font, % LLARS_ThemeFont("s" . Max(8,Round(1440/A_ScreenDPI)) . " Bold cFFFFFF"), Segoe UI
    Gui, StudioTool:Add, Text, % "x12 y8 w" . (width-24) . " h28 Center BackgroundTrans", LLARS
    Gui, StudioTool:Font, % LLARS_ThemeFont("s" . Max(7,Round(1056/A_ScreenDPI)) . " Bold cDCE7F4"), Segoe UI
    Gui, StudioTool:Add, Text, % "x12 y39 w" . (width-24) . " h25 Center BackgroundTrans", %title%
    Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
    if (kind="graphs")
    {
        Gui, StudioTool:Add, Text, x20 y92 w230 h22, Left / first graph
        Gui, StudioTool:Add, Text, x278 y92 w242 h22, Right / second graph
        Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
        choices := "Speed|Acceleration|Distance travelled|Lateral deviation|Velocity distribution|Hidden"
        keys := ["v","a","d","l","h","off"]
        Gui, StudioTool:Add, DropDownList, x20 y118 w242 r6 vStudioToolGraph1, %choices%
        Gui, StudioTool:Add, DropDownList, x278 y118 w242 r6 vStudioToolGraph2, %choices%
        for i,k in keys
        {
            if (k=lab.graphKeys[1])
                GuiControl, StudioTool:Choose, StudioToolGraph1, %i%
            if (k=lab.graphKeys[2])
                GuiControl, StudioTool:Choose, StudioToolGraph2, %i%
        }
        Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
        Gui, StudioTool:Add, Text, x20 y170 w235 h22, Horizontal axis
        Gui, StudioTool:Add, Text, x278 y170 w242 h22, Zoom range
        Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
        Gui, StudioTool:Add, DropDownList, x20 y196 w242 r2 vStudioToolAxis, % "Elapsed time|Movement completed (%)"
        Gui, StudioTool:Add, DropDownList, x278 y196 w242 r6 AltSubmit vStudioToolZoom, Full movement|First half|Middle half|Last half|First quarter|Last quarter
        GuiControl, StudioTool:Choose, StudioToolAxis, % lab.graphPercent ? 2 : 1
        GuiControl, StudioTool:Choose, StudioToolZoom, % lab.graphZoom
        Gui, StudioTool:Add, Text, x20 y251 w500 h99 +Wrap, Hover over a graph for exact sample values. Click a time graph to seek within the displayed path. Velocity distribution uses speed bins and is independent of the time axis and zoom.
    }
    else if (kind="conditions")
    {
        Gui, StudioTool:Add, Text, x20 y92 w230 h23, Test seed (1 - 1000000000)
        Gui, StudioTool:Add, Text, x278 y92 w242 h23, Randomization
        Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
        Gui, StudioTool:Add, Edit, x20 y120 w242 h29 vStudioToolSeed, % lab.seed
        Gui, StudioTool:Add, Checkbox, % "x278 y120 w242 h28 vStudioToolLock Checked" . (lab.seedLocked ? 1 : 0), Lock seed for New paths
        Gui, StudioTool:Add, Checkbox, % "x20 y169 w500 h28 vStudioToolViewport gStudioToolViewportChange Checked" . (lab.simW ? 1 : 0), Simulate a specific viewport
        Gui, StudioTool:Add, Text, x20 y205 w230 h22, Width (pixels)
        Gui, StudioTool:Add, Text, x278 y205 w242 h22, Height (pixels)
        Gui, StudioTool:Add, Edit, x20 y230 w242 h29 vStudioToolWidth, % lab.simW ? lab.simW : 1920
        Gui, StudioTool:Add, Edit, x278 y230 w242 h29 vStudioToolHeight, % lab.simH ? lab.simH : 1080
        LLARS_StudioToolViewportChange()
        Gui, StudioTool:Add, Text, x20 y281 w500 h96 +Wrap vStudioToolDescription, Slider edits reuse the seed. The optional viewport limits preview coordinates only; it does not change your screen or runtime settings.
    }
    else if (kind="batch")
    {
        lab.tool.settings := draft
        lab.tool.seed := lab.seed
        lab.tool.simW := lab.simW
        lab.tool.simH := lab.simH
        Gui, StudioTool:Add, Text, x20 y91 w260 h23, Distances
        Gui, StudioTool:Add, Text, x304 y91 w260 h23, Directions
        Gui, StudioTool:Add, Text, x588 y91 w288 h23, Samples per combination
        Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
        Gui, StudioTool:Add, DropDownList, x20 y117 w264 r3 AltSubmit Choose1 vStudioBatchDistances, 75 - 300 px (3)|300 - 1200 px (3)|75 - 1200 px (5)
        Gui, StudioTool:Add, DropDownList, x304 y117 w264 r4 Choose4 vStudioBatchDirection, Horizontal|Vertical|Diagonal|All three
        Gui, StudioTool:Add, DropDownList, x588 y117 w292 r3 Choose1 vStudioBatchCount, 10|25|50
        Gui, StudioTool:Add, Text, x20 y158 w860 h56 +Wrap, % "Seed " . lab.seed . (lab.simW ? "  /  Simulated viewport " . lab.simW . " × " . lab.simH : "  /  Standard preview bounds") . ". Compares the current slider snapshot against LLARS Original. No paths are drawn."
        Gui, StudioTool:Add, ListView, x20 y220 w860 h230 Grid -Multi NoSortHdr hwndbatchList, % "Direction / px|N|Current ms|Original ms|Time delta|Eff. %|Peak dev. px"
        lab.tool.list := batchList
        Gui, StudioTool:Default
        for i,w in [172,48,122,122,108,104,142]
            LV_ModifyCol(i,w)
        Gui, StudioTool:Add, Text, x20 y457 w860 h66 +Wrap vStudioBatchStatus, Choose conditions and select Run batch.
    }
    else
    {
        Gui, StudioTool:Add, Text, x20 y92 w680 h25, Current preview vs LLARS Original and active settings
        active := LLARS_MotionRead(lab.file,problem)
        Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
        Gui, StudioTool:Add, ListView, x20 y126 w680 h318 Grid -Multi NoSortHdr, Setting|Original|Preview|Applied|Change
        Gui, StudioTool:Default
        for _,f in lab.fields
        {
            value := draft[f.key]
            original := LLARS_MotionDefault(f), unit := LLARS_MotionUnit(f)
            diff := value-original
            LV_Add("",f.title,original . " " . unit,value . " " . unit,problem="" ? active[f.key] . " " . unit : "Invalid",diff=0 ? "—" : (diff>0 ? "+" : "") . diff . (unit="%" ? " pp" : " " . unit))
        }
        for i,w in [218,100,112,110,118]
            LV_ModifyCol(i,w)
        Gui, StudioTool:Add, Text, x20 y454 w680 h24, Change from Original in percentage points (pp), px or ms.
        name := LLARS_LabSavedProfileName(LLARS_LabGet("LabProfiles"))
        description := name!="" ? LLARS_StudioReadDescription(name) : ""
        Gui, StudioTool:Add, Edit, x20 y483 w680 h58 ReadOnly +VScroll, % name!="" ? name . ": " . (description!="" ? description : "No description saved.") : "No custom profile selected."
    }
    Gui, StudioTool:Font, % LLARS_ThemeFont("s" . body . " Bold c24324A"), Segoe UI
    if (kind="batch")
        Gui, StudioTool:Add, Button, % "x" . (width-274) . " y" . (height-54) . " w142 h36 vStudioBatchRun gStudioBatchRun", Run batch
    else if (kind!="profiles")
        Gui, StudioTool:Add, Button, % "x" . (width-294) . " y" . (height-54) . " w162 h36 gStudioToolApply", % kind="graphs" ? "Update graphs" : "Apply conditions"
    Gui, StudioTool:Add, Button, % "x" . (width-124) . " y" . (height-54) . " w104 h36 gStudioToolClose", % kind="profiles" || kind="batch" ? "Close" : "Cancel"
    Gui, %ownerGui%:+Disabled
    LLARS_VisualAttachStudioPaint(toolHwnd)
    LLARS_VisualStyleControls(toolHwnd)
    Gui, StudioTool:Show, % "w" . width . " h" . height . " Center"
    LLARS_VisualFinish("StudioTool")
    WinActivate, % "ahk_id " . toolHwnd
}

LLARS_StudioToolViewportChange()
{
    GuiControlGet, enabled, StudioTool:, StudioToolViewport
    cmd := enabled ? "Enable" : "Disable"
    for _, id in ["StudioToolWidth","StudioToolHeight"]
        GuiControl, StudioTool:%cmd%, %id%
}

LLARS_StudioToolApply()
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    if !IsObject(lab.tool)
        return
    if (lab.tool.kind="graphs")
    {
        keys := {"Speed":"v","Acceleration":"a","Distance travelled":"d","Lateral deviation":"l","Velocity distribution":"h","Hidden":"off"}
        GuiControlGet, left, StudioTool:, StudioToolGraph1
        GuiControlGet, right, StudioTool:, StudioToolGraph2
        GuiControlGet, axis, StudioTool:, StudioToolAxis
        GuiControlGet, zoom, StudioTool:, StudioToolZoom
        lab.graphKeys := [keys[left],keys[right]]
        lab.graphPercent := axis="Movement completed (%)"
        lab.graphZoom := zoom
        lab.charts := left!="Hidden" || right!="Hidden"
        GuiControl, Motion:, StudioGraphs, % lab.charts ? 1 : 0
        LLARS_StudioToolClose()
        LLARS_LabPaint()
        return
    }
    GuiControlGet, seed, StudioTool:, StudioToolSeed
    GuiControlGet, locked, StudioTool:, StudioToolLock
    GuiControlGet, enabled, StudioTool:, StudioToolViewport
    GuiControlGet, width, StudioTool:, StudioToolWidth
    GuiControlGet, height, StudioTool:, StudioToolHeight
    if (!RegExMatch(seed,"^[1-9][0-9]{0,9}$") || seed>1000000000)
    {
        GuiControl, StudioTool:, StudioToolDescription, Enter a seed from 1 to 1000000000.
        return
    }
    if (enabled && (!RegExMatch(width,"^[0-9]{3,4}$") || !RegExMatch(height,"^[0-9]{3,4}$") || width<320 || width>2400 || height<320 || height>2400))
    {
        GuiControl, StudioTool:, StudioToolDescription, Enter width and height from 320 to 2400 pixels.
        return
    }
    old := {seed:lab.seed,locked:lab.seedLocked,w:lab.simW,h:lab.simH,fixed:lab.fixedWidth}
    lab.seed := seed+0
    lab.seedLocked := !!locked
    lab.simW := enabled ? width+0 : 0
    lab.simH := enabled ? height+0 : 0
    lab.fixedWidth := 0
    LLARS_LabGenerate()
    if (!lab.valid)
    {
        reason := lab.note
        lab.seed := old.seed
        lab.seedLocked := old.locked
        lab.simW := old.w
        lab.simH := old.h
        lab.fixedWidth := old.fixed
        LLARS_LabGenerate()
        GuiControl, StudioTool:, StudioToolDescription, %reason%
        return
    }
    LLARS_StudioToolClose()
    LLARS_LabNote("Test conditions updated. Seed " . lab.seed . (lab.seedLocked ? " (locked)." : "."))
}

LLARS_StudioToolClose()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (!IsObject(lab) || !IsObject(lab.tool))
        return
    state := lab.tool
    SetTimer, StudioBatchTick, Off
    lab.tool := ""
    Gui, StudioTool:Destroy
    LLARS_VisualPruneButtonRegistry()
    if DllCall("user32\IsWindow","Ptr",state.owner)
    {
        ownerGui := state.ownerGui
        Gui, %ownerGui%:-Disabled
        WinActivate, % "ahk_id " . state.owner
    }
}

; A simulated viewport is explicit; old saved tests use their existing geometry.
LLARS_StudioSimCoords(s,i,seed,ByRef why)
{
    w := s.simW
    h := s.simH
    margin := 40
    if (s.mode="Custom")
        c := s.coords
    else if (s.mode="Random targets")
    {
        LLARS_LabSequence(seed+1657)
        valid := false
        Loop, 32
        {
            c := [Round(margin+LLARS_LabSequence()*(w-1-2*margin)),Round(margin+LLARS_LabSequence()*(h-1-2*margin))
                , Round(margin+LLARS_LabSequence()*(w-1-2*margin)),Round(margin+LLARS_LabSequence()*(h-1-2*margin))]
            distance := Sqrt((c[3]-c[1])**2+(c[4]-c[2])**2)
            if (distance>=30 && distance<=2400)
            {
                valid := true
                break
            }
        }
        if (!valid)
        {
            why := "Unable to select random endpoints from 30 to 2400 pixels apart."
            return ""
        }
    }
    else
    {
        p := s.pixels
        if (s.mode="Horizontal")
            c := [margin,Round(h/2),margin+p,Round(h/2)]
        else if (s.mode="Vertical")
            c := [Round(w/2),margin,Round(w/2),margin+p]
        else
        {
            angle := (22+Mod((i-1)*17,47))*0.0174532925199433
            dx := Round(p*Cos(angle))*(Mod(i-1,4)<2 ? 1 : -1)
            dy := Round(p*Sin(angle))*(Mod(i,2) ? 1 : -1)
            x := Round((w-1-dx)/2)
            y := Round((h-1-dy)/2)
            c := [x,y,x+dx,y+dy]
        }
    }
    if (Min(c[1],c[3])<0 || Max(c[1],c[3])>=w || Min(c[2],c[4])<0 || Max(c[2],c[4])>=h)
    {
        why := "Selected distance or endpoints exceed the simulated viewport. Use a shorter distance or larger viewport."
        return ""
    }
    if (Sqrt((c[3]-c[1])**2+(c[4]-c[2])**2)<3)
    {
        why := "Select endpoints at least three pixels apart."
        return ""
    }
    return c
}

; Bounded, in-session undo/redo for valid slider snapshots, not applied settings.
LLARS_StudioHistoryRecord(p)
{
    global LLARS_Lab
    lab := LLARS_Lab
    raw := LLARS_MotionEncode(p)
    if (!IsObject(lab.undo) || lab.historyCurrent="")
    {
        lab.undo := []
        lab.redo := []
        lab.historyCurrent := raw
        return
    }
    if (raw=lab.historyCurrent)
        return
    lab.undo.Push(lab.historyCurrent)
    if (lab.undo.Length()>60)
        lab.undo.RemoveAt(1)
    lab.redo := []
    lab.historyCurrent := raw
}

LLARS_StudioHistoryMove(direction)
{
    global LLARS_Lab
    lab := LLARS_Lab
    SetTimer, LabRefresh, Off
    draft := LLARS_LabDraft(false)
    if IsObject(draft)
        LLARS_StudioHistoryRecord(draft)
    else if (direction="undo" && lab.historyCurrent!="")
        return LLARS_LabSet(LLARS_MotionDecode(lab.historyCurrent,why),"Restored the last valid movement settings.",true)
    source := direction="undo" ? lab.undo : lab.redo
    dest := direction="undo" ? lab.redo : lab.undo
    if (!IsObject(source) || !source.Length())
        return LLARS_LabNote("No more " . direction . " changes.")
    raw := source.Pop()
    dest.Push(lab.historyCurrent)
    lab.historyCurrent := raw
    LLARS_LabSet(LLARS_MotionDecode(raw,why),direction="undo" ? "Previous movement settings restored." : "Movement settings reapplied.",true)
}

LLARS_StudioResetCategory()
{
    global LLARS_Lab
    lab := LLARS_Lab
    p := LLARS_LabDraft()
    if !IsObject(p)
        return
    LLARS_StudioHistoryRecord(p)
    for _,i in lab.pages[lab.page]
        p[lab.fields[i].key] := LLARS_MotionDefault(lab.fields[i])
    LLARS_LabSet(p,lab.pageNames[lab.page] . " reset to LLARS Original.",true)
}

LLARS_StudioDescription()
{
    global LLARS_Lab
    lab := LLARS_Lab
    name := LLARS_LabSavedProfileName(LLARS_LabGet("LabProfiles"))
    if (name="")
        return LLARS_LabNote("Select a saved profile first.")
    old := LLARS_StudioReadDescription(name)
    Gui, Motion:+OwnDialogs
    InputBox, desc, Profile description, Enter a description up to 160 characters (blank removes it).,, 520, 158,,,,, %old%
    if ErrorLevel
        return
    desc := Trim(desc)
    if (StrLen(desc)>160 || RegExMatch(desc,"[\r\n]"))
        return LLARS_LabNote("Use a single line up to 160 characters.")
    if (desc="")
        ok := LLARS_ConfigDeleteFile(lab.file,"NaturalClick Profile Descriptions",name)
    else
        ok := LLARS_StudioWriteDescription(name,desc)
    if (ok)
        LLARS_LabNote("Description updated for " . name . ".")
}

LLARS_StudioCanClose()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if !IsObject(lab)
        return true
    if (IsObject(lab.chooser) || IsObject(lab.tool) || IsObject(lab.analysis) || IsObject(lab.review) || IsObject(lab.validation))
        return false
    draft := LLARS_LabDraft(false)
    active := LLARS_MotionRead(lab.file,why)
    if (IsObject(draft) && why="" && LLARS_MotionEncode(draft)=LLARS_MotionEncode(active))
        return true
    LLARS_LabTransport("pause")
    Gui, Motion:+OwnDialogs
    MsgBox, 292, Movement Studio, Preview contains unapplied or invalid settings. Close and discard these preview edits? Saved profiles and applied settings will remain unchanged.
    IfMsgBox, Yes
        return true
    return false
}

LLARS_StudioGraphInfo(key)
{
    static info := {v:{title:"Speed",unit:"px/s"},a:{title:"Acceleration",unit:"px/s²"}
        ,d:{title:"Distance travelled",unit:"px"},l:{title:"Lateral deviation",unit:"px"},h:{title:"Velocity distribution",unit:"%"}}
    return info[key]
}

LLARS_StudioGraphSeries(sample,key)
{
    if (key="v" || key="a")
        return sample[key]
    if IsObject(sample[key])
        return sample[key]
    values := []
    c := sample.coords
    dx := c[3]-c[1]
    dy := c[4]-c[2]
    length := 0
    prev := sample.pts[1]
    for _,pt in sample.pts
    {
        length += Sqrt((pt.x-prev.x)**2+(pt.y-prev.y)**2)
        values.Push(key="d" ? length : ((pt.y-c[2])*dx-(pt.x-c[1])*dy)/sample.distance)
        prev := pt
    }
    sample[key] := values
    return values
}

LLARS_StudioGraphBins(sample,maximum)
{
    if (sample.binMax=maximum && IsObject(sample.bins))
        return sample.bins
    bins := [0,0,0,0,0,0,0,0,0,0]
    n := sample.v.Length()-1
    if (n>0)
    {
        Loop, %n%
        {
            ; Each completed playback interval has equal duration.
            index := Min(10,Max(1,Floor(10*sample.v[A_Index+1]/maximum)+1))
            bins[index] += 100.0/n
        }
    }
    sample.binMax := maximum
    sample.bins := bins
    return bins
}

LLARS_StudioGraphRange(lab)
{
    static ranges := [[0,1],[0,0.5],[0.25,0.75],[0.5,1],[0,0.25],[0.75,1]]
    return ranges[lab.graphZoom]
}

LLARS_StudioGraphX(g,value)
{
    return g.x+g.w*(value-g.low)/(g.high-g.low)
}

LLARS_StudioGraphY(g,value)
{
    return g.y+g.h*(g.signed ? (0.5-0.5*value/g.max) : (1-value/g.max))
}

LLARS_StudioGraphLabel(dc,x,y,txt,align := "left")
{
    if (align="right")
        x -= LLARS_StudioTextWidth(dc,txt)
    else if (align="center")
        x -= LLARS_StudioTextWidth(dc,txt)/2
    LLARS_LabText(dc,Round(x),Round(y),txt)
}

LLARS_StudioDrawGraphs(dc,lab,w,h,top,active,current,elapsed)
{
    lab.graphRects := []
    keys := []
    for _,key in lab.graphKeys
        if (key!="off")
            keys.Push(key)
    if !keys.Length()
        return
    width := Floor(w/keys.Length())
    font := DllCall("gdi32\CreateFontW","Int",-14,"Int",0,"Int",0,"Int",0,"Int",400
        ,"UInt",0,"UInt",0,"UInt",0,"UInt",1,"UInt",0,"UInt",0,"UInt",5,"UInt",0,"WStr","Segoe UI","Ptr")
    oldFont := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr")
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xF1DECC)
    range := LLARS_StudioGraphRange(lab)
    layers := LLARS_StudioDisplayRun(lab).layers
    ; Shared bounds for every visible comparison, even when durations differ.
    for slot,key in keys
    {
        source := []
        maximum := 1
        speedMax := 1
        for i,test in layers
        {
            if ((lab.solo && lab.solo!=i) || active>test.count)
                continue
            sample := test.paths[active]
            source.Push({sample:sample,test:test})
            if (key="h")
                speedMax := Max(speedMax,sample.maxV)
            else
            {
                if (key="v")
                    peak := sample.maxV
                else if (key="a")
                    peak := sample.maxA
                else if (key="d")
                    peak := sample.length
                else
                    peak := sample.peak
                maximum := Max(maximum,peak)
            }
        }
        if (key="h")
        {
            speedMax := Ceil(speedMax/100)*100
            for _, line in source
                for _,value in LLARS_StudioGraphBins(line.sample,speedMax)
                    maximum := Max(maximum,value)
        }
        left := (slot-1)*width
        signed := key="a" || key="l"
        maximum := Ceil(maximum)
        g := {key:key,x:left+61,y:top+31,w:width-79,h:h-top-54,max:maximum,signed:signed
            ,duration:current.ms,active:active,percent:lab.graphPercent,source:source,speedMax:speedMax
            ,low:key="h" ? 0 : range[1],high:key="h" ? 1 : range[2]}
        if (g.w<40 || g.h<18)
            continue
        lab.graphRects.Push(g)
        info := LLARS_StudioGraphInfo(key)
        caption := "Path " . active . "  /  " . info.title . " (" . info.unit . ")"
        if (key="h")
            caption .= " by speed"
        LLARS_StudioGraphLabel(dc,left+10,top+4,caption)
        grid := LLARS_LabPen(dc,0x503424,1)
        Loop, 3
        {
            v := (signed ? -g.max : 0)+(signed ? 2*g.max : g.max)*(A_Index-1)/2
            y := LLARS_StudioGraphY(g,v)
            LLARS_LabLine(dc,g.x,y,g.x+g.w,y)
            LLARS_StudioGraphLabel(dc,g.x-5,y-8,Format(g.max<=10 ? "{:.1f}" : "{:.0f}",v),"right")
        }
        Loop, 3
        {
            frac := g.low+(g.high-g.low)*(A_Index-1)/2
            x := LLARS_StudioGraphX(g,frac)
            LLARS_LabLine(dc,x,g.y,x,g.y+g.h)
            tick := key="h" ? Round(frac*speedMax) . " px/s" : g.percent ? Round(frac*100) . "%" : Round(frac*current.ms) . " ms"
            align := A_Index=1 ? "left" : A_Index=3 ? "right" : "center"
            LLARS_StudioGraphLabel(dc,x,g.y+g.h+5,tick,align)
        }
        LLARS_LabOff(dc,grid)
        saved := DllCall("gdi32\SaveDC","Ptr",dc,"Int")
        if !saved
            continue
        DllCall("gdi32\IntersectClipRect","Ptr",dc,"Int",g.x,"Int",g.y,"Int",g.x+g.w+1,"Int",g.y+g.h+1)
        Loop, % source.Length()
        {
            line := source[source.Length()+1-A_Index]
            sample := line.sample
            pen := LLARS_LabPen(dc,line.test.color,2)
            if (key="h")
            {
                bins := LLARS_StudioGraphBins(sample,speedMax)
                for i,value in bins
                {
                    x1 := LLARS_StudioGraphX(g,(i-1)/10)
                    x2 := LLARS_StudioGraphX(g,i/10)
                    y := LLARS_StudioGraphY(g,value)
                    LLARS_LabLine(dc,x1,y,x2,y)
                    if (i<10)
                        LLARS_LabLine(dc,x2,y,x2,LLARS_StudioGraphY(g,bins[i+1]))
                }
            }
            else
            {
                series := LLARS_StudioGraphSeries(sample,key)
                len := series.Length()
                fraction := g.percent ? 1 : sample.ms/current.ms
                VarSetCapacity(buf,len*8,0)
                for i,value in series
                {
                    px := LLARS_StudioGraphX(g,(i-1)*fraction/(len-1))
                    py := LLARS_StudioGraphY(g,value)
                    NumPut(Round(px),buf,(i-1)*8,"Int")
                    NumPut(Round(py),buf,(i-1)*8+4,"Int")
                }
                DllCall("gdi32\Polyline","Ptr",dc,"Ptr",&buf,"Int",len)
                if (fraction<1)
                {
                    finishX := LLARS_StudioGraphX(g,fraction)
                    finishY := LLARS_StudioGraphY(g,series[len])
                    ; Distinguish real samples from idle. Acceleration, speed
                    ; and lateral displacement are never extended as data.
                    idleY := LLARS_StudioGraphY(g,key="d" || key="l" ? series[len] : 0)
                    first := Max(g.x,finishX+5)
                    n := Max(0,Ceil((g.x+g.w-first)/10))
                    Loop, %n%
                    {
                        dx := first+(A_Index-1)*10
                        LLARS_LabLine(dc,dx,idleY,Min(g.x+g.w,dx+5),idleY)
                    }
                    oldBrush := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",DllCall("gdi32\GetStockObject","Int",5,"Ptr"),"Ptr")
                    DllCall("gdi32\Ellipse","Ptr",dc,"Int",finishX-3,"Int",finishY-3,"Int",finishX+4,"Int",finishY+4)
                    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldBrush)
                }
                if (sample.correctionStart && IsObject(lab.exampleRun))
                {
                    turn := (sample.correctionStart-1)*fraction/(len-1)
                    if (turn>=g.low && turn<=g.high)
                    {
                        tx := LLARS_StudioGraphX(g,turn)
                        mark := LLARS_LabPen(dc,0x62DBFF,1)
                        Loop, % Ceil(g.h/8)
                        {
                            ty := g.y+(A_Index-1)*8
                            LLARS_LabLine(dc,tx,ty,tx,Min(g.y+g.h,ty+4))
                        }
                        LLARS_LabOff(dc,mark)
                    }
                }
                marker := g.percent ? Min(1,elapsed/sample.ms) : elapsed/current.ms
                if (marker>=g.low && marker<=g.high)
                {
                    markerX := LLARS_StudioGraphX(g,marker)
                    mark := LLARS_LabPen(dc,g.percent ? line.test.color : 0xEAD7C9,1)
                    LLARS_LabLine(dc,markerX,g.y,markerX,g.y+g.h)
                    LLARS_LabOff(dc,mark)
                }
            }
            LLARS_LabOff(dc,pen)
        }
        DllCall("gdi32\RestoreDC","Ptr",dc,"Int",saved)
    }
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldFont)
    DllCall("gdi32\DeleteObject","Ptr",font)
}

LLARS_StudioGraphHit(lab,x,y)
{
    if !IsObject(lab.graphRects)
        return ""
    for _,g in lab.graphRects
        if (x>=g.x && x<=g.x+g.w && y>=g.y && y<=g.y+g.h)
            return g
    return ""
}

LLARS_StudioGraphHover()
{
    global LLARS_Lab
    static was := ""
    lab := LLARS_Lab
    caption := ""
    if (IsObject(lab) && lab.valid && !IsObject(lab.chooser) && !IsObject(lab.tool) && !IsObject(lab.analysis) && !IsObject(lab.review) && !IsObject(lab.validation) && !LLARS_StudioDropdownOpen(lab))
    {
        hwnd := lab.wide ? lab.big : lab.canvas
        MouseGetPos,,,window,control,2
        if (control=hwnd && WinActive("ahk_id " . (lab.wide ? lab.wideHwnd : lab.hwnd)))
        {
            VarSetCapacity(pt,8,0)
            if (DllCall("GetCursorPos","Ptr",&pt) && DllCall("ScreenToClient","Ptr",hwnd,"Ptr",&pt))
            {
                x := NumGet(pt,0,"Int")
                y := NumGet(pt,4,"Int")
                g := LLARS_StudioGraphHit(lab,x,y)
                if IsObject(g)
                {
                    f := g.low+(g.high-g.low)*(x-g.x)/g.w
                    info := LLARS_StudioGraphInfo(g.key)
                    if (g.key="h")
                    {
                        bin := Min(10,Floor(f*10)+1)
                        caption := Format("{:.0f}–{:.0f} px/s",g.speedMax*(bin-1)/10,g.speedMax*bin/10)
                    }
                    else
                        caption := g.percent ? Round(f*100,1) . "%" : Round(f*g.duration) . " ms"
                    for _,line in g.source
                    {
                        sample := line.sample
                        position := g.percent ? f : f*g.duration/sample.ms
                        if (g.key="h")
                            val := LLARS_StudioGraphBins(sample,g.speedMax)[bin]
                        else if (position>1)
                        {
                            caption .= "`n" . line.test.name . ": completed (idle)"
                            continue
                        }
                        else
                        {
                            series := LLARS_StudioGraphSeries(sample,g.key)
                            index := 1+Round(position*(series.Length()-1))
                            val := series[index]
                        }
                        caption .= "`n" . line.test.name . ": " . Format("{:.2f}",val) . " " . info.unit
                    }
                }
            }
        }
    }
    if (caption!=was)
    {
        ToolTip, %caption%,,, 19
        was := caption
    }
}

LLARS_StudioGraphSeek(lab,x,y)
{
    g := LLARS_StudioGraphHit(lab,x,y)
    if !IsObject(g)
        return false
    if (g.key="h" || !g.source.Length())
        return true
    f := g.low+(g.high-g.low)*(x-g.x)/g.w
    duration := g.percent ? g.source[1].sample.ms : g.duration
    elapsed := Min(g.duration,Max(0,f*duration))
    run := LLARS_StudioDisplayRun(lab)
    if (g.active<run.rows.Length() && elapsed>=g.duration)
        elapsed := Max(0,g.duration-0.01)
    LLARS_LabTransport("pause")
    lab.pos := run.rows[g.active].start+elapsed
    LLARS_LabPaint()
    return true
}

; Run one matched group per timer turn, retaining only aggregate measurements.
LLARS_StudioBatchRun()
{
    global LLARS_Lab
    Critical
    state := LLARS_Lab.tool
    if (!IsObject(state) || state.kind!="batch")
        return
    if (state.running)
    {
        SetTimer, StudioBatchTick, Off
        LLARS_StudioBatchDone(state,"Stopped after " . (state.index-1) . " of " . state.groups.Length() . " groups.")
        return
    }
    GuiControlGet, distance, StudioTool:, StudioBatchDistances
    GuiControlGet, direction, StudioTool:, StudioBatchDirection
    GuiControlGet, count, StudioTool:, StudioBatchCount
    distances := distance=1 ? [75,150,300] : distance=2 ? [300,600,1200] : [75,150,300,600,1200]
    directions := direction="All three" ? ["Horizontal","Vertical","Diagonal"] : [direction]
    state.groups := []
    for _,d in directions
        for _,px in distances
            state.groups.Push({mode:d,count:count+0,reach:px . " px",pixels:px,seed:state.seed
                ,coords:[40,100,640,320],simW:state.simW,simH:state.simH})
    state.original := LLARS_MotionDecode(LLARS_MotionOriginal(),problem)
    state.index := 1
    state.errors := 0
    state.running := true
    Gui, StudioTool:Default
    LV_Delete()
    for _,id in ["StudioBatchDistances","StudioBatchDirection","StudioBatchCount"]
        GuiControl, StudioTool:Disable, %id%
    GuiControl, StudioTool:, StudioBatchRun, Stop batch
    GuiControl, StudioTool:, StudioBatchStatus, % "Running " . state.groups.Length() . " groups (" . state.groups.Length()*count . " paths per profile)..."
    SetTimer, StudioBatchTick, -25
}

LLARS_StudioBatchTick()
{
    global LLARS_Lab
    Critical
    SetBatchLines, -1
    state := LLARS_Lab.tool
    if (!IsObject(state) || state.kind!="batch" || !state.running)
        return
    s := state.groups[state.index]
    a := LLARS_StudioBuild(state.settings,s,why)
    b := IsObject(a) ? LLARS_StudioBuild(state.original,s,why) : ""
    am := LLARS_AnalysisMeasure(a)
    bm := LLARS_AnalysisMeasure(b)
    Gui, StudioTool:Default
    if (IsObject(am) && IsObject(bm))
        LV_Add("",s.mode . " / " . s.pixels,s.count,Round(am.meanMS,1),Round(bm.meanMS,1)
            ,LLARS_AnalysisDelta(am.meanMS,bm.meanMS,LLARS_AnalysisMatched(a,b)),Round(am.efficiency,2),Round(am.maxBend,2))
    else
    {
        state.errors++
        LV_Add("",s.mode . " / " . s.pixels,s.count,"Not valid","—","—","—","—")
        state.lastError := why
    }
    state.index++
    done := state.index>state.groups.Length()
    if (done)
        LLARS_StudioBatchDone(state,"Completed " . state.groups.Length() . " groups. " . state.errors . " invalid." . (state.errors ? " " . state.lastError : ""))
    else
    {
        GuiControl, StudioTool:, StudioBatchStatus, % "Completed " . (state.index-1) . " / " . state.groups.Length() . " groups. " . state.errors . " invalid."
        SetTimer, StudioBatchTick, -25
    }
}

LLARS_StudioBatchDone(state,message)
{
    state.running := false
    for _,id in ["StudioBatchDistances","StudioBatchDirection","StudioBatchCount"]
        GuiControl, StudioTool:Enable, %id%
    GuiControl, StudioTool:, StudioBatchRun, Run batch
    GuiControl, StudioTool:, StudioBatchStatus, %message%
}


; Prefix the metadata so INI parsing cannot strip the user's enclosing quotes.
LLARS_StudioReadDescription(name)
{
    global LLARS_Lab
    raw := LLARS_ConfigReadFile(LLARS_Lab.file,"NaturalClick Profile Descriptions",name,"")
    return SubStr(raw,1,2)="D:" ? SubStr(raw,3) : raw
}

LLARS_StudioWriteDescription(name,desc)
{
    return LLARS_LabWrite("NaturalClick Profile Descriptions",name,"D:" . desc)
}
