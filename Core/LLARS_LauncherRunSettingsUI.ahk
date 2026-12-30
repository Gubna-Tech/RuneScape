LLARS_LauncherRunSettingsShow()
{
    global RunSettingsLogout, RunSettingsSleep, RunSettingsChance, RunSettingsMin, RunSettingsMax
    global RunSettingsLeft, RunSettingsTop, RunSettingsRight, RunSettingsBottom, RunSettingsHwnd
    Gui, RunSettings:Destroy
    Gui, RunSettings:New, +Owner1 +OwnDialogs +AlwaysOnTop +HwndRunSettingsHwnd, LLARS Run Settings
    LLARS_VisualPrepare("RunSettings")
    LLARS_VisualModalHeader("RunSettings", 620, "Run Settings")
    Gui, RunSettings:Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, RunSettings:Add, Text, x20 y83 w580 h42 +Wrap, These options apply across LLARS scripts. Both are optional. Restart any open scripts after saving.
    Gui, RunSettings:Font, % LLARS_ThemeFont("s11 Bold c15253E"), Segoe UI
    Gui, RunSettings:Add, Text, x20 y135 w580 h24, Logout after timed runs
    Gui, RunSettings:Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, RunSettings:Add, Checkbox, x20 y165 w580 h25 vRunSettingsLogout , Enable logout after a timed run completes
    Gui, RunSettings:Add, Text, x20 y195 w580 h42 +Wrap, Open the logout menu in your target application yourself. Capture the upper-left and lower-right corners of its logout button.
    Gui, RunSettings:Add, Text, x20 y246 w138 h21, Left (x)
    Gui, RunSettings:Add, Text, x168 y246 w138 h21, Top (y)
    Gui, RunSettings:Add, Text, x316 y246 w138 h21, Right (x)
    Gui, RunSettings:Add, Text, x464 y246 w136 h21, Bottom (y)
    Gui, RunSettings:Add, Edit, x20 y270 w138 h29 vRunSettingsLeft
    Gui, RunSettings:Add, Edit, x168 y270 w138 h29 vRunSettingsTop
    Gui, RunSettings:Add, Edit, x316 y270 w138 h29 vRunSettingsRight
    Gui, RunSettings:Add, Edit, x464 y270 w136 h29 vRunSettingsBottom
    Gui, RunSettings:Add, Button, x20 y309 w280 h35 gRunSettingsCapture, Capture logout rectangle
    Gui, RunSettings:Add, Text, x316 y311 w284 h37 +Wrap, Coordinates are relative to the target window's client area.
    Gui, RunSettings:Font, % LLARS_ThemeFont("s11 Bold c15253E"), Segoe UI
    Gui, RunSettings:Add, Text, x20 y365 w580 h24, Random Sleep
    Gui, RunSettings:Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, RunSettings:Add, Checkbox, x20 y395 w580 h25 vRunSettingsSleep , Enable optional random sleep
    Gui, RunSettings:Add, Text, x20 y425 w580 h41 +Wrap, When a script reaches a Random Sleep step, it may wait for a randomly selected duration within the range below.
    Gui, RunSettings:Add, Text, x20 y477 w180 h21, Chance (percent)
    Gui, RunSettings:Add, Text, x220 y477 w180 h21, Minimum (seconds)
    Gui, RunSettings:Add, Text, x420 y477 w180 h21, Maximum (seconds)
    Gui, RunSettings:Add, Edit, x20 y501 w180 h29 vRunSettingsChance
    Gui, RunSettings:Add, Edit, x220 y501 w180 h29 vRunSettingsMin
    Gui, RunSettings:Add, Edit, x420 y501 w180 h29 vRunSettingsMax
    Gui, RunSettings:Add, Text, x20 y540 w580 h26, Example: 3 percent, 30 to 285 seconds. Both options default to off.
    Gui, RunSettings:Add, Button, x20 y580 w185 h34 gRunSettingsDefaults, Restore defaults
    Gui, RunSettings:Add, Button, x217 y580 w185 h34 gRunSettingsRestore, Restore backup...
    Gui, RunSettings:Add, Button, x414 y580 w186 h34 gRunSettingsHelp, Help
    Gui, RunSettings:Font, % LLARS_ThemeFont("s10 Bold c15253E"), Segoe UI
    Gui, RunSettings:Add, Button, x20 y630 w282 h40 gRunSettingsSave Default, Save run settings
    Gui, RunSettings:Add, Button, x318 y630 w282 h40 gRunSettingsClose, Cancel
    LLARS_RunSettingsLoad()
    Gui, RunSettings:Show, Center w620 h686
    LLARS_VisualFinish("RunSettings")
}

