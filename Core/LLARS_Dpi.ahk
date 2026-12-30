; Presentation geometry only. Keep AutoHotkey's existing DPI awareness and
; coordinate context: game input, capture and overlay geometry use their own paths.
LLARS_DpiWindowRect(hwnd, ByRef x, ByRef y, ByRef w, ByRef h)
{
    VarSetCapacity(rect,16,0)
    if (!hwnd || !DllCall("user32\GetWindowRect","Ptr",hwnd,"Ptr",&rect))
        return false
    x := NumGet(rect,0,"Int"), y := NumGet(rect,4,"Int")
    w := NumGet(rect,8,"Int")-x, h := NumGet(rect,12,"Int")-y
    return (w>0 && h>0)
}

LLARS_DpiClientSize(hwnd, ByRef w, ByRef h)
{
    VarSetCapacity(rect,16,0)
    if (!hwnd || !DllCall("user32\GetClientRect","Ptr",hwnd,"Ptr",&rect))
        return false
    w := NumGet(rect,8,"Int"), h := NumGet(rect,12,"Int")
    return (w>0 && h>0)
}

LLARS_DpiScalePercent(monitor)
{
    scale := 0
    if (monitor)
    {
        try result := DllCall("shcore\GetScaleFactorForMonitor","Ptr",monitor,"Int*",scale,"Int")
        catch
            return 0
        if (result!=0 || scale<100 || scale>500)
            return 0
    }
    return scale
}

LLARS_DpiWorkArea(owner := 0)
{
    if (owner && DllCall("user32\IsWindow","Ptr",owner))
        monitor := DllCall("user32\MonitorFromWindow","Ptr",owner,"UInt",2,"Ptr")
    else
        monitor := DllCall("user32\MonitorFromPoint","Int64",0,"UInt",1,"Ptr")
    VarSetCapacity(info,40,0), NumPut(40,info,0,"UInt")
    if (monitor && DllCall("user32\GetMonitorInfoW","Ptr",monitor,"Ptr",&info))
    {
        x := NumGet(info,20,"Int"), y := NumGet(info,24,"Int")
        w := NumGet(info,28,"Int")-x, h := NumGet(info,32,"Int")-y
    }
    else
    {
        SysGet, work, MonitorWorkArea
        x := workLeft, y := workTop, w := workRight-workLeft, h := workBottom-workTop
    }
    dpi := A_ScreenDPI>0 ? A_ScreenDPI : 96
    ; GUI commands use AHK's system-DPI logical units, not game coordinates.
    ; On a higher-scale secondary monitor leave a conservative margin for
    ; Windows bitmap scaling. Never increase the available logical area.
    monitorScale := LLARS_DpiScalePercent(monitor)
    fitDpi := Max(dpi,monitorScale*96/100)
    return {x:x,y:y,w:w,h:h,monitor:monitor,scale:monitorScale,dpi:dpi
        ,logicalW:Floor(w*96/fitDpi),logicalH:Floor(h*96/fitDpi)
        ,fitW:Floor(w*dpi/fitDpi),fitH:Floor(h*dpi/fitDpi)}
}

LLARS_DpiAwarenessText(hwnd := 0)
{
    context := 0
    try
    {
        context := hwnd ? DllCall("user32\GetWindowDpiAwarenessContext","Ptr",hwnd,"Ptr")
            : DllCall("user32\GetThreadDpiAwarenessContext","Ptr")
        if (!context)
            return "Unavailable"
        for _, item in [[-4,"Per-monitor v2"],[-3,"Per-monitor"],[-2,"System aware"],[-5,"Unaware (GDI scaled)"],[-1,"Unaware"]]
            if DllCall("user32\AreDpiAwarenessContextsEqual","Ptr",context,"Ptr",item[1],"Int")
                return item[2]
    }
    catch
        return "Unavailable"
    return "Unknown"
}

LLARS_DpiWindowDpi(hwnd)
{
    if (!hwnd)
        return 0
    try return DllCall("user32\GetDpiForWindow","Ptr",hwnd,"UInt")
    catch
        return 0
}

