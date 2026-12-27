; Launcher-only inspection, diagnostics and local exports of simulated samples.
LLARS_ReviewReady()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (!IsObject(lab) || !lab.valid || !IsObject(lab.run))
    {
        if IsObject(lab)
            LLARS_LabNote("Generate a valid preview before reviewing or exporting results.")
        return false
    }
    return !IsObject(lab.chooser) && !IsObject(lab.review) && !IsObject(lab.validation) && !IsObject(lab.tool) && !IsObject(lab.analysis)
}

LLARS_ReviewOpen()
{
    global LLARS_Lab, ReviewTest, ReviewPath, ReviewScale, ReviewColor, ReviewReference, ReviewGrid, ReviewArrows
    global ReviewZoom, ReviewPanX, ReviewPanY, ReviewSample, ReviewReadout, ReviewScaleNote
    Critical
    if !LLARS_ReviewReady()
        return
    lab := LLARS_Lab
    LLARS_LabTransport("pause")
    owner := lab.wide ? lab.wideHwnd : lab.hwnd
    ownerGui := lab.wide ? "LabWide" : "Motion"
    state := {owner:owner,ownerGui:ownerGui,tests:lab.run.layers,ready:false}
    lab.review := state
    Gui, StudioReview:New, % "+Owner" . owner . " +OwnDialogs +AlwaysOnTop -DPIScale +HwndreviewHwnd", Movement Studio - Path inspector
    state.hwnd := reviewHwnd
    Gui, StudioReview:Margin, 0, 0
    LLARS_VisualPrepare("StudioReview")
    width := 920
    height := Min(636,Max(572,lab.area.h-64))
    state.w := 600
    state.h := height-258
    LLARS_VisualBanner("StudioReview",width,73)
    Gui, StudioReview:Font, % LLARS_ThemeFont("s" . Max(8,Round(1440/A_ScreenDPI)) . " Bold cFFFFFF"), Segoe UI
    Gui, StudioReview:Add, Text, x12 y8 w896 h28 Center BackgroundTrans, LLARS
    Gui, StudioReview:Font, % LLARS_ThemeFont("s" . Max(7,Round(1056/A_ScreenDPI)) . " Bold cDCE7F4"), Segoe UI
    Gui, StudioReview:Add, Text, x12 y39 w896 h25 Center BackgroundTrans, Path inspector
    body := Max(6,Round(1152/A_ScreenDPI))
    Gui, StudioReview:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
    Gui, StudioReview:Add, Text, x20 y83 w240 h22, Test
    Gui, StudioReview:Add, Text, x274 y83 w151 h22, Path
    Gui, StudioReview:Add, Text, x439 y83 w181 h22, Scale
    Gui, StudioReview:Add, Text, x640 y83 w260 h22, Color path by
    choices := ""
    for i,test in state.tests
        choices .= (i=1 ? "" : "|") . i . ". " . test.name
    Gui, StudioReview:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
    Gui, StudioReview:Add, DropDownList, x20 y109 w240 r8 AltSubmit Choose1 vReviewTest gStudioReviewTestChange, %choices%
    Gui, StudioReview:Add, DropDownList, x274 y109 w151 r8 AltSubmit vReviewPath gStudioReviewChange, Path 1
    Gui, StudioReview:Add, DropDownList, x439 y109 w181 r3 AltSubmit Choose1 vReviewScale gStudioReviewChange, Fit to view|Actual pixels (1:1)|Target detail
    Gui, StudioReview:Add, DropDownList, x640 y109 w260 r3 AltSubmit Choose1 vReviewColor gStudioReviewChange, Test color|Speed|Acceleration / deceleration
    Gui, StudioReview:Add, Picture, % "x20 y148 w600 h" . state.h . " hwndreviewCanvas gStudioReviewPick"
    state.canvas := reviewCanvas
    state.combos := []
    for _,id in ["ReviewTest","ReviewPath","ReviewScale","ReviewColor"]
    {
        GuiControlGet, comboHwnd, StudioReview:Hwnd, %id%
        if (comboHwnd)
            state.combos.Push(comboHwnd)
    }
    DllCall("user32\SetWindowPos","Ptr",reviewCanvas,"Ptr",1,"Int",0,"Int",0,"Int",0,"Int",0,"UInt",0x13)
    Gui, StudioReview:Add, Checkbox, x640 y152 w260 h26 Checked vReviewReference gStudioReviewChange, Straight-line reference
    Gui, StudioReview:Add, Checkbox, x640 y181 w260 h26 Checked vReviewGrid gStudioReviewChange, Pixel grid and ruler
    Gui, StudioReview:Add, Checkbox, x640 y210 w260 h26 Checked vReviewArrows gStudioReviewChange, Direction arrows
    Gui, StudioReview:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
    Gui, StudioReview:Add, Text, x640 y247 w260 h23 vReviewScaleNote, Zoom
    Gui, StudioReview:Add, Text, x640 y306 w260 h23, Horizontal pan
    Gui, StudioReview:Add, Text, x640 y365 w260 h23, Vertical pan
    Gui, StudioReview:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
    Gui, StudioReview:Add, Slider, x640 y272 w260 h26 Range5-1600 NoTicks AltSubmit hwndreviewZoomSlider vReviewZoom gStudioReviewChange, 100
    state.zoomSlider := reviewZoomSlider
    Gui, StudioReview:Add, Slider, x640 y331 w260 h26 Range0-2000 NoTicks AltSubmit vReviewPanX gStudioReviewChange, 1000
    Gui, StudioReview:Add, Slider, x640 y390 w260 h26 Range0-2000 NoTicks AltSubmit vReviewPanY gStudioReviewChange, 1000
    Gui, StudioReview:Add, Text, x640 y426 w260 h76 +Wrap hwndreviewHint, Drag to pan. Scroll to zoom. Click a point or use the lower slider to inspect samples.
    y := height-104
    Gui, StudioReview:Add, Text, % "x20 y" . y . " w600 h47 +Wrap vReviewReadout",
    Gui, StudioReview:Add, Slider, % "x20 y" . (height-49) . " w600 h26 Range1-2 NoTicks AltSubmit hwndreviewSampleSlider vReviewSample gStudioReviewChange", 1
    state.sampleSlider := reviewSampleSlider
    LLARS_ReviewAttachSamplePaint(reviewSampleSlider)
    Gui, StudioReview:Font, % LLARS_ThemeFont("s" . body . " Bold c24324A"), Segoe UI
    Gui, StudioReview:Add, Button, % "x640 y" . (height-53) . " w126 h36 gStudioReviewReset", Reset view
    Gui, StudioReview:Add, Button, % "x774 y" . (height-53) . " w126 h36 gStudioReviewClose", Close
    LLARS_ReviewTestChange(lab.active)
    Gui, %ownerGui%:+Disabled
    LLARS_VisualAttachStudioPaint(reviewHwnd)
    LLARS_VisualStyleControls(reviewHwnd)
    Gui, StudioReview:Show, % "w" . width . " h" . height . " Center"
    LLARS_VisualFinish("StudioReview")
    state.ready := true
    LLARS_ReviewPaint()
    if !LLARS_ReviewAttachPointer(state.canvas)
        GuiControl, StudioReview:, %reviewHint%, Use pan sliders. Scroll to zoom. Click a point or use the lower sample slider.
    OnMessage(0x20A,"LLARS_ReviewWheel")
    SetTimer, StudioReviewTick, 33
    WinActivate, % "ahk_id " . reviewHwnd
}

