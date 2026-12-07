@echo off
setlocal DisableDelayedExpansion
title A.O.T. 3 Resolution Patcher
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0AOT3-Resolution.ps1"
if errorlevel 1 (
    echo.
    echo The patcher could not start. See the repository README for instructions.
    pause
    exit /b 1
)
