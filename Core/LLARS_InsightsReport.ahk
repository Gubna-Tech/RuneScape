LLARS_InsightsStamp(value)
{
    if (value = "")
        return "N/A"
    FormatTime, value, %value%, yyyy-MM-dd HH:mm:ss
    return value
}

LLARS_InsightsRows(s)
{
    rows := []
    for _, item in s.custom
        if IsObject(item) && item.Length()>=2
            rows.Push([item[1],item[2]])
    rows.Push(["Started",LLARS_InsightsStamp(s.started)]
        ,["Ended",LLARS_InsightsStamp(s.ended)],["Elapsed time",LLARS_InsightsDuration(s.elapsedMS)]
        ,["Paused time",LLARS_InsightsDuration(s.pausedMS)]
        ,["Time excluding pauses",LLARS_InsightsDuration(s.elapsedMS-s.pausedMS)])
    if (s.family = "RunCount")
    {
        if s.HasKey("primeMS")
            rows.Push(["Prime • loop #1",LLARS_InsightsCycleDuration(s.primeMS)],["Main loops completed",Max(0,s.cycles-1)])
        rows.Push(["Timing basis",LLARS_TimingBasis(s)],["Loop timing",s.timingMode],["Loops analyzed",LLARS_TimedLoops(s)],["Requested runs",s.requestedRuns],["Completed loops",s.cycles]
            ,[s.HasKey("primeMS") ? "Average Main loop" : "Average loop",LLARS_TimedLoops(s) ? LLARS_InsightsCycleDuration(s.cycleMS/LLARS_TimedLoops(s)) : "N/A"]
            ,["Shortest loop",LLARS_TimedLoops(s) ? LLARS_InsightsCycleDuration(s.minCycle) : "N/A"]
            ,["Longest loop",LLARS_TimedLoops(s) ? LLARS_InsightsCycleDuration(s.maxCycle) : "N/A"]
            ,["Random sleep chance at start",s.sleepOff ? "Off" : (StrLen(s.chance . "")=0 ? "N/A" : (s.archived && s.chance=0 ? "0% or off" : s.chance . "%"))]
            ,["Random sleeps scheduled",s.sleeps]
            ,["Sleep-to-loop ratio",s.cycles ? Format("{:.1f}",100*s.sleeps/s.cycles) . "%" : "N/A"]
            ,["Scheduled sleep time",LLARS_InsightsDuration(s.scheduledSleepMS)])
    }
    else if (s.requestedMS != "")
        rows.Push(["Requested duration",LLARS_InsightsDuration(s.requestedMS)])
    else
        rows.Push(["Requested duration","Until completion"])
    if (s.family != "RunCount" && s.sleeps)
        rows.Push(["Random sleeps scheduled",s.sleeps],["Scheduled sleep time",LLARS_InsightsDuration(s.scheduledSleepMS)])
    rows.Push(["Script type",s.scriptType!="" ? s.scriptType : s.family])
    rows.Push(["Warnings",s.warnings],["Errors",s.errors])
    return rows
}

; Closing an Insights view never changes a running script or its settings.
LLARS_InsightsClose()
{
    global LLARS_InsightsHwnd, LLARS_InsightsCyclesHwnd, LLARS_InsightsViewState, LLARS_StatsHwnd
    statsOwner := IsObject(LLARS_InsightsViewState) && LLARS_InsightsViewState.owner="PersonalStats"
    SetTimer, SIHoverTick, Off
    LLARS_TimelineClose()
    Gui, InsightsCycles:Destroy
    Gui, ScriptInsights:Destroy
    LLARS_InsightsHwnd := 0
    LLARS_InsightsCyclesHwnd := 0
    LLARS_InsightsViewState := ""
    if (statsOwner && LLARS_StatsHwnd && DllCall("IsWindow","Ptr",LLARS_StatsHwnd))
    {
        Gui, PersonalStats:-Disabled
        WinActivate, % "ahk_id " . LLARS_StatsHwnd
    }
}

; Automatic completion route: one presentation per finalized session.
LLARS_InsightsPresentLatest()
{
    global LLARS_InsightsLatest, LLARS_RUNNING
    s := LLARS_InsightsLatest
    if (LLARS_RUNNING || !IsObject(s) || s.presented || s.outcome!="Completed")
        return false
    s.presented := true
    if LLARS_InsightsOpen()
        return true
    s.presented := false
    return false
}

