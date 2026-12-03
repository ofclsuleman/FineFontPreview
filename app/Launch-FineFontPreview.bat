@echo off
rem Fine Font Preview - starts the program without installing it.
rem Keep this file in the same folder as FineFontPreview.ps1.
setlocal
set "APPDIR=%~dp0"

rem Create the icon file the first time, if it is missing
if not exist "%APPDIR%FineFontPreview.ico" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%APPDIR%FineFontPreview.ps1" -CreateIcon >nul 2>&1
)

start "" powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%APPDIR%FineFontPreview.ps1"
endlocal
