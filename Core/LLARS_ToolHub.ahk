; LLARS Tools & Apps: explicit local launch links to non-AHK files and applications.
; Entries are stored per Windows user, outside the official script catalog.
; Registering never installs, modifies, downloads or executes third-party files.
; Eligible files are copied to the personal library for recovery.

LLARS_ToolsDataPath()
{
    root := LLARS_StorageRoot()
    return root = "" ? "" : root . "\Tools & Apps.ini"
}

; Tools & Apps can register any existing non-AHK file. The Windows file
; association (or a dedicated interpreter below) determines how it opens.
; Creator and managed .ahk scripts continue to use Add a Script instead.
LLARS_ToolsExtension(path)
{
    SplitPath, path,,, ext
    StringLower, ext, ext
    return ext
}

LLARS_ToolsValidPath(path)
{
    path := Trim(path)
    if !RegExMatch(path, "i)^(?:[A-Z]:\\|\\\\)")
        return false
    ext := LLARS_ToolsExtension(path)
    if (ext = "ahk" || ext = "ahk2" || ext = "")
        return false
    attrs := FileExist(path)
    return (attrs != "" && !InStr(attrs, "D"))
}

; Deliberate launch only. Interpreter-specific file types must use their
; normal installed runtimes; PowerShell execution policy is never bypassed.
; All other non-AHK file types use their normal Windows file association.
LLARS_ToolsLaunchCommand(path)
{
    ext := LLARS_ToolsExtension(path)
    quoted := Chr(34) . path . Chr(34)
    if (ext = "py")
        return "py.exe -3 " . quoted
    if (ext = "pyw")
        return "pyw.exe -3 " . quoted
    if (ext = "ps1")
        return "powershell.exe -NoProfile -File " . quoted
    if (ext = "jar")
        return "java.exe -jar " . quoted
    if (ext = "msi")
        return "msiexec.exe /i " . quoted
    return quoted
}

; Encode line breaks without permitting multiline INI fields. Existing entries that
; predate notes decode as empty strings, without rewriting or losing their paths.
LLARS_ToolsEncodeText(value)
{
    value := StrReplace(value, "%", "%25")
    value := StrReplace(value, "`r", "")
    return StrReplace(value, "`n", "%0A")
}

LLARS_ToolsDecodeText(value)
{
    value := StrReplace(value, "%0A", "`r`n")
    return StrReplace(value, "%25", "%")
}

LLARS_ToolsRead(ini)
{
    items := []
    if (ini = "" || LLARS_StorageReparse(ini))
        return ""
    if !FileExist(ini)
        return items
    IniRead, count, %ini%, Tools, Count, invalid
    if (!RegExMatch(count, "^\d+$") || count > 100)
        return ""
    Loop, %count%
    {
        section := "Tool" . A_Index
        IniRead, name, %ini%, %section%, Name, %A_Space%
        IniRead, target, %ini%, %section%, Path, %A_Space%
        IniRead, previous, %ini%, %section%, PreviousPath, %A_Space%
        IniRead, description, %ini%, %section%, Description, %A_Space%
        IniRead, instructions, %ini%, %section%, Instructions, %A_Space%
        if (Trim(name) = "" || Trim(target) = "")
            return ""
        items.Push({Name:name, Path:target, PreviousPath:(previous = A_Space ? "" : previous), Description:LLARS_ToolsDecodeText(description = A_Space ? "" : description), Instructions:LLARS_ToolsDecodeText(instructions = A_Space ? "" : instructions)})
    }
    return items
}

LLARS_ToolsLoad()
{
    global LLARSTools, LLARSToolsLoaded
    LLARSToolsLoaded := LLARS_ToolsRead(LLARS_ToolsDataPath())
    LLARSTools := []
    if IsObject(LLARSToolsLoaded)
        for _,item in LLARSToolsLoaded
            LLARSTools.Push(item.Clone())
    return IsObject(LLARSToolsLoaded)
}

LLARS_ToolsSame(a,b)
{
    for _,field in ["Name","Path","PreviousPath","Description","Instructions"]
        if !(a[field] == b[field])
            return false
    return true
}

LLARS_ToolsSameList(a,b)
{
    if (!IsObject(a) || !IsObject(b) || a.Length() != b.Length())
        return false
    for i,item in a
        if !LLARS_ToolsSame(item,b[i])
            return false
    return true
}