; The launcher supplies a read-only copy of a saved session.
LLARS_InsightsOpen(owner := "1", timingMode := "")
{
    global SIReport, SIView, SIHint, SIReportWindow, SIHead1, SIHead2, SIHead3, SIHead4
    global LLARS_InsightsLatest, LLARS_InsightsHwnd, LLARS_RUNNING, LLARS_InsightsViewState, SITiming
    if LLARS_RUNNING
        return false
    s := LLARS_InsightsLatest
    if !IsObject(s)
    {
        MsgBox, 262208, Script Insights, No finished session is available in this script window yet.
        return false
    }
    LLARS_InsightsClose()
    adjustable := LLARS_InsightsCanAdjust(s)
    if (timingMode="")
        timingMode := LLARS_InsightsDefaultTiming(s)
    previous := s.previous
    s := LLARS_InsightsTimingView(s,timingMode)
    if (IsObject(previous) && (s.timingMode="Elapsed time" || LLARS_InsightsCanAdjust(previous) || s.family!="RunCount"))
        s.previous := LLARS_InsightsTimingView(previous,s.timingMode)
    else
        s.previous := ""
    s.previousUnavailable := IsObject(previous) && !IsObject(s.previous)
    s.metrics := LLARS_InsightsProfile(s), s.baseline := LLARS_InsightsProfile(s.previous)
    s.owner := owner
    LLARS_InsightsViewState := s
    Gui, %owner%:+LastFound
    area := LLARS_DpiWorkArea(WinExist())
    w := Min(730,Max(560,area.logicalW-40))
    h := Min(760,Max(447,area.logicalH-66))
    loops := s.family="RunCount"
    sampled := s.samples.Length()
    prime := s.HasKey("primeMS")
    s.hoverRow := 0
    manual := s.archived && s.legacy && loops && (sampled || prime)
    chart := h>=680 && (sampled>1 || (!loops && (!s.archived || s.hasCounts) && (s.clicks || s.sends)))
    mode := loops ? "Run count" : (s.family="Timer" ? "Timed run" : "Until done")
    alert := s.errors || s.outcome="Error" ? "B91C1C" : (s.warnings || s.outcome!="Completed" ? "98530A" : "08734E")
    Gui, ScriptInsights:New, % "+Owner" . owner . " +OwnDialogs +AlwaysOnTop +HwndLLARS_InsightsHwnd", LLARS - Script Insights
    Gui, ScriptInsights:Margin, 0, 0
    LLARS_VisualPrepare("ScriptInsights")
    LLARS_VisualModalHeader("ScriptInsights",w,"Script Insights")
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s13 Bold c24324A"), Segoe UI
    Gui, ScriptInsights:Add, Text, % "x14 y84 w" . (w-28) . " h26 Center BackgroundTrans +0x4080", % s.title
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Bold c" . alert), Segoe UI
    Gui, ScriptInsights:Add, Text, % "x12 y112 w" . (w-24) . " h22 Center BackgroundTrans", % s.outcome . "   /   " . mode . "   /   Warnings " . s.warnings . "   /   Errors " . s.errors
    cards := [["Elapsed time",LLARS_InsightsDuration(s.elapsedMS)]]
    if loops
    {
        cards.Push(["Loops completed",s.cycles . " of " . s.requestedRuns])
        cards.Push([prime ? "Main loop average" : "Average loop",LLARS_TimedLoops(s) ? LLARS_InsightsCycleDuration(s.cycleMS/LLARS_TimedLoops(s)) : "—"])
    }
    else
        cards.Push(s.family="Timer" ? ["Requested time",LLARS_InsightsDuration(s.requestedMS)] : ["Excluding pauses",LLARS_InsightsDuration(s.elapsedMS-s.pausedMS)],["Paused",LLARS_InsightsDuration(s.pausedMS)])
    cardW := Floor((w-44)/3)
    for i, card in cards
    {
        x := 12+(i-1)*(cardW+10)
        LLARS_VisualCard("ScriptInsights",x,140,cardW,66)
        Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c526783"), Segoe UI
        Gui, ScriptInsights:Add, Text, % "x" . (x+3) . " y148 w" . (cardW-6) . " h21 Center BackgroundTrans", % card[1]
        size := cardW<155 || StrLen(card[2])>14 ? 11 : 14
        Gui, ScriptInsights:Font, % LLARS_ThemeFont("s" . size . " Bold c24324A"), Segoe UI
        Gui, ScriptInsights:Add, Text, % "x" . (x+3) . " y171 w" . (cardW-6) . " h28 Center BackgroundTrans", % card[2]
    }
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    extra := loops ? 32 : (h>=530 && w>=550 && (!s.archived || s.hasCounts) ? 26 : 0)
    if loops
    {
        modes := adjustable ? "Uninterrupted only|Active time|Elapsed time" : "Elapsed time"
        Gui, ScriptInsights:Add, DropDownList, x12 y212 w180 r3 vSITiming gSITimingChanged, %modes%
        GuiControl, ScriptInsights:ChooseString, SITiming, % s.timingMode
        excluded := (s.cycles-prime)-LLARS_TimedLoops(s)
        caption := adjustable ? LLARS_TimedLoops(s) . " of " . (s.cycles-prime) . (prime ? " Main loops" : " loops") . (excluded ? "   /   " . excluded . " excluded" : "   /   Paused " . LLARS_InsightsDuration(s.pausedMS)) : "Older record: loop pauses not tracked"
        if (w>=620 && (!s.archived || s.hasCounts))
            caption .= "`nClicks " . s.clicks . "   /   Sends " . s.sends . "   /   Pauses " . s.pauses . (excluded ? " (" . LLARS_InsightsDuration(s.pausedMS) . ")" : "")
        Gui, ScriptInsights:Font, % LLARS_ThemeFont("s9 Bold c526783"), Segoe UI
        Gui, ScriptInsights:Add, Text, % "x202 y212 w" . (w-214) . " h30 Right Wrap BackgroundTrans", %caption%
        Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    }
    else if extra
    {
        Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
        Gui, ScriptInsights:Add, Text, % "x12 y215 w" . (w-24) . " h22 Center BackgroundTrans", % "Mouse clicks   " . s.clicks . "      /      Keyboard sends   " . s.sends . "      /      Pauses   " . s.pauses
        Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    }
    if (h>=499)
    {
        highlight := sampled && w>=550 && !s.errors && !s.warnings && s.outcome="Completed" && s.reason=""
        if highlight
        {
            band := LLARS_LoopRange(s.samples)
            fast := "Fastest  #" . LLARS_InsightsLoopNumber(s,band.first) . "    " . LLARS_InsightsCycleDuration(band.low)
            slow := "Slowest  #" . LLARS_InsightsLoopNumber(s,band.last) . "    " . LLARS_InsightsCycleDuration(band.high)
            if (band.low=band.high)
                fast := (sampled=1 ? "Loop #" . LLARS_InsightsLoopNumber(s,1) . "    " : "Time    ") . LLARS_InsightsCycleDuration(band.low), slow := sampled=1 ? "One sample" : "All times equal"
            first := prime ? "Prime  #1    " . (StrLen(s.primeMS . "") ? LLARS_InsightsCycleDuration(s.primeMS) : "Excluded") : sampled . (sampled=1 ? " loop timed" : " loops timed")
            last := "Above 1.5× median    " . s.metrics.slow
            if (s.baseline.mean>0)
                last := (prime ? "Main avg vs prior  " : "Loop avg vs prior  ") . LLARS_InsightsChange(s.metrics.mean,s.baseline.mean)
            else if (sampled<2)
                last := "No comparison"
            line1 := [first,fast,slow]
            line2 := ["Median    " . LLARS_InsightsCycleDuration(s.metrics.median*1000),"Spread    " . LLARS_InsightsCycleDuration(band.high-band.low),last]
            Loop, 3
            {
                slot := A_Index, x := 12+(slot-1)*(cardW+10)
                Gui, ScriptInsights:Font, % LLARS_ThemeFont((w<655 ? "s10" : "s11") . " Bold c08734E"), Segoe UI
                Gui, ScriptInsights:Add, Text, % "x" . x . " y" . (212+extra) . " w" . cardW . " h22 Center BackgroundTrans +0x4080", % line1[slot]
                Gui, ScriptInsights:Font, % LLARS_ThemeFont((w<690 ? "s10" : "s11") . " Bold c24324A"), Segoe UI
                Gui, ScriptInsights:Add, Text, % "x" . x . " y" . (235+extra) . " w" . cardW . " h22 Center BackgroundTrans +0x4080", % line2[slot]
            }
        }
        else
        {
            Gui, ScriptInsights:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
            Gui, ScriptInsights:Add, Text, % "x16 y" . (213+extra) . " w" . (w-32) . " h44 Center Wrap BackgroundTrans", % LLARS_InsightsTakeaway(s)
        }
    }
    headingY := 264+extra
    s.reportTop := h<499 ? 212+extra : headingY, s.reportHeight := h, s.chartHwnd := 0
    if chart
    {
        chartH := Min(156,Max(108,h-535))
        Gui, ScriptInsights:Add, Picture, % "x12 y" . (296+extra) . " w" . (w-24) . " h" . chartH . " hwndsummaryCanvas" . (sampled>1 ? " gSIChartPick" : "")
        headingY := 270+extra+chartH
        s.chartHwnd := summaryCanvas
    }
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    headingY := h<499 ? 212+extra : headingY
    s.chartTop := headingY
    headingY := s.reportTop
    pages := s.archived ? "Performance||All measurements" : "Performance||Activity by minute|All measurements"
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, ScriptInsights:Add, Text, % "x12 y" . headingY . " w42 h25 +0x200 BackgroundTrans", View
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, ScriptInsights:Add, DropDownList, % "x56 y" . headingY . " w182 r3 vSIView gSIReportChanged", %pages%
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Bold c526783"), Segoe UI
    Gui, ScriptInsights:Add, Text, % "x248 y" . headingY . " w" . (w-263) . " h25 Right vSIHint BackgroundTrans +0x4280"
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Loop, 4
        Gui, ScriptInsights:Add, Text, % "Hidden x12 y" . (s.chartTop+32) . " w80 h21 BackgroundTrans +0x4080 vSIHead" . A_Index
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    listY := s.chartTop+55
    Gui, ScriptInsights:Add, ListView, % "x12 y" . listY . " w" . (w-24) . " h" . (h-94-listY) . " -Hdr -Multi -SortHdr vSIReport hwndSIReportWindow", Measure|This run
    note := s.archived ? "Saved run   /   " . LLARS_InsightsStamp(s.ended) . "   /   Minute activity is available only in the original session." : s.history="prune_failed" ? "Saved in Local AppData. Some older records could not be removed." : s.history="saved" ? "Saved locally. Reopen in Settings > Script setup > Script Insights." : (s.history="failed" ? "Could not save history. Review this result before closing the script." : "History is off. To save future runs, open Launcher > Settings > Script setup > Script Insights.")
    if s.previousUnavailable
        note := "Prior run lacks per-loop pause data. Choose Elapsed time to compare."
    if (loops && !adjustable && s.pausedMS>0)
        note := "Older record: only elapsed loop times are available. Recorded total pause time is shown separately."
    if manual
        note := "Legacy run   /   " . LLARS_InsightsStamp(s.ended) . (prime ? "   /   Prime separated for this view only" : "   /   Separate #1 only if it used Prime.")
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Norm c" . (s.history="failed" ? "B91C1C" : "526783")), Segoe UI
    Gui, ScriptInsights:Add, Text, % "x14 y" . (h-86) . " w" . (w-28) . " h41 Center Wrap BackgroundTrans", %note%
    Gui, ScriptInsights:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    y := h-43
    buttons := 3+(sampled>0)+manual
    bw := Min(150,Floor((w-24-10*(buttons-1))/buttons))
    x := Floor((w-buttons*bw-10*(buttons-1))/2)
    if manual
    {
        Gui, ScriptInsights:Add, Button, % "x" . x . " y" . y . " w" . bw . " h32 gSIPrimeReview", % prime ? "Include #1" : "Separate #1"
        x += bw+10
    }
    if sampled
    {
        Gui, ScriptInsights:Add, Button, % "x" . x . " y" . y . " w" . bw . " h32 gLLARS_InsightsCyclesOpen", Loop details
        x += bw+10
    }
    Gui, ScriptInsights:Add, Button, % "x" . x . " y" . y . " w" . bw . " h32 gSITimeline", Timeline
    x += bw+10
    Gui, ScriptInsights:Add, Button, % "x" . x . " y" . y . " w" . bw . " h32 gLLARS_InsightsHelp", Help
    Gui, ScriptInsights:Add, Button, % "x" . (x+bw+10) . " y" . y . " w" . bw . " h32 gLLARS_InsightsCloseLabel", Close
    LLARS_VisualAttachStudioPaint(LLARS_InsightsHwnd)
    LLARS_VisualStyleControls(LLARS_InsightsHwnd)
    if (owner="PersonalStats")
        Gui, PersonalStats:+Disabled
    Gui, ScriptInsights:Show, % "Center w" . w . " h" . h
    LLARS_VisualFinish("ScriptInsights")
    LLARS_InsightsReport()
    if chart
    {
        if (sampled>1)
        {
            LLARS_InsightsChart("ScriptInsights",summaryCanvas,s.samples,"",1+prime,0,s.loopNumbers,"",s.cycles)
            SetTimer, SIHoverTick, 65
        }
        else
            LLARS_InsightsActivityChart(s,summaryCanvas)
    }
    Gui, %owner%:Default
    return true
}