; Diagnostic only: compare stationary pointer readings without sending input,
; switching awareness, or reporting the user's pointer coordinates.
LLARS_DpiPointerSpace()
{
    VarSetCapacity(a,8,0), VarSetCapacity(b,8,0), VarSetCapacity(c,8,0)
    try
    {
        if (!DllCall("user32\GetPhysicalCursorPos","Ptr",&a)
            || !DllCall("user32\GetCursorPos","Ptr",&b)
            || !DllCall("user32\GetPhysicalCursorPos","Ptr",&c))
            return "Unavailable"
    }
    catch
        return "Unavailable"
    if (NumGet(a,0,"Int64")!=NumGet(c,0,"Int64"))
        return "Pointer moving; refresh while still"
    return NumGet(a,0,"Int64")=NumGet(b,0,"Int64") ? "Readings agree at pointer" : "Readings differ; check display scaling and recapture"
}

; Fixed presentation windows retain their native controls, font sizes and
; logical content dimensions. If the monitor cannot accommodate them, native
; scrollbars expose the remaining controls instead of clipping or shrinking text.
LLARS_DpiViewportState(hwnd, action := "", value := "")
{
    static viewports := {}
    if (action="set")
        viewports[hwnd] := value
    else if (action="remove")
        viewports.Delete(hwnd)
    return viewports.HasKey(hwnd) ? viewports[hwnd] : ""
}

LLARS_DpiViewportBind(hwnd, name)
{
    static callback := 0
    if (!hwnd)
        return
    if IsObject(LLARS_DpiViewportState(hwnd))
    {
        LLARS_DpiViewportFit(hwnd)
        return
    }
    if !LLARS_DpiWindowRect(hwnd,x,y,w,h) || !LLARS_DpiClientSize(hwnd,cw,ch)
        return
    if (!callback)
        callback := RegisterCallback("LLARS_DpiViewportProc","Fast",6)
    if (!callback || !LLARS_VisualInstallSubclass(hwnd,callback,78))
        return
    state := {name:name,needX:false,needY:false,contentW:cw,contentH:ch,frameW:Max(0,w-cw),frameH:Max(0,h-ch),sx:0,sy:0,wheelX:0,wheelY:0,wheelChildren:false,busy:false}
    LLARS_DpiViewportState(hwnd,"set",state)
    LLARS_DpiViewportFit(hwnd)
}

LLARS_DpiViewportFit(hwnd)
{
    s := LLARS_DpiViewportState(hwnd)
    if (!IsObject(s) || s.busy || DllCall("user32\IsIconic","Ptr",hwnd))
        return
    if !LLARS_DpiWindowRect(hwnd,x,y,w,h)
        return
    area := LLARS_DpiWorkArea(hwnd)
    if (area.fitW<240 || area.fitH<220)
        return
    s.busy := true
    try
    {
        maxW := area.fitW, maxH := area.fitH
        scrollW := DllCall("user32\GetSystemMetrics","Int",2,"Int")
        scrollH := DllCall("user32\GetSystemMetrics","Int",3,"Int")
        needX := s.contentW+s.frameW>maxW, needY := s.contentH+s.frameH>maxH
        ; One scrollbar consumes space and can require the other.
        needX := s.contentW+s.frameW+(needY?scrollW:0)>maxW
        needY := s.contentH+s.frameH+(needX?scrollH:0)>maxH
        needX := s.contentW+s.frameW+(needY?scrollW:0)>maxW
        targetW := Min(maxW,s.contentW+s.frameW+(needY?scrollW:0))
        targetH := Min(maxH,s.contentH+s.frameH+(needX?scrollH:0))
        ; Native scrollbars, never child/trackbar scroll messages.
        if (needX!=s.needX)
            DllCall("user32\ShowScrollBar","Ptr",hwnd,"Int",0,"Int",needX)
        if (needY!=s.needY)
            DllCall("user32\ShowScrollBar","Ptr",hwnd,"Int",1,"Int",needY)
        s.needX := needX, s.needY := needY
        nx := Max(area.x,Min(x,area.x+area.fitW-targetW))
        ny := Max(area.y,Min(y,area.y+area.fitH-targetH))
        if (nx!=x || ny!=y || targetW!=w || targetH!=h)
            DllCall("user32\SetWindowPos","Ptr",hwnd,"Ptr",0,"Int",nx,"Int",ny,"Int",targetW,"Int",targetH,"UInt",0x14)
        if !LLARS_DpiClientSize(hwnd,cw,ch)
            return
        LLARS_DpiViewportScroll(hwnd,Min(s.sx,Max(0,s.contentW-cw)),Min(s.sy,Max(0,s.contentH-ch)))
        if (needX)
            LLARS_DpiViewportBar(hwnd,0,s.contentW,cw,s.sx)
        if (needY)
            LLARS_DpiViewportBar(hwnd,1,s.contentH,ch,s.sy)
        if (!needX)
            s.wheelX := 0
        if (!needY)
            s.wheelY := 0
        ; A focused child can consume the wheel before the parent sees it.
        ; Attach only while the outer viewport actually needs scrolling.
        if (needX || needY || s.wheelChildren)
            LLARS_DpiViewportChildren(hwnd,needX || needY)
        s.wheelChildren := needX || needY
    }
    finally
        s.busy := false
}

