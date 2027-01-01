; LLARS interface palettes. All color values here are RGB, never target colors.
LLARS_ThemePresets()
{
    static presets := {Classic:{id:"Classic",surface:"F3F6FB",panel:"FFFFFF",text:"24324A",muted:"526783",accent:"08734E",button:"FFFFFF",buttonText:"24324A"}
        , Midnight:{id:"Midnight",surface:"101827",panel:"1B2738",text:"F1F5FA",muted:"B4C4D8",accent:"77D7C5",button:"2B3A50",buttonText:"F1F5FA"}
        , Evergreen:{id:"Evergreen",surface:"10201B",panel:"1C3028",text:"EEF6EF",muted:"B9CEBE",accent:"A9E0A3",button:"314A3D",buttonText:"F1F7F0"}
        , Sand:{id:"Sand",surface:"EEE7DC",panel:"FFF9F0",text:"302820",muted:"65564A",accent:"216A61",button:"E4D7C6",buttonText:"302820"}
        , Candy:{id:"Candy",surface:"FBE2F0",panel:"FFF4FA",text:"44122F",muted:"75264F",accent:"A60061",button:"F8BCE1",buttonText:"5A1240"}
        , Rainbow:{id:"Rainbow",surface:"E8E2FB",panel:"EDF9FF",text:"292347",muted:"245C58",accent:"78358E",button:"FFE4A0",buttonText:"493211"}
        , Ocean:{id:"Ocean",surface:"DDEDF8",panel:"F3FBFF",text:"17344E",muted:"355B75",accent:"075D97",button:"C8E5F6",buttonText:"17344E"}
        , Lavender:{id:"Lavender",surface:"211B37",panel:"302747",text:"F5F0FF",muted:"CFC0E9",accent:"D6ACFF",button:"493761",buttonText:"F5F0FF"}
        , Sunset:{id:"Sunset",surface:"FCE6D7",panel:"FFF5E9",text:"482820",muted:"744439",accent:"9C3521",button:"FAD0B3",buttonText:"502C20"}
        , Eclipse:{id:"Eclipse",surface:"0B0B0D",panel:"19191D",text:"FFFFFF",muted:"D4D4DB",accent:"FFE45D",button:"303038",buttonText:"FFFFFF"}}
    return presets
}
LLARS_ThemePresetChoices()
{
    ; Keep the picker tied to the validated registry. Custom is an editor,
    ; not an additional built-in palette.
    choices := "Classic"
    for id, palette in LLARS_ThemePresets()
        if (id!="Classic")
            choices .= "|" . id
    return choices . "|Custom"
}
LLARS_ThemeFields()
{
    return [{key:"surface",name:"Window background"},{key:"panel",name:"Panels and fields"},{key:"text",name:"Main text"},{key:"muted",name:"Secondary text"},{key:"accent",name:"Accent and links"},{key:"button",name:"Button background"},{key:"buttonText",name:"Button text"}]
}
LLARS_ThemeRgb(value)
{
    value := Trim(value," #`t")
    if !RegExMatch(value,"i)^[0-9a-f]{6}$")
        return ""
    StringUpper, value, value
    return value
}
LLARS_ThemeHexByte(hexPair)
{
    ; The Developer Mode color picker already uses this explicit conversion.
    ; AHK v1 treats a dynamically concatenated "0x" string as nonnumeric.
    digits := "0123456789ABCDEF"
    StringUpper, hexPair, hexPair
    first := InStr(digits,SubStr(hexPair,1,1),true)-1
    second := InStr(digits,SubStr(hexPair,2,1),true)-1
    return first*16+second
}
LLARS_ThemeNumber(rgb)
{
    rgb := LLARS_ThemeRgb(rgb)
    if (rgb="")
        return 0
    red := LLARS_ThemeHexByte(SubStr(rgb,1,2))
    green := LLARS_ThemeHexByte(SubStr(rgb,3,2))
    blue := LLARS_ThemeHexByte(SubStr(rgb,5,2))
    return (red<<16)|(green<<8)|blue
}
LLARS_ThemeRef(rgb)
{
    n := LLARS_ThemeNumber(rgb)
    return ((n&255)<<16)|(n&0xFF00)|((n>>16)&255)
}
LLARS_ThemeFromRef(n)
{
    return Format("{:06X}",((n&255)<<16)|(n&0xFF00)|((n>>16)&255))
}
LLARS_ThemeLuminance(rgb)
{
    n := LLARS_ThemeNumber(rgb), lum := 0
    for i, factor in [0.2126,0.7152,0.0722]
    {
        channel := ((n>>(8*(3-i)))&255)/255.0
        lum += factor*(channel<=0.04045 ? channel/12.92 : ((channel+0.055)/1.055)**2.4)
    }
    return lum
}
LLARS_ThemeContrast(a,b)
{
    x := LLARS_ThemeLuminance(a), y := LLARS_ThemeLuminance(b)
    return (Max(x,y)+0.05)/(Min(x,y)+0.05)
}
LLARS_ThemeBlend(a,b,t)
{
    x := LLARS_ThemeNumber(a), y := LLARS_ThemeNumber(b), n := 0
    for _, shift in [16,8,0]
        n |= Round(((x>>shift)&255)*(1-t)+((y>>shift)&255)*t)<<shift
    return Format("{:06X}",n)
}
LLARS_ThemeInk(bg)
{
    return LLARS_ThemeContrast("FFFFFF",bg)>=LLARS_ThemeContrast("000000",bg) ? "FFFFFF" : "000000"
}
LLARS_ThemeRatioText(ratio)
{
    return Format("{:.2f}",Floor(ratio*100)/100.0)
}
LLARS_ThemeFieldName(key)
{
    for _, field in LLARS_ThemeFields()
        if (field.key=key)
            return field.name
    return key
}
LLARS_ThemeChecks(p)
{
    checks := []
    for _, ink in ["text","muted","accent"]
        for _, bg in ["surface","panel"]
            checks.Push({ink:ink,bg:bg,ratio:LLARS_ThemeContrast(p[ink],p[bg])})
    checks.Push({ink:"buttonText",bg:"button",ratio:LLARS_ThemeContrast(p.buttonText,p.button)})
    return checks
}
LLARS_ThemeBuiltIn(p)
{
    if (!IsObject(p) || p.id="Custom")
        return false
    presets := LLARS_ThemePresets()
    if !presets.HasKey(p.id)
        return false
    return LLARS_ThemeEncode(p)=LLARS_ThemeEncode(presets[p.id])
}
LLARS_ThemeEngineCheck(ByRef why)
{
    static passed := false
    why := ""
    if passed
        return true
    if (LLARS_ThemeNumber("FFFFFF")!=0xFFFFFF || LLARS_ThemeNumber("F3F6FB")!=0xF3F6FB
        || LLARS_ThemeRef("123456")!=0x563412 || LLARS_ThemeRef("FF0000")!=0x0000FF
        || LLARS_ThemeRef("0000FF")!=0xFF0000 || LLARS_ThemeFromRef(0x563412)!="123456"
        || Abs(LLARS_ThemeContrast("000000","FFFFFF")-21.0)>0.001
        || LLARS_ThemeContrast("FFFFFF","FFFFFF")!=1)
    {
        why := "LLARS color-engine check failed. This is an application error, not a problem with your theme."
        return false
    }
    for id,p in LLARS_ThemePresets()
        for _, check in LLARS_ThemeChecks(p)
            if (check.ratio<4.5)
            {
                why := "LLARS built-in palette check failed for " . id . ". No color correction is required from you."
                return false
            }
    passed := true
    return true
}
LLARS_ThemeValidate(p,ByRef why)
{
    why := ""
    for _, item in LLARS_ThemeFields()
        if (LLARS_ThemeRgb(p[item.key])="")
        {
            why := item.name . " needs a six-digit hex color."
            return false
        }
    if LLARS_ThemeBuiltIn(p)
        return LLARS_ThemeEngineCheck(why)
    for _, check in LLARS_ThemeChecks(p)
        if (check.ratio<4.5)
        {
            why := LLARS_ThemeFieldName(check.ink) . " / " . LLARS_ThemeFieldName(check.bg) . ": " . LLARS_ThemeRatioText(check.ratio) . ":1 (need 4.5:1). Choose lighter or darker text, or use Fix contrast."
            return false
        }
    return true
}
LLARS_ThemeReadable(rgb,backgrounds)
{
    for _, bg in backgrounds
        if (LLARS_ThemeContrast(rgb,bg)<4.5)
            return false
    return true
}
LLARS_ThemeDistance(a,b)
{
    x := LLARS_ThemeNumber(a), y := LLARS_ThemeNumber(b), d := 0
    for _, shift in [16,8,0]
        d += (((x>>shift)&255)-((y>>shift)&255))**2
    return d
}
LLARS_ThemeCorrectText(rgb,backgrounds)
{
    if LLARS_ThemeReadable(rgb,backgrounds)
        return rgb
    best := "", distance := 999999
    ; Prefer the closest lighter or darker shade of the user's own color.
    for _, endpoint in ["FFFFFF","000000"]
    {
        Loop, 100
        {
            candidate := LLARS_ThemeBlend(rgb,endpoint,A_Index/100.0)
            if LLARS_ThemeReadable(candidate,backgrounds)
            {
                d := LLARS_ThemeDistance(rgb,candidate)
                if (d<distance)
                    best := candidate, distance := d
                break
            }
        }
    }
    ; A pair of different backgrounds can have a very narrow shared range.
    if (best="")
    {
        Loop, 256
        {
            shade := Format("{:02X}",A_Index-1), candidate := shade . shade . shade
            if LLARS_ThemeReadable(candidate,backgrounds)
            {
                d := LLARS_ThemeDistance(rgb,candidate)
                if (d<distance)
                    best := candidate, distance := d
            }
        }
    }
    return best
}
LLARS_ThemeRepair(p)
{
    ; Do not modify background colors or already readable fields implicitly.
    next := p.Clone()
    for _, key in ["text","muted","accent","buttonText"]
    {
        backgrounds := key="buttonText" ? [p.button] : [p.surface,p.panel]
        rgb := LLARS_ThemeCorrectText(p[key],backgrounds)
        if (rgb="")
            return false
        next[key] := rgb
    }
    if !LLARS_ThemeValidate(next,why)
        return false
    for _, key in ["text","muted","accent","buttonText"]
        p[key] := next[key]
    return true
}
LLARS_ThemeEncode(p)
{
    raw := ""
    for _, item in LLARS_ThemeFields()
        raw .= (raw="" ? "" : ",") . p[item.key]
    return raw
}
LLARS_ThemeCustom()
{
    raw := LLARS_ConfigReadFile(LLARS_VisualConfigPath(),"Appearance","CustomPalette","")
    parts := StrSplit(raw,",")
    p := {id:"Custom"}
    for i, item in LLARS_ThemeFields()
        p[item.key] := LLARS_ThemeRgb(parts[i])
    if (parts.Length()=7 && LLARS_ThemeValidate(p,why))
        return p
    p := LLARS_ThemePresets().Midnight.Clone(), p.id := "Custom"
    return p
}
LLARS_ThemeRead()
{
    presets := LLARS_ThemePresets()
    id := LLARS_ConfigReadFile(LLARS_VisualConfigPath(),"Appearance","Theme","Classic")
    if (id="Custom")
        return LLARS_ThemeCustom()
    return presets.HasKey(id) ? presets[id].Clone() : presets.Classic.Clone()
}
LLARS_Theme()
{
    static active := ""
    if !IsObject(active)
        active := LLARS_ThemeRead()
    return active
}
LLARS_ThemeEnabled()
{
    return LLARS_Theme().id!="Classic"
}
LLARS_ThemeSemantic(kind,p := "")
{
    if !IsObject(p)
        p := LLARS_Theme()
    dark := LLARS_ThemeLuminance(p.panel)<0.35
    rgb := kind="danger" ? (dark ? "FFB0AC" : "9C2424") : kind="warning" ? (dark ? "FFCE88" : "805000") : (dark ? "A9E0A3" : "096237")
    ; A custom background can be any hue. Lean toward the validated text
    ; color if needed; status labels retain their words and meaning.
    Loop, 11
    {
        candidate := LLARS_ThemeBlend(rgb,p.text,(A_Index-1)/10.0)
        if (LLARS_ThemeContrast(candidate,p.panel)>=4.5 && LLARS_ThemeContrast(candidate,p.surface)>=4.5)
            return candidate
    }
    return p.text
}
LLARS_ThemeSetupStatus(state,p := "")
{
    if !IsObject(p)
        p := LLARS_Theme()
    if (state = "Ready")
        return LLARS_ThemeSemantic("success",p)
    if (state = "Missing" || state = "Invalid")
        return LLARS_ThemeSemantic("danger",p)
    return p.muted
}
LLARS_ThemeFont(options)
{
    if (!LLARS_ThemeEnabled() || !RegExMatch(options,"i)\bc([0-9a-f]{6}|red|black|blue|green)\b",m))
        return options
    rgb := LLARS_ThemeRgb(m1), p := LLARS_Theme()
    if (rgb="")
        rgb := m1
    ; Preserve intentional white and pale-green text on original header art.
    if rgb in FFFFFF,DCE7F4,D6E5F8,E2EBF0,ADDE8A,E5EEF8,DBE9F5
        return options
    if rgb in 526783,40546A,526885,51677E,4E6382,516B89,52667B,70829C,315D70,60768F,45689A,64748B
        next := p.muted
    else if rgb in EF4444,B83232,AC3D30,C52222,B91C1C,B33C3C,Red
        next := LLARS_ThemeSemantic("danger",p)
    else if rgb in 98530A
        next := LLARS_ThemeSemantic("warning",p)
    else if rgb in 08734E,287960,128C79,166B3B,16836F,Green
        next := LLARS_ThemeSemantic("success",p)
    else if rgb in 2868D9,3676E8,Blue
        next := p.accent
    else
        next := p.text
    return RegExReplace(options,"i)\bc" . rgb . "\b","c" . next, ,1)
}
LLARS_ThemeWindow(rgb,control := false)
{
    return LLARS_ThemeEnabled() ? (control ? LLARS_Theme().panel : LLARS_Theme().surface) : rgb
}
LLARS_ThemeMappedBackground(rgb)
{
    if !LLARS_ThemeEnabled()
        return rgb
    p := LLARS_Theme()
    if rgb in F2F6FA,F3F6FB,F4F7FA
        return p.surface
    if rgb in FFFFFF,EFF8F4
        return p.panel
    if rgb in ADDE8A,3A9966,A5D98A,26896D,9DDAC3,32A979,3676E8
        return p.accent
    return LLARS_ThemeBlend(p.surface,p.text,0.28)
}
LLARS_ThemeOptions(options)
{
    if (!LLARS_ThemeEnabled() || !RegExMatch(options,"i)\bBackground([0-9a-f]{6})\b",m))
        return options
    rgb := LLARS_ThemeRgb(m1)
    return RegExReplace(options,"i)\bBackground" . rgb . "\b","Background" . LLARS_ThemeMappedBackground(rgb),,1)
}
LLARS_ThemeSurfaceState(parent,action := "get")
{
    static windows := {}
    if (action="remove")
    {
        if windows.HasKey(parent)
            windows.Delete(parent)
        return ""
    }
    if (action="create" && !windows.HasKey(parent))
        windows[parent] := {cards:[],fills:{}}
    return windows.HasKey(parent) ? windows[parent] : ""
}
LLARS_ThemeRegisterCard(control)
{
    if (!LLARS_ThemeEnabled() || !control)
        return
    parent := DllCall("user32\GetParent","Ptr",control,"Ptr")
    if (parent)
    {
        state := LLARS_ThemeSurfaceState(parent,"create")
        state.cards.Push(control)
    }
}
LLARS_ThemeRegisterFill(control,rgb)
{
    if (!LLARS_ThemeEnabled() || !control)
        return
    parent := DllCall("user32\GetParent","Ptr",control,"Ptr")
    if (parent)
    {
        state := LLARS_ThemeSurfaceState(parent,"create")
        state.fills[control] := LLARS_ThemeMappedBackground(rgb)
    }
}
LLARS_ThemeCardContains(state,control)
{
    if !IsObject(state)
        return false
    VarSetCapacity(child,16,0)
    if !DllCall("user32\GetWindowRect","Ptr",control,"Ptr",&child)
        return false
    for _, card in state.cards
    {
        VarSetCapacity(bounds,16,0)
        if (!DllCall("user32\IsWindow","Ptr",card) || !DllCall("user32\IsWindowVisible","Ptr",card)
            || !DllCall("user32\GetWindowRect","Ptr",card,"Ptr",&bounds))
            continue
        if (NumGet(child,0,"Int")>=NumGet(bounds,0,"Int") && NumGet(child,4,"Int")>=NumGet(bounds,4,"Int")
            && NumGet(child,8,"Int")<=NumGet(bounds,8,"Int") && NumGet(child,12,"Int")<=NumGet(bounds,12,"Int"))
            return true
    }
    return false
}
LLARS_ThemeControlBrush(parent,msg,dc,control)
{
    if (!LLARS_ThemeEnabled() || !dc || !control)
        return 0
    p := LLARS_Theme(), state := LLARS_ThemeSurfaceState(parent)
    registered := IsObject(state) && state.fills.HasKey(control)
    if (registered)
        rgb := state.fills[control]
    else
    {
        VarSetCapacity(className,64,0)
        DllCall("user32\GetClassNameW","Ptr",control,"Ptr",&className,"Int",32)
        class := StrGet(&className,"UTF-16")
        if (class="msctls_trackbar32")
            return LLARS_ThemeFieldBrush(dc,control,LLARS_ThemeCardContains(state,control) ? p.panel : p.surface,p.text,p.muted)
        if (class="Edit" || class="ListBox" || class="ComboLBox" || class="ComboBox")
            return LLARS_ThemeFieldBrush(dc,control,p.panel,p.text,p.muted)
        if (class="Static" && LLARS_ThemeClass(DllCall("user32\GetParent","Ptr",control,"Ptr"))="ComboBox")
            return LLARS_ThemeFieldBrush(dc,control,p.panel,p.text,p.muted)
        if (class!="Button")
            return 0
        style := DllCall("user32\GetWindowLong" . (A_PtrSize=8 ? "PtrW" : "W"),"Ptr",control,"Int",-16,"Ptr")&0xF
        ; Native checkboxes/radio buttons/group boxes retain their controls,
        ; focus, keyboard handling and icons. Only match the backing color.
        if (style!=2 && style!=3 && style!=4 && style!=5 && style!=6 && style!=7 && style!=9)
            return 0
        rgb := LLARS_ThemeCardContains(state,control) ? p.panel : p.surface
    }
    ref := LLARS_ThemeRef(rgb)
    DllCall("gdi32\SetBkColor","Ptr",dc,"UInt",ref)
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",2)
    ; DefSubclassProc already supplied the original AHK font color for static
    ; labels (including the footer's accent text). Only native checkbox/radio
    ; captions need an explicit theme ink.
    if (!registered)
        DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(DllCall("user32\IsWindowEnabled","Ptr",control) ? p.text : p.muted))
    return LLARS_ThemeSolidBrush(rgb)
}
; Rounded Home card geometry uses the original 812 x 677 artwork coordinates.
; The window, cards, dividers and icons use independent palette roles.
LLARS_ThemeHomeContains(x,y,left,top,right,bottom,radius)
{
    if (x<left || x>right || y<top || y>bottom)
        return false
    dx := Max(left+radius-x,x-(right-radius),0)
    dy := Max(top+radius-y,y-(bottom-radius),0)
    return dx*dx+dy*dy<=radius*radius
}
LLARS_ThemeHomeIcon(n,colors,p)
{
    if !colors.icons.HasKey(n)
    {
        r := (n>>16)&255, g := (n>>8)&255, b := n&255
        ; Recolor only the source icon strokes; their pale backing is the
        ; surrounding card rather than a second rectangular surface.
        strength := g>b+3 ? Min(1,Max(0,(g-r-5)/60.0)) : 0
        colors.icons[n] := strength>0 ? LLARS_ThemeNumber(LLARS_ThemeBlend(p.panel,p.accent,strength)) : colors.panel
    }
    return colors.icons[n]
}
LLARS_ThemeHomePixel(n,x,y,colors,p)
{
    if (y<260)
    {
        ; Preserve the welcome illustration, except for its white corner matte.
        if (y<18 && (x<18 || x>=794) && ((n>>16)&255)>=235 && ((n>>8)&255)>=235 && (n&255)>=235)
            return colors.surface
        return n
    }
    if (y>=286 && y<=572)
    {
        left := x<406 ? 0 : 412
        right := left+398
        if !LLARS_ThemeHomeContains(x,y,left,286,right,572,12)
            return colors.surface
        if !LLARS_ThemeHomeContains(x,y,left+1,287,right-1,571,11)
            return colors.edge
        localX := x-left
        if (y=365 && localX>=22 && localX<=376)
            return colors.divider
        if (localX>=168 && localX<=230 && y>=388 && y<=450)
            return LLARS_ThemeHomeIcon(n,colors,p)
        return colors.panel
    }
    if (y>=594 && y<=672)
    {
        if !LLARS_ThemeHomeContains(x,y,0,594,811,672,13)
            return colors.surface
        if (x<=6)
            return colors.accent
        if !LLARS_ThemeHomeContains(x,y,1,595,810,671,12)
            return colors.edge
        if (x=482 && y>=607 && y<=663)
            return colors.divider
        if (x>=13 && x<=64 && y>=606 && y<=665)
            return LLARS_ThemeHomeIcon(n,colors,p)
        return colors.panel
    }
    return colors.surface
}
LLARS_ArtworkFile(name,w,h)
{
    if (w*h<60000)
        return ""
    base := LLARS_StorageRoot()
    if (base="")
        return ""
    dir := base . "\Cache\Artwork"
    if !InStr(FileExist(dir),"D")
        FileCreateDir, %dir%
    return InStr(FileExist(dir),"D") ? dir . "\" . name . "-" . w . "x" . h . ".raw" : ""
}

