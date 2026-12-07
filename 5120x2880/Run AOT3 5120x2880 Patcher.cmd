@echo off
setlocal DisableDelayedExpansion
title A.O.T. 3 5120x2880 Patch
set "patcher=%~dp0..\resolution-patcher\AOT3-Resolution.ps1"
if not exist "%patcher%" (
    echo Extract the full GitHub repository ZIP before running this launcher.
    pause
    exit /b 1
)
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy RemoteSigned -File "%patcher%" -Resolution 5120x2880
if errorlevel 1 (
    echo.
    echo The patcher could not start. See the repository README for instructions.
    pause
    exit /b 1
)