LLARS_InsightsChange(mean,previous)
{
    pct := Round(100*(mean/previous-1),2)
    return (pct>0 ? "+" : "") . Format("{:.2f}",pct=0 ? 0 : pct) . "%"
}

LLARS_InsightsTakeaway(s)
{
    if (s.timingMode="Uninterrupted only" && !LLARS_TimedLoops(s) && s.cycles>s.HasKey("primeMS"))
        return "All timed loops contained a pause. Select Active or Elapsed time."
    if (s.HasKey("primeMS") && !LLARS_TimedLoops(s) && s.outcome="Completed" && !s.errors && !s.warnings)
        return "Prime #1    " . (StrLen(s.primeMS . "") ? LLARS_InsightsCycleDuration(s.primeMS) : "Excluded") . "     /     No Main loops completed."
    if (s.archived && s.outcome!="Completed")
        return "Saved " . s.outcome . " session   /   " . LLARS_InsightsStamp(s.ended)
    if (s.reason!="")
        return s.reason
    if (s.errors || s.warnings)
        return "Check any warnings or error messages before starting another run."
    m := s.metrics, b := s.baseline
    if (m.slow>0)
        return m.slow . (m.slow=1 ? " loop" : " loops") . " above 1.5× median. See Loop details."
    if (m.HasKey("mean") && b.mean>0)
    {
        return "Average loop time vs previous run    " . LLARS_InsightsChange(m.mean,b.mean)
    }
    if (!s.archived && m.HasKey("clickRate") && b.clickRate>0)
        return "Clicks per unpaused minute went from " . Round(b.clickRate,1) . " to " . Round(m.clickRate,1) . "."
    if (s.family="RunCount")
    {
        if s.HasKey("primeMS")
            return "Prime #1    " . LLARS_InsightsCycleDuration(s.primeMS) . "     /     Main loops    " . LLARS_TimedLoops(s)
        if !s.cycles
            return "No loop finished, so there is no timing average for this run."
        if (s.cycles=1)
            return "Run at least two loops to compare times. All timing views include configured waits."
        return "Loop range   " . LLARS_InsightsCycleDuration(s.minCycle) . " – " . LLARS_InsightsCycleDuration(s.maxCycle)
    }
    if s.archived
        return "Unpaused time   " . LLARS_InsightsDuration(s.elapsedMS-s.pausedMS) . "     /     Paused   " . Round(s.metrics.pauseShare+0,1) . "%"
    if (s.custom.Length()>3)
        return "See All measurements for script counters. Check the game to confirm the results."
    if (s.clicks && s.elapsedMS>=60000 && m.HasKey("clickRate"))
        return Round(m.clickRate,1) . " clicks per active minute     /     " . Round(m.pauseShare,1) . "% paused"
    if (s.pausedMS>0)
        return "Excluding recorded pauses, the session lasted " . LLARS_InsightsDuration(s.elapsedMS-s.pausedMS) . ". This still includes waits."
    return s.family="Timer" ? "Elapsed time includes waits and can differ from the requested duration." : "The script reached its finish condition. Elapsed time includes waits."
}

