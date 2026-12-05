; Setup-only Watchdog profile importer and conservative pixel detection.
; Profile files are shipped as text and never executed or modified.
LLARS_WatchdogProfilePath()
{
    ; Reuse the already-validated, script-relative guide path. This prevents
    ; identically named scripts in different folders sharing a profile.
    guidePath := LLARS_InstructionsGuidePath()
    if (guidePath = "")
        return ""
    profilePath := StrReplace(guidePath, "Documentation\Script Instructions\", "Documentation\Watchdog\")
    if (profilePath = guidePath)
        return ""
    return RegExReplace(profilePath, "i)[.]txt$", ".json")
}

LLARS_WatchdogHasProfile()
{
    path := LLARS_WatchdogProfilePath()
    return path != "" && FileExist(path) && !InStr(FileExist(path), "D")
}

LLARS_WatchdogReadProfile()
{
    path := LLARS_WatchdogProfilePath()
    if (path = "" || !FileExist(path))
        return ""
    FileRead, contents, %path%
    if (ErrorLevel)
        return ""
    return Trim(contents, "`r`n")
}

LLARS_WatchdogCopy()
{
    global LLARSWatchdogProfileContent
    if (LLARSWatchdogProfileContent = "")
        return false
    Clipboard := LLARSWatchdogProfileContent
    ClipWait, 1
    if (ErrorLevel)
    {
        GuiControl, Watchdog:, LLARSWatchdogCopyStatus, Clipboard unavailable - select and copy the code below instead.
        return false
    }
    GuiControl, Watchdog:, LLARSWatchdogCopyStatus, Copied to clipboard. In RuneScape, press F8 and choose Import.
    return true
}

LLARS_WatchdogShow()
{
    global LLARS_RUNNING, LLARSWatchdogProfileContent, LLARSWatchdogGuiHwnd
    global LLARSWatchdogCode, LLARSWatchdogCopyStatus
    if (LLARS_RUNNING)
        return
    json := LLARS_WatchdogReadProfile()
    if (json = "")
    {
        MsgBox, 0x40030, LLARS Watchdog, This script's Watchdog profile is missing or unreadable. Re-extract the full LLARS package.
        return
    }
    LLARSWatchdogProfileContent := json
    profilePath := LLARS_WatchdogProfilePath()
    SplitPath, profilePath, profileFilename
    profileTitle := RegExReplace(profileFilename, "i)[.]json$", "")
    if (InStr(profilePath, "\Archaeology\"))
        profileTitle := "Archaeology - " . profileTitle
    ; The imported alert name is shown so users can find the right timer to edit.
    ; Profiles are data only; the name is read for display, not executed.
    alertName := profileTitle
    if RegExMatch(json, "i)""name""\s*:\s*""([^""]+)""", alertMatch)
        alertName := alertMatch1
    Gui, Watchdog:Destroy
    Gui, Watchdog:+LastFound +OwnDialogs +AlwaysOnTop +OwnerCombo -ToolWindow +E0x40000 +HwndLLARSWatchdogGuiHwnd
    Gui, Watchdog:Margin, 0, 0
    LLARS_VisualPrepare("Watchdog")
    LLARS_VisualModalHeader("Watchdog", 560, "Watchdog")
    LLARS_VisualCard("Watchdog", 14, 84, 532, 518)
    Gui, Watchdog:Font, s11 Bold c20334E, Segoe UI
    Gui, Watchdog:Add, Text, x28 y96 w504 h25 Center BackgroundTrans, %profileTitle% - Watchdog
    ; One point larger than the previous s9 steps, with space for wrapped lines.
    Gui, Watchdog:Font, s10 Norm c526783, Segoe UI
    Gui, Watchdog:Add, Text, x28 y129 w504 h24 BackgroundTrans, 1. Install and enable Watchdog in the RuneScape Plugin Hub.
    Gui, Watchdog:Add, Text, x28 y155 w504 h24 BackgroundTrans, 2. Press F8, choose Import (top right), and paste the copied code.
    Gui, Watchdog:Add, Text, x28 y183 w504 h40 BackgroundTrans, % "3. Open the imported Watchdog alert: " . alertName
    Gui, Watchdog:Add, Text, x28 y226 w504 h40 BackgroundTrans, 4. In the LAST node, Screen Marker - Colored Box, click the coordinates in its rect field.
    Gui, Watchdog:Add, Text, x28 y272 w504 h40 BackgroundTrans, 5. Draw a new red rectangle to fit your UI, screen size and zoom. Close Watchdog when done.
    Gui, Watchdog:Add, Text, x28 y316 w504 h40 BackgroundTrans, 6. When red appears, capture [Pixel Coordinate] and [Red] INSIDE the box in LLARS Setup.
    Gui, Watchdog:Font, s9 Norm c20334E, Consolas
    Gui, Watchdog:Add, Edit, x28 y366 w504 h137 ReadOnly +VScroll -WantReturn vLLARSWatchdogCode, %json%
    Gui, Watchdog:Font, s9 Norm c2868D9, Segoe UI
    Gui, Watchdog:Add, Text, x28 y518 w504 h23 Center vLLARSWatchdogCopyStatus BackgroundTrans, Copying profile...
    Gui, Watchdog:Font, s10 Bold c24324A, Segoe UI
    Gui, Watchdog:Add, Button, x50 y554 w220 h38 gLLARS_WatchdogCopyButton, Copy Code Again
    Gui, Watchdog:Add, Button, x290 y554 w220 h38 gLLARS_WatchdogCloseButton, Close
    Gui, Watchdog:Show, Center w560 h620, LLARS - Watchdog Setup
    LLARS_VisualFinish("Watchdog")
    LLARS_WatchdogCopy()
    GuiControl, Watchdog:Focus, LLARSWatchdogCode
}

; Returns 1 for confirmed red, 0 for confirmed non-red (foreground or two
; consecutive valid background captures), -1 when sampling is unavailable
; or a background transition has not yet been confirmed. The plugin draws
; INSIDE RuneScape; an external-overlay reader cannot read this marker.
LLARS_WatchdogPixelMatchState(coordinateSection, colorSection, scope := "script")
{
    global LLARS_RUNNING, LLARS_PAUSED, LLARS_RunRuneScapeHwnd, LLARS_RunStartTick
    static lastBackgroundTick := {}, consecutiveRed := {}, consecutiveClear := {}
    if (!LLARS_RUNNING || LLARS_PAUSED || !LLARS_RunRuneScapeHwnd)
        return -1
    hwnd := LLARS_RunRuneScapeHwnd
    if (!DllCall("IsWindow", "Ptr", hwnd) || !LLARS_IsRuneScapeWindow(hwnd))
        return -1

    key := (LLARS_RunStartTick + 0) . "|" . scope . "|" . coordinateSection . "|" . colorSection
    foreground := DllCall("GetForegroundWindow", "Ptr")
    if (foreground = hwnd)
    {
        consecutiveRed[key] := 0
        consecutiveClear[key] := 0
        if !LLARS_ConfigEnabled(coordinateSection, true, scope)
            return -1
        if !LLARS_ConfigEnabled(colorSection, true, scope)
            return -1
        result := LLARS_PixelMatches(coordinateSection, colorSection, scope) ? 1 : 0
        LLARS_WatchdogMarkerDiagnostic(key, result)
        return result
    }
    ; Never trigger from LLARS setup, confirmations or another LLARS window.
    if (foreground)
    {
        foregroundPID := 0
        DllCall("GetWindowThreadProcessId", "Ptr", foreground, "UInt*", foregroundPID)
        if (foregroundPID = DllCall("GetCurrentProcessId", "UInt"))
            return -1
    }
    ; Heavy off-screen GPU capture is attempted at most every 350 ms.
    tick := LLARS_NowMS()
    if (lastBackgroundTick.HasKey(key))
    {
        since := tick - lastBackgroundTick[key]
        if (since >= 0 && since < 350)
            return -1
    }
    lastBackgroundTick[key] := tick
    if (!LLARS_ConfigEnabled(coordinateSection, true, scope) || !LLARS_ConfigEnabled(colorSection, true, scope))
        return -1
    color := LLARS_ConfigReadColor(colorSection, "", scope)
    StringUpper, color, color
    x := Trim(LLARS_ConfigRead(coordinateSection, "x", "", scope))
    y := Trim(LLARS_ConfigRead(coordinateSection, "y", "", scope))
    if (color = "")
        return -1
    if x is not number
        return -1
    if y is not number
        return -1
    method := ""
    verifiedDark := false
    observed := LLARS_CreatorPrintWindowPixel(hwnd, Round(x+0), Round(y+0), method, verifiedDark, true)
    ; Dark pixels are legitimate clear candidates only when independent game
    ; pixels in the SAME captured frame prove it was not an all-black image.
    ; Unavailable captures remain UNKNOWN and can never rearm an alert.
    sampleClass := (observed = "" || (observed = "0x000000" && !verifiedDark)) ? "unavailable" : ((observed = color) ? "red" : (observed = "0x000000" ? "dark-clear" : "other-clear"))
    LLARS_WatchdogCaptureDiagnostic(key, sampleClass, observed, method)
    if (sampleClass = "unavailable")
    {
        consecutiveRed[key] := 0
        consecutiveClear[key] := 0
        return -1
    }
    StringUpper, observed, observed
    StringUpper, color, color
    if (observed != color)
    {
        consecutiveRed[key] := 0
        ; The previous version discarded *all* covered-window non-red reads,
        ; so ResetCheck could not rearm until RuneScape gained focus. Accept
        ; clear only after two distinct, non-throttled capture attempts.
        consecutiveClear[key] := Min(2, consecutiveClear.HasKey(key) ? consecutiveClear[key]+1 : 1)
        if (consecutiveClear[key] < 2)
            return -1
        LLARS_WatchdogMarkerDiagnostic(key, 0)
        return 0
    }
    consecutiveClear[key] := 0
    ; Require two separate valid red captures before acting while covered.
    consecutiveRed[key] := Min(2, consecutiveRed.HasKey(key) ? consecutiveRed[key]+1 : 1)
    if (consecutiveRed[key] < 2)
        return -1
    LLARS_WatchdogMarkerDiagnostic(key, 1)
    return 1
}

; Show only confirmed marker changes. An initial non-red reading is the
; normal waiting state, not an alert that needs a console entry.
LLARS_WatchdogMarkerDiagnostic(key, state)
{
    static lastConfirmed := {}
    if (!lastConfirmed.HasKey(key))
    {
        lastConfirmed[key] := state
        if (state = 1)
            LLARS_DeveloperAction("Watchdog || Red marker detected")
        return
    }
    if (lastConfirmed[key] = state)
        return
    lastConfirmed[key] := state
    if (state = 1)
        LLARS_DeveloperAction("Watchdog || Red marker detected")
    else
        LLARS_DeveloperAction("Watchdog || Red marker cleared; monitoring resumed")
}

; Ignore intermittent covered-window capture misses. Only report a problem
; after 30 uninterrupted seconds without a usable background image, and
; report recovery once a valid background image is obtained again.
LLARS_WatchdogCaptureDiagnostic(key, kind, color, method)
{
    static missingSince := {}, lastSampleTick := {}, warningShown := {}
    if (kind != "unavailable")
    {
        missingSince.Delete(key)
        lastSampleTick.Delete(key)
        if (warningShown.HasKey(key) && warningShown[key])
        {
            warningShown.Delete(key)
            LLARS_DeveloperAction("Watchdog || RuneScape background image available again")
        }
        return
    }
    tick := LLARS_NowMS()
    ; A long gap between capture attempts is not a continuous outage.
    if (!missingSince.HasKey(key) || !lastSampleTick.HasKey(key) || tick < lastSampleTick[key] || tick - lastSampleTick[key] > 5000)
        missingSince[key] := tick
    lastSampleTick[key] := tick
    if (tick - missingSince[key] >= 30000 && (!warningShown.HasKey(key) || !warningShown[key]))
    {
        warningShown[key] := true
        LLARS_DeveloperAction("Watchdog || Can't read RuneScape while covered; checking again")
    }
}
