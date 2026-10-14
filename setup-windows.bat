@echo off
setlocal EnableDelayedExpansion

REM ============================================================================
REM Offline AI Coding Assistant - Windows Automated Setup & Asset Downloader
REM ============================================================================
REM - Automatically downloads the offline engine (llamafile) and AI models.
REM - Requires an internet connection during this one-time setup step.
REM ============================================================================

title Offline AI Coding Assistant - Setup

set "ROOT=%~dp0"
cd /d "%ROOT%"

set "NO_PAUSE=0"
for %%A in (%*) do (
    if "%%A"=="--no-pause" set "NO_PAUSE=1"
)

echo ============================================================
echo   OFFLINE AI CODING ASSISTANT - ONE-TIME SETUP
echo ============================================================
echo This script downloads the local inference engine and coding
echo models to your USB drive so it can run 100%% offline.
echo ============================================================
echo.

REM 1. Check for Python installation
set "PYTHON_CMD="

python --version >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set "PYTHON_CMD=python"
) else (
    py --version >nul 2>&1
    if %ERRORLEVEL% EQU 0 (
        set "PYTHON_CMD=py"
    )
)

if not defined PYTHON_CMD (
    echo [ERROR] Python 3 was not found on this computer.
    echo.
    echo Python is only needed once to download and verify the files.
    echo Please install Python 3 by:
    echo   1. Downloading it from https://www.python.org/downloads/
    echo   2. Or running in Command Prompt/PowerShell: winget install Python.Python.3.12
    echo.
    echo Ensure "Add python.exe to PATH" is checked during installation.
    echo.
    if %NO_PAUSE% EQU 0 pause
    exit /b 1
)

echo [i] Python detected: 
%PYTHON_CMD% --version
echo.
echo [i] Starting automated asset download...
echo.

REM 2. Run the downloader script
"%PYTHON_CMD%" "%ROOT%setup\download_assets.py"

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ============================================================
    echo   [ERROR] Download was interrupted or encountered an issue.
    echo ============================================================
    echo You can re-run this script anytime; it will resume from where
    echo it left off.
    echo.
    if %NO_PAUSE% EQU 0 pause
    exit /b 1
)

echo.
echo ============================================================
echo   SETUP COMPLETE!
echo ============================================================
echo All offline engine binaries and AI models have been downloaded
echo and verified successfully.
echo.
echo You can now run the assistant anytime by double-clicking:
echo   run-windows.bat
echo (No internet connection is required!)
echo ============================================================
echo.

if %NO_PAUSE% EQU 0 (
    echo Press any key to exit...
    pause >nul
)

exit /b 0