LLARS_ReviewTestChange(initial := 1)
{
    global LLARS_Lab
    state := LLARS_Lab.review
    if !IsObject(state)
        return
    GuiControlGet, selected, StudioReview:, ReviewTest
    test := state.tests[selected]
    if !IsObject(test)
        return
    choices := "|"
    Loop, % test.count
        choices .= (A_Index=1 ? "" : "|") . "Path " . A_Index . (test.paths[A_Index].overshoot ? " • return" : "")
    GuiControl, StudioReview:, ReviewPath, %choices%
    GuiControl, StudioReview:Choose, ReviewPath, % Max(1,Min(initial,test.count))
    state.testIndex := 0
    LLARS_ReviewPaint()
}

LLARS_ReviewReset()
{
    global LLARS_Lab
    state := LLARS_Lab.review
    if !IsObject(state)
        return
    GuiControl, StudioReview:Choose, ReviewScale, 1
    GuiControl, StudioReview:, ReviewZoom, 100
    GuiControl, StudioReview:, ReviewPanX, 1000
    GuiControl, StudioReview:, ReviewPanY, 1000
    LLARS_ReviewSetSample(state,1)
    LLARS_ReviewPaint()
}

; Keep the native trackbar's range equal to the actual sample indices.
; Position changes invalidate the child without forcing a nested paint.
LLARS_ReviewSetSample(state,index)
{
    if (!IsObject(state) || !state.sampleSlider || !state.sampleCount)
        return false
    index := Max(1,Min(state.sampleCount,Round(index)))
    hwnd := state.sampleSlider
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x405,"Ptr",1,"Ptr",index,"Ptr")
    DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",0)
    return true
}

LLARS_ReviewSampleIndex(state,t,p,n)
{
    hwnd := state.sampleSlider
    if (!hwnd || !DllCall("user32\IsWindow","Ptr",hwnd) || n<2)
        return 0
    changed := state.testIndex!=t || state.pathIndex!=p || state.sampleCount!=n
    if (changed)
    {
        state.testIndex := t
        state.pathIndex := p
        state.sampleCount := n
        ; Native range 1..N, one sample per arrow key and a tenth per page.
        DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x407,"Ptr",0,"Ptr",1,"Ptr")
        DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x408,"Ptr",0,"Ptr",n,"Ptr")
        DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x417,"Ptr",0,"Ptr",1,"Ptr")
        DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x415,"Ptr",0,"Ptr",Max(1,Round((n-1)/10)),"Ptr")
    }
    ; Sample navigation is available in both scale modes. Only zoom is
    ; disabled at actual pixel scale.
    if !DllCall("user32\IsWindowEnabled","Ptr",hwnd)
    {
        DllCall("user32\EnableWindow","Ptr",hwnd,"Int",1)
        DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",1)
    }
    if (changed)
        LLARS_ReviewSetSample(state,1)
    return Max(1,Min(n,DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x400,"Ptr",0,"Ptr",0,"Ptr")))
}

LLARS_ReviewAttachSamplePaint(hwnd)
{
    static callback := 0
    if (!callback)
        callback := RegisterCallback("LLARS_ReviewSampleProc","Fast",6)
    if (!hwnd || !callback)
        return false
    ; Native trackbar still owns its range, capture, focus and keyboard input.
    ; Only this one child's drawing is replaced; never repaint inside WM_HSCROLL.
    DllCall("uxtheme\SetWindowTheme","Ptr",hwnd,"WStr","","WStr","")
    return LLARS_VisualInstallSubclass(hwnd,callback,4)
}

LLARS_ReviewSampleProc(hwnd,msg,wParam,lParam,subclassId,callback)
{
    savedError := ErrorLevel
    if (msg=0x14) ; WM_ERASEBKGND: WM_PAINT fills the complete child.
        result := 1
    else if (msg=0xF || msg=0x318) ; WM_PAINT / WM_PRINTCLIENT
    {
        if (msg=0xF)
        {
            VarSetCapacity(ps,80,0)
            dc := DllCall("user32\BeginPaint","Ptr",hwnd,"Ptr",&ps,"Ptr")
            if (dc)
                LLARS_ReviewDrawSampleSlider(hwnd,dc)
            DllCall("user32\EndPaint","Ptr",hwnd,"Ptr",&ps)
        }
        else if (wParam)
            LLARS_ReviewDrawSampleSlider(hwnd,wParam)
        result := 0
    }
    else
    {
        if (msg=0x82)
            LLARS_VisualRemoveSubclass(hwnd,callback,subclassId)
        result := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
        ; Native dragging and keyboard handling may update the track directly.
        ; Request one normal paint after those operations have returned.
        if (msg=0x7 || msg=0x8 || msg=0xA || msg=0x100 || msg=0x101 || (msg=0x200 && (wParam&1)) || msg=0x201 || msg=0x202 || msg=0x20A || msg=0x215 || msg=0x405 || msg=0x407 || msg=0x408)
            DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",0)
    }
    ErrorLevel := savedError
    return result
}

LLARS_ReviewDrawSampleSlider(hwnd,dc)
{
    VarSetCapacity(bounds,16,0), VarSetCapacity(thumb,16,0), VarSetCapacity(channel,16,0)
    if !DllCall("user32\GetClientRect","Ptr",hwnd,"Ptr",&bounds)
        return
    w := NumGet(bounds,8,"Int"), h := NumGet(bounds,12,"Int")
    if (w<24 || h<8)
        return
    p := LLARS_Theme()
    enabled := DllCall("user32\IsWindowEnabled","Ptr",hwnd)
    accent := enabled ? p.accent : p.muted
    ; Use the native thumb center and channel bounds to match hit testing.
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x419,"Ptr",0,"Ptr",&thumb)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x41A,"Ptr",0,"Ptr",&channel)
    left := Max(1,NumGet(channel,0,"Int")), right := Min(w-1,NumGet(channel,8,"Int"))
    tl := NumGet(thumb,0,"Int"), tr := NumGet(thumb,8,"Int")
    tt := NumGet(thumb,4,"Int"), tb := NumGet(thumb,12,"Int")
    ; During initial layout or a range change, a native rectangle may not yet
    ; be populated. Derive a safe visual fallback from the live native value.
    if (right<=left)
        left := 9, right := w-9
    if (tr<=tl || tb<=tt || tl>=w || tr<=0 || tt>=h || tb<=0)
    {
        low := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x401,"Ptr",0,"Ptr",0,"Ptr")
        high := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x402,"Ptr",0,"Ptr",0,"Ptr")
        pos := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x400,"Ptr",0,"Ptr",0,"Ptr")
        center := Round(left+(right-left)*Max(0,Min(1,(pos-low)/Max(1,high-low))))
        tl := center-6, tr := center+6, tt := Max(1,Floor(h/2)-9), tb := Min(h-1,tt+18)
    }
    cx := Max(left,Min(right,Round((tl+tr)/2)))
    cy := Max(3,Min(h-3,Round((tt+tb)/2)))
    DllCall("user32\FillRect","Ptr",dc,"Ptr",&bounds,"Ptr",LLARS_ThemeSolidBrush(p.surface))
    LLARS_ReviewSliderRect(dc,left,cy-2,right,cy+2,p.muted)
    if (cx>left)
        LLARS_ReviewSliderRect(dc,left,cy-2,cx,cy+2,accent)
    top := Max(1,tt), bottom := Min(h-1,tb)
    l := Max(1,tl), r := Min(w-1,tr)
    if (r>l && bottom>top)
    {
        LLARS_ReviewSliderRect(dc,l,top,r,bottom,accent)
        if (DllCall("user32\GetFocus","Ptr")=hwnd)
        {
            VarSetCapacity(focus,16,0)
            NumPut(Max(0,l-2),focus,0,"Int"), NumPut(Max(0,top-2),focus,4,"Int")
            NumPut(Min(w,r+2),focus,8,"Int"), NumPut(Min(h,bottom+2),focus,12,"Int")
            DllCall("user32\FrameRect","Ptr",dc,"Ptr",&focus,"Ptr",LLARS_ThemeSolidBrush(p.text))
        }
    }
}

