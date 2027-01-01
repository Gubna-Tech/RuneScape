
; GUI preferences are per Windows user, independent of the installation directory.
LLARS_StorageRoot()
{
    static folder := ""
    if (folder != "")
        return folder
    EnvGet, base, LOCALAPPDATA
    if (base = "")
    {
        VarSetCapacity(buffer, 520, 0)
        if DllCall("shell32\SHGetFolderPathW", "Ptr", 0, "Int", 0x1C, "Ptr", 0, "UInt", 0, "Ptr", &buffer, "Int")
            return ""
        base := StrGet(&buffer, "UTF-16")
    }
    if (base = "")
        return ""
    candidate := RTrim(base, "\/") . "\LLARS"
    if !LLARS_StorageEnsureDirectory(candidate) || LLARS_StorageReparse(candidate)
        return ""
    folder := candidate
    return folder
}

LLARS_StorageLegacyRoot()
{
    return A_AppData . "\LLARS"
}

LLARS_WizardFreshInstall()
{
    EnvGet, localBase, LOCALAPPDATA
    return localBase!="" && !FileExist(localBase . "\LLARS") && !FileExist(LLARS_StorageLegacyRoot())
        && !FileExist(A_ScriptDir . "\LLARS Config.ini")
}

LLARS_PreferencesFile()
{
    root := LLARS_StorageRoot()
    return root = "" ? "" : root . "\Preferences.ini"
}

LLARS_IsPreferenceSection(path, section)
{
    return path != "" && RegExMatch(path, "i)(^|[\\/])Preferences\.ini$") && path = LLARS_PreferencesFile()
}

LLARS_StorageLock(waitMs := 5000)
{
    handle := DllCall("CreateMutexW", "Ptr", 0, "Int", 0, "WStr", "Local\LLARS-Preferences-v1", "Ptr")
    if (!handle)
        return 0
    result := DllCall("WaitForSingleObject", "Ptr", handle, "UInt", waitMs, "UInt")
    if (result = 0 || result = 0x80)
        return handle
    DllCall("CloseHandle", "Ptr", handle)
    return 0
}

LLARS_StorageUnlock(handle)
{
    DllCall("ReleaseMutex", "Ptr", handle)
    DllCall("CloseHandle", "Ptr", handle)
}

LLARS_StorageStageName(path)
{
    static serial := 0
    serial++
    return path . ".llars-" . DllCall("GetCurrentProcessId", "UInt") . "-" . A_TickCount . "-" . serial . ".tmp"
}

LLARS_StorageEnsureDirectory(path)
{
    if (path = "")
        return false
    if InStr(FileExist(path), "D")
        return true
    try
    {
        FileCreateDir, %path%
    }
    catch e
    {
        return !!InStr(FileExist(path), "D")
    }
    return !!InStr(FileExist(path), "D")
}

; A committed rename consumes its source. Cleanup must be harmless if that
; source is absent, and must never replace a transaction's return value.
LLARS_StorageDeleteTemp(path)
{
    if (path = "" || !FileExist(path))
        return true
    return !!DllCall("kernel32\DeleteFileW", "WStr", path, "Int") || !FileExist(path)
}

LLARS_StorageRemoveEmptyDirectory(path)
{
    if (path = "" || !FileExist(path))
        return true
    return !!DllCall("kernel32\RemoveDirectoryW", "WStr", path, "Int") || !FileExist(path)
}

LLARS_StorageReplace(stage, path)
{
    DllCall("WritePrivateProfileStringW", "Ptr", 0, "Ptr", 0, "Ptr", 0, "WStr", stage)
    ok := !!DllCall("MoveFileExW", "WStr", stage, "WStr", path, "UInt", 0x9, "Int")
    if (ok)
        DllCall("WritePrivateProfileStringW", "Ptr", 0, "Ptr", 0, "Ptr", 0, "WStr", path)
    return ok
}

LLARS_PreferencesStage(path, stage)
{
    if FileExist(path)
    {
        FileCopy, %path%, %stage%, 0
        return !ErrorLevel
    }
    return LLARS_WriteTextAtomic(stage, "[LLARS]" . Chr(13) . Chr(10) . "config_schema=2" . Chr(13) . Chr(10), "UTF-16")
}

LLARS_PreferencesCommit(changes, ByRef error := "", expectedDigest := "")
{
    error := ""
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previousCritical%
        error := "LLARS preferences are busy. Try again."
        return false
    }
    stage := ""
    ok := false
    try
    {
        path := LLARS_PreferencesFile()
        if (path = "" || LLARS_StorageReparse(path))
            return false
        if (expectedDigest!="" && LLARS_ScriptBackupDigest(path)!=expectedDigest)
        {
            error := "Shared preferences changed. Review again."
            return false
        }
        stage := LLARS_StorageStageName(path)
        if !LLARS_PreferencesStage(path, stage)
            return false
        marker := "__LLARS_PREF_MISSING__"
        for _, item in changes
        {
            if (Trim(item.Section) = "" || RegExMatch(item.Section, "[`r`n\[\]]") || RegExMatch(item.Key, "[`r`n=]") || (!item.Delete && item.Key = ""))
                return false
            if (item.Delete)
            {
                if (item.Key = "")
                {
                    if !LLARS_ConfigSectionExistsFile(stage, item.Section)
                        continue
                    IniDelete, %stage%, % item.Section
                    if LLARS_ConfigSectionExistsFile(stage, item.Section)
                        return false
                }
                else
                {
                    IniRead, actual, %stage%, % item.Section, % item.Key, %marker%
                    if (actual = marker)
                        continue
                    IniDelete, %stage%, % item.Section, % item.Key
                    IniRead, actual, %stage%, % item.Section, % item.Key, %marker%
                    if (actual != marker)
                        return false
                }
            }
            else
            {
                IniWrite, % item.Value, %stage%, % item.Section, % item.Key
                if ErrorLevel
                    return false
                IniRead, actual, %stage%, % item.Section, % item.Key, %marker%
                if (actual != item.Value)
                    return false
            }
        }
        if (expectedDigest!="" && LLARS_ScriptBackupDigest(path)!=expectedDigest)
        {
            error := "Shared preferences changed. Review again."
            return false
        }
        ok := LLARS_StorageReplace(stage, path)
        if (ok)
            LLARS_ConfigInvalidateSnapshot(path)
        return ok
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
        error := ok ? "" : (error!="" ? error : "Settings could not be saved in Local AppData. Existing preferences were kept.")
    }
}

LLARS_StorageReparse(path)
{
    attrs := DllCall("GetFileAttributesW", "WStr", path, "UInt")
    return attrs != 0xFFFFFFFF && (attrs & 0x400)
}

; Never replace an existing Local file with an older Roaming copy.
LLARS_StorageMoveLegacy(source, destination, conflict)
{
    if !FileExist(source)
        return true
    if LLARS_StorageReparse(source)
        return false
    if InStr(FileExist(source), "D")
    {
        if FileExist(destination) && (!InStr(FileExist(destination), "D") || LLARS_StorageReparse(destination))
            return false
        if !LLARS_StorageEnsureDirectory(destination)
            return false
        Loop, Files, % source . "\*", FD
            if !LLARS_StorageMoveLegacy(A_LoopFileFullPath, destination . "\" . A_LoopFileName, conflict . "\" . A_LoopFileName)
                return false
        return LLARS_StorageRemoveEmptyDirectory(source)
    }
    if FileExist(destination)
        destination := conflict
    SplitPath, destination,, parent
    if !LLARS_StorageEnsureDirectory(parent) || LLARS_StorageReparse(parent)
        return false
    ; COPY_ALLOWED permits a redirected Roaming folder on a different drive.
    return !!DllCall("kernel32\MoveFileExW", "WStr", source, "WStr", destination, "UInt", 0xA, "Int")
        && !FileExist(source) && !!FileExist(destination)
}

LLARS_StorageHistoryFolder()
{
    root := LLARS_StorageRoot()
    return root = "" ? "" : root . "\Script Insights History"
}

LLARS_StorageHistoryName(name)
{
    return StrLen(name) <= 120 && RegExMatch(name, "^session-\d{14}-\d+-\d+-\d+\.tsv$")
}

LLARS_StorageFinalDirectory(path)
{
    handle := DllCall("CreateFileW", "WStr", path, "UInt", 0, "UInt", 7, "Ptr", 0, "UInt", 3, "UInt", 0x02000000, "Ptr", 0, "Ptr")
    if (!handle || handle = -1)
        return ""
    VarSetCapacity(buf, 65536, 0)
    n := DllCall("GetFinalPathNameByHandleW", "Ptr", handle, "Ptr", &buf, "UInt", 32768, "UInt", 0, "UInt")
    DllCall("CloseHandle", "Ptr", handle)
    return n && n < 32768 ? StrGet(&buf, n, "UTF-16") : ""
}

LLARS_StorageSameHistoryFile(a, b)
{
    if (LLARS_StorageReparse(a) || LLARS_StorageReparse(b))
        return false
    left := FileOpen(a, "r"), right := FileOpen(b, "r")
    if (!IsObject(left) || !IsObject(right))
        return false
    try
    {
        size := left.Length
        if (size != right.Length || size > 65536)
            return false
        left.Pos := 0, right.Pos := 0
        VarSetCapacity(x, size, 0), VarSetCapacity(y, size, 0)
        return left.RawRead(x, size) = size && right.RawRead(y, size) = size
            && DllCall("msvcrt\memcmp", "Ptr", &x, "Ptr", &y, "UPtr", size, "CDecl Int") = 0
    }
    finally
    {
        left.Close()
        right.Close()
    }
}

LLARS_StorageImportHistory(source, move := false)
{
    result := {added:0, matched:0, failed:0}
    destination := LLARS_StorageHistoryFolder()
    source := RTrim(source, "\/")
    if (source = "" || destination = "" || LLARS_StorageReparse(source)
        || !InStr(FileExist(source), "D") || LLARS_StorageReparse(destination))
    {
        result.failed++
        return result
    }
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previousCritical%
        result.failed++
        return result
    }
    try
    {
        if !LLARS_StorageEnsureDirectory(destination)
        {
            result.failed++
            return result
        }
        sourceReal := LLARS_StorageFinalDirectory(source), destReal := LLARS_StorageFinalDirectory(destination)
        if (sourceReal = "" || destReal = "")
        {
            result.failed++
            return result
        }
        if (sourceReal = destReal)
            return result
        Loop, Files, % source . "\session-*.tsv", F
        {
            name := A_LoopFileName, input := A_LoopFileFullPath
            if !LLARS_StorageHistoryName(name)
                continue
            if (LLARS_StorageReparse(input) || A_LoopFileSize > 65536)
            {
                result.failed++
                continue
            }
            target := destination . "\" . name
            prefix := RegExReplace(name, "-\d+\.tsv$", "")
            suffix := RegExReplace(name, "^.*-(\d+)\.tsv$", "$1") + 0
            attempts := 0
            while FileExist(target)
            {
                if LLARS_StorageSameHistoryFile(input, target)
                    break
                if (++attempts > 10000 || suffix > 2147483647)
                    break
                suffix++
                target := destination . "\" . prefix . "-" . suffix . ".tsv"
            }
            if FileExist(target)
            {
                if !LLARS_StorageSameHistoryFile(input, target)
                {
                    result.failed++
                    continue
                }
                if (move && !LLARS_StorageDeleteTemp(input))
                    result.failed++
                else
                    result.matched++
                continue
            }
            stage := LLARS_StorageStageName(target)
            try
            {
                if !DllCall("CopyFileW", "WStr", input, "WStr", stage, "Int", 1)
                    || !LLARS_StorageSameHistoryFile(input, stage)
                    || !DllCall("MoveFileExW", "WStr", stage, "WStr", target, "UInt", 0x8, "Int")
                {
                    result.failed++
                    continue
                }
                result.added++
                if (move && !LLARS_StorageDeleteTemp(input))
                    result.failed++
            }
            finally
            {
                LLARS_StorageDeleteTemp(stage)
            }
        }
        if move
            LLARS_StorageRemoveEmptyDirectory(source)
    }
    catch e
    {
        result.failed++
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
    }
    return result
}

