
LLARS_WorkspaceSharedValid(shared)
{
    if (!IsObject(shared) || !IsObject(shared.Hotkeys) || shared.Hotkeys.Length()!=5 || !IsObject(LLARS_MotionDecode(shared.Motion,problem)) || !RegExMatch(shared.Motion,"^(\d{1,3},){14}\d{1,3}$"))
        return false
    seen := {}
    for _,key in shared.Hotkeys
    {
        canonical := LLARS_CSLower(Trim(key))
        if (!LLARS_LauncherHotkeysValid(key) || seen.HasKey(canonical))
            return false
        seen[canonical] := true
    }
    return true
}

LLARS_WorkspaceSharedCapture(ByRef digest)
{
    path := LLARS_PreferencesFile(), digest := LLARS_ScriptBackupDigest(path)
    if (digest="")
        return ""
    motion := LLARS_MotionRead(path,problem)
    if (problem!="")
        return ""
    label := LLARS_ConfigReadFile(path,"NaturalClick","MovementProfile","Active settings")
    if (StrLen(label)>80 || RegExMatch(label,"[\x00-\x1F]"))
        label := "Active settings"
    shared := {Motion:LLARS_MotionEncode(motion),Name:label,Hotkeys:[]}
    for _,section in LLARS_LauncherHotkeysSections()
        shared.Hotkeys.Push(LLARS_ConfigReadFile(path,section,"hotkey",""))
    return LLARS_WorkspaceSharedValid(shared) && LLARS_ScriptBackupDigest(path)=digest ? shared : ""
}

LLARS_WorkspaceSharedQuiet()
{
    old := A_DetectHiddenWindows
    DetectHiddenWindows, On
    WinGet, windows, List, ahk_class AutoHotkey
    self := DllCall("GetCurrentProcessId","UInt"), quiet := true
    Loop, %windows%
    {
        hwnd := windows%A_Index%
        WinGet, pid, PID, ahk_id %hwnd%
        WinGetTitle, title, ahk_id %hwnd%
        if (pid && pid!=self && RegExMatch(title,"i)\(?:LLARS Launcher\.ahk|Scripts(?: - Menu Entry Swapper)?\.*\.ahk)(?:\s|$)"))
        {
            quiet := false
            break
        }
    }
    DetectHiddenWindows, %old%
    return quiet
}

LLARS_WorkspaceSharedReview(profile)
{
    global LLARS_WSSharedHwnd, LLARS_WSSharedDraft
    if !IsObject(profile) || !LLARS_WorkspaceSharedValid(profile.Shared)
        return
    active := LLARS_WorkspaceSharedCapture(digest)
    if !IsObject(active)
    {
        MsgBox, 262192, Shared settings, Current global shortcuts or movement values could not be read. Review them in Settings first.
        return
    }
    LLARS_WSSharedDraft := {Profile:profile,Active:active,Digest:digest}
    Gui, WorkspaceShared:New, +OwnerCSWorkspace +OwnDialogs +AlwaysOnTop +HwndLLARS_WSSharedHwnd, LLARS - Shared Workspace Settings
    LLARS_VisualPrepare("WorkspaceShared")
    LLARS_VisualModalHeader("WorkspaceShared",830,"Shared Workspace Settings")
    Gui, WorkspaceShared:Font, % LLARS_ThemeFont("s12 Bold"), Segoe UI
    Gui, WorkspaceShared:Add, Text, x16 y86 w798 h28 BackgroundTrans, % profile.Name
    Gui, WorkspaceShared:Font, % LLARS_ThemeFont("s10 Norm"), Segoe UI
    Gui, WorkspaceShared:Add, Text, x16 y116 w798 h43 +Wrap BackgroundTrans, Compare the current global shortcuts and movement values with this workspace. Other shared preferences and all script-local INIs remain unchanged.
    Gui, WorkspaceShared:Add, ListView, x16 y168 w798 h392 -Multi NoSortHdr, Setting|Current|Saved in workspace
    Gui, WorkspaceShared:Default
    for i,section in LLARS_LauncherHotkeysSections()
        LV_Add("",section,active.Hotkeys[i],profile.Shared.Hotkeys[i])
    a := LLARS_MotionDecode(active.Motion,problem), b := LLARS_MotionDecode(profile.Shared.Motion,problem)
    for _,field in LLARS_MotionFields()
        LV_Add("",field.title . " (" . LLARS_MotionUnit(field) . ")",a[field.key],b[field.key])
    LV_ModifyCol(1,380), LV_ModifyCol(2,190), LV_ModifyCol(3,205)
    Gui, WorkspaceShared:Add, Text, x16 y571 w798 h46 +Wrap BackgroundTrans, Apply only after closing other LLARS scripts. A separate workspace containing the previous shared values is saved first so you can return to them.
    Gui, WorkspaceShared:Font, % LLARS_ThemeFont("s10 Bold"), Segoe UI
    Gui, WorkspaceShared:Add, Button, x16 y629 w390 h39 gWorkspaceSharedApply, Apply shared settings
    Gui, WorkspaceShared:Add, Button, x424 y629 w390 h39 gWorkspaceSharedClose Default, Back
    Gui, CSWorkspace:+Disabled
    Gui, WorkspaceShared:Show, w830 h684 Center
    LLARS_VisualFinish("WorkspaceShared")
}

