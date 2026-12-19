; Launcher-safe RichEdit formatting helpers.
; The original formatting logic mirrors the script instructions formatter,
; without including its script-only GUI lifecycle or runtime calls.
; Keep this segment synchronized with Core/LLARS_Instructions.ahk.

LLARS_LauncherGuideAppendRich(textHwnd, part, makeBold)
{
    if (part = "")
        return
    VarSetCapacity(charFormat, 92, 0)
    NumPut(92, charFormat, 0, "UInt")
    NumPut(LLARS_ThemeEnabled() ? 0x40000001 : 0x1, charFormat, 4, "UInt")  ; CFM_BOLD and theme text color
    NumPut(makeBold ? 0x1 : 0, charFormat, 8, "UInt")  ; CFE_BOLD
    if (LLARS_ThemeEnabled())
        NumPut(LLARS_ThemeRef(LLARS_Theme().text),charFormat,20,"UInt")
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00B1, "Ptr", -1, "Ptr", -1)
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x0444, "Ptr", 1, "Ptr", &charFormat)
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00C2, "Ptr", 1, "WStr", part)
}

; Emphasize only actionable editor paths and literal [Config Field] labels.
; RichEdit text is appended in segments; positions remain correct after CRLF
; normalization, unlike post-insertion offsets. Do not bold ordinary words.
LLARS_LauncherGuideAppendKeyDetails(textHwnd, line, emphasizeStart := false)
{
    pos := 1
    ; Start is emphasized only in the final numbered action, not in other prose.
    pattern := "i)(Setup[ \t]*>[ \t]*(?:Colors|Coordinates|Hotkeys|Timer)|\[[^\r\n\]]+\]" . (emphasizeStart ? "|(?<=Press )Start\b" : "") . ")"
    while (foundAt := RegExMatch(line, pattern, detail, pos))
    {
        LLARS_LauncherGuideAppendRich(textHwnd, SubStr(line, pos, foundAt - pos), false)
        LLARS_LauncherGuideAppendRich(textHwnd, detail, true)
        pos := foundAt + StrLen(detail)
    }
    LLARS_LauncherGuideAppendRich(textHwnd, SubStr(line, pos), false)
}

LLARS_LauncherGuideFormat(textHwnd, guideText)
{
    if (!textHwnd)
        return
    ; EM_REPLACESEL requires a writable control. Restore read-only afterwards.
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00CF, "Ptr", 0, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x0435, "Ptr", 0, "Ptr", 500000)
    guideText := StrReplace(guideText, "`r`n", "`n")
    guideText := StrReplace(guideText, "`r", "`n")
    lines := StrSplit(guideText, "`n")
    lastStepIndex := 0
    for index, line in lines
        if (RegExMatch(line, "^\d+\."))
            lastStepIndex := index
    for index, line in lines
    {
        ; Bold STEP numbers plus literal [Setting] names and Setup > editor
        ; paths, never arbitrary uppercase acronyms or unmarked prose.
        if (RegExMatch(line, "^\d+\.", stepNumber))
        {
            LLARS_LauncherGuideAppendRich(textHwnd, stepNumber, true)
            LLARS_LauncherGuideAppendKeyDetails(textHwnd, SubStr(line, StrLen(stepNumber) + 1), index = lastStepIndex)
        }
        else
        {
            trimmed := Trim(line, " `t")
            isHeader := (trimmed = "ABOUT THIS SCRIPT" || trimmed = "SETUP INSTRUCTIONS" || trimmed = "BEFORE YOU START" || trimmed = "STEPS TO RUN" || trimmed = "OPTIONAL SETTINGS" || trimmed = "ADDITIONAL SCRIPT NOTES" || trimmed = "DETECTED CONFIGURATION AREAS" || trimmed = "CONFIGURATION FILE")
            ; Standalone ALL-CAPS warnings are intentional; mixed-case lines
            ; and individual acronyms never trigger emphasis.
            warning := RegExMatch(trimmed, "^(?:- )?[A-Z][A-Z0-9 /!?()'.,:&+\-]*$") && RegExMatch(trimmed, "[A-Z]{3,}.*[ A-Z]{4,}") && StrLen(trimmed) >= 16
            if (isHeader || warning)
                LLARS_LauncherGuideAppendRich(textHwnd, line, true)
            else
                LLARS_LauncherGuideAppendKeyDetails(textHwnd, line)
        }
        if (index < lines.Length())
            LLARS_LauncherGuideAppendRich(textHwnd, "`r`n", false)
    }
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00CF, "Ptr", 1, "Ptr", 0)
    ; Clear selection and show the beginning, not the last appended line.
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00B1, "Ptr", 0, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x0115, "Ptr", 6, "Ptr", 0)
}

; Keep Script Info's intentional label hierarchy while reusing the same one
; in-Library RichEdit. Only real metadata field labels are emphasized; the
; author-supplied text, values, and summary content remain unchanged.
LLARS_LauncherInfoFormat(textHwnd, infoText)
{
    if (!textHwnd)
        return
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00CF, "Ptr", 0, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x0435, "Ptr", 0, "Ptr", 500000)
    infoText := StrReplace(infoText, "`r`n", "`n")
    infoText := StrReplace(infoText, "`r", "`n")
    lines := StrSplit(infoText, "`n")
    for index, line in lines
    {
        at := 1
        ; Metadata labels may share a line (Hotkeys / Coordinates, Colors / Timers).
        while (found := RegExMatch(line, "i)(?:^|[ \t]+)(Name|Author|Category|Setup difficulty|Type|Source|Instructions|Variant|Hotkeys|Coordinates|Colors|Timers|Local Config\.ini):", match, at))
        {
            labelOffset := found + StrLen(match) - StrLen(LTrim(match, " `t"))
            LLARS_LauncherGuideAppendRich(textHwnd, SubStr(line, at, labelOffset - at), false)
            LLARS_LauncherGuideAppendRich(textHwnd, LTrim(match, " `t"), true)
            at := found + StrLen(match)
        }
        LLARS_LauncherGuideAppendRich(textHwnd, SubStr(line, at), false)
        if (index < lines.Length())
            LLARS_LauncherGuideAppendRich(textHwnd, "`r`n", false)
    }
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00CF, "Ptr", 1, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x00B1, "Ptr", 0, "Ptr", 0)
    DllCall("SendMessageW", "Ptr", textHwnd, "UInt", 0x0115, "Ptr", 6, "Ptr", 0)
}
