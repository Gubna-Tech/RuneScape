; Read-only statistics derived from completed preview paths.
LLARS_AnalysisTurns(points)
{
    turns := 0
    lastX := 0
    lastY := 0
    lastLength := 0
    if (!IsObject(points) || points.Length()<2)
        return 0
    Loop, % points.Length()-1
    {
        i := A_Index
        x := points[i+1].x-points[i].x
        y := points[i+1].y-points[i].y
        length := Sqrt(x*x+y*y)
        if (length=0)
            continue
        ; Count changes of at least 30 degrees between nonzero step vectors.
        if (lastLength>0 && (lastX*x+lastY*y)<=0.8660254037844386*lastLength*length)
            turns++
        lastX := x
        lastY := y
        lastLength := length
    }
    return turns
}

LLARS_AnalysisMeasure(test)
{
    if (!IsObject(test) || !IsObject(test.paths) || !test.paths.Length() || test.paths.Length()!=test.count)
        return ""
    count := test.paths.Length()
    sumMS := 0
    sumLength := 0
    sumDirect := 0
    sumTurns := 0
    returns := 0
    eligible := 0
    selected := 0
    peakReturn := 0
    minMS := test.paths[1].ms
    maxMS := 0
    maxV := 0
    maxA := 0
    maxBend := 0
    for _, path in test.paths
    {
        if (!IsObject(path.pts) || path.pts.Length()<2 || path.ms<=0 || path.length<0 || path.distance<0)
            return ""
        sumMS += path.ms
        sumLength += path.length
        sumDirect += path.distance
        sumTurns += LLARS_AnalysisTurns(path.pts)
        returns += path.overshoot
        eligible += path.eligible
        selected += path.selected
        peakReturn := Max(peakReturn,path.extent)
        minMS := Min(minMS,path.ms)
        maxMS := Max(maxMS,path.ms)
        maxV := Max(maxV,path.maxV)
        maxA := Max(maxA,path.maxA)
        maxBend := Max(maxBend,path.peak)
    }
    meanMS := sumMS/count
    squared := 0
    for _, path in test.paths
        squared += (path.ms-meanMS)**2
    return {meanMS:meanMS,minMS:minMS,maxMS:maxMS,peakSpeed:maxV
        , meanSpeed:1000*sumLength/sumMS,efficiency:sumLength>0 ? Min(100,100*sumDirect/sumLength) : ""
        , maxBend:maxBend,timingCV:100*Sqrt(squared/count)/meanMS,peakAccel:maxA,meanTurns:sumTurns/count,returns:returns,eligible:eligible,skipped:selected-returns,returnRate:eligible ? 100*returns/eligible : "",peakReturn:peakReturn}
}

; Pairwise statistics require matching test seeds and actual ordered endpoints.
LLARS_AnalysisMatched(a,b)
{
    if (!IsObject(a) || !IsObject(b) || a.seed="" || b.seed="" || a.seed!=b.seed || a.count!=b.count || a.mode!=b.mode || a.simW!=b.simW || a.simH!=b.simH)
        return false
    if (a.paths.Length()!=b.paths.Length())
        return false
    for i, path in a.paths
    {
        other := b.paths[i]
        Loop, 4
            if (path.coords[A_Index]!=other.coords[A_Index])
                return false
    }
    return true
}

