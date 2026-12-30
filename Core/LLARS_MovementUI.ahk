; Native Launcher Movement Studio. The preview only creates in-memory samples.
HubMotion:
LLARS_LabOpen()
return

LabClose:
MotionGuiClose:
MotionGuiEscape:
Critical
if !LLARS_StudioCanClose()
    return
LLARS_LabStopWork()
Gui, 1:-Disabled
LLARS_StudioClearTabState()
Gui, Motion:Destroy
LLARS_VisualPruneButtonRegistry()
LLARS_Lab := ""
return

StudioLegend:
LLARS_StudioLegendClick()
return

StudioReviewTick:
LLARS_ReviewTick()
return

StudioReviewTestChange:
LLARS_ReviewTestChange()
return

StudioReviewChange:
LLARS_ReviewQueuePaint()
return

StudioReviewReset:
LLARS_ReviewReset()
return

StudioReviewPick:
LLARS_ReviewPick()
return

StudioReviewClose:
StudioReviewGuiClose:
StudioReviewGuiEscape:
LLARS_ReviewClose()
return

StudioValidationSelect:
LLARS_ValidationSelect()
return

StudioValidationClose:
StudioValidationGuiClose:
StudioValidationGuiEscape:
LLARS_ValidationClose()
return

StudioTools:
LLARS_StudioToolsMenu()
return

StudioChooserSelect:
LLARS_StudioChooserSelect(A_GuiControl)
return

StudioChooserClose:
StudioChooserGuiClose:
StudioChooserGuiEscape:
LLARS_StudioChooserClose()
return

StudioBatchRun:
LLARS_StudioBatchRun()
return

StudioBatchTick:
LLARS_StudioBatchTick()
return

StudioToolApply:
LLARS_StudioToolApply()
return

StudioToolViewportChange:
LLARS_StudioToolViewportChange()
return

StudioToolClose:
StudioToolGuiClose:
StudioToolGuiEscape:
LLARS_StudioToolClose()
return

StudioAnalysisChange:
LLARS_StudioAnalysisRefresh()
return

StudioAnalysisClose:
StudioAnalysisGuiClose:
StudioAnalysisGuiEscape:
LLARS_StudioAnalysisClose()
return

StudioChart:
LLARS_Lab.charts := LLARS_LabGet("StudioGraphs")
if (LLARS_Lab.charts && LLARS_Lab.graphKeys[1]="off" && LLARS_Lab.graphKeys[2]="off")
    LLARS_Lab.graphKeys := ["v","a"]
LLARS_LabPaint()
return

LabGuide:
LLARS_LabTransport("pause")
Gui, Motion:Hide
if !LLARS_HelpOpen("naturalclick-studio", "Motion")
{
    Gui, Motion:+LastFound
    Gui, Motion:Show
    WinActivate
}
return

LabFresh:
LLARS_LabGenerate(true, true)
return

StudioSaveTest:
LLARS_StudioSave()
return

StudioManage:
LLARS_StudioManage()
return

StudioChoose:
LLARS_StudioChoose()
return

StudioDelete:
LLARS_StudioDelete()
return

StudioNone:
Gui, StudioTests:Default
LV_Modify(0, "-Check")
return

StudioCancel:
StudioTestsGuiClose:
StudioTestsGuiEscape:
Gui, Motion:-Disabled
Gui, StudioTests:Destroy
return

StudioDetail:
LLARS_StudioDetail()
return

WideEdit:
LLARS_StudioWideChange(A_GuiControl)
return

WideScrub:
LLARS_StudioWideSeek()
return

LabViewChange:
LLARS_StudioView()
return

LabHover:
LLARS_StudioGraphHover()
if (IsObject(LLARS_Lab) && (LLARS_Lab.wide ? LLARS_Lab.widePopupPaintPending : LLARS_Lab.mainPopupPaintPending))
{
    if !LLARS_StudioDropdownOpen(LLARS_Lab)
        LLARS_LabPaint()
}
else
    LLARS_StudioExplain()
return

LabFirstPaint:
if (IsObject(LLARS_Lab) && LLARS_Lab.hwnd && DllCall("user32\IsWindow", "Ptr", LLARS_Lab.hwnd))
{
    LLARS_VisualStyleControls(LLARS_Lab.hwnd)
    LLARS_VisualPaintReady(LLARS_Lab.hwnd)
}
return

LabWideFirstPaint:
if (IsObject(LLARS_Lab) && LLARS_Lab.wide && LLARS_Lab.wideHwnd && DllCall("user32\IsWindow","Ptr",LLARS_Lab.wideHwnd))
{
    LLARS_VisualStyleControls(LLARS_Lab.wideHwnd)
    LLARS_VisualPaintReady(LLARS_Lab.wideHwnd)
}
return

LabEdit:
LLARS_LabChange(A_GuiControl)
return

LabRefresh:
LLARS_LabGenerate()
return

LabTick:
LLARS_LabTick()
return

LabPlay:
LLARS_LabTransport("play")
return

LabPause:
LLARS_LabTransport("pause")
return

LabRestart:
if (!LLARS_Lab.valid)
    LLARS_LabGenerate(true)
else
    LLARS_LabTransport("restart")
return

LabAll:
LLARS_LabTransport("all")
return

LabScrub:
LLARS_LabTransport("seek")
return

LabExpand:
LLARS_LabExpand()
return

LabReturn:
LabWideGuiClose:
LabWideGuiEscape:
Critical
if (IsObject(LLARS_Lab.chooser) || IsObject(LLARS_Lab.tool) || IsObject(LLARS_Lab.analysis) || IsObject(LLARS_Lab.review) || IsObject(LLARS_Lab.validation))
    return
SetTimer, LabWideFirstPaint, Off
Gui, LabWide:Destroy
LLARS_VisualPruneButtonRegistry()
LLARS_Lab.wide := false
LLARS_Lab.wideHwnd := 0
LLARS_Lab.focus := 0
Gui, Motion:-Disabled +LastFound
Gui, Motion:Show
WinActivate
LLARS_LabPaint()
return

LabProfile:
LLARS_LabProfile(A_GuiControl)
return

StudioPage:
LLARS_StudioPage(A_GuiControl="StudioBeginner" ? 1 : (A_GuiControl="StudioShape" ? 2 : (A_GuiControl="StudioTiming" ? 3 : 4)))
return

StudioProfiles:
LLARS_StudioProfileMenu()
return

StudioToggle:
LLARS_StudioToggle()
return

StudioRecall:
LLARS_StudioRecallSelected()
return

StudioTestList:
if (A_GuiEvent="DoubleClick" && A_EventInfo)
    LLARS_StudioRecallSelected(A_EventInfo)
return

LLARS_LabStopWork()
{
    global LLARS_Lab
    SetTimer, LabRefresh, Off
    SetTimer, LabHover, Off
    SetTimer, LabFirstPaint, Off
    SetTimer, LabTick, Off
    SetTimer, LabWideFirstPaint, Off
    SetTimer, StudioReviewTick, Off
    SetTimer, StudioBatchTick, Off
    OnMessage(0x20A,"LLARS_ReviewWheel",0)
    ToolTip,,,, 19
    if IsObject(LLARS_Lab)
    {
        LLARS_Lab.playing := false
        if IsObject(LLARS_Lab.tool)
            LLARS_Lab.tool.running := false
        if IsObject(LLARS_Lab.review)
        {
            captured := DllCall("user32\GetCapture","Ptr")
            if (captured && (captured=LLARS_Lab.review.canvas || captured=LLARS_Lab.review.sampleSlider))
                DllCall("user32\ReleaseCapture")
            LLARS_Lab.review.drag := ""
        }
    }
}