LLARS_ReviewSliderRect(dc,l,t,r,b,rgb)
{
    VarSetCapacity(rect,16,0)
    NumPut(l,rect,0,"Int"), NumPut(t,rect,4,"Int"), NumPut(r,rect,8,"Int"), NumPut(b,rect,12,"Int")
    DllCall("user32\FillRect","Ptr",dc,"Ptr",&rect,"Ptr",LLARS_ThemeSolidBrush(rgb))
}

LLARS_ReviewTransform(sample,w,h,actual,zoom,panX,panY,targetDetail := false)
{
    points := sample.pts
    minX := maxX := points[1].x
    minY := maxY := points[1].y
    for _,pt in points
    {
        minX := Min(minX,pt.x)
        maxX := Max(maxX,pt.x)
        minY := Min(minY,pt.y)
        maxY := Max(maxY,pt.y)
    }
    plotH := h-28
    if targetDetail
    {
        last := points[points.Length()]
        minX := last.x-40, maxX := last.x+40
        minY := last.y-30, maxY := last.y+30
    }
    spanX := Max(1,maxX-minX)
    spanY := Max(1,maxY-minY)
    scale := actual ? 1.0 : Min((w-64)/spanX,(plotH-64)/spanY)*zoom/100.0
    rangeX := Max(w/2,(spanX*scale+w)/2)
    rangeY := Max(plotH/2,(spanY*scale+plotH)/2)
    ox := w/2-(minX+maxX)*scale/2-(panX-1000)*rangeX/1000.0
    oy := plotH/2-(minY+maxY)*scale/2-(panY-1000)*rangeY/1000.0
    projected := []
    for _,pt in points
        projected.Push({x:Round(ox+pt.x*scale),y:Round(oy+pt.y*scale)})
    needed := Max(1,48/scale)
    magnitude := 10**Floor(Log(needed))
    grid := needed<=magnitude ? magnitude : needed<=2*magnitude ? 2*magnitude : needed<=5*magnitude ? 5*magnitude : 10*magnitude
    return {points:projected,scale:scale,ox:ox,oy:oy,grid:grid,plotH:plotH,rangeX:rangeX,rangeY:rangeY}
}

LLARS_ReviewQueuePaint()
{
    global LLARS_Lab
    state := LLARS_Lab.review
    if (IsObject(state) && state.ready)
        state.pending := true
}

LLARS_ReviewPaint()
{
    global LLARS_Lab
    Critical
    state := LLARS_Lab.review
    if (!IsObject(state) || !state.ready)
        return
    for _,hwnd in state.combos
    {
        if DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x157,"Ptr",0,"Ptr",0,"Ptr")
        {
            state.pending := true
            return
        }
    }
    state.pending := false
    GuiControlGet, t, StudioReview:, ReviewTest
    GuiControlGet, p, StudioReview:, ReviewPath
    GuiControlGet, scaleMode, StudioReview:, ReviewScale
    GuiControlGet, color, StudioReview:, ReviewColor
    GuiControlGet, reference, StudioReview:, ReviewReference
    GuiControlGet, grid, StudioReview:, ReviewGrid
    GuiControlGet, arrows, StudioReview:, ReviewArrows
    GuiControlGet, zoom, StudioReview:, ReviewZoom
    GuiControlGet, panX, StudioReview:, ReviewPanX
    GuiControlGet, panY, StudioReview:, ReviewPanY
    test := state.tests[t]
    if (!IsObject(test) || p<1 || p>test.count)
        return
    sample := test.paths[p]
    n := sample.pts.Length()
    index := LLARS_ReviewSampleIndex(state,t,p,n)
    if (!index)
        return
    actual := scaleMode=2
    ; Toggle only the zoom control, without disturbing focus or sample input.
    if (DllCall("user32\IsWindowEnabled","Ptr",state.zoomSlider)=actual)
    {
        DllCall("user32\EnableWindow","Ptr",state.zoomSlider,"Int",!actual)
        DllCall("user32\InvalidateRect","Ptr",state.zoomSlider,"Ptr",0,"Int",1)
    }
    GuiControl, StudioReview:, ReviewScaleNote, % actual ? "Actual pixel scale (1:1)" : "Zoom: " . zoom . "%"
    state.sample := sample
    state.zoom := zoom
    state.actual := actual
    state.panX := panX
    state.panY := panY
    state.targetDetail := scaleMode=3
    state.project := LLARS_ReviewTransform(sample,state.w,state.h,actual,zoom,panX,panY,state.targetDetail)
    state.paintedSample := index
    point := sample.pts[index]
    readout := "Sample " . index . " / " . sample.pts.Length() . "     Time " . Round(sample.ms*(index-1)/(sample.pts.Length()-1),1) . " ms     (" . point.x . ", " . point.y . ") px"
    readout .= "`nSpeed " . Round(sample.v[index],1) . " px/s  /  Accel " . Round(sample.a[index],1) . " px/s²" . (sample.overshoot ? "  /  Return +" . Round(sample.extent,1) . " px" : "  /  Direct")
    GuiControl, StudioReview:, ReviewReadout, %readout%
    screen := DllCall("GetDC","Ptr",0,"Ptr")
    dc := DllCall("gdi32\CreateCompatibleDC","Ptr",screen,"Ptr")
    bmp := DllCall("gdi32\CreateCompatibleBitmap","Ptr",screen,"Int",state.w,"Int",state.h,"Ptr")
    DllCall("ReleaseDC","Ptr",0,"Ptr",screen)
    if (dc && bmp)
    {
        old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
        LLARS_ReviewDraw(dc,state,test,sample,index,color,reference,grid,arrows)
        DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        GuiControl, StudioReview:, % state.canvas, % "HBITMAP:*" . bmp
    }
    if (bmp)
        DllCall("gdi32\DeleteObject","Ptr",bmp)
    if (dc)
        DllCall("gdi32\DeleteDC","Ptr",dc)
    ; The picture update and the native trackbar repaint are separate passes.
    DllCall("user32\InvalidateRect","Ptr",state.sampleSlider,"Ptr",0,"Int",0)
}

