@echo off
setlocal DisableDelayedExpansion
title A.O.T. 3 32:9 Gameplay Patch
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0AOT3-32x9.ps1"
if errorlevel 1 (
    echo.
    echo The patcher could not start. See README.txt for troubleshooting.
    pause
    exit /b 1
)

