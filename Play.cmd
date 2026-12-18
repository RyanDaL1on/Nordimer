@echo off
setlocal
set "engine=%~dp0Tools\Godot_v4.8-stable_win64.exe"
set "project=%~dp0Game"
if not exist "%engine%" (
    echo Missing Godot executable at "%engine%"
    pause
    exit /b 1
)
if not exist "%project%\project.godot" (
    echo Missing project.godot in "%project%"
    pause
    exit /b 1
)
start "" "%engine%" --path "%project%"