LLARS_ReviewDraw(dc,state,test,sample,index,color,reference,grid,arrows)
{
    w := state.w
    h := state.h
    g := state.project
    pts := g.points
    n := pts.Length()
    brush := DllCall("gdi32\CreateSolidBrush","UInt",0x311D10,"Ptr")
    VarSetCapacity(rect,16,0)
    NumPut(w,rect,8,"Int")
    NumPut(h,rect,12,"Int")
    DllCall("FillRect","Ptr",dc,"Ptr",&rect,"Ptr",brush)
    DllCall("gdi32\DeleteObject","Ptr",brush)
    font := DllCall("gdi32\CreateFontW","Int",-14,"Int",0,"Int",0,"Int",0,"Int",400
        ,"UInt",0,"UInt",0,"UInt",0,"UInt",1,"UInt",0,"UInt",0,"UInt",5,"UInt",0,"WStr","Segoe UI","Ptr")
    oldFont := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr")
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",1)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xF1DECC)
    saved := DllCall("gdi32\SaveDC","Ptr",dc,"Int")
    if (saved)
        DllCall("gdi32\IntersectClipRect","Ptr",dc,"Int",0,"Int",0,"Int",w,"Int",g.plotH)
    if (grid)
    {
        pen := LLARS_LabPen(dc,0x503424,1)
        step := g.grid*g.scale
        x := g.ox+Ceil(-g.ox/step)*step
        y := g.oy+Ceil(-g.oy/step)*step
        Loop, % Max(0,Ceil((w-x)/step))
        {
            px := Round(x+(A_Index-1)*step)
            LLARS_LabLine(dc,px,0,px,g.plotH)
        }
        Loop, % Max(0,Ceil((g.plotH-y)/step))
        {
            py := Round(y+(A_Index-1)*step)
            LLARS_LabLine(dc,0,py,w,py)
        }
        LLARS_LabOff(dc,pen)
    }
    if (reference)
    {
        refPen := DllCall("gdi32\CreatePen","Int",2,"Int",1,"UInt",0xC6AB96,"Ptr")
        old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",refPen,"Ptr")
        LLARS_LabLine(dc,pts[1].x,pts[1].y,pts[n].x,pts[n].y)
        DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        DllCall("gdi32\DeleteObject","Ptr",refPen)
    }
    palette := color=2 ? [0xFCB36A,0xF7D343,0x72ED95,0x4DE8FF,0x548CFF] : color=3 ? [0xFFAA6F,0xBAADA2,0x6BCBFF] : [test.color]
    pens := []
    for _,rgb in palette
        pens.Push(DllCall("gdi32\CreatePen","Int",0,"Int",3,"UInt",rgb,"Ptr"))
    old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",pens[1],"Ptr")
    last := 1
    Loop, % n-1
    {
        i := A_Index+1
        bucket := 1
        if (color=2)
            bucket := Min(5,Max(1,1+Floor(5*sample.v[i]/Max(1,sample.maxV))))
        else if (color=3)
            bucket := sample.a[i] < -0.08*sample.maxA ? 1 : sample.a[i] > 0.08*sample.maxA ? 3 : 2
        if (bucket!=last)
            DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",pens[bucket],"Ptr")
        LLARS_LabLine(dc,pts[i-1].x,pts[i-1].y,pts[i].x,pts[i].y)
        last := bucket
    }
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
    for _,pen in pens
        DllCall("gdi32\DeleteObject","Ptr",pen)
    if (arrows)
    {
        pen := LLARS_LabPen(dc,0xF0E8DB,2)
        for _,fraction in [0.25,0.5,0.75]
        {
            i := 1+Round((n-1)*fraction)
            a := pts[Max(1,i-4)]
            b := pts[Min(n,i+4)]
            dx := b.x-a.x
            dy := b.y-a.y
            len := Sqrt(dx*dx+dy*dy)
            if (len<6)
                continue
            ux := dx/len
            uy := dy/len
            x := pts[i].x
            y := pts[i].y
            LLARS_LabLine(dc,x,y,Round(x-9*ux+5*uy),Round(y-9*uy-5*ux))
            LLARS_LabLine(dc,x,y,Round(x-9*ux-5*uy),Round(y-9*uy+5*ux))
        }
        LLARS_LabOff(dc,pen)
    }
    LLARS_StudioPoint(dc,pts[1].x,pts[1].y,6,false)
    LLARS_StudioPoint(dc,pts[n].x,pts[n].y,6,true)
    if (sample.apex)
        LLARS_StudioReturnMarker(dc,pts[sample.apex].x,pts[sample.apex].y)
    pt := pts[index]
    marker := LLARS_LabPen(dc,0xFFFFFF,2)
    LLARS_LabLine(dc,pt.x-8,pt.y,pt.x+8,pt.y)
    LLARS_LabLine(dc,pt.x,pt.y-8,pt.x,pt.y+8)
    LLARS_LabOff(dc,marker)
    if (saved)
        DllCall("gdi32\RestoreDC","Ptr",dc,"Int",saved)
    footer := LLARS_LabPen(dc,0x503424,1)
    LLARS_LabLine(dc,0,g.plotH,w,g.plotH)
    LLARS_LabOff(dc,footer)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xF1DECC)
    scaleText := Format("{:.2f}",g.scale) . " screen px / path px"
    if (grid)
    {
        ruler := LLARS_LabPen(dc,0xC6AB96,2)
        size := Round(g.grid*g.scale)
        if (size<=150)
        {
            LLARS_LabLine(dc,10,g.plotH+12,10+size,g.plotH+12)
            LLARS_LabLine(dc,10,g.plotH+8,10,g.plotH+16)
            LLARS_LabLine(dc,10+size,g.plotH+8,10+size,g.plotH+16)
        }
        LLARS_LabOff(dc,ruler)
        LLARS_LabText(dc,size<=150 ? 18+size : 10,g.plotH+5,(size<=150 ? "" : "Grid: ") . g.grid . " px")
    }
    LLARS_LabText(dc,230,g.plotH+5,scaleText)
    if (color=2)
    {
        ; The readout and selected-path legend provide the numeric endpoints.
        LLARS_LabText(dc,417,g.plotH+5,"0")
        for i,rgb in palette
        {
            swatch := LLARS_LabPen(dc,rgb,5)
            LLARS_LabLine(dc,430+(i-1)*16,g.plotH+12,445+(i-1)*16,g.plotH+12)
            LLARS_LabOff(dc,swatch)
        }
        LLARS_LabText(dc,514,g.plotH+5,Round(sample.maxV) . " px/s")
    }
    else if (color=3)
    {
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",palette[1])
        LLARS_LabText(dc,430,g.plotH+5,"Decel.")
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",palette[3])
        LLARS_LabText(dc,495,g.plotH+5,"Accel.")
    }
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldFont)
    DllCall("gdi32\DeleteObject","Ptr",font)
}

LLARS_ReviewAttachPointer(hwnd)
{
    static callback := 0
    if (!callback)
        callback := RegisterCallback("LLARS_ReviewPointerProc","Fast",6)
    return callback && LLARS_VisualInstallSubclass(hwnd,callback,2)
}

LLARS_ReviewPointerProc(hwnd,msg,wParam,lParam,subclassId,callback)
{
    global LLARS_Lab
    savedError := ErrorLevel
    state := LLARS_Lab.review
    handled := false
    if (msg=0x82)
        LLARS_VisualRemoveSubclass(hwnd,callback,subclassId)
    else if (IsObject(state) && state.canvas=hwnd && state.ready && IsObject(state.project))
    {
        ; GET_X/Y_LPARAM: signed client coordinates, including captured moves outside the window.
        x := (lParam&0xFFFF), y := (lParam>>16)&0xFFFF
        x := x>=32768 ? x-65536 : x
        y := y>=32768 ? y-65536 : y
        if (msg=0x201 && y>=0 && y<state.project.plotH)
        {
            state.drag := {x:x,y:y,px:state.panX,py:state.panY,rx:state.project.rangeX,ry:state.project.rangeY,moved:false}
            DllCall("user32\SetCapture","Ptr",hwnd)
            handled := true
        }
        else if ((msg=0x200 || msg=0x202) && IsObject(state.drag))
        {
            d := state.drag
            dx := x-d.x, dy := y-d.y
            if (d.moved || dx*dx+dy*dy>=16)
            {
                d.moved := true
                state.panPending := {x:Max(0,Min(2000,Round(d.px-dx*1000/d.rx))),y:Max(0,Min(2000,Round(d.py-dy*1000/d.ry)))}
            }
            if (msg=0x202)
            {
                if (!d.moved)
                    state.pickPending := {x:x,y:y}
                state.drag := ""
                if (DllCall("user32\GetCapture","Ptr")=hwnd)
                    DllCall("user32\ReleaseCapture")
            }
            handled := true
        }
        else if (msg=0x20A)
        {
            wheel := LLARS_ReviewWheel(wParam,lParam,msg,hwnd)
            handled := wheel!=""
        }
        else if (msg=0x215)
            state.drag := ""
    }
    result := handled ? 0 : DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
    ErrorLevel := savedError
    return result
}