LLARS_StorageMigrateRoaming(root, old := "")
{
    ; A_AppData is the legacy Roaming location; no live files are created there.
    if (old = "")
        old := LLARS_StorageLegacyRoot()
    if (old = root || !FileExist(old))
        return true
    if LLARS_StorageReparse(old)
        return false
    oldReal := LLARS_StorageFinalDirectory(old), rootReal := LLARS_StorageFinalDirectory(root)
    if (oldReal = "" || rootReal = "")
        return false
    if (oldReal = rootReal)
        return true
    conflictRoot := root . "\Migration Conflicts"
    if LLARS_StorageReparse(conflictRoot)
        return false
    conflict := conflictRoot . "\" . A_NowUTC . "-" . DllCall("GetCurrentProcessId", "UInt") . "-" . A_TickCount
    for _, name in ["HelpCenter.ini", "DeveloperMousePath.ini", "Personal Notes"]
        if !LLARS_StorageMoveLegacy(old . "\" . name, root . "\" . name, conflict . "\" . name)
            return false
    ; Remove only an empty legacy directory; other files are not LLARS-owned by assumption.
    LLARS_StorageRemoveEmptyDirectory(old)
    return true
}

LLARS_SharedDefaults()
{
    defaults := []
    for _, binding in [["Start","F9"],["Information","F10"],["Setup/Pause/Resume","F11"],["Exit","F12"],["Developer Mode","+^d"]]
    {
        defaults.Push({Section:binding[1],Key:"type",Value:"hotkey"})
        defaults.Push({Section:binding[1],Key:"hotkey",Value:binding[2]})
    }
    defaults.Push({Section:"Logout",Key:"type",Value:"coordinate"}, {Section:"Logout",Key:"option",Value:"false"})
    for _, key in ["xmin","xmax","ymin","ymax"]
        defaults.Push({Section:"Logout",Key:key,Value:""})
    defaults.Push({Section:"Random Sleep",Key:"option",Value:"false"}, {Section:"Random Sleep",Key:"chance",Value:3}
        , {Section:"Random Sleep",Key:"min",Value:30000}, {Section:"Random Sleep",Key:"max",Value:285000}
        , {Section:"Targeting",Key:"Mode",Value:"RuneScape"}, {Section:"Targeting",Key:"Executable",Value:""}
        , {Section:"LLARS",Key:"config_schema",Value:2})
    return defaults
}

LLARS_StorageDefaultsComplete(path)
{
    if !FileExist(path)
        return false
    for _, item in LLARS_SharedDefaults()
    {
        IniRead, value, %path%, % item.Section, % item.Key, __LLARS_PREF_MISSING__
        if (value = "__LLARS_PREF_MISSING__")
            return false
    }
    return true
}

LLARS_StorageLegacyRows(path)
{
    FileRead, content, %path%
    if ErrorLevel
        return ""
    rows := [], section := ""
    Loop, Parse, content, `n, `r
    {
        line := Trim(StrReplace(A_LoopField, Chr(0xFEFF)))
        if RegExMatch(line, "^\[([^\]]+)\]$", match)
        {
            section := Trim(match1)
            continue
        }
        if (section = "" || line = "" || SubStr(line,1,1) = ";" || SubStr(line,1,1) = "#")
            continue
        pos := InStr(line,"=")
        if (!pos)
            continue
        key := Trim(SubStr(line,1,pos-1))
        if (key = "")
            continue
        value := Trim(SubStr(line,pos+1))
        first := SubStr(value,1,1)
        if ((first = Chr(34) || first = "'") && SubStr(value,0) = first && StrLen(value) >= 2)
            value := SubStr(value,2,-1)
        rows.Push({Section:section,Key:key,Value:value})
    }
    return rows
}

LLARS_StorageMigrateConfig(configPath, path, root)
{
    stage := ""
    try
    {
        if (path = "" || root = "" || LLARS_StorageReparse(path))
            return false
        legacy := configPath != "" && FileExist(configPath)
        if (legacy && (LLARS_StorageReparse(configPath) || InStr(FileExist(configPath), "D")))
            return false
        for _, source in [path, configPath]
        {
            if (source = "" || !FileExist(source))
                continue
            IniRead, schema, %source%, LLARS, config_schema, 2
            if (!RegExMatch(schema, "^\d+$") || schema < 1 || schema > LLARS_ConfigSchemaCurrent())
                return false
        }
        IniRead, activeSchema, %path%, LLARS, config_schema, 0
        if (!legacy && activeSchema = 2 && LLARS_StorageDefaultsComplete(path))
            return true
        stage := LLARS_StorageStageName(path)
        if !LLARS_PreferencesStage(path, stage)
            return false
        marker := "__LLARS_PREF_MISSING__"
        if (legacy)
        {
            rows := LLARS_StorageLegacyRows(configPath)
            if (!IsObject(rows) || !rows.Length())
                return false
            for _, row in rows
            {
                section := row.Section, key := row.Key, value := row.Value
                if (section = "LLARS" && key = "config_schema" && (!RegExMatch(value,"^\d+$") || value < 1 || value > LLARS_ConfigSchemaCurrent()))
                    return false
                dest := section = "Script Selector" ? "Launcher" : LLARS_ConfigCanonicalHotkeySection(section)
                if (section = "Color/Coordinate/Hotkey Hotkey")
                    dest := "Setup/Pause/Resume"
                else if (section = "Developer Mode Hotkey")
                    dest := "Developer Mode"
                keepGroup := (dest = "Input Backend" || dest = "Targeting" || dest = "Logout" || dest = "Random Sleep")
                    && LLARS_ConfigSectionExistsFile(path, dest)
                IniRead, existing, %stage%, %dest%, %key%, %marker%
                if (existing != marker || keepGroup)
                    continue
                IniWrite, %value%, %stage%, %dest%, %key%
                if ErrorLevel
                    return false
                IniRead, verified, %stage%, %dest%, %key%, %marker%
                if (verified != value)
                    return false
            }
        }
        IniRead, pointX, %stage%, Logout, x, %marker%
        IniRead, pointY, %stage%, Logout, y, %marker%
        if (pointX != marker && pointY != marker && RegExMatch(pointX,"^-?\d+$") && RegExMatch(pointY,"^-?\d+$"))
        {
            for _, pair in [["xmin",pointX],["xmax",pointX],["ymin",pointY],["ymax",pointY]]
            {
                IniWrite, % pair[2], %stage%, Logout, % pair[1]
                if ErrorLevel
                    return false
            }
            IniDelete, %stage%, Logout, x
            IniDelete, %stage%, Logout, y
        }
        for _, item in LLARS_SharedDefaults()
        {
            IniRead, value, %stage%, % item.Section, % item.Key, %marker%
            if (value != marker)
                continue
            IniWrite, % item.Value, %stage%, % item.Section, % item.Key
            if ErrorLevel
                return false
            IniRead, value, %stage%, % item.Section, % item.Key, %marker%
            if (value != item.Value)
                return false
        }
        IniWrite, 2, %stage%, LLARS, config_schema
        if ErrorLevel
            return false
        if !LLARS_ConfigHasCurrentHotkeyLayout(stage)
            return false
        if !LLARS_StorageReplace(stage, path)
            return false
        LLARS_ConfigInvalidateSnapshot(path)
        if (legacy)
        {
            archiveDir := root . "\Migrated Configs"
            if !LLARS_StorageEnsureDirectory(archiveDir) || LLARS_StorageReparse(archiveDir)
                return false
            archive := archiveDir . "\LLARS Config " . A_NowUTC . "-" . DllCall("GetCurrentProcessId","UInt") . "-" . A_TickCount . ".ini"
            if !DllCall("MoveFileExW", "WStr", configPath, "WStr", archive, "UInt", 0xA, "Int")
                return false
            if FileExist(configPath) || !FileExist(archive)
                return false
        }
        return true
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
    }
}

LLARS_StorageInitialize(configPath, oldRoaming := "")
{
    imported := ""
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previousCritical%
        return false
    }
    try
    {
        root := LLARS_StorageRoot()
        path := LLARS_PreferencesFile()
        if !(root != "" && path != "" && LLARS_StorageMigrateRoaming(root, oldRoaming)
            && LLARS_StorageMigrateConfig(configPath, path, root))
            return false
        SplitPath, configPath,, install
        legacyHistory := install . "\Script Insights History"
        if (install != "" && FileExist(legacyHistory))
        {
            imported := LLARS_StorageImportHistory(legacyHistory, true)
        }
        return true
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
        if IsObject(imported) && imported.failed
            MsgBox, 262192, LLARS Storage, Some older Script Insights records could not be migrated. They remain in the installation's Script Insights History folder. Use Script Insights > Import history to retry.
    }
}

; ================================================================
; |     LLARS CONFIGURATION     -     SHARED CONFIGURATION       |
; ================================================================
; Central owner for low-level INI access, normalized snapshots, schema
; validation, capability discovery, migration, backup, and restore.
; Low-level INI access is centralized here so Core, Selector, and Creator API
; consumers share one implementation path. Migration/backup may still use
; whole-file operations where transactional semantics require them.
; Resolve legacy bank labels without modifying saved coordinates.
LLARS_ConfigCanonicalBankSection(section)
{
    if (section = "Bank Coords" || section = "Bank Chest")
        return "Bank"
    if (section = "Bank Prime Coords")
        return "Bank Prime"
    if (section = "Bank Main Coords")
        return "Bank Main"
    return section
}

LLARS_ConfigResolveBankSection(configPath, section)
{
    canonical := LLARS_ConfigCanonicalBankSection(section)
    if (canonical != "Bank" && canonical != "Bank Prime" && canonical != "Bank Main")
        return section
    if !FileExist(configPath)
        return canonical

    ; Prefer the new section if both new and old labels are present.
    if LLARS_ConfigRawSectionExists(configPath, canonical)
        return canonical

    if (canonical = "Bank")
    {
        if LLARS_ConfigRawSectionExists(configPath, "Bank Coords")
            return "Bank Coords"
        if LLARS_ConfigRawSectionExists(configPath, "Bank Chest")
            return "Bank Chest"
    }
    else if (canonical = "Bank Prime")
    {
        if LLARS_ConfigRawSectionExists(configPath, "Bank Prime Coords")
            return "Bank Prime Coords"
    }
    else if (canonical = "Bank Main")
    {
        if LLARS_ConfigRawSectionExists(configPath, "Bank Main Coords")
            return "Bank Main Coords"
    }
    return canonical
}

; Previously saved coordinate names remain readable, editable and discoverable.
; Pixel Coordinate is deliberately not normalized: it identifies a color-search target.
LLARS_ConfigCanonicalCoordinateSection(section)
{
    if (section = "Smelter Coords")
        return "Smelter"
    if (section = "Anvil Coords")
        return "Anvil"
    if (section = "Furnace Coords")
        return "Furnace"
    if (section = "Range Coords")
        return "Range"
    if (section = "Jewellery Coords")
        return "Jewellery"
    if (section = "Bonfire Coords")
        return "Bonfire"
    if (section = "Example Coordinate")
        return "Target"
    return section
}

LLARS_ConfigResolveCoordinateSection(configPath, section)
{
    canonical := LLARS_ConfigCanonicalCoordinateSection(section)
    if (canonical != "Smelter" && canonical != "Anvil" && canonical != "Furnace"
        && canonical != "Range" && canonical != "Jewellery" && canonical != "Bonfire"
        && canonical != "Target")
        return section
    if !FileExist(configPath)
        return canonical

    ; An explicit current field takes precedence over a legacy field.
    if LLARS_ConfigRawSectionExists(configPath, canonical)
        return canonical
    if (canonical = "Smelter")
        oldSection := "Smelter Coords"
    else if (canonical = "Anvil")
        oldSection := "Anvil Coords"
    else if (canonical = "Furnace")
        oldSection := "Furnace Coords"
    else if (canonical = "Range")
        oldSection := "Range Coords"
    else if (canonical = "Jewellery")
        oldSection := "Jewellery Coords"
    else if (canonical = "Bonfire")
        oldSection := "Bonfire Coords"
    else if (canonical = "Target")
        oldSection := "Example Coordinate"
    if LLARS_ConfigRawSectionExists(configPath, oldSection)
        return oldSection
    return canonical
}

; Only the labels of confirmed type=hotkey fields changed. Keep earlier
; saved values usable without modifying a user's existing configuration file.
LLARS_ConfigCanonicalHotkeySection(section)
{
    if (section = "Skillbar Hotkey")
        return "Skillbar"
    if (section = "Cape Hotkey")
        return "Cape"
    if (section = "Start Hotkey")
        return "Start"
    if (section = "Information Hotkey")
        return "Information"
    if (section = "Setup/Pause/Resume Hotkey")
        return "Setup/Pause/Resume"
    if (section = "Exit Hotkey")
        return "Exit"
    if (section = "Example Hotkey")
        return "Example"
    return section
}