LLARS_LabOpen()
{
    global LLARS_Lab, LabProfiles
    global StudioGraphs, StudioStart, StudioEnd, StudioRange
    global StudioState, StudioPreviewOnly, StudioPending, StudioBeginner, StudioShape, StudioTiming, StudioIntro, StudioSaved, StudioPlayback, StudioProfileButton
    global LabMode, LabCount, LabReach, LabView, LabCompare, LabTimeline, LabApply, LabOriginal
    global LabX1, LabY1, LabX2, LabY2, LabHint, LabStats, LabStatus, LabTime
    global LabS1, LabS2, LabS3, LabS4, LabS5, LabS6, LabS7, LabS8, LabS9, LabS10, LabS11, LabS12, LabS13, LabS14, LabS15
    global LabE1, LabE2, LabE3, LabE4, LabE5, LabE6, LabE7, LabE8, LabE9, LabE10, LabE11, LabE12, LabE13, LabE14, LabE15
    global LabR1, LabR2, LabR3, LabR4, LabR5, LabR6, LabR7, LabR8, LabR9, LabR10, LabR11, LabR12, LabR13, LabR14, LabR15
    global StudioOvershoot, StudioDefaultNote
    Critical
    LLARS_Lab := {file:LLARS_PreferencesFile(), kept:[],focus:0,seed:12345, fields:LLARS_MotionFields(), busy:true, wide:false}
    body := Max(6,Round(1152/A_ScreenDPI))
    small := Max(6,Round(1056/A_ScreenDPI))
    Gui, Motion:New, +Owner1 +OwnDialogs +AlwaysOnTop -DPIScale +HwndstudioHwnd, LLARS - Movement Studio
    LLARS_Lab.hwnd := studioHwnd
    LLARS_Lab.paintHook := LLARS_VisualAttachStudioPaint(studioHwnd)
    Gui, Motion:Margin, 0, 0
    LLARS_VisualPrepare("Motion")
    Gui, Motion:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    ; Use the same banner, centered titles and typography as Input Settings.
    Gui, 1:+LastFound
    work := LLARS_DpiWorkArea(WinExist())
    width := Min(1460,Max(1180,work.fitW-68))
    height := Min(1020,Max(628,work.fitH-66))
    top := Round(73*A_ScreenDPI/96)
    compact := top>height-523 || height<720 || height-116-(top+194)<266
    if (compact)
        top := 73
    scale := top/73.0
    LLARS_VisualBanner("Motion",width,top)
    Gui, Motion:Font, % LLARS_ThemeFont("s" . (compact ? Round(1440/A_ScreenDPI) : 15) . " Bold cFFFFFF"), Segoe UI
    Gui, Motion:Add, Text, % "x12 y" . Round(6*scale) . " w" . (width-24) . " h" . Round(30*scale) . " Center BackgroundTrans", LLARS
    Gui, Motion:Font, % LLARS_ThemeFont("s" . (compact ? Round(1152/A_ScreenDPI) : 12) . " Bold cDCE7F4"), Segoe UI
    Gui, Motion:Add, Text, % "x12 y" . Round(37*scale) . " w" . (width-24) . " h" . Round(30*scale) . " Center BackgroundTrans", Movement Studio
    ; The workspace has one profile toolbar, one settings column and one live preview.
    section := top+56
    lab := LLARS_Lab
    lab.rowTop := section+(height<720 ? 148 : 170)
    ; Reserve a separate footer for guidance and Reset all on every page.
    lab.rowsEnd := height-245
    lab.hintBottom := height-116
    lab.bendIndex := 0
    lab.overviewView := "Side by side"
    lab.mainPopupPaintPending := false
    lab.plotX := 398
    lab.plotW := width-lab.plotX-16
    lab.plotY := section+92
    lab.plotH := height-148-lab.plotY
    lab.charts := true
    lab.graphKeys := ["v","a"]
    lab.graphZoom := 1
    lab.graphPercent := false
    lab.seedLocked := false
    lab.simW := 0
    lab.simH := 0
    lab.solo := 0
    lab.pages := [[5,8,10],[8,1,9,2,3,4,10],[5,6,7,11],[12,13,14,15]]
    lab.pageNames := ["Essentials","Path shape","Timing","Overshoot"]
    lab.pageIds := ["StudioBeginner","StudioShape","StudioTiming","StudioOvershoot"]
    lab.pageHelp := ["100% matches Original. Type values for wider ranges."
        ,"Shape the path. Type values for wider ranges."
        ,"Adjust the pace. Type values for wider ranges."
        ,"All eight correction shapes. Click any tile to inspect."]
    lab.anchors := {5:"65%  Slower       /       135%  Faster",8:"0%  Straight       /       150%  More curved",10:"0%  Less rounding       /       160%  Softer turns"}
    lab.tips := ["Adds an arc to nearby moves. Try 150 px."
        ,"Adds small variations along the path."
        ,"Lets longer paths wander gradually."
        ,"Controls how far a path can stray sideways."
        ,"Higher values shorten travel time."
        ,"Higher values give a quicker start."
        ,"Higher values start slowing sooner."
        ,"Lower values make straighter paths."
        ,"Changes bends on moves over 350 px."
        ,"Higher values soften turns in the path."
        ,"Controls travel-time variation."
        ,"Chance of a return on eligible paths."
        ,"Forward distance beyond the target."
        ,"Lateral scale for the different return shapes."
        ,"Requested correction time."]

    ; Keep the profile commands together in a single accessible menu.
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Text, % "x20 y" . (top+18) . " w103 h22", Edit profile
    Gui, Motion:Add, DropDownList, % "x126 y" . (top+12) . " w242 r9 vLabProfiles gLabProfile", LLARS Original
    Gui, Motion:Add, Button, % "x379 y" . (top+9) . " w159 h34 vStudioProfileButton gStudioProfiles", Profile actions...
    Gui, Motion:Add, Text, % "x550 y" . (top+16) . " w" . (width-666) . " h25 Right vStudioState", Preview waiting for valid settings
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Bold c203650"), Segoe UI
    Gui, Motion:Add, Text, % "x550 y" . (top+16) . " w" . (width-666) . " h25 Right Hidden vStudioPreviewOnly", Preview only   |
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Bold cC52222"), Segoe UI
    Gui, Motion:Add, Text, % "x550 y" . (top+16) . " w" . (width-666) . " h25 Right Hidden vStudioPending",
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Button, % "x" . (width-102) . " y" . (top+9) . " w86 h34 gLabGuide", Help
    LLARS_VisualDivider("Motion",16,top+51,width-32)

    LLARS_VisualCard("Motion",12,section,370,height-section-58)
    Gui, Motion:Font, % LLARS_ThemeFont("s" . (body+1) . " Bold c17446A"), Segoe UI
    Gui, Motion:Add, Text, % "x24 y" . (section+8) . " w339 h24 BackgroundTrans", Movement settings
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Bold c203650"), Segoe UI
    for i, name in lab.pageNames
    {
        id := lab.pageIds[i]
        Gui, Motion:Add, Button, % "x" . (24+Mod(i-1,2)*176) . " y" . (section+34+Floor((i-1)/2)*36) . " w168 h32 v" . id . " gStudioPage", %name%
    }
    Gui, Motion:Font, % LLARS_ThemeFont("s" . (small+1) . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Text, % "x24 y" . (section+106) . " w344 h" . (height<720 ? 40 : 53) . " +Wrap BackgroundTrans vStudioIntro"
    lab.controlRows := {}
    for i, f in lab.fields
    {
        original := LLARS_MotionDefault(f)
        Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Bold c203650"), Segoe UI
        Gui, Motion:Add, Text, x24 y0 w105 h23 Hidden BackgroundTrans hwndrowLabel, % f.title
        Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
        Gui, Motion:Add, Slider, % "x132 y0 w112 h27 Hidden NoTicks AltSubmit Range0-200 vLabS" . i . " hwndrowSlider gLabEdit", % LLARS_StudioSliderPosition(f,original)
        Gui, Motion:Add, Edit, % "x250 y0 w43 h26 Hidden Center vLabE" . i . " hwndrowEdit gLabEdit", %original%
        Gui, Motion:Add, Text, x295 y0 w20 h22 Hidden BackgroundTrans hwndrowPercent, % LLARS_MotionUnit(f)
        Gui, Motion:Add, Button, % "x315 y0 w57 h28 Hidden vLabR" . i . " hwndrowReset gLabEdit", Reset
        Gui, Motion:Font, % LLARS_ThemeFont("s" . (small+1) . " Norm c52667B"), Segoe UI
        Gui, Motion:Add, Text, x24 y0 w344 h40 Hidden +Wrap BackgroundTrans hwndrowTip, % lab.tips[i]
        Gui, Motion:Add, Text, x24 y0 w344 h24 Hidden BackgroundTrans hwndrowAnchor, % lab.anchors[i]
        lab.controlRows[i] := [rowLabel,rowSlider,rowEdit,rowPercent,rowReset,rowTip,rowAnchor]
    }
    Gui, Motion:Add, Text, % LLARS_ThemeOptions("x24 y" . (height-151) . " w344 h1 Disabled BackgroundE6ECF3 hwndhintLine")
    LLARS_ThemeRegisterFill(hintLine,"E6ECF3")
    lab.hintLine := hintLine
    Gui, Motion:Font, % LLARS_ThemeFont("s" . (small+1) . " Norm c214F75"), Segoe UI
    Gui, Motion:Add, Text, % "x24 y" . (height-145) . " w344 h58 +Wrap BackgroundTrans vLabHint"
    Gui, Motion:Font, % LLARS_ThemeFont("s" . small . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Button, % "x24 y" . (height-104) . " w118 h29 vLabOriginal gLabProfile", Reset all
    Gui, Motion:Add, Text, % "x148 y" . (height-98) . " w220 h24 Right BackgroundTrans vStudioDefaultNote", % "100% = LLARS Original"

    ; Test geometry and view controls are independent from settings and profiles.
    x := lab.plotX
    w := lab.plotW
    mid := Floor((w-766)/2)
    Gui, Motion:Font, % LLARS_ThemeFont("s" . small . " Bold c17446A"), Segoe UI
    Gui, Motion:Add, Text, % "x" . x . " y" . (section+2) . " w190 h21", Direction
    Gui, Motion:Add, Text, % "x" . (x+207+mid) . " y" . (section+2) . " w120 h21", Distance
    Gui, Motion:Add, Text, % "x" . (x+350+2*mid) . " y" . (section+2) . " w75 h21", Paths
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
    Gui, Motion:Add, DropDownList, % "x" . x . " y" . (section+23) . " w" . (195+mid) . " r5 Choose1 vLabMode gLabEdit", Horizontal|Vertical|Diagonal|Random targets|Custom
    Gui, Motion:Add, DropDownList, % "x" . (x+207+mid) . " y" . (section+23) . " w" . (131+mid) . " r6 Choose1 vLabReach gLabEdit", Full width|75 px|150 px|300 px|600 px|1200 px
    Gui, Motion:Add, DropDownList, % "x" . (x+350+2*mid) . " y" . (section+23) . " w72 r8 Choose1 vLabCount gLabEdit", 10|11|12|13|14|15|16|17|18|19|20|21|22|23|24|25
    Gui, Motion:Add, Button, % "x" . (x+w-328) . " y" . (section+20) . " w159 h32 gLabFresh", New paths
    Gui, Motion:Add, Button, % "x" . (x+w-159) . " y" . (section+20) . " w159 h32 gLabExpand", Expand preview
    y := section+57
    Gui, Motion:Add, Checkbox, % "x" . x . " y" . (y+5) . " w181 h25 vLabCompare gLabEdit Checked", Compare to original
    Gui, Motion:Add, Button, % "x" . (x+184) . " y" . y . " w124 h31 gStudioSaveTest", Save test
    Gui, Motion:Add, Button, % "x" . (x+316) . " y" . y . " w146 h31 vStudioSaved gStudioManage", Saved tests...
    Gui, Motion:Add, Button, % "x" . (x+470) . " y" . y . " w78 h31 gStudioTools", Tools...
    Gui, Motion:Add, Text, % "x" . (x+w-211) . " y" . (y+6) . " w48 h23", View
    Gui, Motion:Add, DropDownList, % "x" . (x+w-156) . " y" . (y+3) . " w156 r5 Choose2 vLabView gLabViewChange", Overlay|Side by side|Bend detail|Target detail|Return examples
    ; Same popup/geometry protection as expanded view. The main canvas must
    ; start below the actual native closed-combo height at the current DPI.
    lab.mainCombos := []
    for _, id in ["LabProfiles","LabMode","LabReach","LabCount","LabView"]
    {
        GuiControlGet, comboHwnd, Motion:Hwnd, %id%
        if (comboHwnd)
            lab.mainCombos.Push(comboHwnd)
    }
    lab.plotY := Max(lab.plotY,LLARS_StudioControlBottom("Motion",studioHwnd,["LabMode","LabReach","LabCount","LabView","LabCompare","StudioSaved"])+8)
    lab.plotH := height-148-lab.plotY
    y := lab.plotY
    Gui, Motion:Add, Text, % "x" . x . " y" . (y+4) . " w82 h24 Hidden vStudioStart", Start X / Y
    Gui, Motion:Add, Edit, % "x" . (x+86) . " y" . y . " w54 h26 Center Hidden vLabX1 gLabEdit", 40
    Gui, Motion:Add, Edit, % "x" . (x+146) . " y" . y . " w54 h26 Center Hidden vLabY1 gLabEdit", 100
    Gui, Motion:Add, Text, % "x" . (x+216) . " y" . (y+4) . " w77 h24 Hidden vStudioEnd", End X / Y
    Gui, Motion:Add, Edit, % "x" . (x+298) . " y" . y . " w54 h26 Center Hidden vLabX2 gLabEdit", 640
    Gui, Motion:Add, Edit, % "x" . (x+358) . " y" . y . " w54 h26 Center Hidden vLabY2 gLabEdit", 320
    Gui, Motion:Add, Text, % "x" . (x+420) . " y" . (y+4) . " w" . (w-420) . " h25 Right Hidden vStudioRange", Coordinates from 0 to 2400 px.
    Gui, Motion:Add, Picture, % "x" . x . " y" . y . " w" . w . " h" . lab.plotH . " +0x04000000 hwndcanvas gStudioLegend"
    lab.canvas := canvas
    lab.canvasH := lab.plotH
    DllCall("user32\SetWindowPos","Ptr",lab.canvas,"Ptr",1,"Int",0,"Int",0,"Int",0,"Int",0,"UInt",0x13)
    Gui, Motion:Font, % LLARS_ThemeFont("s" . small . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Text, % "x" . x . " y" . (height-143) . " w" . w . " h42 +Wrap vLabStats",
    y := height-94
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Button, % "x" . x . " y" . y . " w105 h34 vStudioPlayback gStudioToggle", Play test
    Gui, Motion:Add, Button, % "x" . (x+113) . " y" . y . " w105 h34 gLabRestart", Restart
    Gui, Motion:Add, Button, % "x" . (x+226) . " y" . y . " w105 h34 gLabAll", Show all
    Gui, Motion:Add, Slider, % "x" . (x+339) . " y" . (y+4) . " w" . (w-609) . " h27 NoTicks Range0-1000 AltSubmit vLabTimeline gLabScrub", 1000
    Gui, Motion:Font, % LLARS_ThemeFont("s" . small . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Text, % "x" . (x+w-260) . " y" . (y+7) . " w121 h23 Center BackgroundTrans vLabTime", 0.0 / 0.0 s
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
    Gui, Motion:Add, Checkbox, % "x" . (x+w-131) . " y" . (y+6) . " w131 h24 vStudioGraphs gStudioChart Checked", Show graphs

    ; Application is an explicit action, separated from preview and save.
    LLARS_VisualDivider("Motion",16,height-53,width-32)
    Gui, Motion:Font, % LLARS_ThemeFont("s" . small . " Norm c183D60"), Segoe UI
    y := height-45
    Gui, Motion:Add, Text, % "x20 y" . (y+2) . " w" . (width-363) . " h36 +Wrap vLabStatus",
    Gui, Motion:Font, % LLARS_ThemeFont("s" . body . " Bold c203650"), Segoe UI
    Gui, Motion:Add, Button, % "x" . (width-330) . " y" . y . " w199 h35 vLabApply gLabProfile", Apply to Scripts
    Gui, Motion:Add, Button, % "x" . (width-121) . " y" . y . " w105 h35 gLabClose", Close
    LLARS_StudioPage(1)
    LLARS_StudioList()
    LLARS_LabList()
    LLARS_LabLoadActive()
    Gui, 1:+Disabled
    ; Register all owner-drawn controls while still hidden, before first paint.
    LLARS_VisualStyleControls(studioHwnd)
    x := work.x+Max(0,Floor((work.fitW-width)/2))
    y := work.y+Max(0,Floor((work.fitH-height-36)/2))
    Gui, Motion:Show, % "w" . width . " h" . height . " x" . x . " y" . y, LLARS - Movement Studio
    LLARS_VisualFinish("Motion")
    ; Older/unsupported subclass paths retain the existing fallback repaint.
    if (!lab.paintHook)
        SetTimer, LabFirstPaint, -120
    SetTimer, LabHover, 150
}

LLARS_LabGet(id)
{
    GuiControlGet, result, Motion:, %id%
    return result
}

LLARS_LabNote(message)
{
    global LLARS_Lab
    GuiControl, Motion:, LabStatus, %message%
    if IsObject(LLARS_Lab)
    {
        LLARS_Lab.note := message
        if (LLARS_Lab.wide)
            GuiControl, LabWide:, WideStatus, %message%
    }
}

LLARS_LabDraft(report := true)
{
    global LLARS_Lab
    raw := ""
    for i, f in LLARS_Lab.fields
        raw .= (i=1 ? "" : ",") . Trim(LLARS_LabGet("LabE" . i))
    p := LLARS_MotionDecode(raw, problem)
    if (report && !IsObject(p))
        LLARS_LabNote(problem)
    return p
}

LLARS_LabSet(p, message, keepHistory := false)
{
    global LLARS_Lab
    if (!keepHistory)
    {
        LLARS_Lab.historyCurrent := ""
        LLARS_Lab.undo := []
        LLARS_Lab.redo := []
    }
    LLARS_Lab.busy := true
    for i, f in LLARS_Lab.fields
    {
        GuiControl, Motion:, LabS%i%, % LLARS_StudioSliderPosition(f,p[f.key])
        GuiControl, Motion:, LabE%i%, % p[f.key]
    }
    LLARS_Lab.busy := false
    if (LLARS_Lab.hover)
        LLARS_StudioHint(LLARS_Lab.hover)
    LLARS_LabNote(message)
    LLARS_LabGenerate()
}

LLARS_LabChange(id)
{
    global LLARS_Lab
    Critical
    if (!IsObject(LLARS_Lab) || LLARS_Lab.busy)
        return
    SetTimer, LabTick, Off
    SetTimer, LabRefresh, Off
    LLARS_Lab.playing := false
    LLARS_Lab.valid := false
    LLARS_StudioPlaybackCaption()
    if (id="LabReach")
        LLARS_Lab.fixedWidth := 0
    LLARS_LabNote("Adjust values freely. Your scripts change only when you choose Apply to Scripts.")
    if RegExMatch(id, "^Lab([SER])(\d+)$", m)
    {
        i := m2+0
        f := LLARS_Lab.fields[i]
        n := m1="R" ? LLARS_MotionDefault(f) : Trim(LLARS_LabGet(id))
        if (m1="S")
            n := LLARS_StudioSliderValue(f,n)
        if !LLARS_MotionValueOK(f,n)
        {
            LLARS_LabNote(LLARS_MotionValueProblem(f) . " Preview paused.")
            LLARS_StudioHint(i)
            LLARS_StudioDraftState()
            return
        }
        LLARS_Lab.busy := true
        if (m1 != "E")
            GuiControl, Motion:, LabE%i%, %n%
        if (m1 != "S")
            GuiControl, Motion:, LabS%i%, % LLARS_StudioSliderPosition(f,n)
        LLARS_Lab.busy := false
        LLARS_StudioHint(i)
        if (m1="E" && LLARS_MotionOutsideSlider(f,n))
            LLARS_LabNote(f.title . " uses a manual value. The slider stays at its nearest limit.")
    }
    LLARS_StudioDraftState()
    SetTimer, LabRefresh, -160
}

LLARS_LabList(selected := "Active settings")
{
    global LLARS_Lab
    items := "|Active settings|LLARS Original"
    chosen := selected="LLARS Original" ? 2 : 1
    chosenName := chosen=2 ? "LLARS Original" : "Active settings"
    idx := 2
    LLARS_Lab.names := {}
    section := LLARS_ConfigReadSection(LLARS_Lab.file, "NaturalClick Profiles", "")
    Loop, Parse, section, `n, `r
    {
        name := Trim(StrSplit(A_LoopField, "=")[1])
        if (InStr(A_LoopField,"=") && LLARS_LabNameOK(name))
        {
            LLARS_Lab.names["item_" . name] := true
            items .= "|" . name
            idx++
            if (selected=name)
            {
                chosen := idx
                chosenName := name
            }
        }
    }
    GuiControl, Motion:, LabProfiles, %items%
    GuiControl, Motion:Choose, LabProfiles, %chosen%
    LLARS_Lab.editProfile := chosenName
}

LLARS_LabNameOK(name)
{
    return RegExMatch(name,"^[A-Za-z0-9][A-Za-z0-9 _.-]{0,31}$") && name!="LLARS Original" && name!="Active settings"
}

; Resolve the actual saved spelling: INI keys are case-insensitive.
LLARS_LabSavedProfileName(name)
{
    global LLARS_Lab
    for key, _ in LLARS_Lab.names
    {
        candidate := SubStr(key,6)
        if (candidate=name)
            return candidate
    }
    return ""
}

; The applied values remain authoritative. The optional name identifies the
; profile from which the applied snapshot came, not a live reference to it.
LLARS_LabAppliedName(active,problem := "")
{
    global LLARS_Lab
    if (problem!="")
        return "Active settings"
    file := LLARS_Lab.file
    raw := LLARS_MotionEncode(active)
    marker := LLARS_ConfigReadFile(file,"NaturalClick","MovementProfile","")
    if (marker="Active settings")
        return marker
    if (marker="LLARS Original")
        return raw=LLARS_MotionOriginal() ? marker : "Active settings"
    if (marker!="")
    {
        saved := LLARS_LabSavedProfileName(marker)
        return saved!="" ? saved : "Active settings"
    }
    ; Older configs only stored Movement. Recover an unambiguous matching name
    ; without changing the config on open. Never guess among duplicate values.
    if (raw=LLARS_MotionOriginal())
        return "LLARS Original"
    match := ""
    for key, _ in LLARS_Lab.names
    {
        name := SubStr(key,6)
        p := LLARS_MotionDecode(LLARS_ConfigReadFile(file,"NaturalClick Profiles",name,""),ignored)
        if (IsObject(p) && LLARS_MotionEncode(p)=raw)
        {
            if (match!="")
                return "Active settings"
            match := name
        }
    }
    return match!="" ? match : "Active settings"
}

LLARS_LabLoadActive(selectApplied := true)
{
    global LLARS_Lab
    p := LLARS_MotionRead(LLARS_Lab.file, problem)
    name := selectApplied ? LLARS_LabAppliedName(p,problem) : "Active settings"
    LLARS_LabList(name)
    if (problem!="")
        note := "Invalid active settings. Previewing LLARS Original. Apply valid values to repair them."
    else if (name="Active settings")
        note := "Active settings loaded. Use Profile actions to save a named copy."
    else if (name="LLARS Original")
        note := "Applied LLARS Original settings loaded."
    else
    {
        saved := LLARS_MotionDecode(LLARS_ConfigReadFile(LLARS_Lab.file,"NaturalClick Profiles",name,""),ignored)
        note := "Applied profile loaded: " . name . "."
        if (!IsObject(saved) || LLARS_MotionEncode(saved)!=LLARS_MotionEncode(p))
            note .= " The saved copy differs; the editor shows the applied values."
    }
    LLARS_LabSet(p,note)
}

LLARS_LabWrite(section, key, raw)
{
    global LLARS_Lab
    file := LLARS_Lab.file
    if (FileExist(file) && LLARS_ConfigWriteFile(file,section,key,raw) && LLARS_ConfigReadFile(file,section,key,"ERROR")=raw)
        return true
    LLARS_LabNote("Save failed. Check write access to shared settings.")
    return false
}

LLARS_LabProfile(action)
{
    global LLARS_Lab
    file := LLARS_Lab.file
    section := "NaturalClick Profiles"
    name := LLARS_LabGet("LabProfiles")
    custom := LLARS_LabSavedProfileName(name)!=""
    if (action="LabReload" || (action="LabProfiles" && name="Active settings"))
    {
        LLARS_LabLoadActive(action="LabReload")
        return
    }
    if (action="LabOriginal" || (action="LabProfiles" && name="LLARS Original"))
    {
        if (action="LabOriginal")
        {
            draft := LLARS_LabDraft(false)
            if IsObject(draft)
                LLARS_StudioHistoryRecord(draft)
        }
        GuiControl, Motion:Choose, LabProfiles, 2
        LLARS_Lab.editProfile := "LLARS Original"
        LLARS_LabSet(LLARS_MotionDecode(LLARS_MotionOriginal(),problem), "Original values loaded. Apply to Scripts restores them for new scripts.",action="LabOriginal")
        return
    }
    if (action="LabProfiles")
    {
        p := LLARS_MotionDecode(LLARS_ConfigReadFile(file,section,name,"ERROR"),problem)
        if IsObject(p)
        {
            LLARS_Lab.editProfile := name
            description := LLARS_StudioReadDescription(name)
            LLARS_LabSet(p, "Previewing " . name . ". " . (description!="" ? "See Profile comparison for its description." : "Apply to Scripts activates these settings."))
        }
        else
        {
            LLARS_LabList(LLARS_Lab.editProfile)
            LLARS_LabNote("Profile is invalid. Previous preview retained.")
        }
        return
    }
    if ((action="LabRename" || action="LabDelete" || action="LabDuplicate") && !custom)
    {
        LLARS_LabNote("Select a custom profile first. Use Profile actions to save a new copy.")
        return
    }
    if (action="LabDelete")
    {
        Gui, Motion:+OwnDialogs
        MsgBox, 292, Movement Studio, Delete the profile "%name%"? Active script settings will be kept.
        IfMsgBox, Yes
        {
            active := LLARS_MotionRead(file,problem)
            wasApplied := LLARS_LabAppliedName(active,problem)=name
            if !LLARS_ConfigDeleteFile(file, section, name)
                return LLARS_LabNote("Could not delete this profile.")
            LLARS_ConfigDeleteFile(file,"NaturalClick Profile Descriptions",name)
            nameKept := !wasApplied || LLARS_LabWrite("NaturalClick","MovementProfile","Active settings")
            LLARS_LabList()
            LLARS_LabLoadActive()
            if (!nameKept)
            {
                LLARS_LabList("Active settings")
                LLARS_LabNote("Profile deleted; applied values kept. Could not update the applied profile name.")
            }
        }
        return
    }
    if (action="LabImport")
    {
        Gui, Motion:+OwnDialogs
        FileSelectFile, source, 3,, Import a Movement Studio profile, Movement Studio (*.llmotion)
        if (ErrorLevel || source="")
            return
        FileGetSize, bytes, %source%
        if (ErrorLevel || bytes>256)
            return LLARS_LabNote("Invalid profile file.")
        FileRead, data, *m257 %source%
        if (ErrorLevel || !RegExMatch(Trim(data,"`r`n"), "^LLARS-MOTION-([12]):([0-9,]+)$", match))
            return LLARS_LabNote("Invalid profile file. Import a .llmotion file exported by LLARS.")
        expectedValues := match1=1 ? 11 : LLARS_MotionFields().Length()
        if (StrSplit(match2, ",").Length()!=expectedValues)
            return LLARS_LabNote("Invalid profile file. Field count does not match the profile version.")
        p := LLARS_MotionDecode(match2,problem)
        if !IsObject(p)
            return LLARS_LabNote(problem)
    }
    else if (action="LabDuplicate" || action="LabRename")
    {
        p := LLARS_MotionDecode(LLARS_ConfigReadFile(file,section,name,"ERROR"),problem)
        if !IsObject(p)
            return LLARS_LabNote("Selected profile is invalid.")
    }
    else
    {
        p := LLARS_LabDraft()
        if !IsObject(p)
            return
    }
    raw := LLARS_MotionEncode(p)
    if (action="LabExport")
    {
        Gui, Motion:+OwnDialogs
        FileSelectFile, dest, S,, Export preview as a new file, Movement Studio (*.llmotion)
        if (ErrorLevel || dest="")
            return
        if !RegExMatch(dest,"i)\.llmotion$")
            dest .= ".llmotion"
        if FileExist(dest)
            return LLARS_LabNote("Choose a new filename. Existing files are kept.")
        ok := LLARS_WriteTextAtomic(dest,"LLARS-MOTION-2:" . raw)
        LLARS_LabNote(ok ? "Preview exported." : "Could not export this file. Existing files were preserved.")
        return
    }
    if (action="LabApply")
    {
        extended := LLARS_MotionExtendedCount(p)
        if (extended)
        {
            if (!LLARS_Lab.valid || !IsObject(LLARS_Lab.live) || LLARS_MotionEncode(LLARS_Lab.live.settings)!=raw)
                LLARS_LabGenerate()
            if (!LLARS_Lab.valid || !IsObject(LLARS_Lab.live) || LLARS_MotionEncode(LLARS_Lab.live.settings)!=raw)
                return LLARS_LabNote("Manual values need a valid preview before applying. Adjust settings or test conditions.")
            Gui, Motion:+OwnDialogs
            MsgBox, 292, Apply manual movement values, % extended . " setting(s) are outside the normal slider ranges. They may behave differently at other distances or near screen edges. Existing movement limits still apply. Apply these values to new scripts?"
            IfMsgBox, No
                return
        }
        if LLARS_LabWrite("NaturalClick","Movement",raw)
        {
            ; Keep the saved profile name even when applying an edited snapshot.
            ; Applying must never silently overwrite the separate saved copy.
            appliedName := custom ? name : (raw=LLARS_MotionOriginal() ? "LLARS Original" : "Active settings")
            named := LLARS_LabWrite("NaturalClick","MovementProfile",appliedName)
            LLARS_StudioDraftState()
            LLARS_LabNote(named ? "Applied " . appliedName . ". Scripts launched afterward will use these settings." : "Settings applied, but the profile name could not be saved. Scripts launched afterward use the applied settings.")
        }
        return
    }
    if (action="LabSave" && custom)
    {
        if LLARS_LabWrite(section,name,raw)
            LLARS_LabNote("Saved " . name . ". Apply to Scripts activates the saved values.")
        return
    }
    Gui, Motion:+OwnDialogs
    InputBox, newName, Movement Studio, Enter a new profile name (1-32 letters or digits plus spaces and . _ -).,, 440, 153
    if ErrorLevel
        return
    newName := Trim(newName)
    if (!LLARS_LabNameOK(newName) || LLARS_LabSavedProfileName(newName)!="")
        return LLARS_LabNote("Choose a unique name beginning with a letter or digit.")
    wasApplied := false
    if (action="LabRename")
    {
        active := LLARS_MotionRead(file,problem)
        wasApplied := LLARS_LabAppliedName(active,problem)=name
        raw := LLARS_ConfigReadFile(file,section,name,"ERROR")
    }
    if (!IsObject(LLARS_MotionDecode(raw,problem)) || !LLARS_LabWrite(section,newName,raw))
        return
    if (action="LabDuplicate" || action="LabRename")
    {
        description := LLARS_StudioReadDescription(name)
        if (description!="" && !LLARS_StudioWriteDescription(newName,description))
        {
            LLARS_LabList(name)
            return LLARS_LabNote("Profile copy saved, but its description could not be copied. Original retained.")
        }
    }
    removed := action!="LabRename" || LLARS_ConfigDeleteFile(file,section,name)
    if (action="LabRename" && removed)
        LLARS_ConfigDeleteFile(file,"NaturalClick Profile Descriptions",name)
    nameKept := !wasApplied || !removed || LLARS_LabWrite("NaturalClick","MovementProfile",newName)
    LLARS_LabList(newName)
    if (action="LabRename")
        LLARS_LabNote(!removed ? "Copy saved. Could not remove the previous name." : !nameKept ? "Renamed the saved profile; applied values kept. Could not update the applied name." : "Renamed the saved profile. Preview edits and applied values are unchanged.")
    else
        LLARS_LabSet(p, "Profile stored. Apply to Scripts activates the preview.")
}

LLARS_LabGenerate(play := false, fresh := false)
{
    global LLARS_Lab
    Critical
    SetBatchLines, -1
    lab := LLARS_Lab
    if !IsObject(lab)
        return
    SetTimer, LabTick, Off
    SetTimer, LabRefresh, Off
    lab.valid := false
    lab.playing := false
    LLARS_StudioPlaybackCaption()
    LLARS_StudioDraftState()
    mode := LLARS_LabGet("LabMode")
    LLARS_StudioCanvas(lab,mode)
    if (lab.wide)
        LLARS_StudioWideSync(lab)
    for _, id in ["LabX1","LabY1","LabX2","LabY2"]
    {
        cmd := mode="Custom" ? "Enable" : "Disable"
        GuiControl, Motion:%cmd%, %id%
    }
    cmd := (mode="Custom" || mode="Random targets") ? "Disable" : "Enable"
    GuiControl, Motion:%cmd%, LabReach
    draft := LLARS_LabDraft()
    if !IsObject(draft)
        return
    count := LLARS_LabGet("LabCount")+0
    compare := LLARS_LabGet("LabCompare")
    reach := LLARS_LabGet("LabReach")
    if (fresh && !lab.seedLocked)
        Random, labSeed, 1, 1000000000
    else
        labSeed := lab.seed
    lab.seed := labSeed
    SysGet, primary, MonitorPrimary
    SysGet, area, MonitorWorkArea, %primary%
    lab.area := {x:areaLeft,y:areaTop,w:areaRight-areaLeft,h:areaBottom-areaTop}
    pixels := reach="Full width" ? Min(2400,Max(300,lab.area.w-100)) : StrSplit(reach," ")[1]+0
    if (reach="Full width" && lab.simW)
        pixels := (mode="Vertical" ? lab.simH : mode="Diagonal" ? Min(lab.simW,lab.simH) : lab.simW)-81
    if (reach="Full width" && lab.fixedWidth)
        pixels := lab.fixedWidth
    if (mode="Custom")
    {
        coords := []
        for _, id in ["LabX1","LabY1","LabX2","LabY2"]
        {
            n := LLARS_LabGet(id)
            if (!RegExMatch(n,"^\d{1,4}$") || n>2400)
                return LLARS_LabNote("Use coordinates from 0 to 2400. Preview paused.")
            coords.Push(n+0)
        }
        dist := Sqrt((coords[3]-coords[1])**2+(coords[4]-coords[2])**2)
        if (dist<3 || dist>2400)
            return LLARS_LabNote("Separate the custom points by 3 to 2400 pixels. Preview paused.")
    }
    if (mode!="Custom")
        coords := [40,100,640,320]
    spec := {mode:mode,count:count,reach:reach,pixels:pixels,seed:labSeed,coords:coords,simW:lab.simW,simH:lab.simH}
    live := LLARS_StudioBuild(draft,spec,why)
    if !IsObject(live)
        return LLARS_LabNote("Preview paused. " . why)
    live.name := "Current"
    live.color := 0xC6F239
    baseline := ""
    if (compare)
    {
        baseline := LLARS_StudioBuild(LLARS_MotionDecode(LLARS_MotionOriginal(),ignored),spec,why)
        if !IsObject(baseline)
            return LLARS_LabNote("Original preview paused. " . why)
        baseline.name := "LLARS Original"
        baseline.color := 0x439EFF
    }
    LLARS_StudioHistoryRecord(draft)
    lab.live := live
    lab.spec := spec
    lab.original := baseline
    if (lab.wide)
    {
        lab.focus := 0
        lab.bendIndex := 0
    }
    if (play)
        LLARS_LabNote(fresh ? (lab.seedLocked ? "Seed locked. Replaying the same path conditions." : "New paths generated. Saved tests are unchanged.") : "Replaying the same conditions. New Paths gives you a different set.")
    LLARS_StudioCompose(play)
}

LLARS_StudioBuild(settings,s,ByRef why)
{
    mode := s.mode
    pixels := s.pixels
    count := s.count
    coords := s.coords
    paths := []
    occupied := {}
    total := 0
    travel := 0
    peak := 0
    drift := 0
    returnCount := 0
    eligibleCount := 0
    selectedCount := 0
    Loop, %count%
    {
        i := A_Index
        seed := s.seed+i*10037
        if (s.simW)
        {
            coords := LLARS_StudioSimCoords(s,i,seed,why)
            if !IsObject(coords)
                return ""
        }
        else if (mode="Random targets")
        {
            LLARS_LabSequence(seed+1657)
            coords := [Round(60+LLARS_LabSequence()*1060),Round(60+LLARS_LabSequence()*300)
                , Round(60+LLARS_LabSequence()*1060),Round(60+LLARS_LabSequence()*300)]
            if (Abs(coords[3]-coords[1])+Abs(coords[4]-coords[2]) < 30)
                coords[3] += 40
        }
        else if (mode="Vertical")
            coords := [100,40,100,40+pixels]
        else if (mode="Diagonal")
        {
            ; Equal requested length, different slopes, anchors and directions.
            angle := (22+Mod((i-1)*17,47))*0.0174532925199433
            dx := Round(pixels*Cos(angle))*(Mod(i-1,4)<2 ? 1 : -1)
            dy := Round(pixels*Sin(angle))*(Mod(i,2) ? 1 : -1)
            cx := 1200+Mod(i*43,111)-55
            cy := 1200+Mod(i*29,107)-53
            x := cx-Floor(dx/2)
            y := cy-Floor(dy/2)
            ; Pixel rounding can otherwise reuse an endpoint at some widths.
            while (occupied.HasKey(x . "/" . y) || occupied.HasKey((x+dx) . "/" . (y+dy)))
                x++
            occupied[x . "/" . y] := true
            occupied[(x+dx) . "/" . (y+dy)] := true
            coords := [x,y,x+dx,y+dy]
        }
        else if (mode="Horizontal")
            coords := [40,100,40+pixels,100]
        a := LLARS_LabSamplePath(coords,settings,seed,why,s.simW,s.simH,s.returnExamples ? i : 0)
        if !IsObject(a)
        {
            why := "Path " . i . ". " . why
            return ""
        }
        paths.Push(a)
        returnCount += a.overshoot
        eligibleCount += a.eligible
        selectedCount += a.selected
        drift := Max(drift,a.peak)
        total += a.ms
        travel += a.length
        peak += a.peak
    }
    layout := mode . "/" . count
    if (mode="Custom")
        layout .= "/" . coords[1] . "/" . coords[2] . "/" . coords[3] . "/" . coords[4]
    else if (mode="Random targets")
        layout .= "/" . s.seed
    else
        layout .= "/" . pixels
    if (s.simW)
        layout .= "/" . s.simW . "x" . s.simH
    return {paths:paths, mode:mode, count:count, seed:s.seed, reach:s.reach, pixels:s.pixels, setupCoords:s.coords.Clone(), simW:s.simW+0, simH:s.simH+0, ms:total, length:travel, peak:peak
        , drift:drift, layout:layout, settings:settings, returnCount:returnCount, eligibleCount:eligibleCount, selectedCount:selectedCount}
}

LLARS_LabSamplePath(c,p,seed,ByRef why,simW := 0,simH := 0,exampleShape:=0)
{
    global LLARS_LabSample
    why := ""
    dx := c[3]-c[1]
    dy := c[4]-c[2]
    distance := Sqrt(dx*dx+dy*dy)
    LLARS_LabSample := true
    try
    {
        LLARS_LabSequence(seed)
        profile := LLARS_TunedProfile(distance,p)
        LLARS_LabSequence(seed+7919)
        boundX := simW ? simW-1 : Max(2400,c[3]+40)
        boundY := simH ? simH-1 : Max(2400,c[4]+40)
        path := LLARS_BoundedPath(c[1],c[2],c[3],c[4],0,0,boundX,boundY,false,p,why)
        if !IsObject(path)
            return ""
        result := LLARS_ClickMovementPlan(path,distance,profile,p,true,why,exampleShape)
        if !IsObject(result)
            return ""
        ms := result.ms, plan := result.plan
    }
    finally
    {
        LLARS_LabSample := false
    }
    points := [{x:c[1],y:c[2]}]
    prev := points[1]
    peak := 0
    length := 0
    times := [0]
    speed := [0]
    accel := [0]
    dt := ms/plan.slots
    maxV := 0
    maxA := 0
    for i, pt in plan.points
    {
        length += Sqrt((pt.x-prev.x)**2+(pt.y-prev.y)**2)
        offset := ((pt.y-c[2])*dx-(pt.x-c[1])*dy)/distance
        peak := Max(peak,Abs(offset))
        points.Push(pt)
        times.Push(length)
        prev := pt
        ; Central differences across several slots reduce pixel-rounding spikes.
        j := Max(1,i-3)
        v := 1000*(length-times[j])/((i+1-j)*dt)
        speed.Push(v)
        a := 1000*(v-speed[j])/((i+1-j)*dt)
        accel.Push(a)
        maxV := Max(maxV,v)
        maxA := Max(maxA,Abs(a))
    }
    return {pts:points,ms:ms,peak:peak,length:length,distance:distance,coords:c,v:speed,a:accel,maxV:maxV,maxA:maxA
        , boundX:boundX,boundY:boundY,maxJump:plan.maxJump,terminalRefined:plan.terminalRefined
        , overshoot:result.overshoot, extent:result.extent, apex:result.apex, correctionStart:result.correctionStart, eligible:result.eligible, selected:result.selected, returnShape:result.returnShape}
}

LLARS_LabTransport(action)
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || !lab.valid)
        return
    SetTimer, LabTick, Off
    lab.playing := false
    if (action!="pause")
        lab.bendIndex := 0
    if (lab.wide && action!="pause")
    {
        lab.focus := 0
        GuiControl, LabWide:Choose, StudioFocus, 1
    }
    run := LLARS_StudioDisplayRun(lab)
    if (action="play" || action="restart")
    {
        if (action="restart" || lab.pos>=run.total)
            lab.pos := 0
        rate := run.example ? 0.25 : 1
        lab.origin := LLARS_NowMS()-lab.pos/rate
        lab.playing := true
        SetTimer, LabTick, 32
    }
    else if (action="seek")
        lab.pos := Round(run.total*LLARS_LabGet("LabTimeline")/1000.0)
    else if (action="all")
    {
        lab.pos := run.total
        if (run.bend)
        {
            GuiControl, Motion:ChooseString, LabView, % lab.overviewView
            lab.bendIndex := 0
            LLARS_StudioView(true)
            LLARS_LabNote("Showing all paths in " . lab.overviewView . ". Choose Target detail for a sampled path, or Return examples for all eight corrections.")
        }
    }
    LLARS_LabPaint()
}

LLARS_LabTick()
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || !lab.playing)
    {
        SetTimer, LabTick, Off
        return
    }
    run := LLARS_StudioDisplayRun(lab)
    rate := run.example ? 0.25 : 1
    lab.pos := Min(run.total, (LLARS_NowMS()-lab.origin)*rate)
    if (lab.pos>=run.total)
    {
        SetTimer, LabTick, Off
        lab.playing := false
    }
    LLARS_LabPaint()
}

