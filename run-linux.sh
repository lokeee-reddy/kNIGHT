#!/bin/bash
# ============================================================================
# Plug-and-Play Offline AI Coding Assistant (Linux Launcher)
# ============================================================================
# - Run from terminal or double-click in your desktop file manager.
# - Automatically resolves USB mount directory (handles spaces in path).
# - Automatically detects CPU cores and handles OOM fallbacks.
# ============================================================================

# Resolve directory of this script
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT" || exit 1

# Terminal Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}  OFFLINE AI CODING ASSISTANT (Linux Launcher)${NC}"
echo -e "${GREEN}============================================================${NC}"
echo -e "  Target: Offline local code generation for Linux"
echo -e "  Host  : Localhost only (127.0.0.1:8080) - 100% Private"
echo -e "${GREEN}============================================================${NC}\n"

# 1. Automatic thread detection (CPU cores)
DETECTED_CORES=$(nproc 2>/dev/null || getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)
THREADS=$DETECTED_CORES
# Cap CPU threads to 4-6 physical cores to avoid memory bandwidth saturation and cache thrashing
[ "$THREADS" -gt 6 ] 2>/dev/null && THREADS=6
echo -e "${CYAN}[i] Detected ${DETECTED_CORES} CPU core(s). Setting optimal threads to ${THREADS} for maximum memory throughput.${NC}"

# 2. Permissions check
chmod +x "$ROOT/bin/"* 2>/dev/null

# 3. Read system prompt
PROMPT_FILE="$ROOT/system_prompt.txt"
if [ -f "$PROMPT_FILE" ]; then
    echo -e "${CYAN}[i] Strict 'code first' system prompt loaded.${NC}"
    (xclip -selection clipboard < "$PROMPT_FILE" 2>/dev/null || xsel --clipboard < "$PROMPT_FILE" 2>/dev/null) && echo -e "${CYAN}[i] System prompt copied to clipboard.${NC}"
else
    echo -e "${YELLOW}[!] WARNING: system_prompt.txt not found. Continuing with engine default.${NC}"
fi

# 4. Locate engine binary
ENGINE=""
if [ -f "$ROOT/bin/llamafile-linux" ]; then
    ENGINE="$ROOT/bin/llamafile-linux"
elif [ -f "$ROOT/bin/llamafile" ]; then
    ENGINE="$ROOT/bin/llamafile"
elif [ -f "$ROOT/bin/linux/llamafile" ]; then
    ENGINE="$ROOT/bin/linux/llamafile"
elif [ -f "$ROOT/bin/llama-server" ]; then
    ENGINE="$ROOT/bin/llama-server"
elif [ -f "$ROOT/bin/llamafile.exe" ]; then
    ENGINE="$ROOT/bin/llamafile.exe"
fi

if [ -z "$ENGINE" ]; then
    echo -e "\n${RED}============================================================${NC}"
    echo -e "${RED}  ERROR: Engine binary not found in 'bin/'${NC}"
    echo -e "${RED}============================================================${NC}"
    echo "The inference engine was not found in the 'bin/' folder."
    echo ""
    echo "To fix this:"
    echo "1. Connect to the internet once."
    echo "2. Run the setup script: python3 setup/download_assets.py"
    echo ""
    read -p "Press Enter to exit..."
    exit 1
fi

chmod +x "$ENGINE" 2>/dev/null
echo -e "${CYAN}[i] Using engine: ${ENGINE}${NC}"

# 5. Model discovery
MODEL_3B="$ROOT/models/qwen2.5-coder-3b-instruct-q4_k_m.gguf"
MODEL_15B="$ROOT/models/qwen2.5-coder-1.5b-instruct-q4_k_m.gguf"
MODEL_05B="$ROOT/models/qwen2.5-coder-0.5b-instruct-q4_k_m.gguf"
SELECTED_MODEL=""
MODEL_NAME=""
IS_FALLBACK=0

if [ -f "$MODEL_3B" ]; then
    SELECTED_MODEL="$MODEL_3B"
    MODEL_NAME="Qwen2.5-Coder-3B [High Capacity]"
elif [ -f "$MODEL_15B" ]; then
    SELECTED_MODEL="$MODEL_15B"
    MODEL_NAME="Qwen2.5-Coder-1.5B [Recommended for 4GB RAM]"
elif [ -f "$MODEL_05B" ]; then
    SELECTED_MODEL="$MODEL_05B"
    MODEL_NAME="Qwen2.5-Coder-0.5B [Lightweight Fallback]"
    IS_FALLBACK=1
else
    # Scan for any custom .gguf
    for f in "$ROOT/models/"*.gguf; do
        if [ -f "$f" ]; then
            SELECTED_MODEL="$f"
            MODEL_NAME="$(basename "$f") (Custom)"
            break
        fi
    done
fi

if [ -z "$SELECTED_MODEL" ]; then
    echo -e "\n${RED}============================================================${NC}"
    echo -e "${RED}  ERROR: No model file found in 'models/'${NC}"
    echo -e "${RED}============================================================${NC}"
    echo "Could not find any .gguf model file in the 'models/' folder."
    echo ""
    echo "Expected model: models/qwen2.5-coder-1.5b-instruct-q4_k_m.gguf"
    echo ""
    echo "To fix this:"
    echo "1. Connect to the internet once."
    echo "2. Run: python3 setup/download_assets.py"
    echo ""
    read -p "Press Enter to exit..."
    exit 1