LLARS_ConfigResolveHotkeySection(configPath, section)
{
    canonical := LLARS_ConfigCanonicalHotkeySection(section)
    if (canonical != "Skillbar" && canonical != "Cape" && canonical != "Start"
        && canonical != "Information" && canonical != "Setup/Pause/Resume"
        && canonical != "Exit" && canonical != "Example")
        return section
    if !FileExist(configPath)
        return canonical

    ; Prefer the current field when both current and earlier labels exist.
    if LLARS_ConfigRawSectionExists(configPath, canonical)
        return canonical

    if (canonical = "Skillbar")
        oldSection := "Skillbar Hotkey"
    else if (canonical = "Cape")
        oldSection := "Cape Hotkey"
    else if (canonical = "Start")
        oldSection := "Start Hotkey"
    else if (canonical = "Information")
        oldSection := "Information Hotkey"
    else if (canonical = "Setup/Pause/Resume")
        oldSection := "Setup/Pause/Resume Hotkey"
    else if (canonical = "Exit")
        oldSection := "Exit Hotkey"
    else if (canonical = "Example")
        oldSection := "Example Hotkey"

    if LLARS_ConfigRawSectionExists(configPath, oldSection)
        return oldSection
    return canonical
}

LLARS_ConfigRawSectionExists(configPath, section)
{
    if (configPath = "" || section = "" || !FileExist(configPath))
        return false
    IniRead, data, %configPath%, %section%
    if (data != "" && data != "ERROR")
        return true
    sections := LLARS_ConfigSectionList(configPath, false)
    return sections != "ERROR" && InStr("`n" . sections . "`n", "`n" . section . "`n")
}

LLARS_ConfigReadFile(configPath, section, key, default := "ERROR")
{
    if LLARS_IsPreferenceSection(configPath, section)
        configPath := LLARS_PreferencesFile()
    if !FileExist(configPath)
        return default

    section := LLARS_ConfigResolveBankSection(configPath, section)
    section := LLARS_ConfigResolveHotkeySection(configPath, section)
    section := LLARS_ConfigResolveCoordinateSection(configPath, section)
    ; A blank command Default is interpreted as ERROR by AutoHotkey v1.
    ; An explicit nonempty marker preserves the caller's exact fallback.
    IniRead, value, %configPath%, %section%, %key%, __LLARS_INI_KEY_ABSENT_4C4C415253__
    return (value == "__LLARS_INI_KEY_ABSENT_4C4C415253__") ? default : value
}

LLARS_ConfigReadSection(configPath, section, default := "ERROR")
{
    if LLARS_IsPreferenceSection(configPath, section)
        configPath := LLARS_PreferencesFile()
    if !FileExist(configPath)
        return default

    section := LLARS_ConfigResolveBankSection(configPath, section)
    section := LLARS_ConfigResolveHotkeySection(configPath, section)
    section := LLARS_ConfigResolveCoordinateSection(configPath, section)
    IniRead, sectionData, %configPath%, %section%
    if ((sectionData = "" || sectionData = "ERROR") && !LLARS_ConfigRawSectionExists(configPath, section))
        return default
    return sectionData
}

; Write a complete neighboring file before replacing the destination. CREATE_NEW
; also protects a new export from a file appearing after the save dialog.
LLARS_WriteTextAtomic(path, data, encoding := "UTF-8-RAW", replace := false)
{
    static serial := 0
    if (path="" || (encoding!="UTF-8-RAW" && encoding!="UTF-8" && encoding!="UTF-16"))
        return false
    if (encoding!="UTF-8-RAW")
        data := Chr(0xFEFF) . data
    codec := encoding="UTF-16" ? "UTF-16" : "UTF-8"
    unit := encoding="UTF-16" ? 2 : 1
    units := StrPut(data,codec)
    size := (units-1)*unit
    if (units<1 || size>0x7FFFFFFF)
        return false
    VarSetCapacity(buf,units*unit,0)
    StrPut(data,&buf,units,codec)
    serial++
    temp := path . ".llars-" . DllCall("GetCurrentProcessId","UInt") . "-" . A_TickCount . "-" . serial . ".tmp"
    handle := DllCall("CreateFileW","WStr",temp,"UInt",0x40000000,"UInt",0,"Ptr",0,"UInt",1,"UInt",0x80,"Ptr",0,"Ptr")
    if (handle=-1 || !handle)
        return false
    written := 0
    ok := DllCall("WriteFile","Ptr",handle,"Ptr",&buf,"UInt",size,"UIntP",written,"Ptr",0) && written=size
    if (ok)
        ok := !!DllCall("FlushFileBuffers","Ptr",handle,"Int")
    DllCall("CloseHandle","Ptr",handle)
    if (ok)
        ok := !!DllCall("MoveFileExW","WStr",temp,"WStr",path,"UInt",replace ? 0x9 : 0x8,"Int")
    if (!ok)
        LLARS_StorageDeleteTemp(temp)
    return ok
}

LLARS_ConfigWriteFile(configPath, section, key, value)
{
    section := Trim(section)
    key := Trim(key)
    if (configPath = "" || section = "" || key = "")
        return false
    if LLARS_IsPreferenceSection(configPath, section)
        return LLARS_PreferencesCommit([{Section:section, Key:key, Value:value}])

    section := LLARS_ConfigResolveBankSection(configPath, section)
    section := LLARS_ConfigResolveHotkeySection(configPath, section)
    section := LLARS_ConfigResolveCoordinateSection(configPath, section)
    IniWrite, %value%, %configPath%, %section%, %key%
    if ErrorLevel
        return false

    LLARS_ConfigInvalidateSnapshot(configPath)
    LLARS_ScriptBackupQueue(configPath)
    return true
}

LLARS_ConfigDeleteFile(configPath, section, key := "")
{
    section := Trim(section)
    if (configPath = "" || section = "")
        return false
    if LLARS_IsPreferenceSection(configPath, section)
        return LLARS_PreferencesCommit([{Section:section, Key:key, Delete:true}])

    section := LLARS_ConfigResolveBankSection(configPath, section)
    section := LLARS_ConfigResolveHotkeySection(configPath, section)
    section := LLARS_ConfigResolveCoordinateSection(configPath, section)
    if (key = "")
        IniDelete, %configPath%, %section%
    else
        IniDelete, %configPath%, %section%, %key%
    if ErrorLevel
        return false

    LLARS_ConfigInvalidateSnapshot(configPath)
    LLARS_ScriptBackupQueue(configPath)
    return true
}

LLARS_ConfigSectionExistsFile(configPath, section)
{
    if LLARS_IsPreferenceSection(configPath, section)
        configPath := LLARS_PreferencesFile()
    section := LLARS_ConfigCanonicalCoordinateSection(LLARS_ConfigCanonicalHotkeySection(LLARS_ConfigCanonicalBankSection(Trim(section))))
    if (section = "")
        return false

    sections := LLARS_ConfigSectionList(configPath)
    if (sections = "ERROR")
        return false

    Loop, Parse, sections, `n, `r
    {
        if (Trim(A_LoopField) = section)
            return true
    }
    return false
}

LLARS_ConfigKeysFile(configPath, section, default := "ERROR")
{
    sectionData := LLARS_ConfigReadSection(configPath, section, default)
    if (sectionData = default)
        return default

    keys := ""
    Loop, Parse, sectionData, `n, `r
    {
        line := A_LoopField
        equalsPos := InStr(line, "=")
        if (!equalsPos)
            continue
        key := Trim(SubStr(line, 1, equalsPos - 1))
        if (key = "")
            continue
        if (keys != "")
            keys .= "`n"
        keys .= key
    }
    return (keys = "") ? default : keys
}

LLARS_ConfigKeyExistsFile(configPath, section, key)
{
    key := Trim(key)
    if (key = "" || !LLARS_ConfigSectionExistsFile(configPath, section))
        return false

    keys := LLARS_ConfigKeysFile(configPath, section, "")
    Loop, Parse, keys, `n, `r
    {
        if (Trim(A_LoopField) = key)
            return true
    }
    return false
}

LLARS_ConfigInvalidateSnapshot(configPath := "")
{
    global LLARS_ConfigSnapshotCache
    if !IsObject(LLARS_ConfigSnapshotCache)
        LLARS_ConfigSnapshotCache := {}

    if (configPath = "")
    {
        LLARS_ConfigSnapshotCache := {}
        return true
    }

    if LLARS_ConfigSnapshotCache.HasKey(configPath)
        LLARS_ConfigSnapshotCache.Delete(configPath)
    return true
}

LLARS_ConfigSnapshotLoad(configPath, forceReload := false)
{
    global LLARS_ConfigSnapshotCache
    if !IsObject(LLARS_ConfigSnapshotCache)
        LLARS_ConfigSnapshotCache := {}

    if (!forceReload && LLARS_ConfigSnapshotCache.HasKey(configPath))
        return LLARS_ConfigSnapshotCache[configPath]

    snapshot := {Path: configPath, Sections: {}, Valid: false}
    sections := LLARS_ConfigSectionList(configPath)
    if (sections = "ERROR")
    {
        LLARS_ConfigSnapshotCache[configPath] := snapshot
        return snapshot
    }

    Loop, Parse, sections, `n, `r
    {
        section := Trim(A_LoopField)
        if (section = "")
            continue
        sectionData := LLARS_ConfigReadSection(configPath, section, "")
        values := {}
        Loop, Parse, sectionData, `n, `r
        {
            line := A_LoopField
            equalsPos := InStr(line, "=")
            if (!equalsPos)
                continue
            key := Trim(SubStr(line, 1, equalsPos - 1))
            if (key = "")
                continue
            values[key] := SubStr(line, equalsPos + 1)
        }
        snapshot.Sections[section] := values
    }

    snapshot.Valid := true
    LLARS_ConfigSnapshotCache[configPath] := snapshot
    return snapshot
}

LLARS_ConfigSnapshotReload(configPath)
{
    LLARS_ConfigInvalidateSnapshot(configPath)
    return LLARS_ConfigSnapshotLoad(configPath, true)
}

; Windows INI section and key names are case-insensitive. AHK object keys
; are not; compare names without changing presentation or actual saved values.
LLARS_ConfigMapKey(map, wanted)
{
    if !IsObject(map)
        return ""
    if map.HasKey(wanted)
        return wanted
    for key, value in map
        if (key=wanted)
            return key
    return ""
}

LLARS_ConfigSnapshotRead(snapshot, section, key, default := "ERROR")
{
    section := LLARS_ConfigCanonicalCoordinateSection(LLARS_ConfigCanonicalHotkeySection(LLARS_ConfigCanonicalBankSection(section)))
    if !IsObject(snapshot) || !snapshot.Valid
        return default
    matched := LLARS_ConfigMapKey(snapshot.Sections,section)
    if (matched="")
        return default
    values := snapshot.Sections[matched]
    matchedKey := LLARS_ConfigMapKey(values,key)
    return matchedKey="" ? default : values[matchedKey]
}

LLARS_ConfigSchemaCurrent()
{
    return 2
}

; Older explicit schemas are validated before migration. New files use the current hotkey layout.
LLARS_GetConfigSchemaFromFile(configPath, ByRef schemaExplicit := false, ByRef errorDetail := "")
{
    schemaExplicit := false
    errorDetail := ""
    if !FileExist(configPath)
    {
        errorDetail := "Shared settings file is missing."
        return 0
    }

    FileGetSize, configSize, %configPath%
    if (ErrorLevel || configSize <= 0)
    {
        errorDetail := "Shared settings file is empty or unreadable."
        return 0
    }

    IniRead, schemaValue, %configPath%, LLARS, config_schema, __LLARS_SCHEMA_MISSING__
    if (schemaValue = "__LLARS_SCHEMA_MISSING__")
        return LLARS_ConfigHasCurrentHotkeyLayout(configPath) ? LLARS_ConfigSchemaCurrent() : 1

    schemaExplicit := true
    schemaValue := Trim(schemaValue)
    if !RegExMatch(schemaValue, "^\d+$") || (schemaValue + 0) < 1
    {
        errorDetail := "The [LLARS] config_schema value is invalid."
        return 0
    }

    return schemaValue + 0
}