LLARS_LabExpand()
{
    global LLARS_Lab, StudioFocus
    global WideMode, WideReach, WideCount, WideView, WideCompare, StudioWideAnalysis
    global WideStart, WideEnd, WideRange, WideX1, WideY1, WideX2, WideY2
    global WideTimeline, WideTime, WideStatus
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || !lab.valid || lab.wide)
        return
    area := LLARS_DpiWorkArea(lab.hwnd)
    area.w := area.fitW, area.h := area.fitH
    lab.w := area.w-44
    lab.wideHeight := area.h-70
    narrow := lab.w<1040
    lab.wideTopBase := narrow ? 124 : 72
    lab.wideFooterH := narrow ? 110 : 78
    lab.widePopupPaintPending := false
    lab.wideCustom := -1
    lab.wideTimeCaption := ""
    lab.wideBusy := true
    Gui, LabWide:New, +OwnerMotion +OwnDialogs +AlwaysOnTop -DPIScale +HwndwideHwnd, Movement Studio - Path preview
    lab.wideHwnd := wideHwnd
    lab.widePaintHook := LLARS_VisualAttachStudioPaint(wideHwnd)
    Gui, LabWide:Margin, 0, 0
    LLARS_VisualPrepare("LabWide")
    body := Max(6,Round(1152/A_ScreenDPI))
    small := Max(6,Round(1056/A_ScreenDPI))
    Gui, LabWide:Font, % LLARS_ThemeFont("s" . small . " Bold c17446A"), Segoe UI
    Gui, LabWide:Add, Text, x14 y7 w160 h21, Direction
    Gui, LabWide:Add, Text, x186 y7 w126 h21, Distance
    Gui, LabWide:Add, Text, x324 y7 w63 h21, Paths
    Gui, LabWide:Add, Text, x399 y7 w145 h21, View
    inspectX := narrow ? 14 : 556
    inspectY := narrow ? 62 : 7
    Gui, LabWide:Add, Text, % "x" . inspectX . " y" . inspectY . " w145 h21 hwndinspectLabel", Inspect
    Gui, LabWide:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
    Gui, LabWide:Add, DropDownList, x14 y28 w160 r5 vWideMode gWideEdit, Horizontal|Vertical|Diagonal|Random targets|Custom
    Gui, LabWide:Add, DropDownList, x186 y28 w126 r6 vWideReach gWideEdit, Full width|75 px|150 px|300 px|600 px|1200 px
    Gui, LabWide:Add, DropDownList, x324 y28 w63 r8 vWideCount gWideEdit, 10|11|12|13|14|15|16|17|18|19|20|21|22|23|24|25
    Gui, LabWide:Add, DropDownList, x399 y28 w145 r5 vWideView gWideEdit, Overlay|Side by side|Bend detail|Target detail|Return examples
    if (narrow)
    {
        inspectY := Max(inspectY,LLARS_StudioWideControlBottom(lab,["WideMode","WideReach","WideCount","WideView"])+8)
        GuiControl, LabWide:Move, %inspectLabel%, % "y" . inspectY
    }
    Gui, LabWide:Add, DropDownList, % "x" . inspectX . " y" . (inspectY+21) . " w145 r10 AltSubmit vStudioFocus gStudioDetail", All paths
    compareX := inspectX+157
    Gui, LabWide:Add, Checkbox, % "x" . compareX . " y" . (inspectY+23) . " w190 h25 vWideCompare gWideEdit", Compare to original
    Gui, LabWide:Add, Button, % "x" . (compareX+198) . " y" . (inspectY+19) . " w104 h33 vStudioWideAnalysis gStudioTools", Tools...

    ; Measure the native closed controls rather than estimating their
    ; heights from their requested row counts. Keep the canvas below them.
    lab.wideCombos := []
    for _, id in ["WideMode","WideReach","WideCount","WideView","StudioFocus"]
    {
        GuiControlGet, comboHwnd, LabWide:Hwnd, %id%
        if (comboHwnd)
            lab.wideCombos.Push(comboHwnd)
    }
    lab.wideTopBase := Max(lab.wideTopBase,LLARS_StudioWideControlBottom(lab,["WideMode","WideReach","WideCount","WideView","StudioFocus","WideCompare","StudioWideAnalysis"])+12)
    ; Custom endpoint controls occupy an extra row only in Custom mode.
    y := lab.wideTopBase
    Gui, LabWide:Add, Text, % "x14 y" . (y+5) . " w82 h24 Hidden vWideStart", Start X / Y
    Gui, LabWide:Add, Edit, % "x100 y" . y . " w58 h26 Center Hidden vWideX1 gWideEdit"
    Gui, LabWide:Add, Edit, % "x164 y" . y . " w58 h26 Center Hidden vWideY1 gWideEdit"
    Gui, LabWide:Add, Text, % "x236 y" . (y+5) . " w77 h24 Hidden vWideEnd", End X / Y
    Gui, LabWide:Add, Edit, % "x318 y" . y . " w58 h26 Center Hidden vWideX2 gWideEdit"
    Gui, LabWide:Add, Edit, % "x382 y" . y . " w58 h26 Center Hidden vWideY2 gWideEdit"
    Gui, LabWide:Font, % LLARS_ThemeFont("s" . small . " Norm c52667B"), Segoe UI
    Gui, LabWide:Add, Text, % "x454 y" . (y+5) . " w" . (lab.w-468) . " h24 Hidden vWideRange", Coordinates: 0-2400 px

    lab.wideCustomTop := Max(lab.wideTopBase+38,LLARS_StudioWideControlBottom(lab,["WideStart","WideEnd","WideRange","WideX1","WideY1","WideX2","WideY2"])+12)
    lab.h := lab.wideHeight-lab.wideTopBase-lab.wideFooterH
    Gui, LabWide:Add, Picture, % "x0 y" . lab.wideTopBase . " w" . lab.w . " h" . lab.h . " +0x04000000 hwndcanvas gStudioLegend"
    lab.big := canvas
    ; Keep the bitmap beneath sibling controls, including native list popups.
    DllCall("user32\SetWindowPos","Ptr",lab.big,"Ptr",1,"Int",0,"Int",0,"Int",0,"Int",0,"UInt",0x13)
    y := lab.wideHeight-lab.wideFooterH+8
    Gui, LabWide:Font, % LLARS_ThemeFont("s" . body . " Norm c203650"), Segoe UI
    Gui, LabWide:Add, Button, % "x14 y" . y . " w108 h33 gLabFresh", New paths
    Gui, LabWide:Add, Button, % "x130 y" . y . " w92 h33 gLabPlay", Play
    Gui, LabWide:Add, Button, % "x230 y" . y . " w92 h33 gLabPause", Pause
    Gui, LabWide:Add, Button, % "x330 y" . y . " w92 h33 gLabRestart", Restart
    Gui, LabWide:Add, Button, % "x430 y" . y . " w92 h33 gLabAll", Show all
    Gui, LabWide:Add, Button, % "x" . (lab.w-112) . " y" . y . " w98 h33 gLabReturn", Back
    trackX := narrow ? 14 : 534
    trackY := y+(narrow ? 36 : 3)
    trackW := narrow ? lab.w-154 : lab.w-790
    timeX := narrow ? lab.w-130 : lab.w-246
    Gui, LabWide:Add, Slider, % "x" . trackX . " y" . trackY . " w" . trackW . " h27 NoTicks Range0-1000 AltSubmit vWideTimeline gWideScrub", 1000
    Gui, LabWide:Font, % LLARS_ThemeFont("s" . small . " Norm c203650"), Segoe UI
    Gui, LabWide:Add, Text, % "x" . timeX . " y" . (trackY+5) . " w116 h23 Center vWideTime", 0.0 / 0.0 s
    Gui, LabWide:Add, Text, % "x14 y" . (lab.wideHeight-29) . " w" . (lab.w-28) . " h25 vWideStatus", % lab.note
    lab.wide := true
    lab.wideBusy := false
    LLARS_StudioWideSync(lab)
    LLARS_StudioWideFocus(lab)
    Gui, Motion:+Disabled
    LLARS_VisualStyleControls(wideHwnd)
    Gui, LabWide:Show, % "x" . (area.x+12) . " y" . (area.y+10) . " w" . lab.w . " h" . lab.wideHeight, Movement Studio - Path preview
    LLARS_VisualFinish("LabWide")
    if (!lab.widePaintHook)
        SetTimer, LabWideFirstPaint, -120
    WinActivate, % "ahk_id " . wideHwnd
    LLARS_LabPaint()
}