LLARS_ReviewWheel(wParam,lParam,msg,hwnd)
{
    global LLARS_Lab
    state := LLARS_Lab.review
    if (!IsObject(state) || !state.ready || !IsObject(state.project) || IsObject(state.drag))
        return
    if (DllCall("user32\GetForegroundWindow","Ptr")!=state.hwnd)
        return
    for _,combo in state.combos
        if DllCall("user32\SendMessageW","Ptr",combo,"UInt",0x157,"Ptr",0,"Ptr",0,"Ptr")
            return
    VarSetCapacity(pt,8,0)
    if (!DllCall("user32\GetCursorPos","Ptr",&pt) || !DllCall("user32\ScreenToClient","Ptr",state.canvas,"Ptr",&pt))
        return
    x := NumGet(pt,0,"Int"), y := NumGet(pt,4,"Int")
    if (x<0 || x>=state.w || y<0 || y>=state.project.plotH)
        return
    delta := (wParam>>16)&0xFFFF
    delta := delta>=32768 ? delta-65536 : delta
    if (delta)
    {
        if IsObject(state.wheelPending)
            delta += state.wheelPending.delta
        state.wheelPending := {x:x,y:y,delta:delta}
    }
    return 0
}

LLARS_ReviewTick()
{
    global LLARS_Lab
    Critical
    state := LLARS_Lab.review
    if (!IsObject(state) || !state.ready)
        return
    if IsObject(state.panPending)
    {
        p := state.panPending
        state.panPending := ""
        GuiControl, StudioReview:, ReviewPanX, % p.x
        GuiControl, StudioReview:, ReviewPanY, % p.y
        state.pending := true
    }
    ; Coalesce scroll notifications and also reconcile a position changed while
    ; a critical preview thread was busy. No extra timer is needed.
    if (state.sampleCount && state.paintedSample!=DllCall("user32\SendMessageW","Ptr",state.sampleSlider,"UInt",0x400,"Ptr",0,"Ptr",0,"Ptr"))
        state.pending := true
    if (state.pending)
        LLARS_ReviewPaint()
    if IsObject(state.wheelPending)
    {
        w := state.wheelPending
        state.wheelPending := ""
        old := state.project
        if (IsObject(old) && IsObject(state.sample))
        {
            center := LLARS_ReviewTransform(state.sample,state.w,state.h,false,100,1000,1000,state.targetDetail)
            initial := state.actual ? old.scale/center.scale*100 : state.zoom
            zoom := Max(5,Min(1600,Round(initial*1.18**(w.delta/120.0))))
            next := LLARS_ReviewTransform(state.sample,state.w,state.h,false,zoom,1000,1000,state.targetDetail)
            targetX := w.x-(w.x-old.ox)/old.scale*next.scale
            targetY := w.y-(w.y-old.oy)/old.scale*next.scale
            panX := Max(0,Min(2000,Round(1000+1000*(next.ox-targetX)/next.rangeX)))
            panY := Max(0,Min(2000,Round(1000+1000*(next.oy-targetY)/next.rangeY)))
            GuiControl, StudioReview:Choose, ReviewScale, % state.targetDetail ? 3 : 1
            GuiControl, StudioReview:, ReviewZoom, %zoom%
            GuiControl, StudioReview:, ReviewPanX, %panX%
            GuiControl, StudioReview:, ReviewPanY, %panY%
            LLARS_ReviewPaint()
        }
    }
    if IsObject(state.pickPending)
    {
        p := state.pickPending
        state.pickPending := ""
        LLARS_ReviewPick(p.x,p.y)
    }
}

LLARS_ReviewPick(x := "",y := "")
{
    global LLARS_Lab
    state := LLARS_Lab.review
    if (!IsObject(state) || !IsObject(state.project))
        return
    if (x="" || y="")
    {
        VarSetCapacity(pt,8,0)
        if (!DllCall("GetCursorPos","Ptr",&pt) || !DllCall("ScreenToClient","Ptr",state.canvas,"Ptr",&pt))
            return
        x := NumGet(pt,0,"Int")
        y := NumGet(pt,4,"Int")
    }
    if (x<0 || x>=state.w || y<0 || y>=state.project.plotH)
        return
    best := 24**2
    selected := 0
    for i,p in state.project.points
    {
        score := (p.x-x)**2+(p.y-y)**2
        if (score<best)
        {
            best := score
            selected := i
        }
    }
    if (selected)
    {
        LLARS_ReviewSetSample(state,selected)
        LLARS_ReviewPaint()
    }
}

LLARS_ReviewClose()
{
    global LLARS_Lab
    state := LLARS_Lab.review
    if !IsObject(state)
        return
    SetTimer, StudioReviewTick, Off
    OnMessage(0x20A,"LLARS_ReviewWheel",0)
    captured := DllCall("user32\GetCapture","Ptr")
    if (captured=state.canvas || captured=state.sampleSlider)
        DllCall("user32\ReleaseCapture")
    LLARS_Lab.review := ""
    Gui, StudioReview:Destroy
    LLARS_VisualPruneButtonRegistry()
    if DllCall("user32\IsWindow","Ptr",state.owner)
    {
        ownerGui := state.ownerGui
        Gui, %ownerGui%:-Disabled
        WinActivate, % "ahk_id " . state.owner
    }
}

LLARS_ReviewNumber(value)
{
    return RegExMatch(value,"^-?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?$")
}

LLARS_ReviewJoin(items,separator := "; ")
{
    text := ""
    for i,item in items
        text .= (i=1 ? "" : separator) . item
    return text
}

