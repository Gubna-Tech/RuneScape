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


; Document readers use the launcher's reading font preference and the owner's
; work area so the footer remains accessible at common display scales.
LLARS_LauncherDocumentLayout()
{
    global LLARSSelectorHwnd
    width := 760, height := 620
    monitor := DllCall("user32\MonitorFromWindow","Ptr",LLARSSelectorHwnd,"UInt",2,"Ptr")
    VarSetCapacity(info,40,0)
    NumPut(40,info,0,"UInt")
    if (monitor && DllCall("user32\GetMonitorInfoW","Ptr",monitor,"Ptr",&info))
    {
        workW := NumGet(info,28,"Int")-NumGet(info,20,"Int")
        workH := NumGet(info,32,"Int")-NumGet(info,24,"Int")
        width := Min(width,Max(480,Floor(workW*96/A_ScreenDPI)-36))
        height := Min(height,Max(320,Floor(workH*96/A_ScreenDPI)-70))
    }
    return {w:width,h:height}
}

LLARS_LauncherDocumentText(source,view)
{
    text := StrReplace(StrReplace(source,"`r`n","`n"),"`r","`n")
    if (view="license")
        ; The bundled license has fixed-width line wraps. Use normal paragraph
        ; wrapping in the read-only reader without changing the installed file.
        text := RegExReplace(text,"(?<!\n)\n(?!\n|$)"," ")
    return text
}

LLARS_LauncherDocumentFormat(hwnd,text,view,bodySize)
{
    if (!hwnd)
        return
    theme := LLARS_Theme()
    headings := ["How It Started","The Early Years - 2023 to 2025","LLARS v2 - Building a Framework"
        ,"Making It Easier to Create Scripts","The LLARS Launcher - v2.4","Why I've Kept Working on It"]
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xB,"Ptr",0,"Ptr",0)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xCF,"Ptr",0,"Ptr",0)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x435,"Ptr",0,"Ptr",500000)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x443,"Ptr",0,"Ptr",LLARS_ThemeRef(theme.panel))
    lines := StrSplit(text,"`n")
    for i,line in lines
    {
        heading := false
        if (view="history")
            for _,title in headings
                if (line=title)
                    heading := true
        copyright := view="license" && InStr(line,"Copyright (c) ")=1
        signature := view="history" && line="- Gubna"
        size := i=1 ? bodySize+6 : heading ? bodySize+2 : bodySize
        color := heading || copyright || signature ? theme.accent : theme.text
        part := line . (i<lines.Length() ? "`r`n" : "")
        LLARS_LauncherDocumentAppend(hwnd,part,size,color,i=1 || heading || copyright || signature)
    }
    ; Give the reading area inner padding without an edit-box border.
    VarSetCapacity(rect,16,0)
    if DllCall("user32\GetClientRect","Ptr",hwnd,"Ptr",&rect)
    {
        pad := Round(10*A_ScreenDPI/96)
        NumPut(pad,rect,0,"Int"), NumPut(pad,rect,4,"Int")
        NumPut(Max(pad+1,NumGet(rect,8,"Int")-pad),rect,8,"Int")
        NumPut(Max(pad+1,NumGet(rect,12,"Int")-pad),rect,12,"Int")
        DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xB3,"Ptr",0,"Ptr",&rect)
    }
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xCF,"Ptr",1,"Ptr",0)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xB1,"Ptr",0,"Ptr",0)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x115,"Ptr",6,"Ptr",0)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xB,"Ptr",1,"Ptr",0)
    DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",1)
}

LLARS_LauncherDocumentAppend(hwnd,part,points,rgb,bold)
{
    if (part="")
        return
    VarSetCapacity(cf,92,0)
    NumPut(92,cf,0,"UInt"), NumPut(0xE0000001,cf,4,"UInt")
    NumPut(bold ? 1 : 0,cf,8,"UInt"), NumPut(points*20,cf,12,"Int")
    NumPut(LLARS_ThemeRef(rgb),cf,20,"UInt")
    StrPut("Segoe UI",&cf+26,32,"UTF-16")
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xB1,"Ptr",-1,"Ptr",-1)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x444,"Ptr",1,"Ptr",&cf)
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xC2,"Ptr",0,"WStr",part)
}
