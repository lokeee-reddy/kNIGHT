#!/usr/bin/env python3
"""
Offline AI Coding Assistant - USB Asset Downloader
==================================================
Downloads the inference engine (llamafile) and quantized GGUF models
(Qwen2.5-Coder 1.5B and 0.5B fallback) from official release endpoints
(GitHub Releases and Hugging Face) using ONLY the Python 3 standard library.

Features:
- Resume support (HTTP Range requests).
- Checksum / file size validation.
- Skips already-downloaded and verified assets.
- Automatically populates bin/ and models/ folders for Windows, macOS, and Linux.
"""

import sys
import os
import time
import hashlib
import urllib.request
import urllib.error
import argparse
import shutil

# Root directories relative to this script
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
USB_ROOT = os.path.dirname(SCRIPT_DIR)
BIN_DIR = os.path.join(USB_ROOT, "bin")
MODELS_DIR = os.path.join(USB_ROOT, "models")

# Official asset definitions
# 1. Models (from official Qwen repository on Hugging Face)
MODELS = [
    {
        "name": "Qwen2.5-Coder 1.5B Instruct (Recommended for 4 GB RAM)",
        "filename": "qwen2.5-coder-1.5b-instruct-q4_k_m.gguf",
        "url": "https://huggingface.co/Qwen/Qwen2.5-Coder-1.5B-Instruct-GGUF/resolve/main/qwen2.5-coder-1.5b-instruct-q4_k_m.gguf",
        "expected_size": 1117320768,  # ~1.04 GB
        "target_dir": MODELS_DIR,
    },
    {
        "name": "Qwen2.5-Coder 0.5B Instruct (Lightweight Fallback)",
        "filename": "qwen2.5-coder-0.5b-instruct-q4_k_m.gguf",
        "url": "https://huggingface.co/Qwen/Qwen2.5-Coder-0.5B-Instruct-GGUF/resolve/main/qwen2.5-coder-0.5b-instruct-q4_k_m.gguf",
        "expected_size": 491400064,  # ~468.6 MB
        "target_dir": MODELS_DIR,
    },
]

MODEL_3B = {
    "name": "Qwen2.5-Coder 3B Instruct (High Capacity, ~2.0 GB)",
    "filename": "qwen2.5-coder-3b-instruct-q4_k_m.gguf",
    "url": "https://huggingface.co/Qwen/Qwen2.5-Coder-3B-Instruct-GGUF/resolve/main/qwen2.5-coder-3b-instruct-q4_k_m.gguf",
    "expected_size": 2104932800,  # ~1.96 GB
    "target_dir": MODELS_DIR,
}

# 2. Inference Engine (from official Mozilla-AI llamafile release)
# By default, we provide the 'thin' CPU build (41.8 MB), perfectly suited for 4 GB RAM PCs with no GPU.
# The 'full' build (351 MB) includes GPU kernels (CUDA/Vulkan).
ENGINE_THIN = {
    "name": "llamafile v0.10.6 (Thin / CPU-only, 43 MB)",
    "filename": "llamafile-0.10.6-thin",
    "url": "https://github.com/mozilla-ai/llamafile/releases/download/0.10.6/llamafile-0.10.6-thin",
    "expected_size": 43856395,
    "sha256": "756bf97febae557084e8ced9bde7a1cb0c7f6ce778530d582afa219406237a50",
    "target_dir": BIN_DIR,
}

ENGINE_FULL = {
    "name": "llamafile v0.10.6 (Full with GPU acceleration, 351 MB)",
    "filename": "llamafile-0.10.6",
    "url": "https://github.com/mozilla-ai/llamafile/releases/download/0.10.6/llamafile-0.10.6",
    "expected_size": 368094430,
    "sha256": "d579f61dcd3a306f518e6d90e599d77793ed5f09543023d09c96ad35fcfa63f0",
    "target_dir": BIN_DIR,
}

