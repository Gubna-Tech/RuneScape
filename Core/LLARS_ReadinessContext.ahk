LLARS_ReadinessContext(config := "", script := "")
{
    prefs := LLARS_PreferencesFile()
    mode := Trim(LLARS_ConfigReadFile(prefs,"Targeting","Mode","RuneScape"))
    exe := Trim(LLARS_ConfigReadFile(prefs,"Targeting","Executable",""))
    result := {Mode:mode,Matches:0,Width:0,Height:0,DPI:0,Scale:0,Checked:0,Outside:[],Status:"",Summary:""}
    if (mode="Multiple")
    {
        result.Status := "Manual target", result.Summary := "Multiple applications: choose and verify the actual target in Setup."
        return result
    }
    if (mode!="RuneScape" && (mode!="Specific" || !LLARS_TargetingValidExe(exe)))
    {
        result.Status := "Invalid target"
        result.Summary := mode="Specific" ? "Specific application requires a valid executable name ending in .exe." : "The saved targeting mode is not recognized."
        return result
    }
    found := 0
    WinGet, windows, List
    Loop, %windows%
    {
        hwnd := windows%A_Index%
        if !LLARS_TargetingSafeWindow(hwnd)
            continue
        WinGet, processName, ProcessName, ahk_id %hwnd%
        StringLower, processName, processName
        match := mode="Specific" ? (processName=exe) : (processName="runescape.exe" || processName="rs2client.exe")
        if (mode="RuneScape" && (processName="osclient.exe" || processName="runelite.exe"))
        {
            WinGetClass, cls, ahk_id %hwnd%
            match := (processName="osclient.exe" && cls="JagWindow") || (processName="runelite.exe" && cls="SunAwtFrame")
        }
        else if (mode="RuneScape" && !match)
        {
            ; Match the legacy exact-title fallback used by the runtime.
            WinGetTitle, title, ahk_id %hwnd%
            match := title="RuneScape"
        }
        if !match
            continue
        result.Matches++, found := hwnd
    }
    if (result.Matches!=1)
    {
        result.Status := result.Matches ? "Multiple matches" : "Not found"
        result.Summary := result.Matches ? result.Matches . " matching visible windows; verify the intended one in Setup." : "No matching visible, non-minimized window. Open or restore the intended application and refresh."
        return result
    }
    if !LLARS_DpiClientSize(found,w,h)
    {
        result.Status := "Unavailable", result.Summary := "The target's reported client size could not be read."
        return result
    }
    area := LLARS_DpiWorkArea(found)
    result.Width := w, result.Height := h, result.DPI := LLARS_DpiWindowDpi(found), result.Scale := area.scale
    result.Hwnd := found
    result.Status := "Observed"
    result.Summary := "One target: " . w . " × " . h . " reported client units; monitor " . (area.scale ? area.scale . "%" : "scale unknown") . "."
    if !LLARS_ScriptBackupValid(config)
        return result
    sections := LLARS_ConfigSectionList(config)
    Loop, Parse, sections, `n, `r
    {
        section := LLARS_NormalizeConfigSectionName(A_LoopField)
        if (section="" || LLARS_ConfigCapabilitySectionType(config,section)!="coordinate"
            || !LLARS_ConfigSectionUsedByScript(config,script,section) || !LLARS_ConfigSectionEnabled(config,section))
            continue
        x := LLARS_ConfigReadFile(config,section,"x","ERROR"), y := LLARS_ConfigReadFile(config,section,"y","ERROR")
        values := (x!="ERROR" || y!="ERROR") ? [[x,w],[y,h]] : []
        if !values.Length()
            for _, pair in [["xmin",w],["xmax",w],["ymin",h],["ymax",h]]
                values.Push([LLARS_ConfigReadFile(config,section,pair[1],"ERROR"),pair[2]])
        valid := true, outside := false
        for _, pair in values
        {
            if (!LLARS_IsNumericConfigValue(pair[1]) || pair[1]="ERROR" || Trim(pair[1])="")
                valid := false
            else if (pair[1]+0<0 || pair[1]+0>=pair[2])
                outside := true
        }
        if valid
        {
            result.Checked++
            if outside
                result.Outside.Push(section)
        }
    }
    return result
}

LLARS_ReadinessContextText(result)
{
    text := result.Summary . "`r`n"
    if (result.Status="Observed")
        text .= "Reported target DPI: " . (result.DPI ? result.DPI : "unknown") . ". " . result.Checked . " configured coordinate section(s) compared."
    if result.Outside.Length()
    {
        text .= "`r`n" . result.Outside.Length() . " section(s) may be outside the reported client:"
        for _, section in result.Outside
            text .= "`r`n• " . section
    }
    return text . "`r`nNo input sent. Reported bounds are advisory; verify actual positions and DPI in the script's Setup."
}