LLARS_StudioWideControlBottom(lab,ids)
{
    return LLARS_StudioControlBottom("LabWide",lab.wideHwnd,ids)
}
LLARS_StudioControlBottom(guiName,parent,ids)
{
    bottom := 0
    for _, id in ids
    {
        GuiControlGet, hwnd, %guiName%:Hwnd, %id%
        VarSetCapacity(bounds,16,0)
        if (hwnd && DllCall("user32\GetWindowRect","Ptr",hwnd,"Ptr",&bounds))
        {
            DllCall("user32\MapWindowPoints","Ptr",0,"Ptr",parent,"Ptr",&bounds,"UInt",2)
            bottom := Max(bottom,NumGet(bounds,12,"Int"))
        }
    }
    return bottom
}
LLARS_StudioDropdownOpen(lab)
{
    combos := lab.wide ? lab.wideCombos : lab.mainCombos
    if !IsObject(combos)
        return false
    for _, hwnd in combos
        if (DllCall("user32\IsWindow","Ptr",hwnd) && DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x157,"Ptr",0,"Ptr",0,"Ptr"))
            return true
    return false
}

; The Motion GUI remains the single source for every test parameter.
; Programmatic synchronization never creates new seeds or writes settings.
LLARS_StudioWideSync(lab)
{
    if (!lab.wide)
        return
    lab.wideBusy := true
    for _, pair in [["WideMode","LabMode"],["WideReach","LabReach"],["WideCount","LabCount"],["WideView","LabView"]]
    {
        value := LLARS_LabGet(pair[2])
        GuiControl, LabWide:ChooseString, % pair[1], %value%
    }
    GuiControl, LabWide:, WideCompare, % LLARS_LabGet("LabCompare")
    for _, pair in [["WideX1","LabX1"],["WideY1","LabY1"],["WideX2","LabX2"],["WideY2","LabY2"]]
    {
        value := LLARS_LabGet(pair[2])
        GuiControlGet, shown, LabWide:, % pair[1]
        if (shown!=value)
            GuiControl, LabWide:, % pair[1], %value%
    }
    mode := LLARS_LabGet("LabMode")
    custom := mode="Custom"
    cmd := (custom || mode="Random targets") ? "Disable" : "Enable"
    GuiControl, LabWide:%cmd%, WideReach
    if (lab.wideCustom!=custom)
    {
        lab.wideCustom := custom
        top := custom ? lab.wideCustomTop : lab.wideTopBase
        lab.h := lab.wideHeight-top-lab.wideFooterH
        GuiControl, LabWide:Move, % lab.big, % "y" . top . " h" . lab.h
        cmd := custom ? "Show" : "Hide"
        for _, id in ["WideStart","WideEnd","WideRange","WideX1","WideY1","WideX2","WideY2"]
            GuiControl, LabWide:%cmd%, %id%
    }
    lab.wideBusy := false
}

LLARS_StudioWideFocus(lab)
{
    if (!lab.wide || !lab.valid)
        return
    lab.wideBusy := true
    run := LLARS_StudioDisplayRun(lab)
    count := run.rows.Length()
    lab.focus := run.bend ? lab.bendIndex : Min(lab.focus,count)
    choices := run.bend ? "|Follow playback" : "|All paths"
    Loop, %count%
        choices .= run.example ? "|" . A_Index . ". " . LLARS_OvershootShapeName(A_Index) : "|Path " . A_Index
    GuiControl, LabWide:, StudioFocus, %choices%
    GuiControl, LabWide:Choose, StudioFocus, % lab.focus+1
    GuiControl, LabWide:Enable, StudioFocus
    lab.wideBusy := false
}

LLARS_StudioWideChange(id)
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || !lab.wide || lab.wideBusy)
        return
    static dropdowns := {"WideMode":"LabMode","WideReach":"LabReach","WideCount":"LabCount","WideView":"LabView"}
    static values := {"WideCompare":"LabCompare","WideX1":"LabX1","WideY1":"LabY1","WideX2":"LabX2","WideY2":"LabY2"}
    GuiControlGet, value, LabWide:, %id%
    if (dropdowns.HasKey(id))
    {
        mainId := dropdowns[id]
        GuiControl, Motion:ChooseString, %mainId%, %value%
    }
    else if (values.HasKey(id))
    {
        mainId := values[id]
        GuiControl, Motion:, %mainId%, %value%
    }
    else
        return
    if (id="WideView")
    {
        LLARS_StudioView()
        return
    }
    if (id="WideMode")
        LLARS_StudioWideSync(lab)
    LLARS_LabChange(mainId)
}

LLARS_StudioWideSeek()
{
    global LLARS_Lab
    Critical
    if (!IsObject(LLARS_Lab) || !LLARS_Lab.wide || !LLARS_Lab.valid || LLARS_Lab.wideBusy)
        return
    GuiControlGet, position, LabWide:, WideTimeline
    GuiControl, Motion:, LabTimeline, %position%
    LLARS_LabTransport("seek")
}

; Prepare device coordinates once per canvas size. Keep the original samples
; available for timing, statistics, comparison and lossless replay.
LLARS_LabProject(sample, test, index, w, h, drift, focus)
{
    key := w . "/" . h . "/" . drift . "/" . focus
    if (sample.size = key)
        return
    sample.size := key
    c := sample.coords
    horizontal := test.mode="Horizontal"
    vertical := test.mode="Vertical"
    count := focus ? 1 : test.count
    pos := focus ? 1 : index
    if (horizontal || vertical)
    {
        lane := (vertical ? w-24 : h-24)/count
        sample.radius := Max(2,Min(9,Floor((lane-3)/2)))
        perp := Min(1.0, Max(1,lane-3)/(2*Max(1,drift)))
        sx := vertical ? perp : (w-36)/(sample.distance+18)
        sy := vertical ? (h-36)/(sample.distance+18) : perp
        ox := (vertical ? 12+lane*(pos-0.5) : 18)-c[1]*sx
        oy := (vertical ? 18 : 12+lane*(pos-0.5))-c[2]*sy
    }
    else
    {
        ; Each path gets a tile. Match the tile across tests at the same scale.
        cols := Min(count,Max(1,Round(Sqrt(count*w/(h*1.35)))))
        rows := Ceil(count/cols)
        cw := w/cols
        ch := h/rows
        dx := Abs(c[3]-c[1])
        dy := Abs(c[4]-c[2])
        sample.radius := Max(2,Min(9,Floor(Min(cw,ch)/10)))
        pad := 2*sample.radius+5
        scale := Min((cw-pad)/Max(1,dx+2*drift),(ch-pad)/Max(1,dy+2*drift))
        sx := scale
        sy := scale
        ox := (Mod(pos-1,cols)+0.5)*cw-(c[1]+c[3])*sx/2
        oy := (Floor((pos-1)/cols)+0.5)*ch-(c[2]+c[4])*sy/2

    }
    sample.SetCapacity("xy",sample.pts.Length()*8)
    ptr := sample.GetAddress("xy")
    for i, pt in sample.pts
    {
        NumPut(Round(ox+pt.x*sx),ptr+0,(i-1)*8,"Int")
        NumPut(Round(oy+pt.y*sy),ptr+0,(i-1)*8+4,"Int")
    }
}