LLARS_ArtworkCRC(ByRef pixels,size,seed := 0)
{
    return DllCall("ntdll\RtlComputeCrc32","UInt",seed,"Ptr",&pixels,"UInt",size,"UInt")
}

LLARS_ReadArtwork(path,signature,ByRef pixels,size)
{
    if (path="" || !FileExist(path))
        return false
    try
    {
        f := FileOpen(path,"r","CP0")
        if (!IsObject(f) || f.Length!=size+12 || f.ReadUInt()!=0x31524C4C || f.ReadUInt()!=signature)
            return false
        checksum := f.ReadUInt()
        VarSetCapacity(data,size,0)
        if (f.RawRead(data,size)!=size || LLARS_ArtworkCRC(data,size)!=checksum)
            return false
        DllCall("RtlMoveMemory","Ptr",&pixels,"Ptr",&data,"UPtr",size)
        return true
    }
    catch err
    {
        return false
    }
}

LLARS_WriteArtwork(path,signature,ByRef pixels,size)
{
    temp := path . "." . DllCall("GetCurrentProcessId") . ".tmp"
    try
    {
        f := FileOpen(temp,"w","UTF-8-RAW")
        if !IsObject(f)
            return
        f.WriteUInt(0x31524C4C)
        f.WriteUInt(signature)
        f.WriteUInt(LLARS_ArtworkCRC(pixels,size))
        written := f.RawWrite(pixels,size)
        f.Close()
        if (written=size)
            FileMove, %temp%, %path%, 1
    }
    finally
    {
        f := ""
        if FileExist(temp)
            FileDelete, %temp%
    }
}