LLARS_InsightsColumns(hwnd,share)
{
    VarSetCapacity(rect,16,0)
    DllCall("GetClientRect","Ptr",hwnd,"Ptr",&rect)
    width := NumGet(rect,8,"Int")-4
    first := Floor(width*share)
    DllCall("SendMessageW","Ptr",hwnd,"UInt",0x101E,"Ptr",0,"Ptr",first)
    second := Floor(width*0.36)
    DllCall("SendMessageW","Ptr",hwnd,"UInt",0x101E,"Ptr",1,"Ptr",second)
    DllCall("SendMessageW","Ptr",hwnd,"UInt",0x101E,"Ptr",2,"Ptr",width-first-second)
}

LLARS_InsightsOpenCycles(focusRow := 0)
{
    global LLARS_InsightsViewState, LLARS_InsightsHwnd, LLARS_InsightsCyclesHwnd, LLARS_InsightsCyclesCanvas
    s := LLARS_InsightsViewState
    if (!IsObject(s) || !s.samples.Length() || !LLARS_InsightsHwnd)
        return
    Gui, InsightsCycles:Destroy
    area := LLARS_DpiWorkArea(LLARS_InsightsHwnd)
    w := Min(740,Max(330,area.logicalW-40))
    h := Min(650,Max(370,area.logicalH-72))
    Gui, InsightsCycles:New, % "+Owner" . LLARS_InsightsHwnd . " +OwnDialogs +AlwaysOnTop +HwndLLARS_InsightsCyclesHwnd", LLARS - Loop details
    Gui, InsightsCycles:Margin, 0, 0
    LLARS_VisualPrepare("InsightsCycles")
    LLARS_VisualModalHeader("InsightsCycles",w,"Loop details")
    Gui, InsightsCycles:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    shift := s.HasKey("primeMS")
    guide := s.timingMode . (shift ? "    •    Prime #1: " . LLARS_InsightsCycleDuration(s.primeMS) : "") . "    •    Configured waits included"
    Gui, InsightsCycles:Add, Text, % "x14 y82 w" . (w-28) . " h43 Center Wrap BackgroundTrans", % guide . "`nSelect a row or click the chart to focus."
    global SILoopList
    chartH := Min(225,Floor((h-166)*0.49))
    Gui, InsightsCycles:Add, Picture, % "x12 y128 w" . (w-24) . " h" . chartH . " hwndLLARS_InsightsCyclesCanvas gSIDetailPick"
    Gui, InsightsCycles:Add, ListView, % "x12 y" . (136+chartH) . " w" . (w-24) . " h" . (h-185-chartH) . " -Multi -SortHdr AltSubmit vSILoopList gSIInspectLoop hwndloopList", Loop|Duration|Paused / vs median
    Gui, InsightsCycles:Default
    for i, duration in s.samples
        LV_Add("",LLARS_InsightsLoopNumber(s,i),LLARS_InsightsDuration(duration,true,false,3),(StrLen(s.viewPauses[i] . "") ? LLARS_InsightsDuration(s.viewPauses[i],true,false,3) : "Unknown") . "  /  " . (s.metrics.median>0 ? Format("{:.2f}",duration/(1000*s.metrics.median)) . "×" : "—"))
    Gui, InsightsCycles:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, InsightsCycles:Add, Button, % "x" . Floor((w-272)/2) . " y" . (h-38) . " w130 h29 gSIAllLoops", All loops
    Gui, InsightsCycles:Add, Button, % "x" . Floor((w+12)/2) . " y" . (h-38) . " w130 h29 gLLARS_InsightsCyclesClose Default", Close
    LLARS_VisualAttachStudioPaint(LLARS_InsightsCyclesHwnd)
    LLARS_VisualStyleControls(LLARS_InsightsCyclesHwnd)
    Gui, InsightsCycles:Show, % "Center w" . w . " h" . h
    LLARS_VisualFinish("InsightsCycles")
    LLARS_InsightsColumns(loopList,0.16)
    if focusRow
        LV_Modify(focusRow,"Select Focus Vis")
    LLARS_InspectLoop(focusRow)
    Gui, ScriptInsights:Default
}

