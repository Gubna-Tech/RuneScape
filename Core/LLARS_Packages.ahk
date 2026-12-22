; LLARS portable package integration for Script Launcher.
; Packaged scripts are data until a user explicitly chooses Open Script.
LLARS_PackageShareable(record)
{
     ; Bundled entries have no Author property. Creator records may intentionally
    ; start with an empty author; the export dialog asks for one before publishing.
    return IsObject(record) && record.HasKey("Author")
}

; Preview uses the SAME PowerShell content builder as final ZIP export. The
; fingerprint covers the edited creator details, guide, assets, config policy,
; and exact sanitized file contents. No code is executed during this review.
LLARS_PackagePreviewFiles(record, includeSettings, ByRef fingerprint, ByRef error)
{
    fingerprint := ""
    error := ""
    metadata := LLARS_PackageTemp("preview_metadata") . ".ini"
    result := LLARS_PackageTemp("preview_result") . ".ini"
    if !LLARS_PackageWriteMetadata(record, metadata)
    {
        error := "Could not stage the script metadata for review."
        return ""
    }
    source := LLARS_PackageSourceFolder(record)
    guide := LLARS_PackageGuidePath(record)
    args := "-Root """ . A_ScriptDir . """ -Source """ . source . """ -Metadata """ . metadata . """"
    if (guide != "")
        args .= " -Guide """ . guide . """"
    if includeSettings
        args .= " -IncludeSettings"
    ok := LLARS_PackageRun("Preview", error, args, result)
    FileDelete, %metadata%
    if !ok
    {
        FileDelete, %result%
        return ""
    }
    fingerprint := LLARS_ConfigReadFile(result, "Review", "Fingerprint", "")
    count := LLARS_ConfigReadFile(result, "Review", "Count", "0")
    bytes := LLARS_ConfigReadFile(result, "Review", "TotalBytes", "0")
    if (!RegExMatch(fingerprint, "i)^[0-9a-f]{64}$") || count < 1)
    {
        error := "The package file review was incomplete."
        FileDelete, %result%
        return ""
    }
    review := "EXACT PROPOSED ZIP CONTENTS (after filtering and settings policy)`r`n"
    review .= "Source: " . source . "`r`n"
    review .= "Settings: " . (includeSettings ? "INCLUDED - contains personal configuration" : "CLEAN - known configuration fields cleared") . "`r`n"
    review .= "File count: " . count . " | Uncompressed bytes: " . bytes . "`r`n`r`n"
    Loop, %count%
        review .= LLARS_ConfigReadFile(result, "Review", "File" . A_Index, "[missing]") . "`r`n"
    FileDelete, %result%
    review .= "`r`nManifest: LLARS-Package.json (added on export)`r`n"
    review .= "Guide: " . (guide != "" ? guide : "No Instructions.txt detected; add one before sharing") . "`r`n`r`n"
    review .= "IMPORTANT: Config.ini sanitization is limited. Other source files, creator project files, images, notes, and assets can contain personal information. Manually review every file before distributing a package.`r`n"
    return review
}

LLARS_PackageSourceFolder(record)
{
    return A_ScriptDir . "\" . record.RootDirectory . "\" . record.RelativeDirectory
}

LLARS_PackageGuidePath(record)
{
    if !IsObject(record)
        return ""
    localGuide := LLARS_PackageSourceFolder(record) . "\Instructions.txt"
    if FileExist(localGuide)
        return localGuide
    central := A_ScriptDir . "\Documentation\Script Instructions\" . record.RootDirectory . "\" . record.RelativeDirectory . "\" . RegExReplace(record.FileName, "i)\.ahk$", ".txt")
    return FileExist(central) ? central : ""
}

LLARS_PackageGuideText(record)
{
    path := LLARS_PackageGuidePath(record)
    if (path != "")
    {
        FileRead, content, %path%
        if (!ErrorLevel && Trim(content) != "")
            return content
    }
    return "No script-specific guide is available yet. Open the script and use Setup to configure its required Hotkeys, Coordinates, Colors and Timers. Confirm your in-game position and settings before pressing Start."
}

LLARS_PackageDescribe(record)
{
    if !IsObject(record)
        return "Choose a script to see its setup and sharing details."
    caps := LLARS_SelectorCapabilities(record)
    result := "Setup difficulty: " . record.Difficulty . "`r`n"
    if (record.ScriptFamily = "Menu Entry Swapper")
        result .= "Variant: Menu Entry Swapper (MES)`r`n"
    result .= "Hotkeys: " . (caps.Hotkeys ? "Used" : "Not used") . "  |  Coordinates: " . (caps.Coordinates ? "Used" : "Not used") . "`r`n"
    result .= "Colors: " . (caps.Colors ? "Used" : "Not used") . "  |  Timers: " . (caps.Timer ? "Used" : "Not used") . "`r`n"
    result .= "Local Config.ini: " . (caps.ConfigExists ? "Present" : "Not found") . "`r`n`r`n"
    result .= "These are detected options, not a claim that your script is ready. Open Script to use LLARS's existing Setup editors and checks."
    return result
}

LLARS_PackageRun(action, ByRef error, args, resultFile)
{
    error := ""
    helper := A_ScriptDir . "\Core\LLARS_Package.ps1"
    if !FileExist(helper)
    {
        error := "The LLARS package helper is missing. Re-extract the complete LLARS folder."
        return false
    }
    powershell := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
    if !FileExist(powershell)
    {
        error := "Windows PowerShell 5.1 is needed to read and create ZIP packages."
        return false
    }
    command := """" . powershell . """ -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File """ . helper . """ -Action " . action . " " . args . " -Result """ . resultFile . """"
    RunWait, %command%,, Hide UseErrorLevel
    exitCode := ErrorLevel
    status := LLARS_ConfigReadFile(resultFile, "Result", "Status", "ERROR")
    message := LLARS_ConfigReadFile(resultFile, "Result", "Message", "Package helper could not complete this operation.")
    if (exitCode != 0 || status != "OK")
    {
        error := message
        return false
    }
    return true
}