LLARS_RunSettingsLoad(defaults := false)
{
    path := LLARS_PreferencesFile()
    for _, field in [["RunSettingsLogout","Logout","option","false"],["RunSettingsLeft","Logout","xmin",""]
        ,["RunSettingsRight","Logout","xmax",""],["RunSettingsTop","Logout","ymin",""],["RunSettingsBottom","Logout","ymax",""]
        ,["RunSettingsSleep","Random Sleep","option","false"],["RunSettingsChance","Random Sleep","chance",3]
        ,["RunSettingsMin","Random Sleep","min",30000],["RunSettingsMax","Random Sleep","max",285000]]
    {
        value := defaults ? field[4] : LLARS_ConfigReadFile(path,field[2],field[3],field[4])
        if (field[3] = "option")
            value := value = "true" ? 1 : 0
        else if (field[3] = "min" || field[3] = "max")
            value := RegExMatch(value,"^\d+$") ? RTrim(RTrim(Format("{:.3f}",value / 1000),"0"),".") : value
        GuiControl, RunSettings:, % field[1], %value%
    }
    if (!defaults)
    {
        x := LLARS_ConfigReadFile(path,"Logout","x","")
        y := LLARS_ConfigReadFile(path,"Logout","y","")
        if (x != "" && y != "")
        {
            GuiControl, RunSettings:, RunSettingsLeft, %x%
            GuiControl, RunSettings:, RunSettingsRight, %x%
            GuiControl, RunSettings:, RunSettingsTop, %y%
            GuiControl, RunSettings:, RunSettingsBottom, %y%
        }
    }
}

LLARS_RunSettingsCapturePoint(result, ByRef hwnd, ByRef x, ByRef y)
{
    global LLARS_TargetingMode, LLARS_TargetingExe
    if (result != "EndKey:Enter")
        return false
    active := LLARS_TargetingForeground()
    if (!active || (hwnd && hwnd != active))
        return false
    WinGet, proc, ProcessName, ahk_id %active%
    if (LLARS_TargetingMode = "RuneScape")
    {
        WinGetClass, cls, ahk_id %active%
        WinGetTitle, title, ahk_id %active%
        if !(proc = "runescape.exe" || proc = "rs2client.exe" || (proc = "osclient.exe" && cls = "JagWindow")
            || (proc = "runelite.exe" && cls = "SunAwtFrame") || title = "RuneScape")
            return false
    }
    if (LLARS_TargetingMode = "Specific" && proc != LLARS_TargetingExe)
        return false
    MouseGetPos, sx, sy, hovered
    if (DllCall("GetAncestor","Ptr",hovered,"UInt",2,"Ptr") != active)
        return false
    VarSetCapacity(point,8,0)
    NumPut(sx,point,0,"Int"), NumPut(sy,point,4,"Int")
    if !DllCall("ScreenToClient","Ptr",active,"Ptr",&point)
        return false
    VarSetCapacity(rect,16,0)
    if !DllCall("GetClientRect","Ptr",active,"Ptr",&rect)
        return false
    x := NumGet(point,0,"Int"), y := NumGet(point,4,"Int")
    if (x < 0 || y < 0 || x >= NumGet(rect,8,"Int") || y >= NumGet(rect,12,"Int"))
        return false
    hwnd := active
    return true
}

LLARS_RunSettingsCapture()
{
    if !LLARS_TargetingLoad()
    {
        MsgBox, 48, Run Settings, Set a valid Window Targeting mode in Launcher first.
        return
    }
    MsgBox, 65, Capture logout rectangle, Open the logout menu manually in the target window. Hover the first corner and press Enter; then hover the opposite corner and press Enter again. Escape cancels. No clicks or keys are sent by LLARS.
    IfMsgBox, Cancel
        return
    hwnd := 0, ok := false
    previousMode := A_CoordModeMouse
    Gui, 1:+Disabled
    Gui, RunSettings:Hide
    try
    {
        CoordMode, Mouse, Screen
        ToolTip, Focus target and hover the first corner. Press Enter or Esc.
        Input, captureKey, T45, {Enter}{Escape}
        if !LLARS_RunSettingsCapturePoint(ErrorLevel,hwnd,x1,y1)
            return
        KeyWait, Enter
        ToolTip, Hover opposite corner in the same window. Press Enter or Esc.
        Input, captureKey, T45, {Enter}{Escape}
        if !LLARS_RunSettingsCapturePoint(ErrorLevel,hwnd,x2,y2)
            return
        for _, item in [["RunSettingsLeft",Min(x1,x2)],["RunSettingsRight",Max(x1,x2)]
            ,["RunSettingsTop",Min(y1,y2)],["RunSettingsBottom",Max(y1,y2)]]
            GuiControl, RunSettings:, % item[1], % item[2]
        ok := true
    }
    finally
    {
        ToolTip
        CoordMode, Mouse, %previousMode%
        Gui, 1:-Disabled
        Gui, RunSettings:Show
        if (!ok)
            MsgBox, 48, Run Settings, Capture cancelled or the selected point was outside the same target window. Your coordinates were not changed.
    }
}