; Check the actual preview plan against the limits used by the existing planner.
; Sharp turns are observations, never a reason to alter movement automatically.
LLARS_ValidationInspect(sample,test)
{
    result := {errors:[],warnings:[],step:0,limit:0,turns:0,interval:0}
    e := result.errors
    w := result.warnings
    if (!IsObject(sample) || !IsObject(sample.pts) || sample.pts.Length()<2 || !IsObject(sample.coords) || sample.coords.Length()!=4)
    {
        e.Push("Missing path or endpoints")
        return result
    }
    pts := sample.pts
    n := pts.Length()
    c := sample.coords
    for _,value in c
    {
        if (!LLARS_ReviewNumber(value) || value!=Round(value))
        {
            e.Push("Invalid endpoint coordinates")
            return result
        }
    }
    distance := Sqrt((c[3]-c[1])**2+(c[4]-c[2])**2)
    ; Diagonal endpoints round each component to the nearest pixel.
    maxDistance := test.mode="Diagonal" ? 2400+Sqrt(0.5) : 2400
    if (distance<3 || distance>maxDistance)
        e.Push("Endpoint distance outside configured reach")
    result.limit := Min(28.0,12.0+distance/180.0)
    if (!LLARS_ReviewNumber(sample.ms) || sample.ms<55 || sample.ms>2700)
        e.Push("Duration outside 55–2700 ms")
    if (LLARS_ReviewNumber(sample.ms) && sample.ms>0)
    {
        result.interval := sample.ms/(n-1)
        slots := Min(340,Max(6,Floor(sample.ms/6.0)))
        if (n-1>slots || result.interval<5.999)
            e.Push("Playback interval or point budget exceeded")
    }
    if (!IsObject(sample.v) || !IsObject(sample.a) || sample.v.Length()!=n || sample.a.Length()!=n)
        e.Push("Speed or acceleration series length mismatch")
    else
    {
        Loop, %n%
        {
            if (!LLARS_ReviewNumber(sample.v[A_Index]) || sample.v[A_Index]<0 || !LLARS_ReviewNumber(sample.a[A_Index]))
            {
                e.Push("Invalid graph sample")
                break
            }
        }
    }
    if (!LLARS_ReviewNumber(sample.boundX) || !LLARS_ReviewNumber(sample.boundY))
    {
        e.Push("Missing planner bounds")
        return result
    }
    boundX := test.simW ? test.simW-1 : sample.boundX
    boundY := test.simH ? test.simH-1 : sample.boundY
    bad := 0
    outside := 0
    length := 0
    prev := ""
    lastLength := 0
    lastX := 0
    lastY := 0
    for index,pt in pts
    {
        if (!IsObject(pt) || !LLARS_ReviewNumber(pt.x) || !LLARS_ReviewNumber(pt.y) || pt.x!=Round(pt.x) || pt.y!=Round(pt.y))
        {
            bad++
            prev := ""
            lastLength := 0
            continue
        }
        if (pt.x<0 || pt.y<0 || pt.x>boundX || pt.y>boundY)
            outside++
        if IsObject(prev)
        {
            dx := pt.x-prev.x
            dy := pt.y-prev.y
            len := Sqrt(dx*dx+dy*dy)
            length += len
            result.step := Max(result.step,len)
            if (len>=2)
            {
                if (lastLength>=2 && lastX*dx+lastY*dy<=0)
                    result.turns++
                lastX := dx
                lastY := dy
                lastLength := len
            }
            else if (len>0)
                lastLength := 0
        }
        prev := pt
    }
    if (bad)
        e.Push(bad . " invalid coordinate samples")
    else
    {
        if (pts[1].x!=c[1] || pts[1].y!=c[2] || pts[n].x!=c[3] || pts[n].y!=c[4])
            e.Push("First or last point does not match its endpoint")
        if (!LLARS_ReviewNumber(sample.length) || Abs(length-sample.length)>0.01 || length+0.01<distance)
            e.Push("Inconsistent path length")
    }
    if (outside)
        e.Push(outside . " samples outside " . (test.simW ? "simulated viewport" : "preview bounds"))
    if (result.step>result.limit+0.000001)
        e.Push("Maximum cursor step exceeds planner limit")
    if (sample.overshoot && !bad && distance>=3)
    {
        if (!sample.eligible || !sample.selected || sample.correctionStart<2 || sample.apex<=sample.correctionStart || sample.apex>=n)
            e.Push("Invalid overshoot return metadata")
        else
        {
            peakPoint := pts[sample.apex]
            forward := ((peakPoint.x-c[3])*(c[3]-c[1])+(peakPoint.y-c[4])*(c[4]-c[2]))/distance
            farthest := forward
            for _,point in pts
                farthest := Max(farthest,((point.x-c[3])*(c[3]-c[1])+(point.y-c[4])*(c[4]-c[2]))/distance)
            if (forward<2 || Abs(farthest-sample.extent)>0.00001 || Abs(forward-farthest)>0.00001)
                e.Push("Overshoot extent does not match its samples")
            Loop, % n-sample.correctionStart+1
            {
                i := sample.correctionStart+A_Index-1
                if (Sqrt((pts[i].x-pts[i-1].x)**2+(pts[i].y-pts[i-1].y)**2)>4.5)
                {
                    e.Push("Overshoot return exceeds final step limit")
                    break
                }
            }
        }
    }
    if (result.turns)
        w.Push(result.turns . " abrupt turn(s) of 90 degrees or more")
    return result
}

LLARS_ValidationOpen()
{
    global LLARS_Lab, StudioValidationList, StudioValidationDetail
    Critical
    if !LLARS_ReviewReady()
        return
    lab := LLARS_Lab
    LLARS_LabTransport("pause")
    owner := lab.wide ? lab.wideHwnd : lab.hwnd
    ownerGui := lab.wide ? "LabWide" : "Motion"
    state := {owner:owner,ownerGui:ownerGui,details:[]}
    height := Min(616,Max(500,lab.area.h-64))
    lab.validation := state
    Gui, StudioValidation:New, % "+Owner" . owner . " +OwnDialogs +AlwaysOnTop -DPIScale +HwndvalidationHwnd", Movement Studio - Validation
    state.hwnd := validationHwnd
    LLARS_VisualPrepare("StudioValidation")
    LLARS_VisualBanner("StudioValidation",900,73)
    Gui, StudioValidation:Font, % LLARS_ThemeFont("s" . Max(8,Round(1440/A_ScreenDPI)) . " Bold cFFFFFF"), Segoe UI
    Gui, StudioValidation:Add, Text, x12 y8 w876 h28 Center BackgroundTrans, LLARS
    Gui, StudioValidation:Font, % LLARS_ThemeFont("s" . Max(7,Round(1056/A_ScreenDPI)) . " Bold cDCE7F4"), Segoe UI
    Gui, StudioValidation:Add, Text, x12 y39 w876 h25 Center BackgroundTrans, Movement validation
    body := Max(6,Round(1152/A_ScreenDPI))
    Gui, StudioValidation:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
    Gui, StudioValidation:Add, Text, x20 y85 w860 h30 hwndsummaryHwnd,
    Gui, StudioValidation:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
    Gui, StudioValidation:Add, Text, x20 y121 w860 h42 +Wrap, Checks simulated coordinates and planner limits. Abrupt turns are advisory observations rather than failures. No real cursor movement is performed.
    Gui, StudioValidation:Add, ListView, % "x20 y170 w860 h" . (height-358) . " Grid -Multi NoSortHdr AltSubmit vStudioValidationList gStudioValidationSelect", Test / path|Result|Max step (px)|Limit (px)|Interval (ms)
    Gui, StudioValidation:Default
    checked := 0
    issues := 0
    advisory := 0
    for _,test in lab.run.layers
    {
        for i,sample in test.paths
        {
            checked++
            result := LLARS_ValidationInspect(sample,test)
            status := result.errors.Length() ? "Error" : result.warnings.Length() ? "Advisory" : "Pass"
            issues += result.errors.Length() ? 1 : 0
            advisory += !result.errors.Length() && result.warnings.Length() ? 1 : 0
            detail := LLARS_ReviewJoin(result.errors)
            warnings := LLARS_ReviewJoin(result.warnings)
            if (warnings!="")
                detail .= (detail="" ? "" : "; ") . warnings
            if (detail="")
                detail := "Coordinates, endpoints, timing and step limits passed."
            state.details.Push(test.name . " / " . i . " — " . status . "`r`n" . detail)
            LV_Add("",test.name . " / " . i,status,Round(result.step,2),Round(result.limit,2),Round(result.interval,2))
        }
    }
    for i,w in [268,125,136,136,159]
        LV_ModifyCol(i,w)
    GuiControl, StudioValidation:, %summaryHwnd%, % checked . " paths checked   |   " . issues . " error paths   |   " . advisory . " advisory paths   |   " . (checked-issues-advisory) . " passed"
    Gui, StudioValidation:Font, % LLARS_ThemeFont("s" . body . " Bold c173A61"), Segoe UI
    Gui, StudioValidation:Add, Text, % "x20 y" . (height-177) . " w860 h25", Selected path details
    Gui, StudioValidation:Font, % LLARS_ThemeFont("s" . body . " Norm c24324A"), Segoe UI
    Gui, StudioValidation:Add, Edit, % "x20 y" . (height-148) . " w860 h83 Multi +Wrap ReadOnly +VScroll vStudioValidationDetail", Select a path to read its findings.
    Gui, StudioValidation:Font, % LLARS_ThemeFont("s" . body . " Bold c24324A"), Segoe UI
    Gui, StudioValidation:Add, Button, % "x756 y" . (height-50) . " w124 h36 gStudioValidationClose", Close
    Gui, %ownerGui%:+Disabled
    LLARS_VisualAttachStudioPaint(validationHwnd)
    LLARS_VisualStyleControls(validationHwnd)
    Gui, StudioValidation:Show, % "w900 h" . height . " Center"
    LLARS_VisualFinish("StudioValidation")
    Gui, StudioValidation:Default
    if (state.details.Length())
    {
        LV_Modify(1,"Select Focus Vis")
        LLARS_ValidationSelect()
    }
    WinActivate, % "ahk_id " . validationHwnd
}