LLARS_DpiViewportBar(hwnd,bar,total,page,pos)
{
    VarSetCapacity(si,28,0), NumPut(28,si,0,"UInt"), NumPut(7,si,4,"UInt")
    NumPut(0,si,8,"Int"), NumPut(Max(0,total-1),si,12,"Int")
    NumPut(Max(1,page),si,16,"UInt"), NumPut(pos,si,20,"Int")
    DllCall("user32\SetScrollInfo","Ptr",hwnd,"Int",bar,"Ptr",&si,"Int",1)
}

LLARS_DpiViewportScroll(hwnd,nx,ny)
{
    s := LLARS_DpiViewportState(hwnd)
    if (!IsObject(s) || (nx=s.sx && ny=s.sy))
        return
    dx := nx-s.sx, dy := ny-s.sy
    ; Translate direct children only. Nested tab pages move with their parent.
    ; Preserve sizes, fonts, bitmaps, HWNDs, z-order and native callbacks.
    child := DllCall("user32\GetWindow","Ptr",hwnd,"UInt",5,"Ptr")
    VarSetCapacity(rect,16,0)
    while child
    {
        next := DllCall("user32\GetWindow","Ptr",child,"UInt",2,"Ptr")
        if DllCall("user32\GetWindowRect","Ptr",child,"Ptr",&rect)
        {
            DllCall("user32\MapWindowPoints","Ptr",0,"Ptr",hwnd,"Ptr",&rect,"UInt",2)
            DllCall("user32\SetWindowPos","Ptr",child,"Ptr",0,"Int",NumGet(rect,0,"Int")-dx,"Int",NumGet(rect,4,"Int")-dy,"Int",0,"Int",0,"UInt",0x1D)
        }
        child := next
    }
    s.sx := nx, s.sy := ny
    DllCall("user32\RedrawWindow","Ptr",hwnd,"Ptr",0,"Ptr",0,"UInt",0x185)
}

; Keep wheel navigation local to registered presentation windows. Native child
; controls can receive the wheel even while the pointer is over the background.
; Remove these subclasses when the overflow disappears or the control is destroyed.
LLARS_DpiViewportChildren(hwnd,enable)
{
    global LLARS_VisualSubclasses
    static callback := 0
    if (!callback && enable)
        callback := RegisterCallback("LLARS_DpiViewportChildProc","Fast",6)
    if (!callback)
        return
    child := DllCall("user32\GetWindow","Ptr",hwnd,"UInt",5,"Ptr")
    while child
    {
        next := DllCall("user32\GetWindow","Ptr",child,"UInt",2,"Ptr")
        key := child . ":" . callback . ":79"
        installed := IsObject(LLARS_VisualSubclasses) && LLARS_VisualSubclasses.HasKey(key)
        if (enable && !installed)
            LLARS_VisualInstallSubclass(child,callback,79)
        else if (!enable && installed)
            LLARS_VisualRemoveSubclass(child,callback,79)
        LLARS_DpiViewportChildren(child,enable)
        child := next
    }
}

LLARS_DpiViewportChildProc(hwnd,msg,wParam,lParam,id,callback)
{
    savedError := ErrorLevel
    if (msg=0x82)
        LLARS_VisualRemoveSubclass(hwnd,callback,id)
    else if (msg=0x20A || msg=0x20E)
    {
        root := DllCall("user32\GetAncestor","Ptr",hwnd,"UInt",2,"Ptr")
        if LLARS_DpiViewportWheel(root,hwnd,msg,wParam,lParam)
        {
            ErrorLevel := savedError
            return 0
        }
    }
    result := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
    ErrorLevel := savedError
    return result
}