LLARS_InsightsProfile(s)
{
    if !IsObject(s)
        return {}
    active := s.elapsedMS-s.pausedMS
    m := {elapsed:s.elapsedMS/1000,active:active/1000,paused:s.pausedMS/1000,errors:s.errors,warnings:s.warnings}
    if s.elapsedMS
        m.pauseShare := 100*s.pausedMS/s.elapsedMS
    for _,item in s.custom
    {
        if (item[1]="Mouse clicks")
            m.clicks := item[2]
        if (item[1]="Keyboard sends")
            m.sends := item[2]
    }
    if (active>=1000)
    {
        if m.HasKey("clicks")
            m.clickRate := m.clicks*60000/active
        if m.HasKey("sends")
            m.keyRate := m.sends*60000/active
    }
    if (s.family="Timer" && StrLen(s.requestedMS . ""))
        m.timerDiff := (s.elapsedMS-s.requestedMS)/1000
    if (s.family="RunCount" && s.cycles)
    {
        m.analyzed := LLARS_TimedLoops(s)
        nTimed := LLARS_TimedLoops(s)
        if s.HasKey("primeMS")
        {
            if StrLen(s.primeMS . "")
                m.prime := s.primeMS/1000
            m.mainCount := s.cycles-1
        }
        if nTimed
            m.mean := s.cycleMS/nTimed/1000
        m.loops := s.cycles
        if active
            m.pace := s.cycles*3600000/active
        if m.HasKey("clicks")
            m.perLoop := m.clicks/s.cycles
        n := s.samples.Length()
        if n
        {
            stats := LLARS_LoopStats(s.samples)
            m.median := stats.median/1000
            m.slowest := s.maxCycle/1000, m.fastest := s.minCycle/1000, m.spread := (s.maxCycle-s.minCycle)/1000
            if (n>=10)
                m.p90 := stats.p90/1000
            m.slow := 0
            for i,ms in s.samples
                if (m.median>0 && ms>1500*m.median)
                    m.slow++
        }
    }
    return m
}

