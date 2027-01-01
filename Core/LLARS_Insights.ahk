; Script Insights records one accepted runtime session in memory.
; Metrics describe observed LLARS events, not game-side outcomes.

LLARS_InsightsBegin(family, requestedRuns := "", requestedMS := "", startTick := "", startWall := "")
{
    global LLARS_InsightsActive, LLARS_InsightsLatest
    static serial := 0
    global LLARS_DiagnosticWarnings, LLARS_DiagnosticErrors, LLARS_CONFIG_FILE, LLARS_ROOT, LLARS_SCRIPT_TYPE
    LLARS_InsightsClose()
    if IsObject(LLARS_InsightsActive)
        LLARS_InsightsFinalize("Interrupted", "Another run started before this session was finalized.")
    if (startTick = "")
        startTick := LLARS_NowMS()
    if (startWall = "")
        startWall := A_Now
    serial += 1
    chance := ""
    if (family = "RunCount")
    {
        sleepEnabled := Trim(LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Random Sleep", "option", "false")) = "true"
        rawChance := LLARS_ConfigReadFile(LLARS_CONFIG_FILE, "Random Sleep", "chance", "")
        if !sleepEnabled
            chance := 0
        else if RegExMatch(rawChance, "^\d+(\.\d+)?$") && rawChance >= 0 && rawChance <= 100
            chance := rawChance + 0
    }
    LLARS_InsightsActive := {id:serial, version:LLARS_GetVersion(LLARS_ROOT)
        , title:LLARS_DisplayScriptName(), variant:LLARS_HistoryVariant(LLARS_ROOT,A_ScriptFullPath), family:family, scriptType:LLARS_SCRIPT_TYPE, requestedRuns:requestedRuns, requestedMS:requestedMS
        , started:startWall, startTick:startTick, pauseAt:"", pausedMS:0, cycles:0
        , cycleMS:0, minCycle:"", maxCycle:"", samples:[], pauseSamples:[], loopOpen:false
        , timeline:[{at:0,kind:"S",loop:0,value:0}], timelineDropped:0
        , minutes:{}, counting:true, clicks:0, sends:0, pauses:0
        , sleepOff:(family="RunCount" && !sleepEnabled), chance:chance, sleeps:0, scheduledSleepMS:0
        , warningBase:LLARS_DiagnosticWarnings+0, errorBase:LLARS_DiagnosticErrors+0}
}

LLARS_InsightsStopCounting()
{
    global LLARS_InsightsActive
    if IsObject(LLARS_InsightsActive)
        LLARS_InsightsActive.counting := false
}

LLARS_InsightsPausedAt(s,now)
{
    return s.pausedMS + (StrLen(s.pauseAt . "") ? Max(0,now-s.pauseAt) : 0)
}

LLARS_InsightsLoopBegin(now)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if IsObject(s)
    {
        s.loopPauseBase := LLARS_InsightsPausedAt(s,now), s.loopStartTick := now
        s.loopOpen := true
        LLARS_TimelineAdd(s,"B",0,now)
    }
}

LLARS_InsightsMarkPrime(section,scope)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if (scope!="script" || !IsObject(s) || s.family!="RunCount" || !s.loopOpen || s.cycles || s.pendingPrime)
        return
    section := LLARS_ConfigCanonicalBankSection(Trim(section))
    if (RegExMatch(section,"i)^(.+) Prime$",part) && LLARS_ConfigSectionExists(part1 . " Main"))
    {
        s.pendingPrime := true
        LLARS_TimelineAdd(s,"P",0,LLARS_NowMS())
    }
}

LLARS_InsightsLoopEnd(duration,now)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if (!IsObject(s) || s.family != "RunCount" || !s.loopOpen)
        return
    s.loopOpen := false
    duration := Max(0, duration+0)
    pause := Min(duration,Max(0,LLARS_InsightsPausedAt(s,now)-s.loopPauseBase))
    s.cycles += 1
    LLARS_TimelineAdd(s,"L",duration,now,s.cycles)
    LLARS_InsightsActivity(s,"loops")
    if (s.cycles=1 && s.pendingPrime)
    {
        s.primeMS := duration
        s.primePauseMS := pause
        return
    }
    s.cycleMS += duration
    s.minCycle := (LLARS_TimedLoops(s)=1 ? duration : Min(s.minCycle,duration))
    s.maxCycle := (LLARS_TimedLoops(s)=1 ? duration : Max(s.maxCycle,duration))
    ; Normal RunCount accepts at most 1,000 cycles. Keep hostile/custom
    ; calls bounded as well without changing the aggregate measurements.
    if (s.samples.Length() < 1000)
    {
        s.samples.Push(duration)
        s.pauseSamples.Push(pause)
    }
}

LLARS_InsightsPause(paused)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if !IsObject(s)
        return
    previousCritical := A_IsCritical
    Critical, On
    now := LLARS_NowMS()
    if (paused && !StrLen(s.pauseAt . ""))
    {
        s.pauses++
        s.pauseAt := now
        LLARS_TimelineAdd(s,"U",0,now)
    }
    else if (!paused && StrLen(s.pauseAt . ""))
    {
        s.pausedMS += Max(0, now-s.pauseAt)
        LLARS_TimelineAdd(s,"C",Max(0,now-s.pauseAt),now)
        s.pauseAt := ""
    }
    Critical, % previousCritical ? previousCritical : "Off"
}

