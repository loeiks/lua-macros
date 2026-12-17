; Macro engine: started by Start.ahk. Put your macros in macros.ahk, not here.
#Requires AutoHotkey v2.0

; Use the keyboard hook so the F24 hotkey sent by LuaMacros is always caught.
InstallKeybdHook()
#UseHook true

; Only one copy runs; starting it again replaces the running one.
#SingleInstance Force

; Macro keyboards can fire fast; don't warn about "too many hotkeys".
A_MaxHotkeysPerInterval := 2000

; Activate target windows reliably (used by SendInputWithFocus).
#WinActivateForce

#Include macros.ahk
