================================================================================
           PLUG-AND-PLAY OFFLINE AI CODING ASSISTANT (USB PENDRIVE)
================================================================================

Welcome! This drive contains a fully offline, private AI coding assistant.
When you plug this USB into any computer, you can double-click one file and
start writing code with an AI running locally in your browser.

- 100% Offline: No internet connection required after initial setup.
- 100% Private: Server listens strictly on localhost (127.0.0.1:8080).
- Zero Installation: Leaves no files, drivers, or software on the host computer.
- Low-End PC Friendly: Runs on modest machines with 4 GB RAM and no graphics card (GPU).


================================================================================
TABLE OF CONTENTS
================================================================================
1. Preparing Your USB Pendrive (exFAT Format)
2. One-Time Setup (Run Once With Internet)
3. How to Launch on Each Operating System
4. Swapping Models (Customizing .gguf Files)
5. Modifying the System Prompt
6. Important Limitations to Understand
7. Troubleshooting Common Issues


================================================================================
1. PREPARING YOUR USB PENDRIVE (exFAT FORMAT)
================================================================================
To ensure your USB drive works across Windows, macOS, and Linux computers,
format it with the exFAT filesystem before copying these files.

Why exFAT?
- FAT32 has a 4 GB file size limit and fails on large models.
- NTFS is read-only on macOS by default.
- exFAT is natively read/write supported on Windows, macOS, and Linux.

How to Format as exFAT:
- Windows:
  1. Plug in the USB drive.
  2. Open "This PC", right-click the USB drive icon, and choose "Format...".
  3. Under "File system", choose "exFAT".
  4. Allocation unit size: Default (e.g. 128 KB).
  5. Click "Start".
- macOS:
  1. Open "Disk Utility" (Cmd + Space, type Disk Utility).
  2. Select your USB drive in the sidebar.
  3. Click "Erase" at the top.
  4. Under "Format", choose "ExFAT" and Scheme "Master Boot Record" (or GUID).
  5. Click "Erase".
- Linux:
  1. Open "Disks" or run in terminal:
     sudo mkfs.exfat /dev/sdX1 (replace sdX1 with your USB partition).


================================================================================
2. ONE-TIME SETUP (RUN ONCE WITH INTERNET)
================================================================================
Before you take this USB offline, you must download the engine and models once.
We provide an automated setup script that uses ONLY standard Python 3.

Steps:
1. Connect your computer to the internet.
2. Open a terminal or Command Prompt in the USB folder.
3. Run:
     python setup/download_assets.py
   (On macOS or Linux, use: python3 setup/download_assets.py)

What this script does:
- Downloads the official Qwen2.5-Coder 1.5B Instruct model (~1.04 GB) into models/
- Downloads the official Qwen2.5-Coder 0.5B fallback model (~468 MB) into models/
- Downloads the official Mozilla llamafile engine into bin/
- Verifies all file sizes and SHA-256 checksums.
- Automatically resumes if interrupted or disconnected.
- Skips files that already exist.

Once complete, your USB drive is 100% self-sufficient and never needs internet again!


================================================================================
3. HOW TO LAUNCH ON EACH OPERATING SYSTEM
================================================================================
Plug the USB into any host PC and run the appropriate launcher:

--- WINDOWS ---
1. Open the USB drive in File Explorer.
2. Double-click "run-windows.bat".
3. A black command window will appear and show the loading progress.
4. Your default web browser will open automatically to http://127.0.0.1:8080/
5. Start chatting! Keep the black command window open while working.
   When done, simply close the browser and command window.

--- macOS ---
1. Open the USB drive in Finder.
2. Double-click "run-mac.command".
3. Terminal will open, strip quarantine flags, and boot the server.
4. Your default browser opens automatically to http://127.0.0.1:8080/
5. If macOS Gatekeeper blocks it on the first run, see Section 7 below.

--- LINUX ---
1. Open the USB drive in your file manager or terminal.
2. Double-click or run from terminal:
     ./run-linux.sh
3. Your default browser opens automatically to http://127.0.0.1:8080/


================================================================================
4. MODEL SIZES AND SPEED OPTIMIZATIONS (GGUF FILES)
================================================================================
The USB assistant supports three tiers of code models:
- Recommended (4 GB RAM) : Qwen2.5-Coder 1.5B Instruct (Q4_K_M, ~1.04 GB)
- High Capacity Option  : Qwen2.5-Coder 3B Instruct (Q4_K_M, ~2.0 GB)
- Ultra-Low RAM Fallback: Qwen2.5-Coder 0.5B Instruct (Q4_K_M, ~468 MB)