LLARS_AnalysisFields()
{
    return [{key:"meanMS",name:"Average travel time",unit:" ms",digits:1}
        , {key:"minMS",name:"Minimum travel time",unit:" ms",digits:1}
        , {key:"maxMS",name:"Maximum travel time",unit:" ms",digits:1}
        , {key:"peakSpeed",name:"Peak speed",unit:" px/s",digits:1}
        , {key:"meanSpeed",name:"Average speed",unit:" px/s",digits:1}
        , {key:"efficiency",name:"Path efficiency",unit:"%",digits:2}
        , {key:"maxBend",name:"Maximum deviation",unit:" px",digits:2}
        , {key:"timingCV",name:"Timing variation (CV)",unit:"%",digits:2}
        , {key:"peakAccel",name:"Peak acceleration",unit:" px/s²",digits:1}
        , {key:"meanTurns",name:"Direction changes (avg.)",unit:"",digits:1}
        , {key:"eligible",name:"Eligible reaches",unit:"",digits:0}
        , {key:"returns",name:"Overshoot returns",unit:"",digits:0}
        , {key:"returnRate",name:"Overshoot returns / eligible",unit:"%",digits:1}
        , {key:"skipped",name:"Selected but skipped",unit:"",digits:0}
        , {key:"peakReturn",name:"Largest forward overshoot",unit:" px",digits:2}]
}

LLARS_AnalysisValue(value,field)
{
    if (value="")
        return "N/A"
    return Format("{:." . field.digits . "f}",value) . field.unit
}

LLARS_AnalysisDelta(value,reference,matched)
{
    if (!matched || value="" || reference="" || reference=0)
        return "N/A"
    delta := 100*(value-reference)/reference
    if (Abs(delta)<0.05)
        delta := 0
    return (delta>0 ? "+" : "") . Format("{:.1f}",delta) . "%"
}

LLARS_StudioAnalysisOpen()
{
    global LLARS_Lab, StudioAnalyzeSelected, StudioAnalyzeReference
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || IsObject(lab.chooser) || IsObject(lab.analysis) || IsObject(lab.tool) || IsObject(lab.review) || IsObject(lab.validation))
        return
    if (!lab.valid || !IsObject(lab.run))
        return LLARS_LabNote("Generate a valid preview before opening Analysis.")
    LLARS_LabTransport("pause")
    owner := lab.wide ? lab.wideHwnd : lab.hwnd
    ownerGui := lab.wide ? "LabWide" : "Motion"
    choices := ""
    referenceChoices := "None"
    original := 1
    state := {owner:owner,ownerGui:ownerGui,tests:[],metrics:[]}
    for i, test in lab.run.layers
    {
        metrics := LLARS_AnalysisMeasure(test)
        if !IsObject(metrics)
            return LLARS_LabNote("Analysis requires complete preview paths.")
        state.tests.Push(test)
        state.metrics.Push(metrics)
        label := i . ". " . test.name
        choices .= (i=1 ? "" : "|") . label
        referenceChoices .= "|" . label
        if (test.name="LLARS Original")
            original := i+1
    }
    if (original=1 && state.tests.Length()>1)
        original := 3
    lab.analysis := state
    Gui, StudioAnalysis:New, % "+Owner" . owner . " +OwnDialogs +AlwaysOnTop -DPIScale +HwndanalysisHwnd", Movement Studio - Analysis
    state.hwnd := analysisHwnd
    LLARS_VisualPrepare("StudioAnalysis")
    Gui, StudioAnalysis:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualBanner("StudioAnalysis",840,73)
    Gui, StudioAnalysis:Font, % LLARS_ThemeFont("s" . Max(8,Round(1440/A_ScreenDPI)) . " Bold cFFFFFF"), Segoe UI
    Gui, StudioAnalysis:Add, Text, x12 y8 w816 h28 Center BackgroundTrans, LLARS
    Gui, StudioAnalysis:Font, % LLARS_ThemeFont("s" . Max(7,Round(1056/A_ScreenDPI)) . " Bold cDCE7F4"), Segoe UI
    Gui, StudioAnalysis:Add, Text, x12 y39 w816 h25 Center BackgroundTrans, Movement analysis
    body := Max(6,Round(1152/A_ScreenDPI))
    Gui, StudioAnalysis:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
    Gui, StudioAnalysis:Add, Text, x20 y86 w380 h21, Selected test
    Gui, StudioAnalysis:Add, Text, x432 y86 w388 h21, Reference
    Gui, StudioAnalysis:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
    Gui, StudioAnalysis:Add, DropDownList, x20 y109 w388 r8 AltSubmit Choose1 vStudioAnalyzeSelected gStudioAnalysisChange, %choices%
    Gui, StudioAnalysis:Add, DropDownList, x432 y109 w388 r8 AltSubmit vStudioAnalyzeReference gStudioAnalysisChange, %referenceChoices%
    GuiControl, StudioAnalysis:Choose, StudioAnalyzeReference, %original%
    Gui, StudioAnalysis:Add, Text, x20 y145 w800 h59 +Wrap hwndconditionText,
    state.conditionText := conditionText
    Gui, StudioAnalysis:Add, ListView, x20 y210 w800 h255 Grid -Multi NoSortHdr hwndmetricsList, Measurement|Selected|Reference|Difference
    state.list := metricsList
    Gui, StudioAnalysis:Font, % LLARS_ThemeFont("s" . Max(6,Round(1056/A_ScreenDPI)) . " Norm c52667B"), Segoe UI
    Gui, StudioAnalysis:Add, Text, x20 y477 w800 h66 +Wrap, Timing variation is the coefficient of variation; turns count direction changes of 30° or more between nonzero sample steps. Speed and acceleration use preview estimates. Difference = (selected - reference) / reference.
    Gui, StudioAnalysis:Font, % LLARS_ThemeFont("s" . body . " Bold c24324A"), Segoe UI
    Gui, StudioAnalysis:Add, Button, x676 y550 w144 h36 gStudioAnalysisClose, Close
    LLARS_StudioAnalysisRefresh()
    Gui, %ownerGui%:+Disabled
    LLARS_VisualAttachStudioPaint(analysisHwnd)
    LLARS_VisualStyleControls(analysisHwnd)
    Gui, StudioAnalysis:Show, w840 h600 Center
    LLARS_VisualFinish("StudioAnalysis")
    WinActivate, % "ahk_id " . analysisHwnd
}

