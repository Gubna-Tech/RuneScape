; ================================================================
; |     LLARS MASTER LIBRARY     -     LLARS MASTER LIBRARY      |
; ================================================================

; Loads the bundled AutoHotInterception AHK v1 library when available.
; *i keeps first launch working while the Windows Interception driver is being set up.
#Include *i %A_LineFile%\..\..\Vendor\AutoHotInterception\Lib\AutoHotInterception.ahk

; Loads the shared monotonic/run timing layer.
#Include %A_LineFile%\..\LLARS_Timing.ahk
#Include %A_LineFile%\..\LLARS_Movement.ahk

; Loads the authoritative configuration subsystem.
#Include %A_LineFile%\..\LLARS_Config.ahk

; Loads version metadata, installation integrity, and GitHub update helpers.
#Include %A_LineFile%\..\LLARS_Update.ahk

; Loads the LLARS input-backend/bootstrap layer.
#Include %A_LineFile%\..\LLARS_AHI.ahk

; Shared GUI-managed targeting modes, persisted in Local AppData.
#Include %A_LineFile%\..\LLARS_Targeting.ahk

; Loads the shared Core functions used by every LLARS script.
#Include %A_LineFile%\..\LLARS_Core.ahk

; Loads Core-dependent RunCount/countdown timing helpers.
#Include %A_LineFile%\..\LLARS_RunTiming.ahk
#Include %A_LineFile%\..\LLARS_InsightsData.ahk
#Include %A_LineFile%\..\LLARS_Insights.ahk

; Loads privacy-safe diagnostics and support export helpers.
#Include %A_LineFile%\..\LLARS_Support.ahk

; Loads the standardized creator-facing API.
#Include %A_LineFile%\..\LLARS_CreatorAPI.ahk
#Include %A_LineFile%\..\LLARS_DetectionReview.ahk

; Loads the shared LLARS visual system.
#Include %A_LineFile%\..\LLARS_Visual.ahk

; The same native Help Center used by the Launcher is available in every script.
#Include %A_LineFile%\..\LLARS_HelpCenter.ahk

; Loads the main, RunCount, and Timer GUI builders.
#Include %A_LineFile%\..\LLARS_GUI.ahk

; Loads the read-only script instructions window.
#Include %A_LineFile%\..\LLARS_Instructions.ahk

; Script-relative Watchdog profile setup and RuneScape marker detection.
#Include %A_LineFile%\..\LLARS_Watchdog.ahk

; Shared Config.ini timer-range setup editor (not script-owned timer GUIs).
#Include %A_LineFile%\..\LLARS_TimerSetup.ahk

; Setup-only coordinate overlays and timer measurement.
#Include %A_LineFile%\..\LLARS_SetupTools.ahk

; Loads runtime estimation and shared completion helpers.
#Include %A_LineFile%\..\LLARS_Runtime.ahk