LLARS_PackageTemp(prefix)
{
    return A_Temp . "\LLARS_" . prefix . "_" . DllCall("GetCurrentProcessId", "UInt") . "_" . A_TickCount
}

LLARS_PackageWriteMetadata(record, path)
{
    id := record.HasKey("PackageId") ? record.PackageId : ""
    if (id = "")
        id := "llars-" . SubStr(RegExReplace(record.RootDirectory . "-" . record.RelativeDirectory . "-" . record.FileName, "[^A-Za-z0-9_-]", "-"), 1, 85)
    version := (record.HasKey("Version") && record.Version != "") ? record.Version : "1.0.0"
    author := Trim(record.Author)
    value := "[Package]`r`nId=" . id . "`r`nName=" . record.Name . "`r`n"
    value .= "Author=" . author . "`r`nCategory=" . record.Category . "`r`nVersion=" . version . "`r`n"
    value .= "Difficulty=" . record.Difficulty . "`r`nFamily=" . record.ScriptFamily . "`r`nEntry=" . record.FileName . "`r`n"
    value .= "Description=" . LLARS_CreatorDescriptionEncode(record.Description) . "`r`n"
    file := FileOpen(path, "w", "UTF-16")
    if !IsObject(file)
        return false
    file.Write(value)
    file.Close()
    return true
}

