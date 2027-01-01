#Requires AutoHotkey v1.1.37.02
#NoEnv
#NoTrayIcon
SetBatchLines, -1
ExitApp, % LLARS_CSWorkerEntry()

; A separate process isolates filesystem reads from the Launcher message
; loop. Including the Launcher after ExitApp shares its definitions without
; executing its startup, input initialization, hotkeys or GUI.
#Include %A_ScriptDir%\..\LLARS Launcher.ahk

LLARS_CSWorkerEntry()
{
    global LLARS_CSRows, LLARS_CSKnown, LLARS_CSSearchFolders, LLARS_CSFolderSeen, LLARS_CSKnownFolders, LLARS_CSBackupFolders
    if (A_Args.Length()!=2 || !RegExMatch(A_Args[2],"^\d+$"))
        return 1
    SplitPath, A_ScriptDir,, root
    dir := A_Args[1], storage := LLARS_StorageRoot()
    prefix := storage . "\Configuration Review\scan.llars-"
    if (storage="" || InStr(dir,prefix)!=1 || !RegExMatch(SubStr(dir,StrLen(prefix)+1),"^\d+-\d+-\d+\.tmp$")
        || LLARS_StorageReparse(storage . "\Configuration Review") || LLARS_StorageReparse(dir))
        return 2
    owner := DllCall("OpenProcess","UInt",0x100000,"Int",0,"UInt",A_Args[2],"Ptr")
    if !owner
        return 3
    try
    {
        request := dir . "\request.dat"
        FileGetSize, size, %request%
        if (ErrorLevel || size<1 || size>4194304)
            return 4
        FileRead, raw, %request%
        if ErrorLevel
            return 4
        LLARS_CSRows := [], LLARS_CSKnown := {}, LLARS_CSKnownFolders := {}, LLARS_CSFolderSeen := {}
        LLARS_CSSearchFolders := [root . "\Scripts",root . "\Scripts - Menu Entry Swapper"]
        LLARS_CSBackupFolders := [], cache := {}
        Loop, Parse, raw, `n, `r
        {
            if (A_LoopField="")
                continue
            f := LLARS_CSReviewUnpack(A_LoopField)
            if (f.Length()!=6 || (f[4]!="Scripts" && f[4]!="Scripts - Menu Entry Swapper"))
                return 5
            record := {Name:f[1],ScriptFamily:f[2],Category:f[3],RootDirectory:f[4],RelativeDirectory:f[5],FileName:f[6]}
            item := LLARS_CSRecord(record,root)
            LLARS_CSRows.Push(item)
            if (item.Script!="")
                LLARS_CSKnown[LLARS_CSLower(item.Script)] := true
            if IsObject(item.Paths)
                LLARS_CSKnownFolders[LLARS_CSLower(item.Paths.Relative)] := true
        }
        base := storage . "\Script Config Backups"
        if !LLARS_StorageReparse(base)
            for _, branch in ["Current","History"]
            {
                anchor := base . "\" . branch
                if !LLARS_StorageReparse(anchor)
                    for _, family in ["Scripts","Scripts - Menu Entry Swapper"]
                        LLARS_CSBackupFolders.Push({Dir:anchor . "\" . family,Anchor:anchor,Branch:branch})
            }
        index := 1
        while (index<=LLARS_CSRows.Length() || LLARS_CSSearchFolders.Length() || LLARS_CSBackupFolders.Length())
        {
            if (DllCall("WaitForSingleObject","Ptr",owner,"UInt",0,"UInt")!=258)
                return 6
            if (index<=LLARS_CSRows.Length())
            {
                item := LLARS_CSRows[index]
                try LLARS_CSReviewItem(item,cache)
                catch e
                {
                    item.State := "Review needed", item.Checked := "", item.Required := 0, item.Ready := 0
                    item.Backups := "", item.SavedReady := 0, item.SavedUseful := 0, item.Preflight := "", item.Findings := []
                    item.CanOpen := false, item.CanSaved := false, item.ActiveValid := false
                    item.Reason := "This configuration could not be fully reviewed. Check file access and refresh."
                }
                if !LLARS_CSReviewWrite(dir . "\row-" . index . ".dat",LLARS_CSReviewEncode(item))
                    return 7
                index++
            }
            else if LLARS_CSSearchFolders.Length()
                LLARS_CSDiscoverOne(LLARS_CSSearchFolders.Pop(),root)
            else
                LLARS_CSDiscoverBackup(LLARS_CSBackupFolders.Pop(),root)
            Sleep, 1
        }
        return LLARS_CSReviewWrite(dir . "\done.dat",index-1) ? 0 : 7
    }
    catch e
        return 8
    finally
        DllCall("CloseHandle","Ptr",owner)
}