LLARS_ToolsSave(items)
{
    global LLARSToolsLoaded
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
        ini := LLARS_ToolsDataPath()
        if !LLARS_ToolsSameList(LLARSToolsLoaded, LLARS_ToolsRead(ini))
            return false
        if !LLARS_ToolsCommit(items,ini)
            return false
        LLARSToolsLoaded := LLARS_ToolsRead(ini)
        LLARS_PersonalQueue(A_ScriptDir)
        return true
    }
    finally
    {
        LLARS_StorageUnlock(lock)
        Critical, %previousCritical%
    }
}

LLARS_ToolsCommit(items,ini)
{
    if (ini = "" || items.Length() > 100 || LLARS_StorageReparse(ini))
        return false
    temp := LLARS_StorageStageName(ini)
    try
    {
        if !LLARS_WriteTextAtomic(temp,"[Tools]" . Chr(13) . Chr(10),"UTF-16")
            return false
        IniWrite, % items.Length(), %temp%, Tools, Count
        if ErrorLevel
            return false
        for index, item in items
        {
            section := "Tool" . index
            description := LLARS_ToolsEncodeText(item.HasKey("Description") ? item.Description : "")
            instructions := LLARS_ToolsEncodeText(item.HasKey("Instructions") ? item.Instructions : "")
            for _, field in [["Name",item.Name],["Path",item.Path],["PreviousPath",item.PreviousPath],["Description",description],["Instructions",instructions]]
            {
                IniWrite, % field[2], %temp%, %section%, % field[1]
                if ErrorLevel
                    return false
            }
        }
        DllCall("WritePrivateProfileStringW","Ptr",0,"Ptr",0,"Ptr",0,"WStr",temp)
        verified := LLARS_ToolsRead(temp), normalized := []
        for _,item in items
        {
            row := item.Clone()
            row.Description := LLARS_ToolsDecodeText(LLARS_ToolsEncodeText(row.Description))
            row.Instructions := LLARS_ToolsDecodeText(LLARS_ToolsEncodeText(row.Instructions))
            normalized.Push(row)
        }
        if !LLARS_ToolsSameList(normalized,verified)
            return false
        return LLARS_StorageReplace(temp,ini)
    }
    catch e
    {
        return false
    }
    finally
    {
        LLARS_StorageDeleteTemp(temp)
    }
}