LLARS_LabPen(dc,color,width)
{
    pen := DllCall("gdi32\CreatePen","Int",0,"Int",width,"UInt",color,"Ptr")
    return {pen:pen,old:DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",pen,"Ptr")}
}

LLARS_LabOff(dc,p)
{
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",p.old)
    DllCall("gdi32\DeleteObject","Ptr",p.pen)
}

LLARS_LabLine(dc,x1,y1,x2,y2)
{
    DllCall("gdi32\MoveToEx","Ptr",dc,"Int",x1,"Int",y1,"Ptr",0)
    DllCall("gdi32\LineTo","Ptr",dc,"Int",x2,"Int",y2)
}

LLARS_LabText(dc,x,y,txt)
{
    DllCall("gdi32\TextOutW","Ptr",dc,"Int",x,"Int",y,"WStr",txt,"Int",StrLen(txt))
}

; Measure the selected font, in the actual pixel coordinates of the bitmap.
LLARS_StudioTextWidth(dc,txt)
{
    VarSetCapacity(size,8,0)
    if DllCall("gdi32\GetTextExtentPoint32W","Ptr",dc,"WStr",txt,"Int",StrLen(txt),"Ptr",&size)
        return NumGet(size,0,"Int")
    return StrLen(txt)*10
}

LLARS_LabDraw(dc,lab,w,h)
{
    run := LLARS_StudioDisplayRun(lab)
    layers := run.layers
    nTests := layers.Length()
    lab.keyHeight := w/nTests<242 ? 75 : 59
    titleH := lab.keyHeight+33
    lab.graphRects := []
    lab.exampleRects := []
    charts := lab.charts && h-titleH>=(run.example ? 330 : 210) && (lab.graphKeys[1]!="off" || lab.graphKeys[2]!="off")
    if (lab.charts && !charts && !lab.wide && !lab.graphTooSmall)
    {
        lab.graphTooSmall := true
        LLARS_LabNote("The preview is too short for readable graphs. Use Expand preview.")
    }
    else if (charts || !lab.charts)
        lab.graphTooSmall := false
    gridH := h-titleH-(charts ? (lab.wide ? Min(184,Floor((h-titleH)*0.48)) : Min(150,Max(105,Floor((h-titleH)*0.30)))) : 0)
    split := run.split && !lab.solo
    panel := split ? Floor(w/nTests) : w
    brush := DllCall("gdi32\CreateSolidBrush","UInt",0x311D10,"Ptr")
    VarSetCapacity(rect,16,0)
    NumPut(w,rect,8,"Int")
    NumPut(h,rect,12,"Int")
    DllCall("FillRect","Ptr",dc,"Ptr",&rect,"Ptr",brush)
    DllCall("gdi32\DeleteObject","Ptr",brush)
    font := DllCall("gdi32\CreateFontW","Int",lab.wide && w/nTests>185 ? -18 : -16,"Int",0,"Int",0,"Int",0,"Int",500
        ,"UInt",0,"UInt",0,"UInt",0,"UInt",1,"UInt",0,"UInt",0,"UInt",5,"UInt",0,"WStr","Segoe UI","Ptr")
    oldFont := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr")
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",1)
    focus := lab.wide ? lab.focus : 0
    for i, row in run.rows
    {
        active := i
        if (lab.pos < row.start+row.ms)
            break
    }
    if (focus)
        active := focus
    if (run.bend && lab.bendIndex)
        active := lab.bendIndex
    if (lab.solo && !focus && !run.bend)
        active := Min(active,layers[lab.solo].count)
    lab.active := active
    if (run.bend)
        focus := active
    current := run.rows[active]
    elapsed := Min(current.ms,Max(0,lab.pos-current.start))
    LLARS_StudioKey(dc,lab,w,focus)
    if (run.example)
    {
        LLARS_StudioDrawExamples(dc,lab,run,w,titleH,gridH,active,elapsed)
        DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldFont)
        DllCall("gdi32\DeleteObject","Ptr",font)
        if (charts)
            LLARS_StudioDrawGraphs(dc,lab,w,h,titleH+gridH,active,current,elapsed)
        return
    }
    if (run.bend && !run.targetDetail)
    {
        limit := Max(1,Ceil(run.drift))
        LLARS_StudioBendGrid(dc,w,gridH,titleH,limit)
    }
    grid := LLARS_LabPen(dc,0x503424,1)
    LLARS_LabLine(dc,0,titleH,w,titleH)
    LLARS_LabLine(dc,0,titleH+gridH,w,titleH+gridH)
    if (!focus)
    {
        for k, test in layers
        {
            if (lab.solo && lab.solo!=k)
                continue
            if (!split && !lab.solo && k>1)
                break
            if (test.mode="Horizontal" || test.mode="Vertical")
                continue
            cols := Min(test.count,Max(1,Round(Sqrt(test.count*panel/(gridH*1.35)))))
            nRows := Ceil(test.count/cols)
            cw := panel/cols
            ch := gridH/nRows
            shift := split ? (k-1)*panel : 0
            Loop, % cols-1
                LLARS_LabLine(dc,shift+Round(cw*A_Index),titleH,shift+Round(cw*A_Index),titleH+gridH)
            Loop, % nRows-1
                LLARS_LabLine(dc,shift,titleH+Round(ch*A_Index),shift+panel,titleH+Round(ch*A_Index))
            if (lab.wide && cw>=85 && ch>=56)
            {
                DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xB69A80)
                Loop, % test.count
                    LLARS_LabText(dc,shift+4+Floor(Mod(A_Index-1,cols)*cw),titleH+2+Floor(Floor((A_Index-1)/cols)*ch),A_Index)
            }
        }
    }
    if (split)
    {
        Loop, % nTests-1
            LLARS_LabLine(dc,A_Index*panel,titleH,A_Index*panel,titleH+gridH)
    }
    LLARS_LabOff(dc,grid)
    targetScale := 0
    if (run.targetDetail)
    {
        extents := LLARS_StudioCorrectionExtents(layers,lab.solo)
        targetScale := Max(0.1,Min(LLARS_StudioTargetScale(panel,gridH),(panel-24)/(2*(extents.reach+3)),(gridH-54)/(2*(extents.side+2))))
    }
    ; Layer wider references underneath Current without displacing the data.
    Loop, %nTests%
    {
        k := nTests+1-A_Index
        test := layers[k]
        if (lab.solo && k!=lab.solo)
            continue
        thickness := (lab.wide || focus) ? 3 : (gridH/test.count<9 ? 1 : 2)
        if (!split && !lab.solo && k>1)
            thickness += (k=nTests ? 3 : 1)
        pen := LLARS_LabPen(dc,test.color,thickness)
        left := split ? (k-1)*panel : 0
        savedDC := DllCall("gdi32\SaveDC","Ptr",dc)
        DllCall("gdi32\SetViewportOrgEx","Ptr",dc,"Int",left,"Int",titleH,"Ptr",0)
        if (savedDC)
            DllCall("gdi32\IntersectClipRect","Ptr",dc,"Int",0,"Int",0,"Int",panel,"Int",gridH)
        shown := focus ? (focus<=test.count ? 1 : 0) : Min(active,test.count)
        Loop, %shown%
        {
            i := focus ? focus : A_Index
            sample := test.paths[i]
            if (run.targetDetail)
            {
                LLARS_StudioTargetProject(sample,panel,gridH,targetScale)
                LLARS_StudioTargetGrid(dc,panel,gridH,targetScale)
            }
            else if (run.bend)
                LLARS_StudioBendProject(sample,panel,gridH,limit)
            else
                LLARS_LabProject(sample,test,i,panel,gridH,run.drift,focus)
            n := i<active ? sample.pts.Length() : 1+Floor((sample.pts.Length()-1)*Min(1,elapsed/sample.ms))
            addr := sample.GetAddress("xy")
            if (n>1)
                DllCall("gdi32\Polyline","Ptr",dc,"Ptr",addr,"Int",n)
            if (run.targetDetail && sample.correctionStart && n>sample.correctionStart)
            {
                returnPen := LLARS_LabPen(dc,0x62DBFF,3)
                DllCall("gdi32\Polyline","Ptr",dc,"Ptr",addr+(sample.correctionStart-1)*8,"Int",n-sample.correctionStart+1)
                LLARS_LabOff(dc,returnPen)
            }
            if (split || lab.solo || k=1)
            {
                radius := lab.wide ? sample.radius : Min(7,sample.radius)
                x0 := NumGet(addr+0,0,"Int")
                y0 := NumGet(addr+0,4,"Int")
                LLARS_StudioPoint(dc,x0,y0,radius,false)
                if (n=sample.pts.Length())
                {
                    xe := NumGet(addr+0,(n-1)*8,"Int")
                    ye := NumGet(addr+0,(n-1)*8+4,"Int")
                    LLARS_StudioPoint(dc,xe,ye,radius,true)
                }
            }
            if (sample.apex && n>=sample.apex)
            {
                ax := NumGet(addr+0,(sample.apex-1)*8,"Int")
                ay := NumGet(addr+0,(sample.apex-1)*8+4,"Int")
                LLARS_StudioReturnMarker(dc,ax,ay)
            }
            if (i=active && n<sample.pts.Length())
            {
                x := NumGet(addr+0,(n-1)*8,"Int")
                y := NumGet(addr+0,(n-1)*8+4,"Int")
                DllCall("gdi32\Ellipse","Ptr",dc,"Int",x-3,"Int",y-3,"Int",x+4,"Int",y+4)
            }
        }
        if (savedDC)
            DllCall("gdi32\RestoreDC","Ptr",dc,"Int",savedDC)
        else
            DllCall("gdi32\SetViewportOrgEx","Ptr",dc,"Int",0,"Int",0,"Ptr",0)
        LLARS_LabOff(dc,pen)
    }
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldFont)
    DllCall("gdi32\DeleteObject","Ptr",font)
    if (charts)
        LLARS_StudioDrawGraphs(dc,lab,w,h,titleH+gridH,active,current,elapsed)
}

LLARS_StudioCorrectionExtents(layers,solo)
{
    ; Fit all correction arcs using the same pixel scale, including wide turns.
    reachFit := 12, sideFit := 10
    for k,test in layers
    {
        if (solo && k!=solo)
            continue
        for _,sample in test.paths
        {
            if (!sample.correctionStart)
                continue
            c := sample.coords
            ux := (c[3]-c[1])/sample.distance, uy := (c[4]-c[2])/sample.distance
            Loop, % sample.pts.Length()-sample.correctionStart+1
            {
                pt := sample.pts[sample.correctionStart+A_Index-1]
                dx := pt.x-c[3], dy := pt.y-c[4]
                reachFit := Max(reachFit,Abs(dx*ux+dy*uy))
                sideFit := Max(sideFit,Abs(dy*ux-dx*uy))
            }
        }
    }
    return {reach:reachFit,side:sideFit}
}

LLARS_StudioExampleLayout(w,h,families,profiles,reach,side)
{
    ; Pick the layout that provides the largest common pixel scale without hiding tiles.
    best := "", bestScale := -1
    for _,cols in [4,2]
    {
        rows := Ceil(families/cols)
        cellW := Floor(w/cols), cellH := Floor(h/rows)
        plotW := Floor(cellW/profiles)-10, plotH := cellH-37
        if (plotW<24 || plotH<24)
            continue
        scale := Min((plotW-12)/(2*(reach+2)),(plotH-10)/(2*(side+2)))
        if (scale>bestScale)
            best := {cols:cols,rows:rows,scale:scale}, bestScale := scale
    }
    return IsObject(best) ? best : {cols:4,rows:Ceil(families/4),scale:0.1}
}

LLARS_StudioDrawExamples(dc,lab,run,w,top,h,active,elapsed)
{
    layers := run.layers
    profiles := lab.solo ? 1 : layers.Length()
    families := run.rows.Length()
    extents := LLARS_StudioCorrectionExtents(layers,lab.solo)
    layout := LLARS_StudioExampleLayout(w,h,families,profiles,extents.reach,extents.side)
    cols := layout.cols, rows := layout.rows, scale := layout.scale
    smallFont := DllCall("gdi32\CreateFontW","Int",-13,"Int",0,"Int",0,"Int",0,"Int",500
        ,"UInt",0,"UInt",0,"UInt",0,"UInt",1,"UInt",0,"UInt",0,"UInt",5,"UInt",0,"WStr","Segoe UI","Ptr")
    oldFont := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",smallFont,"Ptr")
    Loop, %families%
    {
        i := A_Index
        col := Mod(i-1,cols), row := Floor((i-1)/cols)
        x := Floor(col*w/cols), y := top+Floor(row*h/rows)
        cellW := Floor((col+1)*w/cols)-x
        cellH := Floor((row+1)*h/rows)-Floor(row*h/rows)
        lab.exampleRects.Push({x:x,y:y,w:cellW,h:cellH,path:i})
        border := LLARS_LabPen(dc,i=active ? layers[1].color : 0x503424,i=active ? 2 : 1)
        LLARS_LabLine(dc,x+1,y+1,x+cellW-1,y+1)
        LLARS_LabLine(dc,x+cellW-1,y+1,x+cellW-1,y+cellH-1)
        LLARS_LabLine(dc,x+cellW-1,y+cellH-1,x+1,y+cellH-1)
        LLARS_LabLine(dc,x+1,y+cellH-1,x+1,y+1)
        LLARS_LabOff(dc,border)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",i=active ? layers[1].color : 0xF7E9DF)
        caption := "#" . i . "  " . LLARS_OvershootShapeName(i)
        LLARS_LabText(dc,x+7,y+4,caption)
        panel := 0
        for k,test in layers
        {
            if (lab.solo && k!=lab.solo)
                continue
            panel++
            sample := test.paths[i]
            left := x+Floor((panel-1)*cellW/profiles)
            right := x+Floor(panel*cellW/profiles)
            if (panel>1)
            {
                divider := LLARS_LabPen(dc,0x503424,1)
                LLARS_LabLine(dc,left,y+21,left,y+cellH-2)
                LLARS_LabOff(dc,divider)
            }
            status := sample.overshoot ? "+" . Round(sample.extent,1) . " px" : (test.exampleChance=0 ? "Off" : "Skipped")
            summary := (k=1 ? "C  " : "O  ") . status
            if (LLARS_StudioTextWidth(dc,summary . "  " . sample.ms . "ms")<=right-left-10)
                summary .= "  " . sample.ms . "ms"
            DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",test.color)
            LLARS_LabText(dc,left+5,y+cellH-16,summary)
            pw := right-left-10, ph := cellH-37
            if (pw<24 || ph<24)
                continue
            saved := DllCall("gdi32\SaveDC","Ptr",dc,"Int")
            if !saved
                continue
            DllCall("gdi32\SetViewportOrgEx","Ptr",dc,"Int",left+5,"Int",y+20,"Ptr",0)
            DllCall("gdi32\IntersectClipRect","Ptr",dc,"Int",0,"Int",0,"Int",pw,"Int",ph)
            cx := Round(pw/2), cy := Round(ph/2)
            guide := LLARS_LabPen(dc,0x503424,1)
            LLARS_LabLine(dc,0,cy,pw,cy)
            LLARS_LabLine(dc,cx,0,cx,ph)
            LLARS_LabOff(dc,guide)
            LLARS_StudioTargetProject(sample,pw,ph,scale)
            n := i=active ? 1+Floor((sample.pts.Length()-1)*Min(1,elapsed/sample.ms)) : sample.pts.Length()
            addr := sample.GetAddress("xy")
            approach := LLARS_LabPen(dc,test.color,2)
            if (n>1)
                DllCall("gdi32\Polyline","Ptr",dc,"Ptr",addr,"Int",n)
            LLARS_LabOff(dc,approach)
            if (sample.correctionStart && n>sample.correctionStart)
            {
                correction := LLARS_LabPen(dc,0x62DBFF,2)
                DllCall("gdi32\Polyline","Ptr",dc,"Ptr",addr+(sample.correctionStart-1)*8,"Int",n-sample.correctionStart+1)
                LLARS_LabOff(dc,correction)
            }
            if (sample.apex && n>=sample.apex)
            {
                ax := NumGet(addr+0,(sample.apex-1)*8,"Int"), ay := NumGet(addr+0,(sample.apex-1)*8+4,"Int")
                LLARS_StudioReturnMarker(dc,ax,ay)
            }
            LLARS_StudioPoint(dc,cx,cy,4,true)
            if (i=active && n<sample.pts.Length())
            {
                px := NumGet(addr+0,(n-1)*8,"Int"), py := NumGet(addr+0,(n-1)*8+4,"Int")
                cursorPen := LLARS_LabPen(dc,0xF7E9DF,2)
                LLARS_LabLine(dc,px-3,py,px+4,py)
                LLARS_LabLine(dc,px,py-3,px,py+4)
                LLARS_LabOff(dc,cursorPen)
            }
            if (ph>=48)
            {
                ruler := LLARS_LabPen(dc,0xC6AB96,1)
                rulerX := 5+Round(10*scale)
                LLARS_LabLine(dc,5,ph-5,rulerX,ph-5)
                LLARS_LabLine(dc,5,ph-8,5,ph-3)
                LLARS_LabLine(dc,rulerX,ph-8,rulerX,ph-3)
                LLARS_LabOff(dc,ruler)
                DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xF7E9DF)
                if (rulerX+45<pw)
                    LLARS_LabText(dc,rulerX+5,ph-16,"10 px")
            }
            DllCall("gdi32\RestoreDC","Ptr",dc,"Int",saved)
        }
    }
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldFont)
    DllCall("gdi32\DeleteObject","Ptr",smallFont)
}

