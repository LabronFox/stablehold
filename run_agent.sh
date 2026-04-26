#!/bin/bash
# Project Stablehold - Agent Launcher
# MachinLabs — We build what speaks back.

cd /home/or/stablehold

# Load environment
set -a
source .env 2>/dev/null || true
set +a

# Display
export DISPLAY="${DISPLAY:-:0}"

# Default task
TASK="${1:-Continue exploring Umamusume. Navigate menus, click buttons, skip popups, learn the game. Remember what you discover.}"

# ═══════════════════════════════════════════════════════════════
# SET API KEY AND BASE URL BASED ON PROVIDER
# ═══════════════════════════════════════════════════════════════

case "${API_PROVIDER:-qwen36}" in
    qwen36)
        API_KEY="${OPENROUTER_API_KEY}"
        BASE_URL="https://openrouter.ai/api/v1"
        ;;
    nvidia)
        API_KEY="${NVIDIA_NIM_API_KEY}"
        BASE_URL="${API_BASE_URL:-https://integrate.api.nvidia.com/v1}"
        ;;
    openai)
        API_KEY="${OPENAI_API_KEY}"
        BASE_URL="https://api.openai.com/v1"
        ;;
    anthropic)
        API_KEY="${ANTHROPIC_API_KEY}"
        BASE_URL="https://api.anthropic.com/v1"
        ;;
    google)
        API_KEY="${GOOGLE_API_KEY}"
        BASE_URL="https://generativelanguage.googleapis.com/v1beta"
        ;;
    openrouter)
        API_KEY="${OPENROUTER_API_KEY}"
        BASE_URL="https://openrouter.ai/api/v1"
        ;;
    together)
        API_KEY="${TOGETHER_API_KEY}"
        BASE_URL="https://api.together.xyz/v1"
        ;;
    ollama)
        API_KEY="ollama"
        BASE_URL="${OLLAMA_BASE_URL:-http://localhost:11434}/v1"
        ;;
    *)
        echo "Unknown provider: $API_PROVIDER"
        exit 1
        ;;
esac

# Check if API key is set (except Ollama)
if [ "$API_PROVIDER" != "ollama" ] && [ -z "$API_KEY" ]; then
    echo "ERROR: No API key set for $API_PROVIDER"
    echo "Run: ./setup.sh"
    exit 1
fi

echo "============================================================"
echo "PROJECT STABLEHOLD"
echo "MachinLabs — We build what speaks back."
echo "============================================================"
echo "Provider:  $API_PROVIDER"
echo "Model:     $MODEL"
echo "Display:   $DISPLAY"
echo "Max Turns: $MAX_TURNS"
echo "Task:      ${TASK:0:50}..."
echo "============================================================"

# Run the agent
nohup uv run python run_memory.py \
    --model "${MODEL:-qwen/qwen3.5-397b-a17b}" \
    --api-key "$API_KEY" \
    --base-url "$BASE_URL" \
    --task "$TASK" \
    --max-turns "${MAX_TURNS:-30}" \
    --history-window "${HISTORY_WINDOW:-2}" \
    --memory-file ./UMAMUSUME_MEMORY.md \
    --screenshot-dir ./screenshots \
    > /tmp/stablehold.log 2>&1 &

echo "Agent started! PID: $!"
echo "Log: /tmp/stablehold.log"
echo ""
echo "Commands:"
echo "  tail -f /tmp/stablehold.log    # Watch live"
echo "  cat UMAMUSUME_MEMORY.md        # Check memory"