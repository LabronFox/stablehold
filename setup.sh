#!/bin/bash
# Project Stablehold - Environment Setup
# MachinLabs — We build what speaks back.

ENV_FILE="/home/or/stablehold/.env"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

echo ""
echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║         PROJECT STABLEHOLD - Environment Setup                ║${NC}"
echo -e "${CYAN}║            MachinLabs — We build what speaks back.            ║${NC}"
echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Function to get input with default
get_input() {
    local prompt="$1"
    local var_name="$2"
    local default="$3"
    local secret="$4"
    
    if [ -n "$default" ]; then
        if [ "$secret" = "true" ] && [ ${#default} -gt 15 ]; then
            default_display="${default:0:10}...${default: -5}"
        else
            default_display="$default"
        fi
        echo -ne "${YELLOW}$prompt${NC} [${GREEN}$default_display${NC}]: "
    else
        echo -ne "${YELLOW}$prompt${NC}: "
    fi
    
    read -r value
    
    if [ -z "$value" ] && [ -n "$default" ]; then
        value="$default"
    fi
    
    echo "$value"
}

# Function to save to .env
save_env() {
    local key="$1"
    local value="$2"
    
    if grep -q "^$key=" "$ENV_FILE" 2>/dev/null; then
        sed -i "s|^$key=.*|$key=$value|" "$ENV_FILE"
    else
        echo "$key=$value" >> "$ENV_FILE"
    fi
}

# Load existing values
if [ -f "$ENV_FILE" ]; then
    source "$ENV_FILE" 2>/dev/null
fi

# ═══════════════════════════════════════════════════════════════
# SELECT API PROVIDER
# ═══════════════════════════════════════════════════════════════

echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${MAGENTA}                    SELECT API PROVIDER                        ${NC}"
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}1)${NC} Qwen 3.6-Plus   - FREE! Best agentic, 1M context (RECOMMENDED)"
echo -e "  ${GREEN}2)${NC} NVIDIA NIM      - Free tier, Qwen3.5 Vision"
echo -e "  ${GREEN}3)${NC} OpenAI          - GPT-4o Vision"
echo -e "  ${GREEN}4)${NC} Anthropic       - Claude 3.5 Sonnet Vision"
echo -e "  ${GREEN}5)${NC} Google AI       - Gemini Pro Vision"
echo -e "  ${GREEN}6)${NC} OpenRouter      - Multi-model, many FREE options"
echo -e "  ${GREEN}7)${NC} Together AI     - Qwen, Llama, Mistral"
echo -e "  ${GREEN}8)${NC} Ollama (Local)  - FREE, requires GPU"
echo ""

# Default to current provider
case "${API_PROVIDER:-qwen36}" in
    qwen36) default_choice="1" ;;
    nvidia) default_choice="2" ;;
    openai) default_choice="3" ;;
    anthropic) default_choice="4" ;;
    google) default_choice="5" ;;
    openrouter) default_choice="6" ;;
    together) default_choice="7" ;;
    ollama) default_choice="8" ;;
    *) default_choice="1" ;;
esac

echo -ne "${YELLOW}Select provider [1-8]${NC} [current: ${GREEN}$default_choice${NC}]: "
read -r choice

if [ -z "$choice" ]; then
    choice="$default_choice"
fi

case "$choice" in
    1) API_PROVIDER="qwen36" ;;
    2) API_PROVIDER="nvidia" ;;
    3) API_PROVIDER="openai" ;;
    4) API_PROVIDER="anthropic" ;;
    5) API_PROVIDER="google" ;;
    6) API_PROVIDER="openrouter" ;;
    7) API_PROVIDER="together" ;;
    8) API_PROVIDER="ollama" ;;
    *) 
        echo -e "${RED}Invalid choice. Defaulting to Qwen 3.6-Plus.${NC}"
        API_PROVIDER="qwen36"
        ;;
esac

echo -e "${GREEN}✓ Selected: $API_PROVIDER${NC}"
echo ""

# ═══════════════════════════════════════════════════════════════
# GET API KEY FOR SELECTED PROVIDER
# ═══════════════════════════════════════════════════════════════

echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}               CONFIGURE $API_PROVIDER                        ${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

case "$API_PROVIDER" in
    qwen36)
        echo -e "${BLUE}Qwen 3.6-Plus via OpenRouter - Get key at: https://openrouter.ai/keys${NC}"
        echo -e "${GREEN}FREE tier available! Best agentic model with 1M context!${NC}"
        echo ""
        OPENROUTER_API_KEY=$(get_input "OpenRouter API Key (sk-or-...)" "OPENROUTER_API_KEY" "${OPENROUTER_API_KEY:-}" "true")
        MODEL="${MODEL:-qwen/qwen3.6-plus-preview:free}"
        ;;
        
    nvidia)
        echo -e "${BLUE}NVIDIA NIM - Get keys at: https://build.nvidia.com/settings/api-keys${NC}"
        echo ""
        NVIDIA_NIM_API_KEY=$(get_input "Primary API Key (nvapi-...)" "NVIDIA_NIM_API_KEY" "${NVIDIA_NIM_API_KEY:-}" "true")
        NVIDIA_NIM_API_KEY_BACKUP=$(get_input "Backup API Key (optional)" "NVIDIA_NIM_API_KEY_BACKUP" "${NVIDIA_NIM_API_KEY_BACKUP:-}" "true")
        MODEL="${MODEL:-qwen/qwen3.5-397b-a17b}"
        ;;
        
    openai)
        echo -e "${BLUE}OpenAI - Get keys at: https://platform.openai.com/api-keys${NC}"
        echo ""
        OPENAI_API_KEY=$(get_input "API Key (sk-...)" "OPENAI_API_KEY" "${OPENAI_API_KEY:-}" "true")
        echo ""
        echo -e "${YELLOW}Available models:${NC}"
        echo "  gpt-4o         - Best vision model"
        echo "  gpt-4o-mini    - Faster, cheaper"
        echo "  gpt-4-turbo    - Previous gen"
        MODEL=$(get_input "Model" "MODEL" "${MODEL:-gpt-4o}" "false")
        ;;
        
    anthropic)
        echo -e "${BLUE}Anthropic - Get keys at: https://console.anthropic.com/settings/keys${NC}"
        echo ""
        ANTHROPIC_API_KEY=$(get_input "API Key (sk-ant-...)" "ANTHROPIC_API_KEY" "${ANTHROPIC_API_KEY:-}" "true")
        echo ""
        echo -e "${YELLOW}Available models:${NC}"
        echo "  claude-3-5-sonnet-20241022  - Best vision"
        echo "  claude-3-opus-20240229     - Most capable"
        MODEL=$(get_input "Model" "MODEL" "${MODEL:-claude-3-5-sonnet-20241022}" "false")
        ;;
        
    google)
        echo -e "${BLUE}Google AI - Get keys at: https://aistudio.google.com/app/apikey${NC}"
        echo ""
        GOOGLE_API_KEY=$(get_input "API Key (AIza...)" "GOOGLE_API_KEY" "${GOOGLE_API_KEY:-}" "true")
        echo ""
        echo -e "${YELLOW}Available models:${NC}"
        echo "  gemini-1.5-pro   - Best quality"
        echo "  gemini-1.5-flash - Faster"
        MODEL=$(get_input "Model" "MODEL" "${MODEL:-gemini-1.5-pro}" "false")
        ;;
        
    openrouter)
        echo -e "${BLUE}OpenRouter - Get keys at: https://openrouter.ai/keys${NC}"
        echo ""
        OPENROUTER_API_KEY=$(get_input "API Key (sk-or-...)" "OPENROUTER_API_KEY" "${OPENROUTER_API_KEY:-}" "true")
        echo ""
        echo -e "${YELLOW}Popular FREE vision models:${NC}"
        echo "  qwen/qwen2.5-vl-32b-instruct:free"
        echo "  qwen/qwen2.5-vl-72b-instruct:free"
        echo "  google/gemma-3-27b-it:free"
        echo ""
        echo -e "${YELLOW}Paid vision models:${NC}"
        echo "  anthropic/claude-3.5-sonnet"
        echo "  openai/gpt-4o"
        echo "  google/gemini-pro-vision"
        MODEL=$(get_input "Model" "MODEL" "${MODEL:-qwen/qwen2.5-vl-32b-instruct:free}" "false")
        ;;
        
    together)
        echo -e "${BLUE}Together AI - Get keys at: https://api.together.xyz/settings/api-keys${NC}"
        echo ""
        TOGETHER_API_KEY=$(get_input "API Key" "TOGETHER_API_KEY" "${TOGETHER_API_KEY:-}" "true")
        echo ""
        echo -e "${YELLOW}Available vision models:${NC}"
        echo "  Qwen/Qwen2.5-VL-72B-Instruct"
        echo "  meta-llama/Llama-3.2-11B-Vision-Instruct-Turbo"
        MODEL=$(get_input "Model" "MODEL" "${MODEL:-Qwen/Qwen2.5-VL-72B-Instruct}" "false")
        ;;
        
    ollama)
        echo -e "${BLUE}Ollama (Local) - Install at: https://ollama.ai${NC}"
        echo ""
        echo -e "${YELLOW}Make sure Ollama is running: ollama serve${NC}"
        echo -e "${YELLOW}Install a vision model: ollama pull qwen2.5-vl:7b${NC}"
        echo ""
        OLLAMA_BASE_URL=$(get_input "Ollama URL" "OLLAMA_BASE_URL" "${OLLAMA_BASE_URL:-http://localhost:11434}" "false")
        echo ""
        echo -e "${YELLOW}Available vision models:${NC}"
        echo "  qwen2.5-vl:7b    - Best balance"
        echo "  qwen2.5-vl:32b   - Better quality"
        echo "  llava            - Alternative"
        MODEL=$(get_input "Model" "MODEL" "${MODEL:-qwen2.5-vl:7b}" "false")
        ;;