; Native UI decorations are recolored from their original local artwork.
; Brand/header art and user-selected coordinate/color samples aren't modified.
; Cache one master bitmap per logical size, clone for each owning Picture.
LLARS_ThemeArtwork(path,w,h)
{
    static cache := {}
    if (!LLARS_ThemeEnabled() || path="" || !FileExist(path))
        return path
    SplitPath, path, name
    if !RegExMatch(name,"i)^(?:panel(?:_\d+x\d+)?|dashboard_(?:setup|running|timer|until_done)|launcher_(?:home_surface|page_library|page_settings))\.png$")
        return path
    key := path . "|" . w . "|" . h
    if !cache.HasKey(key)
    {
        bmp := LoadPicture(path,"w" . w . " h" . h,type)
        if (!bmp || type!=0)
            return path
        VarSetCapacity(info,40,0)
        NumPut(40,info,0,"UInt"), NumPut(w,info,4,"Int"), NumPut(-h,info,8,"Int")
        NumPut(1,info,12,"UShort"), NumPut(32,info,14,"UShort")
        VarSetCapacity(pixels,w*h*4,0)
        dc := DllCall("user32\GetDC","Ptr",0,"Ptr")
        count := DllCall("gdi32\GetDIBits","Ptr",dc,"Ptr",bmp,"UInt",0,"UInt",h,"Ptr",&pixels,"Ptr",&info,"UInt",0)
        if (count!=h)
        {
            DllCall("user32\ReleaseDC","Ptr",0,"Ptr",dc)
            DllCall("gdi32\DeleteObject","Ptr",bmp)
            return path
        }
        p := LLARS_Theme(), colors := {}
        store := LLARS_ArtworkFile(name,w,h), size := w*h*4
        if (store!="")
        {
            palette := "v1|" . p.surface . "|" . p.panel . "|" . p.text . "|" . p.accent
            signature := LLARS_ArtworkCRC(pixels,size,LLARS_ArtworkCRC(palette,StrLen(palette)*2))
        }
        if !LLARS_ReadArtwork(store,signature,pixels,size)
        {
            surface := LLARS_ThemeNumber(p.surface), panel := LLARS_ThemeNumber(p.panel)
            border := LLARS_ThemeNumber(LLARS_ThemeBlend(p.surface,p.text,0.27)), accent := LLARS_ThemeNumber(p.accent)
            isHome := name="launcher_home_surface.png"
            if (isHome)
                homeColors := {surface:surface,panel:panel,accent:accent,edge:LLARS_ThemeNumber(LLARS_ThemeBlend(p.panel,p.text,0.24)),divider:LLARS_ThemeNumber(LLARS_ThemeBlend(p.panel,p.text,0.17)),icons:{}}
            oldBatch := A_BatchLines
            SetBatchLines, -1
            Loop, % w*h
            {
                offset := (A_Index-1)*4
                n := NumGet(pixels,offset,"UInt")&0xFFFFFF
                if (isHome)
                {
                    x := Floor(Mod(A_Index-1,w)*812/w)
                    y := Floor(Floor((A_Index-1)/w)*677/h)
                    mapped := LLARS_ThemeHomePixel(n,x,y,homeColors,p)
                }
                else if colors.HasKey(n)
                    mapped := colors[n]
                else
                {
                    r := (n>>16)&255, g := (n>>8)&255, b := n&255
                    v := (r*0.2126+g*0.7152+b*0.0722)
                    mapped := v>=249 ? panel : v>=235 ? surface : v>=202 ? border : v<35 ? surface : accent
                    if (g>r+15 && g>b+10 && v<235)
                        mapped := accent
                    colors[n] := mapped
                }
                NumPut(mapped|0xFF000000,pixels,offset,"UInt")
            }
            SetBatchLines, %oldBatch%
            if (store!="")
                try LLARS_WriteArtwork(store,signature,pixels,size)
        }
        count := DllCall("gdi32\SetDIBits","Ptr",dc,"Ptr",bmp,"UInt",0,"UInt",h,"Ptr",&pixels,"Ptr",&info,"UInt",0)
        DllCall("user32\ReleaseDC","Ptr",0,"Ptr",dc)
        if (count!=h)
        {
            DllCall("gdi32\DeleteObject","Ptr",bmp)
            return path
        }
        cache[key] := bmp
    }
    copy := DllCall("user32\CopyImage","Ptr",cache[key],"UInt",0,"Int",w,"Int",h,"UInt",0x2000,"Ptr")
    return copy ? "HBITMAP:*" . copy : path
}
LLARS_ThemeReader(hwnd)
{
    if (!LLARS_ThemeEnabled() || !hwnd)
        return
    p := LLARS_Theme()
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x443,"Ptr",0,"Ptr",LLARS_ThemeRef(p.panel))
    VarSetCapacity(cf,92,0)
    NumPut(92,cf,0,"UInt"), NumPut(0x40000000,cf,4,"UInt")
    NumPut(LLARS_ThemeRef(p.text),cf,20,"UInt")
    DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x444,"Ptr",0,"Ptr",&cf)
}
LLARS_ThemeNative(control,class)
{
    global LLARS_CSListHwnd, LLARS_HealthListHwnd
    if !LLARS_ThemeEnabled()
        return
    p := LLARS_Theme(), bg := LLARS_ThemeRef(p.panel), ink := LLARS_ThemeRef(p.text)
    if (class="ComboBox")
        LLARS_ThemeAttachCombo(control)
    else if (class="Edit" || class="ListBox" || class="ComboLBox")
        DllCall("uxtheme\SetWindowTheme","Ptr",control,"WStr","","WStr","")
    else if (class="SysListView32" || class="SysTreeView32" || InStr(class,"RichEdit"))
    {
        theme := (control!=LLARS_CSListHwnd && control!=LLARS_HealthListHwnd && LLARS_ThemeLuminance(p.panel)<0.35) ? "DarkMode_Explorer" : "Explorer"
        DllCall("uxtheme\SetWindowTheme","Ptr",control,"WStr",theme,"Ptr",0)
    }
    if (class="SysListView32")
    {
        for _, item in [[0x1001,bg],[0x1024,ink],[0x1026,bg]]
            DllCall("user32\SendMessageW","Ptr",control,"UInt",item[1],"Ptr",0,"Ptr",item[2])
    }
    else if (class="SysTreeView32")
    {
        DllCall("user32\SendMessageW","Ptr",control,"UInt",0x111D,"Ptr",0,"Ptr",bg)
        DllCall("user32\SendMessageW","Ptr",control,"UInt",0x111E,"Ptr",0,"Ptr",ink)
    }
    else if InStr(class,"RichEdit")
        LLARS_ThemeReader(control)
}
LLARS_ThemeButton(role,selected,hovered,disabled,focused,ByRef fill,ByRef border,ByRef ink)
{
    p := LLARS_Theme()
    bg := p.button, fg := p.buttonText
    edge := LLARS_ThemeBlend(p.button,p.buttonText,0.32)
    if (role="primary" || role="launcher-primary" || role="launcher-active" || role="launcher-home")
        bg := p.accent, fg := LLARS_ThemeInk(bg), edge := fg
    else if (role="danger")
        bg := p.panel, fg := LLARS_ThemeSemantic("danger",p), edge := fg
    if (selected || hovered)
    {
        mixed := LLARS_ThemeBlend(bg,fg,selected ? 0.12 : 0.07)
        if (LLARS_ThemeContrast(mixed,fg)>=4.5)
            bg := mixed
    }
    if (focused)
        edge := fg
    if (disabled)
        bg := p.panel, fg := p.muted, edge := LLARS_ThemeBlend(bg,fg,0.3)
    fill := LLARS_ThemeRef(bg), border := LLARS_ThemeRef(edge), ink := LLARS_ThemeRef(fg)
}

