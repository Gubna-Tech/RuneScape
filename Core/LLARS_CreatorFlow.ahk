LLARS_FlowCompile(sequence)
{
    count := IsObject(sequence) ? sequence.Length() : 0
    graph := {nodes:[], valid:true, issue:"", finish:count+2}
    graph.nodes.Push({id:1,step:0,kind:"start",label:"Start of one Creator run",next:count?2:graph.finish,alt:0,depth:0})
    stack := []
    for i,source in sequence
    {
        id := i+1
        node := {id:id,step:i,kind:"opaque",label:"Unrecognized step",next:id+1,alt:0,depth:stack.Length(),loop:0,detail:"",waitMin:"",waitMax:""}
        graph.nodes.Push(node)
        if !IsObject(source)
            return LLARS_FlowInvalid(graph,"Invalid step " . i)
        if (source.Kind="condition")
        {
            node.kind := "condition"
            stack.Push({kind:"if",id:id,otherwise:0})
        }
        else if (source.Kind="flow")
        {
            node.kind := source.FlowType
            if (node.kind="repeat_n" || node.kind="repeat_forever")
            {
                if (node.kind="repeat_n" && (!RegExMatch(source.Count,"^\d+$") || source.Count<1))
                    return LLARS_FlowInvalid(graph,"Invalid repeat count at step " . i)
                node.count := node.kind="repeat_n" ? source.Count+0 : 0
                stack.Push({kind:"loop",id:id,breaks:[]})
            }
            else if (node.kind="else")
            {
                if (!stack.Length() || stack[stack.Length()].kind!="if" || stack[stack.Length()].otherwise)
                    return LLARS_FlowInvalid(graph,"Else without a matching If at step " . i)
                frame := stack[stack.Length()]
                frame.otherwise := id
                graph.nodes[frame.id].alt := id+1
                node.depth := stack.Length()-1
            }
            else if (node.kind="end_block")
            {
                if !stack.Length()
                    return LLARS_FlowInvalid(graph,"Unmatched End Block at step " . i)
                frame := stack.Pop()
                node.depth := stack.Length()
                if (frame.kind="loop")
                {
                    graph.nodes[frame.id].alt := graph.nodes[frame.id].kind="repeat_n" ? id+1 : 0
                    node.next := frame.id
                    node.loop := frame.id
                    for _,breakID in frame.breaks
                        graph.nodes[breakID].next := id+1
                }
                else if frame.otherwise
                    graph.nodes[frame.otherwise].next := id+1
                else
                    graph.nodes[frame.id].alt := id+1
            }
            else if (node.kind="break" || node.kind="continue")
            {
                pos := stack.Length()
                while (pos>0 && stack[pos].kind!="loop")
                    pos--
                if !pos
                    return LLARS_FlowInvalid(graph,"Loop control outside a Repeat at step " . i)
                frame := stack[pos], node.loop := frame.id
                if (node.kind="break")
                    frame.breaks.Push(id)
                else
                    node.next := frame.id
            }
            else
                return LLARS_FlowInvalid(graph,"Unknown flow rule at step " . i)
        }
        else if (source.Kind="api" || source.Kind="value" || source.Kind="custom")
            node.kind := source.Kind
        else
            return LLARS_FlowInvalid(graph,"Unknown action kind at step " . i)
    }
    if stack.Length()
        return LLARS_FlowInvalid(graph,"One or more blocks need End Block.")
    graph.nodes.Push({id:graph.finish,step:0,kind:"end",label:"End of this Creator run",next:0,alt:0,depth:0})
    return graph
}

LLARS_FlowInvalid(graph,issue)
{
    graph.valid := false, graph.issue := issue
    return graph
}

LLARS_FlowSnapshot()
{
    global GeneratorSequence, GeneratorConfigSections
    graph := LLARS_FlowCompile(GeneratorSequence)
    if !graph.valid
        return graph
    if (GeneratorSequence.Length()>0 && !Generator_ValidateSequenceStructure(issue))
        return LLARS_FlowInvalid(graph,issue)
    report := {Errors:0,Warnings:0,Info:0,Issues:[]}
    Generator_PreflightValidateFlow(report)
    Generator_PreflightValidateActions(report)
    graph.preflight := report
    for i,source in GeneratorSequence
    {
        node := graph.nodes[i+1]
        Generator_SequenceRow(source,action,target,timing,progress,detail,i)
        node.label := action
        node.summary := target!="" ? target : (progress!="" ? progress : timing)
        node.detail := "Setup: " . target . "`r`nTiming: " . timing . "`r`nProgress: " . progress . "`r`n" . detail
        if (source.Kind="custom")
        {
            node.detail := "Opaque custom AHK. No code is executed or interpreted. Its actual control flow is unknown."
            node.next := 0
            continue
        }
        if (source.Kind="api" || source.Kind="condition" || source.Kind="value")
        {
            entry := LLARS_CreatorAPIGet(source.Function)
            node.function := source.Function
            node.input := IsObject(entry) && entry.PerformsInput
            if !IsObject(entry) || !entry.GeneratorSafe
            {
                node.kind := "opaque", node.next := 0, node.alt := 0
                continue
            }
            node.detail .= "`r`n" . entry.Purpose
            if (source.Kind="value")
                node.detail .= "`r`nOutput: " . source.ResultVariable . " (not evaluated)"
            if (entry.RuntimeTiming="configured_section")
            {
                name := source.Values.section
                scope := source.Values.HasKey("scope") ? source.Values.scope : "script"
                section := GeneratorConfigSections[Generator_NormalizeConfigName(name)]
                if (scope!="global" && IsObject(section) && IsObject(section.Values))
                {
                    low := section.Values.min, high := section.Values.max
                    if (RegExMatch(low,"^\d+$") && RegExMatch(high,"^\d+$") && low<=high)
                        node.waitMin := low+0, node.waitMax := high+0
                }
                node.simMode := "wait"
                prior := graph.nodes[i]
                if (RegExMatch(name,"i)^Wait [0-9]+ - After ") && prior.input && prior.summary!="")
                    node.waitContext := "After " . prior.summary
            }
            else if (entry.RuntimeTiming="shared_random_sleep")
                node.simMode := "unknown-wait"
            else if (entry.PerformsInput || entry.PreviewKind="status")
                node.simMode := "mock"
            else
                node.simMode := "unsupported"
        }
    }
    return graph
}
LLARS_FlowNodeName(g,id)
{
    if (!id || !g.nodes.HasKey(id))
        return "Unknown / stop"
    n := g.nodes[id]
    return (n.step ? "Step " . n.step . ": " : "") . n.label
}
LLARS_FlowDestination(g,id)
{
    if !id
        return "-"
    if !g.nodes.HasKey(id)
        return "?"
    return g.nodes[id].step ? g.nodes[id].step : "End"
}
LLARS_FlowNewSimulation(g)
{
    return {pc:1,visits:0,limit:500,loops:{},minMS:0,maxMS:0,unknown:0,trace:[],hits:{},bodies:{},decisions:[],inputs:0,seen:{},edges:{},status:g.valid ? "Ready" : "Invalid flow",done:!g.valid}
}