; Reads the framework-wide configuration schema from the LLARS project root.
LLARS_GetConfigSchema(root := "", ByRef schemaExplicit := false, ByRef errorDetail := "")
{
    return LLARS_GetConfigSchemaFromFile(LLARS_PreferencesFile(), schemaExplicit, errorDetail)
}

; Returns normalized INI section names without relying on the Windows profile API
; section-list behavior. Reading the headers directly keeps the first section
; visible even when a UTF-8 BOM is present.
LLARS_ConfigSectionList(ConfigPath, canonicalize := true)
{
	if !FileExist(ConfigPath)
		return "ERROR"

	FileRead, configContents, %ConfigPath%
	if ErrorLevel
		return "ERROR"

	sectionList := ""
	Loop, Parse, configContents, `n, `r
	{
		line := Trim(A_LoopField)
		line := StrReplace(line, Chr(0xFEFF))
		if !RegExMatch(line, "^\[(.*)\]$", sectionMatch)
			continue

		section := Trim(sectionMatch1)
		if (section = "")
			continue
		if canonicalize
			section := LLARS_ConfigCanonicalCoordinateSection(LLARS_ConfigCanonicalHotkeySection(LLARS_ConfigCanonicalBankSection(section)))
		if InStr("`n" . sectionList . "`n", "`n" . section . "`n")
			continue

		if (sectionList != "")
			sectionList .= "`n"
		sectionList .= section
	}

	return (sectionList = "") ? "ERROR" : sectionList
}


; Returns the normalized setup capability represented by one script-config section.
; Mechanical setup requirements are derived from Config.ini instead of being
; duplicated in Selector metadata. Legacy [Timer] sections without type=timer
; remain recognized so existing user configurations stay backward compatible.
LLARS_ConfigCapabilitySectionType(configPath, section)
{
    section := Trim(section)
    if (configPath = "" || section = "")
        return ""

    configType := LLARS_ConfigReadFile(configPath, section, "type", "")
    configType := Trim(configType)
    StringLower, configType, configType
    if (configType = "hotkey" || configType = "coordinate" || configType = "color" || configType = "timer")
        return configType

    sectionLower := section
    StringLower, sectionLower, sectionLower
    if (sectionLower = "timer" || RegExMatch(sectionLower, "^(sleep |timer )"))
    {
        timerMin := LLARS_ConfigReadFile(configPath, section, "min", "__LLARS_MISSING__")
        timerMax := LLARS_ConfigReadFile(configPath, section, "max", "__LLARS_MISSING__")
        if (timerMin != "__LLARS_MISSING__" || timerMax != "__LLARS_MISSING__")
            return "timer"
    }

    return ""
}

; Reads the script-owned opt-out without making Selector maintain another
; RequiresLocalConfig flag. Runtime callers may pass an explicit override.
LLARS_ConfigScriptDisabled(scriptPath)
{
    if (scriptPath = "" || !FileExist(scriptPath))
        return false

    FileRead, scriptContents, %scriptPath%
    if ErrorLevel
        return false

    return RegExMatch(scriptContents, "im)^\s*LLARS_DISABLE_SCRIPT_CONFIG\s*:=\s*true\b") ? true : false
}

; Two shipped scripts intentionally share one Config.ini, but use different
; sections. Keep their original user config file and names untouched; filter only
; the *requirements* for the selected source file. Other scripts (including
; imported Creator projects) use the unchanged all-sections contract.
LLARS_ConfigSectionUsedByScript(configPath, scriptPath, section)
{
    if (configPath = "" || scriptPath = "")
        return true
    ; Scope the exception to this exact bundled shared directory.
    SplitPath, scriptPath, fileName, scriptDir
    if (fileName = "AFK Combat.ahk" && RegExMatch(scriptDir, "i)\\Scripts\\AFK Combat$"))
    {
        SplitPath, configPath, configName
        if (configName != "Preferences.ini")
        {
            allowed := "Sleep Short|Sleep Brief|Agro|Prayer|AFK|Strength|Attack|Magic|Ranged|Overload|Warmaster|Antifire|Antipoison|Weapon Poison|Animate Dead|Vecna Skull|Ancient Elven Ritual Shard|Incense Sticks|Prayer Powder|Summon|Saradomin Brew|Cannon Restock|Binding Contract|Notepaper - Binding Contract|Contract - Binding Contract"
            return InStr("|" . allowed . "|", "|" . section . "|", false) > 0
        }
    }
    if !RegExMatch(scriptDir, "i)\\(?:Scripts|Scripts - Menu Entry Swapper)\\Fort Forinthry\\Spinning Wheel$")
        return true
    ; Script-local configuration and its saved copies share the script identity.
    ; Do not apply this filter to framework Preferences.ini.
    SplitPath, configPath, configName
    if (configName = "Preferences.ini")
        return true
    if (fileName = "Fungal Bowstring.ahk")
        return (section = "Spinning Wheel - Fungal Only" || section = "Sleep Short" || section = "Sleep Fungal")
    if (fileName = "Spinning Wheel.ahk")
        return (section = "Bank Prime" || section = "Bank Main" || section = "Spinning Wheel"
            || section = "Sleep Brief" || section = "Sleep Short" || section = "Sleep Walk" || section = "Sleep Craft"
            || (section = "Bank Preset" && RegExMatch(scriptDir, "i)\\Scripts\\Fort Forinthry\\Spinning Wheel$")))
    return true
}

; Builds the authoritative mechanical setup-capability object for one script.
; Human metadata (name/category/difficulty/description/launch target) stays in
; the Selector registry; setup requirements come only from the script config.
LLARS_ConfigCapabilityScan(configPath, scriptPath := "", disabledOverride := "")
{
    disabled := (disabledOverride = "") ? LLARS_ConfigScriptDisabled(scriptPath) : (disabledOverride ? true : false)
    caps := {ConfigPath: configPath
        , ScriptPath: scriptPath
        , Disabled: disabled
        , ConfigExists: false
        , RequiresLocalConfig: false
        , Hotkeys: false
        , Coordinates: false
        , Colors: false
        , Timer: false
        , ScriptConfig: false
        , SetupType: "None"
        , SetupText: "None"}

    if (disabled)
        return caps

    if !FileExist(configPath)
        return caps

    caps.ConfigExists := true
    caps.RequiresLocalConfig := true
    caps.ScriptConfig := true

    sections := LLARS_ConfigSectionList(configPath)
    if (sections != "ERROR")
    {
        Loop, Parse, sections, `n, `r
        {
            section := Trim(A_LoopField)
            if (section = "" || !LLARS_ConfigSectionUsedByScript(configPath, scriptPath, section))
                continue

            capabilityType := LLARS_ConfigCapabilitySectionType(configPath, section)
            if (capabilityType = "hotkey")
                caps.Hotkeys := true
            else if (capabilityType = "coordinate")
                caps.Coordinates := true
            else if (capabilityType = "color")
                caps.Colors := true
            else if (capabilityType = "timer")
                caps.Timer := true
        }
    }

    setupText := ""
    if (caps.Hotkeys)
        setupText .= (setupText = "" ? "" : " + ") . "Hotkeys"
    if (caps.Coordinates)
        setupText .= (setupText = "" ? "" : " + ") . "Coordinates"
    if (caps.Colors)
        setupText .= (setupText = "" ? "" : " + ") . "Colors"
    if (caps.Timer)
        setupText .= (setupText = "" ? "" : " + ") . "Timer"
    caps.SetupText := (setupText = "") ? "None" : setupText

    ; Compatibility classification retained for internal diagnostics that still
    ; expect the historical single setup label. It is computed, never authored.
    if (caps.Hotkeys && !caps.Coordinates && !caps.Colors && !caps.Timer)
        caps.SetupType := "Hotkey"
    else if (caps.Coordinates && !caps.Hotkeys && !caps.Colors && !caps.Timer)
        caps.SetupType := "Coordinate"
    else if (caps.Colors && caps.Coordinates && !caps.Hotkeys && !caps.Timer)
        caps.SetupType := "Color+Coordinate"
    else if (caps.Timer && !caps.Hotkeys && !caps.Coordinates && !caps.Colors)
        caps.SetupType := "Timer"
    else if (!caps.Hotkeys && !caps.Coordinates && !caps.Colors && !caps.Timer)
        caps.SetupType := "None"
    else
        caps.SetupType := "Mixed"

    return caps
}

; Lightweight shared-settings validation used before backup and restore.
; Script-local Config.ini files intentionally do not use this schema contract.
LLARS_ValidateRootConfigFile(configPath, ByRef schema := 0, ByRef errorDetail := "", expectedSchema := 0)
{
    schemaExplicit := false
    schemaError := ""
    schema := LLARS_GetConfigSchemaFromFile(configPath, schemaExplicit, schemaError)
    if (schema < 1)
    {
        errorDetail := schemaError
        return false
    }

    if (expectedSchema > 0 && schema != expectedSchema)
    {
        errorDetail := "Expected config schema " . expectedSchema . " but found " . schema . "."
        return false
    }

    sectionList := LLARS_ConfigSectionList(configPath)
    if (ErrorLevel || sectionList = "ERROR" || sectionList = "")
    {
        errorDetail := "Shared settings do not contain readable sections."
        return false
    }

    sectionEnvelope := "`n" . StrReplace(sectionList, "`r") . "`n"
    if (!InStr(sectionEnvelope, "`nStart`n") || !InStr(sectionEnvelope, "`nExit`n"))
    {
        errorDetail := "Shared settings are missing required hotkey sections."
        return false
    }

    errorDetail := ""
    return true
}

; Validate the F11 setup/pause/resume hotkey even when a file declares schema 2.
LLARS_ConfigHasCurrentHotkeyLayout(configPath, ByRef errorDetail := "")
{
    errorDetail := ""
    currentSection := "Setup/Pause/Resume"
    if !LLARS_ConfigSectionExistsFile(configPath, currentSection)
    {
        if LLARS_ConfigSectionExistsFile(configPath, "Color/Coordinate/Hotkey Hotkey")
            errorDetail := "This LLARS Config.ini uses the v2.3.4-or-earlier Setup hotkey section."
        else
            errorDetail := "The required [Setup/Pause/Resume] section is missing."
        return false
    }

    sectionType := Trim(LLARS_ConfigReadFile(configPath, currentSection, "type", ""))
    StringLower, sectionType, sectionType
    if (sectionType != "hotkey")
    {
        errorDetail := "The [Setup/Pause/Resume] section must contain type=hotkey."
        return false
    }
    return true
}

; Refuse invalid, older, or future shared configuration without changing it.
LLARS_CheckConfigCompatibility(root := "")
{
    configRoot := root != "" ? root : A_ScriptDir
    if !LLARS_StorageInitialize(RTrim(configRoot, "\/") . "\LLARS Config.ini")
    {
        MsgBox, 262192, LLARS Storage, LLARS could not initialize your shared settings in Local AppData. Close other LLARS processes and check write access. A newer or unreadable configuration is not replaced. Any legacy file that could not be moved remains in its original location.
        return false
    }
    path := LLARS_PreferencesFile()
    if !LLARS_ValidateRootConfigFile(path, schema, detail, LLARS_ConfigSchemaCurrent()) || !LLARS_ConfigHasCurrentHotkeyLayout(path, detail)
    {
        MsgBox, 262192, LLARS Configuration, % "LLARS could not validate your shared settings.`n" . detail . "`nRestore a known-good backup using the Backup tools."
        return false
    }
    return true
}

; Runs the existing public configuration tools. Automatic mode is hidden and
; non-interactive so update-time backup can complete before Save As appears.
LLARS_RunConfigTool(root, action, automatic := true, ByRef errorDetail := "")
{
    errorDetail := ""
    root := RTrim(root, "\/")
    if (root = "")
    {
        errorDetail := "LLARS project root is unavailable."
        return false
    }

    if (action = "backup")
        toolName := "Config Backup.bat"
    else if (action = "restore")
        toolName := "Config Restore.bat"
    else
    {
        errorDetail := "Unknown configuration tool action."
        return false
    }

    toolPath := root . "\Backup\" . toolName
    if !FileExist(toolPath)
    {
        errorDetail := toolName . " is missing."
        return false
    }

    quote := Chr(34)
    command := quote . A_ComSpec . quote . " /d /c " . quote . quote . toolPath . quote
    if (automatic)
        command .= " --auto"
    command .= quote
    runOptions := automatic ? "Hide UseErrorLevel" : "UseErrorLevel"
    RunWait, %command%, %root%, %runOptions%
    exitCode := ErrorLevel
    if (exitCode = "ERROR" || exitCode != 0)
    {
        errorDetail := toolName . " returned exit code " . exitCode . "."
        return false
    }

    return true
}

