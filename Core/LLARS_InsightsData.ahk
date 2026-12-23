LLARS_HistoryConfig(root)
{
    cfg := root . "\LLARS Config.ini"
    enabled := LLARS_ConfigReadFile(cfg,"Script Insights","History","true") = "true"
    limit := LLARS_ConfigReadFile(cfg,"Script Insights","Retention","100")
    if !(limit=25 || limit=50 || limit=100 || limit=200)
        limit := 100
    return {enabled:enabled,limit:limit+0,folder:root . "\Script Insights History",config:cfg}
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
    return s.cycles-s.HasKey("primeMS")
}

LLARS_SameTiming(a,b)
{
    return a.HasKey("primeMS")=b.HasKey("primeMS")
}

LLARS_TimingBasis(s)
{
    return s.family!="RunCount" ? "N/A" : s.HasKey("primeMS") ? "Main" : s.legacy ? "All (legacy)" : "All"
}

LLARS_HistoryEncode(s)
{
    line := "LLARS-SESSION-3"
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
    return line . "`t" . s.primeMS . "`tEND"
}

LLARS_HistoryDecode(line)
{
    fields := StrSplit(line,"`t")
    keys := LLARS_HistoryFields()
    hasPhase := fields[1]="LLARS-SESSION-3"
    count := fields[1]="LLARS-SESSION-1" ? 3 : ((hasPhase || fields[1]="LLARS-SESSION-2") ? LLARS_HistoryCounters().Length() : 0)
    if (!count || fields.Length()!=keys.Length()+count+3+hasPhase || fields[fields.Length()]!="END")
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
        prime := fields[fields.Length()-1]
        if StrLen(prime)
        {
            if (s.family!="RunCount" || !s.cycles || !RegExMatch(prime,"^\d{1,15}(\.\d{1,6})?$"))
                return ""
            s.primeMS := prime+0
        }
    }
    if (s.samples.Length()>LLARS_TimedLoops(s))
        return ""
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
    return s
}

LLARS_HistoryNames(folder)
{
    names := ""
    Loop, Files, % folder . "\session-*.tsv", F
    {
        if RegExMatch(A_LoopFileName,"^session-\d{14}-\d+-\d+-\d+\.tsv$")
            names .= A_LoopFileName . "`n"
    }
    Sort, names, R
    return StrSplit(RTrim(names,"`n"),"`n")
}

LLARS_HistoryPrune(settings)
{
    ok := true
    for i,name in LLARS_HistoryNames(settings.folder)
    {
        if (i<=settings.limit || name="")
            continue
        FileDelete, % settings.folder . "\" . name
        if ErrorLevel
            ok := false
    }
    return ok
}

LLARS_HistorySave(root,s)
{
    settings := LLARS_HistoryConfig(root)
    if !settings.enabled
        return "off"
    if !IsObject(s)
        return "failed"
    line := LLARS_HistoryEncode(s)
    if !IsObject(LLARS_HistoryDecode(line))
        return "failed"
    FileCreateDir, % settings.folder
    name := "session-" . s.ended . "-" . DllCall("GetCurrentProcessId","UInt") . "-" . A_TickCount . "-" . s.id . ".tsv"
    dest := settings.folder . "\" . name
    temp := dest . ".tmp"
    file := FileOpen(temp,"w","UTF-8-RAW")
    if !IsObject(file)
        return "failed"
    written := file.Write(line)
    file.Close()
    if (written != StrPut(line,"UTF-8")-1)
    {
        FileDelete, %temp%
        return "failed"
    }
    FileMove, %temp%, %dest%, 0
    if ErrorLevel
    {
        FileDelete, %temp%
        return "failed"
    }
    return LLARS_HistoryPrune(settings) ? "saved" : "prune_failed"
}

LLARS_HistoryRead(root,ByRef rejected)
{
    settings := LLARS_HistoryConfig(root), list := [], rejected := 0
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
        s.file := name
        list.Push(s)
        if (list.Length()>=200)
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
    keys.Push("primeMS","timedLoops","timingBasis")
    text := ""
    for i,key in keys
        text .= (i=1 ? "" : ",") . LLARS_HistoryCSVCell(key)
    text .= "`r`n"
    for _,s in records
    {
        cols := StrSplit(LLARS_HistoryEncode(s),"`t")
        cols.Pop()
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
    q := Chr(34), text := "{""schema"":2,""sessions"":["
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
        text .= "],""counters"":{"
        for j,item in s.custom
            text .= (j=1 ? "" : ",") . LLARS_HistoryJSONQuote(item[1]) . ":" . (item[2]+0)
        text .= "}}"
    }
    return text . "]}"
}

