#!/bin/bash
# MachinLabs - We build what speaks back.
# Umamusume Agent with Persistent Memory

echo "  __  ___           __    _       __          __        "
echo "   /  |/  /___ ______/ /_  (_)___  / /   ____ _/ /_  _____"
echo "  / /|_/ / __ \`/ ___/ __ \/ / __ \/ /   / __ \`/ __ \/ ___/"
echo " / /  / / /_/ / /__/ / / / / / / / /___/ /_/ / /_/ (__  ) "
echo "/_/  /_/\__,_/\___/_/ /_/_/_/ /_/_____/\__,_/_.___/____/  "
echo ""
echo "We build what speaks back."
echo ""

# MachinLabs NVIDIA NIM Configuration
NVIDIA_API_KEY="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"
NVIDIA_BASE_URL="https://integrate.api.nvidia.com/v1"
MODEL="qwen/qwen3.5-397b-a17b"

# Display configuration (physical display)
export DISPLAY="${DISPLAY:-:0}"

# Memory file
MEMORY_FILE="./UMAMUSUME_MEMORY.md"

# Default task
TASK="${1:-Explore the Umamusume game. Learn how to play. Remember important discoveries.}"

echo "MachinLabs Umamusume Agent"
echo "=========================="
echo "Model: $MODEL"
echo "Display: $DISPLAY"
echo "Memory: $MEMORY_FILE"
echo "Task: $TASK"
echo ""

uv run python run_memory.py \
    --model "$MODEL" \
    --api-key "$NVIDIA_API_KEY" \
    --base-url "$NVIDIA_BASE_URL" \
    --task "$TASK" \
    --max-turns 50 \
    --temperature 0.0 \
    --screenshot-dir ./screenshots \
    --memory-file "$MEMORY_FILE"

echo ""
echo "Check $MEMORY_FILE for learned discoveries!"