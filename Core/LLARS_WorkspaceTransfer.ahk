LLARS_WorkspaceRegistered(paths)
{
    global LLARS_SelectorRegistry
    if !IsObject(paths) || !IsObject(LLARS_SelectorRegistry)
        return ""
    for _, record in LLARS_SelectorRegistry.Entries
        if (record.RootDirectory . "\" . record.RelativeDirectory = paths.Relative)
        {
            script := paths.Root . "\" . paths.Relative . "\" . record.FileName
            if LLARS_ImportSafePath(script) && !LLARS_ConfigScriptDisabled(script)
                return script
        }
    return ""
}

LLARS_WorkspaceExport(profile, parent, ByRef destination, ByRef error)
{
    error := "", destination := ""
    if !IsObject(profile) || !LLARS_ImportSafePath(parent) || !InStr(FileExist(parent),"D")
        return false
    if ((!profile.Configs.Count() && !IsObject(profile.Shared)) || profile.Configs.Count()>200)
    {
        error := "Choose a workspace with shared settings or up to 200 saved configurations."
        return false
    }
    source := LLARS_CSWorkspacePath(profile.ID)
    if (LLARS_ScriptBackupDigest(source)!=profile.Digest)
    {
        error := "Workspace changed before export. Refresh and try again."
        return false
    }
    payloads := {}
    for relative,digest in profile.Configs
    {
        paths := LLARS_CSWorkspaceResolve(relative,A_ScriptDir)
        saved := LLARS_CSWorkspaceFind(paths,digest)
        if !IsObject(saved) || !LLARS_ImportSafePath(saved.Path) || LLARS_ScriptBackupDigest(saved.Path)!=digest
        {
            error := "Saved copy missing or changed: " . relative
            return false
        }
        payloads[digest] := saved.Path
    }
    id := LLARS_CSWorkspaceID()
    if (id="")
        return false
    parent := RTrim(parent,"\")
    pending := parent . "\LLARS Workspace pending " . id
    destination := parent . "\LLARS Workspace " . SubStr(id,1,12)
    copies := pending . "\Copies"
    if FileExist(destination) || !DllCall("CreateDirectoryW","WStr",pending,"Ptr",0,"Int")
    {
        destination := ""
        error := "Could not create a new export folder. Existing files were kept."
        return false
    }
    ownedCopies := false, written := {}, published := false
    try
    {
        if !LLARS_ImportSafePath(pending) || !DllCall("CreateDirectoryW","WStr",copies,"Ptr",0,"Int")
        {
            error := "Could not create the workspace Copies folder."
            return false
        }
        ownedCopies := true
        manifest := pending . "\Workspace.ini"
        if (LLARS_ScriptBackupDigest(source)!=profile.Digest || !LLARS_ScriptBackupCopy(source,manifest))
        {
            error := "Workspace changed or could not be copied. Refresh and try again."
            return false
        }
        written[manifest] := profile.Digest
        if (LLARS_ScriptBackupDigest(manifest)!=profile.Digest)
            return false
        for digest,file in payloads
        {
            target := copies . "\" . digest . ".ini"
            if !LLARS_ImportSafePath(file) || LLARS_ScriptBackupDigest(file)!=digest || !LLARS_ScriptBackupCopy(file,target)
            {
                error := "A saved configuration changed or could not be copied. Refresh and try again."
                return false
            }
            written[target] := digest
            if (LLARS_ScriptBackupDigest(target)!=digest)
                return false
        }
        if (LLARS_ScriptBackupDigest(source)!=profile.Digest)
            return false
        if !LLARS_ImportSafePath(copies)
            return false
        ; Verify the staged manifest and every payload again before publishing.
        for file,digest in written
            if !LLARS_ImportSafePath(file) || LLARS_ScriptBackupDigest(file)!=digest
                return false
        Loop, Files, % pending . "\*", FD
            if (A_LoopFileName!="Copies" && A_LoopFileName!="Workspace.ini")
                return false
        Loop, Files, % copies . "\*", FD
            if !written.HasKey(copies . "\" . A_LoopFileName)
                return false
        if !DllCall("MoveFileExW","WStr",pending,"WStr",destination,"UInt",8,"Int")
            return false
        published := true
        return true
    }
    catch e
    {
        error := "The workspace export could not be completed."
        return false
    }
    finally
    {
        if !published
        {
            destination := ""
            if (error="")
                error := "The workspace export could not be verified or completed."
            if !LLARS_WorkspaceExportCleanup(pending,copies,ownedCopies,written)
                error .= "`n`nAn incomplete export remains here. Review its contents before sharing or deleting it:`n" . pending
            else
                error .= "`n`nIncomplete export removed. Existing files and active configurations were not changed."
        }
    }
}

LLARS_WorkspaceExportCleanup(pending,copies,ownedCopies,written)
{
    ; Delete only verified files created by this export. Never remove a tree
    ; recursively or delete files that have changed since they were copied.
    if !LLARS_ImportSafePath(pending)
        return false
    for file,digest in written
        if LLARS_ImportSafePath(file) && LLARS_ScriptBackupDigest(file)=digest
            LLARS_StorageDeleteTemp(file)
    if ownedCopies && LLARS_ImportSafePath(copies)
        LLARS_StorageRemoveEmptyDirectory(copies)
    return LLARS_StorageRemoveEmptyDirectory(pending)
}

LLARS_WorkspaceImport(profile, source, ByRef error)
{
    error := ""
    SplitPath, source,, folder
    copies := folder . "\Copies"
    if !IsObject(profile) || !LLARS_ImportSafePath(source) || !LLARS_ImportSafePath(copies)
        return false
    if ((!profile.Configs.Count() && !IsObject(profile.Shared)) || profile.Configs.Count()>200)
    {
        error := "Portable workspace must contain shared settings or up to 200 configurations."
        return false
    }
    previous := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previous%
        error := "Configuration storage is busy."
        return false
    }
    try
    {
        ; Validate all bytes before archiving any of the imported copies.
        if (LLARS_ScriptBackupDigest(source)!=profile.Digest)
            return false
        for relative,digest in profile.Configs
        {
            file := copies . "\" . digest . ".ini", paths := LLARS_CSWorkspaceResolve(relative,A_ScriptDir)
            if !IsObject(paths) || !LLARS_ImportSafePath(file) || !LLARS_ScriptBackupValid(file) || LLARS_ScriptBackupDigest(file)!=digest
            {
                error := "Invalid or missing package payload: " . relative
                return false
            }
        }
        for relative,digest in profile.Configs
        {
            paths := LLARS_ScriptBackupPaths("",true,A_ScriptDir,A_ScriptDir . "\" . relative)
            file := copies . "\" . digest . ".ini"
            if !IsObject(paths) || LLARS_ScriptBackupDigest(file)!=digest || !LLARS_ScriptBackupArchive(paths,file) || !IsObject(LLARS_CSWorkspaceFind(paths,digest))
            {
                error := "Could not archive " . relative . ". Earlier verified copies remain saved; no active files were changed."
                return false
            }
        }
        return true
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previous%
    }
}

LLARS_WorkspacePlan(profile)
{
    plan := {Profile:profile,Rows:[],Blocked:0,Changed:0,Excluded:0}
    if !IsObject(profile)
        return plan
    for relative,digest in profile.Configs
    {
        paths := LLARS_CSWorkspaceResolve(relative,A_ScriptDir), saved := LLARS_CSWorkspaceFind(paths,digest)
        row := {Relative:relative,Paths:paths,Saved:saved,Current:"",Changes:[],Excluded:0,State:""}
        if !IsObject(paths) || !IsObject(saved) || !LLARS_ScriptBackupValid(paths.Local) || !LLARS_WorkspaceRegistered(paths)
            row.State := "Missing installed script, active INI or saved copy"
        else if LLARS_CSDirectoryOpen(relative)
            row.State := "Close the running script"
        else
        {
            row.Current := LLARS_ScriptBackupDigest(paths.Local)
            compare := LLARS_ScriptBackupCompare(paths.Local,saved.Path)
            if (!IsObject(compare) || row.Current="" || LLARS_ScriptBackupDigest(paths.Local)!=row.Current || LLARS_ScriptBackupDigest(saved.Path)!=digest)
                row.State := "Configuration unreadable or changed"
            else
            {
                row.Changes := compare.Changes, row.Excluded := compare.Kept
                plan.Excluded += row.Excluded
                plan.Changed += row.Changes.Length()
            }
        }
        if (row.State!="")
            plan.Blocked++
        plan.Rows.Push(row)
    }
    return plan
}

LLARS_WorkspaceTransactions(create := false)
{
    base := LLARS_StorageRoot()
    if (base="")
        return ""
    folder := base . "\Workspace Transactions"
    if LLARS_StorageReparse(folder) || (create && (!LLARS_StorageEnsureDirectory(folder) || !LLARS_ImportSafePath(folder)))
        return ""
    return folder
}

LLARS_WorkspaceJournal(folder, root, rows)
{
    text := "[Transaction]`r`nSchema=1`r`nRoot=x" . root . "`r`nCount=" . rows.Length() . "`r`n"
    for i,row in rows
        text .= "`r`n[Entry" . i . "]`r`nRelative=" . row.Relative . "`r`nBefore=" . row.Before . "`r`nAfter=" . row.After . "`r`n"
    return LLARS_WriteTextAtomic(folder . "\Transaction.ini",text,"UTF-16",false)
}

LLARS_WorkspaceJournalRead(file)
{
    folder := LLARS_WorkspaceTransactions()
    if (folder="" || !LLARS_ImportSafePath(file) || !LLARS_ScriptBackupValid(file))
        return ""
    SplitPath, file, name, dir
    SplitPath, dir, id, parent
    if (parent!=folder || name!="Transaction.ini" || !RegExMatch(id,"^\d{14}-[a-f0-9]{32}$"))
        return ""
    IniRead, schema, %file%, Transaction, Schema, ERROR
    IniRead, root, %file%, Transaction, Root, ERROR
    IniRead, count, %file%, Transaction, Count, ERROR
    if (schema!=1 || root!="x" . A_ScriptDir || !RegExMatch(count,"^\d{1,3}$") || count<1 || count>200)
        return ""
    rows := [], seen := {}
    Loop, %count%
    {
        n := A_Index, section := "Entry" . n
        IniRead, relative, %file%, %section%, Relative, ERROR
        IniRead, before, %file%, %section%, Before, ERROR
        IniRead, after, %file%, %section%, After, ERROR
        paths := LLARS_CSWorkspaceResolve(relative,A_ScriptDir), key := LLARS_CSLower(relative)
        original := dir . "\Before-" . n . ".ini", prepared := dir . "\After-" . n . ".ini"
        if !IsObject(paths) || seen.HasKey(key) || !LLARS_WorkspaceRegistered(paths)
            || !RegExMatch(before,"^[a-f0-9]{64}$") || !RegExMatch(after,"^[a-f0-9]{64}$")
            || !LLARS_ImportSafePath(original) || !LLARS_ImportSafePath(prepared)
            || LLARS_ScriptBackupDigest(original)!=before || LLARS_ScriptBackupDigest(prepared)!=after
            return ""
        seen[key] := true
        rows.Push({Relative:relative,Paths:paths,Before:before,After:after,Original:original,Prepared:prepared})
    }
    return {Folder:dir,Rows:rows}
}

LLARS_WorkspaceReplace(row, undo := false)
{
    expected := undo ? row.After : row.Before
    target := undo ? row.Before : row.After
    source := undo ? row.Original : row.Prepared
    file := row.Paths.Local
    if LLARS_CSDirectoryOpen(row.Relative) || !LLARS_ImportSafePath(file)
        return false
    current := LLARS_ScriptBackupDigest(file)
    if (current=target)
        return true
    if (current!=expected || LLARS_ScriptBackupDigest(source)!=target)
        return false
    stage := LLARS_StorageStageName(file)
    try
    {
        if !LLARS_ScriptBackupCopy(source,stage) || LLARS_ScriptBackupDigest(stage)!=target
            return false
        if (LLARS_ScriptBackupDigest(file)!=expected || LLARS_CSDirectoryOpen(row.Relative))
            return false
        if !LLARS_StorageReplace(stage,file)
            return false
        LLARS_ConfigInvalidateSnapshot(file)
        return LLARS_ScriptBackupDigest(file)=target
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
    }
}

LLARS_WorkspaceUndoLocked(journal)
{
    for _,row in journal.Rows
    {
        current := LLARS_ScriptBackupDigest(row.Paths.Local)
        if LLARS_CSDirectoryOpen(row.Relative) || (current!=row.Before && current!=row.After)
            return false
    }
    for _,row in journal.Rows
        if !LLARS_WorkspaceReplace(row,true)
            return false
    return true
}

LLARS_WorkspaceApply(plan, ByRef journalFile, ByRef error)
{
    error := "", journalFile := ""
    if !IsObject(plan) || plan.Blocked || !plan.Changed || plan.Rows.Length()>200
        return false
    previous := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previous%
        error := "Configuration storage is busy."
        return false
    }
    try
    {
        profile := plan.Profile
        if (LLARS_ScriptBackupDigest(LLARS_CSWorkspacePath(profile.ID))!=profile.Digest)
        {
            error := "Workspace changed while reviewing. Refresh first."
            return false
        }
        base := LLARS_WorkspaceTransactions(true), id := LLARS_CSWorkspaceID()
        if (base="" || id="")
            return false
        folder := base . "\" . A_NowUTC . "-" . id
        if FileExist(folder) || !LLARS_StorageEnsureDirectory(folder) || !LLARS_ImportSafePath(folder)
            return false
        rows := []
        for _,row in plan.Rows
        {
            if (!row.Changes.Length())
                continue
            path := row.Paths.Local, digest := row.Saved.Digest
            if LLARS_CSDirectoryOpen(row.Relative) || LLARS_ScriptBackupDigest(path)!=row.Current || LLARS_ScriptBackupDigest(row.Saved.Path)!=digest
            {
                error := "A reviewed entry changed or is open: " . row.Relative
                return false
            }
            n := rows.Length()+1, original := folder . "\Before-" . n . ".ini", prepared := folder . "\After-" . n . ".ini"
            if !LLARS_ScriptBackupCopy(path,original) || LLARS_ScriptBackupDigest(original)!=row.Current || !LLARS_ScriptBackupCopy(original,prepared)
                return false
            for _,change in row.Changes
            {
                section := LLARS_ConfigResolveCoordinateSection(prepared,LLARS_ConfigResolveHotkeySection(prepared,LLARS_ConfigResolveBankSection(prepared,change.Section)))
                IniWrite, % change.Value, %prepared%, %section%, % change.Key
                if ErrorLevel
                    return false
                IniRead, actual, %prepared%, %section%, % change.Key, __LLARS_WORKSPACE_MISSING__
                if !(actual==change.Value)
                    return false
            }
            after := LLARS_ScriptBackupDigest(prepared)
            if (after="" || !LLARS_ScriptBackupValid(prepared))
                return false
            rows.Push({Relative:row.Relative,Paths:row.Paths,Before:row.Current,After:after,Original:original,Prepared:prepared})
        }
        ; Persist all before/after files and the transaction description before replacing any active file.
        if !LLARS_WorkspaceJournal(folder,A_ScriptDir,rows)
            return false
        journalFile := folder . "\Transaction.ini"
        journal := LLARS_WorkspaceJournalRead(journalFile)
        if !IsObject(journal)
            return false
        for _,row in journal.Rows
            if LLARS_CSDirectoryOpen(row.Relative) || LLARS_ScriptBackupDigest(row.Paths.Local)!=row.Before
            {
                error := "An active file changed before commit. No values were applied."
                return false
            }
        for _,row in journal.Rows
            if !LLARS_WorkspaceReplace(row)
            {
                rolled := LLARS_WorkspaceUndoLocked(journal)
                error := rolled ? "Apply stopped. All modified files were restored." : "Apply interrupted. Use Undo / recover with the retained transaction. Newer edits were not overwritten."
                return false
            }
        LLARS_WriteTextAtomic(folder . "\Applied.txt","Applied " . A_NowUTC . " UTC","UTF-8")
        for _,row in journal.Rows
        {
            fresh := LLARS_ScriptBackupPaths("",true,A_ScriptDir,A_ScriptDir . "\" . row.Relative)
            if IsObject(fresh)
            {
                LLARS_ScriptBackupArchive(fresh,row.Original)
                LLARS_ScriptBackupSaveLocked(fresh,true,true)
            }
        }
        return true
    }
    catch e
    {
        error := "Apply could not finish. If a transaction was created, use Undo / recover to review it."
        return false
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previous%
    }
}

LLARS_WorkspaceUndo(file, ByRef error)
{
    error := ""
    previous := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previous%
        return false
    }
    try
    {
        journal := LLARS_WorkspaceJournalRead(file)
        if !IsObject(journal)
        {
            error := "Transaction is not verified for this installation."
            return false
        }
        if !LLARS_WorkspaceUndoLocked(journal)
        {
            error := "An active file has newer edits, is open, or could not be restored. Close scripts and review the retained before/after files. No newer edits were overwritten."
            return false
        }
        LLARS_WriteTextAtomic(journal.Folder . "\Restored.txt","Restored " . A_NowUTC . " UTC","UTF-8")
        return true
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previous%
    }
}
