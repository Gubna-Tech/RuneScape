; Library configuration review. The registry supplies script identities and
; Config.ahk remains the authority for validation, storage and restoration.

LLARS_CSRecord(record, root)
{
    item := {Record:record, Name:record.Name, Family:record.ScriptFamily, Category:record.Category
        , State:"Checking", Paths:"", Script:"", Checked:"", Reason:"Waiting for review"}
    if (record.RootDirectory != "Scripts" && record.RootDirectory != "Scripts - Menu Entry Swapper")
        return item
    folder := root . "\" . record.RootDirectory . "\" . record.RelativeDirectory
    paths := LLARS_ScriptBackupPaths("", false, root, folder)
    if !IsObject(paths) || !RegExMatch(record.FileName, "i)^[^\\/:*?""<>|\x00-\x1F]+\.ahk$")
        return item
    item.Paths := paths
    item.Script := folder . "\" . record.FileName
    return item
}

LLARS_CSCheck(item)
{
    item.Checked := A_Now
    item.Backups := "", item.SavedReady := 0, item.SavedUseful := 0, item.Required := 0, item.Ready := 0, item.Modified := ""
    item.Findings := [], item.Preflight := ""
    if !IsObject(item.Paths) || LLARS_StorageReparse(item.Script) || !FileExist(item.Script)
    {
        item.State := "Unavailable", item.Reason := item.Script="" && IsObject(item.Paths) ? "Saved configuration folder has no installed script. Copies can be inspected or exported." : "Script or safe configuration path is unavailable."
        return item
    }
    paths := LLARS_ScriptBackupPaths("",false,item.Paths.Root,item.Paths.Root . "\" . item.Paths.Relative)
    if !IsObject(paths)
    {
        item.State := "Unavailable", item.Reason := "Configuration path is no longer available."
        return item
    }
    item.Paths := paths
    if LLARS_ConfigScriptDisabled(item.Script)
    {
        item.State := "No setup required", item.Reason := "This script explicitly opts out of local configuration."
        return item
    }
    if !LLARS_ScriptBackupValid(paths.Local)
    {
        item.State := "Unavailable"
        item.Reason := FileExist(paths.Local) ? "Config.ini is unreadable or invalid." : "Config.ini is missing."
        return item
    }
    result := LLARS_BuildSetupPreflightFor(paths.Local, item.Script, paths.Root)
    item.Preflight := result, item.Findings := result.FieldIssues
    required := 0, missing := 0, invalid := 0
    for _, category in ["Hotkeys", "Coordinates", "Colors", "Timer"]
    {
        entry := result.Items[category]
        required += entry.Required, missing += entry.Missing, invalid += entry.Invalid
    }
    item.Required := required, item.Ready := Max(0,required-missing-invalid)
    if (result.Overall = "Invalid Setup")
        item.State := "Invalid"
    else if (missing || result.Overall = "Setup Required")
        item.State := LLARS_ScriptBackupFactory(paths,paths.Local)=1 || !item.Ready ? "Not configured" : "Partial"
    else if (!required)
        item.State := (result.Capabilities.Hotkeys || result.Capabilities.Coordinates || result.Capabilities.Colors || result.Capabilities.Timer) ? "No setup required" : "Review needed"
    else
        item.State := "Configured"
    item.Reason := (item.State = "Configured") ? "Recognized required values pass Check Setup. Verify your target and saved positions before running."
        : (item.State = "Review needed" ? "No recognized setup requirements. Review custom instructions; readiness is not established."
        : (item.State = "No setup required" ? "All recognized setup sections are disabled." : "Review the findings and use the script's existing Setup editors."))
    FileGetTime, modified, % paths.Local, M
    if (!ErrorLevel)
        FormatTime, modified, %modified%, yyyy-MM-dd HH:mm
    item.Modified := modified
    return item
}

; Count distinct, valid snapshot contents rather than duplicate files.
; Latest and history are never promoted or altered by this read.
LLARS_CSSavedCopies(paths, showFactory := true)
{
    rows := [], seen := {}, names := ""
    if !IsObject(paths)
        return rows
    paths := LLARS_ScriptBackupPaths("",false,paths.Root,paths.Root . "\" . paths.Relative)
    if !IsObject(paths)
        return rows
    candidates := [{Path:paths.Latest, Kind:"Latest backup"}]
    Loop, Files, % paths.History . "\*.ini", F
        if LLARS_ScriptBackupHistoryName(A_LoopFileName)
            names .= A_LoopFileName . "`n"
    Sort, names, R
    Loop, Parse, names, `n, `r
        if (A_LoopField != "")
            candidates.Push({Path:paths.History . "\" . A_LoopField, Kind:"Saved version"})
    for _, copy in candidates
    {
        if !LLARS_ScriptBackupSelectionAllowed(paths, copy.Path)
            continue
        digest := LLARS_ScriptBackupDigest(copy.Path)
        if (digest = "" || seen.HasKey(digest))
            continue
        name := LLARS_ScriptBackupName(paths, copy.Path, digest)
        copy.Factory := LLARS_ScriptBackupFactory(paths,copy.Path)=1
        if copy.Factory
            copy.Kind := "Factory copy"
        if (!showFactory && copy.Factory && name="")
            continue
        seen[digest] := true
        copy.Digest := digest, copy.Name := name="" ? "(Unnamed)" : name
        FileGetTime, modified, % copy.Path, M
        FormatTime, date, %modified%, yyyy-MM-dd HH:mm:ss
        copy.Date := date
        copy.Matches := LLARS_ScriptBackupSame(paths.Local, copy.Path)
        rows.Push(copy)
    }
    return rows
}


; AppData is a separate source of recoverable configurations, not the active
; Config.ini. Review every distinct saved copy for this script's actual variant.
; A saved copy passing its own checks does not guarantee compatibility with a
; newer installation. Restoration always uses the existing compatibility review.
LLARS_CSSavedReview(item, copies)
{
    item.Backups := copies.Length(), item.SavedReady := 0, item.SavedUseful := 0
    for _, copy in copies
    {
        check := LLARS_CSSavedState(item,copy)
        if (check.State="Configured")
            item.SavedReady++
        if check.Useful
            item.SavedUseful++
    }
    return item
}

LLARS_CSSavedState(item, copy)
{
    result := {State:"Unavailable", Useful:false, Required:0, Ready:0}
    if !IsObject(item.Paths) || !LLARS_ScriptBackupSelectionAllowed(item.Paths,copy.Path)
        return result
    if (item.Script="" || LLARS_StorageReparse(item.Script) || !FileExist(item.Script))
    {
        result.State := "Review needed"
        return result
    }
    check := LLARS_BuildSetupPreflightFor(copy.Path,item.Script,item.Paths.Root)
    for _, key in ["Hotkeys","Coordinates","Colors","Timer"]
    {
        field := check.Items[key]
        result.Required += field.Required
        result.Ready += Max(0,field.Required-field.Missing-field.Invalid)
    }
    result.State := check.Overall="Invalid Setup" ? "Invalid" : (check.Overall="Setup Required" ? "Incomplete" : (result.Required ? "Configured" : "Review needed"))
    ; Count only actual compatible personalized changes. Keep complete saved
    ; copies visible even if the local file is missing or already matches.
    if (!copy.Matches && LLARS_ScriptBackupValid(item.Paths.Local))
        result.Useful := LLARS_ScriptBackupUseful(item.Paths,copy.Path)
    return result
}

LLARS_CSSavedLabel(item)
{
    if (item.Backups="")
        return "-"
    if (!item.Backups)
        return "None"
    if (item.SavedReady)
        return item.Backups . " (" . item.SavedReady . " ready)"
    return item.Backups . (item.Backups=1 ? " copy" : " copies")
}

; Only explicitly selected external INIs can enter history. No overwrite
; and no restore occur here. All subsequent restore operations use digest guards.
LLARS_CSImportCopy(paths, source, digest, currentDigest, ByRef error)
{
    error := ""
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
        fresh := LLARS_ScriptBackupPaths("", true, paths.Root, paths.Root . "\" . paths.Relative)
        if !IsObject(fresh) || !LLARS_ScriptBackupValid(fresh.Local) || !LLARS_ScriptBackupValid(source)
            return false
        if (digest = "" || currentDigest = "" || LLARS_ScriptBackupDigest(source) != digest
            || LLARS_ScriptBackupDigest(fresh.Local) != currentDigest)
        {
            error := "One of the reviewed files changed. Compare again."
            return false
        }
        ; Archived copy is subsequently looked up by digest, never an arbitrary path.
        stage := LLARS_StorageStageName(fresh.Latest)
        try
        {
            if !LLARS_ScriptBackupCopy(source,stage,false) || LLARS_ScriptBackupDigest(stage)!=digest
                return false
            if !LLARS_ScriptBackupArchive(fresh,stage)
                return false
        }
        finally
        {
            LLARS_StorageDeleteTemp(stage)
        }
        for _, entry in LLARS_CSSavedCopies(fresh,true)
            if (entry.Digest = digest)
                return true
        error := "The source changed while the saved copy was being created. Review saved copies."
        return false
    }
    catch e
    {
        error := "Could not save the imported copy."
        return false
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previous%
    }
}

; Workspace profiles are manifests referencing existing saved INI contents.
; They contain no live settings, credentials, or absolute installation paths.
LLARS_CSTransferCopy(paths, source, digest, currentDigest, ByRef error)
{
    error := "", stage := ""
    critical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if !lock
    {
        Critical, %critical%
        error := "Configuration storage is busy."
        return false
    }
    try
    {
        fresh := LLARS_ScriptBackupPaths("",true,paths.Root,paths.Root . "\" . paths.Relative)
        if (!IsObject(fresh) || digest="" || currentDigest="" || LLARS_ScriptBackupDigest(source)!=digest || LLARS_ScriptBackupDigest(fresh.Local)!=currentDigest)
            return false
        review := LLARS_ScriptBackupCompare(fresh.Local,source)
        if (!IsObject(review) || !review.Changes.Length())
        {
            error := "No compatible differing values were found."
            return false
        }
        stage := LLARS_StorageStageName(fresh.Latest)
        if !LLARS_ScriptBackupCopy(fresh.Local,stage,false) || LLARS_ScriptBackupDigest(stage)!=currentDigest
            return false
        for _,item in review.Changes
        {
            section := item.Section
            IniWrite, % item.Value, %stage%, %section%, % item.Key
            if ErrorLevel
                return false
            IniRead, actual, %stage%, %section%, % item.Key, __LLARS_BACKUP_MISSING__
            if !(actual == item.Value)
                return false
        }
        if (LLARS_ScriptBackupDigest(source)!=digest || LLARS_ScriptBackupDigest(fresh.Local)!=currentDigest)
            return false
        return LLARS_ScriptBackupArchive(fresh,stage)
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
        LLARS_StorageUnlock(lock)
        Critical, %critical%
    }
}

LLARS_CSWorkspaceFolder(create := false)
{
    root := LLARS_StorageRoot()
    if (root = "" || LLARS_StorageReparse(root))
        return ""
    folder := root . "\Workspace Profiles"
    if LLARS_StorageReparse(folder) || (create && !LLARS_StorageEnsureDirectory(folder))
        return ""
    return folder
}

LLARS_CSWorkspaceNameValid(name)
{
    return Trim(name) != "" && StrLen(name) <= 80 && !RegExMatch(name, "[\x00-\x1F\x7F]")
}

LLARS_CSWorkspaceID()
{
    VarSetCapacity(guid,16,0), VarSetCapacity(buffer,78,0)
    if DllCall("ole32\CoCreateGuid","Ptr",&guid,"Int")
        return ""
    if !DllCall("ole32\StringFromGUID2","Ptr",&guid,"Ptr",&buffer,"Int",39,"Int")
        return ""
    id := RegExReplace(StrGet(&buffer,"UTF-16"), "[{}-]")
    StringLower, id, id
    return id
}

LLARS_CSWorkspacePath(id, create := false)
{
    folder := LLARS_CSWorkspaceFolder(create)
    if (folder = "" || !RegExMatch(id,"i)^[0-9a-f]{32}$"))
        return ""
    path := folder . "\" . id . ".ini"
    return LLARS_StorageReparse(path) ? "" : path
}

LLARS_CSWorkspaceRead(path, root)
{
    if !LLARS_ScriptBackupValid(path)
        return ""
    IniRead, schema, %path%, Workspace, Schema, ERROR
    IniRead, id, %path%, Workspace, ID, ERROR
    IniRead, name, %path%, Workspace, Name, ERROR
    IniRead, desc, %path%, Workspace, Description, x
    IniRead, created, %path%, Workspace, Created, ERROR
    IniRead, count, %path%, Workspace, Count, ERROR
    if ((schema != 1 && schema != 2) || !RegExMatch(id,"i)^[0-9a-f]{32}$") || SubStr(name,1,1)!="x"
        || !LLARS_CSWorkspaceNameValid(SubStr(name,2)) || SubStr(desc,1,1)!="x"
        || StrLen(desc)>501 || RegExMatch(desc,"[\x00-\x1F]")
        || !RegExMatch(created,"^\d{14}$") || !RegExMatch(count,"^\d{1,4}$") || count>1000)
        return ""
    p := {ID:id, Name:SubStr(name,2), Description:SubStr(desc,2), Created:created, Configs:{}, Digest:LLARS_ScriptBackupDigest(path)}
    if (p.Digest = "")
        return ""
    seen := {}
    Loop, %count%
    {
        IniRead, relative, %path%, Configs, % "Path" . A_Index, ERROR
        IniRead, digest, %path%, Configs, % "Digest" . A_Index, ERROR
        paths := LLARS_CSWorkspaceResolve(relative,root)
        if !IsObject(paths) || !RegExMatch(digest,"i)^[0-9a-f]{64}$") || seen.HasKey(LLARS_CSLower(relative))
            return ""
        seen[LLARS_CSLower(relative)] := true
        p.Configs[relative] := LLARS_CSLower(digest)
    }
    if (schema=2)
    {
        IniRead, motion, %path%, Shared, Movement, ERROR
        IniRead, name, %path%, Shared, ProfileName, x
        if (!RegExMatch(motion,"^(\d{1,3},){14}\d{1,3}$") || SubStr(name,1,1)!="x" || StrLen(name)>81 || RegExMatch(name,"[\x00-\x1F]"))
            return ""
        shared := {Motion:motion,Name:SubStr(name,2),Hotkeys:[]}
        Loop, 5
        {
            IniRead, key, %path%, Shared, % "Hotkey" . A_Index, ERROR
            if (key="ERROR" || key="" || StrLen(key)>80 || RegExMatch(key,"[\x00-\x1F]"))
                return ""
            shared.Hotkeys.Push(key)
        }
        p.Shared := shared
    }
    return p
}

LLARS_CSWorkspaceResolve(relative, root)
{
    if !RegExMatch(relative,"i)^(Scripts|Scripts - Menu Entry Swapper)\\[^\r\n]+$")
        return ""
    return LLARS_ScriptBackupPaths("",false,root,root . "\" . relative)
}

LLARS_CSWorkspaceText(p)
{
    text := "[Workspace]`r`n" . (IsObject(p.Shared) ? "Schema=2" : "Schema=1") . "`r`nID=" . p.ID . "`r`nName=x" . p.Name
        . "`r`nDescription=x" . p.Description . "`r`nCreated=" . p.Created . "`r`nCount=" . p.Configs.Count() . "`r`n`r`n[Configs]`r`n"
    i := 0
    for relative,digest in p.Configs
    {
        i++
        text .= "Path" . i . "=" . relative . "`r`nDigest" . i . "=" . digest . "`r`n"
    }
    if IsObject(p.Shared)
    {
        text .= "`r`n[Shared]`r`nMovement=" . p.Shared.Motion . "`r`nProfileName=x" . p.Shared.Name . "`r`n"
        for i,value in p.Shared.Hotkeys
            text .= "Hotkey" . i . "=" . value . "`r`n"
    }
    return text
}

LLARS_CSWorkspaceSave(p, root, expected := "")
{
    previous := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previous%
        return false
    }
    stage := ""
    try
    {
        path := LLARS_CSWorkspacePath(p.ID,true)
        if (path = "" || (expected = "" ? !!FileExist(path) : LLARS_ScriptBackupDigest(path)!=expected))
            return false
        stage := LLARS_StorageStageName(path)
        if !LLARS_WriteTextAtomic(stage,LLARS_CSWorkspaceText(p),"UTF-16")
            return false
        check := LLARS_CSWorkspaceRead(stage,root)
        if !IsObject(check) || !(LLARS_CSWorkspaceText(check)==LLARS_CSWorkspaceText(p))
            return false
        if (expected = "" ? !!FileExist(path) : LLARS_ScriptBackupDigest(path)!=expected)
            return false
        return expected = "" ? !!DllCall("MoveFileExW","WStr",stage,"WStr",path,"UInt",8,"Int")
            : LLARS_StorageReplace(stage,path)
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
        LLARS_StorageUnlock(lock)
        Critical, %previous%
    }
}

LLARS_CSWorkspaceList(root)
{
    list := [], folder := LLARS_CSWorkspaceFolder()
    if (folder = "")
        return list
    Loop, Files, % folder . "\*.ini", F
    {
        path := A_LoopFileFullPath
        if !RegExMatch(A_LoopFileName,"i)^([0-9a-f]{32})\.ini$",m)
            continue
        profile := LLARS_CSWorkspaceRead(path,root)
        if IsObject(profile) && profile.ID=m1
            list.Push(profile)
    }
    return list
}

LLARS_CSWorkspaceDelete(p)
{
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
        path := LLARS_CSWorkspacePath(p.ID)
        return path!="" && LLARS_ScriptBackupDigest(path)=p.Digest && LLARS_StorageDeleteTemp(path)
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previous%
    }
}

LLARS_CSWorkspaceFind(paths, digest)
{
    if !IsObject(paths)
        return ""
    for _, copy in LLARS_CSSavedCopies(paths,true)
        if (copy.Digest=digest)
            return copy
    return ""
}

; Pin a current saved copy into History so promoting Latest cannot invalidate
; a workspace reference. Never duplicate content that's already archived.
LLARS_CSWorkspacePin(paths, source, digest)
{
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
        fresh := LLARS_ScriptBackupPaths("",true,paths.Root,paths.Root . "\" . paths.Relative)
        if !IsObject(fresh) || !LLARS_ScriptBackupSelectionAllowed(fresh,source) || digest="" || LLARS_ScriptBackupDigest(source)!=digest
            return false
        if !LLARS_ScriptBackupArchive(fresh,source)
            return false
        return IsObject(LLARS_CSWorkspaceFind(fresh,digest))
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previous%
    }
}

LLARS_CSLower(value)
{
    StringLower, value, value
    return value
}

LLARS_CSIdentity(item)
{
    return item.Script!="" ? item.Script : (IsObject(item.Paths) ? "AppData:" . item.Paths.Relative : item.Name)
}


LLARS_CSReviewItem(item, cache)
{
    LLARS_CSCheck(item)
    item.CanOpen := item.Script!="" && !item.Record.Legacy && FileExist(item.Script) && !LLARS_StorageReparse(item.Script)
    disabled := item.Script!="" && !LLARS_StorageReparse(item.Script) && LLARS_ConfigScriptDisabled(item.Script)
    item.ActiveValid := IsObject(item.Paths) && LLARS_ScriptBackupValid(item.Paths.Local)
    item.CanSaved := false
    if IsObject(item.Paths) && !disabled
    {
        key := LLARS_CSLower(item.Paths.Relative)
        if !cache.HasKey(key)
            cache[key] := LLARS_CSSavedCopies(item.Paths)
        LLARS_CSSavedReview(item,cache[key])
        item.CanSaved := item.ActiveValid || item.Backups>0
    }
    return item
}

; The scan protocol carries only summary fields and validation findings, not
; configuration values. Each completed row is published by an atomic rename.
LLARS_CSReviewPack(values)
{
    text := ""
    for i,value in values
        text .= (i=1 ? "" : "`t") . LLARS_CreatorDescriptionEncode(value . "")
    return text
}

LLARS_CSReviewUnpack(line)
{
    values := StrSplit(line,"`t")
    for i,value in values
        values[i] := LLARS_CreatorDescriptionDecode(value)
    return values
}

LLARS_CSReviewWrite(path, text)
{
    stage := path . ".part"
    if (FileExist(path) || FileExist(stage) || LLARS_StorageReparse(path) || LLARS_StorageReparse(stage))
        return false
    file := FileOpen(stage,"w","UTF-8")
    if !IsObject(file)
        return false
    try file.Write(text)
    finally file.Close()
    return !!DllCall("kernel32\MoveFileExW","WStr",stage,"WStr",path,"UInt",0x8,"Int")
}

LLARS_CSReviewEncode(item)
{
    relative := IsObject(item.Paths) ? item.Paths.Relative : ""
    SplitPath, % item.Script, filename
    fields := ["LLARS-CS-1",item.Name,item.Family,item.Category,relative,filename,item.Record.Legacy ? 1 : 0
        ,item.State,item.Checked,item.Reason,item.Required+0,item.Ready+0,item.Backups,item.SavedReady+0,item.SavedUseful+0
        ,item.Modified,item.CanOpen ? 1 : 0,item.CanSaved ? 1 : 0,item.ActiveValid ? 1 : 0]
    for _, key in ["Hotkeys","Coordinates","Colors","Timer","Script Config"]
        fields.Push(IsObject(item.Preflight) ? item.Preflight.Items[key].State : "")
    text := LLARS_CSReviewPack(fields)
    if IsObject(item.Findings)
        for _, issue in item.Findings
            text .= "`n" . LLARS_CSReviewPack([issue.Section,issue.State,issue.Reason])
    return text . "`n"
}

LLARS_CSReviewDecode(text, root, prior := "")
{
    lines := StrSplit(RTrim(text,"`r`n"),"`n","`r")
    f := LLARS_CSReviewUnpack(lines[1])
    if (f.Length()!=24 || f[1]!="LLARS-CS-1" || !RegExMatch(f[8],"^(Configured|Partial|Invalid|Unavailable|No setup required|Review needed|Not configured)$"))
        return ""
    if (f[9]!="" && !RegExMatch(f[9],"^\d{14}$"))
        return ""
    for _, index in [11,12,14,15,17,18,19]
        if !RegExMatch(f[index],"^\d{1,9}$")
            return ""
    if (f[13]!="" && !RegExMatch(f[13],"^\d{1,9}$"))
        return ""
    if IsObject(prior) && (prior.Name!=f[2] || prior.Family!=f[3] || prior.Category!=f[4])
        return ""
    relative := f[5], filename := f[6], paths := "", script := ""
    if (relative!="")
    {
        parts := StrSplit(relative,"\")
        if (parts.Length()<2 || parts.Length()>16 || (parts[1]!="Scripts" && parts[1]!="Scripts - Menu Entry Swapper"))
            return ""
        for _, part in parts
            if (part="" || part="." || part=".." || RegExMatch(part,"[/:*?""<>|\x00-\x1F]|[. ]$"))
                return ""
        base := LLARS_StorageRoot() . "\Script Config Backups"
        paths := {Root:root,Relative:relative,Local:root . "\" . relative . "\Config.ini"
            ,Current:base . "\Current\" . relative,History:base . "\History\" . relative}
        paths.Latest := paths.Current . "\Config.ini"
        if (filename!="")
        {
            if !RegExMatch(filename,"i)^[^\\/:*?""<>|\x00-\x1F]+\.ahk$")
                return ""
            script := root . "\" . relative . "\" . filename
        }
    }
    if IsObject(prior) && script!="" && prior.Script!=script
        return ""
    record := IsObject(prior) ? prior.Record : {Name:f[2],Legacy:true}
    item := {Name:f[2],Family:f[3],Category:f[4],Paths:paths,Script:script,Record:record,State:f[8],Checked:f[9],Reason:f[10]
        ,Required:f[11]+0,Ready:f[12]+0,Backups:f[13],SavedReady:f[14]+0,SavedUseful:f[15]+0,Modified:f[16]
        ,CanOpen:f[17]=1 && IsObject(prior) && script!="",CanSaved:f[18]=1 && IsObject(paths),ActiveValid:f[19]=1,Findings:[]}
    if (f[20]!="")
    {
        item.Preflight := {Items:{}}
        for i,key in ["Hotkeys","Coordinates","Colors","Timer","Script Config"]
            item.Preflight.Items[key] := {State:f[19+i]}
    }
    Loop, % lines.Length()-1
    {
        issue := LLARS_CSReviewUnpack(lines[A_Index+1])
        if (issue.Length()!=3)
            return ""
        item.Findings.Push({Section:issue[1],State:issue[2],Reason:issue[3]})
    }
    return item
}

; Unregistered legacy files can be reviewed, never launched from this view.
LLARS_CSDiscoverOne(dir, root)
{
    global LLARS_CSRows, LLARS_CSKnown, LLARS_CSSearchFolders, LLARS_CSFolderSeen, LLARS_CSKnownFolders
    if (!InStr(FileExist(dir),"D") || LLARS_StorageReparse(dir) || LLARS_CSFolderSeen.HasKey(dir))
        return
    LLARS_CSFolderSeen[dir] := true
    relative := SubStr(dir,StrLen(root)+2)
    parts := StrSplit(relative,"\")
    if (parts.Length()>16)
        return
    if (parts.Length()>1)
    {
        rootName := parts[1], sub := SubStr(relative,StrLen(rootName)+2)
        Loop, Files, % dir . "\*.ahk", F
        {
            if (LLARS_CSKnown.HasKey(LLARS_CSLower(A_LoopFileFullPath)) || LLARS_StorageReparse(A_LoopFileFullPath))
                continue
            record := {Name:RegExReplace(A_LoopFileName,"i)\.ahk$") . " (unregistered)", Category:"Local folder"
                , ScriptFamily:rootName="Scripts" ? "Normal" : "Menu Entry Swapper", FileName:A_LoopFileName
                , RootDirectory:rootName, RelativeDirectory:sub, Legacy:true}
            item := LLARS_CSRecord(record,root)
            if !IsObject(item.Paths) || (!LLARS_ScriptBackupValid(item.Paths.Local) && !LLARS_CSSavedCopies(item.Paths).Length())
                continue
            LLARS_CSRows.Push(item)
            LLARS_CSKnown[LLARS_CSLower(A_LoopFileFullPath)] := true
            LLARS_CSKnownFolders[LLARS_CSLower(item.Paths.Relative)] := true
        }
    }
    Loop, Files, % dir . "\*", D
        if !LLARS_StorageReparse(A_LoopFileFullPath)
            LLARS_CSSearchFolders.Push(A_LoopFileFullPath)
}

LLARS_CSDiscoverBackup(node, root)
{
    global LLARS_CSRows, LLARS_CSKnownFolders, LLARS_CSBackupFolders
    dir := node.Dir
    if (!InStr(FileExist(dir),"D") || LLARS_StorageReparse(dir))
        return
    relative := SubStr(dir,StrLen(node.Anchor)+2), parts := StrSplit(relative,"\")
    if (parts.Length()>16)
        return
    if (parts.Length()>1 && !LLARS_CSKnownFolders.HasKey(LLARS_CSLower(relative)))
    {
        paths := LLARS_CSWorkspaceResolve(relative,root)
        if IsObject(paths) && LLARS_CSSavedCopies(paths).Length()
        {
            name := parts[parts.Length()] . " (saved only)"
            record := {Name:name, Legacy:true}
            LLARS_CSRows.Push({Record:record,Name:name,Family:parts[1]="Scripts" ? "Normal" : "Menu Entry Swapper"
                ,Category:"AppData only",State:"Checking",Paths:paths,Script:"",Checked:"",Reason:"Saved configuration folder has no installed script."})
            LLARS_CSKnownFolders[LLARS_CSLower(relative)] := true
        }
    }
    Loop, Files, % dir . "\*", D
        if !LLARS_StorageReparse(A_LoopFileFullPath)
            LLARS_CSBackupFolders.Push({Dir:A_LoopFileFullPath,Anchor:node.Anchor,Branch:node.Branch})
}