LLARS_FlowSimStep(g,s,choice:="")
{
    if s.done
        return false
    if (s.visits>=s.limit || !g.nodes.HasKey(s.pc))
    {
        s.status := "Stopped: visit limit or invalid destination.", s.done := true
        return false
    }
    n := g.nodes[s.pc], kind := n.kind
    if (kind="condition" && choice!="true" && choice!="false")
    {
        s.status := "Choose the mocked result of the complete If condition."
        return false
    }
    if (kind="custom" || kind="opaque" || kind="value" || (kind="api" && n.simMode="unsupported"))
    {
        s.status := "Stopped: this step needs an unsupported or external result.", s.done := true
        return false
    }
    if (kind="api" && n.simMode="wait" && StrLen(n.waitMin . "")=0)
    {
        s.status := "Stopped: configured wait range unavailable in this draft.", s.done := true
        return false
    }
    next := n.next, note := ""
    if (kind="condition")
        next := choice="true" ? n.next : n.alt, note := "   " . choice . " → " . LLARS_FlowDestination(g,next)
    else if (kind="repeat_n" || kind="repeat_forever")
    {
        if !s.loops.HasKey(n.id)
            s.loops[n.id] := 0
        if (kind="repeat_n" && s.loops[n.id]>=n.count)
            next := n.alt, s.loops.Delete(n.id), note := " (exit)"
        else
            s.loops[n.id]++, note := " (iteration " . s.loops[n.id] . ")"
    }
    else if (kind="break")
        s.loops.Delete(n.loop)
    else if (kind="api")
    {
        if (n.simMode="wait")
            s.minMS += n.waitMin, s.maxMS += n.waitMax
        else
            s.unknown++, note := "   " . n.summary
    }
    if ((kind="repeat_n" || kind="repeat_forever") && next=n.next)
        s.bodies[n.id] := s.bodies.HasKey(n.id) ? s.bodies[n.id]+1 : 1
    s.hits[n.id] := s.hits.HasKey(n.id) ? s.hits[n.id]+1 : 1
    s.decisions.Push(kind="condition" ? choice : "")
    if n.input
        s.inputs++
    s.seen[n.id] := true
    if next
        s.edges[n.id . "/" . next] := true
    s.visits++
    s.trace.Push(kind="start" ? "Start of pass" : kind="end" ? "End reached — simulation complete" : n.step . "   " . FVActionText(n) . (n.simMode="wait" ? "   " . n.summary : note))
    if (kind="end")
        s.done := true, s.status := "Finished one modeled run."
    else if !next
        s.done := true, s.status := "Stopped: no modeled continuation."
    else
    {
        s.pc := next
        if (s.visits>=s.limit)
            s.done := true, s.status := "Stopped: 500-node visit limit."
        else
            s.status := "Ready"
    }
    return true
}

LLARS_FlowOpen()
{
    global LLARS_FlowState, LLARS_FlowHwnd, LLARS_FlowCanvas, LLARS_FlowDetails, LLARS_FlowStatus, LLARS_FlowTrace, LLARS_FlowSearch
    global FVMapTab, FVRouteTab, FVSimTab, FVSection, FVGuide, FVNext, FVAlt, FVOrder, FVReset, FVUndo, FVRestoreBtn, FVPlayA, FVPlayB, FVTitle, FVJump, FVRun, FVStep, FVYes, FVNo, FVPage, FVStats, FVResult, FVExpand, FVSpeedLabel, FVSpeed, FVTraceHwnd, FVTarget, FVUpcoming
    FVReleaseTabs()
    Gui, CreatorFlow:Destroy
    Gui, CreatorFlow:New, +OwnerSequence +OwnDialogs +AlwaysOnTop +HwndLLARS_FlowHwnd, LLARS - Flow Visualizer
    Gui, CreatorFlow:Margin, 0, 0
    LLARS_VisualPrepare("CreatorFlow")
    LLARS_VisualModalHeader("CreatorFlow",948,"Flow Visualizer")
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s10 Bold c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Button, x16 y86 w175 h32 vFVMapTab gFVMapOpen, Flow map
    Gui, CreatorFlow:Add, Button, x199 y86 w178 h32 vFVRouteTab gFVRouteOpen, Timing and routes
    Gui, CreatorFlow:Add, Button, x385 y86 w175 h32 vFVSimTab gFVSimOpen, Simulator
    Gui, CreatorFlow:Add, Button, x580 y86 w170 h32 gLLARS_FlowRefresh, Refresh draft
    Gui, CreatorFlow:Add, Button, x758 y86 w174 h32 gFVHelp, How to use
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s10 Norm c526783"), Segoe UI
    Gui, CreatorFlow:Add, Text, x16 y125 w916 h23 vFVStats BackgroundTrans +0x4080
    Gui, CreatorFlow:Add, Picture, x16 y151 w544 h430 hwndLLARS_FlowCanvas gFVPick
    Gui, CreatorFlow:Add, Button, x16 y590 w63 h29 gFVUp, Up
    Gui, CreatorFlow:Add, Button, x85 y590 w67 h29 gFVDown, Down
    Gui, CreatorFlow:Add, Text, x158 y595 w205 h23 Center vFVPage BackgroundTrans
    Gui, CreatorFlow:Add, Button, x368 y590 w52 h29 gFVLess, -
    Gui, CreatorFlow:Add, Button, x426 y590 w52 h29 gFVMore, +
    Gui, CreatorFlow:Add, Button, x484 y590 w76 h29 gFVFit, Fit
    LLARS_VisualCard("CreatorFlow",580,151,352,227)
    LLARS_VisualCard("CreatorFlow",580,388,352,231)
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s12 Bold c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Text, x594 y158 w324 h25 vFVTitle +0x4080 BackgroundTrans
    Gui, CreatorFlow:Add, Text, x594 y400 w324 h25 vFVSection +0x4080 BackgroundTrans
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Edit, x594 y195 w324 h128 vLLARS_FlowDetails ReadOnly +Wrap +VScroll -E0x200 -Border
    Gui, CreatorFlow:Add, Button, x594 y333 w324 h31 gLLARS_FlowJump vFVJump, Show step in Creator
    Gui, CreatorFlow:Add, Text, x594 y432 w324 h104 vFVGuide BackgroundTrans +0x80
    Gui, CreatorFlow:Add, Button, x594 y543 w158 h29 vFVNext gFVFollow, Next
    Gui, CreatorFlow:Add, Button, x760 y543 w158 h29 vFVAlt gFVBranch, Otherwise
    Gui, CreatorFlow:Add, Button, x594 y578 w324 h29 vFVOrder gLLARS_FlowRunOrder, Text run order
    Gui, CreatorFlow:Add, Button, Hidden x594 y543 w158 h29 vFVPlayA gFVRunA, Simulate A
    Gui, CreatorFlow:Add, Button, Hidden x760 y543 w158 h29 vFVPlayB gFVRunB, Simulate B
    Gui, CreatorFlow:Add, Button, Hidden x594 y578 w324 h29 vFVRestoreBtn gFVRestore, Reset both routes
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s15 Bold c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Text, Hidden x594 y184 w324 h30 vLLARS_FlowStatus BackgroundTrans +0x4080
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Text, Hidden x594 y215 w324 h24 vFVTarget BackgroundTrans +0x4080
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s10 Norm c526783"), Segoe UI
    Gui, CreatorFlow:Add, Text, Hidden x594 y241 w324 h22 vFVUpcoming BackgroundTrans +0x4080
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Button, Hidden x594 y269 w89 h29 vFVRun gLLARS_FlowSimRun, Play
    Gui, CreatorFlow:Add, Button, Hidden x689 y269 w72 h29 vFVStep gLLARS_FlowSimNext, Step
    Gui, CreatorFlow:Add, Button, Hidden x767 y269 w72 h29 vFVUndo gFVBack, Back
    Gui, CreatorFlow:Add, Button, Hidden x845 y269 w73 h29 vFVReset gLLARS_FlowSimReset, Reset
    Gui, CreatorFlow:Add, Button, Hidden x594 y269 w80 h29 vFVYes gLLARS_FlowSimTrue, True
    Gui, CreatorFlow:Add, Button, Hidden x680 y269 w81 h29 vFVNo gLLARS_FlowSimFalse, False
    Gui, CreatorFlow:Add, Text, Hidden x594 y310 w190 h22 vFVSpeedLabel BackgroundTrans, Playback speed
    Gui, CreatorFlow:Add, DropDownList, Hidden x796 y306 w122 r4 AltSubmit vFVSpeed, 0.5x|1x||2x|4x
    Gui, CreatorFlow:Add, Text, Hidden x594 y342 w324 h25 vFVResult BackgroundTrans +0x4080
    Gui, CreatorFlow:Add, Button, Hidden x811 y397 w107 h27 vFVExpand gFVExpandLog, Full log
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Edit, Hidden x594 y431 w324 h176 vLLARS_FlowTrace hwndFVTraceHwnd ReadOnly +Wrap +VScroll -E0x200 -Border
    Gui, CreatorFlow:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
    Gui, CreatorFlow:Add, Text, x16 y640 w46 h22 BackgroundTrans, Find
    Gui, CreatorFlow:Add, Edit, x62 y635 w346 h29 vLLARS_FlowSearch
    Gui, CreatorFlow:Add, Button, x416 y635 w144 h29 gFVFind, Find next
    Gui, CreatorFlow:Add, Button, x758 y635 w174 h29 gLLARS_FlowClose, Close
    LLARS_VisualAttachStudioPaint(LLARS_FlowHwnd)
    LLARS_VisualStyleControls(LLARS_FlowHwnd)
    Gui, CreatorFlow:Show, w948 h671 Center
    LLARS_VisualFinish("CreatorFlow")
    OnMessage(0x20A,"FVWheel",1)
    LLARS_FlowRefreshModel()
}