; Native controls retain their original selection, input and dialog behavior.
LLARS_ThemeClass(hwnd)
{
    if (!hwnd)
        return ""
    VarSetCapacity(name,128,0)
    DllCall("user32\GetClassNameW","Ptr",hwnd,"Ptr",&name,"Int",64)
    return StrGet(&name,"UTF-16")
}

LLARS_ThemeSolidBrush(rgb)
{
    static brushes := {}
    if !brushes.HasKey(rgb)
        brushes[rgb] := DllCall("gdi32\CreateSolidBrush","UInt",LLARS_ThemeRef(rgb),"Ptr")
    return brushes[rgb]
}

LLARS_ThemeFieldBrush(dc,control,bg,ink,muted)
{
    if (!dc)
        return 0
    DllCall("gdi32\SetBkColor","Ptr",dc,"UInt",LLARS_ThemeRef(bg))
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",2)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",LLARS_ThemeRef(DllCall("user32\IsWindowEnabled","Ptr",control) ? ink : muted))
    return LLARS_ThemeSolidBrush(bg)
}

LLARS_ThemeAttachCombo(hwnd)
{
    static callback := 0
    if (!callback)
        callback := RegisterCallback("LLARS_ThemeComboSubclass","Fast",6)
    if (!callback)
        return false
    if DllCall("comctl32\GetWindowSubclass","Ptr",hwnd,"Ptr",callback,"UPtr",3,"UPtr*",existing,"Int")
        return true
    if !LLARS_VisualInstallSubclass(hwnd,callback,3)
        return false
    ; Use the original native combo/list rather than replacing the control.
    DllCall("uxtheme\SetWindowTheme","Ptr",hwnd,"WStr","","WStr","")
    size := 40+3*A_PtrSize
    VarSetCapacity(info,size,0)
    NumPut(size,info,0,"UInt")
    if DllCall("user32\GetComboBoxInfo","Ptr",hwnd,"Ptr",&info)
    {
        item := NumGet(info,40+A_PtrSize,"Ptr")
        list := NumGet(info,40+2*A_PtrSize,"Ptr")
        if (item && item!=hwnd)
            DllCall("uxtheme\SetWindowTheme","Ptr",item,"WStr","","WStr","")
        if (list)
            DllCall("uxtheme\SetWindowTheme","Ptr",list,"WStr","","WStr","")
    }
    DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",1)
    return true
}

