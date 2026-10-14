@echo off
setlocal EnableDelayedExpansion

REM ============================================================================
REM Plug-and-Play Offline AI Coding Assistant (Windows Launcher)
REM ============================================================================
REM - Runs completely offline directly from the USB drive.
REM - No host machine installation, Python, or administrative rights required.
REM - Automatically detects USB drive letter and handles folder paths with spaces.
REM ============================================================================

title Offline AI Coding Assistant (USB)

REM 1. Detect current directory (root of USB drive)
set "ROOT=%~dp0"
cd /d "%ROOT%"

echo ============================================================
echo   OFFLINE AI CODING ASSISTANT (USB Pendrive Edition)
echo ============================================================
echo   Target: Offline, low-memory local code generation
echo   Host  : Localhost only (127.0.0.1:8080) - 100%% Private
echo ============================================================
echo.

REM 2. Detect CPU cores for automatic thread configuration
set "THREADS=%NUMBER_OF_PROCESSORS%"
if "%THREADS%"=="" set "THREADS=4"
if %THREADS% LEQ 0 set "THREADS=4"
REM Cap CPU threads to 4-6 physical cores to avoid memory bandwidth saturation and cache thrashing
if %THREADS% GTR 6 set "THREADS=6"
echo [i] Detected %NUMBER_OF_PROCESSORS% logical CPU cores. Setting optimal threads to %THREADS% for maximum RAM throughput.

REM 3. Read system prompt
set "PROMPT_FILE=%ROOT%system_prompt.txt"
if exist "%PROMPT_FILE%" (
    echo [i] Reading system prompt from system_prompt.txt...
    REM Copy to clipboard for easy pasting into UI if desired
    clip < "%PROMPT_FILE%" >nul 2>&1
    echo [i] Strict 'code first' system prompt loaded and copied to clipboard.
) else (
    echo [!] WARNING: system_prompt.txt not found. Continuing with engine default.
)

REM 4. Locate inference engine binary in bin\
set "ENGINE="
if exist "%ROOT%bin\llamafile.exe" (
    set "ENGINE=%ROOT%bin\llamafile.exe"
) else if exist "%ROOT%bin\llamafile-windows.exe" (
    set "ENGINE=%ROOT%bin\llamafile-windows.exe"
) else if exist "%ROOT%bin\windows\llamafile.exe" (
    set "ENGINE=%ROOT%bin\windows\llamafile.exe"
) else if exist "%ROOT%bin\llama-server.exe" (
    set "ENGINE=%ROOT%bin\llama-server.exe"
) else if exist "%ROOT%bin\llamafile" (
    REM On Windows, APE binary needs .exe extension to launch via Windows shell
    echo [i] Creating executable link bin\llamafile.exe from portable binary...
    copy /b "%ROOT%bin\llamafile" "%ROOT%bin\llamafile.exe" >nul 2>&1
    if exist "%ROOT%bin\llamafile.exe" set "ENGINE=%ROOT%bin\llamafile.exe"
)

if not defined ENGINE (
    echo.
    echo ============================================================
    echo   SETUP REQUIRED: Engine binary not found in 'bin\'
    echo ============================================================
    echo The offline engine binary was not found in the 'bin\' folder.
    echo.
    set "DO_SETUP="
    set /p "DO_SETUP=Would you like to automatically download assets now? [Y/n]: "
    if "!DO_SETUP!"=="" set "DO_SETUP=Y"
    if /i "!DO_SETUP!"=="Y" (
        call "%ROOT%setup-windows.bat" --no-pause
        if exist "%ROOT%bin\llamafile.exe" (
            set "ENGINE=%ROOT%bin\llamafile.exe"
        ) else if exist "%ROOT%bin\llamafile" (
            copy /b "%ROOT%bin\llamafile" "%ROOT%bin\llamafile.exe" >nul 2>&1
            if exist "%ROOT%bin\llamafile.exe" set "ENGINE=%ROOT%bin\llamafile.exe"
        )
    )
    if not defined ENGINE (
        echo.
        echo [ERROR] Engine is still missing.
        echo To fix manually: Connect to the internet and run setup-windows.bat
        echo.
        echo Press any key to exit...
        pause >nul
        exit /b 1
    )
)

echo [i] Using engine: %ENGINE%

REM 5. Identify primary and fallback models
set "MODEL_3B=%ROOT%models\qwen2.5-coder-3b-instruct-q4_k_m.gguf"
set "MODEL_15B=%ROOT%models\qwen2.5-coder-1.5b-instruct-q4_k_m.gguf"
set "MODEL_05B=%ROOT%models\qwen2.5-coder-0.5b-instruct-q4_k_m.gguf"
set "SELECTED_MODEL="
set "IS_FALLBACK=0"

if exist "%MODEL_3B%" (
    set "SELECTED_MODEL=%MODEL_3B%"
    set "MODEL_NAME=Qwen2.5-Coder-3B [High Capacity]"
) else if exist "%MODEL_15B%" (
    set "SELECTED_MODEL=%MODEL_15B%"
    set "MODEL_NAME=Qwen2.5-Coder-1.5B [Recommended for 4GB RAM]"
) else if exist "%MODEL_05B%" (
    set "SELECTED_MODEL=%MODEL_05B%"
    set "MODEL_NAME=Qwen2.5-Coder-0.5B [Lightweight Fallback]"
    set "IS_FALLBACK=1"
) else (
    REM Check if the user placed any custom .gguf model in models/
    for %%F in ("%ROOT%models\*.gguf") do (
        if not defined SELECTED_MODEL (
            set "SELECTED_MODEL=%%F"
            set "MODEL_NAME=%%~nxF [Custom]"
        )
    )
)