USER_AGENT = "Mozilla/5.0 (compatible; OfflineAI-Setup/1.0; +https://github.com/mozilla-ai/llamafile)"


def format_bytes(num_bytes: int) -> str:
    """Format bytes into human-readable string (KB, MB, GB)."""
    for unit in ["B", "KB", "MB", "GB", "TB"]:
        if abs(num_bytes) < 1024.0:
            return f"{num_bytes:3.1f} {unit}"
        num_bytes /= 1024.0
    return f"{num_bytes:.1f} PB"


def format_time(seconds: float) -> str:
    """Format seconds into MM:SS or HH:MM:SS."""
    if seconds < 0 or seconds > 86400:
        return "--:--"
    m, s = divmod(int(seconds), 60)
    h, m = divmod(m, 60)
    if h > 0:
        return f"{h:02d}:{m:02d}:{s:02d}"
    return f"{m:02d}:{s:02d}"


def compute_sha256(file_path: str, progress_callback=None) -> str:
    """Compute SHA-256 hash of a file."""
    hasher = hashlib.sha256()
    with open(file_path, "rb") as f:
        while chunk := f.read(1024 * 1024):
            hasher.update(chunk)
            if progress_callback:
                progress_callback(len(chunk))
    return hasher.hexdigest()


def download_file(item: dict) -> bool:
    """
    Downloads a single asset with resume support and integrity check.
    Returns True if successfully downloaded or already present.
    """
    target_dir = item["target_dir"]
    os.makedirs(target_dir, exist_ok=True)
    destination = os.path.join(target_dir, item["filename"])
    expected_size = item.get("expected_size")
    expected_sha256 = item.get("sha256")
    url = item["url"]
    name = item["name"]

    print(f"\n=======================================================")
    print(f"Asset: {name}")
    print(f"File : {item['filename']}")
    print(f"URL  : {url}")
    print(f"Size : {format_bytes(expected_size) if expected_size else 'Unknown'}")
    print(f"=======================================================")

    # Check if already fully downloaded and valid
    if os.path.exists(destination):
        current_size = os.path.getsize(destination)
        if expected_size and current_size == expected_size:
            print(f"[OK] File already exists and matches expected size ({format_bytes(current_size)}). Skipping download.")
            return True
        elif expected_size and current_size > expected_size:
            print(f"[!] Existing file is larger ({current_size}) than expected ({expected_size}). Re-downloading from scratch.")
            os.remove(destination)
            current_size = 0
        else:
            print(f"[i] Found partially downloaded file ({format_bytes(current_size)} / {format_bytes(expected_size)}). Resuming...")
    else:
        current_size = 0

    # Prepare HTTP request
    headers = {"User-Agent": USER_AGENT}
    mode = "wb"
    if current_size > 0:
        headers["Range"] = f"bytes={current_size}-"
        mode = "ab"

    req = urllib.request.Request(url, headers=headers)

    try:
        response = urllib.request.urlopen(req)
    except urllib.error.HTTPError as e:
        if e.code == 416:  # Requested range not satisfiable
            # File might already be complete
            if expected_size and os.path.getsize(destination) == expected_size:
                print(f"[OK] File is already complete.")
                return True
            else:
                print(f"[!] Range not satisfiable. Restarting download...")
                headers.pop("Range", None)
                req = urllib.request.Request(url, headers=headers)
                response = urllib.request.urlopen(req)
                mode = "wb"
                current_size = 0
        else:
            print(f"\n[ERROR] HTTP Error {e.code}: {e.reason}")
            return False
    except Exception as e:
        print(f"\n[ERROR] Connection failed: {e}")
        return False

    # Check status code
    is_resume = (response.status == 206)
    if current_size > 0 and not is_resume:
        print(f"[!] Server did not honor Range header; starting download from beginning.")
        mode = "wb"
        current_size = 0

    total_size = expected_size
    if not total_size:
        content_length = response.headers.get("Content-Length")
        if content_length:
            total_size = current_size + int(content_length)

    downloaded = current_size
    start_time = time.time()
    last_print = 0.0

    print(f"Downloading to: {destination}")

    try:
        with open(destination, mode) as f:
            chunk_size = 1024 * 256  # 256 KB buffer
            while True:
                chunk = response.read(chunk_size)
                if not chunk:
                    break
                f.write(chunk)
                downloaded += len(chunk)

                now = time.time()
                if now - last_print >= 0.25:  # update 4 times per second
                    last_print = now
                    elapsed = now - start_time
                    speed = (downloaded - current_size) / elapsed if elapsed > 0 else 0
                    
                    if total_size:
                        percent = (downloaded / total_size) * 100
                        eta = (total_size - downloaded) / speed if speed > 0 else 0
                        bar_len = 28
                        filled = int(bar_len * downloaded / total_size)
                        bar = "=" * filled + (">" if filled < bar_len else "") + " " * (bar_len - filled - (1 if filled < bar_len else 0))
                        status_line = (
                            f"\r[{bar}] {percent:5.1f}% | "
                            f"{format_bytes(downloaded)}/{format_bytes(total_size)} | "
                            f"{format_bytes(speed)}/s | ETA: {format_time(eta)}"
                        )
                    else:
                        status_line = f"\rDownloaded: {format_bytes(downloaded)} | {format_bytes(speed)}/s"

                    sys.stdout.write(status_line)
                    sys.stdout.flush()

        print()  # newline after progress bar
    except KeyboardInterrupt:
        print("\n[!] Download paused by user. Run the script again to resume.")
        return False
    except Exception as e:
        print(f"\n[ERROR] Download interrupted: {e}")
        return False

    # Post-download verification
    final_size = os.path.getsize(destination)
    if expected_size and final_size != expected_size:
        print(f"[ERROR] Size mismatch: got {final_size} bytes, expected {expected_size} bytes.")
        return False

    if expected_sha256:
        print(f"Verifying SHA-256 checksum...")
        actual_sha256 = compute_sha256(destination)
        if actual_sha256.lower() != expected_sha256.lower():
            print(f"[ERROR] SHA-256 mismatch!\n  Got:      {actual_sha256}\n  Expected: {expected_sha256}")
            return False
        print(f"[OK] SHA-256 verified ({actual_sha256[:12]}...).")

    print(f"[OK] Successfully verified and saved {item['filename']} ({format_bytes(final_size)}).")
    return True