LLARS_ThemeComboSubclass(hwnd,msg,wParam,lParam,subclassId,callback)
{
    savedError := ErrorLevel
    style := DllCall("user32\GetWindowLongW","Ptr",hwnd,"Int",-16,"UInt")
    ; CBS_DROPDOWNLIST without owner-draw styles: paint the closed field only.
    custom := (style&3)=3 && !(style&0x30)
    if (msg=0x82)
        LLARS_VisualRemoveSubclass(hwnd,callback,subclassId)
    else if (msg=0x133 || msg=0x134 || msg=0x138)
    {
        p := LLARS_Theme()
        DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
        brush := LLARS_ThemeFieldBrush(wParam,lParam,p.panel,p.text,p.muted)
        ErrorLevel := savedError
        return brush
    }
    else if (custom && (msg=0xF || msg=0x318))
    {
        LLARS_ThemePaintNative(hwnd,msg,wParam,"combo")
        ErrorLevel := savedError
        return 0
    }
    else if (custom && msg=0x14)
    {
        ErrorLevel := savedError
        return 1
    }
    result := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
    if (custom && (msg=7 || msg=8 || msg=0xA || msg=0xC || msg=0x100 || msg=0x101 || msg=0x202 || msg=0x14D || msg=0x14E || msg=0x14F || msg=0x14B || msg=5))
        DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",0)
    ErrorLevel := savedError
    return result
}