Why 1.5B is the Sweet Spot for 4 GB RAM:
- On a 4 GB RAM PC, the Windows OS uses ~1.8 to 2.2 GB of RAM.
- The 1.5B model requires ~1.1 GB in RAM. Together with system usage, total RAM
  stays around 3.2 GB, preventing slow disk-paging (swapping) while delivering
  high-quality code generation.
- The 0.5B model is tiny, but lacks reasoning and can generate rambling text.
- The 3B model (~2.0 GB) can be downloaded via:
    python setup/download_assets.py --include-3b
  (Note: Close other applications when running 3B on a 4 GB machine).

Why Inference Speed is Now Much Faster:
1. Thread Count Optimization: Blindly using all logical CPU cores (e.g. 16 or 20)
   causes CPU cache thrashing and saturates RAM bus bandwidth. The launchers
   now automatically cap generation threads to the optimal physical sweet spot
   (4-6 threads), yielding 2x to 4x faster token generation!
2. Code-First Output: The prompt now strictly instructs the model to output
   the markdown code block on Token #1, eliminating delays from introductory
   conversational filler.


================================================================================
5. MODIFYING THE SYSTEM PROMPT & WEB UI
================================================================================
The assistant's instructions are controlled by:
  system_prompt.txt

By default, it enforces:
- Outputting the code block FIRST with zero chit-chat or introductory text.
- Follow up with at most 2 sentences of explanation after the code block.
- Standard libraries only for Python; single self-contained files for Java/HTML.

The USB includes a dedicated offline Web UI (in web/index.html) that:
- Connects directly to the local llamafile server.
- Automatically passes your system prompt with every message.
- Provides token-by-token streaming and a 1-click "Copy Code" button.
- Lets you edit the system prompt live via the "Settings" drawer.


================================================================================
6. IMPORTANT LIMITATIONS TO UNDERSTAND
================================================================================
Please keep these realistic constraints in mind:

1. Double-Click Required (No AutoRun):
   Modern operating systems (Windows 10/11, macOS, Linux) completely disable
   USB autorun for security reasons. Users must double-click the launcher.

2. 4 GB Executable Limit:
   Some file packaging tools attempt to create a single giant executable file.
   Windows executables over 4 GB cannot run. We deliberately separate the
   engine binary (in bin/) and model weights (in models/) to guarantee
   universal compatibility.

3. Locked-Down School or Enterprise PCs:
   Certain organization-managed PCs have Group Policy (GPO) or endpoint security
   (e.g., CrowdStrike, Carbon Black) that blocks executing ANY program from
   removable USB drives.
   Workaround: If permitted, copy the entire USB folder to your local Desktop
   or C:\Users\Public\, then run the launcher from there.


================================================================================
7. TROUBLESHOOTING COMMON ISSUES
================================================================================

[+] Windows SmartScreen: "Windows protected your PC"
    Cause: The binary is an open-source tool downloaded from GitHub without an
           expensive corporate Microsoft EV code-signing certificate.
    Fix: Click "More info", then click the "Run anyway" button.

[+] macOS Gatekeeper: "Cannot be opened because developer cannot be verified"
    Cause: Apple blocks non-App Store executables downloaded from the web.
    Fix 1: Open System Settings -> Privacy & Security. Scroll down to the
           Security section; click "Allow Anyway" next to the blocked binary.
    Fix 2: Run in Terminal:
           xattr -d com.apple.quarantine bin/*

[+] Linux: "Permission denied" when running launcher
    Cause: Many Linux distributions auto-mount removable USB drives with the
           'noexec' flag, which prevents running scripts or binaries.
    Fix: Remount the USB with execution permissions:
           sudo mount -o remount,exec /media/$USER/<USB_NAME>
         Or copy the folder to ~/Desktop/ and run from there.

[+] Slow First Load / Generating Takes A Moment
    Cause: On low-end PCs without GPUs, the model runs entirely on CPU cores.
           Loading 1 GB from USB into RAM takes 5 to 15 seconds.
    Tip: For best speed, use a USB 3.0/3.1 port (blue connector) rather than
         an old USB 2.0 port.

[+] Out Of Memory (OOM) Error
    Cause: The host PC has less than ~1.5 GB of free RAM available.
    Fix: The launcher will automatically detect this and switch to the
         0.5B fallback model. To help, close high-memory applications
         (such as Google Chrome, Spotify, or games) before launching.