LLARS_FlowRefreshModel()
{
    global LLARS_FlowState, GeneratorFlowRevision
    FVStop()
    g := LLARS_FlowSnapshot()
    if (g.valid && g.finish=2)
        LLARS_FlowInvalid(g,"Add a step in Creator, then refresh the draft.")
    count := 0, waits := 0, loops := 0
    for _,n in g.nodes
    {
        count += (n.kind="condition")
        loops += (n.kind="repeat_n" || n.kind="repeat_forever")
        waits += (n.simMode="wait" || n.simMode="unknown-wait")
    }
    LLARS_FlowState := {graph:g,selected:1,revision:GeneratorFlowRevision,sim:LLARS_FlowNewSimulation(g),offset:0,pitch:42,split:count>0,left:{},right:{},compare:false,loops:loops}
    t := LLARS_FlowState
    t.summary := g.valid ? (g.finish-2) . " steps    /    " . waits . " waits    /    " . count . " decisions    /    " . loops . " repeats" : g.issue
    ready := g.valid && !g.preflight.Errors
    if ready
        FVCompare(t)
    else if g.valid
        t.summary := "Use Check && Save to fix Creator errors before simulation."
    for _,ctrl in ["FVRouteTab","FVSimTab"]
        GuiControl, % "CreatorFlow:" . (ready ? "Enable" : "Disable"), %ctrl%
    GuiControl, CreatorFlow:, FVPlayA, % t.split ? "Simulate A" : "Simulate pass"
    GuiControl, CreatorFlow:Move, FVPlayA, % t.split ? "w158" : "w324"
    FVMode("map")
}

FVWheel(w,l,msg,hwnd)
{
    global LLARS_FlowState, LLARS_FlowCanvas
    if !IsObject(LLARS_FlowState)
        return
    MouseGetPos,,,,under,2
    if (under!=LLARS_FlowCanvas)
        return
    FVScroll((w & 0x80000000) ? 2 : -2)
    return 0
}

FVScroll(amount)
{
    global LLARS_FlowState
    LLARS_FlowState.offset += amount
    LLARS_FlowDraw()
}
FVZoom(change)
{
    global LLARS_FlowState
    t := LLARS_FlowState
    t.pitch := change ? Max(26,Min(78,t.pitch+change)) : Max(26,Min(66,Floor((t.compare ? 346 : 422)/Max(1,t.graph.nodes.Length()))))
    LLARS_FlowSelectNode(t.selected)
}
LLARS_FlowSelectNode(id)
{
    global LLARS_FlowState
    t := LLARS_FlowState
    if !t.graph.nodes.HasKey(id)
        return
    t.selected := id
    rows := Floor((t.compare ? 346 : 422)/t.pitch)
    if (id<=t.offset || id>t.offset+rows)
        t.offset := id-1-Floor(rows/2)
    LLARS_FlowDraw()
    LLARS_FlowSimReadout()
}

LLARS_FlowDraw()
{
    global LLARS_FlowState, LLARS_FlowCanvas
    t := LLARS_FlowState, g := t.graph, s := t.sim
    b := LLARS_ReportBitmap(LLARS_FlowCanvas)
    if !IsObject(b)
        return
    p := b.p, dc := b.dc, k := b.w/544, pitch := t.pitch*k, rows := Floor((t.compare ? 346 : 422)/t.pitch)
    t.offset := Max(0,Min(g.nodes.Length()-rows,t.offset))
    first := t.offset+1, last := Min(g.nodes.Length(),first+rows-1)
    GuiControl, CreatorFlow:, FVPage, % first . " – " . last . " of " . g.nodes.Length() . " nodes"
    if !g.valid
    {
        LLARS_ReportText(dc,16,12,b.w-32,b.h-24,g.issue,0x810)
        LLARS_ReportPresent("CreatorFlow",LLARS_FlowCanvas,b)
        GuiControl, CreatorFlow:, FVTitle, Check the draft
        GuiControl, CreatorFlow:, LLARS_FlowDetails, % g.issue
        GuiControl, CreatorFlow:Disable, FVJump
        GuiControl, CreatorFlow:, FVGuide, Correct the draft in Creator and refresh the map.
        return
    }
    if t.compare
        FVRouteMap(t,b,first,last)
    else
        FVStoryMap(t,b,first,last)
    LLARS_ReportPresent("CreatorFlow",LLARS_FlowCanvas,b)
    if (t.mode="sim")
        return
    n := g.nodes[t.selected]
    GuiControl, CreatorFlow:, FVTitle, % LLARS_FlowNodeName(g,n.id)
    GuiControl, % "CreatorFlow:" . (n.step ? "Enable" : "Disable"), FVJump
    detail := n.detail
    if (n.kind="start")
    {
        detail := "One pass through the draft"
        if IsObject(t.a)
            detail .= "`r`n`r`n" . (t.split ? "Route A waits" : "Configured waits") . "   " . FVTime(t.a.minMS,t.a.maxMS) . "`r`n" . t.a.inputs . " simulated input steps" . (t.a.complete ? "" : " (partial route)") . "`r`nInput durations are excluded."
    }
    else if (n.kind="end")
        detail := "The outer run count controls how many times the script repeats this pass."
    else
    {
        detail := RegExReplace(detail,"m)^(Setup|Timing|Progress): *\r?\n","")
        if (n.simMode="wait" && StrLen(n.waitMin . ""))
            detail := "Wait per visit   " . FVTime(n.waitMin,n.waitMax) . "`r`n" . detail
    }
    FVMapDetail(t,n)
    if (t.compare && n.step)
        detail := FVRouteDetail(t,n) . detail
    if (t.compare && !n.step)
        detail := t.split ? "A starts with all decisions true. B starts with all decisions false. Click a decision cell to change it for every visit. Reset both routes restores the examples." : "Read down the steps. Each wait bar shows its maximum time across all visits. Select a wait for its share of the total."
    GuiControl, CreatorFlow:, LLARS_FlowDetails, %detail%
}