if not defined SELECTED_MODEL (
    echo.
    echo ============================================================
    echo   SETUP REQUIRED: No model file found in 'models\'
    echo ============================================================
    echo Could not find any .gguf model file in the 'models\' folder.
    echo.
    set "DO_SETUP="
    set /p "DO_SETUP=Would you like to automatically download models now? [Y/n]: "
    if "!DO_SETUP!"=="" set "DO_SETUP=Y"
    if /i "!DO_SETUP!"=="Y" (
        call "%ROOT%setup-windows.bat" --no-pause
        if exist "%MODEL_3B%" (
            set "SELECTED_MODEL=%MODEL_3B%"
            set "MODEL_NAME=Qwen2.5-Coder-3B [High Capacity]"
        ) else if exist "%MODEL_15B%" (
            set "SELECTED_MODEL=%MODEL_15B%"
            set "MODEL_NAME=Qwen2.5-Coder-1.5B [Recommended for 4GB RAM]"
        ) else if exist "%MODEL_05B%" (
            set "SELECTED_MODEL=%MODEL_05B%"
            set "MODEL_NAME=Qwen2.5-Coder-0.5B [Lightweight Fallback]"
            set "IS_FALLBACK=1"
        )
    )
    if not defined SELECTED_MODEL (
        echo.
        echo [ERROR] Model is still missing.
        echo To fix manually: Connect to the internet and run setup-windows.bat
        echo.
        echo Press any key to exit...
        pause >nul
        exit /b 1
    )
)

:LAUNCH_MODEL
echo.
echo ------------------------------------------------------------
echo Loading Model: %MODEL_NAME%
echo Path         : %SELECTED_MODEL%
echo Context Size : 2048 tokens
echo Threads      : %THREADS% [optimized for memory throughput]
echo Temperature  : 0.3 [precise code generation]
echo Host Binding : 127.0.0.1 [Localhost only]
echo ------------------------------------------------------------
echo [i] Starting local server at http://127.0.0.1:8080/ ...
echo [i] The browser will open automatically once the model is loaded.
echo [i] NOTE: Loading into RAM may take 5 to 15 seconds on low-end PCs.
echo.

REM 6. Launch background browser opener that polls port 8080
start "OfflineAI_BrowserOpener" /min cmd /c "for /l %%i in (1,1,45) do (curl -s -m 1 http://127.0.0.1:8080/ >nul 2>&1 && (start http://127.0.0.1:8080/ & exit) || ping 127.0.0.1 -n 2 >nul)"

REM 7. Prepare arguments
set ARGS=--server --host 127.0.0.1 --port 8080 -c 2048 -t %THREADS% --temp 0.3 -m "%SELECTED_MODEL%"
if exist "%ROOT%web\index.html" (
    set ARGS=!ARGS! --path "%ROOT%web"
)

REM Run the engine
"%ENGINE%" !ARGS!
set "EXIT_CODE=%ERRORLEVEL%"

REM 8. Error handling and Automatic Fallback logic
if %EXIT_CODE% NEQ 0 (
    if "%SELECTED_MODEL%"=="%MODEL_3B%" if exist "%MODEL_15B%" (
        echo.
        echo ============================================================
        echo   [!] NOTICE: 3B MODEL FAILED TO RUN [EXIT CODE: %EXIT_CODE%]
        echo ============================================================
        echo The 3B model ran out of memory [RAM] or was interrupted.
        echo Automatically falling back to the 1.5B model...
        echo ============================================================
        echo.
        set "SELECTED_MODEL=%MODEL_15B%"
        set "MODEL_NAME=Qwen2.5-Coder-1.5B [Recommended for 4GB RAM]"
        timeout /t 3 >nul
        goto :LAUNCH_MODEL
    )
    if "%SELECTED_MODEL%"=="%MODEL_15B%" if exist "%MODEL_05B%" (
        echo.
        echo ============================================================
        echo   [!] NOTICE: 1.5B MODEL FAILED TO RUN [EXIT CODE: %EXIT_CODE%]
        echo ============================================================
        echo The 1.5B model ran out of memory [RAM] or was interrupted.
        echo Automatically falling back to the 0.5B model...
        echo ============================================================
        echo.
        set "SELECTED_MODEL=%MODEL_05B%"
        set "MODEL_NAME=Qwen2.5-Coder-0.5B [Lightweight Fallback]"
        set "IS_FALLBACK=1"
        timeout /t 3 >nul
        goto :LAUNCH_MODEL
    )

    echo.
    echo ============================================================
    echo   SERVER TERMINATED OR FAILED TO START [CODE: %EXIT_CODE%]
    echo ============================================================
    echo Troubleshooting tips:
    echo 1. Out of RAM: Close memory-heavy apps [browsers, Discord, games]
    echo    and double-click run-windows.bat again.
    echo 2. Blocked by Antivirus / Windows SmartScreen:
    echo    If Windows SmartScreen showed a popup, click 'More info'
    echo    and select 'Run anyway'.
    echo 3. Locked-down PC: Some school or office computers disable running
    echo    executables directly from removable USB drives.
    echo    If so, copy the folder to C:\Users\Public\ or Desktop first.
    echo.
    echo Press any key to close...
    pause >nul
)

exit /b %EXIT_CODE%