LLARS_PackageExport(record, dest, includeSettings, expectedDigest, ByRef error)
{
    error := ""
    if !LLARS_PackageShareable(record)
    {
        error := "Export is available for Creator and imported scripts. Bundled LLARS scripts are left unchanged."
        return false
    }
    source := LLARS_PackageSourceFolder(record)
    metadata := LLARS_PackageTemp("export_metadata") . ".ini"
    result := LLARS_PackageTemp("export_result") . ".ini"
    if !LLARS_PackageWriteMetadata(record, metadata)
    {
        error := "Could not stage script metadata."
        return false
    }
    guide := LLARS_PackageGuidePath(record)
    args := "-Root """ . A_ScriptDir . """ -Source """ . source . """ -Metadata """ . metadata . """ -Archive """ . dest . """"
    args .= " -ExpectedDigest " . expectedDigest
    if (guide != "")
        args .= " -Guide """ . guide . """"
    if includeSettings
        args .= " -IncludeSettings"
    ok := LLARS_PackageRun("Export", error, args, result)
    FileDelete, %metadata%
    FileDelete, %result%
    return ok
}

LLARS_PackageReadField(path, name)
{
    return LLARS_ConfigReadFile(path, "Package", name, "")
}

LLARS_PackageSafeFolder(name)
{
    value := RegExReplace(Trim(name), "[\/:*?""<>|\x00-\x1F]", "-")
    value := RegExReplace(value, "^[. ]+|[. ]+$", "")
    value := SubStr(value, 1, 65)
    if (!LLARS_ImportFolderNameValid(value))
        value := "Shared Script"
    return value
}

; Inspect ZIP and content hashes before asking for installation permission.
; No imported script is run, and existing installed folders are never overwritten.
LLARS_PackageImport(root, archive, ByRef installedName, ByRef error, skipConsent := false)
{
    installedName := ""
    error := ""
    inspected := LLARS_PackageTemp("inspect") . ".ini"
    args := "-Archive """ . archive . """"
    if !LLARS_PackageRun("Inspect", error, args, inspected)
    {
        FileDelete, %inspected%
        return false
    }
    name := LLARS_PackageReadField(inspected, "name")
    author := LLARS_PackageReadField(inspected, "author")
    category := LLARS_PackageReadField(inspected, "category")
    difficulty := LLARS_PackageReadField(inspected, "difficulty")
    family := LLARS_PackageReadField(inspected, "family")
    version := LLARS_PackageReadField(inspected, "version")
    packageId := LLARS_PackageReadField(inspected, "id")
    scriptFile := LLARS_PackageReadField(inspected, "entry")
    settings := LLARS_PackageReadField(inspected, "settings")
    fileCount := LLARS_PackageReadField(inspected, "count")
    description := LLARS_CreatorDescriptionDecode(LLARS_PackageReadField(inspected, "description"))
    FileDelete, %inspected%
    if !LLARS_ImportMetadata(name, difficulty, description, category, error)
        return false
    if !LLARS_ImportNameAvailable(name)
    {
        error := "A script named '" . name . "' already exists. Nothing was overwritten."
        return false
    }
    if (family != "Normal" && family != "Menu Entry Swapper")
    {
        error := "Unsupported package family."
        return false
    }
    folderName := LLARS_PackageSafeFolder(name)
    rootName := (family = "Normal") ? "Scripts" : "Scripts - Menu Entry Swapper"
    managedRoot := root . "\" . rootName . "\Custom\Imported"
    dest := managedRoot . "\" . folderName
    if FileExist(dest)
    {
        error := "An imported folder named '" . folderName . "' already exists. Nothing was overwritten."
        return false
    }
    consent := "Script: " . name . "`nAuthor: " . author . "`nType: " . family
    consent .= "`nCategory: " . category . "`nFiles: " . fileCount . "`nSettings: " . settings . "`n`n" . description
    consent .= "`n`nImport copies these files but does not run code. Scripts can perform actions when opened. Review the author and source before launching. Continue?"
    Gui, 1:Default
    Gui, +OwnDialogs
    if !skipConsent
    {
        MsgBox, 0x40024, Import LLARS Package, %consent%
        IfMsgBox, No
            return false
    }
    if !LLARS_ImportSafePath(root)
    {
        error := "Unsafe LLARS root path."
        return false
    }
    FileCreateDir, %managedRoot%
    if (ErrorLevel || !LLARS_ImportSafePath(managedRoot))
    {
        error := "Cannot safely create the package import folder."
        return false
    }
    stage := managedRoot . "\.__package_" . DllCall("GetCurrentProcessId", "UInt") . "_" . A_TickCount
    extractResult := LLARS_PackageTemp("extract") . ".ini"
    args := "-Archive """ . archive . """ -Destination """ . stage . """"
    ok := LLARS_PackageRun("Extract", error, args, extractResult)
    FileDelete, %extractResult%
    if !ok
        return false
    if !FileExist(stage . "\" . scriptFile)
    {
        FileRemoveDir, %stage%, 1
        error := "The extracted entry point is missing."
        return false
    }
    record := {Name:name, InfoTitle:name, Difficulty:difficulty, Description:description
        , RelativeDirectory:"Custom\Imported\" . folderName, FileName:scriptFile, Category:category
        , RootDirectory:rootName, ScriptFamily:family, Author:author, Origin:"Package"
        , Version:version, PackageId:packageId}
    if !LLARS_CreatorRegistryValid(record, error)
    {
        FileRemoveDir, %stage%, 1
        return false
    }
    items := LLARS_CreatorRegistryRead(root, error)
    if (error != "")
    {
        FileRemoveDir, %stage%, 1
        return false
    }
    for _, old in items
    {
        if (old.Name = name || (old.RootDirectory . "\" . old.RelativeDirectory . "\" . old.FileName) = (record.RootDirectory . "\" . record.RelativeDirectory . "\" . record.FileName))
        {
            FileRemoveDir, %stage%, 1
            error := "An existing registry entry conflicts with the package."
            return false
        }
    }
    FileMoveDir, %stage%, %dest%
    if ErrorLevel
    {
        FileRemoveDir, %stage%, 1
        error := "Could not move the extracted files into the import folder."
        return false
    }
    items.Push(record)
    if !LLARS_CreatorRegistryWrite(root, items, error)
    {
        FileRemoveDir, %dest%, 1
        return false
    }
    confirmed := LLARS_CreatorRegistryRead(root, verifyError)
    if (verifyError != "" || confirmed.Length() != items.Length() || confirmed[confirmed.Length()].Name != name)
    {
        items.Pop()
        if LLARS_CreatorRegistryWrite(root, items, rollbackError)
        {
            FileRemoveDir, %dest%, 1
            error := "Package registry verification failed; installation rolled back."
        }
        else
            error := "Package registry verification failed; please preserve the installed folder for recovery. " . rollbackError
        return false
    }
    installedName := name
    return true
}

; A first-class, single-or-multiple personal script sharing dialog.
; Official LLARS scripts are never available for export from this list.
LLARS_ShareLibraryShow()
{
    global LLARS_SelectorRegistry, LLARSShareList, LLARSShareIncludeSettings
    global LLARSShareHwnd, LLARSShareReviewRecords, LLARSShareReviewSettings
    LLARSShareReviewRecords := []
    LLARSShareReviewSettings := 0
    Gui, ShareReview:Destroy
    Gui, ShareLibrary:Destroy
    Gui, ShareLibrary:New, +Owner1 +OwnDialogs +ToolWindow +HwndLLARSShareHwnd, Share Scripts
    Gui, ShareLibrary:Margin, 0, 0
    LLARS_VisualPrepare("ShareLibrary")
    Gui, ShareLibrary:Color, % LLARS_ThemeWindow("FFFFFF"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualModalHeader("ShareLibrary", 654, "SHARE SCRIPTS")
    Gui, ShareLibrary:Font, % LLARS_ThemeFont("s14 Bold c15253E"), Segoe UI
    Gui, ShareLibrary:Add, Text, x22 y94 w610 h33 Center BackgroundTrans, Select Scripts to Share
    Gui, ShareLibrary:Font, % LLARS_ThemeFont("s10 Norm c253952"), Segoe UI
    Gui, ShareLibrary:Add, Text, x22 y135 w610 h53 Center +Wrap, Choose one script or several to send to another LLARS user. Every script retains its instructions, metadata and included assets. Official LLARS scripts are excluded.
    Gui, ShareLibrary:Font, % LLARS_ThemeFont("s10 Norm c152039"), Segoe UI
    Gui, ShareLibrary:Add, ListView, x22 y199 w610 h306 Grid Checked -Multi vLLARSShareList, Script Name|Type|Author
    Gui, ShareLibrary:ListView, LLARSShareList
    count := 0
    for _, record in LLARS_SelectorRegistry.Entries
    {
        if !LLARS_PackageShareable(record)
            continue
        variant := record.ScriptFamily = "Menu Entry Swapper" ? "MES" : "Normal"
        author := Trim(record.Author) = "" ? "Unknown creator" : record.Author
        LV_Add("", record.Name, variant, author)
        count++
    }
    LV_ModifyCol(1, 315)
    LV_ModifyCol(2, 92)
    LV_ModifyCol(3, 175)
    Gui, ShareLibrary:Add, Button, x22 y514 w130 h32 gShareLibrarySelectAll, Select All
    Gui, ShareLibrary:Add, Button, x164 y514 w130 h32 gShareLibrarySelectNone, Clear Selection
    Gui, ShareLibrary:Add, Text, x306 y517 w325 h25 +0x200, % count . " personal script(s) available"
    Gui, ShareLibrary:Add, Checkbox, x22 y557 w610 h24 vLLARSShareIncludeSettings, Include configured settings (not recommended)
    Gui, ShareLibrary:Add, Text, x22 y587 w610 h46 +Wrap, Review Files is required before export. Config.ini fields are sanitized by default, but review all source and assets for private information.
    Gui, ShareLibrary:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
    Gui, ShareLibrary:Add, Button, x22 y638 w184 h40 gShareLibraryReview, Review Files
    Gui, ShareLibrary:Add, Button, x222 y638 w184 h40 gShareLibraryExport, Export Selected...
    Gui, ShareLibrary:Add, Button, x422 y638 w210 h40 gShareLibraryCancel, Close
    Gui, ShareLibrary:Show, w654 h699 Center, Share Scripts
    LLARS_VisualFinish("ShareLibrary")
}

LLARS_ShareLibrarySelected()
{
    records := []
    Gui, ShareLibrary:ListView, LLARSShareList
    row := 0
    while (row := LV_GetNext(row, "Checked"))
    {
        LV_GetText(name, row, 1)
        record := LLARS_SelectorGetRecord(name)
        if LLARS_PackageShareable(record)
            records.Push(record)
    }
    return records
}

LLARS_ShareRecordForExport(record)
{
    copy := {}
    for field, value in record
        copy[field] := value
    if (Trim(copy.Author) = "")
        copy.Author := "Unknown creator"
    if (!copy.HasKey("Version") || copy.Version = "")
        copy.Version := "1.0.0" ; Hidden format compatibility, never user-entered.
    return copy
}

LLARS_ShareReviewMatches(records, includeSettings)
{
    global LLARSShareReviewRecords, LLARSShareReviewSettings
    if (!IsObject(LLARSShareReviewRecords) || records.Length() != LLARSShareReviewRecords.Length())
        return false
    if (includeSettings != LLARSShareReviewSettings)
        return false
    for i, item in records
    {
        if (item.Name != LLARSShareReviewRecords[i].Name)
            return false
        if !RegExMatch(LLARSShareReviewRecords[i].Digest, "i)^[0-9a-f]{64}$")
            return false
    }
    return true
}

LLARS_ShareLibraryExportRecords(records, settings, reviewed, dest, ByRef error)
{
    error := ""
    if (records.Length() = 1)
        return LLARS_PackageExport(LLARS_ShareRecordForExport(records[1]), dest, settings, reviewed[1].Digest, error)
    if (records.Length() > 50)
    {
        error := "A library ZIP can contain at most 50 personal scripts. Choose a smaller group."
        return false
    }
    stage := LLARS_PackageTemp("library_export")
    if FileExist(stage)
    {
        error := "Temporary export path is already in use."
        return false
    }
    FileCreateDir, %stage%
    if ErrorLevel
    {
        error := "Could not create a temporary export directory."
        return false
    }
    try
    {
        for i, item in records
        {
            copy := LLARS_ShareRecordForExport(item)
            filename := Format("{1:04d}", i) . ".llars-script.zip"
            child := stage . "\" . filename
            if !LLARS_PackageExport(copy, child, settings, reviewed[i].Digest, error)
                return false
        }
        result := LLARS_PackageTemp("library_create") . ".ini"
        ok := LLARS_LibraryBundleRun("Create", dest, stage, "", result, error)
        FileDelete, %result%
        return ok
    }
    finally
        FileRemoveDir, %stage%, 1
}

; Library files contain only separately hash-verified LLARS Script ZIPs.
LLARS_LibraryBundleRun(action, archive, source, destination, result, ByRef error)
{
    error := ""
    helper := A_ScriptDir . "\Core\LLARS_LibraryBundle.ps1"
    powershell := A_WinDir . "\System32\WindowsPowerShell\v1.0\powershell.exe"
    if (!FileExist(helper) || !FileExist(powershell))
    {
        error := "The Windows library bundle helper is missing. Extract the full LLARS package."
        return false
    }
    args := " -Action " . action . " -Archive """ . archive . """ -Result """ . result . """"
    if (source != "")
        args .= " -Source """ . source . """"
    if (destination != "")
        args .= " -Destination """ . destination . """"
    command := """" . powershell . """ -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File """ . helper . """" . args
    RunWait, %command%,, Hide UseErrorLevel
    exitCode := ErrorLevel
    status := LLARS_ConfigReadFile(result, "Result", "Status", "ERROR")
    message := LLARS_ConfigReadFile(result, "Result", "Message", "Library bundle helper failed.")
    if (exitCode != 0 || status != "OK")
    {
        error := message
        return false
    }
    return true
}