LLARS_InsightsRandomSleep(duration)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if !IsObject(s)
        return
    s.sleeps += 1
    s.scheduledSleepMS += Max(0,duration+0)
}

; Detach the active object once. Call after existing run cleanup, but before
; opening a dialog. Error messages and safety actions are owned by callers.
LLARS_InsightsFinalize(outcome, reason := "", custom := "", endTick := "", endWall := "")
{
    global LLARS_InsightsActive, LLARS_InsightsLatest, LLARS_ROOT
    global LLARS_DiagnosticWarnings, LLARS_DiagnosticErrors
    s := LLARS_InsightsActive
    if !IsObject(s)
        return false
    previousCritical := A_IsCritical
    Critical, On
    ; Recheck ownership in case another thread finalized before Critical.
    if (!IsObject(LLARS_InsightsActive) || LLARS_InsightsActive.id != s.id)
    {
        if previousCritical
            Critical, %previousCritical%
        else
            Critical, Off
        return false
    }
    now := StrLen(endTick . "") ? endTick : LLARS_NowMS()
    LLARS_InsightsActive := ""
    s.ended := StrLen(endWall . "") ? endWall : A_Now
    s.elapsedMS := Max(0, now-s.startTick)
    if (StrLen(s.pauseAt . ""))
    {
        s.pausedMS += Max(0, now-s.pauseAt)
        LLARS_TimelineAdd(s,"H",Max(0,now-s.pauseAt),now)
    }
    if (s.loopOpen && s.family="RunCount")
        LLARS_TimelineAdd(s,"Q",Max(0,now-s.loopStartTick),now,s.cycles+1)
    s.pausedMS := Min(s.elapsedMS,s.pausedMS)
    s.pauseAt := ""
    s.outcome := outcome
    LLARS_TimelineFinish(s)
    s.reason := reason
    s.warnings := Max(0,LLARS_DiagnosticWarnings-s.warningBase)
    s.errors := Max(0,LLARS_DiagnosticErrors-s.errorBase)
    s.custom := IsObject(custom) ? custom.Clone() : []
    s.custom.Push(["Mouse clicks",s.clicks],["Keyboard sends",s.sends],["Pauses",s.pauses])
    s.presented := false
    LLARS_InsightsLatest := s
    if previousCritical
        Critical, %previousCritical%
    else
        Critical, Off
    try
        s.previous := LLARS_InsightsBaseline(s,LLARS_ROOT)
    catch
        s.previous := ""
    s.metrics := LLARS_InsightsProfile(s)
    s.baseline := LLARS_InsightsProfile(s.previous)
    try
        s.history := LLARS_HistorySave(LLARS_ROOT,s)
    catch
        s.history := "failed"
    return true
}

LLARS_InsightsBaseline(s,root)
{
    if (s.outcome!="Completed" || s.variant="" || !LLARS_HistoryConfig(root).enabled)
        return ""
    for _,old in LLARS_HistoryRead(root,bad,s)
        return old
    return ""
}

LLARS_InsightsActivity(s,kind)
{
    if (kind!="loops")
        s[kind] += 1
    minute := 1+Floor(Max(0,LLARS_NowMS()-s.startTick)/60000)
    if (minute>1440)
        return
    if !s.minutes.HasKey(minute)
        s.minutes[minute] := {clicks:0,sends:0,loops:0}
    s.minutes[minute][kind] += 1
}


; Tokens bind an observed wait to the original session. An interrupted or
; replaced run never receives a fabricated wait-return event.
LLARS_TimelineWaitBegin(kind,requested)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if !IsObject(s)
        return ""
    now := LLARS_NowMS(), loopNumber := s.family="RunCount" && s.loopOpen ? s.cycles+1 : 0
    LLARS_TimelineAdd(s,kind,requested,now,loopNumber)
    return {id:s.id,tick:now,loop:loopNumber}
}

LLARS_TimelineWaitEnd(token,kind)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if (!IsObject(token) || !IsObject(s) || s.id!=token.id)
        return
    now := LLARS_NowMS()
    LLARS_TimelineAdd(s,kind,now-token.tick,now,token.loop)
}

LLARS_TimelineDiagnostic(kind,category)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if !IsObject(s)
        return
    code := kind="warning" || kind="blocked" ? "D" : (kind="error" ? "E" : (kind="recovery" || kind="recovered" ? "R" : ""))
    if (code="")
        return
    for i,label in LLARS_TimelineCategories()
        if (label=category)
        {
            LLARS_TimelineAdd(s,code,i,LLARS_NowMS())
            return
        }
}

LLARS_TimelineSpanBegin()
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if (!IsObject(s) || !s.counting || s.timelineClosed)
        return ""
    return {id:s.id,tick:LLARS_NowMS(),loop:s.family="RunCount" && s.loopOpen ? s.cycles+1 : 0}
}

LLARS_TimelineSpanEnd(ByRef token,kind)
{
    global LLARS_InsightsActive
    s := LLARS_InsightsActive
    if (IsObject(token) && IsObject(s) && s.id=token.id && !s.timelineClosed)
    {
        now := LLARS_NowMS()
        LLARS_TimelineAdd(s,kind,Max(0,now-token.tick),now,token.loop)
    }
    token := ""
}