LLARS_RunConfigBackup(root, automatic := true, ByRef errorDetail := "")
{
    root := RTrim(root, "\/")
    configPath := LLARS_PreferencesFile()
    schema := 0
    validationError := ""
    if !LLARS_ValidateRootConfigFile(configPath, schema, validationError)
    {
        errorDetail := validationError
        return false
    }
    if (schema > LLARS_ConfigSchemaCurrent())
    {
        errorDetail := "Shared settings use unsupported future schema " . schema . "."
        return false
    }
    return LLARS_RunConfigTool(root, "backup", automatic, errorDetail)
}

LLARS_RunConfigRestore(root, automatic := true, ByRef errorDetail := "")
{
    root := RTrim(root, "\/")
    backupConfig := root . "\Backup\Config Backup\AppData\Preferences.ini"
    if FileExist(root . "\Backup\Config Backup\LLARS Config.ini")
        backupConfig := root . "\Backup\Config Backup\LLARS Config.ini"
    schema := 0
    validationError := ""
    if !LLARS_ValidateRootConfigFile(backupConfig, schema, validationError)
    {
        errorDetail := "Latest backup is not restorable: " . validationError
        return false
    }
    if (schema > LLARS_ConfigSchemaCurrent())
    {
        errorDetail := "Latest backup uses unsupported future schema " . schema . "."
        return false
    }
    return LLARS_RunConfigTool(root, "restore", automatic, errorDetail)
}

