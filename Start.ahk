; Starts everything: LuaMacros (with lua\LuaMacros.lua) and the AHK macro engine.
; Setup.cmd can put a shortcut to this file in the Windows startup folder.
; Paths are relative to this folder, so the whole folder can live anywhere.
#Requires AutoHotkey v2.0
#SingleInstance Force
#NoTrayIcon

DataDir := EnvGet("USERPROFILE") "\.ahk"
DirCreate(DataDir)
if !FileExist(DataDir "\keypresses.txt")
    FileAppend("", DataDir "\keypresses.txt")

LuaDir := A_ScriptDir "\lua"
LuaExe := LuaDir "\LuaMacros.exe"
LuaScript := LuaDir "\LuaMacros.lua"
Engine := A_ScriptDir "\scripts\luamacros_engine.ahk"

if !FileExist(LuaExe) {
    MsgBox("LuaMacros.exe was not found in:`n" LuaDir "`n`nRun Setup.cmd first.", "Macros", "Icon!")
    ExitApp(1)
}

; -r = run the script right away. LuaMacros.lua minimizes itself to the tray
; once the macro keyboard is known; on first run it stays open and asks for it.
if !ProcessExist("LuaMacros.exe")
    Run(Format('"{1}" -r "{2}"', LuaExe, LuaScript), LuaDir)

; (Re)start the macro engine. #SingleInstance Force replaces a running copy.
Run(Format('"{1}" "{2}"', A_AhkPath, Engine), A_ScriptDir "\scripts")

ExitApp(0)