LLARS_RunSettingsSave()
{
    fields := {}
    for _, control in ["Logout","Left","Right","Top","Bottom","Sleep","Chance","Min","Max"]
    {
        GuiControlGet, value, RunSettings:, RunSettings%control%
        fields[control] := Trim(value)
    }
    for _, side in ["Left","Right","Top","Bottom"]
        if ((fields.Logout || fields[side] != "") && (!RegExMatch(fields[side],"^\d{1,9}$") || fields[side] > 2147483647))
            return LLARS_RunSettingsError("Use non-negative whole-number coordinates. Capture the logout rectangle or enter all four values before enabling logout.")
    if ((fields.Left != "" && fields.Right != "" && fields.Left + 0 > fields.Right + 0)
        || (fields.Top != "" && fields.Bottom != "" && fields.Top + 0 > fields.Bottom + 0))
        return LLARS_RunSettingsError("Left must be no greater than Right, and Top no greater than Bottom.")
    if (!RegExMatch(fields.Chance,"^\d{1,3}$") || fields.Chance + 0 > 100)
        return LLARS_RunSettingsError("Chance must be a whole number from 0 to 100.")
    for _, side in ["Min","Max"]
        if (!RegExMatch(fields[side],"^\d{1,7}(\.\d{1,3})?$") || fields[side] * 1000 > 2147483647)
            return LLARS_RunSettingsError("Enter non-negative seconds with up to three decimal places. The maximum is 2147483.647 seconds.")
    if (fields.Min + 0 > fields.Max + 0)
        return LLARS_RunSettingsError("Minimum sleep cannot be longer than maximum sleep.")
    changes := [{Section:"Logout",Key:"x",Delete:true},{Section:"Logout",Key:"y",Delete:true}
        ,{Section:"Logout",Key:"option",Value:fields.Logout ? "true" : "false"}
        ,{Section:"Logout",Key:"xmin",Value:fields.Left},{Section:"Logout",Key:"xmax",Value:fields.Right}
        ,{Section:"Logout",Key:"ymin",Value:fields.Top},{Section:"Logout",Key:"ymax",Value:fields.Bottom}
        ,{Section:"Random Sleep",Key:"option",Value:fields.Sleep ? "true" : "false"}
        ,{Section:"Random Sleep",Key:"chance",Value:fields.Chance + 0}
        ,{Section:"Random Sleep",Key:"min",Value:Round(fields.Min * 1000)}
        ,{Section:"Random Sleep",Key:"max",Value:Round(fields.Max * 1000)}]
    if !LLARS_PreferencesCommit(changes,error)
        return LLARS_RunSettingsError(error != "" ? error : "Could not save settings.")
    Gui, RunSettings:Destroy
    MsgBox, 64, LLARS Run Settings, Run settings saved. Restart any open scripts before using the updated settings.
}

LLARS_RunSettingsError(message)
{
    MsgBox, 48, LLARS Run Settings, %message%
    return false
}

RunSettingsCapture:
LLARS_RunSettingsCapture()
return

RunSettingsDefaults:
LLARS_RunSettingsLoad(true)
return

RunSettingsHelp:
if LLARS_HelpOpen("run-settings","RunSettings")
{
    Gui, RunSettings:Hide
    LLARS_HelpRaiseForStudio()
}
return

RunSettingsRestore:
MsgBox, 52, Restore configuration backup, Restore the latest configuration and notes backup? This replaces saved settings and script-local configuration values in that backup. Close running scripts first; unsaved edits in this window will be discarded.
IfMsgBox, No
    return
if !LLARS_RunConfigRestore(A_ScriptDir,true,restoreError)
{
    LLARS_RunSettingsError(restoreError)
    return
}
MsgBox, 64, Restore configuration backup, Backup restored. Launcher will reopen with the restored settings.
Reload
return

RunSettingsSave:
LLARS_RunSettingsSave()
return

RunSettingsClose:
RunSettingsGuiClose:
RunSettingsGuiEscape:
Gui, RunSettings:Destroy
return