LLARS_DisplayReviewOpen()
{
    global LLARS_DisplayReviewHwnd, DisplayReviewResult, DisplayReviewPointer
    if (LLARS_DisplayReviewHwnd && DllCall("IsWindow","Ptr",LLARS_DisplayReviewHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_DisplayReviewHwnd
        return
    }
    Gui, DisplayReview:New, +Owner1 +OwnDialogs +AlwaysOnTop +HwndLLARS_DisplayReviewHwnd, LLARS - Display and Target
    LLARS_VisualPrepare("DisplayReview")
    LLARS_VisualModalHeader("DisplayReview",730,"Display and Target")
    LLARS_VisualCard("DisplayReview",16,86,698,112)
    Gui, DisplayReview:Font, % LLARS_ThemeFont("s13 Bold"), Segoe UI
    Gui, DisplayReview:Add, Text, x30 y98 w670 h29 BackgroundTrans, Check the window before capturing coordinates
    Gui, DisplayReview:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, DisplayReview:Add, Text, x30 y134 w670 h55 +Wrap BackgroundTrans, Open your intended application and leave its window visible. Refresh to check its reported size and monitor scaling. This tool does not focus the target, click or capture a coordinate.
    Gui, DisplayReview:Add, Edit, x16 y210 w698 h143 ReadOnly +Wrap vDisplayReviewResult
    Gui, DisplayReview:Add, Text, x16 y366 w698 h51 +Wrap BackgroundTrans, If you change the display layout, resolution or DPI, recheck saved positions using the script's own Setup. A matching size cannot prove that a coordinate points at the correct control.
    Gui, DisplayReview:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, DisplayReview:Add, Button, x16 y429 w228 h38 gDisplayReviewRefresh, Refresh observation
    Gui, DisplayReview:Add, Button, x251 y429 w228 h38 vDisplayReviewPointer gDisplayReviewPointer, Inspect pointer in 3 s
    Gui, DisplayReview:Add, Button, x486 y429 w228 h38 gDisplayReviewClose, Close
    Gui, 1:+Disabled
    Gui, DisplayReview:Show,w730 h480 Center
    LLARS_VisualFinish("DisplayReview")
    LLARS_DisplayReviewRefresh()
}
LLARS_DisplayReviewRefresh()
{
    global LLARS_DisplayReviewHwnd
    result := LLARS_ReadinessContext()
    work := LLARS_DpiWorkArea(LLARS_DisplayReviewHwnd)
    text := "Saved target mode: " . result.Mode . "`r`n" . LLARS_ReadinessContextText(result)
        . "`r`nLLARS monitor scale: " . (work.scale ? work.scale . "%" : "unknown") . "; " . LLARS_DpiAwarenessText(LLARS_DisplayReviewHwnd) . "."
    GuiControl, DisplayReview:, DisplayReviewResult, %text%
}
DisplayReviewPointer:
GuiControl, DisplayReview:Disable, DisplayReviewPointer
GuiControl, DisplayReview:, DisplayReviewResult, Place your pointer over the visible intended target within 3 seconds. No click or coordinate save will occur.
SetTimer, DisplayReviewObservePointer, -3000
return

DisplayReviewObservePointer:
if (!LLARS_DisplayReviewHwnd || !DllCall("IsWindow","Ptr",LLARS_DisplayReviewHwnd))
    return
LLARS_DisplayReviewRefresh()
result := LLARS_ReadinessContext()
note := "A unique visible target could not be observed."
if (result.Status="Observed")
{
    VarSetCapacity(pt,8,0)
    if (DllCall("GetCursorPos","Ptr",&pt) && DllCall("ScreenToClient","Ptr",result.Hwnd,"Ptr",&pt))
    {
        px := NumGet(pt,0,"Int"), py := NumGet(pt,4,"Int")
        note := (px>=0 && py>=0 && px<result.Width && py<result.Height)
            ? "Pointer inside reported client bounds: (" . px . ", " . py . "). This does not verify the surface under the pointer."
            : "Pointer is outside the target's reported client bounds."
    }
    else
        note := "Pointer position could not be read."
}
GuiControlGet, report, DisplayReview:, DisplayReviewResult
GuiControl, DisplayReview:, DisplayReviewResult, % report . "`r`n`r`n" . note . " Advisory only; no coordinate was saved."
GuiControl, DisplayReview:Enable, DisplayReviewPointer
return

DisplayReviewRefresh:
SetTimer, DisplayReviewObservePointer, Off
GuiControl, DisplayReview:Enable, DisplayReviewPointer
LLARS_DisplayReviewRefresh()
return
DisplayReviewGuiClose:
DisplayReviewGuiEscape:
DisplayReviewClose:
SetTimer, DisplayReviewObservePointer, Off
Gui, DisplayReview:Destroy
LLARS_DisplayReviewHwnd := 0
Gui, 1:-Disabled
return