LLARS_ToolsMigrate(root)
{
    old := root . "\User Files\Tools & Apps.ini"
    if !FileExist(old)
        return true
    if (LLARS_StorageReparse(root . "\User Files") || LLARS_StorageReparse(old))
        return false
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
        ini := LLARS_ToolsDataPath()
        current := LLARS_ToolsRead(ini), legacy := LLARS_ToolsRead(old)
        if (!IsObject(current) || !IsObject(legacy))
            return false
        for _,item in legacy
        {
            base := item.Name, candidate := item.Clone(), suffix := 1
            Loop
            {
                found := false
                for _,active in current
                    if LLARS_ToolsNamesEqual(active.Name,candidate.Name)
                    {
                        found := true
                        break
                    }
                if (!found)
                {
                    current.Push(candidate)
                    break
                }
                if LLARS_ToolsSame(active,candidate)
                    break
                suffix++
                label := " (" . suffix . ")"
                candidate.Name := SubStr(base,1,80-StrLen(label)) . label
            }
        }
        if !LLARS_ToolsCommit(current,ini)
            return false
        archiveDir := LLARS_StorageRoot() . "\Migrated Tools"
        if !LLARS_StorageEnsureDirectory(archiveDir) || LLARS_StorageReparse(archiveDir)
            return false
        archive := archiveDir . "\Tools & Apps-" . A_NowUTC . "-" . DllCall("GetCurrentProcessId","UInt") . "-" . A_TickCount . ".ini"
        return LLARS_StorageMoveLegacy(old,archive,archive . ".conflict")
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

LLARS_ToolsNameValid(name)
{
    return (name != "" && StrLen(name) <= 80 && !RegExMatch(name, "[\r\n\|\[\]]"))
}

LLARS_ToolsNamesEqual(leftName, rightName)
{
    StringLower, leftLower, leftName
    StringLower, rightLower, rightName
    return (leftLower == rightLower)
}

LLARS_ToolsShow(mode := "Browse", pick := 0)
{
    global LLARSToolsWindow, LLARSToolsMode, LLARSTools, LLARSToolsSelectedIndex
    global LLARSToolsPendingPath, LLARSToolsNewName, LLARSToolsNewPath
    global LLARSToolsSelect
    global LLARSToolsAddHwnd, LLARSToolsSaveHwnd
    global LLARSToolsCloseHwnd, LLARSToolsRemoveHwnd
    global LLARSToolsDescription, LLARSToolsInstructions
    if (mode != "Browse" && mode != "Add" && mode != "Edit")
        mode := "Browse"
    if (mode = "Browse")
    {
        ; My Tools is the embedded Launcher library page, never a new GUI.
        Gui, ToolsHub:Destroy
        LLARSToolsWindow := 0
        LLARS_HubToolsOpen(pick)
        return
    }
    if (LLARSToolsWindow && WinExist("ahk_id " . LLARSToolsWindow))
    {
        if (LLARSToolsMode = mode && pick = 0)
        {
            WinActivate, % "ahk_id " . LLARSToolsWindow
            return
        }
        Gui, ToolsHub:Destroy
        LLARSToolsWindow := 0
    }
    LLARSToolsMode := mode
    if !LLARS_ToolsLoad()
    {
        MsgBox, 48, LLARS - Tools & Apps, The Local AppData tool registry could not be read. Existing registrations were kept. Close other LLARS windows and check the registry or restore a backup before adding or editing tools.
        return
    }
    LLARSToolsSelectedIndex := 0
    LLARSToolsPendingPath := ""
    title := (mode = "Add") ? "ADD A TOOL" : "EDIT TOOLS"
    windowHeight := (mode = "Add") ? 704 : 755
    Gui, ToolsHub:New, +Owner1 +OwnDialogs +AlwaysOnTop +LabelToolsHubGui +HwndLLARSToolsWindow, LLARS - Tools & Apps
    Gui, ToolsHub:Margin, 0, 0
    LLARS_VisualPrepare("ToolsHub")
    Gui, ToolsHub:Color, % LLARS_ThemeWindow("F2F6FA"), % LLARS_ThemeWindow("FFFFFF",true)
    LLARS_VisualModalHeader("ToolsHub", 720, title)
    LLARS_VisualCard("ToolsHub", 14, 86, 692, windowHeight - 100)
    Gui, ToolsHub:Font, % LLARS_ThemeFont("s12 Bold c152039"), Segoe UI
    heading := (mode = "Add") ? "Add an existing application" : "Choose an application to edit"
    Gui, ToolsHub:Add, Text, x30 y105 w650 h29 BackgroundTrans, %heading%
    Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c40546A"), Segoe UI
    intro := (mode = "Add") ? "Select a non-AHK program, shortcut or file (including Python scripts). LLARS saves its location and protects eligible local files without running them." : "Change its name or select a newer file. Your original program is never changed. Scripts need their installed runtime or file association."
    Gui, ToolsHub:Add, Text, x30 y143 w655 h44 BackgroundTrans +Wrap, %intro%
    if (mode = "Add")
    {
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y197 w160 h24 BackgroundTrans, Display name
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x195 y191 w495 h34 vLLARSToolsNewName
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y255 w160 h24 BackgroundTrans, Program / file
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x195 y249 w345 h34 ReadOnly vLLARSToolsNewPath
        Gui, ToolsHub:Add, Button, x550 y249 w140 h34 gToolsHubBrowse, Browse Files
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y293 w650 h23 BackgroundTrans, What does this tool do? (optional)
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x30 y316 w660 h65 +Wrap vLLARSToolsDescription
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y392 w650 h23 BackgroundTrans, Setup and usage instructions (optional)
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x30 y417 w660 h145 +Wrap +VScroll vLLARSToolsInstructions
        Gui, ToolsHub:Add, Text, x30 y574 w660 h40 +Wrap BackgroundTrans, LLARS saves a link only. It will not install or run the file now. Use My Tools to read these notes and launch it when ready.
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Button, x30 y626 w315 h42 gToolsHubRegister +HwndLLARSToolsAddHwnd, Add Tool
        Gui, ToolsHub:Add, Button, x365 y626 w325 h42 gToolsHubClose +HwndLLARSToolsCloseHwnd, Close
        LLARS_VisualRegisterButton(LLARSToolsAddHwnd, "Add Tool", true)
        LLARS_VisualRegisterButton(LLARSToolsCloseHwnd, "Close", true)
    }
    else
    {
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y194 w154 h25 BackgroundTrans, Registered tool
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, DropDownList, x192 y188 w498 r8 vLLARSToolsSelect gToolsHubChoose, Choose an application
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y249 w150 h24 BackgroundTrans, Display name
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x192 y242 w498 h34 vLLARSToolsNewName
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y310 w150 h24 BackgroundTrans, Program / file
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x192 y303 w352 h34 ReadOnly vLLARSToolsNewPath
        Gui, ToolsHub:Add, Button, x552 y303 w138 h34 gToolsHubBrowse, Change Version
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y350 w650 h23 BackgroundTrans, Overview / description
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x30 y371 w660 h58 +Wrap vLLARSToolsDescription
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Text, x30 y444 w650 h23 BackgroundTrans, Setup and usage instructions
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Norm c24324A"), Segoe UI
        Gui, ToolsHub:Add, Edit, x30 y465 w660 h140 +Wrap +VScroll vLLARSToolsInstructions
        Gui, ToolsHub:Font, % LLARS_ThemeFont("s10 Bold c152039"), Segoe UI
        Gui, ToolsHub:Add, Button, x30 y617 w315 h40 gToolsHubFolder, Open Folder
        Gui, ToolsHub:Add, Button, x365 y617 w325 h40 gToolsHubRemove +HwndLLARSToolsRemoveHwnd, Remove Shortcut
        LLARS_VisualRegisterButton(LLARSToolsRemoveHwnd, "Remove Shortcut", true)
        Gui, ToolsHub:Add, Button, x30 y679 w315 h42 gToolsHubSave +HwndLLARSToolsSaveHwnd, Save Changes
        Gui, ToolsHub:Add, Button, x365 y679 w325 h42 gToolsHubClose +HwndLLARSToolsCloseHwnd, Close
        LLARS_VisualRegisterButton(LLARSToolsSaveHwnd, "Save Changes", true)
        LLARS_VisualRegisterButton(LLARSToolsCloseHwnd, "Close", true)
        opts := "|Choose an application"
        for index, tool in LLARSTools
            opts .= "|" . index . ". " . tool.Name
        GuiControl, ToolsHub:, LLARSToolsSelect, %opts%
        LLARSToolsSelectedIndex := (pick >= 1 && pick <= LLARSTools.Length()) ? pick : (LLARSTools.Length() ? 1 : 0)
        GuiControl, ToolsHub:Choose, LLARSToolsSelect, % LLARSToolsSelectedIndex + 1
    }
    LLARS_ToolsShowSelected()
    Gui, ToolsHub:Show, % "w720 h" . windowHeight . " Center", % "LLARS - " . title
    LLARS_VisualFinish("ToolsHub")
    LLARS_VisualPaintReady(LLARSToolsWindow)
}

LLARS_ToolsShowSelected()
{
    global LLARSToolsMode, LLARSTools, LLARSToolsSelectedIndex, LLARSToolsPendingPath
    if (LLARSToolsMode != "Edit")
        return
    if (LLARSToolsSelectedIndex < 1 || LLARSToolsSelectedIndex > LLARSTools.Length())
    {
        GuiControl, ToolsHub:, LLARSToolsNewName,
        GuiControl, ToolsHub:, LLARSToolsNewPath,
        GuiControl, ToolsHub:, LLARSToolsDescription,
        GuiControl, ToolsHub:, LLARSToolsInstructions,
        LLARSToolsPendingPath := ""
        return
    }
    tool := LLARSTools[LLARSToolsSelectedIndex]
    LLARSToolsPendingPath := tool.Path
    GuiControl, ToolsHub:, LLARSToolsNewName, % tool.Name
    GuiControl, ToolsHub:, LLARSToolsNewPath, % tool.Path
    GuiControl, ToolsHub:, LLARSToolsDescription, % tool.Description
    GuiControl, ToolsHub:, LLARSToolsInstructions, % tool.Instructions
}

LLARS_ToolsCurrent()
{
    global LLARSTools, LLARSToolsSelectedIndex
    return (LLARSToolsSelectedIndex >= 1 && LLARSToolsSelectedIndex <= LLARSTools.Length()) ? LLARSTools[LLARSToolsSelectedIndex] : ""
}

LLARS_ToolsPickFile()
{
    Gui, ToolsHub:+OwnDialogs
    FileSelectFile, chosen, 3,, Choose a non-AHK tool or file, All files (*.*)
    if ErrorLevel
        return ""
    if !LLARS_ToolsValidPath(chosen)
    {
        MsgBox, 0x40030, LLARS Tools & Apps, Choose an existing non-AHK file. Add AutoHotkey scripts using Add a Script.
        return ""
    }
    return chosen
}

LLARS_ToolsSelectRow(index)
{
    global LLARSTools, LLARSToolsSelectedIndex, LLARSToolsMode
    if (index < 1 || index > LLARSTools.Length())
        LLARSToolsSelectedIndex := 0
    else
        LLARSToolsSelectedIndex := index
    LLARS_ToolsShowSelected()
}

ToolsHubChoose:
if (LLARSToolsMode = "Edit")
{
    GuiControlGet, selected, ToolsHub:, LLARSToolsSelect
    if RegExMatch(selected, "^(\d+)\.", match)
        LLARS_ToolsSelectRow(match1 + 0)
    else
        LLARS_ToolsSelectRow(0)
}
return

ToolsHubBrowse:
file := LLARS_ToolsPickFile()
if (file = "")
    return
LLARSToolsPendingPath := file
GuiControl, ToolsHub:, LLARSToolsNewPath, %file%
if (LLARSToolsMode = "Add")
{
    GuiControlGet, display, ToolsHub:, LLARSToolsNewName
    if (Trim(display) = "")
    {
        SplitPath, file, filename,,, basename
        GuiControl, ToolsHub:, LLARSToolsNewName, %basename%
    }
}
return

ToolsHubRegister:
if (LLARSToolsMode != "Add")
    return
GuiControlGet, name, ToolsHub:, LLARSToolsNewName
name := Trim(name)
if !LLARS_ToolsNameValid(name)
{
    MsgBox, 0x40030, LLARS Tools & Apps, Enter a short name without brackets or vertical bars.
    return
}
if !LLARS_ToolsValidPath(LLARSToolsPendingPath)
{
    MsgBox, 0x40030, LLARS Tools & Apps, Choose an existing non-AHK file first.
    return
}
for _, tool in LLARSTools
    if LLARS_ToolsNamesEqual(tool.Name, name)
    {
        MsgBox, 0x40030, LLARS Tools & Apps, That name is registered already. Use Edit Tools to change its version or name.
        return
    }
newList := []
for _, tool in LLARSTools
    newList.Push(tool)
GuiControlGet, description, ToolsHub:, LLARSToolsDescription
GuiControlGet, instructions, ToolsHub:, LLARSToolsInstructions
newList.Push({Name:name, Path:LLARSToolsPendingPath, PreviousPath:"", Description:SubStr(description, 1, 3000), Instructions:SubStr(instructions, 1, 12000)})
if !LLARS_ToolsSave(newList)
{
    MsgBox, 0x40010, LLARS Tools & Apps, Could not save the app shortcut. Reopen My Tools to refresh any changes from another LLARS window; check Local AppData permissions.
    return
}
LLARS_ToolsShow("Browse", newList.Length())
return

ToolsHubSave:
if (LLARSToolsMode != "Edit")
    return
original := LLARS_ToolsCurrent()
if !IsObject(original)
    return
GuiControlGet, name, ToolsHub:, LLARSToolsNewName
name := Trim(name)
if !LLARS_ToolsNameValid(name)
{
    MsgBox, 0x40030, LLARS Tools & Apps, Enter a valid display name.
    return
}
if !LLARS_ToolsValidPath(LLARSToolsPendingPath)
{
    MsgBox, 0x40030, LLARS Tools & Apps, Choose an existing non-AHK file before saving.
    return
}
for idx, tool in LLARSTools
    if (idx != LLARSToolsSelectedIndex && LLARS_ToolsNamesEqual(tool.Name, name))
    {
        MsgBox, 0x40030, LLARS Tools & Apps, Another application already uses that name.
        return
    }
GuiControlGet, description, ToolsHub:, LLARSToolsDescription
GuiControlGet, instructions, ToolsHub:, LLARSToolsInstructions
if (name == original.Name && LLARSToolsPendingPath = original.Path && description = original.Description && instructions = original.Instructions)
{
    LLARS_ToolsShow("Browse", LLARSToolsSelectedIndex)
    return
}
if (LLARSToolsPendingPath != original.Path)
{
    message := "Change the launcher shortcut for " . original.Name . "?`n`nOld path:`n" . original.Path . "`n`nNew path:`n" . LLARSToolsPendingPath . "`n`nThis does not install or delete any programs."
    MsgBox, 0x40024, LLARS Tools & Apps, %message%
    IfMsgBox, No
        return
}
newList := []
for idx, tool in LLARSTools
{
    if (idx = LLARSToolsSelectedIndex)
        newList.Push({Name:name, Path:LLARSToolsPendingPath, PreviousPath:(LLARSToolsPendingPath = original.Path ? original.PreviousPath : original.Path), Description:SubStr(description, 1, 3000), Instructions:SubStr(instructions, 1, 12000)})
    else
        newList.Push(tool)
}
if !LLARS_ToolsSave(newList)
{
    MsgBox, 0x40010, LLARS Tools & Apps, Could not save the changes. The previous registration is unchanged.
    return
}
LLARS_ToolsShow("Browse", LLARSToolsSelectedIndex)
return

LLARS_ToolsLaunchSelected(index)
{
    global LLARSTools
    LLARS_ToolsLoad()
    if (index < 1 || index > LLARSTools.Length())
        return false
    tool := LLARSTools[index]
    toolPath := tool.Path, saved := ""
    if !LLARS_ToolsValidPath(toolPath)
    {
        saved := LLARS_PersonalToolCopy(toolPath, true)
        if (saved = "")
        {
            MsgBox, 0x40030, LLARS Tools & Apps, Original file missing and no verified saved copy is available. Use Edit Tools to choose its new location.
            return false
        }
        MsgBox, 0x40024, LLARS - Saved tool file, % "The original file is missing. Open its verified Local AppData copy instead?`n`n" . saved . "`n`nOnly the selected file is saved. Programs may require additional files or installed runtimes."
        IfMsgBox, No
            return false
        toolPath := saved
    }
    SplitPath, toolPath,, folder
    extension := LLARS_ToolsExtension(toolPath)
    if (extension = "msi")
    {
        MsgBox, 0x40024, LLARS Tools & Apps, % "This is a Windows installer, not a normal application. Start its interactive installation now?`n`n" . toolPath
        IfMsgBox, No
            return false
    }
    if (saved != "")
    {
        if (LLARS_PersonalToolCopy(tool.Path, true) != saved || !LLARS_ToolsValidPath(saved))
        {
            MsgBox, 0x40030, LLARS Tools & Apps, The saved file changed or became unavailable. Select the tool again.
            return false
        }
    }
    launchPath := LLARS_ToolsLaunchCommand(toolPath)
    Run, %launchPath%, %folder%, UseErrorLevel
    if ErrorLevel
    {
        MsgBox, 0x40010, LLARS Tools & Apps, Could not open the selected file. Check the interpreter or Windows file association.
        return false
    }
    return true
}

LLARS_ToolsOpenFolder(index)
{
    global LLARSTools
    LLARS_ToolsLoad()
    if (index < 1 || index > LLARSTools.Length())
        return false
    toolPath := LLARSTools[index].Path
    SplitPath, toolPath,, folder
    if FileExist(folder)
    {
        Run, %folder%
        return true
    }
    saved := LLARS_PersonalToolCopy(toolPath)
    if (saved != "")
    {
        SplitPath, saved,, savedFolder
        Run, %savedFolder%
        return true
    }
    MsgBox, 0x40030, LLARS Tools & Apps, The registered application's folder is missing.
    return false
}

ToolsHubFolder:
LLARS_ToolsOpenFolder(LLARSToolsSelectedIndex)
return

ToolsHubRemove:
if (LLARSToolsMode != "Edit")
    return
tool := LLARS_ToolsCurrent()
if !IsObject(tool)
    return
MsgBox, 0x40024, Remove Tool Shortcut, % "Remove '" . tool.Name . "' from LLARS?`n`nThe program and its files will NOT be deleted."
IfMsgBox, No
    return
newList := []
for index, item in LLARSTools
    if (index != LLARSToolsSelectedIndex)
        newList.Push(item)
if !LLARS_ToolsSave(newList)
{
    MsgBox, 0x40010, LLARS Tools & Apps, Could not save the updated tool list. Reopen My Tools and try again.
    return
}
LLARS_ToolsShow("Browse")
return

ToolsHubClose:
ToolsHubGuiClose:
ToolsHubGuiEscape:
Gui, ToolsHub:Destroy
LLARSToolsWindow := 0
LLARSToolsMode := ""
return