LLARS_LabPaint()
{
    global LLARS_Lab
    lab := LLARS_Lab
    LLARS_StudioPlaybackCaption()
    if (!IsObject(lab) || !lab.valid)
        return
    ; Never replace the preview bitmap under a native open combo list.
    ; The existing hover timer completes any pending paint after it closes.
    if LLARS_StudioDropdownOpen(lab)
    {
        if (lab.wide)
            lab.widePopupPaintPending := true
        else
            lab.mainPopupPaintPending := true
        return
    }
    lab.widePopupPaintPending := false
    lab.mainPopupPaintPending := false
    w := lab.wide ? lab.w : lab.plotW
    h := lab.wide ? lab.h : lab.canvasH
    screen := DllCall("GetDC","Ptr",0,"Ptr")
    dc := DllCall("gdi32\CreateCompatibleDC","Ptr",screen,"Ptr")
    bmp := DllCall("gdi32\CreateCompatibleBitmap","Ptr",screen,"Int",w,"Int",h,"Ptr")
    DllCall("ReleaseDC","Ptr",0,"Ptr",screen)
    if (dc && bmp)
    {
        old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",bmp,"Ptr")
        LLARS_LabDraw(dc,lab,w,h)
        DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        if (lab.wide)
            GuiControl, LabWide:, % lab.big, % "HBITMAP:*" . bmp
        else
            GuiControl, Motion:, % lab.canvas, % "HBITMAP:*" . bmp
        run := LLARS_StudioDisplayRun(lab)
        timelinePos := Round(1000*lab.pos/run.total)
        GuiControl, Motion:, LabTimeline, %timelinePos%
        if (lab.wide)
            GuiControl, LabWide:, WideTimeline, %timelinePos%
        ; Reflect synchronized playback time, including while scrubbing.
        timeCaption := Format("{:.1f} / {:.1f} s",lab.pos/1000.0,run.total/1000.0)
        if (lab.timeCaption != timeCaption)
        {
            GuiControl, Motion:, LabTime, %timeCaption%
            lab.timeCaption := timeCaption
        }
        if (lab.wide && lab.wideTimeCaption!=timeCaption)
        {
            GuiControl, LabWide:, WideTime, %timeCaption%
            lab.wideTimeCaption := timeCaption
        }
    }
    else
        LLARS_LabNote("Could not allocate the preview bitmap. Close and reopen Movement Studio.")
    if (bmp)
        DllCall("gdi32\DeleteObject","Ptr",bmp)
    if (dc)
        DllCall("gdi32\DeleteDC","Ptr",dc)
}

LLARS_StudioExplain()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (!IsObject(lab) || lab.wide || !WinActive("ahk_id " . lab.hwnd))
        return
    CoordMode, Mouse, Client
    MouseGetPos, mx, my, hoveredWindow
    if (hoveredWindow != lab.hwnd)
        return
    if (mx<20 || mx>382)
        return
    i := 0
    for field, rowY in lab.rowY
    {
        if (my>=rowY-2 && my<rowY+lab.pitch-2)
        {
            i := field
            break
        }
    }
    if (!i || lab.hover=i)
        return
    LLARS_StudioHint(i)
}

; A named test stores data only. Rebuild its paths using its own sequence
; and measured reach, even when the primary display changes.
LLARS_StudioRecord(p,s)
{
    raw := LLARS_MotionEncode(p) . "|" . s.mode . "|" . s.count . "|" . s.reach . "|" . s.pixels . "|" . s.seed
        . "|" . s.coords[1] . "|" . s.coords[2] . "|" . s.coords[3] . "|" . s.coords[4]
    return raw . (s.simW ? "|" . s.simW . "|" . s.simH : "")
}

LLARS_StudioRead(raw)
{
    part := StrSplit(raw,"|")
    if ((part.Length()!=10 && part.Length()!=12) || !RegExMatch(part[2],"^(Horizontal|Vertical|Diagonal|Random targets|Custom)$"))
        return ""
    if (!RegExMatch(part[3],"^(1[0-9]|2[0-5])$") || !RegExMatch(part[4],"^(Full width|(75|150|300|600|1200) px)$"))
        return ""
    if (!RegExMatch(part[5],"^[0-9]{2,4}$") || part[5]<75 || part[5]>2400 || !RegExMatch(part[6],"^[1-9][0-9]{0,9}$") || part[6]>1000000000)
        return ""
    if (part[4]!="Full width" && part[4]!=(part[5] . " px"))
        return ""
    coords := []
    Loop, 4
    {
        n := part[A_Index+6]
        if (!RegExMatch(n,"^[0-9]{1,4}$") || n>2400)
            return ""
        coords.Push(n+0)
    }
    d := Sqrt((coords[3]-coords[1])**2+(coords[4]-coords[2])**2)
    p := LLARS_MotionDecode(part[1],problem)
    if (!IsObject(p) || d<3 || d>2400)
        return ""
    simW := 0
    simH := 0
    if (part.Length()=12)
    {
        if (!RegExMatch(part[11],"^[0-9]{3,4}$") || !RegExMatch(part[12],"^[0-9]{3,4}$") || part[11]<320 || part[11]>2400 || part[12]<320 || part[12]>2400)
            return ""
        simW := part[11]+0
        simH := part[12]+0
    }
    return {settings:p,mode:part[2],count:part[3]+0,reach:part[4],pixels:part[5]+0,seed:part[6]+0,coords:coords,simW:simW,simH:simH}
}

LLARS_StudioList(selected := "")
{
    global LLARS_Lab
    lab := LLARS_Lab
    pick := 0
    lab.tests := []
    ErrorLevel := 0
    section := LLARS_ConfigReadSection(lab.file,"NaturalClick Tests","")
    Loop, Parse, section, `n, `r
    {
        pos := InStr(A_LoopField,"=")
        if (!pos)
            continue
        name := Trim(SubStr(A_LoopField,1,pos-1))
        if (!LLARS_LabNameOK(name) || StrLen(name)>16)
            continue
        s := LLARS_StudioRead(SubStr(A_LoopField,pos+1))
        if !IsObject(s)
            continue
        s.name := name
        lab.tests.Push(s)
        if (selected=name)
            pick := lab.tests.Length()
    }
    lab.selectedTest := pick ? lab.tests[pick].name : ""
    GuiControl, Motion:, StudioSaved, % "Saved tests (" . lab.tests.Length() . ")"
}

LLARS_StudioFind(name)
{
    global LLARS_Lab
    for _, s in LLARS_Lab.tests
        if (s.name=name)
            return s
    return ""
}

LLARS_StudioColor(index)
{
    colors := [0xFF9BD2,0x4AEAFF,0xFFAB6A,0x7870FF]
    return colors[index]
}

LLARS_StudioSave()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (!lab.valid)
        LLARS_LabGenerate()
    if (!lab.valid)
        return LLARS_LabNote("Enter valid settings before saving a test.")
    if (lab.tests.Length()>=80)
        return LLARS_LabNote("You have 80 saved tests. Delete an older one under Saved tests to make room.")
    LLARS_LabTransport("pause")
    id := 1
    while IsObject(LLARS_StudioFind("Test " . id))
        id++
    suggested := "Test " . id
    Gui, Motion:+OwnDialogs
    InputBox, name, Save NaturalClick test, Name the sampled test (up to 16 characters).,, 460, 158,,,,, %suggested%
    if ErrorLevel
        return
    name := Trim(name)
    if (name="Select test" || !LLARS_LabNameOK(name) || StrLen(name)>16 || IsObject(LLARS_StudioFind(name)) || name="Current" || name="Original" || name="LLARS Original")
        return LLARS_LabNote("Choose a unique name up to 16 characters. Start with a letter or digit.")
    raw := LLARS_StudioRecord(lab.live.settings,lab.spec)
    if !IsObject(LLARS_StudioRead(raw))
        return LLARS_LabNote("Unable to save this test. Check the selected distance and coordinates.")
    if !LLARS_LabWrite("NaturalClick Tests",name,raw)
        return
    LLARS_StudioList(name)
    if !IsObject(LLARS_StudioFind(name))
        return LLARS_LabNote("Could not reload this test from shared settings. Check the configuration file.")
    if (lab.kept.Length()>=4)
        return LLARS_LabNote("Saved " . name . ". Choose it under Saved tests to include it in the comparison.")
    copy := lab.live.Clone()
    copy.name := name
    copy.color := LLARS_StudioColor(lab.kept.Length()+1)
    lab.kept.Push(copy)
    LLARS_StudioCompose()
    LLARS_LabNote("Saved " . name . ". Move a slider to compare, or reload it from Saved tests.")
}

LLARS_StudioLoad(name)
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    s := LLARS_StudioFind(name)
    if !IsObject(s)
        return LLARS_LabNote("Save a test first, then select its name to recall it.")
    lab.selectedTest := s.name
    lab.busy := true
    lab.seed := s.seed
    lab.simW := s.simW
    lab.simH := s.simH
    lab.fixedWidth := s.reach="Full width" ? s.pixels : 0
    GuiControl, Motion:ChooseString, LabMode, % s.mode
    GuiControl, Motion:ChooseString, LabCount, % s.count
    GuiControl, Motion:ChooseString, LabReach, % s.reach
    for i,id in ["LabX1","LabY1","LabX2","LabY2"]
        GuiControl, Motion:, %id%, % s.coords[i]
    GuiControl, Motion:Choose, LabProfiles, 1
    lab.editProfile := "Active settings"
    LLARS_LabSet(s.settings, "Loaded " . s.name . " for preview. Apply to Scripts makes it active.")
}

LLARS_StudioManage()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (!lab.tests.Length())
        return LLARS_LabNote("No saved tests yet. Choose Save test to keep your first result.")
    LLARS_LabTransport("pause")
    Gui, StudioTests:New, +OwnerMotion +OwnDialogs +AlwaysOnTop -DPIScale, Movement Studio - Saved tests
    LLARS_VisualPrepare("StudioTests")
    Gui, StudioTests:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualBanner("StudioTests",860,73)
    Gui, StudioTests:Font, % LLARS_ThemeFont("s" . Max(8,Round(1440/A_ScreenDPI)) . " Bold cFFFFFF"), Segoe UI
    Gui, StudioTests:Add, Text, x12 y8 w836 h28 Center BackgroundTrans, LLARS
    Gui, StudioTests:Font, % LLARS_ThemeFont("s" . Max(7,Round(1056/A_ScreenDPI)) . " Bold cDCE7F4"), Segoe UI
    Gui, StudioTests:Add, Text, x12 y39 w836 h25 Center BackgroundTrans, Saved tests
    Gui, StudioTests:Font, % LLARS_ThemeFont("s" . Max(6,Round(1152/A_ScreenDPI)) . " Norm c183D60"), Segoe UI
    Gui, StudioTests:Add, Text, x18 y84 w824 h45, Select a test to load its settings. Check up to four tests to display with your current preview.
    Gui, StudioTests:Add, ListView, x18 y131 w824 h288 Checked Grid -Multi NoSortHdr hwndtestsList gStudioTestList, Name|Direction|Paths|Distance|Speed|Short bend|Long bend|Curvature
    lab.testsListHwnd := testsList
    Gui, StudioTests:Default
    for _, s in lab.tests
    {
        checked := ""
        for _, kept in lab.kept
            if (s.name=kept.name)
                checked := "Check"
        p := s.settings
        reach := s.mode="Custom" ? "Custom" : (s.mode="Random targets" ? "Varies" : s.pixels . " px")
        row := LV_Add(checked,s.name,s.mode,s.count,reach,p.speed . "%",p.bend . "%",p.longArc . "%",p.curve . "%")
        if (s.name=lab.selectedTest)
            LV_Modify(row,"Select Focus Vis")
    }
    for i,w in [166,137,60,88,72,96,94,87]
        LV_ModifyCol(i,w)
    Gui, StudioTests:Font, % LLARS_ThemeFont("s" . Max(6,Round(1056/A_ScreenDPI)) . " Norm c183D60"), Segoe UI
    Gui, StudioTests:Add, Text, x18 y429 w824 h23, Double-click to load a test. Clearing checks leaves every saved test intact.
    Gui, StudioTests:Add, Button, x18 y459 w140 h36 gStudioRecall, Load selected
    Gui, StudioTests:Add, Button, x168 y459 w140 h36 gStudioDelete, Delete selected
    Gui, StudioTests:Add, Button, x398 y459 w126 h36 gStudioNone, Clear checks
    Gui, StudioTests:Add, Button, x534 y459 w192 h36 gStudioChoose, Show comparison
    Gui, StudioTests:Add, Button, x736 y459 w106 h36 gStudioCancel, Close
    Gui, Motion:+Disabled
    Gui, StudioTests:Show, w860 h510 Center
    LLARS_VisualFinish("StudioTests")
}

LLARS_StudioChoose()
{
    global LLARS_Lab
    lab := LLARS_Lab
    Gui, StudioTests:Default
    Gui, StudioTests:+OwnDialogs
    chosen := []
    i := 0
    while (i := LV_GetNext(i,"Checked"))
    {
        LV_GetText(name,i,1)
        chosen.Push(LLARS_StudioFind(name))
    }
    if (chosen.Length()>4)
    {
        MsgBox, 48, Movement Studio, Choose up to four saved tests.
        return
    }
    Critical
    SetBatchLines, -1
    kept := []
    for index,s in chosen
    {
        test := LLARS_StudioBuild(s.settings,s,why)
        if !IsObject(test)
        {
            MsgBox, 48, Movement Studio, % "Cannot draw " . s.name . ". " . why
            return
        }
        test.name := s.name
        test.color := LLARS_StudioColor(index)
        kept.Push(test)
    }
    lab.kept := kept
    Gui, Motion:-Disabled
    Gui, StudioTests:Destroy
    if (lab.valid)
        LLARS_StudioCompose()
    LLARS_LabNote("Showing " . kept.Length() . " saved tests with your current preview.")
}

LLARS_StudioDelete()
{
    global LLARS_Lab
    lab := LLARS_Lab
    Gui, StudioTests:Default
    Gui, StudioTests:+OwnDialogs
    i := LV_GetNext()
    if (!i)
    {
        MsgBox, 48, Movement Studio, Click the name of the test to delete.
        return
    }
    LV_GetText(name,i,1)
    MsgBox, 292, Movement Studio, Delete "%name%" from saved tests? Your profiles and active script settings will stay as they are.
    IfMsgBox, No
        return
    if !LLARS_ConfigDeleteFile(lab.file,"NaturalClick Tests",name)
    {
        MsgBox, 48, Movement Studio, Could not delete this saved test.
        return
    }
    LV_Delete(i)
    LLARS_StudioList()
    for index,item in lab.kept
        if (item.name=name)
        {
            lab.kept.RemoveAt(index)
            break
        }
    for index,item in lab.kept
    {
        item.color := LLARS_StudioColor(index)
    }
    if (lab.valid)
        LLARS_StudioCompose()
}

LLARS_StudioDetail()
{
    global LLARS_Lab, StudioFocus
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || !lab.wide || !lab.valid || lab.wideBusy)
        return
    run := LLARS_StudioDisplayRun(lab)
    GuiControlGet, choice, LabWide:, StudioFocus
    SetTimer, LabTick, Off
    lab.playing := false
    lab.focus := Max(0,Min(run.rows.Length(),choice-1))
    lab.bendIndex := run.bend ? lab.focus : 0
    lab.pos := lab.bendIndex ? run.rows[lab.bendIndex].start+run.rows[lab.bendIndex].ms : run.total
    LLARS_LabPaint()
}

LLARS_StudioDisplayRun(lab)
{
    return IsObject(lab.exampleRun) ? lab.exampleRun : lab.run
}