LLARS_ThemePaintNative(hwnd,msg,provided,kind)
{
    VarSetCapacity(ps,80,0)
    dc := msg=0xF ? DllCall("user32\BeginPaint","Ptr",hwnd,"Ptr",&ps,"Ptr") : provided
    if (!dc)
        return
    VarSetCapacity(rect,16,0)
    DllCall("user32\GetClientRect","Ptr",hwnd,"Ptr",&rect)
    w := NumGet(rect,8,"Int"), h := NumGet(rect,12,"Int")
    p := LLARS_Theme()
    enabled := DllCall("user32\IsWindowEnabled","Ptr",hwnd)
    focused := DllCall("user32\GetFocus","Ptr")=hwnd
    if (kind="combo")
    {
        bg := p.panel, ink := enabled ? p.text : p.muted
        edge := focused ? p.accent : LLARS_ThemeBlend(bg,ink,0.48)
        arrow := Max(17,Round(h*0.85))
        ; CB_GETCURSEL / CB_GETLBTEXT ensure the displayed caption tracks selection.
        idx := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x147,"Ptr",0,"Ptr",0,"Ptr")
        caption := ""
        if (idx>=0)
        {
            count := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x149,"Ptr",idx,"Ptr",0,"Ptr")
            if (count>=0 && count<=4096)
            {
                VarSetCapacity(label,(count+1)*2,0)
                DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x148,"Ptr",idx,"Ptr",&label,"Ptr")
                caption := StrGet(&label,"UTF-16")
            }
        }
        fill := LLARS_ThemeSolidBrush(bg), rim := LLARS_ThemeSolidBrush(edge)
        textRef := LLARS_ThemeRef(ink)
    }
    else
    {
        flags := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0xF2,"Ptr",0,"Ptr",0,"Ptr")
        style := DllCall("user32\GetWindowLongW","Ptr",hwnd,"Int",-16,"UInt")
        LLARS_ThemeButton("normal",!!(flags&4),!!(flags&0x200),!enabled,focused || (style&0xF)=1,bgRef,edgeRef,textRef)
        fill := LLARS_ThemeSolidBrush(LLARS_ThemeFromRef(bgRef))
        rim := LLARS_ThemeSolidBrush(LLARS_ThemeFromRef(edgeRef))
        caption := LLARS_VisualControlCaption(hwnd)
    }
    DllCall("user32\FillRect","Ptr",dc,"Ptr",&rect,"Ptr",fill)
    DllCall("user32\FrameRect","Ptr",dc,"Ptr",&rect,"Ptr",rim)
    if (kind="combo")
    {
        cx := w-arrow//2, cy := h//2
        pen := DllCall("gdi32\CreatePen","Int",0,"Int",1,"UInt",textRef,"Ptr")
        previous := DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",pen,"Ptr")
        DllCall("gdi32\MoveToEx","Ptr",dc,"Int",cx-4,"Int",cy-2,"Ptr",0)
        DllCall("gdi32\LineTo","Ptr",dc,"Int",cx,"Int",cy+2)
        DllCall("gdi32\LineTo","Ptr",dc,"Int",cx+5,"Int",cy-3)
        DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",previous)
        DllCall("gdi32\DeleteObject","Ptr",pen)
        NumPut(6,rect,0,"Int"), NumPut(w-arrow-3,rect,8,"Int")
    }
    else
    {
        if (focused)
        {
            VarSetCapacity(focusRect,16,0)
            NumPut(3,focusRect,0,"Int"), NumPut(3,focusRect,4,"Int")
            NumPut(w-3,focusRect,8,"Int"), NumPut(h-3,focusRect,12,"Int")
            DllCall("user32\DrawFocusRect","Ptr",dc,"Ptr",&focusRect)
        }
        NumPut(5,rect,0,"Int"), NumPut(w-5,rect,8,"Int")
    }
    font := DllCall("user32\SendMessageW","Ptr",hwnd,"UInt",0x31,"Ptr",0,"Ptr",0,"Ptr")
    oldFont := font ? DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",font,"Ptr") : 0
    DllCall("gdi32\SetBkMode","Ptr",dc,"Int",1)
    DllCall("gdi32\SetTextColor","Ptr",dc,"UInt",textRef)
    ; Preserve ampersands in list selections, but native button mnemonic rendering.
    DllCall("user32\DrawTextW","Ptr",dc,"WStr",caption,"Int",-1,"Ptr",&rect,"UInt",kind="combo" ? 0x8824 : 0x8025)
    if (oldFont)
        DllCall("gdi32\SelectObject","Ptr",dc,"Ptr",oldFont)
    if (msg=0xF)
        DllCall("user32\EndPaint","Ptr",hwnd,"Ptr",&ps)
}