LLARS_StudioAnalysisRefresh()
{
    global LLARS_Lab
    state := LLARS_Lab.analysis
    if (!IsObject(state) || !state.list)
        return
    GuiControlGet, selected, StudioAnalysis:, StudioAnalyzeSelected
    GuiControlGet, reference, StudioAnalysis:, StudioAnalyzeReference
    reference--
    if (selected<1 || selected>state.tests.Length())
        return
    a := state.tests[selected]
    am := state.metrics[selected]
    hasRef := reference>=1 && reference<=state.tests.Length()
    b := hasRef ? state.tests[reference] : ""
    bm := hasRef ? state.metrics[reference] : ""
    matched := hasRef && LLARS_AnalysisMatched(a,b)
    summary := a.count . " " . a.mode . " paths  |  Seed " . a.seed . (a.simW ? "  |  " . a.simW . " × " . a.simH . " px" : "")
    if (hasRef)
        summary .= matched ? "  |  Matched conditions" : "  |  Reference uses different conditions; differences omitted."
    else
        summary .= "  |  No reference selected."
    GuiControl, StudioAnalysis:, % state.conditionText, %summary%
    Gui, StudioAnalysis:Default
    LV_Delete()
    for _, info in LLARS_AnalysisFields()
    {
        key := info.key
        LV_Add("",info.name,LLARS_AnalysisValue(am[key],info),hasRef ? LLARS_AnalysisValue(bm[key],info) : "—"
            , hasRef ? LLARS_AnalysisDelta(am[key],bm[key],matched) : "—")
    }
    for i,w in [270,176,176,150]
        LV_ModifyCol(i,w)
}

LLARS_StudioAnalysisClose()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (!IsObject(lab) || !IsObject(lab.analysis))
        return
    state := lab.analysis
    Gui, StudioAnalysis:Destroy
    LLARS_VisualPruneButtonRegistry()
    lab.analysis := ""
    if DllCall("user32\IsWindow","Ptr",state.owner)
    {
        ownerGui := state.ownerGui
        Gui, %ownerGui%:-Disabled
        WinActivate, % "ahk_id " . state.owner
    }
}