LLARS_ValidationSelect()
{
    global LLARS_Lab
    state := LLARS_Lab.validation
    if !IsObject(state)
        return
    Gui, StudioValidation:Default
    row := LV_GetNext()
    GuiControl, StudioValidation:, StudioValidationDetail, % row ? state.details[row] : "Select a path to read its findings."
}

LLARS_ValidationClose()
{
    global LLARS_Lab
    state := LLARS_Lab.validation
    if !IsObject(state)
        return
    LLARS_Lab.validation := ""
    Gui, StudioValidation:Destroy
    LLARS_VisualPruneButtonRegistry()
    if DllCall("user32\IsWindow","Ptr",state.owner)
    {
        ownerGui := state.ownerGui
        Gui, %ownerGui%:-Disabled
        WinActivate, % "ahk_id " . state.owner
    }
}

LLARS_StudioExport(item)
{
    global LLARS_Lab
    if !LLARS_ReviewReady()
        return
    lab := LLARS_Lab
    LLARS_LabTransport("pause")
    ownerGui := lab.wide ? "LabWide" : "Motion"
    Gui, %ownerGui%:Default
    Gui, %ownerGui%:+OwnDialogs
    if (item="Preview image (PNG)...")
    {
        extension := "png"
        filter := "PNG image (*.png)"
    }
    else if (item="Measurements (CSV)...")
    {
        extension := "csv"
        filter := "CSV measurements (*.csv)"
    }
    else if (item="Test data (JSON)...")
    {
        extension := "json"
        filter := "JSON test data (*.json)"
    }
    else if (item="Comparison report (Markdown)...")
    {
        extension := "md"
        filter := "Markdown report (*.md)"
    }
    else
        return
    FileSelectFile, dest, S,, Export Movement Studio results, %filter%
    if (ErrorLevel || dest="")
        return
    if !RegExMatch(dest,"i)\." . extension . "$")
        dest .= "." . extension
    if FileExist(dest)
        return LLARS_LabNote("Export not written. Choose a new filename; existing files are preserved.")
    if (extension="png")
        ok := LLARS_ExportPreviewPNG(lab,dest)
    else
    {
        data := extension="csv" ? LLARS_ExportCSV(lab.run.layers) : extension="json" ? LLARS_ExportJSON(lab.run.layers) : LLARS_ExportMarkdown(lab.run.layers)
        ok := data!="" && LLARS_ExportNewText(dest,data)
    }
    SplitPath, dest, filename
    LLARS_LabNote(ok ? "Exported " . filename . " to your selected folder." : "Export failed. No existing file was overwritten. Check the destination and write access.")
}

; CREATE_NEW refuses an existing path even if it appeared after the file picker.
LLARS_ExportNewText(dest,data)
{
    handle := DllCall("CreateFileW","WStr",dest,"UInt",0x40000000,"UInt",0,"Ptr",0,"UInt",1,"UInt",0x80,"Ptr",0,"Ptr")
    if (handle=-1 || !handle)
        return false
    size := StrPut(data,"UTF-8")
    VarSetCapacity(buf,size,0)
    StrPut(data,&buf,size,"UTF-8")
    written := 0
    ok := DllCall("WriteFile","Ptr",handle,"Ptr",&buf,"UInt",size-1,"UIntP",written,"Ptr",0) && written=size-1
    DllCall("CloseHandle","Ptr",handle)
    if (!ok)
        FileDelete, %dest%
    return ok
}

LLARS_ExportCSVField(value)
{
    quote := Chr(34)
    return quote . StrReplace(value,quote,quote . quote) . quote
}

LLARS_ExportCSVRow(fields)
{
    line := ""
    for i,value in fields
        line .= (i=1 ? "" : ",") . LLARS_ExportCSVField(value)
    return line . "`r`n"
}

LLARS_ExportCSV(layers)
{
    out := LLARS_ExportCSVRow(["test","direction","seed","viewport_width_px","viewport_height_px","path","start_x_px","start_y_px","end_x_px","end_y_px","duration_ms","direct_distance_px","travel_distance_px","efficiency_percent","average_speed_px_s","peak_speed_px_s","maximum_deviation_px","peak_acceleration_px_s2","turns_30deg","max_step_px","step_limit_px","validation","overshoot_eligible","overshoot_selected","overshoot_completed","overshoot_forward_px"])
    for _,test in layers
    {
        for i,sample in test.paths
        {
            c := sample.coords
            check := LLARS_ValidationInspect(sample,test)
            out .= LLARS_ExportCSVRow([test.name,test.mode,test.seed,test.simW,test.simH,i,c[1],c[2],c[3],c[4],sample.ms
                ,Round(sample.distance,4),Round(sample.length,4),Round(Min(100,100*sample.distance/Max(0.00001,sample.length)),4)
                ,sample.ms>0 ? Round(1000*sample.length/sample.ms,4) : "N/A",Round(sample.maxV,4),Round(sample.peak,4),Round(sample.maxA,4)
                ,LLARS_AnalysisTurns(sample.pts),Round(check.step,4),Round(check.limit,4),check.errors.Length() ? "Error" : check.warnings.Length() ? "Advisory" : "Pass",sample.eligible+0,sample.selected+0,sample.overshoot+0,Round(sample.extent,4)])
        }
    }
    return out
}