FVNextName(g,id)
{
    return id=g.finish ? "End" : "Step " . g.nodes[id].step
}

FVActionText(n)
{
    if (n.simMode="wait")
    {
        if !StrLen(n.waitMin . "")
            return "Wait needs setup"
        low := Generator_FormatTimingStorage(n.waitMin/1000)
        high := Generator_FormatTimingStorage(n.waitMax/1000)
        return "Wait  " . low . (low=high ? "" : "–" . high) . " s"
    }
    if (n.simMode="unknown-wait")
        return "Optional break"
    if (n.function="LLARS_SetStatus")
        return "Update status"
    if (n.function="LLARS_PressHotkey")
        return "Press hotkey"
    if (n.kind="repeat_n" || n.kind="repeat_forever")
        return "Repeat"
    if (n.kind="end_block" && n.loop)
        return "Return to repeat"
    if (n.kind="else")
        return "Skip alternate branch"
    return n.label
}

LLARS_FlowSimReadout()
{
    global LLARS_FlowState, GeneratorFlowRevision, FVTraceHwnd
    t := LLARS_FlowState, s := t.sim, g := t.graph
    if (t.mode!="sim")
        return
    n := g.nodes[s.pc], stale := t.revision!=GeneratorFlowRevision
    choice := !stale && !s.done && n.kind="condition" && !IsObject(t.plan)
    complete := s.seen.HasKey(g.finish)
    for _,ctrl in ["FVYes","FVNo"]
        GuiControl, % "CreatorFlow:" . (choice ? "Show" : "Hide"), %ctrl%
    for _,ctrl in ["FVRun","FVStep"]
        GuiControl, % "CreatorFlow:" . (choice ? "Hide" : "Show"), %ctrl%
    GuiControl, % "CreatorFlow:" . (stale ? "Disable" : "Enable"), FVRun
    GuiControl, % "CreatorFlow:" . (stale || t.playing || s.done ? "Disable" : "Enable"), FVStep
    GuiControl, % "CreatorFlow:" . (!stale && !t.playing && s.visits ? "Enable" : "Disable"), FVUndo
    GuiControl, CreatorFlow:, FVRun, % t.playing ? "Pause" : (s.done ? "Replay" : (s.visits ? "Resume" : "Play"))
    inspecting := !stale && !t.playing && !choice && t.selected!=s.pc
    shown := inspecting ? g.nodes[t.selected] : n
    state := inspecting ? "Review" : stale ? "Draft changed" : complete ? "Complete" : s.done ? "Stopped" : choice ? "Decision" : t.playing ? "Playing" : s.visits ? "Paused" : "Ready"
    title := state . (shown.step ? "    /    Step " . shown.step . " of " . (g.finish-2) : "") . (t.route!="" ? "    /    " . t.route : "")
    action := FVActionText(shown)
    target := shown.waitContext!="" ? shown.waitContext : shown.summary
    nextLine := ""
    if stale
    {
        action := "Refresh the draft"
        target := "Creator has newer steps."
    }
    else if inspecting
    {
        count := s.hits.HasKey(shown.id) ? s.hits[shown.id] : 0
        nextLine := "Visits   " . count
        if (shown.simMode="wait" && StrLen(shown.waitMin . ""))
            nextLine .= "    /    Total   " . FVTime(shown.waitMin*count,shown.waitMax*count)
    }
    else if complete
    {
        action := "End reached"
        target := (s.visits-2) . " steps simulated in one pass"
        nextLine := "Replay or review the full log"
    }
    else if s.done
    {
        action := "Pass incomplete"
        target := n.label
        nextLine := "See the last entry for the reason"
    }
    else if (n.kind="start")
    {
        action := t.playing ? "Starting playback" : "Simulate one pass"
        target := t.playing ? "No input is sent" : "Play automatically or use Step"
    }
    else if (n.kind="end")
    {
        action := "Finish this pass"
        target := t.playing ? "All actions visited on this route" : "Use Step to finish"
    }
    else if choice
    {
        nextLine := "True  →  " . FVNextName(g,n.next) . "      False  →  " . FVNextName(g,n.alt)
    }
    if (!stale && !inspecting && !s.done && !choice && n.kind!="end")
    {
        dest := n.next
        if (n.kind="condition")
        {
            answer := FVAnswer(t)
            dest := answer="true" ? n.next : n.alt
            target := (answer="true" ? "True" : "False") . "   /   " . target
        }
        if (n.kind="repeat_n" || n.kind="repeat_forever")
        {
            visits := s.loops.HasKey(n.id) ? s.loops[n.id] : 0
            exiting := n.kind="repeat_n" && visits>=n.count
            dest := exiting ? n.alt : n.next
            target := exiting ? "Leave the loop" : "Iteration " . (visits+1) . (n.count ? " of " . n.count : "")
        }
        blocked := n.kind="opaque" || n.kind="custom" || n.kind="value" || (n.kind="api" && (n.simMode="unsupported" || (n.simMode="wait" && !StrLen(n.waitMin . ""))))
        nextLine := blocked || !dest ? "Playback stops here" : "Next    " . FVNextName(g,dest) . (g.nodes[dest].step ? "   /   " . FVActionText(g.nodes[dest]) : "")
    }
    GuiControl, CreatorFlow:, FVTitle, %title%
    GuiControl, CreatorFlow:, LLARS_FlowStatus, %action%
    GuiControl, CreatorFlow:, FVTarget, %target%
    GuiControl, CreatorFlow:, FVUpcoming, %nextLine%
    GuiControl, CreatorFlow:, FVResult, % "Waits   " . FVTime(s.minMS,s.maxMS) . "     /     Inputs   " . s.inputs
    text := ""
    for idx,line in s.trace
        text .= (idx=1 ? "" : "`r`n") . line
    if (s.done && !complete)
        text .= "`r`n" . LLARS_FlowNodeName(g,s.pc) . " — " . s.status
    if choice
        text .= "`r`n`r`n" . n.label . "   " . n.summary . "`r`nChoose True or False, then Resume."
    else if (text="")
        text := "Follow the highlighted row. Pause to inspect any step. The log records each simulated action in order."
    if (complete && !stale && s.unknown)
        text .= "`r`nWait totals exclude " . s.unknown . (s.unknown=1 ? " untimed action." : " untimed actions.")
    if (text!=t.log)
    {
        t.log := text
        GuiControl, CreatorFlow:, LLARS_FlowTrace, %text%
        DllCall("SendMessageW","Ptr",FVTraceHwnd,"UInt",0x115,"Ptr",7,"Ptr",0)
    }
}