fi

open_browser() {
    local url="http://127.0.0.1:8080/"
    if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$url" >/dev/null 2>&1
    elif command -v sensible-browser >/dev/null 2>&1; then
        sensible-browser "$url" >/dev/null 2>&1
    elif command -v x-www-browser >/dev/null 2>&1; then
        x-www-browser "$url" >/dev/null 2>&1
    elif command -v firefox >/dev/null 2>&1; then
        firefox "$url" >/dev/null 2>&1
    elif command -v chromium >/dev/null 2>&1; then
        chromium "$url" >/dev/null 2>&1
    fi
}

launch_server() {
    echo -e "\n------------------------------------------------------------"
    echo "Loading Model: ${MODEL_NAME}"
    echo "Path         : ${SELECTED_MODEL}"
    echo "Context Size : 2048 tokens"
    echo "Threads      : ${THREADS} (optimized for memory throughput)"
    echo "Temperature  : 0.3 (precise code generation)"
    echo "Host Binding : 127.0.0.1 (Localhost only)"
    echo "------------------------------------------------------------"
    echo -e "${CYAN}[i] Starting local server at http://127.0.0.1:8080/ ...${NC}"
    echo -e "${CYAN}[i] Your browser will open automatically once the model is loaded.${NC}"
    echo -e "${CYAN}[i] NOTE: Loading into RAM may take 5 to 15 seconds on low-end machines.${NC}\n"

    # Launch background browser opener that polls port 8080
    (
        for i in $(seq 1 45); do
            if curl -s -m 1 http://127.0.0.1:8080/ >/dev/null 2>&1; then
                open_browser
                exit 0
            fi
            sleep 1
        done
    ) &

    # Build argument array
    CMD_ARGS=(
        "--server"
        "--host" "127.0.0.1"
        "--port" "8080"
        "-c" "2048"
        "-t" "$THREADS"
        "--temp" "0.3"
        "-m" "$SELECTED_MODEL"
    )

    if [ -f "$ROOT/web/index.html" ]; then
        CMD_ARGS+=("--path" "$ROOT/web")
    fi

    # Execute engine
    "$ENGINE" "${CMD_ARGS[@]}"
    EXIT_CODE=$?
    return $EXIT_CODE
}

launch_server
EXIT_CODE=$?

# Error handling & Fallback for OOM
if [ $EXIT_CODE -ne 0 ]; then
    if [ "$SELECTED_MODEL" = "$MODEL_3B" ] && [ -f "$MODEL_15B" ]; then
        echo -e "\n${YELLOW}============================================================${NC}"
        echo -e "${YELLOW}  [!] NOTICE: 3B MODEL FAILED (EXIT CODE: ${EXIT_CODE})${NC}"
        echo -e "${YELLOW}============================================================${NC}"
        echo "The 3B model ran out of memory or was interrupted."
        echo -e "${CYAN}[i] Automatically falling back to the 1.5B model...${NC}"
        echo -e "${YELLOW}============================================================${NC}\n"
        SELECTED_MODEL="$MODEL_15B"
        MODEL_NAME="Qwen2.5-Coder-1.5B [Recommended for 4GB RAM]"
        sleep 2
        launch_server
        EXIT_CODE=$?
    elif [ "$SELECTED_MODEL" = "$MODEL_15B" ] && [ -f "$MODEL_05B" ]; then
        echo -e "\n${YELLOW}============================================================${NC}"
        echo -e "${YELLOW}  [!] NOTICE: 1.5B MODEL FAILED (EXIT CODE: ${EXIT_CODE})${NC}"
        echo -e "${YELLOW}============================================================${NC}"
        echo "The 1.5B model ran out of memory or was interrupted."
        echo -e "${CYAN}[i] Automatically falling back to the 0.5B model...${NC}"
        echo -e "${YELLOW}============================================================${NC}\n"
        SELECTED_MODEL="$MODEL_05B"
        MODEL_NAME="Qwen2.5-Coder-0.5B [Lightweight Fallback]"
        IS_FALLBACK=1
        sleep 2
        launch_server
        EXIT_CODE=$?
    fi
fi

if [ $EXIT_CODE -ne 0 ]; then
    echo -e "\n${RED}============================================================${NC}"
    echo -e "${RED}  SERVER TERMINATED OR FAILED TO START (CODE: ${EXIT_CODE})${NC}"
    echo -e "${RED}============================================================${NC}"
    echo "Troubleshooting tips:"
    echo "1. Out of RAM: Close memory-heavy apps and try again."
    echo "2. USB 'noexec' mount flag:"
    echo "   Many Linux distributions mount removable USB drives with 'noexec',"
    echo "   which prevents binaries from running directly from the USB."
    echo "   Fix: Remount USB with exec permissions:"
    echo "     sudo mount -o remount,exec /media/\$USER/<USB_NAME>"
    echo "   Or copy the USB folder to ~/Desktop/ and run it from there."
    echo ""
    read -p "Press Enter to close..."
fi

exit $EXIT_CODE
