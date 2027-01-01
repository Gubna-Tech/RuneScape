; Aggregate only finalized, retained session records. Time and outcome belong
; to the local completion date, not the calendar days crossed by a run.
LLARS_StatsAggregate(records, from, to, family, query, mode, groupMode, outcome := "All outcomes", category := "All categories", categories := "")
{
    result := {Sessions:0,Elapsed:0,Active:0,Paused:0,Completed:0,Stopped:0,Interrupted:0,Error:0,Loops:0
        ,RunCountSessions:0,Groups:[],Records:[],First:"",Last:"",InvalidDates:0}
    seen := {}, groups := {}
    for _, s in records
    {
        if (!IsObject(s) || s.file="" || seen.HasKey(s.file))
            continue
        seen[s.file] := true
        day := SubStr(s.ended,1,8)
        FormatTime, checkDate, %day%, yyyyMMdd
        if (checkDate!=day)
        {
            result.InvalidDates++
            continue
        }
        if (day<from || day>to || (family!="All families" && s.family!=family)
            || (query!="" && !InStr(s.title . " " . s.variant,query)))
            continue
        recordCategory := IsObject(categories) && categories.HasKey(s.variant) ? categories[s.variant] : "Unclassified"
        if ((outcome!="All outcomes" && s.outcome!=outcome) || (category!="All categories" && recordCategory!=category))
            continue
        active := Max(0,s.elapsedMS-s.pausedMS), duration := mode="Active time" ? active : s.elapsedMS
        result.Sessions++, result.Elapsed += s.elapsedMS, result.Active += active, result.Paused += s.pausedMS
        result[s.outcome]++
        if (s.family="RunCount")
            result.Loops += s.cycles, result.RunCountSessions++
        result.Records.Push(s)
        if (result.First="" || day<result.First)
            result.First := day
        if (result.Last="" || day>result.Last)
            result.Last := day
        if (groupMode="By script")
        {
            key := s.title . Chr(31) . s.variant . Chr(31) . s.family
            title := s.title . (s.variant!="" && InStr(s.variant,"Scripts - Menu Entry Swapper\")=1 ? " [MES]" : "")
            detail := (s.variant="" ? "Variant not recorded" : s.variant) . " / " . s.family
        }
        else
        {
            if (groupMode="By week")
            {
                stamp := day . "000000"
                FormatTime, weekday, %stamp%, WDay
                EnvAdd, stamp, % -Mod(weekday+5,7), Days
                key := SubStr(stamp,1,8)
                FormatTime, title, %stamp%, yyyy-MM-dd
                detail := "Week starting " . title . " (local finish date)"
                title := "Week of " . title
            }
            else
            {
                key := groupMode="By day" ? day : (groupMode="By year" ? SubStr(day,1,4) : SubStr(day,1,6))
                stamp := key . (groupMode="By day" ? "000000" : (groupMode="By year" ? "0101000000" : "01000000"))
                FormatTime, title, %stamp%, % groupMode="By day" ? "yyyy-MM-dd" : (groupMode="By year" ? "yyyy" : "yyyy-MM")
                detail := title . " (local finish date)"
            }
        }
        if !groups.HasKey(key)
        {
            entry := {Title:title,Detail:detail,Key:key,Count:0,Time:0,Completed:0,Records:[]}
            groups[key] := entry
            result.Groups.Push(entry)
        }
        group := groups[key]
        group.Count++, group.Time += duration, group.Completed += s.outcome="Completed", group.Records.Push(s)
    }
    return result
}

LLARS_StatsDateValid(day)
{
    if !RegExMatch(day,"^\d{8}$")
        return false
    FormatTime, checked, % day . "000000", yyyyMMdd
    return checked=day
}

LLARS_StatsDateCaption(day)
{
    FormatTime, label, % day . "000000", yyyy-MM-dd
    return label . "  " . Chr(0x25BE)
}

LLARS_StatsHistorySpan(records,today)
{
    first := "", last := ""
    for _, record in records
    {
        if !IsObject(record)
            continue
        day := SubStr(record.ended,1,8)
        if !LLARS_StatsDateValid(day)
            continue
        if (first="" || day<first)
            first := day
        if (last="" || day>last)
            last := day
    }
    return {From:first!=""?first:today,To:last!=""?last:today}
}

LLARS_StatsRangeDates(range,today,state)
{
    if (range="Custom dates")
        return {From:state.DateFrom,To:state.DateTo}
    if (range="All saved history")
        return {From:state.HistoryFrom,To:state.HistoryTo}
    if (range="This year")
        return {From:SubStr(today,1,4) . "0101",To:today}
    days := range="Last 7 days" ? 7 : (range="Last 30 days" ? 30 : 90)
    start := today . "000000"
    EnvAdd, start, % 1-days, Days
    return {From:SubStr(start,1,8),To:today}
}

LLARS_StatsMonthLayout(year,month)
{
    first := Format("{:04}{:02}01000000",year,month)
    FormatTime, weekday, %first%, WDay
    offset := Mod(weekday+5,7)
    ; Compute the month's last day without rolling beyond year 9999.
    lengths := [31,28,31,30,31,30,31,31,30,31,30,31]
    days := month=2 && (Mod(year,400)=0 || (Mod(year,4)=0 && Mod(year,100)!=0)) ? 29 : lengths[month]
    return {Offset:offset,Days:days}
}

LLARS_StatsDateOpen(field)
{
    global LLARS_StatsHwnd, LLARS_StatsState, LLARS_StatsDateHwnd, LLARS_StatsDateState
    global PSDateMonth, PSDateYear, PSDateSelected, PSDateUse, PSDatePrev, PSDateNext
    global PSDateCell1, PSDateCell2, PSDateCell3, PSDateCell4, PSDateCell5, PSDateCell6, PSDateCell7, PSDateCell8, PSDateCell9, PSDateCell10, PSDateCell11, PSDateCell12, PSDateCell13, PSDateCell14
    global PSDateCell15, PSDateCell16, PSDateCell17, PSDateCell18, PSDateCell19, PSDateCell20, PSDateCell21, PSDateCell22, PSDateCell23, PSDateCell24, PSDateCell25, PSDateCell26, PSDateCell27, PSDateCell28
    global PSDateCell29, PSDateCell30, PSDateCell31, PSDateCell32, PSDateCell33, PSDateCell34, PSDateCell35, PSDateCell36, PSDateCell37, PSDateCell38, PSDateCell39, PSDateCell40, PSDateCell41, PSDateCell42
    if (!IsObject(LLARS_StatsState) || !LLARS_StatsHwnd || LLARS_StatsState.Busy || (field!="From" && field!="To"))
        return
    if (LLARS_StatsDateHwnd && DllCall("IsWindow","Ptr",LLARS_StatsDateHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_StatsDateHwnd
        return
    }
    ; Flush a pending preset change before opening an editor for its displayed bounds.
    SetTimer, PSRefreshTick, Off
    if (LLARS_StatsState.FilterPending)
        LLARS_StatsRefresh()
    stats := LLARS_StatsState
    today := SubStr(A_Now,1,8), selected := field="From" ? stats.DateFrom : stats.DateTo
    if !LLARS_StatsDateValid(selected)
        selected := today
    year := SubStr(selected,1,4)+0, month := SubStr(selected,5,2)+0
    low := Max(1601,Min(1900,year,SubStr(stats.HistoryFrom,1,4)+0,SubStr(today,1,4)+0))
    high := Min(9999,Max(2100,year,SubStr(stats.HistoryTo,1,4)+0,SubStr(today,1,4)+0))
    years := ""
    Loop, % high-low+1
        years .= (years=""?"":"|") . (low+A_Index-1)
    state := {Field:field,Selected:selected,Today:today,Year:year,Month:month,Low:low,High:high,Buttons:[],Dates:{}}
    LLARS_StatsDateState := state
    Gui, StatsDate:New, % "+Owner" . LLARS_StatsHwnd . " +OwnDialogs +AlwaysOnTop +HwndLLARS_StatsDateHwnd", LLARS - Select date
    LLARS_VisualPrepare("StatsDate")
    LLARS_VisualModalHeader("StatsDate",386,"Select " . field . " date")
    Gui, StatsDate:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, StatsDate:Add, Button, x16 y88 w40 h30 vPSDatePrev gPSDatePrev, <
    Gui, StatsDate:Add, DropDownList, x64 y88 w150 vPSDateMonth gPSDateMonthYear AltSubmit Choose%month%, January|February|March|April|May|June|July|August|September|October|November|December
    yearIndex := year-low+1
    Gui, StatsDate:Add, DropDownList, x222 y88 w100 vPSDateYear gPSDateMonthYear AltSubmit Choose%yearIndex%, %years%
    Gui, StatsDate:Add, Button, x330 y88 w40 h30 vPSDateNext gPSDateNext, >
    Gui, StatsDate:Font, % LLARS_ThemeFont("s9 Bold"), Segoe UI
    for i, label in ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]
    {
        x := 18+(i-1)*50
        Gui, StatsDate:Add, Text, x%x% y130 w48 h21 Center BackgroundTrans, %label%
    }
    Gui, StatsDate:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    layout := LLARS_StatsMonthLayout(year,month)
    Loop, 42
    {
        cell := A_Index, x := 18+Mod(cell-1,7)*50, y := 153+Floor((cell-1)/7)*37
        day := cell-layout.Offset
        visible := day>=1 && day<=layout.Days
        options := "x" . x . " y" . y . " w46 h34 hwndcellHwnd gPSDateDay vPSDateCell" . cell . (visible?"":" Hidden")
        Gui, StatsDate:Add, Button, %options%, % visible ? day : "-"
        state.Buttons.Push(cellHwnd)
    }
    Gui, StatsDate:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, StatsDate:Add, Text, x16 y383 w354 h24 Center BackgroundTrans vPSDateSelected
    Gui, StatsDate:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, StatsDate:Add, Button, x16 y415 w104 h38 gPSDateToday, Today
    Gui, StatsDate:Add, Button, x128 y415 w130 h38 vPSDateUse gPSDateUse Default, Use date
    Gui, StatsDate:Add, Button, x266 y415 w104 h38 gPSDateCancel, Cancel
    Gui, PersonalStats:+Disabled
    Gui, StatsDate:Show, w386 h469 Center
    LLARS_VisualFinish("StatsDate")
    LLARS_StatsDateRender()
    GuiControl, StatsDate:Focus, PSDateUse
}

LLARS_StatsDateRender()
{
    global LLARS_StatsDateState, LLARS_StatsDateHwnd
    state := LLARS_StatsDateState
    if !IsObject(state)
        return
    priorCritical := A_IsCritical
    Critical, On
    try
    {
        layout := LLARS_StatsMonthLayout(state.Year,state.Month)
        state.Dates := {}
        for i, hwnd in state.Buttons
        {
            day := i-layout.Offset
            if (day<1 || day>layout.Days)
            {
                GuiControl, StatsDate:Hide, %hwnd%
                LLARS_VisualSetButtonActive(hwnd,false)
                continue
            }
            date := Format("{:04}{:02}{:02}",state.Year,state.Month,day)
            state.Dates[hwnd] := date
            GuiControl, StatsDate:, %hwnd%, %day%
            LLARS_VisualRegisterButton(hwnd,day)
            GuiControl, StatsDate:Show, %hwnd%
            LLARS_VisualSetButtonActive(hwnd,date=state.Selected)
        }
        GuiControl, StatsDate:Choose, PSDateMonth, % state.Month
        GuiControl, StatsDate:Choose, PSDateYear, % state.Year-state.Low+1
        GuiControl, StatsDate:, PSDateSelected, % "Selected: " . SubStr(state.Selected,1,4) . "-" . SubStr(state.Selected,5,2) . "-" . SubStr(state.Selected,7,2)
        atFirst := state.Year=state.Low && state.Month=1, atLast := state.Year=state.High && state.Month=12
        GuiControl, % "StatsDate:" . (atFirst?"Disable":"Enable"), PSDatePrev
        GuiControl, % "StatsDate:" . (atLast?"Disable":"Enable"), PSDateNext
    }
    finally
        Critical, %priorCritical%
    LLARS_VisualPaintReady(LLARS_StatsDateHwnd)
}

LLARS_StatsDateMove(delta)
{
    global LLARS_StatsDateState
    state := LLARS_StatsDateState
    if !IsObject(state)
        return
    monthIndex := state.Year*12+state.Month-1+delta
    year := Floor(monthIndex/12), month := Mod(monthIndex,12)+1
    if (year<state.Low || year>state.High)
        return
    LLARS_StatsDateSetMonth(year,month)
}

LLARS_StatsDateSetMonth(year,month)
{
    global LLARS_StatsDateState
    state := LLARS_StatsDateState
    if !IsObject(state) || year<state.Low || year>state.High || month<1 || month>12
        return
    layout := LLARS_StatsMonthLayout(year,month)
    day := Min(layout.Days,SubStr(state.Selected,7,2)+0)
    state.Year := year, state.Month := month
    state.Selected := Format("{:04}{:02}{:02}",year,month,day)
    LLARS_StatsDateRender()
}

LLARS_StatsDateClose(apply := false, restoreOwner := true)
{
    global LLARS_StatsDateState, LLARS_StatsDateHwnd, LLARS_StatsState, LLARS_StatsHwnd
    if (!LLARS_StatsDateHwnd)
        return
    state := LLARS_StatsDateState
    Gui, StatsDate:Destroy
    LLARS_StatsDateHwnd := 0, LLARS_StatsDateState := ""
    LLARS_VisualPruneButtonRegistry()
    if (!restoreOwner || !LLARS_StatsHwnd || !DllCall("IsWindow","Ptr",LLARS_StatsHwnd))
        return
    Gui, PersonalStats:-Disabled
    if (apply && IsObject(state) && IsObject(LLARS_StatsState) && LLARS_StatsDateValid(state.Selected))
    {
        if (state.Field="From")
            LLARS_StatsState.DateFrom := state.Selected
        else
            LLARS_StatsState.DateTo := state.Selected
        GuiControl, PersonalStats:ChooseString, PSRange, Custom dates
        SetTimer, PSRefreshTick, Off
        LLARS_StatsRefresh()
    }
    WinActivate, % "ahk_id " . LLARS_StatsHwnd
}

PSDatePrev:
LLARS_StatsDateMove(-1)
return
PSDateNext:
LLARS_StatsDateMove(1)
return
PSDateMonthYear:
if IsObject(LLARS_StatsDateState)
{
    GuiControlGet, monthIndex, StatsDate:, PSDateMonth
    GuiControlGet, yearIndex, StatsDate:, PSDateYear
    if (monthIndex>=1 && monthIndex<=12 && yearIndex>=1 && yearIndex<=LLARS_StatsDateState.High-LLARS_StatsDateState.Low+1)
    {
        LLARS_StatsDateSetMonth(LLARS_StatsDateState.Low+yearIndex-1,monthIndex)
    }
}
return
PSDateDay:
if IsObject(LLARS_StatsDateState)
{
    if RegExMatch(A_GuiControl,"i)^PSDateCell([0-9]{1,2})$",cellMatch)
        LLARS_StatsDateSelectCell(cellMatch1+0)
}
return
LLARS_StatsDateSelectCell(index)
{
    global LLARS_StatsDateState
    state := LLARS_StatsDateState
    if !IsObject(state) || !state.Buttons.HasKey(index)
        return false
    hwnd := state.Buttons[index]
    if !state.Dates.HasKey(hwnd)
        return false
    date := state.Dates[hwnd]
    if !LLARS_StatsDateValid(date)
        return false
    state.Selected := date
    LLARS_StatsDateRender()
    return true
}

PSDateToday:
if IsObject(LLARS_StatsDateState)
{
    state := LLARS_StatsDateState
    state.Selected := state.Today, state.Year := SubStr(state.Today,1,4)+0, state.Month := SubStr(state.Today,5,2)+0
    LLARS_StatsDateRender()
}
return
PSDateUse:
LLARS_StatsDateClose(true)
return
StatsDateGuiClose:
StatsDateGuiEscape:
PSDateCancel:
LLARS_StatsDateClose()
return

LLARS_StatsOpen(root := "")
{
    global LLARS_HistoryState, LLARS_HistoryHwnd, LLARS_StatsState, LLARS_StatsHwnd, LLARS_SelectorRegistry, LLARS_InsightsViewState
    global PSOutcome, PSCategory, PSRange, PSFrom, PSTo, PSFamily, PSQuery, PSMode, PSGrouping, PSGroups, PSRuns, PSGroupHint, PSRunHint, PSOpen, PSAll
    global PSCount, PSTime, PSComplete, PSLoops, PSCoverage, PSBreakdown, PSChartHint, PSExport, LLARS_StatsChartHwnd
    if (LLARS_StatsHwnd && DllCall("IsWindow","Ptr",LLARS_StatsHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_StatsHwnd
        return
    }
    fromHistory := IsObject(LLARS_HistoryState) && LLARS_HistoryHwnd && DllCall("IsWindow","Ptr",LLARS_HistoryHwnd)
    owner := fromHistory ? "InsightsHistory" : "1"
    if (root!="")
        records := LLARS_HistoryRead(root,rejected)
    else if fromHistory
        records := LLARS_HistoryState.records, rejected := LLARS_HistoryState.rejected
    else
        return
    if (IsObject(LLARS_InsightsViewState) && LLARS_InsightsViewState.owner="InsightsHistory")
        LLARS_InsightsClose()
    LLARS_StatsState := {Records:records,Rejected:rejected,Owner:owner,Groups:[],Visible:[],Busy:false,Group:0}
    categories := {}, distinct := {}, options := "All categories||Unclassified"
    if IsObject(LLARS_SelectorRegistry)
        for _, record in LLARS_SelectorRegistry.Entries
        {
            category := Trim(record.Category), variant := record.RootDirectory . "\" . record.RelativeDirectory . "\" . record.FileName
            if (category="" || category="All categories" || category="Unclassified" || InStr(category,"|") || InStr(category,"`n") || InStr(category,"`r"))
                continue
            categories[variant] := category
            if !distinct.HasKey(category)
                distinct[category] := true, options .= "|" . category
        }
    LLARS_StatsState.Categories := categories
    span := LLARS_StatsHistorySpan(records,SubStr(A_Now,1,8))
    LLARS_StatsState.HistoryFrom := span.From, LLARS_StatsState.HistoryTo := span.To
    LLARS_StatsState.DateFrom := span.From, LLARS_StatsState.DateTo := span.To
    Gui, PersonalStats:New, % "+Owner" . owner . " +OwnDialogs +AlwaysOnTop +HwndLLARS_StatsHwnd", LLARS - Personal Statistics
    LLARS_VisualPrepare("PersonalStats")
    LLARS_VisualModalHeader("PersonalStats",1000,"Personal Statistics")
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, PersonalStats:Add, Text, x16 y83 w154 h22 BackgroundTrans, Finished runs
    Gui, PersonalStats:Add, Text, x185 y83 w137 h22 BackgroundTrans, From (local date)
    Gui, PersonalStats:Add, Text, x334 y83 w137 h22 BackgroundTrans, To (local date)
    Gui, PersonalStats:Add, Text, x483 y83 w156 h22 BackgroundTrans, Run type
    Gui, PersonalStats:Add, Text, x651 y83 w333 h22 BackgroundTrans, Find script or variant
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, PersonalStats:Add, DropDownList, x16 y106 w154 vPSRange gPSFilterChanged, All saved history||Last 7 days|Last 30 days|Last 90 days|This year|Custom dates
    Gui, PersonalStats:Add, Button, x185 y106 w137 h28 vPSFrom gPSFromPick, % LLARS_StatsDateCaption(span.From)
    Gui, PersonalStats:Add, Button, x334 y106 w137 h28 vPSTo gPSToPick, % LLARS_StatsDateCaption(span.To)
    Gui, PersonalStats:Add, DropDownList, x483 y106 w156 vPSFamily gPSFilterChanged, All families||RunCount|Timer|UntilDone
    Gui, PersonalStats:Add, Edit, x651 y106 w333 h28 vPSQuery gPSFilterChanged
    Gui, PersonalStats:Add, Text, x16 y148 w95 h23 BackgroundTrans, Outcome
    Gui, PersonalStats:Add, DropDownList, x111 y143 w205 vPSOutcome gPSFilterChanged, All outcomes||Completed|Stopped|Interrupted|Error
    Gui, PersonalStats:Add, Text, x334 y148 w109 h23 BackgroundTrans, Category
    Gui, PersonalStats:Add, DropDownList, x445 y143 w194 vPSCategory gPSFilterChanged, %options%
    Gui, PersonalStats:Add, Text, x651 y145 w333 h35 +Wrap BackgroundTrans, Categories use the current library; older or removed scripts may be unclassified.
    for i,title in ["Saved sessions","Total time","Completed sessions","Completed loops"]
    {
        x := 16+(i-1)*244, tx := x+8
        LLARS_VisualCard("PersonalStats",x,189,236,84)
        Gui, PersonalStats:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
        Gui, PersonalStats:Add, Text, x%tx% y196 w220 h22 Center BackgroundTrans, %title%
        Gui, PersonalStats:Font, % LLARS_ThemeFont("s19 Bold"), Segoe UI
        control := ["PSCount","PSTime","PSComplete","PSLoops"][i]
        Gui, PersonalStats:Add, Text, x%tx% y221 w220 h39 Center BackgroundTrans v%control%, -
    }
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, PersonalStats:Add, Text, x16 y281 w968 h24 BackgroundTrans vPSBreakdown
    Gui, PersonalStats:Add, Text, x16 y307 w968 h34 +Wrap BackgroundTrans vPSCoverage
    LLARS_VisualCard("PersonalStats",12,343,976,160)
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, PersonalStats:Add, Text, x24 y350 w260 h24 BackgroundTrans, Usage trend
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s9 Norm"), Segoe UI
    Gui, PersonalStats:Add, Text, x290 y352 w686 h22 Right BackgroundTrans vPSChartHint
    Gui, PersonalStats:Add, Picture, x24 y378 w952 h115 hwndLLARS_StatsChartHwnd gPSChartPick
    LLARS_VisualCard("PersonalStats",12,513,482,277)
    LLARS_VisualCard("PersonalStats",506,513,482,277)
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, PersonalStats:Add, Text, x24 y524 w183 h23 BackgroundTrans, Usage breakdown
    Gui, PersonalStats:Add, Text, x518 y524 w282 h23 BackgroundTrans, Matching sessions
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, PersonalStats:Add, DropDownList, x24 y555 w218 vPSGrouping gPSFilterChanged, By script||By day|By week|By month|By year
    Gui, PersonalStats:Add, DropDownList, x254 y555 w228 vPSMode gPSFilterChanged, Active time||Elapsed time
    Gui, PersonalStats:Add, Button, x800 y520 w176 h30 gPSShowAll vPSAll, Show all runs
    Gui, PersonalStats:Add, ListView, x24 y592 w458 h137 -Multi NoSortHdr vPSGroups gPSGroupClick, Group|Sessions|Time|ID
    Gui, PersonalStats:Add, Text, x24 y736 w458 h45 +Wrap BackgroundTrans vPSGroupHint
    Gui, PersonalStats:Add, ListView, x518 y561 w458 h168 -Multi NoSortHdr vPSRuns gPSRunClick, Script|Finished (local)|Outcome|Time|ID
    Gui, PersonalStats:Add, Text, x518 y736 w458 h45 +Wrap BackgroundTrans vPSRunHint
    Gui, PersonalStats:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, PersonalStats:Add, Button, x16 y803 w185 h36 gPSOpenRun vPSOpen, Open selected run
    Gui, PersonalStats:Add, Button, x210 y803 w185 h36 gPSReset, Reset filters
    Gui, PersonalStats:Add, Button, x404 y803 w185 h36 gPSExport vPSExport, Export summary
    Gui, PersonalStats:Add, Button, x598 y803 w185 h36 gPSHelp, Help
    Gui, PersonalStats:Add, Button, x792 y803 w192 h36 gPSClose, % fromHistory ? "Return to history" : "Close"
    Gui, %owner%:+Disabled
    Gui, PersonalStats:Show, w1000 h853 Center
    LLARS_VisualFinish("PersonalStats")
    SetTimer, PSGroupPoll, 150
    LLARS_StatsRefresh()
}

LLARS_StatsRefresh()
{
    global LLARS_StatsState, LLARS_StatsHwnd
    if !IsObject(LLARS_StatsState) || !LLARS_StatsHwnd
        return
    state := LLARS_StatsState
    state.FilterPending := false
    GuiControlGet, range, PersonalStats:, PSRange
    GuiControlGet, family, PersonalStats:, PSFamily
    GuiControlGet, outcome, PersonalStats:, PSOutcome
    GuiControlGet, category, PersonalStats:, PSCategory
    GuiControlGet, query, PersonalStats:, PSQuery
    GuiControlGet, mode, PersonalStats:, PSMode
    GuiControlGet, grouping, PersonalStats:, PSGrouping
    dates := LLARS_StatsRangeDates(range,SubStr(A_Now,1,8),state)
    from := dates.From, to := dates.To
    state.DateFrom := from, state.DateTo := to
    GuiControl, PersonalStats:, PSFrom, % LLARS_StatsDateCaption(from)
    GuiControl, PersonalStats:, PSTo, % LLARS_StatsDateCaption(to)
    invalid := !LLARS_StatsDateValid(from) || !LLARS_StatsDateValid(to) || from>to
    state.Busy := true, state.Group := 0, state.Mode := mode
    summary := LLARS_StatsAggregate(invalid ? [] : state.Records,from,to,family,Trim(query),mode,grouping,outcome,category,state.Categories)
    state.Summary := summary, state.Groups := summary.Groups
    state.Filters := {From:from,To:to,Family:family,Outcome:outcome,Category:category,Query:Trim(query),Mode:mode,Grouping:grouping}
    GuiControl, PersonalStats:, PSCount, % summary.Sessions
    GuiControl, PersonalStats:, PSTime, % summary.Sessions ? LLARS_InsightsDuration(mode="Active time" ? summary.Active : summary.Elapsed,true) : "-"
    GuiControl, PersonalStats:, PSComplete, % summary.Sessions ? summary.Completed . " / " . summary.Sessions . " (" . Round(100*summary.Completed/summary.Sessions,1) . "%)" : "-"
    GuiControl, PersonalStats:, PSLoops, % summary.RunCountSessions ? summary.Loops : "N/A"
    info := "Stopped " . summary.Stopped . "  /  Interrupted " . summary.Interrupted . "  /  Errors " . summary.Error
        . "  /  Paused time " . LLARS_InsightsDuration(summary.Paused,true) . "  /  " . mode
    GuiControl, PersonalStats:, PSBreakdown, %info%
    FormatTime, firstDay, % summary.First, yyyy-MM-dd
    FormatTime, lastDay, % summary.Last, yyyy-MM-dd
    coverage := invalid ? "Choose a From date on or before To." : (!summary.Sessions ? "No retained sessions match these filters." : "Local finish dates: " . firstDay . " to " . lastDay . "  /  RunCount loops only; active time excludes recorded pauses.")
    if summary.InvalidDates
        coverage .= "  /  " . summary.InvalidDates . " invalid finish dates excluded."
    if state.Rejected
        coverage .= "  /  " . state.Rejected . " unreadable records excluded."
    GuiControl, PersonalStats:, PSCoverage, %coverage%
    Gui, PersonalStats:Default
    Gui, PersonalStats:ListView, PSGroups
    LV_Delete()
    order := ""
    for i,group in state.Groups
        order .= (grouping="By script" ? Format("{:022.0f}",group.Time) : group.Key) . "|" . i . "`n"
    Sort, order, R
    shown := 0, state.ChartGroups := [], state.GroupRows := {}
    Loop, Parse, order, `n, `r
    {
        if (shown>=500)
            break
        if (A_LoopField="")
            continue
        index := SubStr(A_LoopField,InStr(A_LoopField,"|")+1)+0, group := state.Groups[index]
        row := LV_Add("",group.Title,group.Count,LLARS_InsightsDuration(group.Time,true),index), shown++
        state.GroupRows[index] := row
        if state.ChartGroups.Length()<12
            state.ChartGroups.Push(index)
    }
    LV_ModifyCol(1,237), LV_ModifyCol(2,75), LV_ModifyCol(3,128), LV_ModifyCol(4,0)
    if (grouping!="By script")
    {
        reversed := []
        for _,index in state.ChartGroups
            reversed.InsertAt(1,index)
        state.ChartGroups := reversed
    }
    state.Busy := false, state.GroupShown := shown
    command := "PersonalStats:" . (summary.Sessions ? "Enable" : "Disable")
    GuiControl, %command%, PSExport
    LLARS_StatsRuns()
}

LLARS_StatsRuns()
{
    global LLARS_StatsState
    state := LLARS_StatsState
    if !IsObject(state) || state.Busy
        return
    state.Busy := true, state.Visible := []
    group := state.Groups.HasKey(state.Group) ? state.Groups[state.Group] : ""
    records := IsObject(group) ? group.Records : state.Summary.Records
    Gui, PersonalStats:Default
    Gui, PersonalStats:ListView, PSRuns
    LV_Delete()
    for _, s in records
    {
        if (state.Visible.Length()>=500)
            break
        state.Visible.Push(s)
        FormatTime, stamp, % s.ended, MM/dd/yyyy HH:mm
        duration := state.Mode="Active time" ? Max(0,s.elapsedMS-s.pausedMS) : s.elapsedMS
        LV_Add("",s.title,stamp,s.outcome,LLARS_InsightsDuration(duration,true),state.Visible.Length())
    }
    LV_ModifyCol(1,147), LV_ModifyCol(2,136), LV_ModifyCol(3,83), LV_ModifyCol(4,82), LV_ModifyCol(5,0)
    if state.Visible.Length()
        LV_Modify(1,"Select Focus")
    state.Busy := false
    Gui, 1:Default
    GuiControl, PersonalStats:, PSGroupHint, % IsObject(group) ? group.Detail : state.GroupShown . " of " . state.Groups.Length() . " groups shown. Select a group to narrow matching runs."
    GuiControl, PersonalStats:, PSRunHint, % records.Length() ? state.Visible.Length() . " of " . records.Length() . " matching records shown. Double-click a row to reopen its report." : "No matching sessions."
    command := "PersonalStats:" . (state.Visible.Length() ? "Enable" : "Disable")
    GuiControl, %command%, PSOpen
    LLARS_StatsDraw()
}

LLARS_StatsClose()
{
    global LLARS_StatsState, LLARS_StatsHwnd, LLARS_StatsChartHwnd, LLARS_InsightsViewState, LLARS_InsightsLatest
    SetTimer, PSRefreshTick, Off
    SetTimer, PSGroupPoll, Off
    LLARS_StatsDateClose(false,false)
    if LLARS_StatsHwnd
    {
        owner := IsObject(LLARS_StatsState) ? LLARS_StatsState.Owner : "1"
        if (IsObject(LLARS_InsightsViewState) && LLARS_InsightsViewState.owner="PersonalStats")
        {
            LLARS_InsightsClose()
            LLARS_InsightsLatest := ""
        }
        Gui, PersonalStats:Destroy
        Gui, %owner%:-Disabled
        Gui, %owner%:Default
        Gui, %owner%:+LastFoundExist
        if WinExist()
            WinActivate
    }
    LLARS_StatsState := "", LLARS_StatsHwnd := 0, LLARS_StatsChartHwnd := 0
    LLARS_VisualPruneButtonRegistry()
}
PSFromPick:
LLARS_StatsDateOpen("From")
return
PSToPick:
LLARS_StatsDateOpen("To")
return
PSFilterChanged:
if IsObject(LLARS_StatsState)
{
    LLARS_StatsState.FilterPending := true
    SetTimer, PSRefreshTick, -180
}
return
PSRefreshTick:
LLARS_StatsRefresh()
return
PSGroupClick:
PSGroupPoll:
if (IsObject(LLARS_StatsState) && !LLARS_StatsState.Busy && !LLARS_StatsDateHwnd)
{
    Gui, PersonalStats:Default
    Gui, PersonalStats:ListView, PSGroups
    row := LV_GetNext(), index := 0
    if row
        LV_GetText(index,row,4)
    if (index+0!=LLARS_StatsState.Group)
    {
        LLARS_StatsState.Group := index+0
        LLARS_StatsRuns()
    }
}
return

PSShowAll:
if IsObject(LLARS_StatsState)
{
    Gui, PersonalStats:Default
    Gui, PersonalStats:ListView, PSGroups
    LV_Modify(0,"-Select")
    LLARS_StatsState.Group := 0
    LLARS_StatsRuns()
}
return
PSReset:
GuiControl, PersonalStats:Choose, PSRange, 1
GuiControl, PersonalStats:Choose, PSFamily, 1
GuiControl, PersonalStats:Choose, PSOutcome, 1
GuiControl, PersonalStats:Choose, PSCategory, 1
GuiControl, PersonalStats:Choose, PSGrouping, 1
GuiControl, PersonalStats:Choose, PSMode, 1
GuiControl, PersonalStats:, PSQuery,
LLARS_StatsRefresh()
return
PSRunClick:
if (A_GuiEvent!="DoubleClick")
    return
PSOpenRun:
if !IsObject(LLARS_StatsState)
    return
Gui, PersonalStats:Default
Gui, PersonalStats:ListView, PSRuns
row := LV_GetNext()
if !row
    return
LV_GetText(index,row,5)
review := LLARS_StatsState.Visible[index+0]
if IsObject(review)
{
    LLARS_HistoryOpenRun(review.Clone(),"PersonalStats")
}
return
HubPersonalStatistics:
LLARS_StatsOpen(A_ScriptDir)
return
PSHelp:
LLARS_HelpFromInsights("personal-statistics","PersonalStats")
return
PSClose:
PersonalStatsGuiClose:
PersonalStatsGuiEscape:
LLARS_StatsClose()
return

LLARS_StatsDraw()
{
    global LLARS_StatsState, LLARS_StatsChartHwnd
    state := LLARS_StatsState
    if !IsObject(state) || !LLARS_StatsChartHwnd
        return
    b := LLARS_ReportBitmap(LLARS_StatsChartHwnd)
    if !IsObject(b)
        return
    k := A_ScreenDPI/96.0, p := b.p, left := Round(105*k), right := b.w-Round(10*k)
    top := Round(8*k), bottom := b.h-Round(23*k), groups := state.ChartGroups
    state.ChartPlot := {Left:left,Right:right,Top:top,Bottom:bottom}
    if !groups.Length()
    {
        LLARS_ReportText(b.dc,0,0,b.w,b.h,"No retained runs match these filters.",0x8025)
        GuiControl, PersonalStats:, PSChartHint, No matching runs
        LLARS_ReportPresent("PersonalStats",LLARS_StatsChartHwnd,b)
        return
    }
    maximum := 0
    for _,index in groups
        maximum := Max(maximum,state.Groups[index].Time)
    if !maximum
    {
        LLARS_ReportText(b.dc,0,0,b.w,b.h,"Matching sessions have zero recorded time in this view.",0x8025)
        GuiControl, PersonalStats:, PSChartHint, Select a group in the table below
        LLARS_ReportPresent("PersonalStats",LLARS_StatsChartHwnd,b)
        state.ChartPlot := ""
        return
    }
    for _,fraction in [0,0.5,1]
    {
        y := bottom-(bottom-top)*fraction
        LLARS_ReportLine(b.dc,left,y,right,y,LLARS_ThemeBlend(p.panel,p.muted,0.3))
        LLARS_ReportText(b.dc,0,y-8*k,left-6*k,16*k,LLARS_InsightsDuration(Round(maximum*fraction),true),0x8026)
    }
    width := (right-left)/groups.Length()
    for i,index in groups
    {
        g := state.Groups[index], x := left+(i-1)*width, bar := (bottom-top)*g.Time/maximum
        color := state.Group=index ? p.accent : LLARS_ThemeBlend(p.panel,p.accent,0.70)
        if (bar>0)
            LLARS_ReportRect(b.dc,x+width*0.2,bottom-bar,width*0.6,bar,color)
        else
            LLARS_ReportLine(b.dc,x+width*0.2,bottom,x+width*0.8,bottom,color,2)
        label := state.Filters.Grouping="By script" ? g.Title : (state.Filters.Grouping="By week" || state.Filters.Grouping="By day" ? SubStr(g.Key,5,2) . "/" . SubStr(g.Key,7,2) : g.Title)
        LLARS_ReportText(b.dc,x,bottom,width,b.h-bottom,label,0x80A5)
    }
    note := state.Filters.Grouping="By script" ? "Largest groups by " . state.Mode : "Most recent periods by local finish date"
    note .= "  /  Select a bar to review runs"
    if state.Group
        note := state.Groups[state.Group].Title . "   ·   " . LLARS_InsightsDuration(state.Groups[state.Group].Time,true) . "   ·   " . state.Groups[state.Group].Count . " runs"
    GuiControl, PersonalStats:, PSChartHint, %note%
    LLARS_ReportPresent("PersonalStats",LLARS_StatsChartHwnd,b)
}

LLARS_StatsCSV(state)
{
    text := "Group,Details,Sessions,Completed,Time basis,Total time (ms),Total time,From,To,Run type,Script filter,Outcome filter,Category filter`r`n"
    for _,g in state.Groups
    {
        values := [g.Title,g.Detail,g.Count,g.Completed,state.Mode,g.Time,LLARS_InsightsDuration(g.Time,true)
            ,state.Filters.From,state.Filters.To,state.Filters.Family,state.Filters.Query,state.Filters.Outcome,state.Filters.Category]
        for j,value in values
            text .= (j=1 ? "" : ",") . LLARS_HistoryCSVCell(value)
        text .= "`r`n"
    }
    return text
}

PSChartPick:
if !IsObject(LLARS_StatsState) || !IsObject(LLARS_StatsState.ChartPlot) || !LLARS_StatsState.ChartGroups.Length()
    return
state := LLARS_StatsState, plot := state.ChartPlot
VarSetCapacity(pt,8,0)
if (!DllCall("GetCursorPos","Ptr",&pt) || !DllCall("ScreenToClient","Ptr",LLARS_StatsChartHwnd,"Ptr",&pt))
    return
x := NumGet(pt,0,"Int"), y := NumGet(pt,4,"Int")
if (x<plot.Left || x>=plot.Right || y<plot.Top || plot.Right<=plot.Left)
    return
slot := 1+Floor((x-plot.Left)*state.ChartGroups.Length()/(plot.Right-plot.Left))
index := state.ChartGroups[slot]
if state.GroupRows.HasKey(index)
{
    Gui, PersonalStats:Default
    Gui, PersonalStats:ListView, PSGroups
    LV_Modify(state.GroupRows[index],"Select Focus Vis")
    state.Group := index
    LLARS_StatsRuns()
}
return

PSExport:
if !IsObject(LLARS_StatsState) || !LLARS_StatsState.Summary.Sessions
    return
Gui, PersonalStats:+OwnDialogs
FileSelectFile, dest, S16, LLARS Personal Statistics.csv, Export filtered statistics, CSV (*.csv)
if (ErrorLevel || dest="")
    return
if !RegExMatch(dest,"i)\.csv$")
    dest .= ".csv"
if FileExist(dest)
{
    MsgBox, 262180, Export statistics, A file already exists. Replace it?
    IfMsgBox, No
        return
}
if !LLARS_WriteTextAtomic(dest,LLARS_StatsCSV(LLARS_StatsState),"UTF-8",true)
    MsgBox, 262192, Export statistics, The selected file could not be saved.
return