FVExpandLog:
FVHold()
Gui, FVLog:Destroy
Gui, FVLog:New, +OwnerCreatorFlow +AlwaysOnTop +HwndFVLogWindow, LLARS - Simulation log
LLARS_VisualPrepare("FVLog")
LLARS_VisualModalHeader("FVLog",680,"Simulation log")
Gui, FVLog:Font, % LLARS_ThemeFont("s11 Bold c24324A"), Segoe UI
Gui, FVLog:Add, Text, x20 y86 w640 h26 BackgroundTrans, % "Known waits   " . FVTime(LLARS_FlowState.sim.minMS,LLARS_FlowState.sim.maxMS) . "     /     " . LLARS_FlowState.sim.inputs . " simulated inputs"
Gui, FVLog:Font, % LLARS_ThemeFont("s11 Norm c24324A"), Segoe UI
Gui, FVLog:Add, Edit, x20 y120 w640 h360 ReadOnly +Wrap +VScroll, % LLARS_FlowState.log
Gui, FVLog:Add, Button, x260 y493 w160 h32 gFVLogGuiClose, Close
Gui, CreatorFlow:+Disabled
LLARS_VisualStyleControls(FVLogWindow)
Gui, FVLog:Show, w680 h538
LLARS_VisualFinish("FVLog")
return

FVLogGuiEscape:
FVLogGuiClose:
Gui, CreatorFlow:-Disabled
Gui, FVLog:Destroy
WinActivate, ahk_id %LLARS_FlowHwnd%
return

FVPick:
FVHold()
VarSetCapacity(fvPoint,8,0)
DllCall("GetCursorPos","Ptr",&fvPoint)
DllCall("ScreenToClient","Ptr",LLARS_FlowCanvas,"Ptr",&fvPoint)
fvState := LLARS_FlowState
fvX := NumGet(fvPoint,0,"Int")*96/A_ScreenDPI
fvIndex := Floor((NumGet(fvPoint,4,"Int")*96/A_ScreenDPI-(fvState.compare ? 80 : 4))/fvState.pitch)
if (fvIndex>=0 && fvIndex<Floor((fvState.compare ? 346 : 422)/fvState.pitch))
{
    fvID := fvState.offset+1+fvIndex
    if (fvState.compare && fvState.graph.nodes[fvID].kind="condition" && fvX>=220 && fvX<536)
    {
        fvSide := fvX<380 ? fvState.a : fvState.b
        fvAnswer := fvSide.answers.HasKey(fvID) ? fvSide.answers[fvID] : fvSide.fallback
        fvSide.answers[fvID] := fvAnswer="true" ? "false" : "true"
        fvSide := ""
        fvState.plan := "", fvState.route := ""
        FVCompare(fvState)
        fvState.sim := LLARS_FlowNewSimulation(fvState.graph)
    }
    LLARS_FlowSelectNode(fvID)
}
fvState := ""
return
FVUp:
FVScroll(-Max(1,Floor((LLARS_FlowState.compare ? 346 : 422)/LLARS_FlowState.pitch)-1))
return
FVDown:
FVScroll(Max(1,Floor((LLARS_FlowState.compare ? 346 : 422)/LLARS_FlowState.pitch)-1))
return
FVLess:
FVZoom(-8)
return
FVMore:
FVZoom(8)
return
FVFit:
FVZoom(0)
return
FVFind:
FVHold()
GuiControlGet, fvQuery, CreatorFlow:, LLARS_FlowSearch
fvNodes := LLARS_FlowState.graph.nodes
Loop, % fvNodes.Length()
{
    fvID := Mod(LLARS_FlowState.selected+A_Index-1,fvNodes.Length())+1
    fvN := fvNodes[fvID]
    if (InStr(fvN.label . " " . fvN.summary,fvQuery) || fvN.step=fvQuery)
    {
        LLARS_FlowSelectNode(fvID)
        return
    }
}
MsgBox, 64, Find step, No step matches that search.
return
FVHelp:
FVHold()
Gui, CreatorFlow:+OwnDialogs
MsgBox, 64, Flow Visualizer, Flow map shows one pass. Select a step to read its setup. Follow the buttons on the right to explore a branch or return to a loop. Show step in Creator takes you to the original action.`n`nTiming and routes adds up configured waits. Click an If cell to change a route. Partial routes stop at unsupported actions or 500 visits.`n`nPlay highlights each step without sending input. Pause to inspect the map or open Full log. At an If choose True or False and then Resume. Back rewinds one visit. Reset starts a manual pass. Playback speed changes only the display.`n`nSimulation complete means the pass reached End. Known waits exclude untimed actions. Refresh draft clears all choices and playback.
return


FVStop()
{
    global LLARS_FlowState
    SetTimer, FVPlaybackTick, Off
    if IsObject(LLARS_FlowState)
        LLARS_FlowState.playing := false
}

FVHold()
{
    global LLARS_FlowState
    if LLARS_FlowState.playing
    {
        FVStop()
        LLARS_FlowSimReadout()
    }
}

FVAnswer(t)
{
    id := t.sim.pc
    return t.plan.answers.HasKey(id) ? t.plan.answers[id] : t.plan.fallback
}

FVSchedule()
{
    global LLARS_FlowState
    t := LLARS_FlowState, n := t.graph.nodes[t.sim.pc]
    if !t.playing
        return
    GuiControlGet, speed, CreatorFlow:, FVSpeed
    delay := n.step ? 2200 : 1100
    if (n.simMode="wait" && StrLen(n.waitMin . ""))
        delay := Max(2200,Min(4000,(n.waitMin+n.waitMax)/2))
    SetTimer, FVPlaybackTick, % -Round(delay/(speed=1 ? 0.5 : speed=3 ? 2 : speed=4 ? 4 : 1))
}

FVToggle()
{
    global LLARS_FlowState, GeneratorFlowRevision
    Critical, On
    t := LLARS_FlowState
    if (t.playing || t.revision!=GeneratorFlowRevision)
    {
        FVStop()
        LLARS_FlowSimReadout()
        return
    }
    if t.sim.done
        t.sim := LLARS_FlowNewSimulation(t.graph)
    t.playing := true
    LLARS_FlowSelectNode(t.sim.pc)
    FVSchedule()
}

FVPlaybackTick:
Critical, On
if (IsObject(LLARS_FlowState) && LLARS_FlowState.playing && LLARS_FlowState.mode="sim" && DllCall("IsWindow","Ptr",LLARS_FlowHwnd))
    LLARS_FlowSimMove()