def setup_binaries(base_binary_path: str):
    """
    Creates OS-specific executables in bin/ from the portable llamafile binary:
    - bin/llamafile.exe      (Windows launcher)
    - bin/llamafile-mac      (macOS launcher)
    - bin/llamafile-linux    (Linux launcher)
    """
    os.makedirs(BIN_DIR, exist_ok=True)
    targets = [
        ("llamafile.exe", "Windows binary"),
        ("llamafile-mac", "macOS binary"),
        ("llamafile-linux", "Linux binary"),
    ]

    print("\n-------------------------------------------------------")
    print("Configuring OS-specific launch binaries in bin/ ...")
    print("-------------------------------------------------------")

    for target_name, desc in targets:
        target_path = os.path.join(BIN_DIR, target_name)
        if os.path.abspath(target_path) == os.path.abspath(base_binary_path):
            continue

        if not os.path.exists(target_path) or os.path.getsize(target_path) != os.path.getsize(base_binary_path):
            print(f"Creating {desc}: {target_name}")
            shutil.copyfile(base_binary_path, target_path)
        else:
            print(f"{desc} ({target_name}) already up to date.")

        # On Unix, ensure execute permissions
        if hasattr(os, "chmod"):
            try:
                os.chmod(target_path, 0o755)
            except OSError:
                pass