CSProfileCaptureShared:
profile := LLARS_CSWorkspaceSelected()
if !IsObject(profile)
    return
shared := LLARS_WorkspaceSharedCapture(digest)
if !IsObject(shared)
{
    MsgBox, 262192, Workspace Profiles, Current movement or shortcut settings could not be validated. Review Global Hotkeys and Movement Studio first.
    return
}
MsgBox, 262180, Workspace Profiles, Save the current five global shortcuts and applied Movement Studio values in this workspace? No active settings will change.
IfMsgBox, No
    return
profile.Shared := shared
if !LLARS_CSWorkspaceSave(profile,A_ScriptDir,profile.Digest)
    MsgBox, 262192, Workspace Profiles, Workspace changed or could not be saved.
LLARS_CSWorkspaceRefresh()
return

CSProfileReviewShared:
LLARS_WorkspaceSharedReview(LLARS_CSWorkspaceSelected())
return

CSProfileRemoveShared:
profile := LLARS_CSWorkspaceSelected()
if !IsObject(profile) || !IsObject(profile.Shared)
    return
MsgBox, 262180, Workspace Profiles, Remove the shared snapshot from this workspace? Active preferences remain unchanged.
IfMsgBox, No
    return
profile.Delete("Shared")
if !LLARS_CSWorkspaceSave(profile,A_ScriptDir,profile.Digest)
    MsgBox, 262192, Workspace Profiles, Workspace changed or could not be saved.
LLARS_CSWorkspaceRefresh()
return

WorkspaceSharedApply:
draft := LLARS_WSSharedDraft
if !IsObject(draft) || !LLARS_WorkspaceSharedQuiet()
{
    MsgBox, 262192, Shared settings, Close all other LLARS scripts and Launchers first.
    return
}
if (LLARS_ScriptBackupDigest(LLARS_CSWorkspacePath(draft.Profile.ID))!=draft.Profile.Digest || LLARS_ScriptBackupDigest(LLARS_PreferencesFile())!=draft.Digest)
{
    MsgBox, 262192, Shared settings, The workspace or active preferences changed. Close and review again.
    return
}
MsgBox, 262180, Shared settings, Apply the reviewed global shortcuts and Movement Studio values? New script windows use these values. A separate recovery workspace will preserve the current settings.
IfMsgBox, No
    return
FormatTime, stamp,, yyyy-MM-dd HH-mm-ss
recovery := {ID:LLARS_CSWorkspaceID(),Name:"Before shared apply - " . stamp,Description:"Previous shared shortcuts and applied movement values.",Created:A_NowUTC,Configs:{},Shared:draft.Active}
if !LLARS_CSWorkspaceSave(recovery,A_ScriptDir)
{
    MsgBox, 262192, Shared settings, Could not save the recovery workspace. No active settings changed.
    return
}
saved := draft.Profile.Shared
changes := []
for i,section in LLARS_LauncherHotkeysSections()
    changes.Push({Section:section,Key:"hotkey",Value:saved.Hotkeys[i]})
name := saved.Name
if (name="LLARS Original" && saved.Motion!=LLARS_MotionOriginal())
    name := "Active settings"
else if (name!="LLARS Original")
{
    named := LLARS_MotionDecode(LLARS_ConfigReadFile(LLARS_PreferencesFile(),"NaturalClick Profiles",name,""),problem)
    if (!IsObject(named) || LLARS_MotionEncode(named)!=saved.Motion)
        name := "Active settings"
}
changes.Push({Section:"NaturalClick",Key:"Movement",Value:saved.Motion},{Section:"NaturalClick",Key:"MovementProfile",Value:name})
if (!LLARS_WorkspaceSharedQuiet() || !LLARS_WorkspaceSharedValid(saved) || !LLARS_PreferencesCommit(changes,error,draft.Digest))
    MsgBox, 262192, Shared settings, % error!="" ? error : "Could not apply reviewed preferences. The recovery workspace remains available."
else
    MsgBox, 262208, Shared settings, Saved. The previous shared values are in a new Before shared apply workspace. Reopen any script to use the new settings.
Gosub, WorkspaceSharedClose
return

WorkspaceSharedGuiClose:
WorkspaceSharedGuiEscape:
WorkspaceSharedClose:
Gui, WorkspaceShared:Destroy
LLARS_WSSharedHwnd := 0, LLARS_WSSharedDraft := ""
Gui, CSWorkspace:-Disabled
LLARS_CSWorkspaceRefresh()
if LLARS_CSWorkspaceHwnd
    WinActivate, % "ahk_id " . LLARS_CSWorkspaceHwnd
return