return

LLARS_FlowSimMove(choice:="")
{
    global LLARS_FlowState, GeneratorFlowRevision
    Critical, On
    t := LLARS_FlowState, g := t.graph, s := t.sim
    if (t.mode!="sim" || t.revision!=GeneratorFlowRevision || !g.valid || g.preflight.Errors || s.done)
    {
        FVStop()
        LLARS_FlowSimReadout()
        return
    }
    if (g.nodes[s.pc].kind="condition" && IsObject(t.plan))
        choice := FVAnswer(t)
    else if (choice!="" && g.nodes[s.pc].kind!="condition")
        return
    LLARS_FlowSimStep(g,s,choice)
    if (s.done || (g.nodes[s.pc].kind="condition" && !IsObject(t.plan)))
        FVStop()
    LLARS_FlowSelectNode(s.pc)
    FVSchedule()
}

LLARS_FlowOpenLabel:
LLARS_FlowOpen()
return
LLARS_FlowRefresh:
LLARS_FlowRefreshModel()
return
LLARS_FlowRunOrder:
OnMessage(0x20A,"FVWheel",0)
FVReleaseTabs()
Gui, CreatorFlow:Destroy
LLARS_FlowState := ""
Generator_ShowRunOrder()
return
LLARS_FlowJump:
if (LLARS_FlowState.revision!=GeneratorFlowRevision)
{
    MsgBox, 0x40030, Flow Visualizer, The draft changed. Refresh the graph before locating a step.
    return
}
flowNode := LLARS_FlowState.graph.nodes[LLARS_FlowState.selected]
flowStep := flowNode.step
OnMessage(0x20A,"FVWheel",0)
FVReleaseTabs()
Gui, CreatorFlow:Destroy
LLARS_FlowState := ""
if flowStep
{
    Gosub, GeneratorSequenceBuildPage
    Gui, Sequence:Default
    Gui, Sequence:ListView, GeneratorSequenceList
    LV_Modify(0,"-Select")
    LV_Modify(flowStep,"Select Focus Vis")
    GuiControl, Sequence:Focus, GeneratorSequenceList
}
return
LLARS_FlowSimReset:
FVStop()
LLARS_FlowState.plan := "", LLARS_FlowState.route := ""
LLARS_FlowState.sim := LLARS_FlowNewSimulation(LLARS_FlowState.graph)
LLARS_FlowSelectNode(1)
return
LLARS_FlowSimNext:
LLARS_FlowSimMove()
return
LLARS_FlowSimRun:
FVToggle()
return
LLARS_FlowSimTrue:
LLARS_FlowSimMove("true")
return
LLARS_FlowSimFalse:
LLARS_FlowSimMove("false")
return
CreatorFlowGuiClose:
CreatorFlowGuiEscape:
LLARS_FlowClose:
OnMessage(0x20A,"FVWheel",0)
FVReleaseTabs()
Gui, CreatorFlow:Destroy
LLARS_FlowState := ""
LLARS_FlowHwnd := 0
return

FVBuildRoute(g,defaultAnswer,overrides)
{
    r := LLARS_FlowNewSimulation(g)
    r.answers := overrides, r.fallback := defaultAnswer
    Loop, 500
    {
        n := g.nodes[r.pc]
        answer := overrides.HasKey(r.pc) ? overrides[r.pc] : defaultAnswer
        if !LLARS_FlowSimStep(g,r,answer)
            break
        if r.done
            break
    }
    r.complete := r.seen.HasKey(g.finish)
    return r
}

FVCompare(t)
{
    t.a := FVBuildRoute(t.graph,"true",t.left)
    if t.split
        t.b := FVBuildRoute(t.graph,"false",t.right)
    t.peak := 1
    for _,r in (t.split ? [t.a,t.b] : [t.a])
        for id,hits in r.hits
            t.peak := Max(t.peak,t.graph.nodes[id].waitMax*hits)
}

FVSeconds(ms)
{
    return Format("{:.2f}",ms/1000)
}

FVTime(low,high)
{
    return FVSeconds(low) . (low=high ? "" : "–" . FVSeconds(high)) . " s"
}

FVRouteLabel(g,r)
{
    return (r.complete ? "End" : "Stop " . LLARS_FlowDestination(g,r.pc)) . "   /   " . r.inputs . " inputs   /   " . r.unknown . " untimed"
}

FVRouteCell(g,n,r)
{
    hits := r.hits.HasKey(n.id) ? r.hits[n.id] : 0
    if !hits
        return r.pc=n.id && !r.complete ? "Stopped" : (r.complete ? "Skipped" : "—")
    if (n.kind="condition")
        return (r.answers.HasKey(n.id) ? r.answers[n.id] : r.fallback)="true" ? "True  → " . LLARS_FlowDestination(g,n.next) : "False  → " . LLARS_FlowDestination(g,n.alt)
    if (n.kind="repeat_n" || n.kind="repeat_forever")
        return (r.edges.HasKey(n.id . "/" . n.next) ? r.bodies[n.id] : 0) . " iterations"
    if (n.simMode="wait")
        return hits . "×   " . FVTime(n.waitMin*hits,n.waitMax*hits)
    return hits . "×" . (n.simMode="unknown-wait" ? "   variable" : (n.input ? "   input" : ""))
}

FVRouteMap(t,b,first,last)
{
    p := b.p, k := b.w/544, dc := b.dc, g := t.graph
    lanes := t.split ? [t.a,t.b] : [t.a]
    for j,r in lanes
    {
        x := j=1 ? 8 : 277, w := t.split ? 259 : 528
        title := (t.split ? (j=1 ? "A" : "B") : "One pass") . "   •   " . FVTime(r.minMS,r.maxMS) . " known waits"
        LLARS_ReportRect(dc,x*k,4*k,w*k,49*k,LLARS_ThemeBlend(p.panel,p.accent,0.09))
        LLARS_ReportText(dc,(x+6)*k,6*k,(w-9)*k,21*k,title)
        LLARS_ReportText(dc,(x+6)*k,28*k,(w-9)*k,21*k,FVRouteLabel(g,r))
    }
    LLARS_ReportText(dc,12*k,54*k,205*k,22*k,"STEP   /   ACTION")
    LLARS_ReportText(dc,222*k,54*k,151*k,22*k,t.split ? "A  /  visits & waits" : "Visits & waits")
    LLARS_ReportText(dc,382*k,54*k,155*k,22*k,t.split ? "B  /  visits & waits" : "Setup or status")
    Loop, % last-first+1
    {
        id := first+A_Index-1, n := g.nodes[id], y := (80+(A_Index-1)*t.pitch)*k, h := (t.pitch-5)*k
        selected := id=t.selected
        bg := selected ? p.accent : LLARS_ThemeBlend(p.panel,p.text,0.055)
        LLARS_ReportRect(dc,7*k,y,209*k,h,bg)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(selected ? LLARS_ThemeInk(bg) : p.text))
        label := n.step ? n.step . "   " . n.label : (id=1 ? "Start" : "End")
        LLARS_ReportText(dc,13*k,y,198*k,h,(id=t.sim.pc && !t.sim.done ? "▶ " : "") . label)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(p.text))
        if t.sim.seen.HasKey(id)
            LLARS_ReportRect(dc,1*k,y,4*k,h,p.accent)
        for j,r in lanes
        {
            x := j=1 ? 220 : 380, hits := r.hits.HasKey(id) ? r.hits[id] : 0
            if hits
            {
                LLARS_ReportRect(dc,x*k,y,156*k,h,LLARS_ThemeBlend(p.panel,p.accent,0.10))
                if (n.simMode="wait" && n.waitMax>0)
                    LLARS_ReportRect(dc,x*k,y+h-4*k,156*k*n.waitMax*hits/t.peak,4*k,p.accent)
            }
            LLARS_ReportText(dc,(x+3)*k,y,151*k,h,FVRouteCell(t.graph,n,r))
        }
        if !t.split
            LLARS_ReportText(dc,382*k,y,153*k,h,n.summary)
    }
}