; Identify only ordinary native message boxes. File pickers, InputBox,
; property sheets and other system dialogs keep their Windows appearance.
LLARS_ThemeMessageBox(hwnd)
{
    global LLARS_ThemeDialogsReady
    static dialogProc := 0, buttonProc := 0
    if (!LLARS_ThemeDialogsReady || !LLARS_ThemeEnabled())
        return
    buttons := [], hasText := false
    child := DllCall("user32\GetWindow","Ptr",hwnd,"UInt",5,"Ptr")
    while (child)
    {
        class := LLARS_ThemeClass(child)
        if (class="Button")
        {
            id := DllCall("user32\GetDlgCtrlID","Ptr",child,"Int")
            style := DllCall("user32\GetWindowLongW","Ptr",child,"Int",-16,"UInt")&0xF
            if (id<1 || id>11 || (style!=0 && style!=1))
                return
            buttons.Push(child)
        }
        else if (class="Static")
        {
            if (DllCall("user32\GetWindowTextLengthW","Ptr",child,"Int")>0)
                hasText := true
        }
        else
            return
        child := DllCall("user32\GetWindow","Ptr",child,"UInt",2,"Ptr")
    }
    if (!buttons.Length() || !hasText)
        return
    if (!dialogProc)
        dialogProc := RegisterCallback("LLARS_ThemeMessageSubclass","Fast",6)
    if (!buttonProc)
        buttonProc := RegisterCallback("LLARS_ThemeMessageButtonSubclass","Fast",6)
    if (!dialogProc)
        return
    if DllCall("comctl32\GetWindowSubclass","Ptr",hwnd,"Ptr",dialogProc,"UPtr",4,"UPtr*",existing,"Int")
        return
    if !LLARS_VisualInstallSubclass(hwnd,dialogProc,4)
        return
    p := LLARS_Theme(), bg := LLARS_ThemeRef(p.surface), ink := LLARS_ThemeRef(p.text)
    DllCall("dwmapi\DwmSetWindowAttribute","Ptr",hwnd,"UInt",35,"UInt*",bg,"UInt",4,"Int")
    DllCall("dwmapi\DwmSetWindowAttribute","Ptr",hwnd,"UInt",36,"UInt*",ink,"UInt",4,"Int")
    if (buttonProc)
        for _,button in buttons
            if LLARS_VisualInstallSubclass(button,buttonProc,5)
            {
                DllCall("uxtheme\SetWindowTheme","Ptr",button,"WStr","","WStr","")
                DllCall("user32\InvalidateRect","Ptr",button,"Ptr",0,"Int",0)
            }
    DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",1)
}