; A matched example never replaces the sampled tests or their profile values.
LLARS_StudioReturnExample(lab)
{
    current := lab.live.settings.Clone()
    chance := current.overshootChance
    current.overshootChance := chance>0 ? 100 : 0
    original := LLARS_MotionDecode(LLARS_MotionOriginal(),ignored)
    original.overshootChance := 100
    compare := IsObject(lab.original)
    families := LLARS_OvershootShapeNames(), exampleCount := families.Length()
    best := "", bestScore := -1
    ; Reuse the chosen seed during slider edits. Search only for a fresh example.
    locked := lab.exampleSeed!="" && lab.exampleSourceSeed=lab.spec.seed
    attempts := locked ? 1 : 12
    Loop, %attempts%
    {
        seed := locked ? lab.exampleSeed : Mod(lab.spec.seed+A_Index*701,1000000000)+1
        spec := {mode:"Horizontal",count:exampleCount,reach:"300 px",pixels:300,seed:seed
            ,coords:[40,100,340,100],simW:0,simH:0,returnExamples:true}
        left := LLARS_StudioBuild(current,spec,why)
        right := compare ? LLARS_StudioBuild(original,spec,why) : ""
        if (!IsObject(left) || (compare && !IsObject(right)))
            continue
        score := (chance=0 ? exampleCount : left.returnCount)+(compare ? right.returnCount : 0)
        if (score>bestScore)
        {
            best := [left], bestScore := score, bestSeed := seed
            if (compare)
                best.Push(right)
        }
        if (score=exampleCount*(compare ? 2 : 1))
            break
    }
    if !IsObject(best)
        return ""
    lab.exampleSourceSeed := lab.spec.seed
    lab.exampleSeed := bestSeed
    best[1].name := "Current", best[1].color := lab.live.color, best[1].exampleChance := chance
    if (compare)
        best[2].name := "LLARS Original", best[2].color := lab.original.color, best[2].exampleChance := 18
    rows := [], total := 0
    Loop, %exampleCount%
    {
        i := A_Index, ms := 0
        for _,test in best
            ms := Max(ms,test.paths[i].ms)
        rows.Push({start:total,ms:ms})
        total += ms
    }
    return {example:true,layers:best,rows:rows,total:total,drift:0,mixed:false,bend:true,targetDetail:true,split:compare}
}

LLARS_StudioView(silent := false)
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    if (!lab.valid)
        return
    wasExample := IsObject(lab.exampleRun)
    priorExample := wasExample ? lab.active : 1
    run := lab.run
    view := LLARS_LabGet("LabView")
    if (!silent)
    {
        SetTimer, LabTick, Off
        lab.playing := false
        lab.solo := 0
        lab.focus := 0
    }
    lab.exampleRun := ""
    if (view="Return examples")
    {
        lab.exampleRun := LLARS_StudioReturnExample(lab)
        if IsObject(lab.exampleRun)
        {
            run := lab.exampleRun
            lab.bendIndex := Max(1,Min(run.rows.Length(),priorExample))
            lab.pos := run.total
            lab.focus := 0
        }
        else
        {
            view := "Target detail"
            GuiControl, Motion:ChooseString, LabView, Target detail
            LLARS_LabNote("Could not build a safe return example. Showing the sampled test.")
        }
    }
    if (!run.example)
    {
        if (view="Overlay" || view="Side by side")
            lab.overviewView := view
        run.targetDetail := !run.mixed && view="Target detail"
        run.bend := !run.mixed && (view="Bend detail" || run.targetDetail)
        if (!run.bend)
        {
            if (lab.bendIndex || wasExample || !silent)
                lab.pos := run.total
            lab.bendIndex := 0
        }
        else if (!silent || wasExample || !lab.bendIndex)
        {
            lab.bendIndex := 1
            if (run.targetDetail)
            {
                found := false
                for _,test in run.layers
                {
                    for i,sample in test.paths
                        if (sample.overshoot)
                        {
                            lab.bendIndex := i, found := true
                            break
                        }
                    if found
                        break
                }
            }
        }
        if (run.bend && lab.bendIndex)
            lab.pos := run.rows[lab.bendIndex].start+run.rows[lab.bendIndex].ms
        run.split := run.layers.Length()>1 && (run.mixed || view="Side by side" || run.targetDetail)
    }
    details := lab.sampleStats
    if (run.example)
        details := lab.sampleSummary . "`nEight matched 300 px examples. Above 0% a return is requested; saved tests use actual chance."
    GuiControl, Motion:, LabStats, %details%
    if (lab.wide)
    {
        LLARS_StudioWideSync(lab)
        LLARS_StudioWideFocus(lab)
    }
    LLARS_LabPaint()
    if (silent)
        return
    if (run.example)
        LLARS_LabNote("All eight families are shown. Click a tile for graphs; Expand preview for larger examples.")
    else if (run.mixed)
        LLARS_LabNote("Different path layouts use Side by side. Match the direction, distance and line count to overlay.")
    else if (run.targetDetail)
        LLARS_LabNote("Target detail magnifies the last pixels at a shared scale. Previous and Next switch paths.")
    else if (run.bend)
        LLARS_LabNote("Bend detail magnifies sideways movement. Use Previous and Next to switch paths.")
    else if (run.layers.Length()=1)
        LLARS_LabNote("Save a test or check Compare to original to add a comparison.")
    else
        LLARS_LabNote("Click a test name above the paths to isolate it. Click again to restore the comparison.")
}

LLARS_StudioCompose(play := false)
{
    global LLARS_Lab
    lab := LLARS_Lab
    SetTimer, LabTick, Off
    lab.playing := false
    layers := [lab.live]
    for _, item in lab.kept
        layers.Push(item)
    if IsObject(lab.original)
        layers.Push(lab.original)
    rows := []
    total := 0
    drift := 0
    count := 0
    mixed := false
    for _, test in layers
    {
        count := Max(count,test.count)
        drift := Max(drift,test.drift)
        if (test.layout!=lab.live.layout)
            mixed := true
    }
    ; Every panel starts the next path together. Faster tests wait at the endpoint.
    Loop, %count%
    {
        i := A_Index
        ms := 0
        for _, test in layers
            if (i<=test.count)
                ms := Max(ms,test.paths[i].ms)
        rows.Push({start:total, ms:ms})
        total += ms
    }
    lab.solo := 0
    lab.bendIndex := Min(count,lab.bendIndex)
    lab.run := {layers:layers, rows:rows, total:total, drift:drift, mixed:mixed}
    lab.pos := total
    lab.valid := true
    LLARS_StudioDraftState()
    item := lab.live
    details := item.count . " paths   |   " . Round(item.ms/1000,2) . " s travel   |   " . Round(item.length) . " px   |   Returns " . item.returnCount . "/" . item.eligibleCount
    if IsObject(lab.original)
        details .= " (Original " . lab.original.returnCount . "/" . lab.original.eligibleCount . ")"
    lab.sampleSummary := "Sampled test: " . details
    if (mixed)
    {
        details .= "`nDifferent setups shown side by side. Match endpoints and path counts to overlay."
        if (lab.wide)
            GuiControl, LabWide:, WideStatus, Different test setups are shown side by side.
    }
    else if (IsObject(lab.original) && LLARS_MotionEncode(item.settings)=LLARS_MotionOriginal())
        details .= "`nCurrent settings match LLARS Original. Change one slider to compare."
    else if (IsObject(lab.original))
    {
        dt := Round((item.ms-lab.original.ms)/item.count)
        db := Round((item.peak-lab.original.peak)/item.count,1)
        timeText := dt=0 ? "same time" : Abs(dt) . (dt>0 ? " ms slower" : " ms faster")
        bendText := db=0 ? "same bend" : Round(Abs(db),1) . (db>0 ? " px more bend" : " px less bend")
        details .= "`nAverage vs LLARS Original    /    " . timeText . "    /    " . bendText
    }
    else if (layers.Length()>1)
        details .= "`nBend is the average of each path's largest distance from a straight line."
    else
        details .= "`nCheck Compare to original or save a test to compare changes."
    lab.sampleStats := details
    LLARS_StudioView(true)
    if (play)
        LLARS_LabTransport("restart")
}

; The legend hit area follows the actual bitmap in both preview windows.
LLARS_StudioLegendClick()
{
    global LLARS_Lab
    Critical
    lab := LLARS_Lab
    if (!IsObject(lab) || !lab.valid)
        return
    hwnd := lab.wide ? lab.big : lab.canvas
    VarSetCapacity(pt,8,0)
    if (!DllCall("GetCursorPos","Ptr",&pt) || !DllCall("ScreenToClient","Ptr",hwnd,"Ptr",&pt))
        return
    x := NumGet(pt,0,"Int")
    y := NumGet(pt,4,"Int")
    w := lab.wide ? lab.w : lab.plotW
    if LLARS_StudioGraphSeek(lab,x,y)
        return
    run := LLARS_StudioDisplayRun(lab)
    if (run.example)
    {
        for _,area in lab.exampleRects
        {
            if (x>=area.x && x<area.x+area.w && y>=area.y && y<area.y+area.h)
            {
                LLARS_StudioBendSelect(area.path)
                return
            }
        }
    }
    if (run.bend && !run.example && y>=lab.keyHeight && y<lab.keyHeight+33)
    {
        if (x>=w-370 && x<w-252)
            LLARS_StudioBendSelect(lab.active-1)
        else if (x>=w-108 && x<w)
            LLARS_StudioBendSelect(lab.active+1)
        return
    }
    if (run.layers.Length()<2 || x<0 || x>=w || y<0 || y>=lab.keyHeight)
        return
    index := Ceil((x+1)*run.layers.Length()/w)
    lab.solo := (lab.solo=index) ? 0 : index
    LLARS_LabPaint()
}

LLARS_StudioCanvas(lab, mode)
{
    offset := mode="Custom" ? 34 : 0
    if (lab.canvasH=lab.plotH-offset)
        return
    lab.canvasH := lab.plotH-offset
    GuiControl, Motion:Move, % lab.canvas, % "y" . (lab.plotY+offset) . " h" . lab.canvasH
    cmd := offset ? "Show" : "Hide"
    for _, id in ["StudioStart","StudioEnd","StudioRange","LabX1","LabX2","LabY1","LabY2"]
        GuiControl, Motion:%cmd%, %id%
}

; Matching green start and red end rings distinguish both endpoints.
LLARS_StudioPoint(dc,x,y,r,finish)
{
    static stockBrush := DllCall("gdi32\GetStockObject","Int",18,"Ptr")
    static stockPen := DllCall("gdi32\GetStockObject","Int",19,"Ptr")
    oldBrush := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",stockBrush,"Ptr")
    oldPen := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",stockPen,"Ptr")
    DllCall("gdi32\SetDCPenColor","Ptr",dc,"UInt",0x170D05)
    DllCall("gdi32\SetDCBrushColor","Ptr",dc,"UInt",finish ? 0x6B6BFF : 0x77FCAA)
    shape := "gdi32\Ellipse"
    DllCall(shape,"Ptr",dc,"Int",x-r,"Int",y-r,"Int",x+r+1,"Int",y+r+1)
    if (r>=4)
    {
        inner := Floor(r*0.53)
        DllCall("gdi32\SetDCBrushColor","Ptr",dc,"UInt",0x311D10)
        DllCall(shape,"Ptr",dc,"Int",x-inner,"Int",y-inner,"Int",x+inner+1,"Int",y+inner+1)
    }
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldBrush)
    DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldPen)
}

LLARS_StudioReturnMarker(dc,x,y)
{
    pen := LLARS_LabPen(dc,0x62DBFF,2)
    LLARS_LabLine(dc,x,y-5,x+5,y)
    LLARS_LabLine(dc,x+5,y,x,y+5)
    LLARS_LabLine(dc,x,y+5,x-5,y)
    LLARS_LabLine(dc,x-5,y,x,y-5)
    LLARS_LabOff(dc,pen)
}

LLARS_StudioKey(dc,lab,w,focus)
{
    run := LLARS_StudioDisplayRun(lab)
    layers := run.layers
    count := layers.Length()
    cell := w/count
    tall := cell<242
    y := lab.keyHeight
    grid := LLARS_LabPen(dc,0x503424,1)
    for k, test in layers
    {
        left := Floor((k-1)*cell)
        right := Floor(k*cell)
        saved := DllCall("gdi32\SaveDC","Ptr",dc)
        DllCall("gdi32\IntersectClipRect","Ptr",dc,"Int",left,"Int",0,"Int",right,"Int",y)
        if (k>1)
            LLARS_LabLine(dc,left,0,left,y)
        dim := lab.solo && lab.solo!=k
        swatch := LLARS_LabPen(dc,test.color,4)
        LLARS_LabLine(dc,left+10,16,left+(cell<185 ? 39 : 58),16)
        if (lab.solo=k)
            LLARS_LabLine(dc,left+2,y-3,right-2,y-3)
        LLARS_LabOff(dc,swatch)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",dim ? 0xAA9990 : test.color)
        title := test.name
        if (cell>=320)
            title .= "   /   " . (run.example ? "All 8 returns" : test.mode)
        if (cell<205 && title="LLARS Original")
            title := "Original"
        textX := left+(cell<185 ? 45 : 66)
        VarSetCapacity(bounds,16,0)
        NumPut(textX,bounds,0,"Int")
        NumPut(right-4,bounds,8,"Int")
        NumPut(32,bounds,12,"Int")
        DllCall("user32\DrawTextW","Ptr",dc,"WStr",title,"Int",-1,"Ptr",&bounds,"UInt",0x8824)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",dim ? 0xAA9990 : 0xF7E9DF)
        if (focus && focus>test.count)
            LLARS_LabText(dc,left+9,32,"No path")
        else
        {
            ms := focus ? test.paths[focus].ms : Round(test.ms/test.count)
            bend := focus ? test.paths[focus].peak : test.peak/test.count
            duration := ms . (focus ? " ms" : " ms avg")
            offset := "Bend " . Round(bend,1) . " px"
            if (run.example)
            {
                report := test.exampleChance=0 ? "Corrections off" : test.returnCount . "/" . test.count . " returns"
                LLARS_LabText(dc,left+9,32,report . "   /   Chance " . test.exampleChance . "%")
            }
            else if (tall)
            {
                LLARS_LabText(dc,left+9,29,duration)
                LLARS_LabText(dc,left+9,50,focus ? (test.paths[focus].overshoot ? LLARS_OvershootShapeName(test.paths[focus].returnShape) . " +" . Round(test.paths[focus].extent,1) . " px" : offset) : "Returns " . test.returnCount . "/" . test.eligibleCount)
            }
            else
            {
                report := focus ? (test.paths[focus].overshoot ? LLARS_OvershootShapeName(test.paths[focus].returnShape) . " +" . Round(test.paths[focus].extent,1) . " px" : "Direct") : "Returns " . test.returnCount . "/" . test.eligibleCount
                LLARS_LabText(dc,left+10,32,duration . "   " . report . (cell>=390 ? "   " . offset : ""))
            }
        }
        DllCall("gdi32\RestoreDC","Ptr",dc,"Int",saved)
    }
    LLARS_LabLine(dc,0,y,w,y)
    LLARS_LabOff(dc,grid)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xF7E9DF)
    if (run.example)
    {
        LLARS_LabText(dc,12,y+5,"C = Current  /  O = Original  /  Amber = return  /  Click tile for graphs")
        return
    }
    if (run.bend)
    {
        LLARS_StudioBendNav(dc,lab,w,y)
        return
    }
    LLARS_StudioPoint(dc,19,y+16,7,false)
    LLARS_LabText(dc,33,y+5,"Start")
    LLARS_StudioPoint(dc,104,y+16,7,true)
    LLARS_LabText(dc,118,y+5,"End")
    LLARS_StudioReturnMarker(dc,190,y+16)
    LLARS_LabText(dc,202,y+5,"Turn")
    note := count>1 ? "Click a test name to isolate it. Tools > Path inspector for a close-up." : "Tools > Path inspector for a close-up."
    LLARS_LabText(dc,258,y+5,note)
}

; Plot signed perpendicular distance against progress on the direct line.
; Only the projection changes. Samples, timing and script settings stay intact.
LLARS_StudioTargetScale(w,h)
{
    return Max(0.1,Min((w-20)/56,(h-42)/38))
}

LLARS_StudioTargetProject(sample,w,h,scale := 0)
{
    scale := scale>0 ? scale : LLARS_StudioTargetScale(w,h)
    key := "target/" . w . "/" . h . "/" . scale
    if (sample.size=key)
        return
    sample.size := key
    sample.radius := 5
    c := sample.coords
    ux := (c[3]-c[1])/sample.distance, uy := (c[4]-c[2])/sample.distance
    sample.SetCapacity("xy",sample.pts.Length()*8)
    ptr := sample.GetAddress("xy")
    for i,pt in sample.pts
    {
        dx := pt.x-c[3], dy := pt.y-c[4]
        NumPut(Round(w/2+(dx*ux+dy*uy)*scale),ptr+0,(i-1)*8,"Int")
        NumPut(Round(h/2+(dy*ux-dx*uy)*scale),ptr+0,(i-1)*8+4,"Int")
    }
}

