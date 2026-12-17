@echo off
rem Forget the saved macro keyboard and choose it again (press a key on it when LuaMacros asks).
taskkill /IM LuaMacros.exe /F >nul 2>&1
del "%USERPROFILE%\.ahk\keyboard-id.txt" >nul 2>&1
start "" "%~dp0Start.ahk"