LLARS_InsightsTimeMetric(key)
{
    static fields := {prime:1,mean:1,fastest:1,spread:1,median:1,p90:1,slowest:1,active:1,timerDiff:1,elapsed:1,paused:1}
    return fields.HasKey(key)
}

LLARS_InsightsValue(m,key)
{
    if !m.HasKey(key)
        return "—"
    if LLARS_InsightsTimeMetric(key)
        return LLARS_InsightsCycleDuration(m[key]*1000)
    if (key="analyzed" || key="mainCount" || key="clicks" || key="sends" || key="loops" || key="slow" || key="errors" || key="warnings")
        return Round(m[key])
    return Format("{:.2f}",m[key])
}

LLARS_InsightsReport()
{
    global LLARS_InsightsViewState, LLARS_InsightsHwnd, SIReport, SIView, SIHint, SIReportWindow
    s := LLARS_InsightsViewState
    if (!LLARS_InsightsHwnd || !IsObject(s))
        return
    Gui, ScriptInsights:Default
    Gui, ScriptInsights:ListView, SIReport
    GuiControlGet, page, ScriptInsights:, SIView
    showChart := s.chartHwnd && page="Performance"
    top := showChart ? s.chartTop : s.reportTop
    Loop, 4
        GuiControl, ScriptInsights:Hide, % "SIHead" . A_Index
    if (s.chartHwnd && !showChart)
        GuiControl, ScriptInsights:Hide, % s.chartHwnd
    LLARS_DpiGuiMove("ScriptInsights","SIReport","y" . (top+55) . " h" . (s.reportHeight-top-149))
    if showChart
        GuiControl, ScriptInsights:Show, % s.chartHwnd
    GuiControl, ScriptInsights:-Redraw, SIReport
    LV_Delete()
    Loop, % LV_GetCount("Column")
        LV_DeleteCol(1)
    m := s.metrics, b := s.baseline
    if (page="All measurements")
    {
        headers := ["Measurement","Value"], widths := [54,46]
        hint := "Session totals and selected loop timing"
    }
    else if (page="Activity by minute")
    {
        headers := ["Time from start","Clicks","Key sends","Loops"], widths := [37,19,24,20]
        hint := "Elapsed minutes include pauses. Last row can be partial."
    }
    else
    {
        compare := IsObject(s.previous)
        headers := compare ? ["Measure","This run","Previous","Change"] : ["Measure","This run"]
        widths := compare ? [36,21,21,22] : [60,40]
        hint := s.samples.Length()>1 ? "Hover for times    ·    Click to inspect" : "Session performance"
        if compare
        {
            FormatTime, stamp, % s.previous.ended, MMM d yyyy   HH:mm
            hint := "Prior run   " . stamp
            if b.HasKey("mean")
                hint .= "     /     " . (s.HasKey("primeMS") ? "Main avg   " : "Loop avg   ") . LLARS_InsightsCycleDuration(b.mean*1000)
        }
    }
    VarSetCapacity(rc,16,0)
    SIReportHwndLocal := SIReportWindow
    DllCall("GetClientRect","Ptr",SIReportHwndLocal,"Ptr",&rc)
    width := NumGet(rc,8,"Int")-32
    for i,label in headers
        LV_InsertCol(i,"",label)
    if (page="All measurements")
    {
        for _,row in LLARS_InsightsRows(s)
            LV_Add("",row[1],row[2])
    }
    else if (page="Activity by minute")
    {
        Loop, % Min(1440,Max(1,Floor(s.elapsedMS/60000)+(Mod(s.elapsedMS,60000)>0),(s.minutes.Length() ? s.minutes.Length() : 0)))
        {
            j := A_Index, v := s.minutes.HasKey(j) ? s.minutes[j] : {clicks:0,sends:0,loops:0}
            LV_Add("",LLARS_InsightsDuration((j-1)*60000) . " – " . LLARS_InsightsDuration(j*60000),v.clicks+0,v.sends+0,s.family="RunCount" ? v.loops+0 : "—")
        }
        if (s.elapsedMS>86400000)
            hint := "First 24 hours only"
    }
    else
    {
        items := [["analyzed","Loops analyzed"],["prime","Prime #1"],["mainCount","Main loops completed"],["mean",s.HasKey("primeMS") ? "Main average" : "Average loop"],["fastest","Fastest loop"],["spread","Spread"],["median","Median loop"],["slow","Over 1.5× median"],["p90","90th percentile"],["slowest","Slowest loop"],["pace","Loops / active hour"],["perLoop","Clicks / loop"],["clickRate","Clicks / active min"],["keyRate","Key sends / active min"],["active","Unpaused time"],["pauseShare","Paused (%)"],["timerDiff","Elapsed − target"],["loops","Completed loops"],["clicks","Mouse clicks"],["sends","Keyboard sends"],["elapsed","Elapsed"],["paused","Paused"],["warnings","Warnings"],["errors","Errors"]]
        for _,entry in items
        {
            key := entry[1]
            if !m.HasKey(key)
                continue
            delta := "—"
            if b.HasKey(key)
            {
                diff := m[key]-b[key]
                if LLARS_InsightsTimeMetric(key)
                    delta := LLARS_InsightsCycleDuration(diff*1000,true)
                else
                {
                    delta := Round(diff,2)
                    if (delta>0)
                        delta := "+" . delta
                }
            }
            if compare
                LV_Add("",entry[2],LLARS_InsightsValue(m,key),LLARS_InsightsValue(b,key),delta)
            else
                LV_Add("",entry[2],LLARS_InsightsValue(m,key))
        }
    }
    px := 0
    for i,share in widths
    {
        cell := Floor(width*share/100), control := "SIHead" . i
        DllCall("SendMessageW","Ptr",SIReportHwndLocal,"UInt",0x101E,"Ptr",i-1,"Ptr",cell)
        LLARS_DpiGuiMove("ScriptInsights",control,"x" . (18+Round(px*96/A_ScreenDPI)) . " y" . (top+32) . " w" . Max(20,Floor(cell*96/A_ScreenDPI)-4))
        GuiControl, ScriptInsights:, %control%, % headers[i]
        GuiControl, ScriptInsights:Show, %control%
        px += cell
    }
    s.hint := hint, s.hoverRow := 0, s.canHover := showChart && s.samples.Length()>1
    GuiControl, ScriptInsights:, SIHint, %hint%
    GuiControl, ScriptInsights:+Redraw, SIReport
    DllCall("RedrawWindow","Ptr",LLARS_InsightsHwnd,"Ptr",0,"Ptr",0,"UInt",0x185)
}


