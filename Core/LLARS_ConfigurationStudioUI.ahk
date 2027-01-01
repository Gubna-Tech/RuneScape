; Configuration Studio is a Launcher-owned native window. Library review
; is incremental and begins only when requested.

LLARS_CSOpen(preselect := "")
{
    global LLARS_CSHwnd, LLARS_CSRequested, LLARS_CSRows, LLARS_CSSearchFolders, LLARS_CSBackupFolders, LLARS_CSIndex
    global CSFind, CSFilter, CSList, CSReadyCount, CSNeedsCount, CSFilesCount, CSProgress, CSSelectedTitle, CSSelectedStatus, CSDetails
    global CSSaved, CSSetup, CSContext, CSReview, LLARS_CSSortColumn, LLARS_CSSortDesc, LLARS_CSRendering, LLARS_CSDisplay, LLARS_CSLastDetail, LLARS_CSLastRender, LLARS_CSListHwnd, LLARS_CSScanErrors
    if (LLARS_CSHwnd && DllCall("IsWindow","Ptr",LLARS_CSHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_CSHwnd
        return
    }
    LLARS_CSRequested := preselect, LLARS_CSSortColumn := 1, LLARS_CSSortDesc := false
    LLARS_CSRendering := false, LLARS_CSDisplay := {}, LLARS_CSLastDetail := "", LLARS_CSLastRender := 0, LLARS_CSScanErrors := 0
    LLARS_CSRows := [], LLARS_CSSearchFolders := [], LLARS_CSBackupFolders := [], LLARS_CSIndex := 1
    Gui, ConfigStudio:New, +Owner1 +OwnDialogs +AlwaysOnTop +HwndLLARS_CSHwnd, LLARS - Configuration Studio
    LLARS_VisualPrepare("ConfigStudio")
    LLARS_VisualModalHeader("ConfigStudio",1120,"Configuration Studio")
    LLARS_VisualCard("ConfigStudio",12,85,354,76)
    LLARS_VisualCard("ConfigStudio",383,85,354,76)
    LLARS_VisualCard("ConfigStudio",754,85,354,76)
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ConfigStudio:Add, Text, x22 y94 w334 h22 Center BackgroundTrans, Active ready / no setup
    Gui, ConfigStudio:Add, Text, x393 y94 w334 h22 Center BackgroundTrans, Active needs review
    Gui, ConfigStudio:Add, Text, x764 y94 w334 h22 Center BackgroundTrans, Scripts with AppData copies
    Gui, ConfigStudio:Font, % "s19 Bold c" . LLARS_ThemeSetupStatus("Ready"), Segoe UI
    Gui, ConfigStudio:Add, Text, x22 y117 w334 h35 Center BackgroundTrans vCSReadyCount, -
    Gui, ConfigStudio:Font, % "s19 Bold c" . LLARS_ThemeSetupStatus("Invalid"), Segoe UI
    Gui, ConfigStudio:Add, Text, x393 y117 w334 h35 Center BackgroundTrans vCSNeedsCount, -
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s19 Bold"), Segoe UI
    Gui, ConfigStudio:Add, Text, x764 y117 w334 h35 Center BackgroundTrans vCSFilesCount, -
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ConfigStudio:Add, Text, x18 y176 w95 h23 BackgroundTrans, Find script
    Gui, ConfigStudio:Add, Edit, x112 y171 w275 h29 vCSFind gCSFilterChanged
    Gui, ConfigStudio:Add, Text, x398 y176 w52 h23 BackgroundTrans, Show
    Gui, ConfigStudio:Add, DropDownList, x450 y171 w168 r13 vCSFilter gCSFilterChanged, All scripts||Needs attention|Has saved copies|Ready saved copy|Restore available|Configured|Partial|Not configured|Invalid|Unavailable|No setup required|Review needed
    Gui, ConfigStudio:Add, Button, x630 y170 w128 h32 gCSRefreshLibrary, Refresh
    Gui, ConfigStudio:Add, Button, x770 y170 w214 h32 gCSOpenWorkspaces, Workspace Profiles
    Gui, ConfigStudio:Add, Button, x996 y170 w106 h32 gCSHelp, Help
    LLARS_VisualCard("ConfigStudio",12,212,651,410)
    LLARS_VisualCard("ConfigStudio",674,212,434,410)
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, ConfigStudio:Add, Text, x24 y223 w155 h23 BackgroundTrans, Setup readiness
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s9 Norm"), Segoe UI
    Gui, ConfigStudio:Add, Text, x183 y224 w468 h24 Right BackgroundTrans vCSProgress, Loading...
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, ConfigStudio:Add, Text, x688 y223 w406 h26 BackgroundTrans +0x4000 vCSSelectedTitle, Select a script
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, ConfigStudio:Add, ListView, x24 y255 w627 h353 -Multi NoSort vCSList gCSSelectRow hwndLLARS_CSListHwnd, Script|Active setup|Ready fields|AppData copies|ID|Ready numeric|Copies numeric
    Gui, ConfigStudio:Default
    Gui, ConfigStudio:ListView, CSList
    LV_ModifyCol(1,"235 Logical"), LV_ModifyCol(2,"132 Text"), LV_ModifyCol(3,97), LV_ModifyCol(4,143), LV_ModifyCol(5,0)
    LV_ModifyCol(6,"Integer"), LV_ModifyCol(6,0), LV_ModifyCol(7,"Integer"), LV_ModifyCol(7,0)
    Gui, 1:Default
    Gui, ConfigStudio:Add, Text, x688 y255 w406 h26 vCSSelectedStatus BackgroundTrans
    Gui, ConfigStudio:Add, Edit, x688 y287 w406 h234 ReadOnly +Wrap +VScroll vCSDetails, Choose Needs attention above to find scripts that still need setup. Select a script to read its settings.
    Gui, ConfigStudio:Add, Text, x688 y530 w406 h75 +Wrap BackgroundTrans vCSContext, Verify the target window and saved positions before running.
    Gui, ConfigStudio:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, ConfigStudio:Add, Button, x18 y635 w234 h38 vCSSaved gCSOpenSaved, Saved configurations
    Gui, ConfigStudio:Add, Button, x264 y635 w220 h38 vCSSetup gCSOpenSetup, Open Script / Setup
    Gui, ConfigStudio:Add, Button, x496 y635 w194 h38 vCSReview gCSReviewSettings, Review saved fields
    Gui, ConfigStudio:Add, Button, x702 y635 w190 h38 gCSShowSettings, Run Settings
    Gui, ConfigStudio:Add, Button, x904 y635 w198 h38 gCSClose, Close
    GuiControl, ConfigStudio:Disable, CSSaved
    GuiControl, ConfigStudio:Disable, CSSetup
    GuiControl, ConfigStudio:Disable, CSReview
    Gui, 1:+Disabled
    Gui, ConfigStudio:Show, w1120 h688 Center
    LLARS_VisualFinish("ConfigStudio")
    ; Keep the list on the native rendering path even in dark palettes.
    DllCall("uxtheme\SetWindowTheme","Ptr",LLARS_CSListHwnd,"WStr","Explorer","Ptr",0)
    DllCall("user32\SendMessageW","Ptr",LLARS_CSListHwnd,"UInt",0x1036,"Ptr",0x10000,"Ptr",0x10000)
    OnExit("LLARS_CSWorkerOnExit")
    SetTimer, LLARS_CSSelectionTick, 150
    LLARS_CSStartScan()
}

LLARS_CSStartScan()
{
    global LLARS_SelectorRegistry, LLARS_CSRows, LLARS_CSIndex, LLARS_CSDisplay, LLARS_CSLastDetail, LLARS_CSScanErrors
    global LLARS_CSSearchFolders, LLARS_CSBackupFolders, LLARS_CSWorker, LLARS_CSListHwnd, LLARS_CSScanStatus
    previousCritical := A_IsCritical
    Critical, On
    try
    {
        SetTimer, LLARS_CSScanTick, Off
        SetTimer, LLARS_CSFilterTick, Off
        LLARS_CSWorkerStop()
        LLARS_CSRows := [], LLARS_CSIndex := 1, LLARS_CSDisplay := {}, LLARS_CSLastDetail := "", LLARS_CSScanErrors := 0
        LLARS_CSSearchFolders := [], LLARS_CSBackupFolders := [], LLARS_CSScanStatus := "Checking library..."
        Gui, ConfigStudio:Default
        Gui, ConfigStudio:ListView, CSList
        LV_Delete()
        Gui, 1:Default
        request := ""
        for _, record in LLARS_SelectorRegistry.Entries
        {
            script := A_ScriptDir . "\" . record.RootDirectory . "\" . record.RelativeDirectory . "\" . record.FileName
            LLARS_CSRows.Push({Record:record,Name:record.Name,Family:record.ScriptFamily,Category:record.Category
                ,State:"Checking",Paths:"",Script:script,Checked:"",Reason:"Waiting for background review.",Backups:""})
            request .= LLARS_CSReviewPack([record.Name,record.ScriptFamily,record.Category,record.RootDirectory,record.RelativeDirectory,record.FileName]) . "`n"
        }
        ; Show the complete catalog before any validation or history enumeration.
        LLARS_CSRender(true)
        storage := LLARS_StorageRoot()
        base := storage . "\Configuration Review"
        if (storage="" || LLARS_StorageReparse(base) || !LLARS_StorageEnsureDirectory(base))
        {
            LLARS_CSScanFailed("Review storage is unavailable. Use Refresh to retry.")
            return
        }
        dir := LLARS_StorageStageName(base . "\scan")
        if !DllCall("kernel32\CreateDirectoryW","WStr",dir,"Ptr",0,"Int")
        {
            LLARS_CSScanFailed("Could not create a private review folder. Use Refresh.")
            return
        }
        LLARS_CSWorker := {Dir:dir,Handle:0,LastProgress:A_TickCount}
        if !LLARS_CSReviewWrite(dir . "\request.dat",request)
        {
            LLARS_CSScanFailed("Could not start the review. Use Refresh.")
            return
        }
        cmd := """" . A_AhkPath . """ /ErrorStdOut """ . A_ScriptDir . "\Core\LLARS_ConfigurationReview.ahk"" """ . dir . """ " . DllCall("GetCurrentProcessId","UInt")
        ; Retain the actual child process handle, never terminate a PID by name.
        siSize := A_PtrSize=8 ? 104 : 68
        VarSetCapacity(si,siSize,0), NumPut(siSize,si,0,"UInt")
        VarSetCapacity(pi,A_PtrSize*2+8,0)
        VarSetCapacity(command,(StrLen(cmd)+1)*2,0), StrPut(cmd,&command,"UTF-16")
        if !DllCall("kernel32\CreateProcessW","Ptr",0,"Ptr",&command,"Ptr",0,"Ptr",0,"Int",0,"UInt",0x08000000
            ,"Ptr",0,"WStr",A_ScriptDir,"Ptr",&si,"Ptr",&pi,"Int")
        {
            LLARS_CSScanFailed("The background reviewer could not start. Use Refresh.")
            return
        }
        LLARS_CSWorker.Handle := NumGet(pi,0,"Ptr")
        DllCall("CloseHandle","Ptr",NumGet(pi,A_PtrSize,"Ptr"))
        SetTimer, LLARS_CSScanTick, -30
    }
    finally
        Critical, %previousCritical%
}

LLARS_CSWorkerStop()
{
    global LLARS_CSWorker
    if !IsObject(LLARS_CSWorker)
        return
    worker := LLARS_CSWorker, LLARS_CSWorker := ""
    if worker.Handle
    {
        if (DllCall("WaitForSingleObject","Ptr",worker.Handle,"UInt",0,"UInt")=258)
        {
            DllCall("TerminateProcess","Ptr",worker.Handle,"UInt",1)
            DllCall("WaitForSingleObject","Ptr",worker.Handle,"UInt",100,"UInt")
        }
        DllCall("CloseHandle","Ptr",worker.Handle)
    }
    if (worker.Dir!="" && !LLARS_StorageReparse(worker.Dir))
    {
        Loop, Files, % worker.Dir . "\*", F
            if (RegExMatch(A_LoopFileName,"^(?:request|done|row-\d+)\.dat(?:\.part)?$") && !LLARS_StorageReparse(A_LoopFileFullPath))
                LLARS_StorageDeleteTemp(A_LoopFileFullPath)
        LLARS_StorageRemoveEmptyDirectory(worker.Dir)
    }
}

LLARS_CSScanFailed(message)
{
    global LLARS_CSRows, LLARS_CSScanErrors, LLARS_CSScanStatus
    LLARS_CSWorkerStop()
    for _, item in LLARS_CSRows
        if (item.State="Checking")
        {
            item.State := "Review needed", item.Reason := "Background review was not completed. Refresh to retry."
            LLARS_CSScanErrors++
        }
    LLARS_CSScanStatus := message
    LLARS_CSRender(true)
}

LLARS_CSWorkerOnExit(reason,code)
{
    LLARS_CSWorkerStop()
    return 0
}


LLARS_CSScanTick()
{
    global LLARS_CSHwnd, LLARS_CSRows, LLARS_CSIndex, LLARS_CSLastRender, LLARS_CSScanErrors, LLARS_CSWorker, LLARS_CSScanStatus
    if (!LLARS_CSHwnd || !IsObject(LLARS_CSWorker))
        return
    Critical, 30
    worker := LLARS_CSWorker
    start := A_TickCount, work := 0
    ; Only consume committed, bounded messages. No INI parsing, hashing,
    ; directory traversal or synchronous process waits on the GUI thread.
    while (work<12 && A_TickCount-start<12)
    {
        path := worker.Dir . "\row-" . LLARS_CSIndex . ".dat"
        if !FileExist(path)
            break
        FileGetSize, size, %path%
        if (ErrorLevel || size>1048576 || LLARS_StorageReparse(path))
        {
            LLARS_CSScanFailed("A review result was unreadable. Use Refresh.")
            return
        }
        FileRead, raw, %path%
        prior := LLARS_CSRows.HasKey(LLARS_CSIndex) ? LLARS_CSRows[LLARS_CSIndex] : ""
        item := ErrorLevel ? "" : LLARS_CSReviewDecode(raw,A_ScriptDir,prior)
        if !IsObject(item)
        {
            LLARS_CSScanFailed("A review result was invalid. Use Refresh.")
            return
        }
        LLARS_CSRows[LLARS_CSIndex] := item
        LLARS_StorageDeleteTemp(path)
        LLARS_CSIndex++, work++, worker.LastProgress := A_TickCount, worker.NeedsRender := true
        if (item.State="Review needed" && item.Checked="")
            LLARS_CSScanErrors++
    }
    if (!IsObject(LLARS_CSWorker) || LLARS_CSWorker!=worker)
        return
    if (worker.NeedsRender && A_TickCount-LLARS_CSLastRender>=250)
    {
        worker.NeedsRender := false
        LLARS_CSRender()
    }
    if FileExist(worker.Dir . "\done.dat")
    {
        FileRead, total, % worker.Dir . "\done.dat"
        if (RegExMatch(Trim(total),"^\d{1,7}$") && LLARS_CSIndex=Trim(total)+1)
        {
            LLARS_CSScanStatus := ""
            LLARS_CSWorkerStop()
            LLARS_CSRender(true)
            return
        }
    }
    if (worker.Handle && DllCall("WaitForSingleObject","Ptr",worker.Handle,"UInt",0,"UInt")=0 && !FileExist(worker.Dir . "\row-" . LLARS_CSIndex . ".dat"))
    {
        LLARS_CSScanFailed("Review ended early. Refresh to retry.")
        return
    }
    if (A_TickCount-worker.LastProgress>45000)
    {
        LLARS_CSScanFailed("Review stalled. Check access and Refresh.")
        return
    }
    SetTimer, LLARS_CSScanTick, -70
}

LLARS_CSSelected()
{
    global LLARS_CSRows, LLARS_CSHwnd
    if (!LLARS_CSHwnd || !DllCall("IsWindow","Ptr",LLARS_CSHwnd))
        return ""
    Gui, ConfigStudio:Default
    Gui, ConfigStudio:ListView, CSList
    row := LV_GetNext(), index := 0
    if row
        LV_GetText(index,row,5)
    Gui, 1:Default
    return (index>0 && LLARS_CSRows.HasKey(index+0)) ? LLARS_CSRows[index+0] : ""
}

LLARS_CSFilterTick()
{
    LLARS_CSRender(true)
}

LLARS_CSNativeSort()
{
    global LLARS_CSSortColumn, LLARS_CSSortDesc
    Gui, ConfigStudio:Default
    Gui, ConfigStudio:ListView, CSList
    column := LLARS_CSSortColumn=3 ? 6 : (LLARS_CSSortColumn=4 ? 7 : LLARS_CSSortColumn)
    LV_ModifyCol(column,LLARS_CSSortDesc ? "SortDesc" : "Sort")
    for col, label in ["Script","Active setup","Ready fields","AppData copies"]
        LV_ModifyCol(col,"",label . (col=LLARS_CSSortColumn ? (LLARS_CSSortDesc ? " ▼" : " ▲") : ""))
    Gui, 1:Default
}

LLARS_CSMatchesFilter(item,filter)
{
    state := item.State
    if (filter="All scripts")
        return true
    if (filter="Needs attention")
        return state!="Configured" && state!="No setup required" && state!="Checking"
    if (filter="Has saved copies")
        return item.Backups>0
    if (filter="Ready saved copy")
        return item.SavedReady>0
    if (filter="Restore available")
        return item.SavedUseful>0
    return filter=state
}

LLARS_CSRender(forceSort := false)
{
    global LLARS_CSRows, LLARS_CSRequested, LLARS_CSRendering, LLARS_CSIndex, LLARS_CSSearchFolders, LLARS_CSBackupFolders
    global LLARS_CSHwnd, LLARS_CSDisplay, LLARS_CSLastDetail, LLARS_CSLastRender, LLARS_CSListHwnd, LLARS_CSScanErrors, LLARS_CSScanStatus
    previousCritical := A_IsCritical
    Critical, On
    if (!LLARS_CSHwnd || !DllCall("IsWindow","Ptr",LLARS_CSHwnd) || LLARS_CSRendering)
    {
        Critical, %previousCritical%
        return
    }
    prior := LLARS_CSSelected()
    selectedName := LLARS_CSRequested!="" ? LLARS_CSRequested : (IsObject(prior) ? LLARS_CSIdentity(prior) : "")
    LLARS_CSRendering := true
    try
    {
        GuiControlGet, query, ConfigStudio:, CSFind
        GuiControlGet, filter, ConfigStudio:, CSFilter
        Gui, ConfigStudio:Default
        Gui, ConfigStudio:ListView, CSList
        wanted := {}, ready := 0, needs := 0, pending := 0, saved := 0, changed := false
        for i,item in LLARS_CSRows
        {
            state := item.State
            if (state="Configured" || state="No setup required")
                ready++
            else if (state="Checking")
                pending++
            else
                needs++
            if (item.Backups>0)
                saved++
            if !LLARS_CSMatchesFilter(item,filter)
                continue
            if (query!="" && !InStr(item.Name . " " . item.Family . " " . item.Category . " " . (IsObject(item.Paths) ? item.Paths.Relative : ""),query))
                continue
            wanted[i] := true
        }
        ; Reconcile only changed rows. Native sorting moves the hidden IDs
        ; with the rows, so neither search nor a column click invalidates them.
        existing := {}, row := LV_GetCount()
        while (row>0)
        {
            LV_GetText(index,row,5)
            index += 0
            if (!wanted.HasKey(index) || existing.HasKey(index))
            {
                LV_Delete(row)
                LLARS_CSDisplay.Delete(index)
                changed := true
            }
            else
                existing[index] := true
            row--
        }
        ; Deleting lower rows changes their numbers. Resolve the surviving
        ; rows again before editing and do not rely on their current order.
        Loop, % LV_GetCount()
        {
            row := A_Index
            LV_GetText(index,row,5)
            index += 0, item := LLARS_CSRows[index]
            fields := item.Checked!="" && item.Required ? item.Ready . "/" . item.Required : "-"
            copies := LLARS_CSSavedLabel(item)
            signature := item.Name . "|" . item.State . "|" . fields . "|" . copies
            if (!LLARS_CSDisplay.HasKey(index) || LLARS_CSDisplay[index]!=signature)
            {
                LV_Modify(row,"",item.Name,item.State,fields,copies,index,fields="-" ? -1 : item.Ready,item.Backups="" ? -1 : item.Backups)
                LLARS_CSDisplay[index] := signature, changed := true
            }
        }
        for index,_ in wanted
        {
            if existing.HasKey(index)
                continue
            item := LLARS_CSRows[index], fields := item.Checked!="" && item.Required ? item.Ready . "/" . item.Required : "-", copies := LLARS_CSSavedLabel(item)
            if LV_Add("",item.Name,item.State,fields,copies,index,fields="-" ? -1 : item.Ready,item.Backups="" ? -1 : item.Backups)
            {
                LLARS_CSDisplay[index] := item.Name . "|" . item.State . "|" . fields . "|" . copies
                changed := true
            }
        }
        if (forceSort || changed)
        {
            LLARS_CSNativeSort()
            Gui, ConfigStudio:Default
            Gui, ConfigStudio:ListView, CSList
        }
        selection := 0, current := LV_GetNext()
        if (selectedName!="")
        {
            Loop, % LV_GetCount()
            {
                LV_GetText(index,A_Index,5)
                item := LLARS_CSRows[index+0]
                if (LLARS_CSIdentity(item)=selectedName || item.Name=selectedName)
                {
                    selection := A_Index, LLARS_CSRequested := ""
                    break
                }
            }
        }
        if (!selection && LV_GetCount())
            selection := current ? current : 1
        if (selection && selection!=current)
            LV_Modify(selection,"Select Focus Vis")
        count := LV_GetCount()
        Gui, 1:Default
        GuiControl, ConfigStudio:, CSReadyCount, %ready%
        GuiControl, ConfigStudio:, CSNeedsCount, %needs%
        GuiControl, ConfigStudio:, CSFilesCount, %saved%
        progress := LLARS_CSScanStatus!="" ? LLARS_CSScanStatus . " " . (LLARS_CSIndex-1) . " reviewed" : LLARS_CSRows.Length() . " scripts reviewed"
        progress .= "  /  " . count . " shown"
        if LLARS_CSScanErrors
            progress .= "  /  " . LLARS_CSScanErrors . " review errors"
        GuiControl, ConfigStudio:, CSProgress, %progress%
        LLARS_CSLastRender := A_TickCount
        if changed
            DllCall("user32\InvalidateRect","Ptr",LLARS_CSListHwnd,"Ptr",0,"Int",1)
    }
    catch e
    {
        GuiControl, ConfigStudio:, CSProgress, Review interrupted. Use Refresh to retry.
    }
    finally
    {
        LLARS_CSRendering := false
        Gui, 1:Default
    }
    try LLARS_CSDetail(forceSort)
    catch e
        GuiControl, ConfigStudio:, CSProgress, Could not update details. Select a script or Refresh.
    finally
        Critical, %previousCritical%
}

LLARS_CSDetail(force := false)
{
    global LLARS_CSRendering, LLARS_CSLastDetail
    if LLARS_CSRendering
        return
    item := LLARS_CSSelected()
    signature := IsObject(item) ? LLARS_CSIdentity(item) . "|" . item.Checked . "|" . item.State . "|" . item.Backups . "|" . item.SavedReady . "|" . item.SavedUseful : "none"
    if (!force && signature=LLARS_CSLastDetail)
        return
    LLARS_CSLastDetail := signature
    if !IsObject(item)
    {
        GuiControl, ConfigStudio:, CSSelectedTitle, No matching script
        GuiControl, ConfigStudio:, CSSelectedStatus,
        GuiControl, ConfigStudio:, CSDetails, Change the search or setup-state filter to find scripts.
        GuiControl, ConfigStudio:Disable, CSSaved
        GuiControl, ConfigStudio:Disable, CSSetup
        GuiControl, ConfigStudio:Disable, CSReview
        GuiControl, ConfigStudio:, CSContext,
        return
    }
    title := StrReplace(item.Name,"&","&&")
    GuiControl, ConfigStudio:, CSSelectedTitle, %title%
    status := item.State . (item.Required ? "   /   " . item.Ready . " of " . item.Required . " required sections" : "")
    paint := (item.State="Configured" || item.State="No setup required") ? "Ready" : (item.State="Checking" ? "Not Required" : "Invalid")
    Gui, ConfigStudio:Font, % "s11 Bold c" . LLARS_ThemeSetupStatus(paint), Segoe UI
    GuiControl, ConfigStudio:Font, CSSelectedStatus
    GuiControl, ConfigStudio:, CSSelectedStatus, %status%
    nl := Chr(13) . Chr(10)
    detail := item.Family . "  /  " . item.Category . nl . item.Reason . nl
    if IsObject(item.Paths)
        detail .= nl . item.Paths.Relative . nl
    if (item.Modified!="")
        detail .= "Active Config.ini modified: " . item.Modified . nl
    if (item.Checked!="" && item.Backups!="")
    {
        detail .= nl . "LOCAL APPDATA" . nl . item.Backups . " distinct saved " . (item.Backups=1 ? "copy" : "copies") . "; " . item.SavedReady . " pass their own setup checks." . nl
        if (item.SavedUseful)
            detail .= item.SavedUseful . " offer compatible personalized changes. Compare before restoring." . nl
        else if (item.Backups && !item.ActiveValid)
            detail .= "Active INI missing or unreadable. Saved copies can still be viewed and exported." . nl
        else if (item.Backups)
            detail .= "Saved copies are separate from active setup; a restore must be reviewed first." . nl
    }
    if IsObject(item.Preflight)
    {
        detail .= nl . "Required settings" . nl
        for _, category in ["Hotkeys","Coordinates","Colors","Timer","Script Config"]
        {
            field := item.Preflight.Items[category]
            detail .= category . ": " . field.State . nl
        }
    }
    if (IsObject(item.Findings) && item.Findings.Length())
    {
        detail .= nl . "Needs attention" . nl
        for _, issue in item.Findings
            detail .= "[" . issue.Section . "] " . issue.State . " - " . issue.Reason . nl
    }
    if (item.Checked!="")
    {
        FormatTime, checked, % item.Checked, HH:mm:ss
        detail .= nl . "Checked at " . checked . "."
    }
    mode := LLARS_AHI_Mode(A_ScriptDir)
    backend := mode="standard" && !LLARS_AHI_StandardUnconfirmed(A_ScriptDir) ? "Standard (approved)"
        : (LLARS_AHI_IsReady("mouse") && LLARS_AHI_IsReady("keyboard") ? "AHI ready in Launcher" : "AHI needs attention")
    target := LLARS_ConfigReadFile(LLARS_PreferencesFile(),"Targeting","Mode","RuneScape")
    targetText := target
    if (target="Specific")
    {
        exe := LLARS_ConfigReadFile(LLARS_PreferencesFile(),"Targeting","Executable","")
        targetText := LLARS_TargetingValidExe(exe) ? exe . (WinExist("ahk_exe " . exe) ? " (window found)" : " (not found)") : "Executable not set"
    }
    display := LLARS_ReadinessContext(IsObject(item.Paths) ? item.Paths.Local : "",item.Script)
    detail .= nl . nl . "DISPLAY AND TARGET" . nl . LLARS_ReadinessContextText(display)
    GuiControl, ConfigStudio:, CSDetails, %detail%
    context := "Input: " . backend . nl . "Target: " . display.Status . (display.Width ? " / " . display.Width . " × " . display.Height : "") . nl . (display.Outside.Length() ? display.Outside.Length() . " coordinate section(s) need review." : "Verify live positions in Setup.")
    GuiControl, ConfigStudio:, CSContext, %context%
    usable := item.CanSaved
    command := "ConfigStudio:" . (usable ? "Enable" : "Disable")
    GuiControl, %command%, CSSaved
    canOpen := item.CanOpen
    command := "ConfigStudio:" . (canOpen ? "Enable" : "Disable")
    GuiControl, %command%, CSSetup
    GuiControl, %command%, CSReview
}

LLARS_CSRefreshSelected(item)
{
    global LLARS_CSHwnd, LLARS_CSRequested
    if (!LLARS_CSHwnd || !IsObject(item))
        return
    LLARS_CSRequested := LLARS_CSIdentity(item)
    LLARS_CSStartScan()
}

LLARS_CSSelectionTick()
{
    global LLARS_CSHwnd, LLARS_CSRendering
    if (LLARS_CSHwnd && !LLARS_CSRendering && DllCall("IsWindowEnabled","Ptr",LLARS_CSHwnd))
    {
        Critical, 30
        LLARS_CSDetail()
    }
}

LLARS_CSClose()
{
    global LLARS_CSHwnd, LLARS_CSRows, LLARS_CSSearchFolders, LLARS_CSBackupFolders, LLARS_CSDisplay, LLARS_CSRendering, LLARS_CSLastDetail
    SetTimer, LLARS_CSScanTick, Off
    SetTimer, LLARS_CSFilterTick, Off
    SetTimer, LLARS_CSSelectionTick, Off
    LLARS_CSWorkerStop()
    OnExit("LLARS_CSWorkerOnExit",0)
    Gui, CSCompare:Destroy
    Gui, CSCopies:Destroy
    Gui, CSProfileEdit:Destroy
    Gui, CSWorkspace:Destroy
    Gui, ConfigStudio:Destroy
    LLARS_CSHwnd := 0, LLARS_CSRows := [], LLARS_CSSearchFolders := [], LLARS_CSBackupFolders := [], LLARS_CSDisplay := {}, LLARS_CSRendering := false, LLARS_CSLastDetail := ""
    Gui, 1:-Disabled
    Gui, 1:Default
    LLARS_VisualPruneButtonRegistry()
}

CSRefreshLibrary:
item := LLARS_CSSelected()
LLARS_CSRequested := IsObject(item) ? LLARS_CSIdentity(item) : ""
LLARS_CSStartScan()
return

CSFilterChanged:
SetTimer, LLARS_CSFilterTick, -120
return

CSSelectRow:
Critical, On
if LLARS_CSRendering
    return
if (A_GuiEvent="ColClick" && A_EventInfo>=1 && A_EventInfo<=4)
{
    ; NoSort avoids implicit reordering before this single explicit sort.
    if (LLARS_CSSortColumn=A_EventInfo)
        LLARS_CSSortDesc := !LLARS_CSSortDesc
    else
        LLARS_CSSortColumn := A_EventInfo, LLARS_CSSortDesc := false
    LLARS_CSNativeSort()
}
else if (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick")
{
    if (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick")
        LLARS_CSRequested := ""
    LLARS_CSDetail()
}
return

CSOpenSaved:
item := LLARS_CSSelected()
if IsObject(item)
    LLARS_CSCopiesOpen(item)
return

CSOpenSetup:
item := LLARS_CSSelected()
if !IsObject(item) || item.Record.Legacy || !IsObject(item.Paths) || LLARS_CSDirectoryOpen(item.Paths.Relative)
{
    MsgBox, 262192, Configuration Studio, Close any open instance of this script before opening Setup.
    return
}
record := LLARS_SelectorGetRecord(item.Record.Name)
if !IsObject(record) || !LLARS_SelectorConfirmImportedLaunch(record)
    return
dir := LLARS_PackageSourceFolder(record)
LLARS_CSClose()
LaunchSelectedScript(dir,record.FileName,record.Name)
return

CSReviewSettings:
item := LLARS_CSSelected()
if IsObject(item) && !item.Record.Legacy && IsObject(item.Paths)
{
    record := LLARS_SelectorGetRecord(item.Name)
    if IsObject(record)
    {
        LLARS_CSClose()
        LLARS_LauncherSetupReviewShow(record)
    }
}
return

CSShowSettings:
LLARS_CSClose()
LLARS_LauncherRunSettingsShow()
return

CSOpenWorkspaces:
LLARS_CSWorkspaceOpen(LLARS_CSSelected(),"ConfigStudio")
return

CSHelp:
LLARS_HelpOpen("configuration-studio")
LLARS_HelpRaiseForStudio()
return

CSClose:
ConfigStudioGuiClose:
ConfigStudioGuiEscape:
LLARS_CSClose()
return

; Saved versions use the same compatibility engine and content-addressed names
; as the existing per-script Saved Configurations window.
LLARS_CSCopiesOpen(item, assignment := false)
{
    global LLARS_CSCopyItem, LLARS_CSCopyRows, LLARS_CSCopyIntent, LLARS_CSCopiesHwnd
    global CSCopyList, CSCopyFactory, CSCopyStatus, CSCopyMain, CSCopyRename, CSCopySave, CSCopyExport, CSCopyImport
    if !IsObject(item) || !IsObject(item.Paths)
        return
    LLARS_CSCopyItem := item, LLARS_CSCopyIntent := assignment
    owner := assignment ? "CSWorkspace" : "ConfigStudio"
    Gui, CSCopies:New, +Owner%owner% +OwnDialogs +AlwaysOnTop +HwndLLARS_CSCopiesHwnd, Saved Configurations
    LLARS_VisualPrepare("CSCopies")
    LLARS_VisualModalHeader("CSCopies",850,assignment ? "Choose workspace configuration" : "Saved Configurations")
    LLARS_VisualCard("CSCopies",12,85,826,91)
    Gui, CSCopies:Font, % LLARS_ThemeFont("s12 Bold"), Segoe UI
    Gui, CSCopies:Add, Text, x24 y96 w802 h24 BackgroundTrans, % StrReplace(item.Name,"&","&&")
    Gui, CSCopies:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSCopies:Add, Text, x24 y123 w802 h43 +Wrap BackgroundTrans, % assignment ? "Select a saved configuration to remember in the workspace. Assigning a copy does not change your active settings." : "Saved copies remain in Local AppData across releases. Compare first; only compatible values can be restored."
    Gui, CSCopies:Add, Checkbox, x22 y188 w258 h25 Checked vCSCopyFactory gCSCopyRefresh BackgroundTrans, Include factory copies
    Gui, CSCopies:Add, Button, x696 y184 w130 h32 gCSCopyRefresh, Refresh
    Gui, CSCopies:Add, ListView, x22 y222 w806 h244 -Multi AltSubmit vCSCopyList gCSCopySelected, Name|Copy|Saved setup|Modified|Current|ID
    Gui, CSCopies:Add, Text, x22 y480 w806 h40 +Wrap BackgroundTrans vCSCopyStatus
    Gui, CSCopies:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, CSCopies:Add, Button, x22 y527 w252 h36 vCSCopyMain gCSCopyCompare, % assignment ? "Assign selected copy" : "Compare / restore"
    Gui, CSCopies:Add, Button, x286 y527 w252 h36 vCSCopyRename gCSCopyRenameClick, Rename selected
    Gui, CSCopies:Add, Button, x550 y527 w278 h36 vCSCopySave gCSCopySaveClick, Save current configuration
    Gui, CSCopies:Add, Button, x22 y574 w192 h36 vCSCopyImport gCSCopyImportClick, Import INI
    Gui, CSCopies:Add, Button, x226 y574 w192 h36 vCSCopyExport gCSCopyExportClick, Export selected
    Gui, CSCopies:Add, Button, x430 y574 w192 h36 gCSCopyFolder, Open local folder
    Gui, CSCopies:Add, Button, x634 y574 w194 h36 gCSCopyTransfer, Compare another script
    Gui, CSCopies:Add, Button, x328 y620 w194 h36 gCSCopyClose, Close
    Gui, %owner%:+Disabled
    Gui, CSCopies:Show, w850 h670 Center
    LLARS_VisualFinish("CSCopies")
    LLARS_CSCopiesRefresh()
}

LLARS_CSCopiesRefresh()
{
    global LLARS_CSCopyItem, LLARS_CSCopyRows, LLARS_CSCopyCurrentDigest, LLARS_CSCopyIntent
    GuiControlGet, factory, CSCopies:, CSCopyFactory
    paths := LLARS_CSCopyItem.Paths
    LLARS_CSCopyRows := LLARS_CSSavedCopies(paths,factory)
    LLARS_CSCopyCurrentDigest := LLARS_ScriptBackupDigest(paths.Local)
    Gui, CSCopies:Default
    Gui, CSCopies:ListView, CSCopyList
    LV_Delete()
    active := LLARS_CSCopyItem.Script!="" && FileExist(LLARS_CSCopyItem.Script) && LLARS_ScriptBackupValid(paths.Local)
    for i, copy in LLARS_CSCopyRows
    {
        check := LLARS_CSSavedState(LLARS_CSCopyItem,copy)
        copy.Setup := check.State, copy.Useful := check.Useful
        LV_Add("",copy.Name,copy.Kind,copy.Setup,copy.Date,active ? (copy.Matches ? "Matches" : "Different") : "No active INI",i)
    }
    LV_ModifyCol(1,186), LV_ModifyCol(2,108), LV_ModifyCol(3,132), LV_ModifyCol(4,181), LV_ModifyCol(5,160), LV_ModifyCol(6,0)
    command := "CSCopies:" . (active ? "Enable" : "Disable")
    GuiControl, %command%, CSCopySave
    GuiControl, %command%, CSCopyImport
    if !LLARS_CSCopyIntent
        GuiControl, CSCopies:, CSCopyMain, % active ? "Compare / restore" : "View saved INI"
    if (LLARS_CSCopyRows.Length())
        LV_Modify(1,"Select Focus Vis")
    Gui, 1:Default
    LLARS_CSCopySelection()
}

LLARS_CSCopySelected()
{
    global LLARS_CSCopyRows
    Gui, CSCopies:Default
    Gui, CSCopies:ListView, CSCopyList
    row := LV_GetNext(), index := 0
    if row
        LV_GetText(index,row,6)
    Gui, 1:Default
    return (index && LLARS_CSCopyRows.HasKey(index+0)) ? LLARS_CSCopyRows[index+0] : ""
}

LLARS_CSCopySelection()
{
    copy := LLARS_CSCopySelected()
    command := "CSCopies:" . (IsObject(copy) ? "Enable" : "Disable")
    for _, control in ["CSCopyMain","CSCopyRename","CSCopyExport"]
        GuiControl, %command%, %control%
    text := IsObject(copy) ? copy.Name . " - " . copy.Setup . ". " . (copy.Matches ? "Matches the active configuration." : (copy.Useful ? "Compatible personalized changes found. Compare before restoring." : "Review this copy before use.")) : "No matching saved copies in Local AppData. Save a current configuration, include factory copies, or refresh."
    GuiControl, CSCopies:, CSCopyStatus, %text%
}

LLARS_CSCopyClose()
{
    global LLARS_CSCopyIntent, LLARS_CSCopyItem, LLARS_CSCopiesHwnd
    owner := LLARS_CSCopyIntent ? "CSWorkspace" : "ConfigStudio"
    Gui, CSCopies:Destroy
    LLARS_CSCopiesHwnd := 0
    Gui, %owner%:-Disabled
    if (owner="ConfigStudio")
        LLARS_CSRefreshSelected(LLARS_CSCopyItem)
    else
    {
        LLARS_CSWorkspaceSource()
        LLARS_CSWorkspaceRefresh()
    }
    Gui, 1:Default
}

CSCopyRefresh:
LLARS_CSCopiesRefresh()
return

CSCopySelected:
if (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick" || (A_GuiEvent="I" && InStr(ErrorLevel,"S")))
    LLARS_CSCopySelection()
return

CSCopyCompare:
copy := LLARS_CSCopySelected()
if !IsObject(copy)
    return
if (LLARS_CSCopyIntent)
{
    LLARS_CSWorkspaceAssign(LLARS_CSCopyItem.Paths,copy)
    return
}
intent := LLARS_CSCopyItem.Script!="" && FileExist(LLARS_CSCopyItem.Script) && LLARS_ScriptBackupValid(LLARS_CSCopyItem.Paths.Local) ? "restore" : "inspect"
LLARS_CSCompareOpen(LLARS_CSCopyItem.Paths,copy.Path,copy.Digest,LLARS_CSCopyCurrentDigest,"CSCopies",intent)
return

CSCopyRenameClick:
copy := LLARS_CSCopySelected()
if !IsObject(copy)
    return
Gui, CSCopies:+OwnDialogs
oldName := copy.Name="(Unnamed)" ? "" : copy.Name
InputBox, newName, Name saved configuration, Enter a descriptive name (up to 80 characters). Leave blank to remove it.,, 450, 170,,,,,%oldName%
if ErrorLevel
    return
paths := LLARS_CSCopyItem.Paths
if !LLARS_ScriptBackupSetName(copy.Path,copy.Digest,newName,paths.Root,paths.Root . "\" . paths.Relative)
    MsgBox, 262192, Saved Configurations, Name could not be saved. Refresh and try again.
LLARS_CSCopiesRefresh()
return

CSCopySaveClick:
paths := LLARS_CSCopyItem.Paths
Gui, CSCopies:+OwnDialogs
if !LLARS_ScriptBackupValid(paths.Local) || LLARS_CSDirectoryOpen(paths.Relative)
{
    MsgBox, 262192, Saved Configurations, Close the script before saving its current configuration.
    return
}
MsgBox, 262180, Save configuration, Save the current Config.ini as a local backup? Older distinct copies will be retained.
IfMsgBox, No
    return
if !LLARS_ScriptBackupCapture(true,paths.Root,paths.Root . "\" . paths.Relative,true)
    MsgBox, 262192, Saved Configurations, The current file could not be protected.
else
    GuiControl, CSCopies:, CSCopyFactory, 1
LLARS_CSCopiesRefresh()
return

CSCopyImportClick:
if !LLARS_ScriptBackupValid(LLARS_CSCopyItem.Paths.Local)
    return
Gui, CSCopies:+OwnDialogs
FileSelectFile, source, 3,, Import saved configuration, INI files (*.ini)
if (source="" || !RegExMatch(source,"i)\.ini$") || !LLARS_ScriptBackupValid(source))
    return
LLARS_CSCompareOpen(LLARS_CSCopyItem.Paths,source,LLARS_ScriptBackupDigest(source),LLARS_CSCopyCurrentDigest,"CSCopies","import")
return

CSCopyTransfer:
if !LLARS_ScriptBackupValid(LLARS_CSCopyItem.Paths.Local)
    return
Gui, CSCopies:+OwnDialogs
FileSelectFile, source, 3, % A_ScriptDir . "\Scripts", Choose source script Config.ini (any registered script), INI files (*.ini)
if (source="" || !LLARS_ScriptBackupValid(source))
    return
sourceRelative := ""
for _,record in LLARS_SelectorRegistry.Entries
{
    relative := record.RootDirectory . "\" . record.RelativeDirectory
    if (source=A_ScriptDir . "\" . relative . "\Config.ini")
    {
        sourceRelative := relative
        break
    }
}
if (sourceRelative="" || sourceRelative=LLARS_CSCopyItem.Paths.Relative)
{
    MsgBox, 262192, Compare another script, Choose the Config.ini of another registered script or banking variant. For a portable INI use Import INI instead.
    return
}
LLARS_CSCompareOpen(LLARS_CSCopyItem.Paths,source,LLARS_ScriptBackupDigest(source),LLARS_CSCopyCurrentDigest,"CSCopies","transfer")
return

CSCopyExportClick:
copy := LLARS_CSCopySelected()
if !IsObject(copy)
    return
Gui, CSCopies:+OwnDialogs
MsgBox, 262180, Export configuration, This INI can contain your hotkeys and coordinates. Export the selected copy to a new file?
IfMsgBox, No
    return
FileSelectFile, destination, S16, Config.ini, Export configuration, INI files (*.ini)
if (destination="")
    return
if !RegExMatch(destination,"i)\.ini$")
    destination .= ".ini"
if (FileExist(destination) || LLARS_ScriptBackupDigest(copy.Path)!=copy.Digest
    || !LLARS_ScriptBackupCopy(copy.Path,destination,false))
    MsgBox, 262192, Export configuration, Export stopped. Choose a new file and refresh the selected copy.
else
    GuiControl, CSCopies:, CSCopyStatus, Exported. Review private settings before sharing.
return

CSCopyFolder:
paths := LLARS_CSCopyItem.Paths
if InStr(FileExist(paths.Current),"D")
    Run, % "explorer.exe """ . paths.Current . """"
else if InStr(FileExist(paths.History),"D")
    Run, % "explorer.exe """ . paths.History . """"
else
    MsgBox, 262192, Saved Configurations, No saved folder exists yet.
return

CSCopyClose:
CSCopiesGuiClose:
CSCopiesGuiEscape:
LLARS_CSCopyClose()
return

LLARS_CSCompareOpen(paths,source,digest,currentDigest,owner,intent)
{
    global LLARS_CSReview, LLARS_CSCompareHwnd, LLARS_CSCompareRows
    global CSCompareMode, CSCompareList, CSCompareDetail, CSCompareRaw, CSCompareApply
    Gui, %owner%:+OwnDialogs
    inspect := intent="inspect"
    if (!IsObject(paths) || digest="" || LLARS_ScriptBackupDigest(source)!=digest
        || (!inspect && (currentDigest="" || LLARS_ScriptBackupDigest(paths.Local)!=currentDigest))
        || (intent!="import" && intent!="transfer" && !LLARS_ScriptBackupSelectionAllowed(paths,source)))
    {
        MsgBox, 262192, Compare configurations, A configuration changed or became unavailable. Refresh and select it again.
        return
    }
    comparison := inspect ? {Changes:[],Rows:[],Unchanged:0,Kept:0} : LLARS_ScriptBackupCompare(paths.Local,source)
    FileRead, savedText, %source%
    if ErrorLevel
        return
    currentText := ""
    if !inspect
        FileRead, currentText, % paths.Local
    if ((!inspect && ErrorLevel) || !IsObject(comparison) || LLARS_ScriptBackupDigest(source)!=digest || (!inspect && LLARS_ScriptBackupDigest(paths.Local)!=currentDigest))
    {
        MsgBox, 262192, Compare configurations, The comparison changed while reading. Review again.
        return
    }
    LLARS_CSReview := {Paths:paths, Source:source, SavedDigest:digest, CurrentDigest:currentDigest, Owner:owner
        , Intent:intent, Comparison:comparison, SavedText:savedText, CurrentText:currentText}
    Gui, CSCompare:New, +Owner%owner% +OwnDialogs +AlwaysOnTop +HwndLLARS_CSCompareHwnd, Compare Configurations
    LLARS_VisualPrepare("CSCompare")
    LLARS_VisualModalHeader("CSCompare",970,inspect ? "Saved configuration" : "Compare configurations")
    LLARS_VisualCard("CSCompare",12,85,946,102)
    Gui, CSCompare:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, CSCompare:Add, Text, x24 y96 w922 h24 BackgroundTrans +0x4000, % StrReplace(paths.Relative,"&","&&")
    Gui, CSCompare:Add, Text, x24 y123 w922 h23 BackgroundTrans, % inspect ? "Read-only saved copy from Local AppData" : comparison.Changes.Length() . " compatible changes   /   " . comparison.Unchanged . " unchanged   /   " . comparison.Kept . " excluded"
    Gui, CSCompare:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSCompare:Add, Text, x24 y151 w922 h28 BackgroundTrans +Wrap, % inspect ? "Restore or reinstall the current script Config.ini before applying compatible values." : intent="import" ? "Confirm this INI belongs to the selected script and banking variant. Import saves a copy only." : intent="transfer" ? "Source: " . SubStr(source,StrLen(paths.Root)+2) . ". Compatible values only; check meaning and positions before use." : "Only compatible fields are replaced. Current values are protected before restoring."
    Gui, CSCompare:Add, DropDownList, x16 y201 w220 r4 vCSCompareMode gCSCompareRefresh, Differences only||All settings|Saved INI|Current INI
    Gui, CSCompare:Add, Text, x250 y205 w704 h25 BackgroundTrans, Select a row to see complete values.
    Gui, CSCompare:Add, ListView, x16 y239 w938 h311 -Multi NoSortHdr AltSubmit vCSCompareList gCSCompareSelected, Section|Setting|Current value|Saved value|Result
    Gui, CSCompare:Add, Edit, x16 y562 w938 h75 ReadOnly +Wrap vCSCompareDetail
    Gui, CSCompare:Add, Edit, x16 y239 w938 h398 ReadOnly -Wrap +HScroll Hidden vCSCompareRaw
    Gui, CSCompare:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, CSCompare:Add, Button, x16 y651 w254 h37 vCSCompareApply gCSCompareApplyClick, % intent="import" ? "Save imported copy" : intent="transfer" ? "Save compatible copy" : "Restore reviewed values"
    Gui, CSCompare:Add, Button, x782 y651 w172 h37 gCSCompareClose, Back
    if (intent="restore" && !comparison.Changes.Length())
        GuiControl, CSCompare:Disable, CSCompareApply
    if inspect
    {
        GuiControl, CSCompare:ChooseString, CSCompareMode, Saved INI
        GuiControl, CSCompare:Disable, CSCompareMode
        GuiControl, CSCompare:Hide, CSCompareApply
    }
    Gui, %owner%:+Disabled
    Gui, CSCompare:Show,w970 h703 Center
    LLARS_VisualFinish("CSCompare")
    LLARS_CSCompareRefresh()
}

LLARS_CSCompareRefresh()
{
    global LLARS_CSReview, LLARS_CSCompareRows
    GuiControlGet, mode, CSCompare:, CSCompareMode
    if (mode="Saved INI" || mode="Current INI")
    {
        GuiControl, CSCompare:Hide, CSCompareList
        GuiControl, CSCompare:Hide, CSCompareDetail
        GuiControl, CSCompare:, CSCompareRaw, % mode="Saved INI" ? LLARS_CSReview.SavedText : LLARS_CSReview.CurrentText
        GuiControl, CSCompare:Show, CSCompareRaw
        return
    }
    GuiControl, CSCompare:Hide, CSCompareRaw
    GuiControl, CSCompare:Show, CSCompareList
    GuiControl, CSCompare:Show, CSCompareDetail
    Gui, CSCompare:Default
    Gui, CSCompare:ListView, CSCompareList
    LV_Delete(), LLARS_CSCompareRows := []
    for _, r in LLARS_CSReview.Comparison.Rows
    {
        if (mode="Differences only" && r.Status="Unchanged")
            continue
        LLARS_CSCompareRows.Push(r)
        LV_Add("",r.Section,r.Key,LLARS_ScriptBackupPreviewValue(r.Current,r.HasCurrent),LLARS_ScriptBackupPreviewValue(r.Saved,r.HasSaved),r.Status)
    }
    LV_ModifyCol(1,195), LV_ModifyCol(2,115), LV_ModifyCol(3,212), LV_ModifyCol(4,212), LV_ModifyCol(5,180)
    if (LLARS_CSCompareRows.Length())
        LV_Modify(1,"Select Focus Vis")
    Gui, 1:Default
    LLARS_CSCompareDetail()
}

LLARS_CSCompareDetail()
{
    global LLARS_CSCompareRows
    Gui, CSCompare:Default
    Gui, CSCompare:ListView, CSCompareList
    index := LV_GetNext()
    Gui, 1:Default
    if (!index || !LLARS_CSCompareRows.HasKey(index))
        text := "No matching differences in this view."
    else
    {
        row := LLARS_CSCompareRows[index], nl := Chr(13) . Chr(10)
        text := "[" . row.Section . "] " . row.Key . "  /  " . row.Status . nl . "Current: "
            . LLARS_ScriptBackupPreviewValue(row.Current,row.HasCurrent) . nl . "Saved: " . LLARS_ScriptBackupPreviewValue(row.Saved,row.HasSaved)
    }
    GuiControl, CSCompare:, CSCompareDetail, %text%
}

LLARS_CSCompareClose()
{
    global LLARS_CSReview, LLARS_CSCompareRows, LLARS_CSCompareHwnd
    owner := LLARS_CSReview.Owner, paths := LLARS_CSReview.Paths
    Gui, CSCompare:Destroy
    LLARS_CSReview := "", LLARS_CSCompareRows := [], LLARS_CSCompareHwnd := 0
    Gui, %owner%:-Disabled
    if (owner="CSCopies")
        LLARS_CSCopiesRefresh()
    else if (owner="CSWorkspace")
    {
        LLARS_CSWorkspaceRefresh()
        LLARS_CSRefreshSelected({Paths:paths})
    }
    Gui, 1:Default
}

CSCompareRefresh:
LLARS_CSCompareRefresh()
return

CSCompareSelected:
if (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick" || (A_GuiEvent="I" && InStr(ErrorLevel,"S")))
    LLARS_CSCompareDetail()
return

CSCompareApplyClick:
review := LLARS_CSReview
if !IsObject(review) || review.Intent="inspect"
    return
Gui, CSCompare:+OwnDialogs
paths := review.Paths
if (review.Intent="transfer")
{
    MsgBox, 262180, Transfer configuration, Save a new destination-shaped copy containing the compatible values from the selected source script? No active configuration will change. Matching field names and types do not guarantee that the values mean the same thing in both scripts.
    IfMsgBox, No
        return
    if !LLARS_CSTransferCopy(paths,review.Source,review.SavedDigest,review.CurrentDigest,error)
    {
        MsgBox, 262192, Transfer configuration, % error!="" ? error : "Could not save the reviewed copy. Refresh and compare again."
        return
    }
    MsgBox, 262208, Transfer configuration, Saved a compatible copy in Local AppData. Select it to review or rename before restoring.
}
else if (review.Intent="import")
{
    MsgBox, 262180, Import configuration, Confirm this file is for the selected script and banking variant. LLARS will save a copy for later review; no active settings will change.
    IfMsgBox, No
        return
    if !LLARS_CSImportCopy(paths,review.Source,review.SavedDigest,review.CurrentDigest,error)
    {
        MsgBox, 262192, Import configuration, % error!="" ? error : "Could not archive the selected configuration."
        return
    }
    MsgBox, 262208, Import configuration, Saved in local history. Select it to compare before restoring.
}
else
{
    if LLARS_CSDirectoryOpen(paths.Relative)
    {
        MsgBox, 262192, Restore configuration, Close all script windows using this configuration before restoring it.
        return
    }
    MsgBox, 262180, Restore configuration, % "Restore " . review.Comparison.Changes.Length() . " reviewed compatible values? The current configuration will be protected first. Recheck saved positions and hotkeys before running."
    IfMsgBox, No
        return
    if !LLARS_ScriptBackupRestore(review.Source,changed,error,review.SavedDigest,review.CurrentDigest,paths.Root,paths.Root . "\" . paths.Relative)
    {
        MsgBox, 262192, Restore configuration, % error!="" ? error : "Restore stopped. The active file was not replaced."
        return
    }
    MsgBox, 262208, Restore configuration, % changed . " values restored. Recheck setup before running. " . error
}
LLARS_CSCompareClose()
return

CSCompareClose:
CSCompareGuiClose:
CSCompareGuiEscape:
LLARS_CSCompareClose()
return

LLARS_CSWorkspaceOpen(item := "", owner := "1")
{
    global LLARS_CSWorkspaceHwnd, LLARS_CSWorkspaceItem, LLARS_CSProfiles, LLARS_CSProfileID, CSProfileShared, CSProfileCaptureShared, CSProfileReviewShared, CSProfileRemoveShared
    global LLARS_CSWorkspaceOwner, LLARS_CSWorkspaceCandidates, LLARS_SelectorRegistry, CSProfileSourceStatus
    global CSProfileList, CSProfileConfigs, CSProfileDetail, CSProfileSource, CSProfileAssign, CSProfileReview, CSProfileRemove
    global CSProfileRename, CSProfileDuplicate, CSProfileDelete, CSProfileExport, CSProfileApply
    if (LLARS_CSWorkspaceHwnd && DllCall("IsWindow","Ptr",LLARS_CSWorkspaceHwnd))
    {
        WinActivate, % "ahk_id " . LLARS_CSWorkspaceHwnd
        return
    }
    LLARS_CSWorkspaceOwner := owner, LLARS_CSWorkspaceItem := "", LLARS_CSProfiles := [], LLARS_CSProfileID := ""
    LLARS_CSWorkspaceCandidates := [], choices := "", chosen := 0
    for _, record in LLARS_SelectorRegistry.Entries
    {
        candidate := LLARS_CSRecord(record,A_ScriptDir)
        if !IsObject(candidate.Paths) || LLARS_ConfigScriptDisabled(candidate.Script)
            continue
        LLARS_CSWorkspaceCandidates.Push(candidate)
        choices .= (choices="" ? "" : "|") . StrReplace(candidate.Name,"|"," / ")
        if IsObject(item) && candidate.Script!="" && candidate.Script=item.Script
            chosen := LLARS_CSWorkspaceCandidates.Length()
    }
    if (!chosen && IsObject(item) && IsObject(item.Paths))
    {
        LLARS_CSWorkspaceCandidates.Push(item)
        choices .= (choices="" ? "" : "|") . StrReplace(item.Name,"|"," / ")
        chosen := LLARS_CSWorkspaceCandidates.Length()
    }
    Gui, CSWorkspace:New, +Owner%owner% +OwnDialogs +AlwaysOnTop +HwndLLARS_CSWorkspaceHwnd, Workspace Profiles
    LLARS_VisualPrepare("CSWorkspace")
    LLARS_VisualModalHeader("CSWorkspace",970,"Workspace Profiles")
    LLARS_VisualCard("CSWorkspace",12,85,946,116)
    Gui, CSWorkspace:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, CSWorkspace:Add, Text, x24 y96 w922 h22 BackgroundTrans, Separate configurations by device and display layout
    Gui, CSWorkspace:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSWorkspace:Add, Text, x24 y124 w922 h45 +Wrap BackgroundTrans, % "Keep a saved set for each PC or display resolution and DPI scale. Example: Desktop - 2560 x 1440 at 125%; laptop - 1920 x 1080 at 100%."
    Gui, CSWorkspace:Add, Text, x24 y171 w922 h24 BackgroundTrans, Assign saved copies, then review and restore one entry or the whole workspace. No automatic DPI conversion.
    LLARS_VisualCard("CSWorkspace",12,214,330,377)
    LLARS_VisualCard("CSWorkspace",354,214,604,377)
    Gui, CSWorkspace:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, CSWorkspace:Add, Text, x24 y224 w306 h23 BackgroundTrans, Your workspaces
    Gui, CSWorkspace:Add, Text, x366 y224 w580 h23 BackgroundTrans, Saved configurations for this layout
    Gui, CSWorkspace:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSWorkspace:Add, ListView, x24 y255 w306 h245 -Multi NoSortHdr AltSubmit vCSProfileList gCSProfileSelected, Workspace|Configs
    Gui, CSWorkspace:Add, ListView, x366 y255 w580 h245 -Multi NoSortHdr AltSubmit vCSProfileConfigs gCSProfileConfigSelected, Script folder|Saved copy|State
    Gui, CSWorkspace:Add, Edit, x366 y511 w580 h65 ReadOnly +Wrap vCSProfileDetail
    Gui, CSWorkspace:Add, Button, x24 y511 w145 h30 gCSProfileNew, New workspace
    Gui, CSWorkspace:Add, Button, x181 y511 w149 h30 vCSProfileRename gCSProfileRenameClick, Edit details
    Gui, CSWorkspace:Add, Button, x24 y548 w145 h28 vCSProfileDuplicate gCSProfileDuplicateClick, Duplicate
    Gui, CSWorkspace:Add, Button, x181 y548 w149 h28 vCSProfileDelete gCSProfileDeleteClick, Delete profile
    Gui, CSWorkspace:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, CSWorkspace:Add, Text, x24 y605 w128 h26 BackgroundTrans, Add a script
    Gui, CSWorkspace:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSWorkspace:Add, DropDownList, x155 y600 w564 r12 AltSubmit vCSProfileSource gCSProfileSourceChanged, % "Choose a script...||" . choices
    Gui, CSWorkspace:Add, Button, x731 y600 w215 h32 vCSProfileAssign gCSProfileAssignClick, Choose saved copy
    Gui, CSWorkspace:Add, Text, x24 y641 w922 h26 BackgroundTrans vCSProfileSourceStatus
    Gui, CSWorkspace:Add, Button, x24 y676 w220 h36 vCSProfileReview gCSProfileReviewClick, Review / restore entry
    Gui, CSWorkspace:Add, Button, x256 y676 w220 h36 vCSProfileRemove gCSProfileRemoveClick, Remove entry
    Gui, CSWorkspace:Add, Button, x488 y676 w220 h36 gCSProfileRefresh, Refresh
    Gui, CSWorkspace:Add, Button, x724 y676 w222 h36 gCSProfileHelp, Help
    Gui, CSWorkspace:Add, Button, x24 y724 w220 h36 gCSProfileImportClick, Import workspace
    Gui, CSWorkspace:Add, Button, x256 y724 w220 h36 vCSProfileExport gCSProfileExportClick, Export workspace
    Gui, CSWorkspace:Add, Button, x488 y724 w220 h36 gCSProfileUndoClick, Undo / recover
    Gui, CSWorkspace:Add, Button, x724 y724 w222 h36 vCSProfileApply gCSProfileApplyClick, Apply workspace
    Gui, CSWorkspace:Add, Button, x24 y773 w300 h35 gCSProfileCaptureShared vCSProfileCaptureShared, Save current shared settings
    Gui, CSWorkspace:Add, Button, x336 y773 w300 h35 gCSProfileReviewShared vCSProfileReviewShared, Review shared settings
    Gui, CSWorkspace:Add, Button, x648 y773 w298 h35 gCSProfileRemoveShared vCSProfileRemoveShared, Remove shared settings
    Gui, CSWorkspace:Add, Text, x24 y817 w640 h24 BackgroundTrans vCSProfileShared
    Gui, CSWorkspace:Add, Button, x724 y813 w222 h35 gCSProfileClose, Close
    GuiControl, CSWorkspace:Choose, CSProfileSource, % chosen+1
    Gui, %owner%:+Disabled
    Gui, CSWorkspace:Show,w970 h863 Center
    LLARS_VisualFinish("CSWorkspace")
    LLARS_CSWorkspaceSource()
    LLARS_CSWorkspaceRefresh()
}

LLARS_CSWorkspaceSource()
{
    global LLARS_CSWorkspaceCandidates, LLARS_CSWorkspaceItem
    GuiControlGet, index, CSWorkspace:, CSProfileSource
    item := index>1 && LLARS_CSWorkspaceCandidates.HasKey(index-1) ? LLARS_CSWorkspaceCandidates[index-1] : ""
    LLARS_CSWorkspaceItem := item
    if IsObject(item)
    {
        LLARS_CSCheck(item)
        LLARS_CSSavedReview(item,LLARS_CSSavedCopies(item.Paths))
        status := item.State . " active  /  " . item.Backups . " saved copies in Local AppData"
    }
    else
        status := "Choose a script configured for this device/display, then select its saved copy."
    GuiControl, CSWorkspace:, CSProfileSourceStatus, %status%
    LLARS_CSWorkspaceAssignState()
}

LLARS_CSWorkspaceAssignState()
{
    global LLARS_CSWorkspaceItem
    item := LLARS_CSWorkspaceItem
    canAssign := IsObject(LLARS_CSWorkspaceSelected()) && IsObject(item) && IsObject(item.Paths)
        && (LLARS_ScriptBackupValid(item.Paths.Local) || item.Backups>0)
    command := "CSWorkspace:" . (canAssign ? "Enable" : "Disable")
    GuiControl, %command%, CSProfileAssign
}

CSProfileSourceChanged:
LLARS_CSWorkspaceSource()
return

LLARS_CSWorkspaceSelected()
{
    global LLARS_CSProfiles
    Gui, CSWorkspace:Default
    Gui, CSWorkspace:ListView, CSProfileList
    index := LV_GetNext()
    Gui, 1:Default
    return (index && LLARS_CSProfiles.HasKey(index)) ? LLARS_CSProfiles[index] : ""
}

LLARS_CSWorkspaceRefresh()
{
    global LLARS_CSProfiles, LLARS_CSProfileID, LLARS_CSProfileBusy
    current := LLARS_CSWorkspaceSelected()
    id := LLARS_CSProfileID!="" ? LLARS_CSProfileID : (IsObject(current) ? current.ID : "")
    LLARS_CSProfileBusy := true
    LLARS_CSProfiles := LLARS_CSWorkspaceList(A_ScriptDir)
    Gui, CSWorkspace:Default
    Gui, CSWorkspace:ListView, CSProfileList
    LV_Delete(), select := 0
    for _, profile in LLARS_CSProfiles
    {
        row := LV_Add("",profile.Name,profile.Configs.Count())
        if (profile.ID=id)
            select := row
    }
    LV_ModifyCol(1,220), LV_ModifyCol(2,62)
    if (LLARS_CSProfiles.Length())
        LV_Modify(select ? select : 1,"Select Focus Vis")
    Gui, 1:Default
    LLARS_CSProfileBusy := false
    LLARS_CSWorkspaceRender()
}

LLARS_CSWorkspaceRender()
{
    global LLARS_CSProfileEntries, LLARS_CSProfileBusy, LLARS_CSWorkspaceItem, LLARS_CSProfileID
    if LLARS_CSProfileBusy
        return
    profile := LLARS_CSWorkspaceSelected()
    LLARS_CSProfileID := IsObject(profile) ? profile.ID : ""
    LLARS_CSProfileBusy := true
    LLARS_CSProfileEntries := []
    Gui, CSWorkspace:Default
    Gui, CSWorkspace:ListView, CSProfileConfigs
    LV_Delete()
    if IsObject(profile)
        for relative,digest in profile.Configs
        {
            paths := LLARS_CSWorkspaceResolve(relative,A_ScriptDir)
            saved := LLARS_CSWorkspaceFind(paths,digest)
            status := !IsObject(saved) ? "Missing copy" : (!LLARS_ScriptBackupValid(paths.Local) ? "Local INI missing" : (saved.Matches ? "Matches current" : "Different"))
            LLARS_CSProfileEntries.Push({Relative:relative,Paths:paths,Saved:saved,Digest:digest,State:status})
            LV_Add("",relative,IsObject(saved) ? saved.Name : SubStr(digest,1,12),status)
        }
    LV_ModifyCol(1,292), LV_ModifyCol(2,130), LV_ModifyCol(3,132)
    if (LLARS_CSProfileEntries.Length())
        LV_Modify(1,"Select Focus Vis")
    Gui, 1:Default
    command := "CSWorkspace:" . (IsObject(profile) ? "Enable" : "Disable")
    for _, control in ["CSProfileRename","CSProfileDuplicate","CSProfileDelete","CSProfileExport","CSProfileApply","CSProfileCaptureShared"]
        GuiControl, %command%, %control%
    command := "CSWorkspace:" . (IsObject(profile) && IsObject(profile.Shared) ? "Enable" : "Disable")
    GuiControl, %command%, CSProfileReviewShared
    GuiControl, %command%, CSProfileRemoveShared
    sharedHint := IsObject(profile) && IsObject(profile.Shared) ? "Shared snapshot saved: global shortcuts and Movement Studio values." : "No shared settings attached. Save them here if desired."
    GuiControl, CSWorkspace:, CSProfileShared, %sharedHint%
    LLARS_CSWorkspaceAssignState()
    LLARS_CSProfileBusy := false
    LLARS_CSWorkspaceDetail()
}

LLARS_CSWorkspaceEntry()
{
    global LLARS_CSProfileEntries
    Gui, CSWorkspace:Default
    Gui, CSWorkspace:ListView, CSProfileConfigs
    index := LV_GetNext()
    Gui, 1:Default
    return (index && LLARS_CSProfileEntries.HasKey(index)) ? LLARS_CSProfileEntries[index] : ""
}

LLARS_CSWorkspaceDetail()
{
    profile := LLARS_CSWorkspaceSelected(), entry := LLARS_CSWorkspaceEntry()
    if !IsObject(profile)
        detail := "Create a workspace for a device, resolution or DPI layout. Assign a saved copy for each script you use there."
    else
    {
        detail := profile.Name . "  /  " . profile.Configs.Count() . " saved configurations"
        if (profile.Description!="")
            detail .= Chr(13) . Chr(10) . profile.Description
        if IsObject(entry)
            detail .= Chr(13) . Chr(10) . entry.Relative . " - " . entry.State
    }
    GuiControl, CSWorkspace:, CSProfileDetail, %detail%
    command := "CSWorkspace:" . (IsObject(entry) ? "Enable" : "Disable")
    GuiControl, %command%, CSProfileRemove
    canReview := IsObject(entry) && IsObject(entry.Saved) && IsObject(entry.Paths)
    command := "CSWorkspace:" . (canReview ? "Enable" : "Disable")
    GuiControl, %command%, CSProfileReview
    GuiControl, CSWorkspace:, CSProfileReview, % canReview && !LLARS_ScriptBackupValid(entry.Paths.Local) ? "View saved entry" : "Review / restore entry"
}

LLARS_CSWorkspaceEdit(action)
{
    global LLARS_CSProfileEditDraft, CSProfileEditName, CSProfileEditDescription
    previous := LLARS_CSWorkspaceSelected()
    if (action!="new" && !IsObject(previous))
        return
    LLARS_CSProfileEditDraft := {Action:action, Previous:previous}
    name := action="new" ? "" : previous.Name . (action="duplicate" ? " copy" : "")
    description := action="new" ? "" : previous.Description
    caption := action="new" ? "New workspace" : (action="duplicate" ? "Duplicate workspace" : "Edit workspace")
    Gui, CSProfileEdit:New, +OwnerCSWorkspace +OwnDialogs +AlwaysOnTop, %caption%
    LLARS_VisualPrepare("CSProfileEdit")
    LLARS_VisualModalHeader("CSProfileEdit",630,caption)
    LLARS_VisualCard("CSProfileEdit",12,85,606,108)
    Gui, CSProfileEdit:Font, % LLARS_ThemeFont("s12 Bold"), Segoe UI
    Gui, CSProfileEdit:Add, Text, x26 y96 w578 h26 BackgroundTrans, Give this setup a recognizable name
    Gui, CSProfileEdit:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSProfileEdit:Add, Text, x26 y128 w578 h56 +Wrap BackgroundTrans, % "Use a separate workspace for each computer or display setup. For example: Desktop - 1440p / 125% or Laptop - 1080p / 100%. The profile remembers saved INIs; it does not rescale coordinates automatically."
    LLARS_VisualCard("CSProfileEdit",12,205,606,190)
    Gui, CSProfileEdit:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, CSProfileEdit:Add, Text, x26 y218 w578 h25 BackgroundTrans, Workspace name
    Gui, CSProfileEdit:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSProfileEdit:Add, Edit, x26 y247 w578 h32 Limit80 vCSProfileEditName, %name%
    Gui, CSProfileEdit:Font, % LLARS_ThemeFont("s11 Bold"), Segoe UI
    Gui, CSProfileEdit:Add, Text, x26 y292 w578 h25 BackgroundTrans, Setup notes (optional)
    Gui, CSProfileEdit:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, CSProfileEdit:Add, Edit, x26 y321 w578 h60 +Wrap WantReturn Limit500 vCSProfileEditDescription, %description%
    Gui, CSProfileEdit:Add, Text, x26 y405 w578 h41 +Wrap BackgroundTrans, Record the device, resolution, Windows scaling and game window layout. Verify positions and hotkeys after restoring a saved configuration.
    Gui, CSProfileEdit:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, CSProfileEdit:Add, Button, x26 y453 w280 h36 gCSProfileEditSave, Save workspace
    Gui, CSProfileEdit:Add, Button, x324 y453 w280 h36 gCSProfileEditCancel, Cancel
    Gui, CSWorkspace:+Disabled
    Gui, CSProfileEdit:Show, w630 h504 Center
    LLARS_VisualFinish("CSProfileEdit")
}

LLARS_CSWorkspaceEditClose()
{
    global LLARS_CSProfileEditDraft
    Gui, CSProfileEdit:Destroy
    LLARS_CSProfileEditDraft := ""
    Gui, CSWorkspace:-Disabled
    Gui, CSWorkspace:Default
    LLARS_VisualPruneButtonRegistry()
}

CSProfileEditSave:
LLARS_CSWorkspaceEditSave()
return

CSProfileEditCancel:
CSProfileEditGuiClose:
CSProfileEditGuiEscape:
LLARS_CSWorkspaceEditClose()
return

LLARS_CSWorkspaceEditSave()
{
    global LLARS_CSProfileEditDraft, LLARS_CSProfileID
    draft := LLARS_CSProfileEditDraft
    if !IsObject(draft)
        return
    GuiControlGet, name, CSProfileEdit:, CSProfileEditName
    GuiControlGet, description, CSProfileEdit:, CSProfileEditDescription
    Gui, CSProfileEdit:+OwnDialogs
    name := Trim(name), description := Trim(RegExReplace(description,"[\r\n\t]+"," "))
    if !LLARS_CSWorkspaceNameValid(name)
    {
        MsgBox, 262192, Workspace Profiles, Enter a single-line name of up to 80 characters.
        return
    }
    if (StrLen(description)>500 || RegExMatch(description,"[\x00-\x1F]"))
    {
        MsgBox, 262192, Workspace Profiles, Setup notes must be 500 characters or fewer.
        return
    }
    previous := draft.Previous, action := draft.Action
    if (action="edit")
        p := previous.Clone(), expected := previous.Digest
    else
    {
        p := {ID:LLARS_CSWorkspaceID(), Created:A_NowUTC, Configs:action="duplicate" ? previous.Configs.Clone() : {}}
        expected := ""
        if (action="duplicate" && IsObject(previous.Shared))
            p.Shared := previous.Shared.Clone()
    }
    p.Name := name, p.Description := description
    if !LLARS_CSWorkspaceSave(p,A_ScriptDir,expected)
    {
        MsgBox, 262192, Workspace Profiles, Could not save workspace. Close and refresh before trying again.
        return
    }
    LLARS_CSProfileID := p.ID
    LLARS_CSWorkspaceEditClose()
    LLARS_CSWorkspaceRefresh()
}

LLARS_CSWorkspaceAssign(paths,copy)
{
    global LLARS_CSProfileID
    profile := LLARS_CSWorkspaceSelected()
    if !IsObject(profile)
        return
    Gui, CSCopies:+OwnDialogs
    MsgBox, 262180, Assign configuration, % "Remember " . copy.Name . " in workspace " . profile.Name . "? An earlier reference for the same configuration folder will be replaced. Active settings do not change."
    IfMsgBox, No
        return
    if !LLARS_CSWorkspacePin(paths,copy.Path,copy.Digest)
    {
        MsgBox, 262192, Workspace Profiles, The saved copy could not be protected. Refresh and try again.
        return
    }
    p := profile.Clone(), p.Configs := profile.Configs.Clone()
    p.Configs[paths.Relative] := copy.Digest
    if !LLARS_CSWorkspaceSave(p,A_ScriptDir,profile.Digest)
    {
        MsgBox, 262192, Workspace Profiles, Workspace changed or could not be saved. Your snapshots remain protected.
        return
    }
    LLARS_CSProfileID := p.ID
    LLARS_CSCopyClose()
}

CSProfileSelected:
if (!LLARS_CSProfileBusy && (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick" || (A_GuiEvent="I" && InStr(ErrorLevel,"S"))))
    LLARS_CSWorkspaceRender()
return

CSProfileConfigSelected:
if (!LLARS_CSProfileBusy && (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick" || (A_GuiEvent="I" && InStr(ErrorLevel,"S"))))
    LLARS_CSWorkspaceDetail()
return

CSProfileNew:
LLARS_CSWorkspaceEdit("new")
return

CSProfileRenameClick:
LLARS_CSWorkspaceEdit("edit")
return

CSProfileDuplicateClick:
LLARS_CSWorkspaceEdit("duplicate")
return

CSProfileDeleteClick:
profile := LLARS_CSWorkspaceSelected()
if !IsObject(profile)
    return
Gui, CSWorkspace:+OwnDialogs
MsgBox, 262180, Delete workspace, % "Delete workspace " . profile.Name . "? Saved configurations and active settings will not be deleted."
IfMsgBox, No
    return
if !LLARS_CSWorkspaceDelete(profile)
    MsgBox, 262192, Workspace Profiles, Workspace could not be deleted. Refresh first.
LLARS_CSProfileID := ""
LLARS_CSWorkspaceRefresh()
return

CSProfileAssignClick:
if IsObject(LLARS_CSWorkspaceItem) && IsObject(LLARS_CSWorkspaceSelected())
    LLARS_CSCopiesOpen(LLARS_CSWorkspaceItem,true)
return

CSProfileReviewClick:
entry := LLARS_CSWorkspaceEntry()
if IsObject(entry) && IsObject(entry.Saved) && IsObject(entry.Paths)
{
    intent := LLARS_ScriptBackupValid(entry.Paths.Local) ? "restore" : "inspect"
    LLARS_CSCompareOpen(entry.Paths,entry.Saved.Path,entry.Saved.Digest,LLARS_ScriptBackupDigest(entry.Paths.Local),"CSWorkspace",intent)
}
return

CSProfileRemoveClick:
profile := LLARS_CSWorkspaceSelected(), entry := LLARS_CSWorkspaceEntry()
if !IsObject(profile) || !IsObject(entry)
    return
Gui, CSWorkspace:+OwnDialogs
MsgBox, 262180, Remove reference, Remove this configuration reference from the workspace? The saved copy will be kept.
IfMsgBox, No
    return
p := profile.Clone(), p.Configs := profile.Configs.Clone()
p.Configs.Delete(entry.Relative)
if !LLARS_CSWorkspaceSave(p,A_ScriptDir,profile.Digest)
    MsgBox, 262192, Workspace Profiles, Workspace could not be saved. Refresh first.
LLARS_CSWorkspaceRefresh()
return

CSProfileRefresh:
LLARS_CSWorkspaceSource()
LLARS_CSWorkspaceRefresh()
return

CSProfileExportClick:
profile := LLARS_CSWorkspaceSelected()
if !IsObject(profile)
    return
Gui, CSWorkspace:+OwnDialogs
MsgBox, 262180, Export workspace, Export the workspace and its actual saved Config.ini files? They may contain personal hotkeys, coordinates and other settings. Share only with people you trust.
IfMsgBox, No
    return
FileSelectFolder, parent, , 3, Choose a folder for a new portable workspace package
if (parent="")
    return
if !LLARS_WorkspaceExport(profile,parent,destination,error)
    MsgBox, 262192, Workspace Profiles, % error!="" ? error : "The package could not be completed. No existing files were changed."
else
{
    MsgBox, 262208, Workspace Profiles, % "Portable workspace saved. Keep the entire new folder together.`n`n" . destination
    Run, %destination%
}
return

CSProfileImportClick:
Gui, CSWorkspace:+OwnDialogs
FileSelectFile, source, 3,, Select Workspace.ini from the exported folder, INI files (*.ini)
if (source="")
    return
p := LLARS_CSWorkspaceRead(source,A_ScriptDir)
if !IsObject(p) || (IsObject(p.Shared) && !LLARS_WorkspaceSharedValid(p.Shared))
{
    MsgBox, 262192, Workspace Profiles, This is not a compatible workspace manifest.
    return
}
SplitPath, source,, sourceFolder
portable := !!FileExist(sourceFolder . "\Copies")
MsgBox, 262180, Import workspace, % "Import " . p.Name . " with " . p.Configs.Count() . (portable ? " saved configuration files?" : " references only? Actual copies are not included.") . "`n`nNo active configurations will change. Review the settings before applying them on this display."
IfMsgBox, No
    return
if (portable && !LLARS_WorkspaceImport(p,source,error))
{
    MsgBox, 262192, Workspace Profiles, % error!="" ? error : "The package could not be verified."
    return
}
p.ID := LLARS_CSWorkspaceID(), p.Created := A_NowUTC
if !LLARS_CSWorkspaceSave(p,A_ScriptDir)
    MsgBox, 262192, Workspace Profiles, Workspace could not be imported.
else
    LLARS_CSProfileID := p.ID
LLARS_CSWorkspaceRefresh()
return

CSProfileApplyClick:
profile := LLARS_CSWorkspaceSelected()
if !IsObject(profile)
    return
plan := LLARS_WorkspacePlan(profile)
if (plan.Blocked || !plan.Changed || plan.Rows.Length()>200)
{
    detail := plan.Blocked ? "Resolve these entries before applying:" : (!plan.Changed ? "No compatible changes to apply." : "Apply at most 200 entries at a time.")
    for _, row in plan.Rows
        if (row.State!="")
            detail .= "`n" . row.Relative . ": " . row.State
    MsgBox, 262192, Workspace Profiles, %detail%
    return
}
LLARS_WorkspaceReviewOpen(plan)
return

CSProfileUndoClick:
base := LLARS_WorkspaceTransactions()
if (base="" || !FileExist(base))
{
    MsgBox, 262208, Workspace Profiles, No saved workspace transactions on this PC.
    return
}
Gui, CSWorkspace:+OwnDialogs
FileSelectFile, file, 3, %base%, Select Transaction.ini to undo or recover, INI files (*.ini)
if (file="")
    return
journal := LLARS_WorkspaceJournalRead(file)
if !IsObject(journal)
{
    MsgBox, 262192, Workspace Profiles, This transaction is not verified for the current installation.
    return
}
MsgBox, 262180, Undo workspace, % "Return " . journal.Rows.Length() . " configuration files to their captured pre-apply values? Files that have changed since applying will not be overwritten."
IfMsgBox, No
    return
if !LLARS_WorkspaceUndo(file,error)
    MsgBox, 262192, Workspace Profiles, % error!="" ? error : "Could not recover the selected transaction."
else
    MsgBox, 262208, Workspace Profiles, Original configurations restored. Recheck Setup before running.
LLARS_CSWorkspaceRefresh()
return

CSProfileHelp:
LLARS_HelpOpen("workspace-profiles")
LLARS_HelpRaiseForStudio()
return

CSProfileClose:
CSWorkspaceGuiClose:
CSWorkspaceGuiEscape:
owner := LLARS_CSWorkspaceOwner
Gui, CSProfileEdit:Destroy
LLARS_CSProfileEditDraft := ""
Gui, CSWorkspace:Destroy
LLARS_CSWorkspaceHwnd := 0
Gui, %owner%:-Disabled
if (owner="ConfigStudio")
    LLARS_CSRefreshSelected(LLARS_CSWorkspaceItem)
Gui, 1:Default
LLARS_VisualPruneButtonRegistry()
return

LLARS_WorkspaceReviewOpen(plan)
{
    global LLARS_WorkspacePlanDraft, LLARS_WorkspaceReviewHwnd, WorkspaceReviewList, WorkspaceReviewDetail, WorkspaceReviewApply
    LLARS_WorkspacePlanDraft := plan
    Gui, WorkspaceReview:New, +OwnerCSWorkspace +OwnDialogs +AlwaysOnTop +HwndLLARS_WorkspaceReviewHwnd, LLARS - Review Workspace
    LLARS_VisualPrepare("WorkspaceReview")
    LLARS_VisualModalHeader("WorkspaceReview",900,"Review Workspace")
    Gui, WorkspaceReview:Font, % LLARS_ThemeFont("s13 Bold"), Segoe UI
    Gui, WorkspaceReview:Add, Text, x16 y92 w868 h30 BackgroundTrans, % plan.Profile.Name
    Gui, WorkspaceReview:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, WorkspaceReview:Add, Text, x16 y127 w868 h41 BackgroundTrans +Wrap, % plan.Changed . " compatible changes across " . plan.Rows.Length() . " configurations. " . plan.Excluded . " incompatible or current-only fields will remain unchanged. Original files are saved before any apply."
    Gui, WorkspaceReview:Add, ListView, x16 y180 w868 h242 -Multi NoSortHdr vWorkspaceReviewList gWorkspaceReviewSelect, Script folder|Values to restore|Excluded
    for _,row in plan.Rows
        LV_Add("",row.Relative,row.Changes.Length(),row.Excluded)
    LV_ModifyCol(1,590),LV_ModifyCol(2,134),LV_ModifyCol(3,110)
    Gui, WorkspaceReview:Add, Edit, x16 y432 w868 h155 ReadOnly +Wrap vWorkspaceReviewDetail
    Gui, WorkspaceReview:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, WorkspaceReview:Add, Button, x16 y602 w280 h40 gWorkspaceReviewApply vWorkspaceReviewApply, Apply reviewed workspace
    Gui, WorkspaceReview:Add, Button, x604 y602 w280 h40 gWorkspaceReviewClose, Back
    Gui, CSWorkspace:+Disabled
    Gui, WorkspaceReview:Show,w900 h657 Center
    LLARS_VisualFinish("WorkspaceReview")
    Gui, WorkspaceReview:ListView, WorkspaceReviewList
    LV_Modify(1,"Select Focus Vis")
    LLARS_WorkspaceReviewDetail()
    GuiControl, WorkspaceReview:Focus, WorkspaceReviewApply
}
LLARS_WorkspaceReviewDetail()
{
    global LLARS_WorkspacePlanDraft
    Gui, WorkspaceReview:Default
    Gui, WorkspaceReview:ListView, WorkspaceReviewList
    index := LV_GetNext(), text := ""
    if (index && IsObject(LLARS_WorkspacePlanDraft.Rows[index]))
    {
        row := LLARS_WorkspacePlanDraft.Rows[index]
        for _,change in row.Changes
            text .= "[" . change.Section . "] " . change.Key . " → " . LLARS_ScriptBackupPreviewValue(change.Value,true) . "`r`n"
        if (text="")
            text := "No compatible values need changing."
    }
    GuiControl, WorkspaceReview:, WorkspaceReviewDetail, %text%
}
WorkspaceReviewSelect:
if (A_GuiEvent="Normal" || A_GuiEvent="DoubleClick" || (A_GuiEvent="I" && InStr(ErrorLevel,"S")))
    LLARS_WorkspaceReviewDetail()
return
WorkspaceReviewApply:
if !IsObject(LLARS_WorkspacePlanDraft)
    return
Gui, WorkspaceReview:+OwnDialogs
MsgBox, 262180, Apply workspace, Apply the reviewed compatible values for all listed files? Close running scripts first. Verify positions, hotkeys and display layout before running.
IfMsgBox, No
    return
if !LLARS_WorkspaceApply(LLARS_WorkspacePlanDraft,journalFile,error)
    MsgBox, 262192, Workspace Profiles, % (error!="" ? error : "Apply could not be completed.") . (journalFile!="" ? "`n`nRecovery journal:`n" . journalFile : "")
else
    MsgBox, 262208, Workspace Profiles, % "Workspace applied. Use Undo / recover to return to your earlier configuration files if needed. Recheck Setup.`n`n" . journalFile
Gosub, WorkspaceReviewClose
return
WorkspaceReviewGuiClose:
WorkspaceReviewGuiEscape:
WorkspaceReviewClose:
Gui, WorkspaceReview:Destroy
LLARS_WorkspaceReviewHwnd := 0, LLARS_WorkspacePlanDraft := ""
Gui, CSWorkspace:-Disabled
LLARS_CSWorkspaceRefresh()
if LLARS_CSWorkspaceHwnd
    WinActivate, % "ahk_id " . LLARS_CSWorkspaceHwnd
return

#Include %A_LineFile%\..\LLARS_WorkspaceTransfer.ahk
#Include %A_LineFile%\..\LLARS_WorkspaceShared.ahk
#Include %A_LineFile%\..\LLARS_ReadinessContext.ahk