LLARS_StudioTargetGrid(dc,w,h,scale := 0)
{
    scale := scale>0 ? scale : LLARS_StudioTargetScale(w,h)
    grid := LLARS_LabPen(dc,0x503424,1)
    LLARS_LabLine(dc,0,Round(h/2),w,Round(h/2))
    LLARS_LabLine(dc,Round(w/2),0,Round(w/2),h)
    LLARS_LabOff(dc,grid)
    ruler := LLARS_LabPen(dc,0xC6AB96,2)
    x := 10+Round(10*scale)
    LLARS_LabLine(dc,10,h-12,x,h-12)
    LLARS_LabLine(dc,10,h-16,10,h-8)
    LLARS_LabLine(dc,x,h-16,x,h-8)
    LLARS_LabOff(dc,ruler)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xF7E9DF)
    LLARS_LabText(dc,x+8,h-23,"10 px")
    LLARS_LabText(dc,Round(w/2)+7,5,"Target")
}

LLARS_StudioBendProject(sample,w,h,limit)
{
    key := "bend/" . w . "/" . h . "/" . limit
    if (sample.size=key)
        return
    sample.size := key
    sample.radius := 8
    c := sample.coords
    dx := c[3]-c[1]
    dy := c[4]-c[2]
    distance := sample.distance
    sample.SetCapacity("xy",sample.pts.Length()*8)
    ptr := sample.GetAddress("xy")
    for i, pt in sample.pts
    {
        x := pt.x-c[1]
        y := pt.y-c[2]
        along := (x*dx+y*dy)/(distance*distance)
        offset := (y*dx-x*dy)/distance
        px := 64+Min(1.30,Max(0,along))*(w-88)/1.30
        py := h/2+offset*(h/2-19)/limit
        NumPut(Round(px),ptr+0,(i-1)*8,"Int")
        NumPut(Round(py),ptr+0,(i-1)*8+4,"Int")
    }
}

LLARS_StudioBendGrid(dc,w,h,top,limit)
{
    grid := LLARS_LabPen(dc,0x58412C,1)
    Loop, 5
    {
        x := 64+Round((w-88)*(A_Index-1)/5.2)
        LLARS_LabLine(dc,x,top+19,x,top+h-19)
    }
    LLARS_LabLine(dc,64,top+19,w-24,top+19)
    LLARS_LabLine(dc,64,top+h-19,w-24,top+h-19)
    LLARS_LabOff(dc,grid)
    axis := LLARS_LabPen(dc,0xB09174,1)
    LLARS_LabLine(dc,64,top+Round(h/2),w-24,top+Round(h/2))
    LLARS_LabOff(dc,axis)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xE5CEB3)
    LLARS_LabText(dc,6,top+8,"-" . limit . " px")
    LLARS_LabText(dc,15,top+Round(h/2)-11,"0")
    LLARS_LabText(dc,6,top+h-31,"+" . limit . " px")
}

LLARS_StudioBendSelect(path)
{
    global LLARS_Lab, StudioFocus
    lab := LLARS_Lab
    SetTimer, LabTick, Off
    lab.playing := false
    run := LLARS_StudioDisplayRun(lab)
    path := Max(1,Min(run.rows.Length(),path))
    lab.bendIndex := path
    lab.pos := run.rows[path].start+run.rows[path].ms
    if (lab.wide)
    {
        lab.focus := path
        GuiControl, LabWide:Choose, StudioFocus, % path+1
    }
    LLARS_LabPaint()
}

LLARS_StudioBendNav(dc,lab,w,y)
{
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",0xF7E9DF)
    LLARS_LabText(dc,12,y+5,lab.run.targetDetail ? "Target detail   /   10 px ruler   /   Amber = correction" : "Bend (px)   /   Past target at right")
    LLARS_LabText(dc,w-355,y+5,"< Previous")
    LLARS_LabText(dc,w-240,y+5,"Path " . lab.active . " of " . lab.run.rows.Length())
    LLARS_LabText(dc,w-90,y+5,"Next >")
}


LLARS_StudioClearTabState()
{
    global LLARS_Lab, LLARS_VisualActiveButtons
    if (!IsObject(LLARS_Lab) || !IsObject(LLARS_VisualActiveButtons))
        return
    for _, id in LLARS_Lab.pageIds
    {
        GuiControlGet, buttonHwnd, Motion:Hwnd, %id%
        if (buttonHwnd && LLARS_VisualActiveButtons.HasKey(buttonHwnd))
            LLARS_VisualActiveButtons.Delete(buttonHwnd)
    }
}

; Display a subset of the same controls. Hidden values are still included in every test.
LLARS_StudioPage(page)
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (!IsObject(lab) || page<1 || page>lab.pages.Length())
        return
    Critical
    oldPage := lab.page
    lab.page := page
    lab.hover := 0
    for _, row in lab.controlRows
        for _, hwnd in row
            GuiControl, Motion:Hide, %hwnd%
    global LLARS_VisualActiveButtons
    if (!IsObject(LLARS_VisualActiveButtons))
        LLARS_VisualActiveButtons := {}
    for i, id in lab.pageIds
    {
        GuiControl, Motion:, %id%, % lab.pageNames[i]
        GuiControlGet, tabHwnd, Motion:Hwnd, %id%
        if (tabHwnd)
        {
            if (i=page)
                LLARS_VisualActiveButtons[tabHwnd] := true
            else if (LLARS_VisualActiveButtons.HasKey(tabHwnd))
                LLARS_VisualActiveButtons.Delete(tabHwnd)
            DllCall("user32\InvalidateRect", "Ptr", tabHwnd, "Ptr", 0, "Int", 1)
        }
    }
    GuiControl, Motion:, StudioIntro, % lab.pageHelp[page]
    LLARS_StudioManualNote(LLARS_LabDraft(false))
    fields := lab.pages[page]
    ; Reserve at least one non-overlapping control row per field while
    ; preserving the hover guidance band on shorter displays.
    rowsEnd := Max(lab.rowsEnd,lab.rowTop+29*fields.Length(),page=2 ? lab.hintBottom-86 : 0)
    pitch := Min(page=1 ? 142 : 110,(rowsEnd-lab.rowTop)/fields.Length())
    lab.pitch := pitch
    lab.rowY := {}
    for position, i in fields
    {
        y := Round(lab.rowTop+(position-1)*pitch)
        lab.rowY[i] := y
        row := lab.controlRows[i]
        ; Match Essentials horizontally; use a compact two-line row.
        ; Keep the existing one-line fallback on short displays.
        if (page=2 && pitch>=52)
        {
            LLARS_StudioMove(row[1],24,y,344,21)
            LLARS_StudioMove(row[2],24,y+22,212,27)
            LLARS_StudioMove(row[3],242,y+22,45,26)
            LLARS_StudioMove(row[4],290,y+25,27,22)
            LLARS_StudioMove(row[5],318,y+21,54,28)
            if (pitch>=74)
                LLARS_StudioMove(row[6],24,y+51,344,23)
            continue
        }
        tall := pitch>=76
        slideY := y+(tall ? 25 : 0)
        LLARS_StudioMove(row[1],24,y+2,tall ? 344 : 106,23)
        LLARS_StudioMove(row[2],tall ? 24 : 132,slideY,tall ? 212 : 104,27)
        LLARS_StudioMove(row[3],242,slideY,45,26)
        LLARS_StudioMove(row[4],290,slideY+3,27,22)
        LLARS_StudioMove(row[5],318,slideY-1,54,28)
        if (pitch>=54)
            LLARS_StudioMove(row[6],24,y+(tall ? 54 : 29),344,tall ? (pitch>=90 ? 35 : 22) : 23)
        if (page=1 && pitch>=112)
            LLARS_StudioMove(row[7],24,y+78,344,24)
    }
    hintY := Min(rowsEnd+2,Round(lab.rowTop+pitch*fields.Length())+8)
    GuiControl, Motion:Hide, % lab.hintLine
    GuiControl, Motion:Hide, LabHint
    lab.hintHeight := Max(0,lab.hintBottom-hintY-6)
    if (lab.hintHeight>=18)
    {
        GuiControl, Motion:Move, % lab.hintLine, % "y" . hintY
        GuiControl, Motion:Move, LabHint, % "y" . (hintY+6) . " h" . (lab.hintBottom-hintY-6)
        GuiControl, Motion:Show, % lab.hintLine
        GuiControl, Motion:Show, LabHint
    }
    LLARS_StudioHint(fields[1])
    if (page=4 && oldPage!=4)
    {
        GuiControl, Motion:ChooseString, LabView, Return examples
        LLARS_StudioView()
    }
    else if (oldPage=4 && page!=4 && LLARS_LabGet("LabView")="Return examples")
    {
        GuiControl, Motion:ChooseString, LabView, % lab.overviewView
        LLARS_StudioView()
    }
}

LLARS_StudioMove(hwnd,x,y,w,h)
{
    GuiControl, Motion:Move, %hwnd%, % "x" . x . " y" . y . " w" . w . " h" . h
    GuiControl, Motion:Show, %hwnd%
}

; Map each half independently so the original value is always centered.
LLARS_StudioSliderPosition(f,value)
{
    center := LLARS_MotionDefault(f)
    value := Min(f.high,Max(f.low,value))
    return value<=center ? Round(100*(value-f.low)/(center-f.low)) : 100+Round(100*(value-center)/(f.high-center))
}

LLARS_StudioSliderValue(f,position)
{
    center := LLARS_MotionDefault(f)
    return position<=100 ? f.low+Round(position*(center-f.low)/100) : center+Round((position-100)*(f.high-center)/100)
}

LLARS_StudioHint(i)
{
    global LLARS_Lab
    f := LLARS_Lab.fields[i]
    LLARS_Lab.hover := i
    current := Trim(LLARS_LabGet("LabE" . i))
    unit := LLARS_MotionUnit(f)
    valid := LLARS_MotionValueOK(f,current)
    summary := f.title . ": " . (valid ? (current+0) . " " . unit : "Invalid value")
    if (valid && LLARS_MotionOutsideSlider(f,current))
        summary .= " (Manual)"
    typed := "Type: " . f.manualLow . "-" . f.manualHigh . " " . unit
    slider := "Slider: " . f.low . "-" . f.high . " " . unit
    height := LLARS_Lab.hintHeight
    if (height>=40)
        summary .= "`n" . slider . "  |  " . typed
    else
        summary := typed . "  |  " . slider
    if (height>=80)
        summary .= "`n" . f.hint
    GuiControl, Motion:, LabHint, %summary%
}

LLARS_StudioProfileMenu()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if !IsObject(lab)
        return
    name := LLARS_LabGet("LabProfiles")
    custom := LLARS_LabSavedProfileName(name)!=""
    groups := [{title:"Manage saved profiles",items:[["Save as new profile","Save as new profile..."],["Save to selected profile","Save to selected profile",custom],["Duplicate selected profile","Duplicate selected profile...",custom],["Edit profile description","Edit profile description...",custom],["Rename selected profile","Rename selected profile...",custom],["Delete selected profile","Delete selected profile...",custom]]}
        ,{title:"Preview settings",items:[["Import profile","Import profile..."],["Export current values","Export current values..."],["Reload active settings","Reload active settings"],["Undo slider change","Undo slider change"],["Redo slider change","Redo slider change"],["Reset current category","Reset current category"],["Compare profile settings","Compare profile settings..."]]}]
    LLARS_StudioActionChooser("profile",groups)
}

LLARS_StudioProfileAction(item)
{
    if (item="Undo slider change")
        return LLARS_StudioHistoryMove("undo")
    if (item="Redo slider change")
        return LLARS_StudioHistoryMove("redo")
    if (item="Reset current category")
        return LLARS_StudioResetCategory()
    if (item="Edit profile description...")
        return LLARS_StudioDescription()
    if (item="Compare profile settings...")
        return LLARS_StudioToolOpen("profiles")
    static actions := {"Save as new profile...":"LabCopy","Save to selected profile":"LabSave","Duplicate selected profile...":"LabDuplicate"
        ,"Rename selected profile...":"LabRename","Delete selected profile...":"LabDelete"
        ,"Import profile...":"LabImport","Export current values...":"LabExport","Reload active settings":"LabReload"}
    if (actions.HasKey(item))
        LLARS_LabProfile(actions[item])
}

LLARS_StudioManualNote(profile)
{
    global LLARS_Lab
    count := LLARS_MotionExtendedCount(profile)
    note := !IsObject(profile) ? "Check typed values" : count ? "Manual overrides: " . count : (LLARS_Lab.page=4 ? "18% default  /  0% off" : "100% = LLARS Original")
    GuiControl, Motion:, StudioDefaultNote, %note%
}

LLARS_StudioDraftState()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if !IsObject(lab)
        return
    draft := LLARS_LabDraft(false)
    LLARS_StudioManualNote(draft)
    if !IsObject(draft)
        return LLARS_StudioStatus("Invalid settings")
    active := LLARS_MotionRead(lab.file,problem)
    if (problem!="")
        return LLARS_StudioStatus("Invalid active settings")
    changed := 0
    for _, f in lab.fields
        if (draft[f.key]!=active[f.key])
            changed++
    pending := changed ? changed . " unapplied setting" . (changed=1 ? "" : "s") : ""
    LLARS_StudioStatus(pending)
}

LLARS_StudioStatus(pending)
{
    global LLARS_Lab
    lab := LLARS_Lab
    if (lab.statusReady && lab.statusPending=pending)
        return
    lab.statusReady := true
    lab.statusPending := pending
    if (pending="")
    {
        GuiControl, Motion:Hide, StudioPreviewOnly
        GuiControl, Motion:Hide, StudioPending
        GuiControl, Motion:, StudioState, Preview matches active settings
        GuiControl, Motion:Show, StudioState
        return
    }
    ; Two native text controls, with separate font colors. Reserve exactly the
    ; width of the red caption using its own font, so neither part is clipped.
    GuiControlGet, state, Motion:Pos, StudioState
    GuiControlGet, hwnd, Motion:Hwnd, StudioPending
    dc := DllCall("user32\GetDC","Ptr",hwnd,"Ptr")
    labelW := StrLen(pending)*12+8
    if (dc)
    {
        font := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x31,"Ptr",0,"Ptr",0,"Ptr")
        if (font)
            old := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr")
        labelW := LLARS_StudioTextWidth(dc,pending)+8
        if (font)
            DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",old)
        DllCall("user32\ReleaseDC","Ptr",hwnd,"Ptr",dc)
    }
    labelW := Min(stateW-110,labelW)
    leftW := stateW-labelW-8
    GuiControl, Motion:Hide, StudioState
    GuiControl, Motion:Move, StudioPreviewOnly, % "x" . stateX . " w" . leftW
    GuiControl, Motion:Move, StudioPending, % "x" . (stateX+leftW+8) . " w" . labelW
    GuiControl, Motion:, StudioPending, %pending%
    GuiControl, Motion:Show, StudioPreviewOnly
    GuiControl, Motion:Show, StudioPending
}

LLARS_StudioPlaybackCaption()
{
    global LLARS_Lab
    lab := LLARS_Lab
    if !IsObject(lab)
        return
    caption := lab.playing ? "Pause test" : "Play test"
    if (lab.playCaption!=caption)
    {
        GuiControl, Motion:, StudioPlayback, %caption%
        lab.playCaption := caption
    }
}

LLARS_StudioToggle()
{
    global LLARS_Lab
    if (LLARS_Lab.playing)
        LLARS_LabTransport("pause")
    else if (!LLARS_Lab.valid)
        LLARS_LabGenerate(true)
    else
        LLARS_LabTransport("play")
}

; Recall the selected saved experiment from the same list used for comparisons.
LLARS_StudioRecallSelected(clickedRow := 0)
{
    global LLARS_Lab
    Gui, StudioTests:Default
    if (clickedRow)
    {
        ; A double-click on a state checkbox is a comparison action, not recall.
        VarSetCapacity(hit,24,0)
        hwnd := LLARS_Lab.testsListHwnd
        DllCall("GetCursorPos","Ptr",&hit)
        DllCall("ScreenToClient","Ptr",hwnd,"Ptr",&hit)
        DllCall("SendMessageW","Ptr",hwnd,"UInt",0x1012,"Ptr",0,"Ptr",&hit,"Ptr")
        if (NumGet(hit,8,"UInt") & 8)
            return
    }
    i := clickedRow ? clickedRow : LV_GetNext()
    if (!i)
    {
        MsgBox, 48, Movement Studio, Select a saved test by clicking its name.
        return
    }
    LV_GetText(name,i,1)
    if !IsObject(LLARS_StudioFind(name))
        return
    Gui, Motion:-Disabled
    Gui, StudioTests:Destroy
    LLARS_StudioLoad(name)
}
