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

[Features](#features) • [Quick Start](#quick-start) • [Launch](#launching-on-your-os) • [Models](#models) • [Customize](#customizing) • [Limits](#limitations) • [Troubleshooting](#troubleshooting)

</div>

---

## Features

| Feature | Details |
|---|---|
| **Plug & Play** | One double-click launches the server and opens your browser |
| **100% Private** | Server listens strictly on `127.0.0.1:8080`, nothing leaves your machine |
| **100% Offline** | No internet needed after the one-time setup |
| **Zero Installation** | Leaves no files, drivers, or software on the host computer |
| **Low-End Friendly** | Runs on 4 GB RAM with no GPU |
| **Cross-Platform** | Windows, macOS, and Linux from the same drive |

---

## Quick Start

```mermaid
flowchart LR
    A[Format USB<br/>exFAT] --> B[Run setup once<br/>with internet]
    B --> C[Plug into any PC]
    C --> D[Double-click launcher]
    D --> E[Code with AI<br/>in your browser]