; The screen point in either wheel message is signed on both axes. Determine
; the actual control under the pointer without consulting or changing CoordMode.
LLARS_DpiViewportWheelTarget(root,s,lParam)
{
    global LLARS_FlowCanvas
    x := lParam&0xFFFF, y := (lParam>>16)&0xFFFF
    x := x>=32768 ? x-65536 : x
    y := y>=32768 ? y-65536 : y
    hit := DllCall("user32\WindowFromPoint","Int64",((x&0xFFFFFFFF)|(y<<32)),"Ptr")
    if (!hit || (hit!=root && !DllCall("user32\IsChild","Ptr",root,"Ptr",hit)))
        return false
    ; Native readers, lists, choices and sliders retain their own wheel input.
    ; The Creator flow canvas also has its own wheel navigation. Movement
    ; Studio's pixel canvases never register an outer viewport.
    if (s.name="CreatorFlow" && LLARS_FlowCanvas
        && DllCall("user32\IsChild","Ptr",root,"Ptr",LLARS_FlowCanvas)
        && DllCall("user32\IsWindowVisible","Ptr",LLARS_FlowCanvas)
        && LLARS_DpiWindowRect(LLARS_FlowCanvas,fx,fy,fw,fh)
        && x>=fx && x<fx+fw && y>=fy && y<fy+fh)
        return false
    while (hit && hit!=root)
    {
        class := LLARS_ThemeClass(hit)
        if class in SysListView32,SysTreeView32,SysHeader32,ListBox,ComboBox,ComboBoxEx32,ComboLBox,msctls_trackbar32,msctls_updown32,ScrollBar,SysDateTimePick32,SysMonthCal32
            return false
        if (InStr(class,"RichEdit")=1 || (class="Edit" && (DllCall("user32\GetWindowLongW","Ptr",hit,"Int",-16,"UInt")&4)))
            return false
        hit := DllCall("user32\GetParent","Ptr",hit,"Ptr")
    }
    return hit=root
}

LLARS_DpiViewportComboOpen(root,receiver)
{
    ; A drop-down popup has a different HWND and may still own the wheel.
    focus := DllCall("user32\GetFocus","Ptr")
    for _, start in [receiver,focus]
    {
        if (!start || (start!=root && !DllCall("user32\IsChild","Ptr",root,"Ptr",start)))
            continue
        child := start
        while (child && child!=root)
        {
            if (LLARS_ThemeClass(child)="ComboBox" && DllCall("user32\SendMessageW","Ptr",child,"UInt",0x157,"Ptr",0,"Ptr",0,"Ptr"))
                return true
            child := DllCall("user32\GetParent","Ptr",child,"Ptr")
        }
    }
    return false
}

LLARS_DpiViewportWheel(root,receiver,msg,wParam,lParam)
{
    s := LLARS_DpiViewportState(root)
    if (!IsObject(s) || s.busy || (!s.needX && !s.needY) || (wParam&0x8)
        || !DllCall("user32\IsWindowVisible","Ptr",root) || DllCall("user32\IsIconic","Ptr",root))
        return false
    if (DllCall("user32\GetCapture","Ptr") || !LLARS_DpiViewportWheelTarget(root,s,lParam)
        || LLARS_DpiViewportComboOpen(root,receiver))
        return false
    ; Vertical wheel prefers vertical overflow. Shift or a horizontal wheel
    ; selects horizontal scrolling; a width-only viewport accepts either wheel.
    axis := msg=0x20E ? 0 : ((wParam&4) && s.needX ? 0 : s.needY ? 1 : 0)
    if (!(axis?s.needY:s.needX) || !LLARS_DpiClientSize(root,cw,ch))
        return false
    page := axis?ch:cw, total := axis?s.contentH:s.contentW, pos := axis?s.sy:s.sx
    limit := Max(0,total-page)
    if (!limit)
        return false
    delta := (wParam>>16)&0xFFFF
    delta := delta>=32768 ? delta-65536 : delta
    ; Windows supports page-at-a-time, disabled and configurable wheel rates.
    count := 3
    if !DllCall("user32\SystemParametersInfoW","UInt",axis?0x68:0x6C,"UInt",0,"UInt*",count,"UInt",0,"Int")
        count := 3
    step := count=0xFFFFFFFF ? page : Min(page,count*Max(24,Round(32*A_ScreenDPI/96)))
    ; Preserve sub-notch precision on high-resolution wheels and trackpads.
    ; Positive horizontal-wheel deltas move right; vertical-wheel deltas move up.
    key := axis ? "wheelY" : "wheelX"
    if (!step)
    {
        s[key] := 0
        return true
    }
    amount := s[key] + (msg=0x20E?delta:-delta)*step
    pixels := amount<0 ? Ceil(amount/120) : Floor(amount/120)
    next := Max(0,Min(limit,pos+pixels))
    s[key] := (next=0 && amount<0 || next=limit && amount>0) ? 0 : amount-pixels*120
    if (next=pos)
        return true
    s.busy := true
    try
    {
        LLARS_DpiViewportScroll(root,axis?s.sx:next,axis?next:s.sy)
        LLARS_DpiViewportBar(root,axis,total,page,next)
    }
    finally
        s.busy := false
    ; Do not forward a handled wheel event to a parent a second time.
    return true
}