LLARS_ReportBitmap(hwnd)
{
    VarSetCapacity(rc,16,0)
    DllCall("GetClientRect","Ptr",hwnd,"Ptr",&rc)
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
    p := LLARS_Theme()
    LLARS_ReportRect(dc,0,0,w,h,p.panel)
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",1)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(p.text))
    font := DllCall("gdi32\CreateFontW","Int",-Round(13*A_ScreenDPI/96),"Int",0,"Int",0,"Int",0,"Int",400,"UInt",0,"UInt",0,"UInt",0,"UInt",1,"UInt",0,"UInt",0,"UInt",5,"UInt",0,"WStr","Segoe UI","Ptr")
    prevFont := font ? DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr") : 0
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
LLARS_ReportPresent(guiName,hwnd,b)
{
    if b.prevFont
        DllCall("gdi32\SelectObject","Ptr",b.dc,"Ptr",b.prevFont)
    if b.font
        DllCall("gdi32\DeleteObject","Ptr",b.font)
    DllCall("gdi32\SelectObject","Ptr",b.dc,"Ptr",b.old)
    GuiControl, %guiName%:, %hwnd%, % "HBITMAP:*" . b.bmp
    DllCall("gdi32\DeleteObject","Ptr",b.bmp)
    DllCall("gdi32\DeleteDC","Ptr",b.dc)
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

LLARS_InsightsChart(guiName,hwnd,a,b:="",offset:=1,selected:=0)
{
    canvas := LLARS_ReportBitmap(hwnd)
    if !IsObject(canvas)
        return
    dc := canvas.dc, p := canvas.p, k := A_ScreenDPI/96.0
    left := Round(76*k), top := Round(28*k), right := canvas.w-16*k, bottom := canvas.h-25*k
    comparison := IsObject(b), seriesList := comparison ? [a,b] : [a]
    count := 0, lo := "", hi := 0
    for _,series in seriesList
    {
        count := Max(count,series.Length())
        if !series.Length()
            continue
        bounds := LLARS_LoopRange(series)
        lo := StrLen(lo . "") ? Min(lo,bounds.low) : bounds.low
        hi := Max(hi,bounds.high)
    }
    if (!count || right<=left || bottom<=top)
    {
        LLARS_ReportText(dc,8,4,canvas.w-16,canvas.h-8,"No recorded loop times.",0x25)
        LLARS_ReportPresent(guiName,hwnd,canvas)
        return
    }
    rows := Min(5,Max(2,Floor((bottom-top)/(17*k))))
    axis := LLARS_LoopAxis(lo,hi,rows)
    plotW := right-left, plotH := bottom-top
    grid := LLARS_ThemeBlend(p.panel,p.muted,0.26)
    secondary := LLARS_ThemeContrast("3676E8",p.panel)>=3 && LLARS_ThemeDistance("3676E8",p.accent)>2500 ? "3676E8" : p.text
    if (LLARS_ThemeDistance(secondary,p.accent)<2500)
        secondary := LLARS_ThemeSemantic("danger",p)
    Loop, % rows+1
    {
        y := bottom-plotH*(A_Index-1)/rows
        ms := axis.low+axis.step*(A_Index-1)
        tick := Format("{:.3f}",ms/1000.0)
        tick := RTrim(RTrim(tick,"0"),".")
        LLARS_ReportLine(dc,left,y,right,y,grid)
        LLARS_ReportText(dc,0,y-9*k,left-7*k,18*k,tick,0x26)
    }
    if comparison
    {
        LLARS_ReportText(dc,left,0,plotW,21*k,offset=2 ? "Main loop time (s)" : "Loop time (s)")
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
        header := selected ? "Loop " . selected . "    " . Format("{:.3f}",a[selected-offset+1]/1000) . " s" : (offset=2 ? "Main loop time (s)" : "Loop time (s)")
        if (guiName="ScriptInsights" && plotW>420*k)
            header .= "     ·     Click to inspect"
        LLARS_ReportText(dc,left,0,plotW,21*k,header)
        if (plotW>340*k || !selected)
        {
            caption := "Median  " . Format("{:.3f}",median/1000) . " s"
            LLARS_ReportText(dc,left,0,plotW,21*k,caption,0x26)
        }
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
        for i,v in series
        {
            x := left+plotW*(i-1)/Max(1,count-1)
            y := bottom-plotH*(v-axis.low)/axis.span
            if (i>1)
                LLARS_ReportLine(dc,lastX,lastY,x,y,col,Max(2,Round((comparison && idx=1 ? 3 : 1.7)*k)))
            if (count<=24 || series.Length()=1)
                LLARS_ReportRect(dc,x-2*k,y-2*k,4*k,4*k,col)
            lastX := x, lastY := y
        }
    }
    if (!comparison && count>1)
    {
        points := selected ? [selected-offset+1] : (hi=lo ? [] : [bounds.first,bounds.last])
        for _,pos in points
        {
            x := left+plotW*(pos-1)/(count-1)
            y := bottom-plotH*(a[pos]-axis.low)/axis.span
            if selected
                LLARS_ReportLine(dc,x,top,x,bottom,p.muted)
            LLARS_ReportRect(dc,x-4*k,y-4*k,8*k,8*k,p.text)
            LLARS_ReportRect(dc,x-2*k,y-2*k,4*k,4*k,p.panel)
        }
    }
    LLARS_ReportText(dc,left,bottom+3*k,plotW,20*k,"Loop " . offset,0x24)
    if (count>1)
        LLARS_ReportText(dc,left,bottom+3*k,plotW,20*k,"Loop " . (offset+count-1),0x26)
    sections := count>=9 && plotW>440*k ? 4 : (count>=5 && plotW>220*k ? 2 : 1)
    Loop, % sections-1
    {
        j := Round((count-1)*A_Index/sections)
        x := left+plotW*j/(count-1)
        LLARS_ReportText(dc,x-32*k,bottom+3*k,64*k,20*k,offset+j,0x25)
    }
    LLARS_ReportPresent(guiName,hwnd,canvas)
}