FVRouteDetail(t,n)
{
    text := ""
    for j,r in (t.split ? [t.a,t.b] : [t.a])
    {
        hits := r.hits.HasKey(n.id) ? r.hits[n.id] : 0
        text .= (t.split ? (j=1 ? "A   " : "B   ") : "One pass   ") . FVRouteCell(t.graph,n,r)
        if (n.simMode="wait" && hits && r.maxMS)
            text .= "   (" . Round(100*n.waitMax*hits/r.maxMS) . "% of max waits)"
        text .= "`r`n"
    }
    if (n.kind="condition")
        text .= "Click its A or B cell to change that route.`r`n"
    return text
}

FVRouteSummary(t)
{
    result := ""
    for j,r in (t.split ? [t.a,t.b] : [t.a])
    {
        peak := 0, pick := 0
        for id,hits in r.hits
        {
            cost := t.graph.nodes[id].waitMax*hits
            if (cost>peak)
                peak := cost, pick := id
        }
        result .= (t.split ? (j=1 ? "A   " : "B   ") : "") . (r.complete ? "Reached end" : r.status) . "`r`n"
        if pick
            result .= "Largest wait budget: step " . (pick-1) . " • " . FVSeconds(peak) . " s max`r`n"
    }
    if (t.split && t.a.complete && t.b.complete)
    {
        d := t.b.maxMS-t.a.maxMS
        result .= "B minus A (maximum waits): " . (d>0 ? "+" : "") . FVSeconds(d) . " s"
    }
    return result
}

FVBack:
FVStop()
LLARS_FlowState.plan := "", LLARS_FlowState.route := ""
fvT := LLARS_FlowState
fvOld := fvT.sim
fvT.sim := LLARS_FlowNewSimulation(fvT.graph)
Loop, % Max(0,fvOld.visits-(fvOld.done && !fvOld.seen.HasKey(fvT.graph.finish) && fvOld.visits<500 ? 0 : 1))
    if !LLARS_FlowSimStep(fvT.graph,fvT.sim,fvOld.decisions[A_Index])
        break
LLARS_FlowSelectNode(fvT.sim.pc)
fvOld := "", fvT := ""
return

FVMapOpen:
FVMode("map")
return
FVRouteOpen:
FVMode("routes")
return
FVSimOpen:
FVMode("sim")
return

FVFollow:
FVBranch:
fvTarget := LLARS_FlowState.graph.nodes[LLARS_FlowState.selected]
fvDest := A_ThisLabel="FVBranch" ? fvTarget.alt : fvTarget.next
if fvDest
    LLARS_FlowSelectNode(fvDest)
return

FVMode(mode)
{
    global LLARS_FlowState, LLARS_VisualActiveButtons, LLARS_FlowHwnd
    FVStop()
    t := LLARS_FlowState
    if !IsObject(t)
        return
    t.mode := mode, t.compare := mode="routes"
    if !IsObject(LLARS_VisualActiveButtons)
        LLARS_VisualActiveButtons := {}
    tabs := {map:"FVMapTab",routes:"FVRouteTab",sim:"FVSimTab"}
    for key,ctrl in tabs
    {
        GuiControlGet, handle, CreatorFlow:Hwnd, %ctrl%
        if (key=mode)
            LLARS_VisualActiveButtons[handle] := true
        else
            LLARS_VisualActiveButtons.Delete(handle)
        DllCall("InvalidateRect","Ptr",handle,"Ptr",0,"Int",1)
    }
    for _,ctrl in ["FVNext","FVAlt","FVOrder","FVPlayA","FVPlayB","FVRestoreBtn","FVGuide","FVRun","FVStep","FVUndo","FVReset","FVYes","FVNo","FVResult","LLARS_FlowStatus","LLARS_FlowTrace","FVSpeedLabel","FVSpeed","FVExpand","FVTarget","FVUpcoming"]
        GuiControl, CreatorFlow:Hide, %ctrl%
    for _,ctrl in ["LLARS_FlowDetails","FVJump"]
        GuiControl, % "CreatorFlow:" . (mode="sim" ? "Hide" : "Show"), %ctrl%
    GuiControl, CreatorFlow:Move, FVSection, % mode="sim" ? "w207" : "w324"
    show := mode="sim" ? ["FVUndo","FVReset","FVResult","LLARS_FlowStatus","LLARS_FlowTrace","FVSpeedLabel","FVSpeed","FVExpand","FVTarget","FVUpcoming"] : (t.compare ? ["FVGuide","FVPlayA"] : ["FVGuide","FVOrder"])
    if (t.compare && t.split)
        show.Push("FVPlayB","FVRestoreBtn")
    for _,ctrl in show
        GuiControl, CreatorFlow:Show, %ctrl%
    GuiControl, CreatorFlow:, FVSection, % mode="sim" ? "Activity log" : (t.compare ? "Timing summary" : "Follow the logic")
    GuiControl, CreatorFlow:, FVStats, % !t.graph.valid ? t.graph.issue : t.summary . (mode="sim" ? "     •     Preview only. No input is sent." : (t.compare ? (t.split ? "     •     Click an If cell to change a route." : "     •     Bars compare total waits.") : "     •     Select an action to see its setup and where it leads."))
    LLARS_FlowSelectNode(mode="sim" ? t.sim.pc : t.selected)
    DllCall("RedrawWindow","Ptr",LLARS_FlowHwnd,"Ptr",0,"Ptr",0,"UInt",0x185)
}