LLARS_DpiViewportProc(hwnd,msg,wParam,lParam,id,callback)
{
    savedError := ErrorLevel
    s := LLARS_DpiViewportState(hwnd)
    if ((msg=0x20A || msg=0x20E) && LLARS_DpiViewportWheel(hwnd,hwnd,msg,wParam,lParam))
    {
        ErrorLevel := savedError
        return 0
    }
    if (IsObject(s) && !s.busy && (msg=0x114 || msg=0x115) && !lParam && (msg=0x114?s.needX:s.needY))
    {
        if LLARS_DpiClientSize(hwnd,cw,ch)
        {
            axis := msg=0x114?0:1
            page := axis?ch:cw, total := axis?s.contentH:s.contentW, pos := axis?s.sy:s.sx
            code := wParam&0xFFFF, step := Max(24,Round(32*A_ScreenDPI/96))
            if (code=0 || code=1)
                pos += code=0?-step:step
            else if (code=2 || code=3)
                pos += code=2?-page:page
            else if (code=4 || code=5)
            {
                VarSetCapacity(si,28,0), NumPut(28,si,0,"UInt"), NumPut(0x10,si,4,"UInt")
                if DllCall("user32\GetScrollInfo","Ptr",hwnd,"Int",axis,"Ptr",&si)
                    pos := NumGet(si,24,"Int")
            }
            else if (code=6 || code=7)
                pos := code=6?0:total
            pos := Max(0,Min(pos,Max(0,total-page)))
            s[axis?"wheelY":"wheelX"] := 0
            s.busy := true
            try
            {
                LLARS_DpiViewportScroll(hwnd,axis?s.sx:pos,axis?pos:s.sy)
                LLARS_DpiViewportBar(hwnd,axis,total,page,pos)
            }
            finally
                s.busy := false
        }
        ErrorLevel := savedError
        return 0
    }
    if (msg=0x82)
    {
        LLARS_DpiViewportState(hwnd,"remove")
        LLARS_VisualRemoveSubclass(hwnd,callback,id)
    }
    result := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
    ; Re-evaluate after dragging between monitors and after display changes.
    if (IsObject(s) && !s.busy && DllCall("user32\IsWindowVisible","Ptr",hwnd) && (msg=0x232 || msg=0x7E || (msg=0x1A && wParam=0x2F)))
        LLARS_DpiViewportFit(hwnd)
    ErrorLevel := savedError
    return result
}

; Absolute GUI layout moves must remain in content coordinates when scrolled.
; Width/height-only changes and nested tab controls keep their normal behavior.
LLARS_DpiGuiMove(guiName,control,options)
{
    GuiControlGet, child, %guiName%:Hwnd, %control%
    parent := child ? DllCall("user32\GetParent","Ptr",child,"Ptr") : 0
    s := LLARS_DpiViewportState(parent)
    if IsObject(s)
    {
        for _, axis in ["x","y"]
            if RegExMatch(options,"i)(^|\s)" . axis . "(-?\d+)(?=\s|$)",m)
            {
                offset := axis="x"?s.sx:s.sy
                options := RegExReplace(options,"i)(^|\s)" . axis . "(-?\d+)(?=\s|$)",m1 . axis . (m2-Round(offset*96/A_ScreenDPI)),,1)
            }
    }
    GuiControl, %guiName%:Move, %control%, %options%
}
