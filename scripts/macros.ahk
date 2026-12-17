; Your macros live here. This file is included by luamacros_engine.ahk.
;
; How it works: LuaMacros writes the name of the key pressed on the macro
; keyboard to keypresses.txt and sends F24. The F24 hotkey below reads that
; name and runs the matching entry from the Macros map.
;
; Key names come from the "config" table in lua\LuaMacros.lua, for example:
;   "num0".."num9", "numPlus", "numEnter", "a".."z", "0".."9", "F1".."F12",
;   "enter", "space", "backspace", "up", "down", "left", "right" ...
; Pressing a key that has no macro shows its name in a tooltip, so just press
; it to find out the name.
;
; AHK modifier symbols:  ^ = CTRL   + = SHIFT   ! = ALT   # = WINDOWS

KEYPRESSES := EnvGet("USERPROFILE") "\.ahk\keypresses.txt"
SendMode("Input")

Macros := Map()
Macros.CaseSense := "Off"

; ---------------------------------------------------------------------------
; Add your macros below:   Macros["<key name>"] := () => <action>
; For more than one line, write a function and use:  Macros["num5"] := MyFunc
; ---------------------------------------------------------------------------

Macros["num0"] := () => Run("calc.exe")
; Macros["num1"] := () => Run("notepad.exe")
; Macros["num2"] := () => SendInputWithFocus("^!2", "ahk_exe obs64.exe")
; Macros["num3"] := () => SendInput("Hello from the macro keyboard{Enter}")

; ---------------------------------------------------------------------------

~F24:: {
    try key := Trim(FileRead(KEYPRESSES))
    catch {
        Notify("Could not read " KEYPRESSES)
        return
    }

    if Macros.Has(key) {
        Macros[key]()
        return
    }

    Notify('Key "' key '" has no macro yet (scripts\macros.ahk)')
}

; Small tooltip that disappears by itself (does not steal focus like MsgBox).
Notify(text, ms := 1500) {
    ToolTip(text)
    SetTimer(() => ToolTip(), -ms)
}

; Sends keys to another window, then returns focus to the current one.
SendInputWithFocus(keys, target) {
    if WinActive(target) {
        SendInput(keys)
        return
    }
    if !WinExist(target)
        return

    previous := WinExist("A")
    WinActivate(target)
    SendInput(keys)
    Sleep(10)
    if previous
        WinActivate(previous)
}
