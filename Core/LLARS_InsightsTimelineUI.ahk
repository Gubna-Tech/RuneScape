LLARS_TimelineOpen()
{
    global LLARS_InsightsLatest, LLARS_InsightsHwnd, LLARS_TimelineHwnd, LLARS_TimelineState, LLARS_TimelineCanvas
    global TLTitle, TLCoverage, TLCategory, TLLoop, TLRange, TLEvents, TLDetail, TLExport, TLZoomIn, TLZoomOut, TLLeft, TLRight, TLFit
    s := LLARS_InsightsLatest
    if !IsObject(s) || !LLARS_InsightsHwnd
        return
    if (LLARS_TimelineHwnd && DllCall("IsWindow","Ptr",LLARS_TimelineHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_TimelineHwnd
        return
    }
    LLARS_TimelineState := {Session:s,Indices:[],Selected:0,Start:0,Span:Max(1,s.elapsedMS),Busy:false,Rows:{}}
    Gui, InsightsTimeline:New, % "+Owner" . LLARS_InsightsHwnd . " +OwnDialogs +AlwaysOnTop +HwndLLARS_TimelineHwnd", LLARS - Run Timeline
    LLARS_VisualPrepare("InsightsTimeline")
    LLARS_VisualModalHeader("InsightsTimeline",940,"Run Timeline")
    Gui, InsightsTimeline:Font, % LLARS_ThemeFont("s15 Bold"), Segoe UI
    Gui, InsightsTimeline:Add, Text, x16 y81 w908 h30 Center BackgroundTrans, % s.title . "  /  " . s.outcome
    for i,card in [["Elapsed",LLARS_InsightsDuration(s.elapsedMS,true)],["Active",LLARS_InsightsDuration(s.elapsedMS-s.pausedMS,true)],["Paused",LLARS_InsightsDuration(s.pausedMS,true)],["Completed loops",s.family="RunCount" ? s.cycles : "N/A"]]
    {
        x := 16+(i-1)*230, tx := x+6
        LLARS_VisualCard("InsightsTimeline",x,116,218,64)
        Gui, InsightsTimeline:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
        Gui, InsightsTimeline:Add, Text, x%tx% y122 w206 h20 Center BackgroundTrans, % card[1]
        Gui, InsightsTimeline:Font, % LLARS_ThemeFont("s15 Bold"), Segoe UI
        Gui, InsightsTimeline:Add, Text, x%tx% y144 w206 h29 Center BackgroundTrans, % card[2]
    }
    Gui, InsightsTimeline:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, InsightsTimeline:Add, Text, x16 y187 w908 h39 +Wrap BackgroundTrans vTLCoverage
    Gui, InsightsTimeline:Add, Text, x16 y233 w82 h22 BackgroundTrans, Event type
    Gui, InsightsTimeline:Add, DropDownList, x103 y227 w162 vTLCategory gTLFilter, All events||Session|Loops|Pauses|Waits|Movement|Input|Verification|Recovery|Diagnostics
    Gui, InsightsTimeline:Add, Text, x279 y233 w80 h22 BackgroundTrans, Loop #
    Gui, InsightsTimeline:Add, Edit, x353 y227 w81 h27 Number Limit7 vTLLoop gTLFilter
    Gui, InsightsTimeline:Add, Button, x448 y225 w92 h31 gTLFit vTLFit, Fit
    Gui, InsightsTimeline:Add, Button, x546 y225 w89 h31 gTLZoomIn vTLZoomIn, Zoom +
    Gui, InsightsTimeline:Add, Button, x641 y225 w89 h31 gTLZoomOut vTLZoomOut, Zoom -
    Gui, InsightsTimeline:Add, Button, x736 y225 w89 h31 gTLLeft vTLLeft, Earlier
    Gui, InsightsTimeline:Add, Button, x831 y225 w93 h31 gTLRight vTLRight, Later
    Gui, InsightsTimeline:Add, Text, x16 y260 w908 h24 Center BackgroundTrans vTLRange
    Gui, InsightsTimeline:Add, Picture, x16 y287 w908 h265 hwndLLARS_TimelineCanvas gTLChartPick
    Gui, InsightsTimeline:Add, ListView, x16 y561 w908 h168 -Multi NoSortHdr vTLEvents gTLSelect, At elapsed time|Loop|Event|Details|ID
    Gui, InsightsTimeline:Add, Text, x16 y734 w908 h41 +Wrap BackgroundTrans vTLDetail
    Gui, InsightsTimeline:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, InsightsTimeline:Add, Button, x16 y782 w215 h35 gTLExport vTLExport, Export visible events
    Gui, InsightsTimeline:Add, Button, x247 y782 w215 h35 gTLTimeBudget, Time breakdown
    Gui, InsightsTimeline:Add, Button, x478 y782 w215 h35 gTLHelp, How to use
    Gui, InsightsTimeline:Add, Button, x709 y782 w215 h35 gTLClose Default, Return to Insights
    Gui, ScriptInsights:+Disabled
    LLARS_VisualAttachStudioPaint(LLARS_TimelineHwnd)
    LLARS_VisualStyleControls(LLARS_TimelineHwnd)
    Gui, InsightsTimeline:Show, w940 h830 Center
    LLARS_VisualFinish("InsightsTimeline")
    LLARS_TimelineRefresh()
}

LLARS_TimelineClose()
{
    global LLARS_TimelineHwnd, LLARS_TimelineState, LLARS_TimelineCanvas
    LLARS_TimelineBudgetClose()
    SetTimer, TLFilterTimer, Off
    if LLARS_TimelineHwnd
    {
        Gui, InsightsTimeline:Destroy
        Gui, ScriptInsights:-Disabled
    }
    LLARS_TimelineHwnd := 0, LLARS_TimelineCanvas := 0, LLARS_TimelineState := ""
    LLARS_VisualPruneButtonRegistry()
}

LLARS_TimelineSpan(e)
{
    return InStr("|L|Q|V|Z|C|H|M|I|J|K|","|" . e.kind . "|") ? Min(e.at,e.value) : 0
}

LLARS_TimelineFilter(s,category,loop,lo,hi)
{
    indices := [], kinds := LLARS_TimelineKinds()
    if IsObject(s.timeline)
        for i,e in s.timeline
        {
            if (category!="All events" && kinds[e.kind][2]!=category)
                continue
            if (loop!="" && e.loop!=loop+0)
                continue
            if (e.at>=lo && e.at-LLARS_TimelineSpan(e)<=hi)
                indices.Push(i)
        }
    return indices
}

LLARS_TimelineRefresh()
{
    global LLARS_TimelineState
    state := LLARS_TimelineState
    if !IsObject(state)
        return
    s := state.Session, state.Busy := true, state.Selected := 0
    GuiControlGet, category, InsightsTimeline:, TLCategory
    GuiControlGet, loop, InsightsTimeline:, TLLoop
    hi := Min(s.elapsedMS,state.Start+state.Span)
    state.Indices := LLARS_TimelineFilter(s,category,loop,state.Start,hi)
    state.Rows := {}
    has := IsObject(s.timeline)
    coverage := has ? s.timeline.Length() . " recorded events" . (s.timelineDropped ? " · " . s.timelineDropped . " omitted (capture or storage limit)" : "") . ". Bars can overlap; they are not additive."
        : (s.timelineInvalid ? "This record has an unreadable timeline extension. Its original summary remains available." : "This run has no recorded timeline. New runs record events; older runs retain their original summary.")
    GuiControl, InsightsTimeline:, TLCoverage, %coverage%
    GuiControl, InsightsTimeline:, TLRange, % LLARS_InsightsDuration(state.Start,true) . "  —  " . LLARS_InsightsDuration(hi,true) . " elapsed   /   " . state.Indices.Length() . " matching events   /   Blank loop = all"
    Gui, InsightsTimeline:Default
    Gui, InsightsTimeline:ListView, TLEvents
    LV_Delete()
    kinds := LLARS_TimelineKinds()
    for _,i in state.Indices
    {
        e := s.timeline[i]
        number := e.loop ? (e.loop=1 && s.HasKey("primeMS") ? "1 (Prime)" : e.loop) : "-"
        row := LV_Add("",LLARS_InsightsDuration(e.at,true),number,kinds[e.kind][1],LLARS_TimelineDetail(e,s),i)
        state.Rows[i] := row
    }
    LV_ModifyCol(1,125), LV_ModifyCol(2,85), LV_ModifyCol(3,215), LV_ModifyCol(4,455), LV_ModifyCol(5,0)
    Gui, 1:Default
    state.Busy := false
    GuiControl, InsightsTimeline:, TLDetail, % state.Indices.Length() ? "Select an event or its marker for details. The timeline uses elapsed time, including pauses." : "No events match this view."
    for _,control in ["TLZoomIn","TLZoomOut","TLLeft","TLRight","TLFit","TLCategory","TLLoop","TLExport"]
    {
        enabled := has && (control!="TLExport" || state.Indices.Length())
        command := "InsightsTimeline:" . (enabled ? "Enable" : "Disable")
        GuiControl, %command%, %control%
    }
    LLARS_TimelineDraw()
}

LLARS_TimelineLane(kind)
{
    static lanes := {Session:1,Loops:2,Pauses:3,Waits:4,Movement:5,Input:6,Verification:7,Recovery:8,Diagnostics:9}
    return lanes[LLARS_TimelineKinds()[kind][2]]
}

LLARS_TimelineDraw()
{
    global LLARS_TimelineState, LLARS_TimelineCanvas
    state := LLARS_TimelineState
    if !IsObject(state) || !LLARS_TimelineCanvas
        return
    b := LLARS_ReportBitmap(LLARS_TimelineCanvas)
    if !IsObject(b)
        return
    p := b.p, k := A_ScreenDPI/96.0, left := Round(95*k), right := b.w-Round(16*k)
    top := Round(8*k), bottom := b.h-Round(26*k), rowH := (bottom-top)/9
    span := Max(1,state.Span), lo := state.Start, hi := lo+span
    line := LLARS_ThemeBlend(p.panel,p.muted,0.28)
    state.Plot := {Left:left,Right:right,Top:top,Bottom:bottom,RowH:rowH}
    for i,name in ["Session","Loops","Pauses","Waits","Movement","Input","Verification","Recovery","Diagnostics"]
    {
        y := top+(i-1)*rowH
        LLARS_ReportRect(b.dc,left,y,right-left,rowH-1,LLARS_ThemeBlend(p.panel,p.surface,Mod(i,2) ? 0.6 : 0.2))
        LLARS_ReportText(b.dc,5,y,left-9,rowH,name)
    }
    Loop, 5
    {
        x := left+(A_Index-1)*(right-left)/4
        LLARS_ReportLine(b.dc,x,top,x,bottom,line)
        t := Min(state.Session.elapsedMS,lo+span*(A_Index-1)/4)
        label := LLARS_InsightsDuration(t,true)
        w := Round(118*k), tx := Max(left,Min(right-w,x-w/2))
        LLARS_ReportText(b.dc,tx,bottom,w,b.h-bottom,label,A_Index=1 ? 0x8024 : A_Index=5 ? 0x8026 : 0x8025)
    }
    for _,i in state.Indices
    {
        e := state.Session.timeline[i], lane := LLARS_TimelineLane(e.kind)
        y := top+(lane-0.5)*rowH, x := left+(right-left)*Max(0,Min(1,(e.at-lo)/span))
        begin := left+(right-left)*Max(0,Min(1,(e.at-LLARS_TimelineSpan(e)-lo)/span))
        color := e.kind="E" || e.kind="D" ? LLARS_ThemeSetupStatus("Invalid") : (lane=3 ? p.muted : p.accent)
        if (begin<x)
            LLARS_ReportRect(b.dc,begin,y-rowH*0.25,Max(1,x-begin),rowH*0.5,LLARS_ThemeBlend(p.panel,color,0.55))
        LLARS_ReportLine(b.dc,x,y-rowH*0.32,x,y+rowH*0.32,color,Max(2,Round(2*k)))
        if (i=state.Selected)
        {
            LLARS_ReportLine(b.dc,x,top,x,bottom,p.text,Max(1,Round(k)))
            LLARS_ReportRect(b.dc,x-3*k,y-3*k,6*k,6*k,p.text)
        }
    }
    LLARS_ReportPresent("InsightsTimeline",LLARS_TimelineCanvas,b)
}

LLARS_TimelineSelect(index)
{
    global LLARS_TimelineState
    state := LLARS_TimelineState
    if !IsObject(state) || !state.Rows.HasKey(index) || state.Busy || state.Selected=index
        return
    state.Selected := index
    e := state.Session.timeline[index], kind := LLARS_TimelineKinds()[e.kind][1]
    note := LLARS_InsightsDuration(e.at,true) . " elapsed   /   " . (e.loop ? "Loop " . e.loop . "   /   " : "") . kind . "`n" . LLARS_TimelineDetail(e,state.Session)
    GuiControl, InsightsTimeline:, TLDetail, %note%
    LLARS_TimelineDraw()
}

LLARS_TimelineMove(action)
{
    global LLARS_TimelineState
    state := LLARS_TimelineState
    if !IsObject(state) || !IsObject(state.Session.timeline)
        return
    total := Max(1,state.Session.elapsedMS), center := state.Start+state.Span/2
    if state.Selected
        center := state.Session.timeline[state.Selected].at
    if (action="fit")
        state.Start := 0, state.Span := total
    else if (action="left" || action="right")
        state.Start += (action="left" ? -1 : 1)*state.Span*0.75
    else
    {
        state.Span := Min(total,Max(Min(1000,total),state.Span*(action="in" ? 0.5 : 2)))
        state.Start := center-state.Span/2
    }
    state.Start := Round(Max(0,Min(total-state.Span,state.Start)))
    LLARS_TimelineRefresh()
}

TLFilter:
SetTimer, TLFilterTimer, -150
return
TLFilterTimer:
LLARS_TimelineRefresh()
return
TLFit:
LLARS_TimelineMove("fit")
return
TLZoomIn:
LLARS_TimelineMove("in")
return
TLZoomOut:
LLARS_TimelineMove("out")
return
TLLeft:
LLARS_TimelineMove("left")
return
TLRight:
LLARS_TimelineMove("right")
return
TLSelect:
if IsObject(LLARS_TimelineState) && !LLARS_TimelineState.Busy && (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick")
{
    Gui, InsightsTimeline:Default
    Gui, InsightsTimeline:ListView, TLEvents
    row := LV_GetNext()
    if row
    {
        LV_GetText(index,row,5)
        LLARS_TimelineSelect(index+0)
    }
}
return

TLChartPick:
if !IsObject(LLARS_TimelineState) || !IsObject(LLARS_TimelineState.Plot)
    return
state := LLARS_TimelineState, plot := state.Plot
VarSetCapacity(pt,8,0)
if (!DllCall("GetCursorPos","Ptr",&pt) || !DllCall("ScreenToClient","Ptr",LLARS_TimelineCanvas,"Ptr",&pt))
    return
x := NumGet(pt,0,"Int"), y := NumGet(pt,4,"Int")
if (x<plot.Left || x>plot.Right || y<plot.Top || y>=plot.Bottom || plot.Right<=plot.Left)
    return
lane := 1+Floor((y-plot.Top)/plot.RowH), best := 0, distance := 1e30
at := state.Start+state.Span*(x-plot.Left)/(plot.Right-plot.Left)
for _,i in state.Indices
{
    e := state.Session.timeline[i]
    if (LLARS_TimelineLane(e.kind)!=lane)
        continue
    d := at<e.at-LLARS_TimelineSpan(e) ? e.at-LLARS_TimelineSpan(e)-at : (at>e.at ? at-e.at : 0)
    if (d<distance || (d=distance && best && Abs(e.at-at)<Abs(state.Session.timeline[best].at-at)))
        best := i, distance := d
}
if best
{
    Gui, InsightsTimeline:Default
    Gui, InsightsTimeline:ListView, TLEvents
    LV_Modify(state.Rows[best],"Select Focus Vis")
    LLARS_TimelineSelect(best)
}
return

TLExport:
if !IsObject(LLARS_TimelineState) || !LLARS_TimelineState.Indices.Length()
    return
Gui, InsightsTimeline:+OwnDialogs
FileSelectFile, dest, S16, LLARS Timeline.csv, Export visible timeline events, CSV (*.csv)
if (ErrorLevel || dest="")
    return
if !RegExMatch(dest,"i)\.csv$")
    dest .= ".csv"
if FileExist(dest)
{
    MsgBox, 262180, Export timeline, A file already exists. Replace it?
    IfMsgBox, No
        return
}
if !LLARS_WriteTextAtomic(dest,LLARS_TimelineCSV(LLARS_TimelineState.Session,LLARS_TimelineState.Indices),"UTF-8",true)
    MsgBox, 262192, Export timeline, The selected file could not be saved.
return
TLHelp:
LLARS_HelpFromInsights("run-timeline","InsightsTimeline")
return
TLClose:
InsightsTimelineGuiClose:
InsightsTimelineGuiEscape:
LLARS_TimelineClose()
return

LLARS_TimelineBudget(s, lo, hi)
{
    lo := Max(0,Min(s.elapsedMS,lo)), hi := Max(lo,Min(s.elapsedMS,hi))
    budget := {Total:hi-lo,Pause:0,Wait:0,Move:0,Input:0,Verify:0,Recover:0,Other:hi-lo,Coverage:false,InputCoverage:false}
    if !IsObject(s.timeline)
        return budget
    budget.Coverage := s.timeline.Length()>0
    events := "", lanes := {C:"Pause",H:"Pause",V:"Wait",Z:"Wait",M:"Move",I:"Input",J:"Verify",K:"Recover"}
    order := ["Pause","Wait","Recover","Verify","Move","Input"]
    counts := {Pause:0,Wait:0,Recover:0,Verify:0,Move:0,Input:0}
    for _,e in s.timeline
    {
        if !lanes.HasKey(e.kind)
            continue
        lane := lanes[e.kind]
        if InStr("|M|I|J|K|","|" . e.kind . "|")
            budget.InputCoverage := true
        a := Max(lo,e.at-LLARS_TimelineSpan(e)), b := Min(hi,e.at)
        if (b<=a)
            continue
        events .= Format("{:018.0f}",a) . "|" . lane . "|1`n" . Format("{:018.0f}",b) . "|" . lane . "|-1`n"
    }
    Sort, events
    last := lo
    Loop, Parse, events, `n, `r
    {
        if (A_LoopField="")
            continue
        f := StrSplit(A_LoopField,"|"), at := f[1]+0
        for _,lane in order
            if counts[lane]>0
            {
                budget[lane] += at-last
                break
            }
        counts[f[2]] += f[3]+0
        last := at
    }
    budget.Other := Max(0,budget.Total-budget.Pause-budget.Wait-budget.Move-budget.Input-budget.Verify-budget.Recover)
    return budget
}

LLARS_TimelineLoopWindow(s,number)
{
    if (!IsObject(s) || !IsObject(s.timeline) || number<1)
        return ""
    for _,e in s.timeline
        if (e.kind="L" && e.loop=number)
            return {Start:e.at-LLARS_TimelineSpan(e),End:e.at}
    return ""
}

LLARS_TimelineBudgetText(s, budget)
{
    if !budget.Coverage
        return "No recorded timeline available. Elapsed time: " . LLARS_InsightsDuration(budget.Total,true)
    text := "Elapsed interval: " . LLARS_InsightsDuration(budget.Total,true)
        . "`r`nRecorded paused: " . LLARS_InsightsDuration(budget.Pause,true)
        . "`r`nRecorded waits outside pauses: " . LLARS_InsightsDuration(budget.Wait,true)
        . "`r`nCursor recovery: " . (budget.InputCoverage ? LLARS_InsightsDuration(budget.Recover,true) : "Not recorded")
        . "`r`nVerification: " . (budget.InputCoverage ? LLARS_InsightsDuration(budget.Verify,true) : "Not recorded")
        . "`r`nMovement: " . (budget.InputCoverage ? LLARS_InsightsDuration(budget.Move,true) : "Not recorded")
        . "`r`nInput actions: " . (budget.InputCoverage ? LLARS_InsightsDuration(budget.Input,true) : "Not recorded")
        . "`r`nOther / unclassified: " . LLARS_InsightsDuration(budget.Other,true)
    if s.timelineDropped
        text .= "`r`n" . s.timelineDropped . " omitted events. Observed durations are lower bounds."
    return text
}
LLARS_TimelineBudgetOpen()
{
    global LLARS_TimelineState, LLARS_TimelineHwnd, LLARS_TimelineBudgetHwnd, LLARS_InsightsLatest
    if !IsObject(LLARS_TimelineState)
        return
    state := LLARS_TimelineState, s := state.Session
    lo := state.Start, hi := Min(s.elapsedMS,lo+state.Span)
    current := LLARS_TimelineBudget(s,lo,hi), full := LLARS_TimelineBudget(s,0,s.elapsedMS)
    old := LLARS_InsightsLatest.previous
    GuiControlGet, number, InsightsTimeline:, TLLoop
    if (number="" && state.Selected && IsObject(s.timeline))
        number := s.timeline[state.Selected].loop
    loop := LLARS_TimelineLoopWindow(s,number+0), oldLoop := LLARS_TimelineLoopWindow(old,number+0)
    if (IsObject(loop) && IsObject(oldLoop) && s.HasKey("primeMS")!=old.HasKey("primeMS"))
        oldLoop := ""
    currentTitle := IsObject(loop) ? "Completed loop #" . number : "Whole current session"
    if IsObject(loop)
        full := LLARS_TimelineBudget(s,loop.Start,loop.End)
    prior := IsObject(old) ? LLARS_TimelineBudgetText(old,LLARS_TimelineBudget(old,IsObject(oldLoop)?oldLoop.Start:0,IsObject(oldLoop)?oldLoop.End:old.elapsedMS)) : "No earlier matching saved completion."
    priorTitle := IsObject(old) ? (IsObject(oldLoop) ? "Earlier loop #" . number : "Earlier whole session") . "  ·  " . LLARS_InsightsStamp(old.ended) : "Earlier completion"
    if (IsObject(loop) && !IsObject(oldLoop))
        priorTitle := "No equivalent recorded loop", prior := "The earlier session lacks a matching completed loop with the same Prime/Main layout."
    if (number+0>0 && !IsObject(loop))
    {
        currentTitle := "No completed loop #" . number . " recorded"
        priorTitle := "Loop comparison unavailable"
        prior := "This session has no recorded completion for the selected loop. The current card shows the whole session instead."
    }
    LLARS_TimelineBudgetClose()
    Gui, TimelineBudget:New, % "+Owner" . LLARS_TimelineHwnd . " +AlwaysOnTop +OwnDialogs +HwndLLARS_TimelineBudgetHwnd", LLARS - Time Breakdown
    LLARS_VisualPrepare("TimelineBudget")
    LLARS_VisualModalHeader("TimelineBudget",850,"Time Breakdown")
    Gui, TimelineBudget:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, TimelineBudget:Add, Text, x16 y83 w818 h29 BackgroundTrans, % s.title . "  /  Where the recorded time went"
    LLARS_VisualCard("TimelineBudget",16,120,818,213)
    Gui, TimelineBudget:Add, Text, x30 y130 w790 h26 BackgroundTrans, % "Visible interval: " . LLARS_InsightsDuration(lo,true) . " to " . LLARS_InsightsDuration(hi,true)
    Gui, TimelineBudget:Font, % LLARS_ThemeFont("s11 Norm"), Segoe UI
    Gui, TimelineBudget:Add, Text, x30 y161 w790 h164 +Wrap BackgroundTrans, % LLARS_TimelineBudgetText(s,current)
    LLARS_VisualCard("TimelineBudget",16,343,404,248)
    LLARS_VisualCard("TimelineBudget",430,343,404,248)
    Gui, TimelineBudget:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, TimelineBudget:Add, Text, x30 y355 w376 h46 +Wrap BackgroundTrans, %currentTitle%
    Gui, TimelineBudget:Add, Text, x444 y355 w376 h46 +Wrap BackgroundTrans, %priorTitle%
    Gui, TimelineBudget:Font, % LLARS_ThemeFont("s11 Norm"), Segoe UI
    Gui, TimelineBudget:Add, Text, x30 y407 w376 h174 +Wrap BackgroundTrans, % LLARS_TimelineBudgetText(s,full)
    Gui, TimelineBudget:Add, Text, x444 y407 w376 h174 +Wrap BackgroundTrans, %prior%
    Gui, TimelineBudget:Add, Text, x16 y601 w818 h94 +Wrap BackgroundTrans, Pauses take precedence, followed by waits, recovery, verification, movement and input. Other is unclassified time. Filter by a loop number or select a loop event to compare completed loops at the same ordinal. Only observed durations are counted; not proof of game input. Omitted events and older records limit attribution. The upper card always describes the visible interval.
    Gui, TimelineBudget:Add, Button, x315 y703 w220 h36 gTLBudgetClose Default, Close
    Gui, InsightsTimeline:+Disabled
    Gui, TimelineBudget:Show, w850 h753 Center
    LLARS_VisualFinish("TimelineBudget")
}
LLARS_TimelineBudgetClose()
{
    global LLARS_TimelineBudgetHwnd, LLARS_TimelineHwnd
    if LLARS_TimelineBudgetHwnd
    {
        Gui, TimelineBudget:Destroy
        if LLARS_TimelineHwnd
            Gui, InsightsTimeline:-Disabled
        LLARS_TimelineBudgetHwnd := 0
    }
}
TLTimeBudget:
LLARS_TimelineBudgetOpen()
return
TLBudgetClose:
TimelineBudgetGuiClose:
TimelineBudgetGuiEscape:
LLARS_TimelineBudgetClose()
return
