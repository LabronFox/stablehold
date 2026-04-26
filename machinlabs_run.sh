#!/bin/bash
# MachinLabs - We build what speaks back.
# Qwen3 Computer Use with NVIDIA NIM API

__  ___           __    _       __          __        
   /  |/  /___ ______/ /_  (_)___  / /   ____ _/ /_  _____
  / /|_/ / __ `/ ___/ __ \/ / __ \/ /   / __ `/ __ \/ ___/
 / /  / / /_/ / /__/ / / / / / / / /___/ /_/ / /_/ (__  ) 
/_/  /_/\__,_/\___/_/ /_/_/_/ /_/_____/\__,_/_.___/____/  
                                                          

# MachinLabs NVIDIA NIM Configuration
NVIDIA_API_KEY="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"
NVIDIA_BASE_URL="https://integrate.api.nvidia.com/v1"
MODEL="qwen/qwen3.5-397b-a17b"

# Display configuration (for Xvfb)
export DISPLAY="${DISPLAY:-:99}"

# Default task
TASK="${1:-Click on the screen and describe what you see.}"

echo "MachinLabs Computer Use Agent"
echo "Model: $MODEL"
echo "Display: $DISPLAY"
echo "Task: $TASK"
echo ""

uv run python run.py \
    --model "$MODEL" \
    --api-key "$NVIDIA_API_KEY" \
    --base-url "$NVIDIA_BASE_URL" \
    --task "$TASK" \
    --max-turns 50 \
    --temperature 0.0 \
    --screenshot-dir ./screenshots

echo ""
echo "MachinLabs - Task Complete"