; Script-local INI recovery is separate from installation-wide backups.
; Relative directory identity is shared by variants that share Config.ini,
; but separates normal, MES, Creator and imported directories.
LLARS_ScriptBackupPaths(configPath := "", create := false, scanRoot := "", scanDir := "")
{
    global LLARS_ROOT, LLARS_SCRIPT_DIR, LLARS_DISABLE_SCRIPT_CONFIG
    if (scanRoot = "" && (LLARS_ROOT = "" || LLARS_SCRIPT_DIR = "" || LLARS_DISABLE_SCRIPT_CONFIG))
        return ""
    root := RTrim(scanRoot = "" ? LLARS_ROOT : scanRoot, "\/")
    dir := RTrim(scanDir = "" ? LLARS_SCRIPT_DIR : scanDir, "\/")
    activeFile := dir . "\Config.ini"
    if (configPath != "" && configPath != "Config.ini" && configPath != activeFile)
        return ""
    if (InStr(dir, root . "\") != 1 || LLARS_StorageReparse(root))
        return ""
    relative := SubStr(dir, StrLen(root) + 2)
    parts := StrSplit(relative, "\")
    source := root
    for _, part in parts
    {
        if (part = "" || part = "." || part = ".." || RegExMatch(part, "[/:*?""<>|\x00-\x1F]|[. ]$"))
            return ""
        source .= "\" . part
        if LLARS_StorageReparse(source)
            return ""
    }
    storage := LLARS_StorageRoot()
    if (storage = "" || LLARS_StorageReparse(activeFile))
        return ""
    base := storage . "\Script Config Backups"
    result := {Root:root, Local:activeFile, Relative:relative, Current:base . "\Current\" . relative, History:base . "\History\" . relative}
    for _, branch in ["Current", "History"]
    {
        path := base
        for _, part in [branch]
        {
            if LLARS_StorageReparse(path) || (create && !LLARS_StorageEnsureDirectory(path))
                return ""
            path .= "\" . part
        }
        for _, part in parts
        {
            if LLARS_StorageReparse(path) || (create && !LLARS_StorageEnsureDirectory(path))
                return ""
            path .= "\" . part
        }
        if LLARS_StorageReparse(path) || (create && !LLARS_StorageEnsureDirectory(path))
            return ""
    }
    result.Latest := result.Current . "\Config.ini"
    if LLARS_StorageReparse(result.Latest)
        return ""
    return result
}

LLARS_ScriptBackupValid(path)
{
    if (path = "" || LLARS_StorageReparse(path) || !FileExist(path) || InStr(FileExist(path), "D"))
        return false
    FileGetSize, size, %path%
    if (ErrorLevel || size < 1 || size > 1048576)
        return false
    return LLARS_ConfigSectionList(path) != "ERROR"
}

LLARS_ScriptBackupSame(a, b)
{
    if (LLARS_StorageReparse(a) || LLARS_StorageReparse(b))
        return false
    left := FileOpen(a, "r"), right := FileOpen(b, "r")
    if (!IsObject(left) || !IsObject(right))
        return false
    try
    {
        size := left.Length
        if (size < 1 || size != right.Length || size > 1048576)
            return false
        left.Pos := 0, right.Pos := 0
        VarSetCapacity(x, size, 0), VarSetCapacity(y, size, 0)
        return left.RawRead(x, size) = size && right.RawRead(y, size) = size
            && DllCall("msvcrt\memcmp", "Ptr", &x, "Ptr", &y, "UPtr", size, "CDecl Int") = 0
    }
    finally
    {
        left.Close()
        right.Close()
    }
}

; Publish only a complete verified copy. Existing snapshots are never edited.
LLARS_ScriptBackupCopy(source, destination, replace := false)
{
    if !LLARS_ScriptBackupValid(source) || LLARS_StorageReparse(destination)
        return false
    stage := LLARS_StorageStageName(destination)
    try
    {
        if !DllCall("CopyFileW", "WStr", source, "WStr", stage, "Int", 1, "Int")
            return false
        if !LLARS_ScriptBackupSame(source, stage)
            return false
        return !!DllCall("MoveFileExW", "WStr", stage, "WStr", destination, "UInt", replace ? 0x9 : 0x8, "Int")
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
    }
}

LLARS_ScriptBackupHistoryName(name)
{
    return RegExMatch(name, "^\d{14}-\d+-\d+-\d+\.ini$")
}

LLARS_ScriptBackupArchive(paths, source)
{
    static serial := 0
    if !LLARS_ScriptBackupValid(source)
        return false
    ; Do not accumulate identical copies from repeated startup or manual edits.
    Loop, Files, % paths.History . "\*.ini", F
        if (LLARS_ScriptBackupHistoryName(A_LoopFileName) && LLARS_ScriptBackupSame(source, A_LoopFileFullPath))
            return true
    serial++
    destination := paths.History . "\" . A_NowUTC . "-" . DllCall("GetCurrentProcessId", "UInt") . "-" . A_TickCount . "-" . serial . ".ini"
    return LLARS_ScriptBackupCopy(source, destination)
}

; Use the shipped fingerprints instead of inferring configuration state from
; timestamps, blank coordinates or default-looking hotkeys.
LLARS_ScriptBackupDigest(path)
{
    if (LLARS_StorageReparse(path) || !FileExist(path))
        return ""
    file := FileOpen(path, "r")
    if !IsObject(file)
        return ""
    provider := 0
    try
    {
        size := file.Length
        if (size < 1 || size > 1048576)
            return ""
        file.Pos := 0
        VarSetCapacity(bytes, size, 0), VarSetCapacity(hash, 32, 0)
        if (file.RawRead(bytes, size) != size)
            return ""
        if DllCall("bcrypt\BCryptOpenAlgorithmProvider", "PtrP", provider, "WStr", "SHA256", "Ptr", 0, "UInt", 0, "Int")
            return ""
        if DllCall("bcrypt\BCryptHash", "Ptr", provider, "Ptr", 0, "UInt", 0, "Ptr", &bytes, "UInt", size, "Ptr", &hash, "UInt", 32, "Int")
            return ""
        digest := ""
        Loop, 32
            digest .= Format("{:02x}", NumGet(hash, A_Index - 1, "UChar"))
        return digest
    }
    catch e
    {
        return ""
    }
    finally
    {
        if (provider)
            DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", provider, "UInt", 0)
        file.Close()
    }
}

LLARS_ScriptBackupFactoryMap(root)
{
    static maps := {}
    if maps.HasKey(root)
        return maps[root]
    path := root . "\Core\LLARS_FactoryConfigs.manifest"
    if LLARS_StorageReparse(root . "\Core") || LLARS_StorageReparse(path)
        return ""
    FileRead, contents, %path%
    if ErrorLevel
        return ""
    map := {}
    Loop, Parse, contents, `n, `r
    {
        line := A_LoopField
        if (line = "" || SubStr(line, 1, 1) = "#")
            continue
        fields := StrSplit(line, A_Tab)
        if (fields.Length() != 2 || fields[1] = "" || map.HasKey(fields[1])
            || !RegExMatch(fields[2], "i)^[0-9a-f]{64}(,[0-9a-f]{64})*$"))
            return ""
        map[fields[1]] := "," . fields[2] . ","
    }
    if !map.Count()
        return ""
    maps[root] := map
    return map
}

; Compare actual setting values as well as exact file fingerprints. Ignore
; presentation metadata, comments, section/key casing and whitespace formatting.
LLARS_ScriptBackupSettingMap(file)
{
    if !LLARS_ScriptBackupValid(file)
        return ""
    FileRead, contents, %file%
    if ErrorLevel
        return ""
    result := {}, section := ""
    Loop, Parse, contents, `n, `r
    {
        line := Trim(StrReplace(A_LoopField, Chr(0xFEFF)))
        if (line = "" || SubStr(line, 1, 1) = ";" || SubStr(line, 1, 1) = "#")
            continue
        if RegExMatch(line, "^\[(.*)\]$", found)
        {
            section := Trim(found1)
            StringLower, section, section
            continue
        }
        pos := InStr(line, "=")
        if (section = "" || pos < 2)
            continue
        key := Trim(SubStr(line, 1, pos - 1))
        StringLower, key, key
        if (key = "" || key = "type" || key = "depends" || key = "description" || key = "label")
            continue
        value := Trim(SubStr(line, pos + 1))
        quote := SubStr(value, 1, 1)
        if (StrLen(value) >= 2 && (quote = Chr(34) || quote = "'") && SubStr(value, 0) = quote)
            value := SubStr(value, 2, StrLen(value) - 2)
        result[section . Chr(31) . key] := value
    }
    return result
}

LLARS_ScriptBackupDefaultValues(root)
{
    static maps := {}
    if maps.HasKey(root)
        return maps[root]
    path := root . "\Core\LLARS_FactoryConfigValues.manifest"
    if LLARS_StorageReparse(root . "\Core") || LLARS_StorageReparse(path)
        return ""
    FileRead, contents, %path%
    if ErrorLevel
        return ""
    map := {}
    Loop, Parse, contents, `n, `r
    {
        line := A_LoopField
        if (line = "" || SubStr(line, 1, 1) = "#")
            continue
        fields := StrSplit(line, A_Tab)
        if (fields.Length() != 4 || fields[1] = "" || fields[2] = "" || fields[3] = "" || SubStr(fields[4], 1, 1) != "=")
            return ""
        if !map.HasKey(fields[1])
            map[fields[1]] := {}
        key := fields[2] . Chr(31) . fields[3]
        if map[fields[1]].HasKey(key)
            return ""
        map[fields[1]][key] := SubStr(fields[4], 2)
    }
    if !map.Count()
        return ""
    maps[root] := map
    return map
}

; 1 = no personalized settings, 0 = populated/modified, -1 = unreadable.
; A missing factory baseline must not prevent protecting nonempty user data.
LLARS_ScriptBackupFactory(paths, file)
{
    fingerprints := LLARS_ScriptBackupFactoryMap(paths.Root)
    if (IsObject(fingerprints) && fingerprints.HasKey(paths.Relative))
    {
        digest := LLARS_ScriptBackupDigest(file)
        if (digest != "" && InStr(fingerprints[paths.Relative], "," . digest . ","))
            return 1
    }
    values := LLARS_ScriptBackupSettingMap(file)
    if !IsObject(values)
        return -1
    defaults := LLARS_ScriptBackupDefaultValues(paths.Root)
    known := IsObject(defaults) && defaults.HasKey(paths.Relative)
    baseline := known ? defaults[paths.Relative] : {}
    for key, value in values
    {
        if (value == "")
            continue
        if !baseline.HasKey(key) || !(value == baseline[key])
            return 0
    }
    return 1
}

; Find a saved configuration that offers at least one populated compatible
; value. Prefer latest, then most recent history; ignore unconfigured backups.
LLARS_ScriptBackupRecoveryCandidate()
{
    global LLARS_DISABLE_SCRIPT_CONFIG
    if (LLARS_DISABLE_SCRIPT_CONFIG)
        return ""
    paths := LLARS_ScriptBackupPaths()
    if !IsObject(paths) || !LLARS_ScriptBackupValid(paths.Local)
        return ""
    if !LLARS_ScriptBackupUnconfigured(paths)
        return ""
    if LLARS_ScriptBackupUseful(paths, paths.Latest)
        return paths.Latest
    names := ""
    Loop, Files, % paths.History . "\*.ini", F
        if LLARS_ScriptBackupHistoryName(A_LoopFileName)
            names .= A_LoopFileName . "`n"
    Sort, names, R
    Loop, Parse, names, `n, `r
    {
        if (A_LoopField = "")
            continue
        source := paths.History . "\" . A_LoopField
        if LLARS_ScriptBackupUseful(paths, source)
            return source
    }
    return ""
}

; For personal scripts without a shipped baseline, recognize a wholly blank
; set of input fields even when default timings are populated.
LLARS_ScriptBackupUnconfigured(paths)
{
    if (LLARS_ScriptBackupFactory(paths, paths.Local) = 1)
        return true
    defaults := LLARS_ScriptBackupDefaultValues(paths.Root)
    if (IsObject(defaults) && defaults.HasKey(paths.Relative))
        return false
    values := LLARS_ScriptBackupSettingMap(paths.Local)
    if !IsObject(values)
        return false
    missing := false
    for field, value in values
    {
        parts := StrSplit(field, Chr(31))
        key := parts[2]
        if !RegExMatch(key, "i)^(x|y|xmin|xmax|ymin|ymax|hotkey|.* hotkey|bank preset|color|red)$")
            continue
        if (Trim(value) != "")
            return false
        missing := true
    }
    return missing
}

LLARS_ScriptBackupUseful(paths, source)
{
    if !LLARS_ScriptBackupSelectionAllowed(paths, source) || LLARS_ScriptBackupFactory(paths, source) != 0
        return false
    changes := LLARS_ScriptBackupChanges(paths.Local, source)
    if !IsObject(changes)
        return false
    defaults := LLARS_ScriptBackupDefaultValues(paths.Root)
    baseline := IsObject(defaults) && defaults.HasKey(paths.Relative) ? defaults[paths.Relative] : {}
    for _, item in changes
    {
        if (Trim(item.Value) = "")
            continue
        section := item.Section, key := item.Key
        StringLower, section, section
        StringLower, key, key
        field := section . Chr(31) . key
        if !baseline.HasKey(field) || !(item.Value == baseline[field])
            return true
    }
    return false
}

; Observation does not replace a configured latest copy. A recognized factory
; copy never triggers an automatic save or creates per-script storage folders.
LLARS_ScriptBackupSaveLocked(paths, promote, explicit := false)
{
    if !LLARS_ScriptBackupValid(paths.Local)
        return false
    DllCall("WritePrivateProfileStringW", "Ptr", 0, "Ptr", 0, "Ptr", 0, "WStr", paths.Local)
    if (!explicit)
    {
        factory := LLARS_ScriptBackupFactory(paths, paths.Local)
        if (factory != 0)
            return factory = 1
    }
    if !FileExist(paths.Latest)
        return LLARS_ScriptBackupCopy(paths.Local, paths.Latest)
    if LLARS_ScriptBackupSame(paths.Local, paths.Latest)
        return true
    ; A default copied by an older version is not preferred over user settings.
    if (!promote && LLARS_ScriptBackupFactory(paths, paths.Latest) = 1)
        promote := true
    if (!promote)
        return LLARS_ScriptBackupArchive(paths, paths.Local)
    if !LLARS_ScriptBackupArchive(paths, paths.Latest)
        return false
    return LLARS_ScriptBackupCopy(paths.Local, paths.Latest, true)
}

LLARS_ScriptBackupCapture(promote := false, scanRoot := "", scanDir := "", explicit := false)
{
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previousCritical%
        return false
    }
    try
    {
        paths := LLARS_ScriptBackupPaths("", false, scanRoot, scanDir)
        if !IsObject(paths) || !LLARS_ScriptBackupValid(paths.Local)
            return false
        if (!explicit)
        {
            DllCall("WritePrivateProfileStringW", "Ptr", 0, "Ptr", 0, "Ptr", 0, "WStr", paths.Local)
            factory := LLARS_ScriptBackupFactory(paths, paths.Local)
            if (factory != 0)
                return factory = 1
        }
        paths := LLARS_ScriptBackupPaths("", true, scanRoot, scanDir)
        return IsObject(paths) && LLARS_ScriptBackupSaveLocked(paths, promote, explicit)
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
    }
}

LLARS_ScriptBackupInitialize()
{
    global LLARS_ScriptBackupPending
    global LLARS_SCRIPT_DIR, LLARS_DISABLE_SCRIPT_CONFIG
    if (LLARS_SCRIPT_DIR = "" || LLARS_DISABLE_SCRIPT_CONFIG || !FileExist(LLARS_SCRIPT_DIR . "\Config.ini"))
        return
    LLARS_ScriptBackupPending := false
    OnExit("LLARS_ScriptBackupOnExit")
    LLARS_ScriptBackupCapture(false)
}

; Coalesce rectangle/timer multi-key edits into a complete snapshot. The normal
; setup completion paths also flush immediately, and clean exits flush pending edits.
LLARS_ScriptBackupQueue(configPath)
{
    global LLARS_ScriptBackupPending, LLARS_SCRIPT_DIR, LLARS_DISABLE_SCRIPT_CONFIG
    if (LLARS_SCRIPT_DIR = "" || LLARS_DISABLE_SCRIPT_CONFIG
        || (configPath != "Config.ini" && configPath != LLARS_SCRIPT_DIR . "\Config.ini"))
        return
    LLARS_ScriptBackupPending := true
    SetTimer, LLARS_ScriptBackupFlush, -350
}

LLARS_ScriptBackupFlush(notify := true)
{
    global LLARS_ScriptBackupPending, LLARS_RUNNING
    static warned := false
    if (!LLARS_ScriptBackupPending)
        return true
    SetTimer, LLARS_ScriptBackupFlush, Off
    if (notify && LLARS_RUNNING)
    {
        SetTimer, LLARS_ScriptBackupFlush, -1000
        return true
    }
    previousCritical := A_IsCritical
    Critical, On
    ok := LLARS_ScriptBackupCapture(true)
    if (ok)
    {
        LLARS_ScriptBackupPending := false
        warned := false
    }
    Critical, %previousCritical%
    if (!ok && notify && !LLARS_RUNNING && !warned)
    {
        warned := true
        MsgBox, 262192, Script Config Backup, Settings were saved in the script folder but the Local AppData copy could not be updated.`n`nOpen Config Settings > Saved Configurations and choose Save current backup to retry.
    }
    return ok
}

LLARS_ScriptBackupOnExit(reason, code)
{
    ; A departing process must never promote a merely observed default file.
    global LLARS_ScriptBackupPending
    if (LLARS_ScriptBackupPending)
        LLARS_ScriptBackupFlush(false)
    else
        LLARS_ScriptBackupCapture(false)
    return 0
}

LLARS_ScriptBackupSelectionAllowed(paths, source)
{
    if (source = paths.Latest)
        return LLARS_ScriptBackupValid(source)
    if (InStr(source, paths.History . "\") != 1)
        return false
    name := SubStr(source, StrLen(paths.History) + 2)
    return LLARS_ScriptBackupHistoryName(name) && LLARS_ScriptBackupValid(source)
}

; The preview and actual restore use the same compatibility decisions.
; Never import obsolete fields, metadata, or incompatible coordinate layouts.
LLARS_ScriptBackupCompare(current, saved)
{
    a := LLARS_ConfigSnapshotReload(current), b := LLARS_ConfigSnapshotReload(saved)
    result := {Rows:[], Changes:[], Kept:0, Unchanged:0}
    if (!a.Valid || !b.Valid)
    {
        LLARS_ConfigInvalidateSnapshot(saved)
        return ""
    }
    for section, keys in a.Sections
    {
        matchedSection := LLARS_ConfigMapKey(b.Sections,section)
        hasSection := matchedSection!=""
        oldKeys := hasSection ? b.Sections[matchedSection] : {}
        type := LLARS_ConfigCapabilitySectionType(current, section)
        oldType := hasSection ? LLARS_ConfigCapabilitySectionType(saved, section) : ""
        typeKey := LLARS_ConfigMapKey(keys,"type"), oldTypeKey := LLARS_ConfigMapKey(oldKeys,"type")
        sameType := hasSection && !(type != oldType || (typeKey!="" && (oldTypeKey="" || keys[typeKey] != oldKeys[oldTypeKey]))
            || (typeKey="" && oldTypeKey!=""))
        sameShape := true
        if (type = "coordinate")
        {
            for _, key in ["x","y","xmin","xmax","ymin","ymax"]
                if ((LLARS_ConfigMapKey(keys,key)!="") != (LLARS_ConfigMapKey(oldKeys,key)!=""))
                    sameShape := false
        }
        for key, value in keys
        {
            matchedKey := LLARS_ConfigMapKey(oldKeys,key)
            exists := matchedKey!=""
            oldValue := exists ? oldKeys[matchedKey] : ""
            if (!exists)
                note := "Current only"
            else if (value == oldValue)
                note := "Unchanged"
            else if (key = "type" || key = "depends" || key = "description" || key = "label")
                note := "Keep metadata"
            else if (!sameType)
                note := "Type differs"
            else if (type = "coordinate" && !sameShape && RegExMatch(key, "i)^(x|y|xmin|xmax|ymin|ymax)$"))
                note := "Layout differs"
            else
                note := "Will restore"
            if (note = "Will restore")
                result.Changes.Push({Section:section, Key:key, Value:oldValue})
            else if (note = "Unchanged")
                result.Unchanged++
            else
                result.Kept++
            result.Rows.Push({Section:section, Key:key, Current:value, Saved:oldValue, HasCurrent:true, HasSaved:exists, Status:note})
        }
    }
    for section, oldKeys in b.Sections
    {
        for key, oldValue in oldKeys
        {
            currentSection := LLARS_ConfigMapKey(a.Sections,section)
            if (currentSection!="" && LLARS_ConfigMapKey(a.Sections[currentSection],key)!="")
                continue
            result.Rows.Push({Section:section, Key:key, Current:"", Saved:oldValue, HasCurrent:false, HasSaved:true, Status:"Saved only"})
            result.Kept++
        }
    }
    LLARS_ConfigInvalidateSnapshot(saved)
    return result
}

LLARS_ScriptBackupChanges(current, saved)
{
    result := LLARS_ScriptBackupCompare(current, saved)
    return IsObject(result) ? result.Changes : ""
}

; Labels are separate from INI contents and keyed by the exact snapshot
; digest, so a named latest copy retains its name when moved into history.
LLARS_ScriptBackupName(paths, source, digest := "")
{
    if !LLARS_ScriptBackupSelectionAllowed(paths, source)
        return ""
    if (digest = "")
        digest := LLARS_ScriptBackupDigest(source)
    if !RegExMatch(digest, "i)^[0-9a-f]{64}$")
        return ""
    file := paths.Current . "\Names.ini"
    if LLARS_StorageReparse(file) || !FileExist(file)
        return ""
    IniRead, value, %file%, Names, %digest%, % A_Space
    return SubStr(value, 1, 1) = "x" ? SubStr(value, 2) : ""
}

LLARS_ScriptBackupSetName(source, digest, name, scanRoot := "", scanDir := "")
{
    name := Trim(name)
    if (StrLen(name) > 80 || RegExMatch(name, "[\x00-\x1F]") || !RegExMatch(digest, "i)^[0-9a-f]{64}$"))
        return false
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previousCritical%
        return false
    }
    stage := ""
    try
    {
        paths := LLARS_ScriptBackupPaths("", true, scanRoot, scanDir)
        if !IsObject(paths) || !LLARS_ScriptBackupSelectionAllowed(paths, source) || LLARS_ScriptBackupDigest(source) != digest
            return false
        file := paths.Current . "\Names.ini"
        if LLARS_StorageReparse(file)
            return false
        stage := LLARS_StorageStageName(file)
        if FileExist(file)
        {
            if !DllCall("CopyFileW", "WStr", file, "WStr", stage, "Int", 1, "Int")
                return false
        }
        else if !LLARS_WriteTextAtomic(stage, "[Names]" . Chr(13) . Chr(10), "UTF-16")
            return false
        encoded := "x" . name
        IniWrite, %encoded%, %stage%, Names, %digest%
        if ErrorLevel
            return false
        IniRead, check, %stage%, Names, %digest%, % A_Space
        if !(check == encoded)
            return false
        return LLARS_StorageReplace(stage, file)
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
    }
}

LLARS_ScriptBackupPreviewValue(value, exists)
{
    return !exists ? "(not present)" : (value == "" ? "(empty)" : value)
}

LLARS_ScriptBackupRestore(source, ByRef changed, ByRef error, expectedSaved, expectedCurrent, scanRoot := "", scanDir := "")
{
    changed := 0, error := ""
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock()
    if (!lock)
    {
        Critical, %previousCritical%
        error := "Configuration storage is busy. Try again."
        return false
    }
    stage := ""
    try
    {
        paths := LLARS_ScriptBackupPaths("", true, scanRoot, scanDir)
        if !IsObject(paths) || !LLARS_ScriptBackupValid(paths.Local) || !LLARS_ScriptBackupSelectionAllowed(paths, source)
        {
            error := "The current or selected saved configuration is unavailable."
            return false
        }
        if (expectedSaved = "" || expectedCurrent = "" || LLARS_ScriptBackupDigest(source) != expectedSaved
            || LLARS_ScriptBackupDigest(paths.Local) != expectedCurrent)
        {
            error := "A configuration changed while you were reviewing it. Refresh and compare the copies again."
            return false
        }
        changes := LLARS_ScriptBackupChanges(paths.Local, source)
        if !IsObject(changes)
        {
            error := "The configuration could not be read."
            return false
        }
        if (!changes.Length())
            return true
        if !LLARS_ScriptBackupArchive(paths, paths.Local)
        {
            error := "The current configuration could not be protected before restoring. No values were changed."
            return false
        }
        stage := LLARS_StorageStageName(paths.Local)
        if !DllCall("CopyFileW", "WStr", paths.Local, "WStr", stage, "Int", 1, "Int")
            return false
        if (LLARS_ScriptBackupDigest(stage) != expectedCurrent || LLARS_ScriptBackupDigest(source) != expectedSaved)
        {
            error := "A configuration changed during preparation. No values were restored."
            return false
        }
        for _, item in changes
        {
            section := LLARS_ConfigResolveCoordinateSection(stage, LLARS_ConfigResolveHotkeySection(stage, LLARS_ConfigResolveBankSection(stage, item.Section)))
            IniWrite, % item.Value, %stage%, %section%, % item.Key
            if ErrorLevel
                return false
            IniRead, actual, %stage%, %section%, % item.Key, __LLARS_BACKUP_MISSING__
            if !(actual == item.Value)
                return false
        }
        if (LLARS_ScriptBackupDigest(paths.Local) != expectedCurrent || LLARS_ScriptBackupDigest(source) != expectedSaved)
        {
            error := "A configuration changed during preparation. No values were restored."
            return false
        }
        if (scanRoot != "" && LLARS_CSDirectoryOpen(paths.Relative))
        {
            error := "A script using this configuration is open. Close it before restoring."
            return false
        }
        if !LLARS_StorageReplace(stage, paths.Local)
            return false
        changed := changes.Length()
        LLARS_ConfigInvalidateSnapshot(paths.Local)
        if !LLARS_ScriptBackupSaveLocked(paths, true, true)
            error := "The restored values were saved locally, but the automatic backup could not be refreshed."
        return true
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageDeleteTemp(stage)
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
    }
}

; Observe registered and existing script folders, including older personal
; scripts that were not added to the current launcher catalog.
LLARS_ScriptBackupScanStart(registry, root)
{
    global LLARS_ScriptBackupScanQueue, LLARS_ScriptBackupScanRoot
    SetTimer, LLARS_ScriptBackupScanNext, Off
    LLARS_ScriptBackupScanQueue := []
    LLARS_ScriptBackupScanRoot := root
    seen := {}
    for _, record in registry.Entries
    {
        if (record.RootDirectory != "Scripts" && record.RootDirectory != "Scripts - Menu Entry Swapper")
            continue
        dir := root . "\" . record.RootDirectory . "\" . record.RelativeDirectory
        LLARS_ScriptBackupScanAdd(dir, seen, LLARS_ScriptBackupScanQueue)
    }
    LLARS_ScriptBackupDiscover(root, seen, LLARS_ScriptBackupScanQueue)
    if (LLARS_ScriptBackupScanQueue.Length())
    {
        OnExit("LLARS_ScriptBackupScanOnExit")
        SetTimer, LLARS_ScriptBackupScanNext, -100
    }
}

LLARS_ScriptBackupScanAdd(dir, ByRef seen, ByRef queue)
{
    if (seen.HasKey(dir) || !FileExist(dir . "\Config.ini") || LLARS_StorageReparse(dir))
        return
    seen[dir] := true
    queue.Push(dir)
}

LLARS_ScriptBackupDiscover(root, ByRef seen, ByRef queue)
{
    folders := [root . "\Scripts", root . "\Scripts - Menu Entry Swapper"]
    while (folders.Length())
    {
        dir := folders.Pop()
        if !InStr(FileExist(dir), "D") || LLARS_StorageReparse(dir)
            continue
        if FileExist(dir . "\Config.ini")
        {
            Loop, Files, % dir . "\*.ahk", F
            {
                LLARS_ScriptBackupScanAdd(dir, seen, queue)
                break
            }
        }
        Loop, Files, % dir . "\*", D
            if !LLARS_StorageReparse(A_LoopFileFullPath)
                folders.Push(A_LoopFileFullPath)
    }
}

LLARS_ScriptBackupScanNext()
{
    global LLARS_ScriptBackupScanQueue, LLARS_ScriptBackupScanRoot, LLARS_CSHwnd, LLARS_RecoveryBusy
    if (!IsObject(LLARS_ScriptBackupScanQueue) || !LLARS_ScriptBackupScanQueue.Length())
        return
    ; Defer competing automatic migration while the configuration browser is open.
    ; Existing backups remain readable and the queue resumes on close.
    if (LLARS_RecoveryBusy || (LLARS_CSHwnd && DllCall("IsWindow","Ptr",LLARS_CSHwnd)))
    {
        SetTimer, LLARS_ScriptBackupScanNext, -500
        return
    }
    previousCritical := A_IsCritical
    Critical, On
    lock := LLARS_StorageLock(100)
    if (!lock)
    {
        SetTimer, LLARS_ScriptBackupScanNext, -250
        Critical, %previousCritical%
        return
    }
    try
    {
        dir := LLARS_ScriptBackupScanQueue.RemoveAt(1)
        LLARS_ScriptBackupCapture(false, LLARS_ScriptBackupScanRoot, dir)
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
    }
    if (LLARS_ScriptBackupScanQueue.Length())
        SetTimer, LLARS_ScriptBackupScanNext, -15
}

; Finish queued observations on a normal Launcher exit so a quick close does
; not leave the user's existing configurations unprotected.
LLARS_ScriptBackupScanOnExit(reason, code)
{
    global LLARS_ScriptBackupScanQueue, LLARS_ScriptBackupScanRoot
    SetTimer, LLARS_ScriptBackupScanNext, Off
    if (reason = "Shutdown" || reason = "Logoff" || reason = "Error")
        return 0
    if (!IsObject(LLARS_ScriptBackupScanQueue) || !LLARS_ScriptBackupScanQueue.Length())
        return 0
    lock := LLARS_StorageLock(250)
    if (!lock)
        return 0
    try
    {
        while (LLARS_ScriptBackupScanQueue.Length())
        {
            dir := LLARS_ScriptBackupScanQueue.RemoveAt(1)
            LLARS_ScriptBackupCapture(false, LLARS_ScriptBackupScanRoot, dir)
        }
    }
    finally
    {
        LLARS_StorageUnlock(lock)
    }
    return 0
}

; Shared, passive Setup validation for both script windows and the Launcher.
; Normalizes an individual section name supplied by config enumeration or callers.
LLARS_NormalizeConfigSectionName(section)
{
	section := Trim(section)
	section := StrReplace(section, Chr(0xFEFF))
	section := StrReplace(section, "[")
	section := StrReplace(section, "]")
	return Trim(section)
}

; Filters disabled sections for status/diagnostics; validation stays in CheckConfigFile().
LLARS_ConfigSectionEnabled(ConfigPath, section)
{
	section := LLARS_NormalizeConfigSectionName(section)
	option := LLARS_ConfigReadFile(ConfigPath, section, "option", "true")
	option := Trim(option)
	StringLower, optionLower, option
	if (optionLower = "false")
		return false

	depends := LLARS_ConfigReadFile(ConfigPath, section, "depends", "ERROR")
	if (depends = "ERROR" || Trim(depends) = "")
		return true

	depends := Trim(depends)
	dependsOption := LLARS_ConfigReadFile(ConfigPath, depends, "option", "true")
	dependsOption := Trim(dependsOption)
	StringLower, dependsOptionLower, dependsOption
	return (dependsOptionLower != "false")
}

; Converts category counters into the four user-facing preflight states.
LLARS_SetupCategoryState(capabilityAvailable, requiredCount, missingCount, invalidCount)
{
	if (!capabilityAvailable || !requiredCount)
		return "Not Required"
	if (invalidCount > 0)
		return "Invalid"
	if (missingCount > 0)
		return "Missing"
	return "Ready"
}

; Stable per-field findings for Check Setup. Aggregated category states remain
; backward compatible for the main status panel and support bundles.
LLARS_SetupRecordIssue(ByRef result, section, category, state, reason)
{
    result.FieldIssues.Push({Section: section, Category: category, State: state, Reason: reason})
}

; Returns true when a value is a complete signed integer or decimal.
LLARS_IsNumericConfigValue(value)
{
	value := Trim(value)
	return RegExMatch(value, "^-?(?:\d+(?:\.\d*)?|\.\d+)$")
}

; Validates the standard AutoHotkey hotkey strings produced by the
; LLARS Hotkey editor, including modifier prefixes and mouse wheel keys.
LLARS_IsValidConfigHotkey(value)
{
	value := Trim(value)
	if (value = "")
		return false

	keyName := value
	StringReplace, keyName, keyName, ~, , All
	StringReplace, keyName, keyName, $, , All
	StringReplace, keyName, keyName, *, , All
	StringReplace, keyName, keyName, <, , All
	StringReplace, keyName, keyName, >, , All
	StringReplace, keyName, keyName, ^, , All
	StringReplace, keyName, keyName, !, , All
	StringReplace, keyName, keyName, +, , All
	StringReplace, keyName, keyName, #, , All
	keyName := Trim(keyName)
	keyName := RegExReplace(keyName, "i)\s+Up$")

	if (keyName = "")
		return false

	if (GetKeyVK(keyName) || GetKeySC(keyName))
		return true

	if keyName in WheelUp,WheelDown,WheelLeft,WheelRight
		return true

	return false
}

; Finds the key used to store a color value inside a color section.
; Supports both section-name keys and named keys such as red=0x5D1616.
LLARS_GetColorKey(file, section)
{
	keys := LLARS_ConfigReadSection(file, section)
	candidateKey := ""
	candidateCount := 0

	Loop, Parse, keys, `n, `r
	{
		line := Trim(A_LoopField)
		if (line = "")
			continue

		equalsPos := InStr(line, "=")
		if (!equalsPos)
			continue

		key := Trim(SubStr(line, 1, equalsPos - 1))
		color := Trim(SubStr(line, equalsPos + 1))
		if (key = "option" || key = "type" || key = "depends" || key = "coordinate" || key = "action")
			continue

		candidateKey := key
		candidateCount++

		if (key = section)
			return key

		if RegExMatch(color, "i)^0x[0-9A-F]{6}$")
			return key
	}

	; A typed color section with exactly one non-metadata key keeps that same key even after its value is reset to blank.
	if (candidateCount = 1)
		return candidateKey

	return section
}

; Additional fields checked by the script's start gate, but not represented by
; the four primary setup categories (for example min/max on an optional hotkey).
LLARS_SetupExtraFields(ByRef result, file, section, configType)
{
    data := LLARS_ConfigReadSection(file, section, "")
    primary := configType="hotkey" ? "hotkey" : (configType="coordinate" ? "x|y|xmin|xmax|ymin|ymax" : (configType="color" ? "" : (configType="timer" ? "min|max" : "")))
    colorKey := configType="color" ? LLARS_GetColorKey(file,section) : ""
    Loop, Parse, data, `n, `r
    {
        pos := InStr(A_LoopField,"=")
        if (!pos)
            continue
        key := Trim(SubStr(A_LoopField,1,pos-1))
        value := Trim(SubStr(A_LoopField,pos+1))
        if (key="type" || key="option" || key="depends" || key=colorKey
            || (primary!="" && RegExMatch(key,"i)^(?:" . primary . ")$")))
            continue
        if (value="")
            LLARS_SetupRecordIssue(result,section,"Script Config","Missing","Set " . key)
    }
    for _, pair in [["min","max"],["minx","maxx"],["miny","maxy"]]
    {
        if (configType="timer" && pair[1]="min")
            continue
        low := LLARS_ConfigReadFile(file,section,pair[1],"__LLARS_RANGE_ABSENT__")
        high := LLARS_ConfigReadFile(file,section,pair[2],"__LLARS_RANGE_ABSENT__")
        if (low="__LLARS_RANGE_ABSENT__" && high="__LLARS_RANGE_ABSENT__")
            continue
        if (low="__LLARS_RANGE_ABSENT__" || high="__LLARS_RANGE_ABSENT__" || Trim(low)="" || Trim(high)="")
            LLARS_SetupRecordIssue(result,section,"Script Config","Missing","Set " . pair[1] . " and " . pair[2])
        else if (!LLARS_IsNumericConfigValue(low) || !LLARS_IsNumericConfigValue(high) || low+0>high+0)
            LLARS_SetupRecordIssue(result,section,"Script Config","Invalid","Check " . pair[1] . " / " . pair[2] . " range")
    }
}

LLARS_BuildSetupPreflightFor(configPath, scriptPath, root, disabledOverride := "", includeInput := false, inputState := "Invalid")
{
	caps := LLARS_ConfigCapabilityScan(configPath, scriptPath, disabledOverride)
	result := {Capabilities: caps, Items: {}, FieldIssues: [], Overall: "Ready", IssueCount: 0, RequiredCount: 0}
	counts := {hotkey: {required: 0, missing: 0, invalid: 0}
		, coordinate: {required: 0, missing: 0, invalid: 0}
		, color: {required: 0, missing: 0, invalid: 0}
		, timer: {required: 0, missing: 0, invalid: 0}}

	if (caps.ConfigExists)
	{
		sections := LLARS_ConfigSectionList(configPath)
		if (sections != "ERROR")
		{
			Loop, Parse, sections, `n, `r
			{
				section := LLARS_NormalizeConfigSectionName(A_LoopField)
				if (section = "" || !LLARS_ConfigSectionUsedByScript(configPath, scriptPath, section))
                    continue
                option := Trim(LLARS_ConfigReadFile(configPath, section, "option", "true"))
                depends := Trim(LLARS_ConfigReadFile(configPath, section, "depends", ""))
                if (option != "true" && option != "false")
                    LLARS_SetupRecordIssue(result, section, "Script Config", "Invalid", "Optional switch must be true or false")
                if (depends != "" && !LLARS_ConfigSectionExistsFile(configPath, depends))
                    LLARS_SetupRecordIssue(result, section, "Script Config", "Invalid", "Dependency section is missing")
                if !LLARS_ConfigSectionEnabled(configPath, section)
                    continue

				configType := LLARS_ConfigCapabilitySectionType(configPath, section)
                LLARS_SetupExtraFields(result, configPath, section, configType)
				if (configType = "")
					continue

				if (configType = "hotkey")
				{
					counts.hotkey.required++
					hotkeyValue := LLARS_ConfigReadFile(configPath, section, "hotkey", "ERROR")
					if (hotkeyValue = "ERROR" || Trim(hotkeyValue) = "")
					{
						counts.hotkey.missing++
						LLARS_SetupRecordIssue(result, section, "Hotkeys", "Missing", "Assign a hotkey")
					}
					else if !LLARS_IsValidConfigHotkey(hotkeyValue)
					{
						counts.hotkey.invalid++
						LLARS_SetupRecordIssue(result, section, "Hotkeys", "Invalid", "Invalid hotkey")
					}
					continue
				}

				if (configType = "coordinate")
				{
					counts.coordinate.required++
					x := LLARS_ConfigReadFile(configPath, section, "x", "ERROR")
					y := LLARS_ConfigReadFile(configPath, section, "y", "ERROR")
					xmin := LLARS_ConfigReadFile(configPath, section, "xmin", "ERROR")
					xmax := LLARS_ConfigReadFile(configPath, section, "xmax", "ERROR")
					ymin := LLARS_ConfigReadFile(configPath, section, "ymin", "ERROR")
					ymax := LLARS_ConfigReadFile(configPath, section, "ymax", "ERROR")
					hasPoint := (x != "ERROR" || y != "ERROR")
					hasRectangle := (xmin != "ERROR" || xmax != "ERROR" || ymin != "ERROR" || ymax != "ERROR")

					if (hasPoint)
					{
						if (x = "ERROR" || y = "ERROR" || Trim(x) = "" || Trim(y) = "")
						{
							counts.coordinate.missing++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Missing", "Set both X and Y")
						}
						else if (!LLARS_IsNumericConfigValue(x) || !LLARS_IsNumericConfigValue(y))
						{
							counts.coordinate.invalid++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Invalid", "Invalid X or Y")
						}
					}
					else if (hasRectangle)
					{
						if (xmin = "ERROR" || xmax = "ERROR" || ymin = "ERROR" || ymax = "ERROR" || Trim(xmin) = "" || Trim(xmax) = "" || Trim(ymin) = "" || Trim(ymax) = "")
						{
							counts.coordinate.missing++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Missing", "Pick top-left, then bottom-right")
						}
						else if (!LLARS_IsNumericConfigValue(xmin) || !LLARS_IsNumericConfigValue(xmax) || !LLARS_IsNumericConfigValue(ymin) || !LLARS_IsNumericConfigValue(ymax) || (xmin + 0) > (xmax + 0) || (ymin + 0) > (ymax + 0))
						{
							counts.coordinate.invalid++
							LLARS_SetupRecordIssue(result, section, "Coordinates", "Invalid", "Check the selected area corners")
						}
					}
					else
					{
						counts.coordinate.missing++
						LLARS_SetupRecordIssue(result, section, "Coordinates", "Missing", "Choose the point or area")
					}
					continue
				}

				if (configType = "color")
				{
					counts.color.required++
					colorKey := LLARS_GetColorKey(configPath, section)
					colorValue := LLARS_ConfigReadFile(configPath, section, colorKey, "ERROR")
					if (colorValue = "ERROR" || Trim(colorValue) = "")
					{
						counts.color.missing++
						LLARS_SetupRecordIssue(result, section, "Colors", "Missing", "Choose a color")
					}
					else if !RegExMatch(Trim(colorValue), "i)^0x[0-9A-F]{6}$")
					{
						counts.color.invalid++
						LLARS_SetupRecordIssue(result, section, "Colors", "Invalid", "Expected 0xRRGGBB")
					}
					continue
				}

				if (configType = "timer")
				{
					counts.timer.required++
					minValue := LLARS_ConfigReadFile(configPath, section, "min", "ERROR")
					maxValue := LLARS_ConfigReadFile(configPath, section, "max", "ERROR")
					if (minValue = "ERROR" || maxValue = "ERROR" || Trim(minValue) = "" || Trim(maxValue) = "")
					{
						counts.timer.missing++
						LLARS_SetupRecordIssue(result, section, "Timer", "Missing", "Set min and max")
					}
					else if (!LLARS_IsNumericConfigValue(minValue) || !LLARS_IsNumericConfigValue(maxValue) || (minValue + 0) > (maxValue + 0))
					{
						counts.timer.invalid++
						LLARS_SetupRecordIssue(result, section, "Timer", "Invalid", "Invalid time range")
					}
				}
			}
		}
	}

	result.Items["Hotkeys"] := {State: LLARS_SetupCategoryState(caps.Hotkeys, counts.hotkey.required, counts.hotkey.missing, counts.hotkey.invalid), Required: counts.hotkey.required, Missing: counts.hotkey.missing, Invalid: counts.hotkey.invalid}
	result.Items["Coordinates"] := {State: LLARS_SetupCategoryState(caps.Coordinates, counts.coordinate.required, counts.coordinate.missing, counts.coordinate.invalid), Required: counts.coordinate.required, Missing: counts.coordinate.missing, Invalid: counts.coordinate.invalid}
	result.Items["Colors"] := {State: LLARS_SetupCategoryState(caps.Colors, counts.color.required, counts.color.missing, counts.color.invalid), Required: counts.color.required, Missing: counts.color.missing, Invalid: counts.color.invalid}
	result.Items["Timer"] := {State: LLARS_SetupCategoryState(caps.Timer, counts.timer.required, counts.timer.missing, counts.timer.invalid), Required: counts.timer.required, Missing: counts.timer.missing, Invalid: counts.timer.invalid}

	if (caps.Disabled)
		scriptConfigState := "Not Required"
	else if FileExist(configPath)
    {
        scriptConfigState := (LLARS_ConfigSectionList(configPath) = "ERROR" || LLARS_ConfigSectionList(configPath) = "") ? "Invalid" : "Ready"
        for _, issue in result.FieldIssues
        {
            if (issue.Category != "Script Config")
                continue
            if (issue.State = "Invalid")
                scriptConfigState := "Invalid"
            else if (issue.State = "Missing" && scriptConfigState != "Invalid")
                scriptConfigState := "Missing"
        }
        if (scriptConfigState = "Invalid" && !result.FieldIssues.Length())
            LLARS_SetupRecordIssue(result, "Config.ini", "Script Config", "Invalid", "No readable configuration sections")
    }
	else
		scriptConfigState := "Missing"
	if (scriptConfigState = "Missing" && !FileExist(configPath))
        LLARS_SetupRecordIssue(result, "Config.ini", "Script Config", "Missing", "Restore or reinstall the script configuration")
	result.Items["Script Config"] := {State: scriptConfigState, Required: caps.RequiresLocalConfig ? 1 : 0, Missing: (scriptConfigState = "Missing") ? 1 : 0, Invalid: (scriptConfigState = "Invalid") ? 1 : 0}

	if (includeInput)
	{
		result.Items["Input Backend"] := {State: inputState, Required: 1, Missing: 0, Invalid: (inputState = "Invalid") ? 1 : 0}
	}

	for _, itemName in ["Hotkeys", "Coordinates", "Colors", "Timer", "Script Config"]
	{
		item := result.Items[itemName]
		result.RequiredCount += item.Required
		if (item.State = "Missing" || item.State = "Invalid")
			result.IssueCount++
	}
	if (includeInput)
	{
		item := result.Items["Input Backend"]
		if (item.State = "Missing" || item.State = "Invalid")
			result.IssueCount++
	}

	if (result.IssueCount > 0)
	{
		result.Overall := "Setup Required"
		for _, item in result.Items
		{
			if (item.State = "Invalid")
			{
				result.Overall := "Invalid Setup"
				break
			}
		}
	}
	return result
}

; A Launcher-side write must not change an INI being used by another AHK
; instance. Hidden main windows include scripts whose normal GUI is hidden.
LLARS_CSDirectoryOpen(relative)
{
    old := A_DetectHiddenWindows
    DetectHiddenWindows, On
    self := DllCall("GetCurrentProcessId", "UInt")
    WinGet, windows, List, ahk_class AutoHotkey
    found := false
    Loop, %windows%
    {
        hwnd := windows%A_Index%
        WinGet, pid, PID, ahk_id %hwnd%
        if (!pid || pid = self)
            continue
        WinGetTitle, title, ahk_id %hwnd%
        if InStr(title, "\" . relative . "\") && RegExMatch(title, "i)\.ahk(?:\s|$)")
        {
            found := true
            break
        }
    }
    DetectHiddenWindows, %old%
    return found
}