; Do not execute user scripts while importing. Validate all children and their
; identities before consent. Roll back the new managed entries on partial error.
LLARS_PackageImportLibrary(root, archive, ByRef installedNames, ByRef error)
{
    installedNames := []
    error := ""
    stage := LLARS_PackageTemp("library_import")
    result := LLARS_PackageTemp("library_extract") . ".ini"
    if FileExist(stage)
    {
        error := "Temporary library import path already exists."
        return false
    }
    if !LLARS_LibraryBundleRun("Extract", archive, "", stage, result, error)
    {
        FileDelete, %result%
        return false
    }
    count := LLARS_ConfigReadFile(result, "Library", "Count", "0") + 0
    FileDelete, %result%
    try
    {
        if (count < 1 || count > 50)
        {
            error := "Invalid library script count."
            return false
        }
        planned := []
        seen := {}
        summary := "This library contains " . count . " personal scripts:`n`n"
        Loop, %count%
        {
            path := stage . "\" . Format("{1:04d}", A_Index) . ".llars-script.zip"
            info := LLARS_PackageTemp("library_child") . "_" . A_Index . ".ini"
            args := "-Archive """ . path . """"
            ok := LLARS_PackageRun("Inspect", error, args, info)
            if !ok
            {
                FileDelete, %info%
                error := "A contained script package is invalid: " . error
                return false
            }
            name := LLARS_PackageReadField(info, "name")
            family := LLARS_PackageReadField(info, "family")
            difficulty := LLARS_PackageReadField(info, "difficulty")
            category := LLARS_PackageReadField(info, "category")
            description := LLARS_CreatorDescriptionDecode(LLARS_PackageReadField(info, "description"))
            FileDelete, %info%
            if !LLARS_ImportMetadata(name, difficulty, description, category, error)
                return false
            if (family != "Normal" && family != "Menu Entry Swapper")
            {
                error := "Unsupported script type in library."
                return false
            }
            if !LLARS_ImportNameAvailable(name)
            {
                error := "A script called '" . name . "' is already installed. Nothing has been imported."
                return false
            }
            folder := LLARS_PackageSafeFolder(name)
            rootName := family = "Normal" ? "Scripts" : "Scripts - Menu Entry Swapper"
            if FileExist(root . "\" . rootName . "\Custom\Imported\" . folder)
            {
                error := "An imported script folder already exists for '" . name . "'. Nothing has been imported."
                return false
            }
            normalized := name . "|" . rootName . "|" . folder
            for _, earlier in planned
            {
                if (earlier.Name = name || (earlier.Root = rootName && earlier.Folder = folder))
                {
                    error := "The library contains two conflicting script identities. Nothing has been imported."
                    return false
                }
            }
            planned.Push({Name:name, Root:rootName, Folder:folder, Path:path})
            summary .= A_Index . ". " . name . " (" . family . ")`n"
        }
        summary .= "`nImport all scripts? Existing scripts will not be overwritten. Import does not run any script. Review the authors, source code and setup guides before running them."
        Gui, 1:Default
        Gui, +OwnDialogs
        MsgBox, 0x40024, Import Shared Library, %summary%
        IfMsgBox, No
            return false
        for _, item in planned
        {
            if !LLARS_PackageImport(root, item.Path, imported, importError, true)
            {
                error := "Import stopped at '" . item.Name . "': " . importError
                ; Undo any new registry entries before removing their folders.
                rollbackIssues := ""
                Loop, % installedNames.Length()
                {
                    oldName := installedNames[A_Index]
                    records := LLARS_CreatorRegistryRead(root, readError)
                    for _, rec in records
                    {
                        if (rec.Name = oldName && LLARS_ImportIsManaged(rec))
                        {
                            if LLARS_ImportUnregister(root, rec, undoError)
                            {
                                folder := LLARS_PackageSourceFolder(rec)
                                FileRemoveDir, %folder%, 1
                                if ErrorLevel
                                    rollbackIssues .= " Unable to delete '" . folder . "'."
                            }
                            else
                                rollbackIssues .= " Failed to unregister '" . oldName . "'."
                            break
                        }
                    }
                }
                if (rollbackIssues != "")
                    error .= " Manual cleanup may be required:" . rollbackIssues
                installedNames := []
                return false
            }
            installedNames.Push(imported)
        }
        return true
    }
    finally
        FileRemoveDir, %stage%, 1
}
