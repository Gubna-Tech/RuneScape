LLARS_HistoryOpen(root)
{
    global LLARS_HistoryState, LLARS_HistoryHwnd, LLARS_HistoryList, LLARS_HistoryChartHwnd
    global LLARS_HistorySearch, LLARS_HistoryOutcome, LLARS_HistoryEnabled, LLARS_HistoryRetention, LLARS_HistoryReadout, LLARS_HistoryStatus
    global LLARS_StatsHwnd
    if (LLARS_StatsHwnd && DllCall("IsWindow","Ptr",LLARS_StatsHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_StatsHwnd
        return
    }
    if (LLARS_HistoryHwnd && DllCall("IsWindow","Ptr",LLARS_HistoryHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_HistoryHwnd
        return
    }
    settings := LLARS_HistoryConfig(root)
    Gui, InsightsHistory:Destroy
    Gui, 1:+LastFound
    work := LLARS_DpiWorkArea(WinExist())
    winH := Max(476,Min(600,work.logicalH-52))
    plotH := Max(98,Min(140,winH-430))
    plotY := winH-59-plotH
    actionY := winH-46
    LLARS_HistoryState := {root:root,visible:[],compact:winH<570,actionY:actionY}
    Gui, InsightsHistory:New, +Owner1 +OwnDialogs +AlwaysOnTop +HwndLLARS_HistoryHwnd, LLARS - Script Insights
    Gui, InsightsHistory:Margin, 0, 0
    LLARS_VisualPrepare("InsightsHistory")
    LLARS_VisualModalHeader("InsightsHistory",880,"Script Insights")
    global IHOpen, IHMode, IHNote, IHFolder, IHGuide, IHSteps, IHFilter, IHCompare, IHRefresh, IHCSV, IHJSON, IHRemove, IHClear, IHSave, IHExample, IHTiming
    Gui, InsightsHistory:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
    Gui, InsightsHistory:Add, Text, x16 y94 w118 h26 vIHMode BackgroundTrans
    Gui, InsightsHistory:Add, Button, x142 y87 w132 h32 gIHToggle vLLARS_HistoryEnabled, Turn history off
    Gui, InsightsHistory:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, InsightsHistory:Add, Text, x285 y94 w70 h24 BackgroundTrans, Retain
    Gui, InsightsHistory:Add, DropDownList, x355 y89 w75 vLLARS_HistoryRetention gIHChanged, 25|50|100|200|500|1000|All
    GuiControl, InsightsHistory:ChooseString, LLARS_HistoryRetention, % settings.limit
    Gui, InsightsHistory:Add, Button, x438 y87 w91 h32 vIHSave Disabled gLLARS_HistoryApply, Save limit
    Gui, InsightsHistory:Add, Button, x537 y87 w105 h32 vIHFolder gLLARS_HistoryFolder, Open folder
    Gui, InsightsHistory:Add, Button, x650 y87 w119 h32 gIHImport, Import history
    Gui, InsightsHistory:Add, Button, x777 y87 w91 h32 gIHHelp, Help
    Gui, InsightsHistory:Add, Text, x16 y128 w672 h24 vIHNote BackgroundTrans
    Gui, InsightsHistory:Add, Button, x700 y122 w168 h30 gIHStatistics, Personal Statistics
    LLARS_VisualDivider("InsightsHistory",14,154,852)
    Gui, InsightsHistory:Font, % LLARS_ThemeFont("s15 Bold c24324A"), Segoe UI
    Gui, InsightsHistory:Add, Text, Hidden x24 y166 w820 h33 vIHGuide BackgroundTrans, How long does each loop take?
    Gui, InsightsHistory:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    guideH := plotY-237, exampleY := plotY-30, listH := plotY-235, statusY := plotY-25
    Gui, InsightsHistory:Add, Text, Hidden x24 y201 w825 h%guideH% vIHSteps BackgroundTrans
    Gui, InsightsHistory:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, InsightsHistory:Add, Text, Hidden x24 y%exampleY% w825 h27 vIHExample BackgroundTrans, Example only   /   Six loops from a sample run
    Gui, InsightsHistory:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, InsightsHistory:Add, Text, x16 y169 w155 h23 vIHFilter BackgroundTrans, Script name or date
    Gui, InsightsHistory:Add, Edit, x173 y164 w210 h28 vLLARS_HistorySearch gLLARS_HistoryFilter
    Gui, InsightsHistory:Add, DropDownList, x395 y164 w165 vLLARS_HistoryOutcome gLLARS_HistoryFilter, All outcomes||Completed|Interrupted|Error|Stopped
    Gui, InsightsHistory:Add, Button, x570 y164 w108 h28 vIHRefresh gLLARS_HistoryReload, Refresh
    Gui, InsightsHistory:Add, Button, x688 y164 w180 h28 vIHCompare gIHCompareNow, Compare with older
    Gui, InsightsHistory:Add, ListView, x12 y203 w856 h%listH% vLLARS_HistoryList gLLARS_HistorySelect AltSubmit -SortHdr, Script|Finished (local)|Outcome|Elapsed time|Loops
    Gui, InsightsHistory:Add, Text, x14 y%statusY% w645 h22 +0x4000 vLLARS_HistoryStatus BackgroundTrans
    Gui, InsightsHistory:Add, DropDownList, x669 y%statusY% w199 r3 vIHTiming gIHTimingChanged, Uninterrupted only||Active time|Elapsed time
    Gui, InsightsHistory:Add, Picture, x12 y%plotY% w487 h%plotH% hwndLLARS_HistoryChartHwnd
    Gui, InsightsHistory:Add, Edit, x510 y%plotY% w358 h%plotH% vLLARS_HistoryReadout ReadOnly +Wrap +VScroll
    Gui, InsightsHistory:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, InsightsHistory:Add, Button, x12 y%actionY% w138 h32 vIHOpen gIHOpenRun Default, Open run
    Gui, InsightsHistory:Add, Button, x158 y%actionY% w118 h32 vIHCSV gLLARS_HistoryExportCSV, Export CSV
    Gui, InsightsHistory:Add, Button, x284 y%actionY% w118 h32 vIHJSON gLLARS_HistoryExportJSON, Export JSON
    Gui, InsightsHistory:Add, Button, x410 y%actionY% w145 h32 vIHRemove gLLARS_HistoryRemove, Delete selected
    Gui, InsightsHistory:Add, Button, x563 y%actionY% w138 h32 vIHClear gLLARS_HistoryClear, Clear history
    Gui, InsightsHistory:Add, Button, x715 y%actionY% w153 h32 gLLARS_HistoryClose, Close
    LLARS_VisualAttachStudioPaint(LLARS_HistoryHwnd)
    LLARS_VisualStyleControls(LLARS_HistoryHwnd)
    Gui, InsightsHistory:Show, w880 h%winH% Center
    LLARS_VisualFinish("InsightsHistory")
    LLARS_HistoryRefresh()
}

LLARS_HistoryRefresh()
{
    global LLARS_HistoryState
    if !IsObject(LLARS_HistoryState)
        return
    LLARS_HistoryState.records := LLARS_HistoryRead(LLARS_HistoryState.root,rejected)
    LLARS_HistoryState.rejected := rejected
    LLARS_HistoryPage()
    LLARS_HistoryPopulate()
}

LLARS_HistoryPage()
{
    global LLARS_HistoryState
    cfg := LLARS_HistoryConfig(LLARS_HistoryState.root)
    empty := !LLARS_HistoryState.records.Length()
    GuiControl, InsightsHistory:, IHMode, % cfg.enabled ? "History is on" : "History is off"
    GuiControl, InsightsHistory:, LLARS_HistoryEnabled, % cfg.enabled ? "Turn history off" : "Turn history on"
    GuiControl, InsightsHistory:, IHNote, % cfg.enabled ? "History follows you across LLARS versions on this PC. Turning it off keeps past records." : "History is off. Past records remain available; turn it on to save future runs."
    GuiControl, InsightsHistory:, IHSteps, % (cfg.enabled ? "1. History is ready. Close this window and start a supported script from the Launcher." : "1. Choose Turn history on above. Only future runs will be saved, all on this computer.")
        . "`n`n2. " . (cfg.enabled ? "Let the script finish, review its summary and close the script." : "Start a supported script from the Launcher. When it finishes, close the script.")
        . "`n`n3. Reopen Launcher > Settings > Script setup > Script Insights. Double-click a saved run to reopen its report."
    if LLARS_HistoryState.compact
        GuiControl, InsightsHistory:, IHSteps, % (cfg.enabled ? "Run a script and let it finish." : "Turn history on, then finish a run.") . "`nReturn here and double-click the saved run."
    for _,ctrl in ["IHGuide","IHSteps","IHExample"]
        GuiControl, % "InsightsHistory:" . (empty ? "Show" : "Hide"), %ctrl%
    for _,ctrl in ["IHOpen","IHFilter","IHCompare","IHTiming","LLARS_HistorySearch","LLARS_HistoryOutcome","LLARS_HistoryList","IHCSV","IHJSON","IHRemove"]
        GuiControl, % "InsightsHistory:" . (empty ? "Hide" : "Show"), %ctrl%
    ; An empty list can mean corrupt records or a run saved by another process.
    ; Recovery controls remain available even when no records decode.
    if (empty)
        LLARS_DpiGuiMove("InsightsHistory","IHRefresh","x12 y" . LLARS_HistoryState.actionY . " w138 h32")
    else
        LLARS_DpiGuiMove("InsightsHistory","IHRefresh","x570 y164 w108 h28")
    GuiControl, InsightsHistory:Show, IHRefresh
    GuiControl, % "InsightsHistory:" . ((empty && !LLARS_HistoryState.rejected) ? "Hide" : "Show"), IHClear
    GuiControl, % "InsightsHistory:" . (cfg.folder != "" ? "Enable" : "Disable"), IHFolder
    GuiControl, InsightsHistory:ChooseString, LLARS_HistoryRetention, % cfg.limit
    GuiControl, InsightsHistory:Disable, IHSave
}

LLARS_HistoryPopulate()
{
    global LLARS_HistoryState
    if !IsObject(LLARS_HistoryState)
        return
    GuiControlGet, query, InsightsHistory:, LLARS_HistorySearch
    GuiControlGet, outcome, InsightsHistory:, LLARS_HistoryOutcome
    Gui, InsightsHistory:Default
    Gui, InsightsHistory:ListView, LLARS_HistoryList
    LLARS_HistoryState.populating := true
    GuiControl, InsightsHistory:-Redraw, LLARS_HistoryList
    LV_Delete()
    LLARS_HistoryState.visible := []
    for _,s in LLARS_HistoryState.records
    {
        stamp := s.ended
        FormatTime, stamp, %stamp%, MM/dd/yyyy HH:mm:ss
        if (query!="" && !InStr(s.title . " " . s.variant . " " . s.ended . " " . stamp,query))
            continue
        if (outcome!="All outcomes" && outcome!=s.outcome)
            continue
        LLARS_HistoryState.visible.Push(s)
        LV_Add("",s.title,stamp,s.outcome,LLARS_InsightsDuration(s.elapsedMS,true),s.family="RunCount" ? s.cycles : "N/A")
    }
    for i,w in [245,196,115,150,105]
        LV_ModifyCol(i,w)
    if LLARS_HistoryState.visible.Length()
        LV_Modify(1,"Select Focus")
    GuiControl, InsightsHistory:+Redraw, LLARS_HistoryList
    LLARS_HistoryState.populating := false
    LLARS_HistorySelection()
}

LLARS_HistorySelected()
{
    global LLARS_HistoryState
    list := []
    if !IsObject(LLARS_HistoryState)
        return list
    Gui, InsightsHistory:Default
    Gui, InsightsHistory:ListView, LLARS_HistoryList
    row := 0
    while (row := LV_GetNext(row))
        if LLARS_HistoryState.visible.HasKey(row)
            list.Push(LLARS_HistoryState.visible[row])
    return list
}

LLARS_HistoryComparisonOK(a,b)
{
    return a.variant!="" && a.variant=b.variant && a.family=b.family && a.scriptType=b.scriptType && LLARS_SameTiming(a,b)
}

LLARS_HistoryMetricName(key)
{
    static names := {elapsedMS:"Elapsed time",pausedMS:"Paused time",requestedRuns:"Requested runs",requestedMS:"Requested duration",cycles:"Completed loops",minCycle:"Shortest loop",maxCycle:"Longest loop",sleeps:"Scheduled random sleeps",scheduledSleepMS:"Scheduled sleep",warnings:"Warnings",errors:"Errors"}
    return names.HasKey(key) ? names[key] : key
}

LLARS_HistoryMetricValue(key,value,signed := false)
{
    if (StrLen(value . "")=0)
        return "N/A"
    if (key="minCycle" || key="maxCycle")
        return LLARS_InsightsCycleDuration(value,signed)
    if (key="elapsedMS" || key="pausedMS" || key="requestedMS" || key="scheduledSleepMS")
        return LLARS_InsightsDuration(value,true,signed)
    return signed && value>0 ? "+" . value : value
}

LLARS_HistoryDetail(s)
{
    text := s.title . "`r`nVariant: " . (s.variant="" ? "Unavailable" : s.variant) . "`r`n" . s.outcome . " | " . s.family . "`r`n"
    for _,key in ["elapsedMS","pausedMS","requestedRuns","requestedMS","cycles","minCycle","maxCycle","sleeps","scheduledSleepMS","warnings","errors"]
    {
        if ((key="cycles" || key="requestedRuns" || key="minCycle" || key="maxCycle") && s.family!="RunCount")
            continue
        if (key="requestedMS" && s.family="RunCount")
            continue
        value := (key="minCycle" || key="maxCycle") && !LLARS_TimedLoops(s) ? "" : s[key]
        text .= LLARS_HistoryMetricName(key) . ": " . (key="requestedMS" && s.family="UntilDone" && StrLen(value . "")=0 ? "Until completion" : LLARS_HistoryMetricValue(key,value)) . "`r`n"
        if (key="pausedMS")
            text .= "Time excluding pauses: " . LLARS_InsightsDuration(s.elapsedMS-s.pausedMS,true) . "`r`n"
    }
    if (s.family="RunCount")
        text := "Timing: " . s.timingMode . "`r`nAnalyzed loops: " . LLARS_TimedLoops(s) . " of " . (s.cycles-s.HasKey("primeMS")) . "`r`n" . text
    if s.HasKey("primeMS")
        text .= "Prime #1: " . (StrLen(s.primeMS . "") ? LLARS_InsightsCycleDuration(s.primeMS) : "Excluded") . "`r`n"
    if (s.family="RunCount" && LLARS_TimedLoops(s))
        text .= LLARS_TimingBasis(s) . " loop average (" . (s.timingMode!="" ? s.timingMode : "Elapsed time") . "): " . LLARS_InsightsCycleDuration(s.cycleMS/LLARS_TimedLoops(s)) . "`r`n"
    for _,item in s.custom
        text .= item[1] . ": " . item[2] . "`r`n"
    return text
}

LLARS_HistoryTimingSummary(run,mode)
{
    if !IsObject(run.timingSummaries)
        run.timingSummaries := {}
    if !run.timingSummaries.HasKey(mode)
    {
        if (run.family != "RunCount" || mode = "Elapsed time" || run.pausedMS = 0)
            run.timingSummaries[mode] := {loops:LLARS_TimedLoops(run),ms:run.cycleMS}
        else
        {
            view := LLARS_InsightsTimingView(run,mode)
            run.timingSummaries[mode] := {loops:LLARS_TimedLoops(view),ms:view.cycleMS}
        }
    }
    return run.timingSummaries[mode]
}

LLARS_HistorySelection()
{
    global LLARS_HistoryState, LLARS_HistoryChartHwnd
    if !IsObject(LLARS_HistoryState)
        return
    selected := LLARS_HistorySelected(), n := selected.Length()
    GuiControlGet, requestedTiming, InsightsHistory:, IHTiming
    if (requestedTiming="")
        requestedTiming := "Uninterrupted only"
    if !LLARS_HistoryState.records.Length()
    {
        GuiControl, InsightsHistory:, LLARS_HistoryStatus,
        GuiControl, InsightsHistory:, IHExample, % LLARS_HistoryState.rejected ? "Example only   /   " . LLARS_HistoryState.rejected . " unreadable record(s); open folder to review." : "Example only   /   Six loops from a sample run"
        GuiControl, InsightsHistory:, LLARS_HistoryReadout, % "Reading the example`r`n`r`nLoop 4 took 8 seconds. The others took 3 to 4 seconds. Peaks show slower loops.`r`n`r`nTimed runs may have no loop chart."
        LLARS_InsightsChart("InsightsHistory",LLARS_HistoryChartHwnd,[3000,4000,3500,8000,3200,3800])
        return
    }
    GuiControl, % "InsightsHistory:" . (n=1 ? "Enable" : "Disable"), IHOpen
    GuiControl, % "InsightsHistory:" . (n=1 ? "Enable" : "Disable"), IHCompare
    for _,ctrl in ["IHCSV","IHJSON","IHRemove"]
        GuiControl, % "InsightsHistory:" . (n ? "Enable" : "Disable"), %ctrl%
    status := LLARS_HistoryState.visible.Length() . " shown | " . n . " selected. Ctrl-click two matching runs."
    if !LLARS_HistoryState.visible.Length()
        status := "No results match. Clear the search and choose All outcomes."
    if (n=1 && LLARS_HistoryState.visible.Length())
    {
        current := selected[1], completed := 0, total := 0, cycles := 0, ms := 0, skipped := 0
        groupMode := LLARS_InsightsCanAdjust(current) ? requestedTiming : "Elapsed time"
        for _,run in LLARS_HistoryState.visible
        {
            if !LLARS_HistoryComparisonOK(current,run)
                continue
            total++
            if (run.outcome="Completed")
            {
                completed++
                if (groupMode!="Elapsed time" && !LLARS_InsightsCanAdjust(run))
                {
                    skipped++
                    continue
                }
                summary := LLARS_HistoryTimingSummary(run,groupMode)
                cycles += summary.loops
                ms += summary.ms
            }
        }
        status := completed . "/" . total . " completed"
        if cycles
            status .= "  |  " . cycles . " loops, avg " . LLARS_InsightsCycleDuration(ms/cycles)
        if skipped
            status .= "  |  " . skipped . " older omitted"
        if (groupMode!=requestedTiming)
            status .= "  |  Elapsed only"
    }
    if LLARS_HistoryState.rejected
        status .= " Skipped " . LLARS_HistoryState.rejected . " invalid."
    GuiControl, InsightsHistory:, LLARS_HistoryStatus, %status%
    if (n=1)
    {
        s := LLARS_InsightsTimingView(selected[1],requestedTiming), text := LLARS_HistoryDetail(s)
        LLARS_InsightsChart("InsightsHistory",LLARS_HistoryChartHwnd,s.samples,"",1+s.HasKey("primeMS"),0,s.loopNumbers,"",s.cycles)
    }
    else if (n=2 && LLARS_HistoryComparisonOK(selected[1],selected[2]))
    {
        timingMode := LLARS_InsightsCommonTiming(selected[1],selected[2],requestedTiming)
        a := LLARS_InsightsTimingView(selected[2],timingMode), b := LLARS_InsightsTimingView(selected[1],timingMode)
        FormatTime, older, % a.ended, MM/dd/yyyy HH:mm:ss
        FormatTime, newer, % b.ended, MM/dd/yyyy HH:mm:ss
        text := "A: " . older . " (" . a.outcome . ")`r`nB: " . newer . " (" . b.outcome . ")`r`nOlder / newer (change from older)`r`n"
        for _,key in ["elapsedMS","pausedMS","sleeps","scheduledSleepMS","warnings","errors"]
            text .= LLARS_HistoryMetricName(key) . ": " . LLARS_HistoryMetricValue(key,a[key]) . " / " . LLARS_HistoryMetricValue(key,b[key]) . " (Δ " . LLARS_HistoryMetricValue(key,b[key]-a[key],true) . ")`r`n"
        if (a.family="RunCount")
        {
            text := "Timing: " . timingMode . (timingMode!=requestedTiming ? " (older data)" : "") . "`r`n" . "Analyzed loops: " . LLARS_TimedLoops(a) . " / " . LLARS_TimedLoops(b) . "`r`n" . text
            text .= "Completed loops: " . a.cycles . " / " . b.cycles . " (Δ " . (b.cycles-a.cycles) . ")" . "`r`n"
            if a.HasKey("primeMS")
                text .= "Prime: " . (StrLen(a.primeMS . "") ? LLARS_InsightsCycleDuration(a.primeMS) : "Excluded") . " / " . (StrLen(b.primeMS . "") ? LLARS_InsightsCycleDuration(b.primeMS) : "Excluded") . "`r`n"
            if (LLARS_TimedLoops(a) && LLARS_TimedLoops(b))
            {
                av := a.cycleMS/LLARS_TimedLoops(a), bv := b.cycleMS/LLARS_TimedLoops(b)
                text .= LLARS_TimingBasis(a) . " loop average (" . timingMode . "): " . LLARS_InsightsCycleDuration(av) . " / " . LLARS_InsightsCycleDuration(bv) . " (Δ " . LLARS_InsightsCycleDuration(bv-av,true) . ")`r`n"
            }
        }
        for _,itemA in a.custom
            for _,itemB in b.custom
                if (itemA[1]=itemB[1])
                    text .= itemA[1] . ": " . itemA[2] . " / " . itemB[2] . " (Δ " . (itemB[2]-itemA[2]) . ")" . "`r`n"
        LLARS_InsightsChart("InsightsHistory",LLARS_HistoryChartHwnd,a.samples,b.samples,1+a.HasKey("primeMS"),0,a.loopNumbers,b.loopNumbers,Max(a.cycles,b.cycles))
    }
    else
    {
        text := n=0 ? "Select a session to view its measurements." : (n=2 ? "Match the script, run type and timing basis. Main loops cannot be compared with all loops." : "Select one or two sessions for analysis.")
        LLARS_InsightsChart("InsightsHistory",LLARS_HistoryChartHwnd,[])
    }
    GuiControl, InsightsHistory:, LLARS_HistoryReadout, %text%
}

LLARS_HistoryApplySettings()
{
    global LLARS_HistoryState
    GuiControlGet, limit, InsightsHistory:, LLARS_HistoryRetention
    cfg := LLARS_HistoryConfig(LLARS_HistoryState.root)
    reducing := limit != "All" && (cfg.limit = "All" || limit+0 < cfg.limit+0)
    if (reducing && LLARS_HistoryNames(cfg.folder).Length()>limit)
    {
        MsgBox, 0x40024, Script Insights, Reducing retention will remove older history records. Continue?
        IfMsgBox, No
            return
    }
    if (!LLARS_ConfigWriteFile(cfg.config,"Script Insights","Retention",limit))
    {
        MsgBox, 0x40030, Script Insights, Could not save the history preference.
        return
    }
    if (reducing && !LLARS_HistoryPrune(LLARS_HistoryConfig(LLARS_HistoryState.root)))
    {
        LLARS_HistoryRefresh()
        MsgBox, 0x40030, Script Insights, Limit saved. Some older records could not be removed. Check folder permissions.
        return
    }
    LLARS_HistoryRefresh()
    GuiControl, InsightsHistory:, IHNote, % limit = "All" ? "Saved. LLARS will retain all sessions on this PC." : "Saved. LLARS will keep up to " . limit . " local sessions."
}
IHCompareNow:
LLARS_HistoryCompareOlder()
return

LLARS_HistoryCompareOlder()
{
    global LLARS_HistoryState
    Gui, InsightsHistory:Default
    Gui, InsightsHistory:ListView, LLARS_HistoryList
    row := LV_GetNext()
    if (!row || LV_GetCount("Selected")!=1)
        return
    for i,item in LLARS_HistoryState.visible
    {
        if (i>row && LLARS_HistoryComparisonOK(LLARS_HistoryState.visible[row],item))
        {
            LV_Modify(i,"Select Vis")
            LLARS_HistorySelection()
            return
        }
    }
    GuiControl, InsightsHistory:, LLARS_HistoryStatus, No older match in this list. Clear filters or run the same script variant again.
}

IHToggle:
ihCfg := LLARS_HistoryConfig(LLARS_HistoryState.root)
if LLARS_ConfigWriteFile(ihCfg.config,"Script Insights","History",ihCfg.enabled ? "false" : "true")
    LLARS_HistoryPage()
else
    MsgBox, 0x40030, Script Insights, LLARS could not update the history setting. Check write access to shared settings.
return
IHChanged:
GuiControl, InsightsHistory:Enable, IHSave
return
IHHelp:
LLARS_HelpFromInsights("insights-history","InsightsHistory")
return
LLARS_HistoryDelete(all:=false)
{
    global LLARS_HistoryState
    cfg := LLARS_HistoryConfig(LLARS_HistoryState.root), names := []
    if all
        names := LLARS_HistoryNames(cfg.folder)
    else
        for _,s in LLARS_HistorySelected()
            names.Push(s.file)
    if (names.Length()=0 || (names.Length()=1 && names[1]=""))
        return
    MsgBox, 0x40024, Script Insights, % all ? "Delete all stored session records for this Windows user, across LLARS versions?" : "Permanently delete the selected session records?"
    IfMsgBox, No
        return
    if (cfg.folder = "" || LLARS_StorageReparse(cfg.folder))
        return
    failed := 0
    lock := LLARS_StorageLock()
    if (!lock)
    {
        MsgBox, 0x40030, Script Insights, History is busy. Try again.
        return
    }
    try
    {
        for _,name in names
        {
            if !LLARS_StorageHistoryName(name)
                continue
            path := cfg.folder . "\" . name
            if LLARS_StorageReparse(path) || !LLARS_StorageDeleteTemp(path)
                failed++
        }
    }
    finally
    {
        LLARS_StorageUnlock(lock)
    }
    LLARS_HistoryRefresh()
    if failed
        MsgBox, 0x40030, Script Insights, Some records could not be removed.
}

LLARS_HistoryExport(kind)
{
    selected := LLARS_HistorySelected()
    if !selected.Length()
    {
        MsgBox, 0x40040, Script Insights, Select one or more session records first.
        return
    }
    ext := kind="csv" ? "csv" : "json"
    title := "Export selected sessions as " . ext
    filter := ext . " (*." . ext . ")"
    FileSelectFile, dest, S16, % "LLARS Insights." . ext, %title%, %filter%
    if (ErrorLevel || dest="")
        return
    if !RegExMatch(dest,"i)\." . ext . "$")
        dest .= "." . ext
    if FileExist(dest)
    {
        MsgBox, 0x40030, Script Insights, Choose a new file name. Existing files are not replaced.
        return
    }
    data := ext="csv" ? LLARS_HistoryCSV(selected) : LLARS_HistoryJSON(selected)
    if !LLARS_WriteTextAtomic(dest,data,"UTF-8")
        MsgBox, 0x40030, Script Insights, Could not write the export.
    else
        MsgBox, 0x40040, Script Insights, Selected session records exported locally.
}

LLARS_HistoryOpenLabel:
LLARS_HistoryOpen(A_ScriptDir)
return
LLARS_HistoryApply:
LLARS_HistoryApplySettings()
return
LLARS_HistoryFolder:
historyFolder := LLARS_HistoryConfig(LLARS_HistoryState.root).folder
if (historyFolder != "" && !LLARS_StorageReparse(historyFolder) && LLARS_StorageEnsureDirectory(historyFolder))
    Run, %historyFolder%
else
    MsgBox, 0x40030, Script Insights, The Local AppData history folder could not be opened.
return
IHImport:
Gui, InsightsHistory:+OwnDialogs
FileSelectFolder, oldHistory, , 0, Select an older LLARS installation or its Script Insights History folder
if (ErrorLevel || oldHistory = "")
    return
if InStr(FileExist(oldHistory . "\Script Insights History"), "D")
    oldHistory .= "\Script Insights History"
if (oldHistory = LLARS_StorageHistoryFolder())
{
    MsgBox, 0x40040, Script Insights, This is already your shared history folder.
    return
}
imported := LLARS_StorageImportHistory(oldHistory)
LLARS_HistoryRefresh()
MsgBox, 0x40040, Script Insights, % "Imported " . imported.added . " record(s). Already present: " . imported.matched . ". Could not import: " . imported.failed . "." . Chr(10) . Chr(10) . "No original records were deleted. Import does not apply the retention limit."
return
LLARS_HistoryFilter:
LLARS_HistoryPopulate()
return
LLARS_HistoryReload:
LLARS_HistoryRefresh()
return
IHOpenRun:
LLARS_HistoryOpenRun()
return

LLARS_HistoryOpenRun(review := "", owner := "InsightsHistory")
{
    global LLARS_HistoryState, LLARS_InsightsLatest, LLARS_StatsState
    if IsObject(review)
        s := review
    else
    {
        chosen := LLARS_HistorySelected()
        if (chosen.Length()!=1)
            return
        s := chosen[1].Clone()
    }
    records := owner="PersonalStats" && IsObject(LLARS_StatsState) ? LLARS_StatsState.Records : (IsObject(LLARS_HistoryState) ? LLARS_HistoryState.records : [])
    s.archived := true
    s.metrics := LLARS_InsightsProfile(s)
    s.hasCounts := s.metrics.HasKey("clicks") && s.metrics.HasKey("sends")
    s.clicks := s.metrics.clicks, s.sends := s.metrics.sends
    for _,item in s.custom
        if (item[1]="Pauses")
            s.pauses := item[2]
    if (s.outcome="Completed")
        for _,old in records
            if (old.file!=s.file && old.outcome="Completed" && old.ended<=s.started && LLARS_HistoryComparisonOK(s,old))
            {
                s.previous := old
                break
            }
    s.baseline := LLARS_InsightsProfile(s.previous)
    LLARS_InsightsLatest := s
    timingMode := ""
    if (owner="InsightsHistory")
        GuiControlGet, timingMode, InsightsHistory:, IHTiming
    LLARS_InsightsOpen(owner,timingMode)
}

IHTimingChanged:
LLARS_HistorySelection()
return

LLARS_HistorySelect:
if (IsObject(LLARS_HistoryState) && A_GuiEvent="DoubleClick" && A_EventInfo>0 && !LLARS_HistoryState.populating)
{
    LLARS_HistoryOpenRun()
    return
}
if (IsObject(LLARS_HistoryState) && !LLARS_HistoryState.populating && (A_GuiEvent="I" || A_GuiEvent="Normal"))
    LLARS_HistorySelection()
return
LLARS_HistoryExportCSV:
LLARS_HistoryExport("csv")
return
LLARS_HistoryExportJSON:
LLARS_HistoryExport("json")
return
LLARS_HistoryRemove:
LLARS_HistoryDelete()
return
LLARS_HistoryClear:
LLARS_HistoryDelete(true)
return
InsightsHistoryGuiClose:
InsightsHistoryGuiEscape:
LLARS_HistoryClose:
LLARS_StatsClose()
LLARS_InsightsClose()
LLARS_InsightsLatest := ""
Gui, InsightsHistory:Destroy
LLARS_HistoryState := ""
LLARS_HistoryHwnd := 0
return

#Include %A_LineFile%\..\LLARS_InsightsReport.ahk


LLARS_HistoryPrimeView()
{
    global LLARS_InsightsLatest, LLARS_InsightsViewState
    source := LLARS_InsightsLatest
    owner := IsObject(LLARS_InsightsViewState) && LLARS_InsightsViewState.owner="PersonalStats" ? "PersonalStats" : "InsightsHistory"
    if IsObject(source.original)
        return LLARS_HistoryOpenRun(source.original.Clone(),owner)
    if (!source.legacy || source.family!="RunCount" || !source.samples.Length())
        return
    s := source.Clone()
    s.original := source
    s.samples := source.samples.Clone()
    s.primeMS := s.samples.RemoveAt(1)
    s.cycleMS := Max(0,s.cycleMS-s.primeMS)
    s.minCycle := "", s.maxCycle := "", s.previous := ""
    if s.samples.Length()
    {
        band := LLARS_LoopRange(s.samples)
        s.minCycle := band.low, s.maxCycle := band.high
    }
    LLARS_HistoryOpenRun(s,owner)
}

IHStatistics:
LLARS_StatsOpen()
return

#Include %A_LineFile%\..\LLARS_InsightsStatistics.ahk
