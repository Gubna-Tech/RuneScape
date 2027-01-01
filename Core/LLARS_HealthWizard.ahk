; Launcher-owned passive checks. No input is sent and no diagnostic repair is automatic.
LLARS_HealthFindings()
{
    global LLARSSelectorHwnd, LLARS_ScriptBackupScanQueue, LLARS_HealthLastVerify, LLARS_HealthWriteCheck
    rows := []
    missing := 0
    for _, relative in ["VERSION","Core\LLARS_RequiredFiles.manifest","Core\LLARS_ScriptBootstrap.ahk","Core\LLARS_HelpArticles.dat","Scripts","Scripts - Menu Entry Swapper"]
        if !FileExist(A_ScriptDir . "\" . relative)
            missing++
    rows.Push({Name:"Installation",State:missing?"Review":"Available",Detail:missing ? missing . " essential paths are missing. Use Verify Files to inspect the complete installation." : "Essential project paths exist. Full manifest, encoding and vendor hashes have not been checked here.",Action:"Verify Files",Route:"verify"})
    cfg := LLARS_PreferencesFile(), root := LLARS_StorageRoot()
    storageOK := root!="" && FileExist(cfg) && !InStr(FileExist(cfg),"D") && !LLARS_StorageReparse(root) && !LLARS_StorageReparse(cfg)
    schema := storageOK ? LLARS_GetConfigSchemaFromFile(cfg) : 0
    current := LLARS_ConfigSchemaCurrent()
    rows.Push({Name:"Local storage",State:storageOK && schema=current?"Available":"Review",Detail:storageOK ? "Local AppData preferences exist. Schema " . schema . " / " . current . ". Write access and saved-copy contents have not been tested." : "Local AppData preferences are missing or unavailable. Reopen Launcher or review storage help; no files have been repaired.",Action:"Storage help",Route:"storage"})
    if IsObject(LLARS_HealthWriteCheck)
    {
        rows[2].Detail .= " Last explicit temporary write/read/delete test: " . LLARS_HealthWriteCheck.When . " — " . (LLARS_HealthWriteCheck.OK ? "passed." : "failed.")
        if !LLARS_HealthWriteCheck.OK
            rows[2].State := "Review"
    }
    mode := LLARS_AHI_Mode(A_ScriptDir)
    unconfirmed := LLARS_AHI_StandardUnconfirmed(A_ScriptDir)
    mouse := !!LLARS_AHI_IsReady("mouse"), keyboard := !!LLARS_AHI_IsReady("keyboard")
    if unconfirmed
        input := {Name:"Input backend",State:"Review",Detail:"A previous Standard setting was not explicitly approved. AHI remains required.",Action:"Input Settings",Route:"input"}
    else if (mode="standard")
        input := {Name:"Input backend",State:"Selected",Detail:"Standard input is explicitly selected. No physical input test was performed.",Action:"Input Settings",Route:"input"}
    else
        input := {Name:"Input backend",State:mouse&&keyboard?"Available":"Review",Detail:"AHI routes in this Launcher: mouse " . (mouse?"ready":"not ready") . "; keyboard " . (keyboard?"ready":"not ready") . ". This is not a click or keyboard delivery test.",Action:"Input Settings",Route:"input"}
    library := LLARS_AHI_LibraryReady(A_ScriptDir)
    ks := LLARS_AHI_ServiceState("keyboard"), ms := LLARS_AHI_ServiceState("mouse")
    input.Detail .= " Packaged AHI runtime files: " . (library ? "present" : "missing") . "; Windows service status: keyboard " . LLARS_AHI_ServiceStateText(ks) . ", mouse " . LLARS_AHI_ServiceStateText(ms) . ". Service state is advisory, not proof of input delivery."
    if (mode!="standard" && !library)
        input.State := "Review"
    rows.Push(input)
    seen := {}, invalid := 0
    for _, section in LLARS_LauncherHotkeysSections()
    {
        value := LLARS_ConfigReadFile(cfg,section,"hotkey","")
        value := Trim(value)
        StringLower, key, value
        if (!LLARS_LauncherHotkeysValid(value) || seen.HasKey(key))
            invalid++
        else
            seen[key] := true
    }
    rows.Push({Name:"Global hotkeys",State:invalid?"Review":"Available",Detail:invalid ? invalid . " binding(s) are missing, invalid or duplicate. Review all shared shortcuts before running." : "All five shared bindings have valid syntax and distinct stored values. Windows or application conflicts have not been tested.",Action:"Global Hotkeys",Route:"hotkeys"})
    work := LLARS_DpiWorkArea(LLARSSelectorHwnd)
    display := LLARS_ReadinessContext()
    rows.Push(LLARS_HealthTargetFinding(display,work,LLARS_DpiAwarenessText(LLARSSelectorHwnd)))
    pending := IsObject(LLARS_ScriptBackupScanQueue) ? LLARS_ScriptBackupScanQueue.Length() : 0
    rows.Push({Name:"Script configurations",State:"Not tested",Detail:"Review readiness and saved copies per script in Configuration Studio." . (pending?" Background save-copy queue: " . pending . " remaining.": " No pending queue entries observed.") . " This does not establish that backups exist.",Action:"Configuration Studio",Route:"configs"})
    history := LLARS_HistoryConfig(A_ScriptDir)
    rows.Push({Name:"Run history",State:"Not tested",Detail:"History setting: " . (history.enabled?"on":"off") . ". Local history folder " . (history.folder!="" && InStr(FileExist(history.folder),"D")?"exists":"not present") . ". Session files and runtime warnings have not been inspected.",Action:"Script Insights",Route:"history"})
    protection := LLARS_RecoveryFolder(), copies := 0
    if (protection!="" && !LLARS_StorageReparse(protection) && !LLARS_StorageReparse(protection . "\Backups"))
        Loop, Files, % protection . "\Backups\*", D
        {
            if (!RegExMatch(A_LoopFileName,"^[0-9a-f]{32}$") || LLARS_StorageReparse(A_LoopFileFullPath))
                continue
            summary := A_LoopFileFullPath . "\Summary.ini"
            if LLARS_StorageReparse(summary)
                continue
            IniRead, status, %summary%, Result, Status, -
            if (status="OK")
                copies++
        }
    rows.Push({Name:"Recovery copies",State:copies?"Not tested":"Review",Detail:copies . " completed recovery receipt(s) found in Local AppData. Contents not verified; a separate-drive backup is still recommended.",Action:"Updates and Recovery",Route:"recovery"})
    if IsObject(LLARS_HealthLastVerify)
    {
        last := LLARS_HealthLastVerify
        if (!missing && last.State="FAIL")
            rows[1].State := "Review"
        rows[1].Detail .= " Last full check: " . last.When . " (local), " . last.State . ", " . last.Issues . " issue(s)."
    }
    return LLARS_HealthExplain(rows)
}

LLARS_HealthTargetFinding(display, work, awareness)
{
    ; Missing observations are not evidence of an invalid saved setting.
    status := display.Status
    mode := display.Mode="RuneScape" ? "RuneScape" : (display.Mode="Specific" ? "Specific application" : (display.Mode="Multiple" ? "Multiple applications" : "Unrecognized"))
    row := {Name:"Target and display",Label:"Target window and display",State:"Not tested",Action:"Check display and target",Route:"display"}
    row.Detail := "Saved mode: " . mode . ". " . display.Summary
        . " Launcher monitor: " . (work.scale ? work.scale . "%" : "unknown") . ". DPI context: " . awareness . "."
    if (status="Observed")
        row.Detail .= " Target DPI: " . (display.DPI ? display.DPI : "unknown") . "."
    row.Detail .= " No clicks, coordinates or overlays tested."
    if (status="Invalid target")
    {
        row.State := "Review", row.Action := "Review Window Targeting", row.Route := "target"
        row.Summary := display.Summary
        row.Next := "Open Window Targeting, choose a supported mode and save it. For Specific application, enter a valid executable name."
    }
    else if (status="Manual target")
    {
        row.State := "Selected"
        row.Summary := "Multiple applications mode is selected. No single application is required by this setting."
        row.Next := "Verify the intended application and any saved positions in the script's Setup before running."
    }
    else if (status="Not found")
    {
        row.Summary := "Your targeting setting is valid. The intended window was not visible during the check. This is normal if it is closed or minimized."
        row.Next := "Open or restore the intended application, then choose Recheck. Check display and target for more details; review saved positions in Setup."
    }
    else if (status="Multiple matches")
    {
        row.Summary := display.Matches . " matching windows are visible. The setting is valid, but the check cannot identify which window you intend to use."
        row.Next := "Keep the intended client visible and minimize other matching windows if needed. Recheck, then verify positions in Setup."
    }
    else if (status="Observed")
    {
        scale := display.Scale ? display.Scale . "%" : "unknown"
        if (display.Scale && display.DPI && work.scale)
            row.State := "Available"
        row.Summary := "One matching window found: " . display.Width . " × " . display.Height . " client units, display scale " . scale . "."
        if (row.State!="Available")
            row.Summary .= " Some DPI or scale information is unavailable."
        row.Next := "No targeting change is indicated. Use Check display and target for details and verify saved positions in the script's Setup."
    }
    else
    {
        row.Summary := display.Summary . " The saved targeting setting may still be correct."
        row.Next := "Restore the intended window and Recheck. If the size is still unavailable, use Check display and target and review Window Targeting."
    }
    return row
}

LLARS_HealthReport(rows, selected)
{
    FormatTime, now,, yyyy-MM-dd HH:mm:ss
    report := "LLARS Health and Diagnostics | " . now . " (local time)`r`n"
    report .= "Passive observations only; no physical input or script executed.`r`n"
    for _, index in selected
        if rows.HasKey(index)
        {
            row := rows[index]
            report .= "`r`n" . row.Label . " (" . row.Name . ") — " . LLARS_HealthStatus(row.State) . "`r`n" . row.Summary . "`r`nNext: " . row.Next . "`r`nTechnical: " . row.Detail . "`r`n"
        }
    return report
}

LLARS_HealthStatus(state)
{
    return state="Review" ? "Needs attention" : (state="Available" ? "Basic check OK" : (state="Selected" ? "Your choice" : "Check manually"))
}

LLARS_HealthExplain(rows)
{
    global LLARS_HealthLastVerify
    r := rows[1]
    r.Label := "Program files"
    r.Summary := r.State="Review" ? "Some required files may be missing or damaged. LLARS may not work correctly until they are restored." : "The main LLARS files are present. This is a quick check, not a complete inspection of every file."
    if IsObject(LLARS_HealthLastVerify)
        r.Summary .= LLARS_HealthLastVerify.State="PASS" ? " The last full verification passed." : " The last full verification reported problems."
    r.Next := r.State="Review" ? "Choose Verify Files. If problems are confirmed, follow its repair guidance and extract a clean release." : "Choose Verify Files for a full check if you suspect a damaged download. It may take a moment."
    r.Action := "Verify all files"
    r := rows[2]
    r.Label := "Your saved settings"
    r.Summary := r.State="Available" ? "LLARS found its shared settings on this PC in Windows Local AppData. They stay separate from the downloaded project." : "LLARS could not confirm that its shared settings are available and in the expected format."
    r.Next := r.State="Available" ? "Nothing to change here. Use Configuration Studio to review saved copies of individual scripts." : "Read storage help before changing files. Reopen Launcher after checking that Local AppData is available."
    r.Action := "Test saved-settings folder"
    r.Route := "storageprobe"
    r.Next .= " Use the button below to check temporary write access without changing settings."
    r := rows[3]
    r.Label := "Mouse and keyboard"
    r.Summary := r.State="Review" ? "LLARS cannot confirm that the required mouse and keyboard connections are available. Scripts may be blocked." : (r.State="Selected" ? "You deliberately chose Standard input, which uses AutoHotkey instead of the recommended AHI connection." : "The AutoHotInterception (AHI) mouse and keyboard connections are available in this Launcher.")
    r.Next := r.State="Review" ? "Open Input Settings. Read the status and choose Test AHI. If the test fails, follow the repair guidance there." : (r.State="Selected" ? "Open Input Settings if you want to review your choice. No live input delivery has been tested here." : "Open Input Settings and use Test AHI to check the connection. Availability alone does not prove every click will work.")
    r.Action := "Open Input Settings"
    r := rows[4]
    r.Label := "Shared shortcuts"
    r.Summary := r.State="Review" ? "Some of the keys LLARS uses for shared actions are missing, invalid or assigned more than once." : "The five shared shortcuts have recognized key names and distinct saved values."
    r.Next := r.State="Review" ? "Open Global Hotkeys and fix the missing or repeated assignments. Make sure you know the pause and exit keys." : "Review Global Hotkeys so you know how to start, pause, resume and stop. Check that another application does not use the same keys."
    r.Action := "Review Global Hotkeys"
    r := rows[6]
    r.Label := "Individual script setup"
    r.Summary := "LLARS scripts can need their own hotkeys, positions, colors or timers. This quick health check does not inspect every script."
    r.Next := "Open Configuration Studio. Use the Needs attention filter to find missing setup values; select a script to review or recover a saved copy."
    r.Action := "Open Configuration Studio"
    r := rows[7]
    r.Label := "Saved run reports"
    r.Summary := InStr(r.Detail,"History setting: on.") ? "Script Insights is set to keep finished run reports on this PC. It is normal to have no reports before your first run." : "Saving new Script Insights reports is turned off. Previous reports may still be available."
    r.Next := "Open Script Insights to review past runs or change the history setting. It is optional and does not affect whether a script is ready."
    r.Action := "Open Script Insights"
    r := rows[8]
    r.Label := "Recovery and backups"
    r.Summary := r.State="Review" ? "No completed full recovery copy was found. Personal Library copies alone are not a full backup." : "Completed recovery receipts were found. This quick review has not checked their file contents."
    r.Next := "Open Updates and Recovery to create or verify a full recovery copy. Keep an additional backup on another drive."
    r.Action := "Open Updates and Recovery"
    return rows
}

LLARS_HealthOpen()
{
    global LLARS_HealthHwnd, LLARS_HealthRows, LLARS_HealthTechnical, LLARS_HealthListHwnd, HealthList, HealthObserved, HealthReview, HealthUntested
    global HealthLead, HealthTitle, HealthStatus, HealthMeaningLabel, HealthMeaning, HealthDetail, HealthNextLabel, HealthNext, HealthAction, HealthTechnicalButton
    if (LLARS_HealthHwnd && DllCall("IsWindow","Ptr",LLARS_HealthHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_HealthHwnd
        return
    }
    LLARS_HealthTechnical := false
    Gui, HealthCenter:New, +Owner1 +AlwaysOnTop +OwnDialogs +HwndLLARS_HealthHwnd, LLARS - Health and Diagnostics
    LLARS_VisualPrepare("HealthCenter")
    LLARS_VisualModalHeader("HealthCenter",940,"Health and Diagnostics")
    LLARS_VisualCard("HealthCenter",14,85,294,83)
    LLARS_VisualCard("HealthCenter",323,85,294,83)
    LLARS_VisualCard("HealthCenter",632,85,294,83)
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, HealthCenter:Add, Text, x24 y95 w274 h24 Center BackgroundTrans, Needs attention
    Gui, HealthCenter:Add, Text, x333 y95 w274 h24 Center BackgroundTrans, Basic checks OK
    Gui, HealthCenter:Add, Text, x642 y95 w274 h24 Center BackgroundTrans, Manual checks / choices
    Gui, HealthCenter:Font, % "s20 Bold c" . LLARS_ThemeSetupStatus("Invalid"), Segoe UI
    Gui, HealthCenter:Add, Text, x24 y121 w274 h37 Center vHealthReview BackgroundTrans, -
    Gui, HealthCenter:Font, % "s20 Bold c" . LLARS_ThemeSetupStatus("Ready"), Segoe UI
    Gui, HealthCenter:Add, Text, x333 y121 w274 h37 Center vHealthObserved BackgroundTrans, -
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s20 Bold"), Segoe UI
    Gui, HealthCenter:Add, Text, x642 y121 w274 h37 Center vHealthUntested BackgroundTrans, -
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s11 Norm"), Segoe UI
    Gui, HealthCenter:Add, Text, x22 y181 w896 h46 +Wrap BackgroundTrans vHealthLead, Select a check to see what it means and what to do next.
    LLARS_VisualCard("HealthCenter",14,233,380,360)
    LLARS_VisualCard("HealthCenter",406,233,520,360)
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, HealthCenter:Add, Text, x28 y245 w352 h26 BackgroundTrans, Choose a check
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, HealthCenter:Add, ListView, x28 y277 w352 h276 vHealthList hwndLLARS_HealthListHwnd gHealthSelection AltSubmit -Multi NoSortHdr +LV0x10000, Check|Status
    Gui, HealthCenter:Add, Text, x28 y562 w352 h24 BackgroundTrans, Select a row to see the next step.
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s15 Bold"), Segoe UI
    Gui, HealthCenter:Add, Text, x422 y245 w488 h30 BackgroundTrans vHealthTitle
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, HealthCenter:Add, Text, x422 y279 w488 h23 BackgroundTrans vHealthStatus
    Gui, HealthCenter:Add, Text, x422 y312 w488 h22 BackgroundTrans vHealthMeaningLabel, What this means
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s11 Norm"), Segoe UI
    Gui, HealthCenter:Add, Text, x422 y337 w488 h81 +Wrap BackgroundTrans vHealthMeaning
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, HealthCenter:Add, Edit, x422 y337 w488 h81 Hidden ReadOnly +Wrap +VScroll -WantReturn vHealthDetail
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, HealthCenter:Add, Text, x422 y418 w488 h22 BackgroundTrans vHealthNextLabel, What to do next
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s11 Norm"), Segoe UI
    Gui, HealthCenter:Add, Text, x422 y442 w488 h79 +Wrap BackgroundTrans vHealthNext
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, HealthCenter:Add, Button, x422 y539 w300 h39 vHealthAction gHealthOpenAction, Open related tool
    Gui, HealthCenter:Add, Button, x732 y539 w178 h39 vHealthTechnicalButton gHealthTechnical, Technical details
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, HealthCenter:Add, Text, x22 y604 w896 h42 +Wrap BackgroundTrans, This screen does not run scripts or send input. Basic checks cannot guarantee that a script is configured for your game window.
    Gui, HealthCenter:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, HealthCenter:Add, Button, x18 y653 w217 h38 gHealthRefresh, Recheck
    Gui, HealthCenter:Add, Button, x247 y653 w217 h38 gHealthReport, Preview health report
    Gui, HealthCenter:Add, Button, x476 y653 w217 h38 gHealthHelp, Help
    Gui, HealthCenter:Add, Button, x705 y653 w217 h38 gHealthClose, Close
    Gui, 1:+Disabled
    Gui, HealthCenter:Show, w940 h707 Center
    LLARS_VisualFinish("HealthCenter")
    LLARS_HealthRefresh(false)
}

LLARS_HealthRefresh(preserve := true)
{
    global LLARS_HealthRows, LLARS_HealthHwnd, LLARS_HealthBuilding, LLARS_HealthListHwnd
    if (LLARS_HealthBuilding || !LLARS_HealthHwnd || !DllCall("IsWindow","Ptr",LLARS_HealthHwnd))
        return false
    previousCritical := A_IsCritical
    Critical, On
    LLARS_HealthBuilding := true
    updated := false, redraw := false
    try
    {
        Gui, HealthCenter:Default
        Gui, HealthCenter:ListView, HealthList
        previous := preserve ? LV_GetNext() : 0
        rows := LLARS_HealthFindings()
        ; A finding can call other code. Rebind the actual list before updating it.
        Gui, HealthCenter:Default
        Gui, HealthCenter:ListView, HealthList
        GuiControl, HealthCenter:-Redraw, HealthList
        redraw := true
        LV_Delete(), review := 0, observed := 0, firstIssue := 0, firstManual := 0
        for index, item in rows
        {
            if (LV_Add("",item.Label,LLARS_HealthStatus(item.State))!=index)
                throw Exception("Could not populate the health check list.")
            review += item.State="Review", observed += item.State="Available"
            if (item.State="Review" && !firstIssue)
                firstIssue := index
            if (item.State!="Review" && item.State!="Available" && !firstManual)
                firstManual := index
        }
        if (LV_GetCount()!=rows.Length())
            throw Exception("The health check list is incomplete.")
        LLARS_HealthRows := rows
        LV_ModifyCol(1,200), LV_ModifyCol(2,149)
        selected := rows.HasKey(previous) ? previous : (firstIssue ? firstIssue : (firstManual ? firstManual : 1))
        LV_Modify(selected,"Select Focus Vis")
        GuiControl, HealthCenter:, HealthObserved, %observed%
        GuiControl, HealthCenter:, HealthReview, %review%
        GuiControl, HealthCenter:, HealthUntested, % rows.Length()-review-observed
        lead := review ? "Start with anything marked Needs attention. Select each check for an explanation and a button to open the right tool." : "No problem was found in the quick checks. Review the manual checks before running a script; select any row for guidance."
        GuiControl, HealthCenter:, HealthLead, %lead%
        updated := true
    }
    catch e
    {
        if (redraw)
        {
            Gui, HealthCenter:Default
            Gui, HealthCenter:ListView, HealthList
            LV_Delete()
            LLARS_HealthRows := []
            for _, control in ["HealthObserved","HealthReview","HealthUntested"]
                GuiControl, HealthCenter:, %control%, -
        }
        GuiControl, HealthCenter:, HealthLead, % "Health checks could not be refreshed. Select Recheck to try again. " . e.Message
    }
    finally
    {
        if (redraw)
            GuiControl, HealthCenter:+Redraw, HealthList
        Gui, 1:Default
        LLARS_HealthBuilding := false
        Critical, %previousCritical%
    }
    LLARS_HealthSelect()
    LLARS_VisualPaintReady(LLARS_HealthHwnd)
    return updated
}

LLARS_HealthSelect()
{
    global LLARS_HealthRows, LLARS_HealthHwnd, LLARS_HealthTechnical, LLARS_HealthBuilding
    if (LLARS_HealthBuilding || !LLARS_HealthHwnd || !DllCall("IsWindow","Ptr",LLARS_HealthHwnd))
        return ""
    Gui, HealthCenter:Default
    Gui, HealthCenter:ListView, HealthList
    index := LV_GetNext()
    Gui, 1:Default
    if (!IsObject(LLARS_HealthRows) || !LLARS_HealthRows.HasKey(index))
    {
        GuiControl, HealthCenter:Disable, HealthAction
        GuiControl, HealthCenter:Disable, HealthTechnicalButton
        GuiControl, HealthCenter:, HealthTitle, Select a check
        for _, control in ["HealthStatus","HealthMeaning","HealthDetail","HealthNext"]
            GuiControl, HealthCenter:, %control%, % ""
        GuiControl, HealthCenter:, HealthAction, Open related tool
        return ""
    }
    GuiControl, HealthCenter:Enable, HealthAction
    GuiControl, HealthCenter:Enable, HealthTechnicalButton
    row := LLARS_HealthRows[index]
    GuiControl, HealthCenter:, HealthTitle, % row.Label
    GuiControl, HealthCenter:, HealthStatus, % LLARS_HealthStatus(row.State)
    color := LLARS_ThemeSetupStatus(row.State="Available"?"Ready":(row.State="Review"?"Invalid":"Unknown"))
    Gui, HealthCenter:Font, % "s10 Bold c" . color, Segoe UI
    GuiControl, HealthCenter:Font, HealthStatus
    GuiControl, HealthCenter:, HealthMeaningLabel, % LLARS_HealthTechnical?"Technical observation":"What this means"
    GuiControl, HealthCenter:, HealthMeaning, % row.Summary
    GuiControl, HealthCenter:, HealthDetail, % row.Detail
    GuiControl, % "HealthCenter:" . (LLARS_HealthTechnical ? "Hide" : "Show"), HealthMeaning
    GuiControl, % "HealthCenter:" . (LLARS_HealthTechnical ? "Show" : "Hide"), HealthDetail
    GuiControl, HealthCenter:, HealthNext, % row.Next
    GuiControl, HealthCenter:, HealthAction, % row.Action
    GuiControl, HealthCenter:, HealthTechnicalButton, % LLARS_HealthTechnical?"Plain language":"Technical details"
    return row.Route
}

LLARS_HealthVerify()
{
    global LLARS_HealthHwnd
    GuiControl, HealthCenter:, HealthLead, Checking the complete installation. Please wait; no files will be repaired automatically.
    Gui, HealthCenter:+Disabled
    DllCall("user32\RedrawWindow","Ptr",LLARS_HealthHwnd,"Ptr",0,"Ptr",0,"UInt",0x185)
    try
        LLARS_GuideRoute("verify")
    catch e
        MsgBox, 0x40030, Health and Diagnostics, The full check could not finish. Try Verify LLARS Files in Maintenance.
    finally
    {
        Gui, HealthCenter:-Disabled
        LLARS_HealthRefresh()
        WinActivate, % "ahk_id " . LLARS_HealthHwnd
    }
}

LLARS_HealthClose()
{
    global LLARS_HealthHwnd, LLARS_HealthListHwnd
    Gui, 1:-Disabled
    Gui, HealthCenter:Destroy
    LLARS_HealthHwnd := 0, LLARS_HealthListHwnd := 0
    Gui, 1:Default
    LLARS_VisualPruneButtonRegistry()
}

LLARS_HealthReportOpen()
{
    global LLARS_HealthRows, LLARS_HealthReportBuilding, LLARS_HealthReportSignature, HealthReportCategories
    global HealthReportPreview, HealthReportSaveButton, HealthReportCopyButton, HealthReportCloseButton, HealthReportCount
    LLARS_HealthReportBuilding := true, LLARS_HealthReportSignature := "-"
    Gui, HealthReport:Destroy
    Gui, HealthReport:New, +OwnerHealthCenter +OwnDialogs +AlwaysOnTop, LLARS - Health report
    LLARS_VisualPrepare("HealthReport")
    LLARS_VisualModalHeader("HealthReport",910,"Health report")
    LLARS_VisualCard("HealthReport",14,85,882,83)
    Gui, HealthReport:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, HealthReport:Add, Text, x28 y98 w854 h26 BackgroundTrans, Review the report before saving or copying
    Gui, HealthReport:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, HealthReport:Add, Text, x28 y127 w854 h30 +Wrap BackgroundTrans, Tick the checks to include. No private setup values are included and nothing is uploaded.
    LLARS_VisualCard("HealthReport",14,181,268,356)
    LLARS_VisualCard("HealthReport",294,181,602,356)
    Gui, HealthReport:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, HealthReport:Add, Text, x28 y193 w240 h24 BackgroundTrans, Include in report
    Gui, HealthReport:Add, Text, x308 y193 w574 h24 BackgroundTrans vHealthReportCount, Report preview
    Gui, HealthReport:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, HealthReport:Add, ListView, x28 y222 w240 h296 vHealthReportCategories gHealthReportSelection AltSubmit Checked NoSort -Multi, Check
    Gui, HealthReport:Default
    Gui, HealthReport:ListView, HealthReportCategories
    for _, row in LLARS_HealthRows
        LV_Add("Check",row.Label)
    LV_ModifyCol(1,220)
    Gui, HealthReport:Add, Edit, x308 y222 w574 h296 ReadOnly +Wrap +VScroll vHealthReportPreview
    Gui, HealthReport:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, HealthReport:Add, Button, x18 y551 w284 h40 vHealthReportSaveButton gHealthReportSave, Save as text
    Gui, HealthReport:Add, Button, x313 y551 w284 h40 vHealthReportCopyButton gHealthReportCopy, Copy report
    Gui, HealthReport:Add, Button, x608 y551 w284 h40 vHealthReportCloseButton gHealthReportClose, Close
    Gui, HealthCenter:+Disabled
    Gui, HealthReport:Show, w910 h607 Center
    LLARS_VisualFinish("HealthReport")
    LLARS_HealthReportBuilding := false
    LLARS_HealthReportUpdate()
    GuiControl, HealthReport:Focus, HealthReportCloseButton
    LLARS_HealthReportDeselect()
    Gui, 1:Default
}

LLARS_HealthReportDeselect()
{
    GuiControlGet, reader, HealthReport:Hwnd, HealthReportPreview
    if reader
    {
        DllCall("user32\SendMessageW","Ptr",reader,"UInt",0xB1,"Ptr",0,"Ptr",0)
        DllCall("user32\SendMessageW","Ptr",reader,"UInt",0x115,"Ptr",6,"Ptr",0)
    }
}

LLARS_HealthReportUpdate()
{
    global LLARS_HealthRows, LLARS_HealthReportBuilding, LLARS_HealthReportSignature, healthReportText
    if LLARS_HealthReportBuilding
        return
    Gui, HealthReport:Default
    Gui, HealthReport:ListView, HealthReportCategories
    selected := [], index := 0, signature := ""
    while (index := LV_GetNext(index,"Checked"))
        selected.Push(index), signature .= index . ","
    Gui, 1:Default
    if (signature=LLARS_HealthReportSignature)
        return
    LLARS_HealthReportSignature := signature
    healthReportText := selected.Length() ? LLARS_HealthReport(LLARS_HealthRows,selected) : ""
    GuiControl, HealthReport:, HealthReportPreview, % healthReportText!=""?healthReportText:"Select one or more checks to generate a report."
    GuiControl, HealthReport:, HealthReportCount, % "Report preview  /  " . selected.Length() . " of " . LLARS_HealthRows.Length() . " checks"
    command := selected.Length() ? "HealthReport:Enable" : "HealthReport:Disable"
    GuiControl, %command%, HealthReportSaveButton
    GuiControl, %command%, HealthReportCopyButton
    LLARS_HealthReportDeselect()
}

LLARS_HealthReportClose()
{
    global LLARS_HealthHwnd, LLARS_HealthReportBuilding, LLARS_HealthReportSignature, healthReportText
    LLARS_HealthReportBuilding := true, LLARS_HealthReportSignature := ""
    Gui, HealthCenter:-Disabled
    Gui, HealthReport:Destroy
    healthReportText := ""
    if (LLARS_HealthHwnd && DllCall("IsWindow","Ptr",LLARS_HealthHwnd))
        WinActivate, % "ahk_id " . LLARS_HealthHwnd
    LLARS_VisualPruneButtonRegistry()
    Gui, 1:Default
}

LLARS_GuideRoute(route)
{
    global
    Gui, 1:Default
    if (route="input")
        Gosub, HubSettingsInput
    else if (route="target")
        LLARS_TargetingShow()
    else if (route="display")
        LLARS_DisplayReviewOpen()
    else if (route="hotkeys")
        LLARS_LauncherHotkeysShow()
    else if (route="run")
        LLARS_LauncherRunSettingsShow()
    else if (route="configs")
        LLARS_CSOpen()
    else if (route="library")
        LLARS_HubPage("Library")
    else if (route="history")
        Gosub, LLARS_HistoryOpenLabel
    else if (route="recovery")
        LLARS_RecoveryOpen()
    else if (route="health")
        LLARS_HealthOpen()
    else if (route="verify")
    {
        Gosub, HubSettingsVerify
        if IsObject(verifyResult)
        {
            FormatTime, checkedAt,, yyyy-MM-dd HH:mm:ss
            LLARS_HealthLastVerify := {State:verifyResult.Status,Issues:verifyResult.IssueCount,When:checkedAt}
        }
    }
}

LLARS_GuideWindow(name)
{
    previousHidden := A_DetectHiddenWindows
    DetectHiddenWindows, On
    Gui, %name%:+LastFoundExist
    hwnd := WinExist()
    DetectHiddenWindows, %previousHidden%
    return hwnd
}

LLARS_GuideDialogs(route)
{
    if (route="input")
        return ["21"]
    if (route="hotkeys")
        return ["LauncherHotkeys"]
    if (route="run")
        return ["RunSettings"]
    if (route="target")
        return ["Targeting"]
    if (route="display")
        return ["DisplayReview"]
    if (route="configs")
        return ["ConfigStudio","CSWorkspace","CSCopies","CSCompare","WorkspaceReview","WorkspaceShared","CSProfileEdit","SetupReview","RunSettings"]
    if (route="history")
        return ["InsightsHistory"]
    if (route="recovery")
        return ["ReleaseRecovery","PersonalLibrary","PersonalSnapshots"]
    if (route="health")
        return ["HealthCenter"]
    if (route="help" || route="storage")
        return ["LLARSHelp"]
    return []
}

LLARS_GuideHandoff(parent,route,topic := "")
{
    global LLARS_GuideFrames
    if (parent!="SetupWizard" && parent!="HealthCenter")
        return false
    hwnd := LLARS_GuideWindow(parent)
    if !hwnd
        return false
    if !IsObject(LLARS_GuideFrames)
        LLARS_GuideFrames := []
    if (LLARS_GuideFrames.Length() && LLARS_GuideFrames[LLARS_GuideFrames.Length()].Parent=parent)
        return false
    frame := {Parent:parent,Hwnd:hwnd,Route:route,Busy:true,Quiet:0,Dialogs:LLARS_GuideDialogs(route)}
    LLARS_GuideFrames.Push(frame)
    Gui, %parent%:Hide
    if (route="library")
    {
        LLARS_GuideLibraryMode(true)
        LLARS_GuideRoute("library")
        frame.Busy := false
        return true
    }
    try
    {
        if (route="help" || route="storage")
        {
            LLARS_HelpOpen(route="storage"?"backup-restore":topic)
            LLARS_HelpRaiseForStudio()
        }
        else
            LLARS_GuideRoute(route)
    }
    catch e
        MsgBox, 0x40030, LLARS, Could not open the requested tool. Return to the guide and try again.
    finally
    {
        frame.Busy := false
        SetTimer, LLARS_GuideTick, 120
        LLARS_GuideTick()
    }
    return true
}

LLARS_GuideTick()
{
    global LLARS_GuideFrames
    if (!IsObject(LLARS_GuideFrames) || !LLARS_GuideFrames.Length())
    {
        SetTimer, LLARS_GuideTick, Off
        return
    }
    frame := LLARS_GuideFrames[LLARS_GuideFrames.Length()]
    if (frame.Busy || frame.Route="library")
        return
    if (!DllCall("IsWindow","Ptr",frame.Hwnd))
    {
        LLARS_GuideFrames.Pop()
        return
    }
    ; Existing tools sometimes hide their window while a nested tool is open.
    ; Only destruction counts as a return. A short quiet interval also covers
    ; Studio's transition to Setup Review or Run Settings.
    for _, name in frame.Dialogs
        if LLARS_GuideWindow(name)
        {
            frame.Quiet := 0
            Gui, 1:+Disabled
            return
        }
    if (!frame.Quiet)
    {
        frame.Quiet := A_TickCount
        return
    }
    if (A_TickCount-frame.Quiet>=360)
        LLARS_GuideReturn()
}

LLARS_GuideLibraryMode(enable)
{
    global LLARSSelectorCloseHwnd, HubWizardReturnHwnd, LLARS_HubCurrentPage, LLARS_GuideBrowsing
    LLARS_GuideBrowsing := enable
    if (!HubWizardReturnHwnd || !DllCall("IsWindow","Ptr",HubWizardReturnHwnd))
        return
    if enable
    {
        Gui, 1:-Disabled
        GuiControl, 1:Hide, %LLARSSelectorCloseHwnd%
        GuiControl, 1:Show, %HubWizardReturnHwnd%
        LLARS_VisualSetButtonActive(HubWizardReturnHwnd,true)
        Gui, 1:Show
    }
    else
    {
        GuiControl, 1:Hide, %HubWizardReturnHwnd%
        GuiControl, 1:Show, %LLARSSelectorCloseHwnd%
        if (LLARS_HubCurrentPage="Library")
        {
            GuiControlGet, currentView, 1:, SelectorView
            LLARS_HubLibraryHeading(currentView)
        }
    }
    LLARS_HubPaintRail()
}

LLARS_GuideReturnLibrary()
{
    global LLARS_GuideFrames
    if (!IsObject(LLARS_GuideFrames) || !LLARS_GuideFrames.Length())
        return false
    frame := LLARS_GuideFrames[LLARS_GuideFrames.Length()]
    if (frame.Route!="library" || frame.Busy)
        return false
    for _, route in ["input","target","hotkeys","run","configs","history","health","help"]
        for _, name in LLARS_GuideDialogs(route)
            if (hwnd := LLARS_GuideWindow(name))
            {
                WinActivate, % "ahk_id " . hwnd
                MsgBox, 0x40030, Setup Wizard, Close the open tool before returning to your guide.
                return false
            }
    LLARS_GuideReturn()
    return true
}

LLARS_GuideReturn()
{
    global LLARS_GuideFrames
    if (!IsObject(LLARS_GuideFrames) || !LLARS_GuideFrames.Length())
        return
    frame := LLARS_GuideFrames.Pop()
    if (frame.Route="library")
        LLARS_GuideLibraryMode(false)
    if (!LLARS_GuideFrames.Length() || LLARS_GuideFrames[LLARS_GuideFrames.Length()].Route="library")
        SetTimer, LLARS_GuideTick, Off
    if !DllCall("IsWindow","Ptr",frame.Hwnd)
        return
    Gui, 1:+Disabled
    parent := frame.Parent
    if (parent="SetupWizard")
        LLARS_WizardRender(true)
    Gui, %parent%:Show
    if (parent="HealthCenter")
        LLARS_HealthRefresh()
    LLARS_VisualPaintReady(frame.Hwnd)
    WinActivate, % "ahk_id " . frame.Hwnd
}

LLARS_WizardPendingLaunch()
{
    return LLARS_ConfigReadFile(LLARS_PreferencesFile(),"Setup Wizard","status","")="resume-launch"
}

LLARS_WizardRememberLaunch()
{
    global LLARS_WizardHwnd, LLARS_WizardPage
    if (LLARS_WizardHwnd && DllCall("IsWindow","Ptr",LLARS_WizardHwnd))
        LLARS_WizardSave(LLARS_WizardPage,"resume-launch")
}

LLARS_WizardInvite()
{
    global LLARSSelectorHwnd
    if (!LLARSSelectorHwnd || !WinActive("ahk_id " . LLARSSelectorHwnd))
        return
    status := LLARS_ConfigReadFile(LLARS_PreferencesFile(),"Setup Wizard","status","")
    if (status="resume-launch")
    {
        LLARS_WizardOpen()
        return
    }
    if (status!="")
        return
    MsgBox, 0x40024, Welcome to LLARS, Would you like help preparing your first script? The optional Setup Wizard guides you through the settings without running anything. You can also find it in Settings > Help and about.
    IfMsgBox, Yes
        LLARS_WizardOpen()
    else
        LLARS_WizardSave(1,"declined")
}

LLARS_WizardSteps()
{
    return [{Short:"Mouse and keyboard",Title:"Connect your mouse and keyboard",Body:"LLARS uses an input connection to send keyboard and mouse actions. AutoHotInterception (AHI) is recommended. Standard is an alternative that you must choose yourself.",Task:"Open Input Settings, read the status and choose Test AHI if you use AHI. Close the tool when you are done; this guide will return automatically.",Primary:"Open Input Settings",Route:"input",Secondary:"Learn about input",Help:"input-settings",Next:"Next: shared shortcuts"}
        ,{Short:"Shared shortcuts",Title:"Know your start, pause and stop keys",Body:"Your shared shortcuts apply to every script. You can keep the defaults or choose your own. Optional random sleep and logout settings can be left off.",Task:"Open Global Hotkeys and review the five shortcuts. If you choose to change optional run behavior, open Run Settings. Close each tool to return here.",Primary:"Review Global Hotkeys",Route:"hotkeys",Secondary:"Optional Run Settings",Other:"run",Next:"Next: target window"}
        ,{Short:"Target window",Title:"Choose the window LLARS should use",Body:"Window Targeting tells LLARS which application should receive input. Moving the game window or changing Windows display scaling can affect saved coordinates.",Task:"Open Window Targeting and choose the intended application. Then use Inspect current display to check the reported target size. Verify saved positions in your script's Setup.",Primary:"Review Window Targeting",Route:"target",Secondary:"Inspect current display",Other:"display",Next:"Next: choose a script"}
        ,{Short:"Choose a script",Title:"Find a script and review its setup",Body:"The Script Library includes instructions and requirements for each script. Configuration Studio shows which scripts have missing settings and which have saved copies.",Task:"Browse the Library, read a script's guide and use Check Setup if needed. Select Return to wizard in the Launcher when finished. Opening a script exits Launcher; the guide will resume next time.",Primary:"Browse Script Library",Route:"library",Secondary:"Review configurations",Other:"configs",Next:"Next: final review"}
        ,{Short:"Final review",Title:"You are ready to review your setup",Body:"Before starting any script, make sure you know its required setup and how to pause or stop it. Script Insights can show you what happened after a run.",Task:"Open Health and Diagnostics to review any remaining concerns. Read the run controls if needed. Finish closes the guide without starting any script.",Primary:"Open Health and Diagnostics",Route:"health",Secondary:"Learn the run controls",Help:"run-controls",Next:"Finish guide"}]
}

LLARS_WizardSave(page, status)
{
    return LLARS_PreferencesCommit([{Section:"Setup Wizard",Key:"version",Value:1},{Section:"Setup Wizard",Key:"page",Value:page},{Section:"Setup Wizard",Key:"status",Value:status}])
}

LLARS_WizardOpen()
{
    global LLARS_WizardHwnd, LLARS_WizardPage, WizardProgress, WizardTitle, WizardBody, WizardFinding, WizardPrimary, WizardSecondary, WizardBack, WizardNext, WizardTask, WizardNotice
    global WizardRail1, WizardRail2, WizardRail3, WizardRail4, WizardRail5
    if (LLARS_WizardHwnd && DllCall("IsWindow","Ptr",LLARS_WizardHwnd))
    {
        if DllCall("IsWindowVisible","Ptr",LLARS_WizardHwnd)
            WinActivate, % "ahk_id " . LLARS_WizardHwnd
        else
            LLARS_GuideReturnLibrary()
        return
    }
    config := LLARS_PreferencesFile()
    saved := LLARS_ConfigReadFile(config,"Setup Wizard","page","1")
    status := LLARS_ConfigReadFile(config,"Setup Wizard","status","")
    LLARS_WizardPage := status="finished" || !RegExMatch(saved,"^[1-5]$") ? 1 : saved+0
    if (status="resume-launch")
        LLARS_WizardSave(LLARS_WizardPage,"paused")
    Gui, SetupWizard:New, +Owner1 +OwnDialogs +AlwaysOnTop +HwndLLARS_WizardHwnd, LLARS - Setup Wizard
    LLARS_VisualPrepare("SetupWizard")
    LLARS_VisualModalHeader("SetupWizard",890,"Setup Wizard")
    LLARS_VisualCard("SetupWizard",14,85,214,480)
    LLARS_VisualCard("SetupWizard",240,85,636,480)
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, SetupWizard:Add, Text, x27 y99 w188 h26 BackgroundTrans, Your setup
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Loop, 5
    {
        y := 145+(A_Index-1)*61
        options := "x27 y" . y . " w188 h56 +Wrap BackgroundTrans vWizardRail" . A_Index
        Gui, SetupWizard:Add, Text, %options%
    }
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, SetupWizard:Add, Text, x27 y472 w188 h76 +Wrap BackgroundTrans, Complete the steps at your own pace. The guide remembers your place.
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, SetupWizard:Add, Text, x256 y99 w604 h24 vWizardProgress BackgroundTrans
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s16 Bold"), Segoe UI
    Gui, SetupWizard:Add, Text, x256 y129 w604 h37 +Wrap BackgroundTrans vWizardTitle
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s11 Norm"), Segoe UI
    Gui, SetupWizard:Add, Text, x256 y174 w604 h83 +Wrap BackgroundTrans vWizardBody
    LLARS_VisualCard("SetupWizard",252,260,612,64)
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, SetupWizard:Add, Text, x263 y270 w590 h46 +Wrap BackgroundTrans vWizardFinding
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, SetupWizard:Add, Text, x256 y337 w604 h26 BackgroundTrans, What to do
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s11 Norm"), Segoe UI
    Gui, SetupWizard:Add, Text, x256 y368 w604 h91 +Wrap BackgroundTrans vWizardTask
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, SetupWizard:Add, Button, x256 y472 w296 h42 vWizardPrimary gWizardOpenPrimary, Input Settings
    Gui, SetupWizard:Add, Button, x564 y472 w296 h42 vWizardSecondary gWizardOpenSecondary, Input help
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, SetupWizard:Add, Text, x256 y525 w604 h27 +Wrap BackgroundTrans vWizardNotice
    Gui, SetupWizard:Add, Text, x22 y576 w846 h41 +Wrap BackgroundTrans, Continue when you have reviewed the step. You can go back anytime. This guide does not test or certify script readiness.
    Gui, SetupWizard:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, SetupWizard:Add, Button, x18 y627 w154 h40 vWizardBack gWizardGoBack, Back
    Gui, SetupWizard:Add, Button, x183 y627 w173 h40 gWizardLater, Finish later
    Gui, SetupWizard:Add, Button, x367 y627 w154 h40 gWizardHelp, Help
    Gui, SetupWizard:Add, Button, x532 y627 w340 h40 vWizardNext gWizardGoNext, Next
    Gui, 1:+Disabled
    Gui, SetupWizard:Show, w890 h683 Center
    LLARS_VisualFinish("SetupWizard")
    LLARS_WizardRender()
}

LLARS_WizardRender(returned := false)
{
    global LLARS_WizardPage
    page := LLARS_WizardPage, steps := LLARS_WizardSteps(), step := steps[page]
    for index, entry in steps
    {
        control := "WizardRail" . index
        text := index . ". " . entry.Short . "`n" . (index=page?"Current step":(index<page?"Earlier step":"Upcoming"))
        Gui, SetupWizard:Font, % (index=page ? "s10 Bold c" . LLARS_ThemeSetupStatus("Ready") : LLARS_ThemeFont("s10 Norm")), Segoe UI
        GuiControl, SetupWizard:Font, %control%
        GuiControl, SetupWizard:, %control%, %text%
    }
    GuiControl, SetupWizard:, WizardProgress, % "Step " . page . " of " . steps.Length()
    GuiControl, SetupWizard:, WizardTitle, % step.Title
    GuiControl, SetupWizard:, WizardBody, % step.Body
    GuiControl, SetupWizard:, WizardTask, % step.Task
    rows := LLARS_HealthFindings()
    observed := page=1 ? rows[3] : (page=2 ? rows[4] : (page=3 ? rows[5] : (page=4 ? rows[6] : "")))
    review := 0
    for _, row in rows
        review += row.State="Review"
    finding := IsObject(observed) ? "Current check: " . observed.Label . " — " . LLARS_HealthStatus(observed.State) . "." : (review ? review . " quick check(s) need attention in Health and Diagnostics. Review before running." : "No quick-check problems found. Manual checks still matter.")
    GuiControl, SetupWizard:, WizardFinding, %finding%
    GuiControl, SetupWizard:, WizardPrimary, % step.Primary
    GuiControl, SetupWizard:, WizardSecondary, % step.Secondary
    GuiControl, SetupWizard:, WizardNext, % step.Next
    GuiControl, SetupWizard:, WizardNotice, % returned?"Returned from the tool. Checks refreshed; continue when ready.":"Close each tool to return here, without reopening the guide."
    if (page=1)
        GuiControl, SetupWizard:Disable, WizardBack
    else
        GuiControl, SetupWizard:Enable, WizardBack
}

LLARS_WizardClose(status := "paused")
{
    global LLARS_WizardHwnd, LLARS_WizardPage
    if !LLARS_WizardSave(LLARS_WizardPage,status)
    {
        MsgBox, 0x40034, Setup Wizard, Could not save your place in Local AppData. Close without saving your place?
        IfMsgBox, No
            return false
    }
    Gui, 1:-Disabled
    Gui, SetupWizard:Destroy
    LLARS_WizardHwnd := 0
    Gui, 1:Default
    LLARS_VisualPruneButtonRegistry()
    return true
}

LLARS_WizardNavigate(delta)
{
    global LLARS_WizardPage
    if (delta>0 && LLARS_WizardPage=5)
    {
        LLARS_WizardClose("finished")
        return
    }
    next := Max(1,Min(5,LLARS_WizardPage+delta))
    if !LLARS_WizardSave(next,"paused")
    {
        MsgBox, 0x40030, Setup Wizard, Could not save your place in Local AppData.
        return
    }
    LLARS_WizardPage := next
    LLARS_WizardRender()
}

LLARS_WizardAction(secondary := false)
{
    global LLARS_WizardPage
    step := LLARS_WizardSteps()[LLARS_WizardPage]
    if !LLARS_WizardSave(LLARS_WizardPage,"paused")
    {
        MsgBox, 0x40030, Setup Wizard, Could not save your place in Local AppData. Try again before opening a tool.
        return
    }
    if (secondary && step.HasKey("Help"))
        LLARS_GuideHandoff("SetupWizard","help",step.Help)
    else
        LLARS_GuideHandoff("SetupWizard",secondary?step.Other:step.Route)
}

HealthSelection:
if (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick" || (A_GuiEvent="I" && InStr(ErrorLevel,"S",true)))
{
    LLARS_HealthSelect()
    LLARS_VisualPaintReady(LLARS_HealthHwnd)
}
return

HealthRefresh:
LLARS_HealthRefresh()
return

HealthOpenAction:
healthRoute := LLARS_HealthSelect()
if (healthRoute="verify")
    LLARS_HealthVerify()
else if (healthRoute="storageprobe")
    LLARS_HealthProbeStorage()
else if (healthRoute!="")
    LLARS_GuideHandoff("HealthCenter",healthRoute)
return

LLARS_HealthProbeStorage()
{
    global LLARS_HealthWriteCheck
    root := LLARS_StorageRoot(), ok := false, h := 0
    if (root!="" && !LLARS_StorageReparse(root) && InStr(FileExist(root),"D"))
    {
        path := LLARS_StorageStageName(root . "\Health write test")
        ; CREATE_NEW and delete-on-close: never replace an existing file.
        h := DllCall("CreateFileW","WStr",path,"UInt",0xC0010000,"UInt",0,"Ptr",0,"UInt",1,"UInt",0x04000100,"Ptr",0,"Ptr")
        if (h && h!=-1)
        {
            try
            {
                VarSetCapacity(buf,4,0), NumPut(0x4C4C4152,buf,0,"UInt")
                ok := DllCall("WriteFile","Ptr",h,"Ptr",&buf,"UInt",4,"UInt*",written,"Ptr",0) && written=4
                    && DllCall("FlushFileBuffers","Ptr",h) && DllCall("SetFilePointerEx","Ptr",h,"Int64",0,"Ptr",0,"UInt",0)
                if ok
                {
                    VarSetCapacity(read,4,0)
                    ok := DllCall("ReadFile","Ptr",h,"Ptr",&read,"UInt",4,"UInt*",got,"Ptr",0) && got=4 && NumGet(read,0,"UInt")=0x4C4C4152
                }
            }
            finally
                DllCall("CloseHandle","Ptr",h)
            ok := ok && !FileExist(path)
        }
    }
    FormatTime, stamp,, yyyy-MM-dd HH:mm:ss
    LLARS_HealthWriteCheck := {OK:ok,When:stamp}
    LLARS_HealthRefresh()
    MsgBox, 262144, LLARS Storage, % ok ? "Temporary write, read and removal succeeded in Windows Local AppData. Your saved files were not changed." : "Temporary storage could not be verified. Check Windows permissions and free space. Your preferences were not replaced."
}

HealthTechnical:
LLARS_HealthTechnical := !LLARS_HealthTechnical
LLARS_HealthSelect()
return

HealthReport:
LLARS_HealthReportOpen()
return

HealthReportSelection:
LLARS_HealthReportUpdate()
return

HealthReportSave:
LLARS_HealthReportUpdate()
if (healthReportText="")
    return
Gui, HealthReport:+OwnDialogs
FileSelectFile, healthReportPath, S16, % A_MyDocuments . "\LLARS Health Report.txt", Save report, Text files (*.txt)
if (healthReportPath="")
    return
if !RegExMatch(healthReportPath,"i)\.txt$")
{
    MsgBox, 0x40030, Support report, Choose a path ending in .txt.
    return
}
if LLARS_WriteTextAtomic(healthReportPath,healthReportText,"UTF-8",true)
    MsgBox, 0x40040, Support report, Report saved.
else
    MsgBox, 0x40030, Support report, Could not save the report.
return

HealthReportCopy:
LLARS_HealthReportUpdate()
if (healthReportText="")
    return
Clipboard := healthReportText
ClipWait, 1
if ErrorLevel
    MsgBox, 0x40030, Support report, Could not copy the report.
else
    MsgBox, 0x40040, Support report, Report copied.
return

HealthReportClose:
HealthReportGuiClose:
HealthReportGuiEscape:
LLARS_HealthReportClose()
return

HealthHelp:
LLARS_GuideHandoff("HealthCenter","help","health-center")
return

HealthClose:
HealthCenterGuiClose:
HealthCenterGuiEscape:
LLARS_HealthClose()
return

WizardOpenPrimary:
LLARS_WizardAction()
return

WizardOpenSecondary:
LLARS_WizardAction(true)
return

WizardGoNext:
LLARS_WizardNavigate(1)
return

WizardGoBack:
LLARS_WizardNavigate(-1)
return

WizardLater:
SetupWizardGuiClose:
SetupWizardGuiEscape:
LLARS_WizardClose()
return

WizardHelp:
LLARS_GuideHandoff("SetupWizard","help","setup-wizard")
return