esac

# ═══════════════════════════════════════════════════════════════
# DISCORD CONFIGURATION
# ═══════════════════════════════════════════════════════════════

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}                    DISCORD BOT                               ${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

DISCORD_BOT_TOKEN=$(get_input "Bot Token" "DISCORD_BOT_TOKEN" "${DISCORD_BOT_TOKEN:-}" "true")
DISCORD_CHANNEL_ID=$(get_input "Channel ID for updates" "DISCORD_CHANNEL_ID" "${DISCORD_CHANNEL_ID:-}" "false")

# ═══════════════════════════════════════════════════════════════
# DISPLAY & AGENT SETTINGS
# ═══════════════════════════════════════════════════════════════

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}                    AGENT SETTINGS                            ${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

DISPLAY=$(get_input "Display (:0 or :99)" "DISPLAY" "${DISPLAY:-:0}" "false")
MAX_TURNS=$(get_input "Max Turns" "MAX_TURNS" "${MAX_TURNS:-30}" "false")

# ═══════════════════════════════════════════════════════════════
# CONFIRM AND SAVE
# ═══════════════════════════════════════════════════════════════

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}                    SAVE SETTINGS?                            ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}Provider:${NC}         $API_PROVIDER"
echo -e "  ${GREEN}Model:${NC}            $MODEL"
echo -e "  ${GREEN}Display:${NC}          $DISPLAY"
echo -e "  ${GREEN}Max Turns:${NC}        $MAX_TURNS"
echo -e "  ${GREEN}Discord Channel:${NC}  $DISCORD_CHANNEL_ID"
echo ""
echo -ne "${YELLOW}Save to .env? [Y/n]: ${NC}"
read -r confirm

if [ "$confirm" = "n" ] || [ "$confirm" = "N" ]; then
    echo -e "${RED}Cancelled.${NC}"
    exit 0
fi

# Save all values
save_env "API_PROVIDER" "$API_PROVIDER"
save_env "MODEL" "$MODEL"
save_env "DISPLAY" "$DISPLAY"
save_env "MAX_TURNS" "$MAX_TURNS"
save_env "HISTORY_WINDOW" "2"
save_env "DISCORD_BOT_TOKEN" "$DISCORD_BOT_TOKEN"
save_env "DISCORD_CHANNEL_ID" "$DISCORD_CHANNEL_ID"

# Save provider-specific key
case "$API_PROVIDER" in
    qwen36)
        save_env "OPENROUTER_API_KEY" "$OPENROUTER_API_KEY"
        save_env "API_BASE_URL" "https://openrouter.ai/api/v1"
        ;;
    nvidia)
        save_env "NVIDIA_NIM_API_KEY" "$NVIDIA_NIM_API_KEY"
        [ -n "$NVIDIA_NIM_API_KEY_BACKUP" ] && save_env "NVIDIA_NIM_API_KEY_BACKUP" "$NVIDIA_NIM_API_KEY_BACKUP"
        save_env "API_BASE_URL" "https://integrate.api.nvidia.com/v1"
        ;;
    openai)
        save_env "OPENAI_API_KEY" "$OPENAI_API_KEY"
        save_env "API_BASE_URL" "https://api.openai.com/v1"
        ;;
    anthropic)
        save_env "ANTHROPIC_API_KEY" "$ANTHROPIC_API_KEY"
        save_env "API_BASE_URL" "https://api.anthropic.com/v1"
        ;;
    google)
        save_env "GOOGLE_API_KEY" "$GOOGLE_API_KEY"
        save_env "API_BASE_URL" "https://generativelanguage.googleapis.com/v1beta"
        ;;
    openrouter)
        save_env "OPENROUTER_API_KEY" "$OPENROUTER_API_KEY"
        save_env "API_BASE_URL" "https://openrouter.ai/api/v1"
        ;;
    together)
        save_env "TOGETHER_API_KEY" "$TOGETHER_API_KEY"
        save_env "API_BASE_URL" "https://api.together.xyz/v1"
        ;;
    ollama)
        save_env "OLLAMA_BASE_URL" "$OLLAMA_BASE_URL"
        save_env "API_BASE_URL" "$OLLAMA_BASE_URL/v1"
        ;;
esac

echo ""
echo -e "${GREEN}✅ Saved to $ENV_FILE${NC}"
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}                    READY TO RUN!                             ${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${YELLOW}cd /home/or/stablehold && ./run_agent.sh${NC}"
echo ""