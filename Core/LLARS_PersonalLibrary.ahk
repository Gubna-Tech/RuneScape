LLARS_PersonalFolder()
{
    base := LLARS_StorageRoot()
    return base = "" ? "" : base . "\Personal Library"
}

LLARS_PersonalHash(ByRef bytes, size)
{
    provider := 0
    try
    {
        VarSetCapacity(hash, 32, 0)
        if DllCall("bcrypt\BCryptOpenAlgorithmProvider", "PtrP", provider, "WStr", "SHA256", "Ptr", 0, "UInt", 0, "Int")
            return ""
        if DllCall("bcrypt\BCryptHash", "Ptr", provider, "Ptr", 0, "UInt", 0, "Ptr", &bytes, "UInt", size, "Ptr", &hash, "UInt", 32, "Int")
            return ""
        digest := ""
        Loop, 32
            digest .= Format("{:02x}", NumGet(hash, A_Index - 1, "UChar"))
        return digest
    }
    finally
    {
        if (provider)
            DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", provider, "UInt", 0)
    }
}

LLARS_PersonalTextHash(value)
{
    size := StrPut(value, "UTF-8") - 1
    VarSetCapacity(bytes, size + 1, 0)
    StrPut(value, &bytes, size + 1, "UTF-8")
    return LLARS_PersonalHash(bytes, size)
}

LLARS_PersonalToolCopy(path, verify := false)
{
    base := LLARS_PersonalFolder()
    if (base = "" || !RegExMatch(path, "i)^[A-Z]:\\"))
        return ""
    key := LLARS_PersonalTextHash(path)
    if (key = "")
        return ""
    folder := base . "\Tools\" . key
    pointer := folder . "\Current.txt"
    if !LLARS_ImportSafePath(pointer)
        return ""
    FileGetSize, pointerBytes, %pointer%
    if (ErrorLevel || pointerBytes > 128)
        return ""
    FileRead, digest, *P65001 %pointer%
    digest := Trim(digest, " `t`r`n")
    if (ErrorLevel || !RegExMatch(digest, "^[a-f0-9]{64}$"))
        return ""
    SplitPath, path, name
    if (name = "" || RegExMatch(name, "[\\/:*?""<>|\x00-\x1F]|[. ]$"))
        return ""
    saved := folder . "\" . digest . "\" . name
    if !LLARS_ImportSafePath(saved) || InStr(FileExist(saved), "D")
        return ""
    if (!verify)
        return saved
    file := FileOpen(saved, "r")
    if !IsObject(file)
        return ""
    try
    {
        size := file.Length
        if (size > 67108864 || size < 0)
            return ""
        file.Pos := 0
        VarSetCapacity(bytes, Max(1,size), 0)
        if (file.RawRead(bytes, size) != size || LLARS_PersonalHash(bytes, size) != digest)
            return ""
        return saved
    }
    finally
    {
        file.Close()
    }
}

LLARS_PersonalStatusPath(root)
{
    folder := LLARS_PersonalFolder()
    root := LLARS_ImportFullPath(root)
    key := LLARS_PersonalTextHash(root)
    return (folder = "" || key = "") ? "" : folder . "\Installations\" . key . "\Status.txt"
}

LLARS_PersonalStatus(root)
{
    path := LLARS_PersonalStatusPath(root)
    status := LLARS_PersonalReadResult(path)
    if (status="")
        return "No completed personal library check is available. Choose Check and save now."
    if RegExMatch(Trim(status),"i)^Checking personal files\.{0,3}$")
        return "The previous personal library check did not report a result. Choose Check and save now. Earlier saved copies are unchanged."
    return status
}

LLARS_PersonalReadResult(path)
{
    if (path="" || !LLARS_ImportSafePath(path))
        return ""
    FileGetSize, statusBytes, %path%
    if (ErrorLevel || statusBytes>65536 || statusBytes<1)
        return ""
    FileRead, status, *P65001 %path%
    return ErrorLevel ? "" : Trim(status," `t`r`n")
}

LLARS_PersonalResultPath(root, operation)
{
    if !RegExMatch(operation,"^[0-9a-f]{32}$")
        return ""
    path := LLARS_PersonalStatusPath(root)
    if (path="")
        return ""
    SplitPath, path,, parent
    return parent . "\Result-" . operation . ".txt"
}

LLARS_PersonalRun(root, mode := "Sync", snapshot := "", operation := "")
{
    helper := root . "\Core\LLARS_PersonalLibrary.ps1"
    ps := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
    if (!FileExist(helper) || !FileExist(ps) || InStr(root, Chr(34)) || (mode != "Sync" && mode != "Publish" && mode != "Restore" && mode != "RestoreSelected") || (mode="RestoreSelected" && !RegExMatch(snapshot,"^[0-9a-f]{64}$")))
        return 0
    q := Chr(34)
    command := q . ps . q . " -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File " . q . helper . q
        . " -Root " . q . root . q . " -Mode " . mode
    if (mode="RestoreSelected")
        command .= " -Snapshot " . snapshot
    if (operation!="")
    {
        if !RegExMatch(operation,"^[0-9a-f]{32}$")
            return 0
        command .= " -Operation " . operation
    }
    Run, %command%, %root%, Hide UseErrorLevel, pid
    return ErrorLevel ? 0 : pid
}