LLARS_InsightsActivityChart(s,hwnd)
{
    b := LLARS_ReportBitmap(hwnd)
    if !IsObject(b)
        return
    k := A_ScreenDPI/96, p := b.p, dc := b.dc
    bars := [], count := s.archived ? 1 : Min(1440,Max(1,Ceil(s.elapsedMS/60000),(s.minutes.Length() ? s.minutes.Length() : 0)))
    group := Ceil(count/36)
    peak := 1
    Loop, %count%
    {
        i := Ceil(A_Index/group)
        if !bars.HasKey(i)
            bars[i] := {c:0,k:0}
        if (!s.archived && s.minutes.HasKey(A_Index))
        {
            bars[i].c += s.minutes[A_Index].clicks
            bars[i].k += s.minutes[A_Index].sends
        }
        peak := Max(peak,bars[i].c,bars[i].k)
    }
    if (count=1)
    {
        rows := [["Mouse clicks",s.clicks],["Key sends",s.sends],["Completed loops",s.cycles]]
        if (s.family!="RunCount")
            rows.Pop()
        peak := Max(1,s.clicks,s.sends,s.cycles)
        for i,row in rows
        {
            h := b.h/rows.Length(), y := (i-1)*h
            LLARS_ReportText(dc,12*k,y,132*k,h,row[1])
            LLARS_ReportRect(dc,152*k,y+h*0.36,b.w-246*k,h*0.28,LLARS_ThemeBlend(p.panel,p.text,0.1))
            if row[2]
                LLARS_ReportRect(dc,152*k,y+h*0.36,(b.w-246*k)*row[2]/peak,h*0.28,p.accent)
            LLARS_ReportText(dc,b.w-89*k,y,77*k,h,row[2],0x26)
        }
    }
    else
    {
        step := (b.w-32*k)/bars.Length(), height := b.h-52*k
        secondary := LLARS_ThemeDistance(p.text,p.accent)>2500 ? p.text : LLARS_ThemeSemantic("warning",p)
        LLARS_ReportText(dc,12*k,0,b.w-24*k,22*k,"Clicks (left)    /    Key sends (right)      •      Peak " . peak . " per " . group . " min")
        for i,pair in bars
        {
            x := 16*k+(i-1)*step
            for j,v in [pair.c,pair.k]
            {
                barH := Max(1,Round(height*v/peak))
                if v
                    LLARS_ReportRect(dc,x+step*(j=1 ? 0.1 : 0.52),b.h-24*k-barH,Max(1,step*0.38),barH,j=1 ? p.accent : secondary)
            }
        }
        LLARS_ReportLine(dc,12*k,b.h-24*k,b.w-12*k,b.h-24*k,p.muted)
        LLARS_ReportText(dc,12*k,b.h-23*k,b.w-24*k,21*k,"Start")
        LLARS_ReportText(dc,12*k,b.h-23*k,b.w-24*k,21*k,"Up to " . LLARS_InsightsDuration(count*60000) . "  •  Last interval may be partial",0x26)
    }
    LLARS_ReportPresent("ScriptInsights",hwnd,b)
}

SITimingChanged:
GuiControlGet, chosenTiming, ScriptInsights:, SITiming
if (IsObject(LLARS_InsightsViewState) && chosenTiming!=LLARS_InsightsViewState.timingMode)
    LLARS_InsightsOpen(LLARS_InsightsViewState.owner,chosenTiming)
return

SIReportChanged:
LLARS_InsightsReport()
return

LLARS_InsightsHelp:
LLARS_HelpFromInsights("script-insights","ScriptInsights")
return

ScriptInsightsGuiClose:
ScriptInsightsGuiEscape:
LLARS_InsightsCloseLabel:
LLARS_InsightsClose()
return