LLARS_ThemeMessageSubclass(hwnd,msg,wParam,lParam,subclassId,callback)
{
    savedError := ErrorLevel
    if (msg=0x82)
        LLARS_VisualRemoveSubclass(hwnd,callback,subclassId)
    else if (msg=0x136 || msg=0x138 || msg=0x135)
    {
        p := LLARS_Theme()
        brush := LLARS_ThemeFieldBrush(wParam,msg=0x136 ? hwnd : lParam,p.surface,p.text,p.muted)
        ErrorLevel := savedError
        return brush
    }
    else if (msg=0x14)
    {
        VarSetCapacity(rect,16,0)
        DllCall("user32\GetClientRect","Ptr",hwnd,"Ptr",&rect)
        DllCall("user32\FillRect","Ptr",wParam,"Ptr",&rect,"Ptr",LLARS_ThemeSolidBrush(LLARS_Theme().surface))
        ErrorLevel := savedError
        return 1
    }
    result := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
    ErrorLevel := savedError
    return result
}

LLARS_ThemeMessageButtonSubclass(hwnd,msg,wParam,lParam,subclassId,callback)
{
    savedError := ErrorLevel
    if (msg=0x82)
        LLARS_VisualRemoveSubclass(hwnd,callback,subclassId)
    else if (msg=0xF || msg=0x318)
    {
        LLARS_ThemePaintNative(hwnd,msg,wParam,"button")
        ErrorLevel := savedError
        return 0
    }
    else if (msg=0x14)
    {
        ErrorLevel := savedError
        return 1
    }
    result := DllCall("comctl32\DefSubclassProc","Ptr",hwnd,"UInt",msg,"Ptr",wParam,"Ptr",lParam,"Ptr")
    if (msg=7 || msg=8 || msg=0xA || msg=0xC || msg=0x100 || msg=0x101 || msg=0x201 || msg=0x202 || msg=0xF3 || msg=0xF4 || msg=0x2A3)
        DllCall("user32\InvalidateRect","Ptr",hwnd,"Ptr",0,"Int",0)
    ErrorLevel := savedError
    return result
}