FVMapDetail(t,n)
{
    global LLARS_FlowState
    g := t.graph
    if (t.mode="sim")
        return
    if t.compare
    {
        GuiControl, CreatorFlow:, FVGuide, % FVRouteSummary(t)
        return
    }
    if (n.kind="condition")
        msg := "If true, go to " . LLARS_FlowNodeName(g,n.next) . ".`nIf false, go to " . LLARS_FlowNodeName(g,n.alt) . "."
    else if (n.kind="repeat_n")
        msg := "Run the block " . n.count . " times, then leave the loop. Follow either path to inspect it."
    else if (n.kind="repeat_forever")
        msg := "The block repeats until a break or a stop. Inspect the steps inside for an exit."
    else if (n.kind="end")
        msg := "This completes one pass. The script can repeat it for the requested number of runs."
    else if (n.kind="custom" || n.kind="opaque")
        msg := "The next action depends on code the simulator cannot evaluate. Review this step in Creator."
    else if (n.kind="start")
        msg := "Start with the first step. Follow the arrows down the map. Side arrows show jumps and returns."
    else
        msg := (n.next<n.id ? "Returns to " : "Continues to ") . LLARS_FlowNodeName(g,n.next) . "."
    GuiControl, CreatorFlow:, FVGuide, %msg%
    GuiControl, CreatorFlow:Hide, FVAlt
    GuiControl, CreatorFlow:Hide, FVNext
    if n.next
    {
        GuiControl, CreatorFlow:Move, FVNext, % n.alt ? "w158" : "w324"
        GuiControl, CreatorFlow:, FVNext, % (n.kind="condition" ? "True" : (n.alt ? "Repeat" : "Go to")) . "  →  " . LLARS_FlowDestination(g,n.next)
        GuiControl, CreatorFlow:Show, FVNext
    }
    if n.alt
    {
        GuiControl, CreatorFlow:, FVAlt, % (n.kind="condition" ? "False" : "Exit") . "  →  " . LLARS_FlowDestination(g,n.alt)
        GuiControl, CreatorFlow:Show, FVAlt
    }
}

FVRestore:
FVStop()
LLARS_FlowState.plan := "", LLARS_FlowState.route := ""
LLARS_FlowState.left := {}, LLARS_FlowState.right := {}
FVCompare(LLARS_FlowState)
LLARS_FlowState.sim := LLARS_FlowNewSimulation(LLARS_FlowState.graph)
LLARS_FlowSelectNode(LLARS_FlowState.selected)
return

FVRunA:
FVRunB:
if (LLARS_FlowState.revision!=GeneratorFlowRevision)
{
    GuiControl, CreatorFlow:, FVGuide, Draft changed. Refresh draft before simulating.
    return
}
LLARS_FlowState.plan := A_ThisLabel="FVRunB" ? LLARS_FlowState.b : LLARS_FlowState.a
LLARS_FlowState.route := LLARS_FlowState.split ? (A_ThisLabel="FVRunB" ? "Route B" : "Route A") : ""
LLARS_FlowState.sim := LLARS_FlowNewSimulation(LLARS_FlowState.graph)
FVMode("sim")
FVToggle()
return

FVStoryMap(t,b,first,last)
{
    k := b.w/544, dc := b.dc, p := b.p, pitch := t.pitch*k, g := t.graph
    forPass := t.mode="sim"
    Loop, % last-first+1
    {
        i := first+A_Index-1, n := g.nodes[i], y := (i-first+0.5)*pitch
        for _,dest in [n.next,n.alt]
        {
            if !dest
                continue
            color := forPass && t.sim.edges.HasKey(i . "/" . dest) ? p.accent : p.muted
            if (dest=i+1)
            {
                LLARS_ReportLine(dc,31*k,y,31*k,y+pitch,color,2)
                tip := y+pitch/2+4*k
                for _,sign in [-1,1]
                    LLARS_ReportLine(dc,(31+sign*4)*k,tip-5*k,31*k,tip,color,2)
                continue
            }
            yy := Max(0,Min(b.h-1,y+(dest-i)*pitch)), lane := (531-Min(5,n.depth)*9)*k
            LLARS_ReportLine(dc,476*k,y,lane,y,color,2)
            LLARS_ReportLine(dc,lane,y,lane,yy,color,2)
            if (dest>=first && dest<=last)
            {
                LLARS_ReportLine(dc,lane,yy,476*k,yy,color,2)
                for _,sign in [-1,1]
                    LLARS_ReportLine(dc,483*k,yy+sign*4*k,476*k,yy,color,2)
            }
        }
    }
    Loop, % last-first+1
    {
        i := first+A_Index-1, n := g.nodes[i], y := 5*k+(i-first)*pitch, h := pitch-10*k
        chosen := i=t.selected, seen := forPass && t.sim.seen.HasKey(i)
        edge := n.alt ? n.alt : n.next
        jump := edge && edge!=i+1
        endcap := !n.step
        tone := endcap ? LLARS_ThemeSemantic("success",p) : (n.kind="condition" || n.alt ? LLARS_ThemeSemantic("warning",p) : (n.simMode="wait" ? p.muted : p.accent))
        bg := chosen ? p.accent : LLARS_ThemeBlend(p.panel,seen ? p.accent : p.text,seen ? 0.15 : 0.055)
        if (!chosen && LLARS_ThemeContrast(p.text,bg)<4.5)
            bg := p.panel
        right := t.split || t.loops ? 476 : 531
        left := 54+Min(4,n.depth)*12
        LLARS_ReportRect(dc,left*k,y,(right-left)*k,h,bg)
        LLARS_ReportRect(dc,left*k,y,4*k,h,chosen ? LLARS_ThemeInk(bg) : tone)
        LLARS_ReportRect(dc,13*k,y,36*k,h,tone)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(LLARS_ThemeInk(tone)))
        badge := n.step ? n.step : (i=1 ? "▶" : "■")
        LLARS_ReportText(dc,13*k,y,36*k,h,badge,0x8025)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(chosen ? LLARS_ThemeInk(bg) : p.text))
        verb := endcap ? (i=1 ? "Start" : "End") : n.label
        target := endcap ? (i=1 ? "Begin one pass" : "Pass complete") : n.summary
        if (n.simMode="wait" && StrLen(n.waitMin . ""))
            target := FVTime(n.waitMin,n.waitMax)
        if (forPass && !endcap)
            verb := FVActionText(n)
        if (forPass && n.simMode="wait")
            target := n.waitContext!="" ? n.waitContext : n.summary
        if (n.kind="condition")
            target := "True → " . LLARS_FlowDestination(g,n.next)
        if (n.kind="repeat_n")
            target := n.count . " times"
        if (forPass && i=t.sim.pc && !t.sim.done && n.step)
            verb := "▶ " . verb
        else if (seen && !chosen)
            verb := "✓ " . verb
        labelW := n.kind="condition" || (forPass && n.simMode="wait") ? 205 : 145
        LLARS_ReportText(dc,(left+13)*k,y,labelW*k,h,verb)
        LLARS_ReportText(dc,(left+labelW+19)*k,y,Max(10,right-left-labelW-(jump ? 116 : 29))*k,h,target)
        if jump
        {
            tag := (n.kind="condition" ? "False" : (n.alt || n.kind="break" ? "Exit" : (edge<i ? "Back" : "Skip"))) . " → " . LLARS_FlowDestination(g,edge)
            LLARS_ReportText(dc,(right-93)*k,y,84*k,h,tag,0x8026)
        }
    }
}

FVReleaseTabs()
{
    global LLARS_VisualActiveButtons, LLARS_FlowHwnd
    FVStop()
    if (!LLARS_FlowHwnd || !IsObject(LLARS_VisualActiveButtons) || !DllCall("IsWindow","Ptr",LLARS_FlowHwnd))
        return
    for _,ctrl in ["FVMapTab","FVRouteTab","FVSimTab"]
    {
        GuiControlGet, handle, CreatorFlow:Hwnd, %ctrl%
        if handle
            LLARS_VisualActiveButtons.Delete(handle)
    }
}