LLARS_InsightsCyclesOpen:
LLARS_InsightsOpenCycles()
return

InsightsCyclesGuiClose:
InsightsCyclesGuiEscape:
LLARS_InsightsCyclesClose:
Gui, InsightsCycles:Destroy
LLARS_InsightsCyclesHwnd := 0
return

SIInspectLoop:
if (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick" || (A_GuiEvent="I" && InStr(ErrorLevel,"S",true)))
    LLARS_InspectLoop(A_EventInfo)
return

SIAllLoops:
Gui, InsightsCycles:Default
LV_Modify(0,"-Select")
LLARS_InspectLoop(0)
return

LLARS_InspectLoop(row)
{
    global LLARS_InsightsViewState, LLARS_InsightsCyclesCanvas, LLARS_InsightsCyclesHwnd
    if !LLARS_InsightsCyclesHwnd
        return
    s := LLARS_InsightsViewState, a := s.samples, shift := s.HasKey("primeMS")
    if (!row || !a.HasKey(row))
    {
        s.detailStart := 1, s.detailCount := a.Length(), s.detailNumbers := s.loopNumbers
        s.detailFirst := 1+shift, s.detailLast := s.cycles
        return LLARS_InsightsChart("InsightsCycles",LLARS_InsightsCyclesCanvas,a,"",1+shift,0,s.loopNumbers,"",s.cycles)
    }
    start := Max(1,Min(row-10,a.Length()-20))
    subset := [], numbers := []
    Loop, % Min(21,a.Length())
    {
        subset.Push(a[start+A_Index-1])
        numbers.Push(LLARS_InsightsLoopNumber(s,start+A_Index-1))
    }
    s.detailStart := start, s.detailCount := subset.Length(), s.detailNumbers := numbers
    s.detailFirst := numbers[1], s.detailLast := numbers[numbers.Length()]
    LLARS_InsightsChart("InsightsCycles",LLARS_InsightsCyclesCanvas,subset,"",start+shift,row+shift,numbers)
}

SIPrimeReview:
if IsFunc("LLARS_HistoryPrimeView")
    Func("LLARS_HistoryPrimeView").Call()
return

SIHoverTick:
LLARS_InsightsHover()
return

SIChartPick:
LLARS_InsightsPick(false)
return

SIDetailPick:
LLARS_InsightsPick(true)
return

LLARS_InsightsPoint(hwnd,n,numbers:="",first:=1,last:=0)
{
    if (!hwnd || !n)
        return 0
    VarSetCapacity(pt,8,0), VarSetCapacity(rc,16,0)
    if (!DllCall("GetCursorPos","Ptr",&pt) || DllCall("WindowFromPoint","Int64",NumGet(pt,0,"Int64"),"Ptr")!=hwnd)
        return 0
    if (!DllCall("ScreenToClient","Ptr",hwnd,"Ptr",&pt) || !DllCall("GetClientRect","Ptr",hwnd,"Ptr",&rc))
        return 0
    k := A_ScreenDPI/96.0, x := NumGet(pt,0,"Int"), y := NumGet(pt,4,"Int")
    left := Round(76*k), right := NumGet(rc,8,"Int")-16*k
    if (x<left-4*k || x>right+4*k || right<=left || y<22*k || y>NumGet(rc,12,"Int")-19*k)
        return 0
    last := last ? last : first+n-1
    tolerance := Max(0.5,4*Max(0,last-first)/(right-left))
    return LLARS_InsightsPlotIndex(numbers,n,(x-left)/(right-left),first,last,tolerance)
}

LLARS_InsightsHover()
{
    global LLARS_InsightsViewState, LLARS_InsightsHwnd
    s := LLARS_InsightsViewState
    if (!LLARS_InsightsHwnd || !IsObject(s) || !s.canHover)
        return
    row := LLARS_InsightsPoint(s.chartHwnd,s.samples.Length(),s.loopNumbers,1+s.HasKey("primeMS"),s.cycles)
    if (row=s.hoverRow)
        return
    s.hoverRow := row, hint := s.hint
    if row
    {
        seconds := s.samples[row]/1000, diff := seconds-s.metrics.median
        hint := "Loop #" . LLARS_InsightsLoopNumber(s,row) . "    " . LLARS_InsightsDuration(s.samples[row],true,false,3) . "     /     " . LLARS_InsightsDuration(diff*1000,true,true,3) . " vs median"
    }
    GuiControl, ScriptInsights:, SIHint, %hint%
}

LLARS_InsightsPick(detail)
{
    global LLARS_InsightsViewState, LLARS_InsightsCyclesCanvas
    s := LLARS_InsightsViewState
    if !IsObject(s)
        return
    if !detail
    {
        row := LLARS_InsightsPoint(s.chartHwnd,s.samples.Length(),s.loopNumbers,1+s.HasKey("primeMS"),s.cycles)
        if row
            LLARS_InsightsOpenCycles(row)
        return
    }
    row := LLARS_InsightsPoint(LLARS_InsightsCyclesCanvas,s.detailCount,s.detailNumbers,s.detailFirst,s.detailLast)
    if !row
        return
    row += s.detailStart-1
    Gui, InsightsCycles:Default
    LV_Modify(row,"Select Focus Vis")
    LLARS_InspectLoop(row)
}

SITimeline:
LLARS_TimelineOpen()
return

#Include %A_LineFile%\..\LLARS_InsightsTimelineUI.ahk
