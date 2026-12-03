<div align="center">

<img src="assets/banner.svg" alt="Plug-and-Play Offline AI Coding Assistant" width="100%"/>

<br/>

**A fully offline, private AI coding assistant that lives on a USB pendrive.**
Plug in, double-click one file, and start coding with an AI running locally in your browser.

<br/>

![Offline](https://img.shields.io/badge/100%25-Offline-22c55e?style=for-the-badge)
![Private](https://img.shields.io/badge/100%25-Private-8b5cf6?style=for-the-badge)
![Zero Install](https://img.shields.io/badge/Zero-Install-06b6d4?style=for-the-badge)
![RAM](https://img.shields.io/badge/Runs%20on-4%20GB%20RAM-f59e0b?style=for-the-badge)

![Windows](https://img.shields.io/badge/Windows-0078D6?style=flat-square&logo=windows&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-000000?style=flat-square&logo=apple&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=flat-square&logo=linux&logoColor=black)
![Python](https://img.shields.io/badge/Setup-Python%203-3776AB?style=flat-square&logo=python&logoColor=white)
![Model](https://img.shields.io/badge/Model-Qwen2.5--Coder-6366f1?style=flat-square)

[Features](#-features) • [Quick Start](#-quick-start) • [Launch](#-launching-on-your-os) • [Models](#-models) • [Customize](#-customizing) • [Limits](#-limitations) • [Troubleshooting](#-troubleshooting)

</div>

---

## ✨ Features

| | Feature | Details |
|---|---|---|
| 🔌 | **Plug & Play** | One double-click launches the server and opens your browser |
| 🔒 | **100% Private** | Server listens strictly on `127.0.0.1:8080`, nothing leaves your machine |
| 📴 | **100% Offline** | No internet needed after the one-time setup |
| 🧼 | **Zero Installation** | Leaves no files, drivers, or software on the host computer |
| 🐢 | **Low-End Friendly** | Runs on 4 GB RAM with no GPU |
| 🖥️ | **Cross-Platform** | Windows, macOS, and Linux from the same drive |

---

## 🚀 Quick Start

```mermaid
flowchart LR
    A[💾 Format USB<br/>exFAT] --> B[🌐 Run setup once<br/>with internet]
    B --> C[🔌 Plug into any PC]
    C --> D[🖱️ Double-click launcher]
    D --> E[💬 Code with AI<br/>in your browser]
```

### 1️⃣ Prepare the pendrive (exFAT)

Format the USB as **exFAT** so it works on every OS.

> **Why exFAT?** FAT32 has a 4 GB file limit and fails on large models. NTFS is read-only on macOS by default. exFAT is read/write everywhere.

<details>
<summary><b>🪟 Windows</b></summary>


1. Plug in the USB drive.
2. Open **This PC**, right-click the drive, choose **Format...**
3. File system: **exFAT**
4. Allocation unit size: **Default**
5. Click **Start**

</details>

<details>
<summary><b>🍎 macOS</b></summary>


1. Open **Disk Utility** (`Cmd + Space`, type *Disk Utility*)
2. Select your USB drive in the sidebar
3. Click **Erase**
4. Format: **ExFAT**, Scheme: **Master Boot Record** (or GUID)
5. Click **Erase**

</details>

<details>
<summary><b>🐧 Linux</b></summary>

```bash
sudo mkfs.exfat /dev/sdX1   # replace sdX1 with your USB partition
```

</details>

### 2️⃣ One-time setup (needs internet)

Connect to the internet, then:

| OS | How to run setup |
|----|------------------|
| 🪟 **Windows** | Simply double-click **`setup-windows.bat`** |
| 🍎 🐧 **macOS / Linux** | Open a terminal in the USB folder and run `python3 setup/download_assets.py` |

<details>
<summary><b>Prefer the terminal on Windows?</b></summary>

```bash
python setup/download_assets.py
```

</details>

The script uses **only standard Python 3** and will:


- ⬇️ Download **Qwen2.5-Coder 1.5B Instruct** (~1.04 GB) into `models/`
- ⬇️ Download **Qwen2.5-Coder 0.5B** fallback (~468 MB) into `models/`
- ⬇️ Download the official **Mozilla llamafile** engine into `bin/`
- ✅ Verify file sizes and SHA-256 checksums
- 🔁 Auto-resume if interrupted, and skip files that already exist

> 🎉 After this, your USB is fully self-sufficient and never needs internet again.

---

## 🖱️ Launching on Your OS

| OS | Double-click | What happens |
|----|--------------|--------------|
| 🪟 **Windows** | `run-windows.bat` | A command window shows loading progress, then your browser opens |
| 🍎 **macOS** | `run-mac.command` | Terminal strips quarantine flags, boots the server, opens your browser |
| 🐧 **Linux** | `./run-linux.sh` | Server starts and your browser opens |

Your browser opens automatically at **http://127.0.0.1:8080/**

> ⚠️ Keep the command window open while working. When you're done, close the browser and the command window.
> 🍎 If macOS Gatekeeper blocks the first run, see [Troubleshooting](#-troubleshooting).

---

## 🧠 Models

| Tier | Model | Size | Best for |
|------|-------|------|----------|
| ⭐ **Recommended** | Qwen2.5-Coder **1.5B** Instruct (Q4_K_M) | ~1.04 GB | 4 GB RAM machines |
| 💪 **High capacity** | Qwen2.5-Coder **3B** Instruct (Q4_K_M) | ~2.0 GB | Machines with more headroom |
| 🪶 **Ultra-low RAM** | Qwen2.5-Coder **0.5B** Instruct (Q4_K_M) | ~468 MB | Very tight memory |

```bash
# Optional: download the 3B model
python setup/download_assets.py --include-3b
```

> 💡 Close other applications when running 3B on a 4 GB machine.

<details>
<summary><b>🎯 Why 1.5B is the sweet spot for 4 GB RAM</b></summary>


- Windows itself uses roughly 1.8 to 2.2 GB of RAM.
- The 1.5B model needs about 1.1 GB, keeping the total near **3.2 GB** and avoiding slow disk swapping.
- The 0.5B model is tiny but lacks reasoning and can ramble.

</details>

### ⚡ Speed optimizations


- **Thread tuning:** Using every logical core (16 or 20) causes cache thrashing and saturates memory bandwidth. Launchers now cap generation threads at the physical sweet spot (**4 to 6**), giving roughly **2x to 4x faster** token generation.
- **Code-first output:** The prompt makes the model emit the code block on token #1, skipping conversational filler.

---

## 🎛️ Customizing

The assistant's behavior is controlled by `system_prompt.txt`. By default it enforces:


- 💻 Code block **first**, with zero chit-chat
- 📝 At most **2 sentences** of explanation after the code
- 📦 Standard libraries only for Python; single self-contained files for Java/HTML

### 🌐 Built-in offline Web UI (`web/index.html`)


- 🔗 Connects directly to the local llamafile server
- 📨 Sends your system prompt with every message
- 🌊 Token-by-token streaming
- 📋 One-click **Copy Code** button
- ⚙️ Edit the system prompt live from the **Settings** drawer

---

## 🚧 Limitations

| # | Limitation | Why |
|---|------------|-----|
| 1 | **Double-click required** | Windows 10/11, macOS and Linux disable USB autorun for security |
| 2 | **4 GB executable limit** | Windows can't run executables over 4 GB, so the engine (`bin/`) and model weights (`models/`) are kept separate |
| 3 | **Locked-down PCs** | School or enterprise machines with GPO or endpoint security (CrowdStrike, Carbon Black) may block running programs from USB |

> 🛠️ **Workaround for #3:** If permitted, copy the whole USB folder to your Desktop or `C:\Users\Public\` and run the launcher from there.

---

## 🩺 Troubleshooting

<details>
<summary><b>🪟 Windows SmartScreen: "Windows protected your PC"</b></summary>

**Cause:** The binary is an open-source tool from GitHub without an expensive Microsoft EV code-signing certificate.

**Fix:** Click **More info**, then **Run anyway**.

</details>

<details>
<summary><b>🍎 macOS Gatekeeper: "Cannot be opened because developer cannot be verified"</b></summary>

**Cause:** Apple blocks non-App Store executables downloaded from the web.

**Fix 1:** Open **System Settings → Privacy & Security**, scroll to **Security**, and click **Allow Anyway** next to the blocked binary.

**Fix 2:** Run in Terminal:

```bash
xattr -d com.apple.quarantine bin/*
```

</details>

<details>
<summary><b>🐧 Linux: "Permission denied" when running the launcher</b></summary>

**Cause:** Many distros auto-mount USB drives with the `noexec` flag.

**Fix:** Remount with execute permission:

```bash
sudo mount -o remount,exec /media/$USER/<USB_NAME>
```

Or copy the folder to `~/Desktop/` and run it from there.

</details>

<details>
<summary><b>🐌 Slow first load or generation</b></summary>

**Cause:** Without a GPU, the model runs entirely on CPU, and loading ~1 GB from USB into RAM takes 5 to 15 seconds.

**Tip:** Use a USB 3.0/3.1 port (blue connector) instead of USB 2.0.

</details>

<details>
<summary><b>💥 Out Of Memory (OOM) error</b></summary>

**Cause:** The host PC has less than ~1.5 GB of free RAM.

**Fix:** The launcher detects this and automatically switches to the 0.5B fallback model. Close memory-hungry apps (Chrome, Spotify, games) before launching.

</details>

---

<div align="center">

**Made for coders who want AI anywhere, without the cloud.** 🔌

</div>