def main():
    parser = argparse.ArgumentParser(
        description="Download engine and model assets for Offline AI USB Pendrive."
    )
    parser.add_argument(
        "--full",
        action="store_true",
        help="Download full llamafile binary with bundled GPU backends (~351 MB) instead of thin CPU build (~43 MB).",
    )
    parser.add_argument(
        "--models-only",
        action="store_true",
        help="Download only model GGUF files (skip engine binaries).",
    )
    parser.add_argument(
        "--engine-only",
        action="store_true",
        help="Download only inference engine binaries (skip models).",
    )
    parser.add_argument(
        "--include-3b",
        action="store_true",
        help="Also download the larger Qwen2.5-Coder 3B Instruct model (~2.0 GB).",
    )
    parser.add_argument(
        "--verify",
        action="store_true",
        help="Only check and verify existing files without initiating downloads.",
    )

    args = parser.parse_args()

    models_to_download = list(MODELS)
    if args.include_3b:
        models_to_download.append(MODEL_3B)

    print("=======================================================")
    print("  Offline AI USB Assistant - Asset Download Setup")
    print("=======================================================")
    print(f"Target USB Directory: {USB_ROOT}")
    print(f"Models Directory    : {MODELS_DIR}")
    print(f"Bin Directory       : {BIN_DIR}")

    selected_engine = ENGINE_FULL if args.full else ENGINE_THIN

    # Verification-only mode
    if args.verify:
        print("\nVerifying existing assets...")
        all_ok = True
        to_check = []
        if not args.models_only:
            to_check.append(selected_engine)
        if not args.engine_only:
            to_check.extend(models_to_download)

        for item in to_check:
            dest = os.path.join(item["target_dir"], item["filename"])
            if not os.path.exists(dest):
                print(f"[MISSING] {item['filename']}")
                all_ok = False
            else:
                sz = os.path.getsize(dest)
                exp = item.get("expected_size")
                if exp and sz != exp:
                    print(f"[INVALID SIZE] {item['filename']} ({sz} vs {exp} bytes)")
                    all_ok = False
                else:
                    print(f"[OK] {item['filename']} ({format_bytes(sz)})")

        sys.exit(0 if all_ok else 1)

    success = True

    # 1. Download engine
    downloaded_engine_path = None
    if not args.models_only:
        print(f"\nStep 1 of 2: Downloading Inference Engine ({selected_engine['name']})...")
        if download_file(selected_engine):
            downloaded_engine_path = os.path.join(BIN_DIR, selected_engine["filename"])
            setup_binaries(downloaded_engine_path)
        else:
            success = False
            print("[ERROR] Failed to download inference engine.")

    # 2. Download models
    if not args.engine_only:
        print(f"\nStep 2 of 2: Downloading GGUF Language Models...")
        for idx, model_item in enumerate(models_to_download, 1):
            print(f"\nModel {idx}/{len(models_to_download)}:")
            if not download_file(model_item):
                success = False
                print(f"[ERROR] Failed to download {model_item['filename']}.")

    # 3. Sync system prompt into web/ directory
    src_prompt = os.path.join(USB_ROOT, "system_prompt.txt")
    web_prompt = os.path.join(USB_ROOT, "web", "system_prompt.txt")
    if os.path.exists(src_prompt):
        os.makedirs(os.path.join(USB_ROOT, "web"), exist_ok=True)
        shutil.copyfile(src_prompt, web_prompt)

    print("\n=======================================================")
    if success:
        print("  Setup Complete! All assets are ready on the USB drive.")
        print("=======================================================")
        print("You can now safely plug this USB drive into any PC:")
        print(" - Windows: Double-click 'run-windows.bat'")
        print(" - macOS  : Double-click 'run-mac.command'")
        print(" - Linux  : Run './run-linux.sh'")
    else:
        print("  Setup encountered errors or was interrupted.")
        print("=======================================================")
        print("Please re-run this script with an active internet connection")
        print("to resume and finish downloading missing files.")
        sys.exit(1)


if __name__ == "__main__":
    main()
