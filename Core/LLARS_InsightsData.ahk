LLARS_HistoryConfig(root)
{
    cfg := LLARS_PreferencesFile()
    enabled := LLARS_ConfigReadFile(cfg,"Script Insights","History","true") = "true"
    limit := LLARS_ConfigReadFile(cfg,"Script Insights","Retention","All")
    if !(limit="All" || limit=25 || limit=50 || limit=100 || limit=200 || limit=500 || limit=1000)
        limit := "All"
    return {enabled:enabled,limit:limit,folder:LLARS_StorageHistoryFolder(),config:cfg}
}

LLARS_HistoryFields()
{
    return ["started","ended","version","title","variant","family","scriptType","outcome","elapsedMS","pausedMS"
        ,"requestedRuns","requestedMS","cycles","cycleMS","minCycle","maxCycle","chance","sleeps","scheduledSleepMS","warnings","errors"]
}

LLARS_HistoryClean(value)
{
    return SubStr(RegExReplace(value . "", "[\x00-\x1F\x7F]", " "),1,180)
}

LLARS_HistoryVariant(root,path)
{
    prefix := RTrim(root,"\") . "\"
    if (root="" || InStr(path,prefix)!=1)
        return ""
    relative := SubStr(path,StrLen(prefix)+1)
    if (StrLen(relative)>180)
        return ""
    return LLARS_HistoryClean(relative)
}

LLARS_HistoryCounters()
{
    return ["Trees clicked","Resources clicked","Deposits clicked","Mouse clicks","Keyboard sends","Pauses"]
}

LLARS_TimedLoops(s)
{
    return s.HasKey("timedCount") ? s.timedCount : s.cycles-s.HasKey("primeMS")
}

LLARS_SameTiming(a,b)
{
    return a.HasKey("primeMS")=b.HasKey("primeMS")
}

LLARS_TimingBasis(s)
{
    return s.family!="RunCount" ? "N/A" : s.HasKey("primeMS") ? "Main" : s.legacy ? "All (legacy)" : "All"
}

LLARS_InsightsCanAdjust(s)
{
    return IsObject(s) && (s.pausedMS=0 || (IsObject(s.pauseSamples) && s.pauseSamples.Length()=s.samples.Length() && s.samples.Length()=LLARS_TimedLoops(s)))
}

LLARS_InsightsDefaultTiming(s)
{
    return LLARS_InsightsCanAdjust(s) ? "Uninterrupted only" : "Elapsed time"
}

LLARS_InsightsCommonTiming(a,b,requested:="")
{
    if (requested="")
        requested := "Uninterrupted only"
    if (requested!="Elapsed time" && (!LLARS_InsightsCanAdjust(a) || !LLARS_InsightsCanAdjust(b)))
        return "Elapsed time"
    return requested
}

LLARS_InsightsLoopNumber(s,i)
{
    return IsObject(s.loopNumbers) ? s.loopNumbers[i] : i+s.HasKey("primeMS")
}

LLARS_InsightsTimingView(s,mode)
{
    if !IsObject(s)
        return ""
    result := s.Clone()
    if (s.family!="RunCount")
        return result
    if (mode="")
        mode := LLARS_InsightsDefaultTiming(s)
    if !LLARS_InsightsCanAdjust(s)
        mode := "Elapsed time"
    result.timingMode := mode
    result.loopNumbers := [], result.viewPauses := []
    result.samples := []
    adjusted := mode!="Elapsed time" && s.pausedMS>0
    sum := 0, lo := "", hi := ""
    for i,ms in s.samples
    {
        pause := IsObject(s.pauseSamples) ? s.pauseSamples[i] : (s.pausedMS=0 ? 0 : "")
        if (mode="Uninterrupted only" && pause>0)
            continue
        value := adjusted && mode="Active time" ? Max(0,ms-pause) : ms
        result.samples.Push(value)
        result.loopNumbers.Push(i+s.HasKey("primeMS"))
        result.viewPauses.Push(pause)
        sum += value
        lo := result.samples.Length()=1 ? value : Min(lo,value)
        hi := result.samples.Length()=1 ? value : Max(hi,value)
    }
    if adjusted
    {
        result.timedCount := result.samples.Length()
        result.cycleMS := sum, result.minCycle := lo, result.maxCycle := hi
        if s.HasKey("primeMS")
            result.primeMS := mode="Uninterrupted only" && s.primePauseMS>0 ? "" : (mode="Active time" ? Max(0,s.primeMS-s.primePauseMS) : s.primeMS)
    }
    return result
}

LLARS_HistoryEncode(s, includeTimeline := true)
{
    hasPause := IsObject(s.pauseSamples)
    timeline := includeTimeline && hasPause ? LLARS_TimelineEncode(s) : ""
    line := timeline!="" ? "LLARS-SESSION-5" : (hasPause ? "LLARS-SESSION-4" : "LLARS-SESSION-3")
    for _,key in LLARS_HistoryFields()
        line .= "`t" . LLARS_HistoryClean(s[key])
    samples := ""
    for i,ms in s.samples
    {
        if (i>1000)
            break
        samples .= (i=1 ? "" : ",") . Round(Max(0,ms))
    }
    line .= "`t" . samples
    for _,name in LLARS_HistoryCounters()
    {
        value := ""
        for _,item in s.custom
            if (item[1]=name && RegExMatch(item[2] . "","^\d{1,12}$"))
                value := item[2]
        line .= "`t" . value
    }
    line .= "`t" . s.primeMS
    if hasPause
    {
        pauses := ""
        for i,ms in s.pauseSamples
            pauses .= (i=1 ? "" : ",") . Round(Max(0,ms))
        line .= "`t" . pauses . "`t" . s.primePauseMS
    }
    if (timeline!="")
        line .= "`t" . timeline
    return line . "`tEND"
}

LLARS_HistoryDecode(line)
{
    fields := StrSplit(line,"`t")
    keys := LLARS_HistoryFields()
    hasTimeline := fields[1]="LLARS-SESSION-5"
    hasPause := hasTimeline || fields[1]="LLARS-SESSION-4"
    hasPhase := hasPause || fields[1]="LLARS-SESSION-3"
    count := fields[1]="LLARS-SESSION-1" ? 3 : ((hasPhase || fields[1]="LLARS-SESSION-2") ? LLARS_HistoryCounters().Length() : 0)
    if (!count || fields.Length()!=keys.Length()+count+3+hasPhase+2*hasPause+hasTimeline || fields[fields.Length()]!="END")
        return ""
    s := {samples:[],custom:[]}
    for i,key in keys
        s[key] := fields[i+1]
    if (!RegExMatch(s.started,"^\d{14}$") || !RegExMatch(s.ended,"^\d{14}$") || s.title="" || StrLen(s.title)>180)
        return ""
    if (s.variant!="" && (StrLen(s.variant)>180 || RegExMatch(s.variant,"i)^(?:[a-z]:|[\\/])") || InStr(s.variant,"..\")))
        return ""
    if !RegExMatch(s.family,"^(RunCount|Timer|UntilDone)$") || !RegExMatch(s.outcome,"^(Completed|Interrupted|Error|Stopped)$")
        return ""
    for _,key in ["elapsedMS","pausedMS","cycles","cycleMS","sleeps","scheduledSleepMS","warnings","errors"]
    {
        if !RegExMatch(s[key],"^\d{1,15}(\.\d{1,6})?$")
            return ""
        s[key] += 0
    }
    for _,key in ["requestedRuns","requestedMS","minCycle","maxCycle","chance"]
    {
        if (s[key] != "" && !RegExMatch(s[key],"^\d{1,15}(\.\d{1,6})?$"))
            return ""
    }
    if (s.pausedMS>s.elapsedMS || s.cycles>1000000 || s.cycles!=Floor(s.cycles))
        return ""
    sampleText := fields[keys.Length()+2]
    if (sampleText!="")
    {
        for _,value in StrSplit(sampleText,",")
        {
            if (s.samples.Length()>=1000 || !RegExMatch(value,"^\d{1,15}$"))
                return ""
            s.samples.Push(value+0)
        }
    }
    s.legacy := !hasPhase
    if hasPhase
    {
        prime := fields[fields.Length()-1-2*hasPause-hasTimeline]
        if StrLen(prime)
        {
            if (s.family!="RunCount" || !s.cycles || !RegExMatch(prime,"^\d{1,15}(\.\d{1,6})?$"))
                return ""
            s.primeMS := prime+0
        }
    }
    if (s.samples.Length()>LLARS_TimedLoops(s))
        return ""
    if hasPause
    {
        s.pauseSamples := [], totalPause := 0
        pauseText := fields[fields.Length()-2-hasTimeline]
        if StrLen(pauseText)
            for i,value in StrSplit(pauseText,",")
            {
                if (i>s.samples.Length() || !RegExMatch(value,"^\d{1,15}$") || value+0>s.samples[i])
                    return ""
                s.pauseSamples.Push(value+0)
                totalPause += value
            }
        if (s.pauseSamples.Length()!=s.samples.Length())
            return ""
        primePause := fields[fields.Length()-1-hasTimeline]
        if s.HasKey("primeMS")
        {
            if (!RegExMatch(primePause,"^\d{1,15}$") || primePause+0>s.primeMS)
                return ""
            s.primePauseMS := primePause+0
            totalPause += s.primePauseMS
        }
        else if StrLen(primePause)
            return ""
        if (totalPause>s.pausedMS)
            return ""
    }
    for i,name in LLARS_HistoryCounters()
    {
        if (i>count)
            break
        value := fields[keys.Length()+2+i]
        if (value!="")
        {
            if !RegExMatch(value,"^\d{1,12}$")
                return ""
            s.custom.Push([name,value+0])
        }
    }
    if hasTimeline
        s.timelineInvalid := !LLARS_TimelineDecode(fields[fields.Length()-1],s)
    return s
}

LLARS_HistoryNames(folder)
{
    if (folder = "" || LLARS_StorageReparse(folder))
        return []
    names := ""
    Loop, Files, % folder . "\session-*.tsv", F
    {
        if LLARS_StorageHistoryName(A_LoopFileName) && !LLARS_StorageReparse(A_LoopFileFullPath)
            names .= A_LoopFileName . "`n"
    }
    Sort, names, R
    return names = "" ? [] : StrSplit(RTrim(names,"`n"),"`n")
}

LLARS_HistoryPrune(settings)
{
    if (settings.limit = "All")
        return true
    if (settings.folder = "" || LLARS_StorageReparse(settings.folder))
        return false
    lock := LLARS_StorageLock()
    if (!lock)
        return false
    try
    {
        ok := true
        for i,name in LLARS_HistoryNames(settings.folder)
        {
            if (i<=settings.limit || name="")
                continue
            if !LLARS_StorageDeleteTemp(settings.folder . "\" . name)
                ok := false
        }
        return ok
    }
    finally
    {
        LLARS_StorageUnlock(lock)
    }
}

LLARS_HistorySave(root,s)
{
    settings := LLARS_HistoryConfig(root)
    if !settings.enabled
        return "off"
    if !IsObject(s)
        return "failed"
    line := LLARS_HistoryEncode(s)
    if (StrPut(line,"UTF-8")>65536)
        line := LLARS_HistoryEncode(s,false)
    if !IsObject(LLARS_HistoryDecode(line))
        return "failed"
    if (settings.folder = "" || LLARS_StorageReparse(settings.folder) || !LLARS_StorageEnsureDirectory(settings.folder))
        return "failed"
    name := "session-" . s.ended . "-" . DllCall("GetCurrentProcessId","UInt") . "-" . A_TickCount . "-" . s.id . ".tsv"
    dest := settings.folder . "\" . name
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previousCritical%
        return "failed"
    }
    try
    {
        settings := LLARS_HistoryConfig(root)
        if !settings.enabled
            return "off"
        if !LLARS_WriteTextAtomic(dest,line)
            return "failed"
        return LLARS_HistoryPrune(settings) ? "saved" : "prune_failed"
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
    }
}

LLARS_HistoryRead(root,ByRef rejected,match := "")
{
    settings := LLARS_HistoryConfig(root), list := [], rejected := 0
    if (settings.folder = "" || LLARS_StorageReparse(settings.folder))
        return list
    for _,name in LLARS_HistoryNames(settings.folder)
    {
        if (name="")
            continue
        path := settings.folder . "\" . name
        FileGetSize, size, %path%
        if (ErrorLevel || size>65536)
        {
            rejected++
            continue
        }
        FileRead, line, *P65001 %path%
        s := ErrorLevel ? "" : LLARS_HistoryDecode(line)
        if !IsObject(s)
        {
            rejected++
            continue
        }
        if IsObject(match) && !(s.outcome="Completed" && s.variant=match.variant && s.family=match.family
            && s.scriptType=match.scriptType && LLARS_SameTiming(match,s) && s.ended<=match.started)
            continue
        s.file := name
        list.Push(s)
        if IsObject(match)
            break
    }
    return list
}

LLARS_HistoryCSVCell(value)
{
    q := Chr(34), value := value . ""
    if RegExMatch(value,"^\s*[=+@-]")
        value := "'" . value
    return q . StrReplace(value,q,q . q) . q
}

LLARS_HistoryCSV(records)
{
    keys := LLARS_HistoryFields()
    keys.Push("samples")
    for _,name in LLARS_HistoryCounters()
        keys.Push(name)
    keys.Push("primeMS","pauseSamples","primePauseMS","timedLoops","timingBasis")
    text := ""
    for i,key in keys
        text .= (i=1 ? "" : ",") . LLARS_HistoryCSVCell(key)
    text .= "`r`n"
    for _,s in records
    {
        cols := StrSplit(LLARS_HistoryEncode(s,false),"`t")
        cols.Pop()
        if !IsObject(s.pauseSamples)
            cols.Push("","")
        cols.Push(LLARS_TimedLoops(s),LLARS_TimingBasis(s))
        for i,key in keys
            text .= (i=1 ? "" : ",") . LLARS_HistoryCSVCell(cols[i+1])
        text .= "`r`n"
    }
    return text
}

LLARS_HistoryJSONQuote(value)
{
    q := Chr(34)
    return q . StrReplace(StrReplace(LLARS_HistoryClean(value),"\","\\"),q,"\" . q) . q
}

LLARS_HistoryJSON(records)
{
    q := Chr(34), text := "{""schema"":3,""sessions"":["
    for i,s in records
    {
        text .= (i=1 ? "" : ",") . "{"
        for j,key in LLARS_HistoryFields()
        {
            value := s[key]
            numeric := RegExMatch(key,"^(elapsedMS|pausedMS|requestedRuns|requestedMS|cycles|cycleMS|minCycle|maxCycle|chance|sleeps|scheduledSleepMS|warnings|errors)$")
            text .= (j=1 ? "" : ",") . q . key . q . ":" . (numeric ? (value="" ? "null" : value+0) : LLARS_HistoryJSONQuote(value))
        }
        text .= ",""primeMS"":" . (s.HasKey("primeMS") ? s.primeMS+0 : "null") . ",""timedLoops"":" . LLARS_TimedLoops(s) . ",""timingBasis"":" . LLARS_HistoryJSONQuote(LLARS_TimingBasis(s))
        text .= ",""samples"":["
        for j,value in s.samples
            text .= (j=1 ? "" : ",") . (value+0)
        text .= "],""pauseSamples"":"
        if IsObject(s.pauseSamples)
        {
            text .= "["
            for j,value in s.pauseSamples
                text .= (j=1 ? "" : ",") . (value+0)
            text .= "]"
        }
        else
            text .= "null"
        text .= ",""primePauseMS"":" . (s.HasKey("primePauseMS") ? s.primePauseMS+0 : "null")
        text .= ",""counters"":{"
        for j,item in s.custom
            text .= (j=1 ? "" : ",") . LLARS_HistoryJSONQuote(item[1]) . ":" . (item[2]+0)
        text .= "}}"
    }
    return text . "]}"
}

LLARS_ReportBitmap(hwnd)
{
    VarSetCapacity(rc,16,0)
    if !DllCall("GetClientRect","Ptr",hwnd,"Ptr",&rc)
        return ""
    w := NumGet(rc,8,"Int"), h := NumGet(rc,12,"Int")
    if (w<10 || h<10 || w>4096 || h>4096)
        return ""
    screen := DllCall("GetDC","Ptr",0,"Ptr")
    if !screen
        return ""
    dc := DllCall("gdi32\CreateCompatibleDC","Ptr",screen,"Ptr")
    bmp := DllCall("gdi32\CreateCompatibleBitmap","Ptr",screen,"Int",w,"Int",h,"Ptr")
    DllCall("ReleaseDC","Ptr",0,"Ptr",screen)
    if (!dc || !bmp)
    {
        if dc
            DllCall("gdi32\DeleteDC","Ptr",dc)
        if bmp
            DllCall("gdi32\DeleteObject","Ptr",bmp)
        return ""
    }
    old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
    if (!old || old = -1)
    {
        DllCall("gdi32\DeleteDC","Ptr",dc)
        DllCall("gdi32\DeleteObject","Ptr",bmp)
        return ""
    }
    p := LLARS_Theme()
    LLARS_ReportRect(dc,0,0,w,h,p.panel)
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",1)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(p.text))
    font := DllCall("gdi32\CreateFontW","Int",-Round(13*A_ScreenDPI/96),"Int",0,"Int",0,"Int",0,"Int",400,"UInt",0,"UInt",0,"UInt",0,"UInt",1,"UInt",0,"UInt",0,"UInt",5,"UInt",0,"WStr","Segoe UI","Ptr")
    prevFont := font ? DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr") : 0
    if (font && (!prevFont || prevFont = -1))
    {
        DllCall("gdi32\DeleteObject","Ptr",font)
        font := 0, prevFont := 0
    }
    return {dc:dc,bmp:bmp,old:old,w:w,h:h,p:p,font:font,prevFont:prevFont}
}
LLARS_ReportRect(dc,x,y,w,h,color)
{
    VarSetCapacity(rc,16,0)
    NumPut(Round(x),rc,0,"Int"),NumPut(Round(y),rc,4,"Int"),NumPut(Round(x+w),rc,8,"Int"),NumPut(Round(y+h),rc,12,"Int")
    brush := DllCall("gdi32\CreateSolidBrush","UInt",LLARS_ThemeRef(color),"Ptr")
    DllCall("user32\FillRect","Ptr",dc,"Ptr",&rc,"Ptr",brush)
    DllCall("gdi32\DeleteObject","Ptr",brush)
}
LLARS_ReportLine(dc,x1,y1,x2,y2,color,width:=1)
{
    pen := DllCall("gdi32\CreatePen","Int",0,"Int",width,"UInt",LLARS_ThemeRef(color),"Ptr")
    old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",pen,"Ptr")
    DllCall("gdi32\MoveToEx","Ptr",dc,"Int",Round(x1),"Int",Round(y1),"Ptr",0)
    DllCall("gdi32\LineTo","Ptr",dc,"Int",Round(x2),"Int",Round(y2))
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
    DllCall("gdi32\DeleteObject","Ptr",pen)
}
LLARS_ReportText(dc,x,y,w,h,text,flags:=0x8024)
{
    VarSetCapacity(rc,16,0)
    NumPut(Round(x),rc,0,"Int"),NumPut(Round(y),rc,4,"Int"),NumPut(Round(x+w),rc,8,"Int"),NumPut(Round(y+h),rc,12,"Int")
    DllCall("user32\DrawTextW","Ptr",dc,"WStr",text,"Int",-1,"Ptr",&rc,"UInt",flags|0x800)
}
LLARS_ReportPresent(guiName,hwnd,b,present := true)
{
    if b.prevFont
        DllCall("gdi32\SelectObject","Ptr",b.dc,"Ptr",b.prevFont)
    if b.font
        DllCall("gdi32\DeleteObject","Ptr",b.font)
    DllCall("gdi32\SelectObject","Ptr",b.dc,"Ptr",b.old)
    try
    {
        if (present && DllCall("IsWindow","Ptr",hwnd))
            GuiControl, %guiName%:, %hwnd%, % "HBITMAP:*" . b.bmp
    }
    finally
    {
        DllCall("gdi32\DeleteObject","Ptr",b.bmp)
        DllCall("gdi32\DeleteDC","Ptr",b.dc)
    }
}

LLARS_LoopStats(samples)
{
    values := ""
    for _,ms in samples
        values .= ms . "`n"
    Sort, values, N
    a := StrSplit(RTrim(values,"`n"),"`n")
    n := samples.Length()
    return {median:(a[Ceil(n/2)]+a[Floor(n/2)+1])/2,slowest:a[n],p90:a[Ceil(n*0.9)]}
}

LLARS_LoopRange(a)
{
    r := {low:a[1],high:a[1],first:1,last:1}
    for i,v in a
    {
        if (v<r.low)
            r.low := v, r.first := i
        if (v>r.high)
            r.high := v, r.last := i
    }
    return r
}

; Format stored milliseconds for people, without changing the saved values.
; Short intervals retain fractional seconds; long totals use compact hours/minutes.
LLARS_InsightsDuration(ms, detailed := false, signed := false, precision := 2)
{
    if (StrLen(ms . "")=0)
        return "N/A"
    value := Abs(ms), digits := value<1000 ? 3 : ((value<60000 || detailed) ? precision : 0)
    scale := 10**digits
    units := Round(value*scale/1000)
    prefix := ms<0 ? "-" : (signed && ms>0 ? "+" : "")
    if (!units)
        return value ? prefix . "<0.001 s" : "0 s"
    whole := Floor(units/scale)
    hours := Floor(whole/3600), minutes := Mod(Floor(whole/60),60)
    seconds := Format("{:." . digits . "f}",Mod(units,60*scale)/scale)
    if digits
        seconds := RTrim(RTrim(seconds,"0"),".")
    if (!hours && !minutes)
        return prefix . seconds . " s"
    return prefix . (hours ? hours . "h " : "") . minutes . "m " . seconds . "s"
}

LLARS_InsightsCycleDuration(ms, signed := false)
{
    return LLARS_InsightsDuration(ms,true,signed)
}

; All ticks on one chart use the same unit. Precision follows the tick spacing
; so closely spaced, long loops still have distinguishable tick labels.
LLARS_InsightsAxisUnit(maximum,step)
{
    divisor := maximum>=3600000 ? 3600000 : (maximum>=60000 ? 60000 : 1000)
    label := divisor=3600000 ? "h" : (divisor=60000 ? "min" : "s")
    digits := Min(7,Max(2,Ceil(Log(divisor/Max(1,step)))+1))
    return {divisor:divisor,label:label,digits:digits}
}

LLARS_LoopAxis(lo,hi,rows)
{
    pad := Max(2,(hi-lo)*0.07,hi=lo ? hi*0.01 : 0)
    lower := Max(0,lo-pad), upper := hi+pad
    raw := (upper-lower)/rows
    base := 10**Floor(Log(raw))
    for _,factor in [1,1.25,1.5,2,2.5,3,4,5,6,8,10,12.5,15,20]
    {
        step := Max(1,Ceil(base*factor-0.000001))
        if (step<raw)
            continue
        unit := Max(1,Floor(step/10))
        start := Max(0,Floor(((lower+upper-rows*step)/2)/unit)*unit)
        if (start+rows*step>=upper && start<=lower)
            break
    }
    return {low:start,step:step,span:rows*step}
}

LLARS_InsightsPlotNumber(numbers,i,offset)
{
    return IsObject(numbers) ? numbers[i] : offset+i-1
}

LLARS_InsightsPlotIndex(numbers,n,fraction,first,last,tolerance)
{
    if (!n)
        return 0
    target := first+Max(0,Min(1,fraction))*Max(0,last-first)
    nearest := 0, distance := 1000000000000
    Loop, %n%
    {
        value := LLARS_InsightsPlotNumber(numbers,A_Index,first)
        gap := Abs(value-target)
        if (gap<distance)
            nearest := A_Index, distance := gap
    }
    return distance<=tolerance ? nearest : 0
}

LLARS_InsightsChart(guiName,hwnd,a,b:="",offset:=1,selected:=0,numbers:="",numbersB:="",lastNumber:=0)
{
    canvas := LLARS_ReportBitmap(hwnd)
    if !IsObject(canvas)
        return
    dc := canvas.dc, p := canvas.p, k := A_ScreenDPI/96.0
    left := Round(76*k), top := Round(28*k), right := canvas.w-16*k, bottom := canvas.h-25*k
    comparison := IsObject(b), seriesList := comparison ? [a,b] : [a]
    count := 0, lo := "", hi := 0
    firstNumber := lastNumber ? offset : (IsObject(numbers) && numbers.Length() ? numbers[1] : offset)
    finalNumber := Max(firstNumber,lastNumber)
    for index,series in seriesList
    {
        count := Max(count,series.Length())
        if !series.Length()
            continue
        seriesNumbers := index=1 ? numbers : numbersB
        finalNumber := Max(finalNumber,LLARS_InsightsPlotNumber(seriesNumbers,series.Length(),offset))
        bounds := LLARS_LoopRange(series)
        lo := StrLen(lo . "") ? Min(lo,bounds.low) : bounds.low
        hi := Max(hi,bounds.high)
    }
    if (!count || right<=left || bottom<=top)
    {
        LLARS_ReportText(dc,8,4,canvas.w-16,canvas.h-8,"No loop times in this view.",0x25)
        LLARS_ReportPresent(guiName,hwnd,canvas)
        return
    }
    rows := Min(5,Max(2,Floor((bottom-top)/(17*k))))
    axis := LLARS_LoopAxis(lo,hi,rows)
    unit := LLARS_InsightsAxisUnit(axis.low+axis.span,axis.step)
    plotW := right-left, plotH := bottom-top
    numberSpan := Max(1,finalNumber-firstNumber)
    grid := LLARS_ThemeBlend(p.panel,p.muted,0.26)
    secondary := LLARS_ThemeContrast("3676E8",p.panel)>=3 && LLARS_ThemeDistance("3676E8",p.accent)>2500 ? "3676E8" : p.text
    if (LLARS_ThemeDistance(secondary,p.accent)<2500)
        secondary := LLARS_ThemeSemantic("danger",p)
    Loop, % rows+1
    {
        y := bottom-plotH*(A_Index-1)/rows
        ms := axis.low+axis.step*(A_Index-1)
        tick := Format("{:." . unit.digits . "f}",ms/unit.divisor)
        tick := RTrim(RTrim(tick,"0"),".")
        LLARS_ReportLine(dc,left,y,right,y,grid)
        LLARS_ReportText(dc,0,y-9*k,left-7*k,18*k,tick,0x26)
    }
    if comparison
    {
        LLARS_ReportText(dc,left,0,plotW,21*k,(offset=2 ? "Main loop time" : "Loop time") . " (" . unit.label . ")")
        for i,col in [p.accent,secondary]
        {
            x := right-(3-i)*57*k
            LLARS_ReportLine(dc,x,11*k,x+21*k,11*k,col,Round(2*k))
            LLARS_ReportText(dc,x+26*k,0,29*k,21*k,i=1 ? "A" : "B")
        }
    }
    else
    {
        median := LLARS_LoopStats(a).median
        header := selected ? "Axis (" . unit.label . ")  |  #" . (IsObject(numbers) ? numbers[selected-offset+1] : selected) . "  " . LLARS_InsightsDuration(a[selected-offset+1],true,false,3) : ((offset=2 ? "Main loop time" : "Loop time") . " (" . unit.label . ")")
        caption := "Median  " . LLARS_InsightsCycleDuration(median)
        ; Reserve space for the median label rather than painting over the title.
        medianW := Min(Floor(plotW*0.47),Round((StrLen(caption)*7+12)*k))
        showMedian := plotW>295*k && (!selected || plotW>460*k)
        titleW := showMedian ? plotW-medianW-6*k : plotW
        if (guiName="ScriptInsights" && titleW>330*k && !selected)
            header .= "     ·     Click to inspect"
        LLARS_ReportText(dc,left,0,titleW,21*k,header)
        if showMedian
            LLARS_ReportText(dc,right-medianW,0,medianW,21*k,caption,0x26)
        y := bottom-plotH*(median-axis.low)/axis.span
        x := left
        while (x<right)
        {
            LLARS_ReportLine(dc,x,y,Min(right,x+5*k),y,p.muted,Max(1,Round(k)))
            x += 10*k
        }
    }
    for idx,series in seriesList
    {
        col := idx=1 ? p.accent : secondary
        seriesNumbers := idx=1 ? numbers : numbersB
        for i,v in series
        {
            loopNo := LLARS_InsightsPlotNumber(seriesNumbers,i,offset)
            x := left+plotW*(loopNo-firstNumber)/numberSpan
            y := bottom-plotH*(v-axis.low)/axis.span
            adjacent := i>1 && loopNo=lastNo+1
            if adjacent
                LLARS_ReportLine(dc,lastX,lastY,x,y,col,Max(2,Round((comparison && idx=1 ? 3 : 1.7)*k)))
            nextGap := i=series.Length() || LLARS_InsightsPlotNumber(seriesNumbers,i+1,offset)!=loopNo+1
            if (count<=24 || !adjacent || nextGap)
                LLARS_ReportRect(dc,x-2*k,y-2*k,4*k,4*k,col)
            lastX := x, lastY := y, lastNo := loopNo
        }
    }
    if (!comparison && count>1)
    {
        points := selected ? [selected-offset+1] : (hi=lo ? [] : [bounds.first,bounds.last])
        for _,pos in points
        {
            x := left+plotW*(LLARS_InsightsPlotNumber(numbers,pos,offset)-firstNumber)/numberSpan
            y := bottom-plotH*(a[pos]-axis.low)/axis.span
            if selected
                LLARS_ReportLine(dc,x,top,x,bottom,p.muted)
            LLARS_ReportRect(dc,x-4*k,y-4*k,8*k,8*k,p.text)
            LLARS_ReportRect(dc,x-2*k,y-2*k,4*k,4*k,p.panel)
        }
    }
    LLARS_ReportText(dc,left,bottom+3*k,plotW,20*k,"Loop " . firstNumber,0x24)
    if (finalNumber>firstNumber)
        LLARS_ReportText(dc,left,bottom+3*k,plotW,20*k,"Loop " . finalNumber,0x26)
    sections := numberSpan>=8 && plotW>440*k ? 4 : (numberSpan>=4 && plotW>220*k ? 2 : 1)
    Loop, % sections-1
    {
        j := Round(numberSpan*A_Index/sections)
        x := left+plotW*j/numberSpan
        LLARS_ReportText(dc,x-32*k,bottom+3*k,64*k,20*k,firstNumber+j,0x25)
    }
    LLARS_ReportPresent(guiName,hwnd,canvas)
}

; Timeline observations are relative to the session's monotonic clock.
; Only numeric values and fixed event/category codes are retained.
LLARS_TimelineKinds()
{
    static kinds := {S:["Session started","Session"],F:["Session finished","Session"],B:["Loop started","Loops"]
        ,L:["Loop completed","Loops"],Q:["Partial loop ended","Loops"],P:["Prime phase observed","Loops"],U:["Paused","Pauses"],C:["Resumed","Pauses"],H:["Pause ended with session","Pauses"]
        ,W:["Configured wait scheduled","Waits"],V:["Configured wait returned","Waits"]
        ,A:["Random wait scheduled","Waits"],Z:["Random wait returned","Waits"]
        ,M:["Mouse movement span","Movement"],I:["Input action span","Input"],J:["Verification span","Verification"],K:["Cursor recovery wait span","Recovery"]
        ,D:["Warning / blocked","Diagnostics"],E:["Error","Diagnostics"],R:["Recovery","Diagnostics"]}
    return kinds
}

LLARS_TimelineCategories()
{
    static categories := ["Framework","Configuration","Focus","Input readiness","Input transport","Interaction verification","Cursor alignment"]
    return categories
}

LLARS_TimelineAdd(s,kind,value,tick,loopNumber := "")
{
    if !IsObject(s) || !IsObject(s.timeline) || !LLARS_TimelineKinds().HasKey(kind)
        return
    previousCritical := A_IsCritical
    Critical, On
    try
    {
        if s.timelineClosed
            return
        if (s.timeline.Length()>=1199)
        {
            s.timelineDropped++
            return
        }
        at := Round(Max(0,tick-s.startTick))
        if s.timeline.Length()
            at := Max(at,s.timeline[s.timeline.Length()].at)
        if (loopNumber="")
            loopNumber := s.family="RunCount" && s.loopOpen ? s.cycles+1 : 0
        s.timeline.Push({at:at,kind:kind,loop:loopNumber,value:Round(Max(0,value))})
    }
    finally
        Critical, %previousCritical%
}

LLARS_TimelineFinish(s)
{
    if !IsObject(s.timeline)
        return
    ; Some timed runs use a captured earlier finish tick. Do not report events
    ; outside the measured session or manufacture a resume for an open pause.
    while (s.timeline.Length()>1 && s.timeline[s.timeline.Length()].at>s.elapsedMS)
    {
        s.timeline.Pop()
        s.timelineDropped++
    }
    s.timelineClosed := true
    s.timeline.Push({at:Round(s.elapsedMS),kind:"F",loop:0,value:0})
}

LLARS_TimelineEncode(s)
{
    if !IsObject(s.timeline) || s.timeline.Length()<2
        return ""
    body := "", dropped := s.timelineDropped+0
    last := s.timeline[s.timeline.Length()]
    endRow := ";" . last.at . ",F,0,0"
    for i,e in s.timeline
    {
        if (i=s.timeline.Length())
            break
        row := ";" . e.at . "," . e.kind . "," . e.loop . "," . e.value
        if (StrLen(body)+StrLen(row)+StrLen(endRow)>24000)
        {
            dropped += s.timeline.Length()-i
            break
        }
        body .= row
    }
    return dropped . body . endRow
}

LLARS_TimelineDecode(text,s)
{
    if (StrLen(text)>24020)
        return false
    rows := StrSplit(text,";"), count := rows.Length()
    if (count<3 || count>1201 || !RegExMatch(rows[1],"^\d{1,12}$"))
        return false
    list := [], last := 0, kinds := LLARS_TimelineKinds()
    Loop, % count-1
    {
        i := A_Index+1
        f := StrSplit(rows[i],",")
        if (f.Length()!=4 || !RegExMatch(f[1],"^\d{1,15}$") || !RegExMatch(f[2],"^[A-Z]$")
            || !kinds.HasKey(f[2]) || !RegExMatch(f[3],"^\d{1,7}$") || !RegExMatch(f[4],"^\d{1,15}$"))
            return false
        at := f[1]+0, kind := f[2], loopNumber := f[3]+0, value := f[4]+0
        if (at<last || at>Round(s.elapsedMS) || loopNumber>s.cycles+1 || (s.family!="RunCount" && loopNumber))
            return false
        if ((i=2 && (kind!="S" || at || loopNumber || value)) || (i!=2 && kind="S")
            || (i=count && (kind!="F" || at!=Round(s.elapsedMS) || loopNumber || value)) || (i!=count && kind="F"))
            return false
        if ((kind="D" || kind="E" || kind="R") && (value<1 || value>LLARS_TimelineCategories().Length()))
            return false
        if ((kind="B" || kind="P" || kind="U") && value)
            return false
        if ((kind="L" || kind="Q" || kind="V" || kind="Z" || kind="C" || kind="H" || kind="M" || kind="I" || kind="J" || kind="K") && value>at)
            return false
        list.Push({at:at,kind:kind,loop:loopNumber,value:value}), last := at
    }
    s.timeline := list, s.timelineDropped := rows[1]+0
    return true
}

LLARS_TimelineDetail(e,s)
{
    kind := e.kind
    if (kind="D" || kind="E" || kind="R")
        return LLARS_TimelineCategories()[e.value] . " · observed diagnostic category"
    if (kind="F")
        return s.outcome . " · finalized run"
    if (kind="P")
        return "Prime branch detected; first loop reported separately."
    if (kind="W" || kind="A")
        return "Requested " . LLARS_InsightsDuration(e.value,true) . " · not measured elapsed time"
    if (kind="V" || kind="Z")
        return "Observed " . LLARS_InsightsDuration(e.value,true) . " · may include pauses"
    if InStr("|M|I|J|K|","|" . kind . "|")
        return "Observed " . LLARS_InsightsDuration(e.value,true) . " · may include pauses or overlapping stages; not proof of input success"
    if (kind="H")
        return "Session finished while paused · " . LLARS_InsightsDuration(e.value,true)
    if (kind="Q")
        return "Unfinished loop · " . LLARS_InsightsDuration(e.value,true) . " elapsed; not counted as completed"
    if (kind="C")
        return "Recorded pause " . LLARS_InsightsDuration(e.value,true)
    if (kind="L")
        return "Measured loop " . LLARS_InsightsDuration(e.value,true) . " · includes waits and pauses"
    if (kind="B")
        return "Loop entered"
    if (kind="U")
        return "Pause entered"
    return "Session clock started"
}

LLARS_TimelineCSV(s,indices)
{
    text := "Script,Local finish,Outcome,Omitted events,Relative time (ms),Event,Loop,Observed or requested value (ms),Diagnostic category,Details`r`n"
    for _,i in indices
    {
        e := s.timeline[i], info := LLARS_TimelineKinds()[e.kind]
        category := info[2]="Diagnostics" ? LLARS_TimelineCategories()[e.value] : ""
        duration := InStr("|L|Q|V|Z|C|H|W|A|M|I|J|K|","|" . e.kind . "|") ? e.value : ""
        cols := [s.title,s.ended,s.outcome,s.timelineDropped+0,e.at,info[1],e.loop ? e.loop : "",duration,category,LLARS_TimelineDetail(e,s)]
        for j,col in cols
            text .= (j=1 ? "" : ",") . LLARS_HistoryCSVCell(col)
        text .= "`r`n"
    }
    return text
}