LLARS_ExportJsonString(value)
{
    quote := Chr(34)
    value := StrReplace(value,"\","\\")
    value := StrReplace(value,quote,"\" . quote)
    value := StrReplace(value,"`r","\r")
    value := StrReplace(value,"`n","\n")
    value := StrReplace(value,"`t","\t")
    return quote . value . quote
}

LLARS_ExportJsonNumber(value)
{
    if !LLARS_ReviewNumber(value)
        return "null"
    return Format("{:.6f}",value+0)
}

LLARS_ExportJsonArray(values)
{
    out := "["
    for i,value in values
        out .= (i=1 ? "" : ",") . LLARS_ExportJsonNumber(value)
    return out . "]"
}

LLARS_ExportJSON(layers)
{
    q := Chr(34)
    out := "{" . q . "schema" . q . ":2," . q . "application" . q . ":" . LLARS_ExportJsonString("LLARS Movement Studio " . LLARS_GetVersion())
    out .= "," . q . "sample_columns" . q . ":[" . LLARS_ExportJsonString("time_ms") . "," . LLARS_ExportJsonString("x_px") . "," . LLARS_ExportJsonString("y_px") . "," . LLARS_ExportJsonString("speed_px_s") . "," . LLARS_ExportJsonString("acceleration_px_s2") . "]," . q . "tests" . q . ":["
    for k,test in layers
    {
        out .= (k=1 ? "" : ",") . "{" . q . "name" . q . ":" . LLARS_ExportJsonString(test.name)
        out .= "," . q . "direction" . q . ":" . LLARS_ExportJsonString(test.mode) . "," . q . "seed" . q . ":" . test.seed
        out .= "," . q . "count" . q . ":" . test.count . "," . q . "reach" . q . ":" . LLARS_ExportJsonString(test.reach)
        out .= "," . q . "requested_pixels" . q . ":" . test.pixels . "," . q . "setup_coordinates_px" . q . ":" . LLARS_ExportJsonArray(test.setupCoords)
        out .= "," . q . "simulated_viewport_px" . q . ":" . (test.simW ? LLARS_ExportJsonArray([test.simW,test.simH]) : "null")
        out .= "," . q . "settings_percent" . q . ":{"
        for j,field in LLARS_MotionFields()
            if (j<=11)
                out .= (j=1 ? "" : ",") . q . field.key . q . ":" . test.settings[field.key]
        out .= "}," . q . "overshoot_settings" . q . ":{" . q . "chance_percent" . q . ":" . test.settings.overshootChance
            . "," . q . "reach_px" . q . ":" . test.settings.overshootReach . "," . q . "turn_width_px" . q . ":" . test.settings.overshootWidth
            . "," . q . "extra_time_ms" . q . ":" . test.settings.overshootTime
        out .= "}," . q . "paths" . q . ":["
        for i,sample in test.paths
        {
            out .= (i=1 ? "" : ",") . "{" . q . "index" . q . ":" . i . "," . q . "endpoints_px" . q . ":" . LLARS_ExportJsonArray(sample.coords)
            out .= "," . q . "duration_ms" . q . ":" . LLARS_ExportJsonNumber(sample.ms)
            out .= "," . q . "direct_distance_px" . q . ":" . LLARS_ExportJsonNumber(sample.distance)
            out .= "," . q . "travel_distance_px" . q . ":" . LLARS_ExportJsonNumber(sample.length)
            out .= "," . q . "maximum_deviation_px" . q . ":" . LLARS_ExportJsonNumber(sample.peak)
            out .= "," . q . "step_limit_px" . q . ":" . LLARS_ExportJsonNumber(sample.maxJump)
            out .= "," . q . "overshoot_eligible" . q . ":" . (sample.eligible ? "true" : "false")
            . "," . q . "overshoot_selected" . q . ":" . (sample.selected ? "true" : "false")
            . "," . q . "overshoot_completed" . q . ":" . (sample.overshoot ? "true" : "false")
            . "," . q . "overshoot_forward_px" . q . ":" . LLARS_ExportJsonNumber(sample.extent)
            out .= "," . q . "samples" . q . ":["
            len := sample.pts.Length()
            series := ""
            for j,point in sample.pts
                series .= (j=1 ? "" : ",") . LLARS_ExportJsonArray([sample.ms*(j-1)/(len-1),point.x,point.y,sample.v[j],sample.a[j]])
            out .= series . "]}"
        }
        out .= "]}"
    }
    return out . "]}`n"
}

LLARS_ExportMarkdown(layers)
{
    out := "# LLARS Movement Studio comparison`n`nSimulated movement samples. Speed and acceleration are preview estimates, not physical measurements.`n`n"
    reference := ""
    for _,test in layers
        if (test.name="LLARS Original")
            reference := test
    for _,test in layers
    {
        m := LLARS_AnalysisMeasure(test)
        matched := IsObject(reference) && LLARS_AnalysisMatched(test,reference)
        rm := IsObject(reference) ? LLARS_AnalysisMeasure(reference) : ""
        out .= "## " . test.name . "`n`n"
        out .= "- Direction: " . test.mode . "`n- Seed: " . test.seed . "`n- Paths: " . test.count . "`n- Distance: " . test.reach . "`n"
        out .= "- Viewport: " . (test.simW ? test.simW . " × " . test.simH . " px" : "Standard preview bounds") . "`n"
        out .= "- Comparison: " . (matched ? "Matched LLARS Original conditions" : "No matched Original reference") . "`n`n"
        out .= "| Measurement | Value | Difference from Original |`n|---|---:|---:|`n"
        for _,field in LLARS_AnalysisFields()
        {
            value := field.key
            out .= "| " . field.name . " | " . LLARS_AnalysisValue(m[value],field) . " | " . (matched ? LLARS_AnalysisDelta(m[value],rm[value],true) : "N/A") . " |`n"
        }
        out .= "`n| Setting | Value |`n|---|---:|`n"
        for _,field in LLARS_MotionFields()
            out .= "| " . field.title . " | " . test.settings[field.key] . " " . LLARS_MotionUnit(field) . " |`n"
        out .= "`n"
    }
    return out
}

; Render the current preview to an off-screen bitmap. Use the Windows PNG
; encoder via GDI+ and move a staged file only if the destination is new.
LLARS_ExportPreviewPNG(lab,dest)
{
    w := lab.wide ? lab.w : lab.plotW
    h := lab.wide ? lab.h : lab.canvasH
    screen := DllCall("GetDC","Ptr",0,"Ptr")
    dc := DllCall("gdi32\CreateCompatibleDC","Ptr",screen,"Ptr")
    bmp := DllCall("gdi32\CreateCompatibleBitmap","Ptr",screen,"Int",w,"Int",h,"Ptr")
    DllCall("ReleaseDC","Ptr",0,"Ptr",screen)
    ok := false
    if (dc && bmp)
    {
        old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
        LLARS_LabDraw(dc,lab,w,h)
        DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        ok := LLARS_ExportBitmapPNG(bmp,dest)
    }
    if (bmp)
        DllCall("gdi32\DeleteObject","Ptr",bmp)
    if (dc)
        DllCall("gdi32\DeleteDC","Ptr",dc)
    return ok
}

LLARS_ExportBitmapPNG(bmp,dest)
{
    SplitPath, dest,, folder
    VarSetCapacity(tmp,520,0)
    if !DllCall("GetTempFileNameW","WStr",folder,"WStr","LLR","UInt",0,"Ptr",&tmp)
        return false
    staged := StrGet(&tmp,"UTF-16")
    module := DllCall("LoadLibraryW","WStr","gdiplus.dll","Ptr")
    token := 0
    bitmap := 0
    ok := false
    if (module)
    {
        VarSetCapacity(startup,A_PtrSize=8 ? 24 : 16,0)
        NumPut(1,startup,0,"UInt")
        status := DllCall("gdiplus\GdiplusStartup","PtrP",token,"Ptr",&startup,"Ptr",0,"UInt")
        if (status=0)
        {
            status := DllCall("gdiplus\GdipCreateBitmapFromHBITMAP","Ptr",bmp,"Ptr",0,"PtrP",bitmap,"UInt")
            if (status=0 && bitmap)
            {
                VarSetCapacity(encoder,16,0)
                status := DllCall("ole32\CLSIDFromString","WStr","{557CF406-1A04-11D3-9A73-0000F81EF32E}","Ptr",&encoder,"Int")
                if (status=0)
                    ok := DllCall("gdiplus\GdipSaveImageToFile","Ptr",bitmap,"WStr",staged,"Ptr",&encoder,"Ptr",0,"UInt")=0
                DllCall("gdiplus\GdipDisposeImage","Ptr",bitmap)
            }
            DllCall("gdiplus\GdiplusShutdown","Ptr",token)
        }
        DllCall("FreeLibrary","Ptr",module)
    }
    if (ok)
    {
        FileMove, %staged%, %dest%, 0
        ok := !ErrorLevel && FileExist(dest)
    }
    if FileExist(staged)
        FileDelete, %staged%
    return ok
}
