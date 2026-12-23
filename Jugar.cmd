@echo off
setlocal
cd /d "%~dp0"
set "ENGINE=%~dp0.tools\Godot_v4.5.1-stable_win64.exe"
if exist "%ENGINE%" (
    start "" "%ENGINE%" --path .
    exit /b 0
)
where godot.exe >nul 2>nul
if not errorlevel 1 (
    start "" godot.exe --path .
    exit /b 0
)
echo Abre project.godot con Godot 4.5.1 y pulsa F5.
pause
exit /b 1
