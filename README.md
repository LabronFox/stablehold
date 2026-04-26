# Project Stablehold

```
__  ___           __    _       __          __        
  /  |/  /___ ______/ /_  (_)___  / /   ____ _/ /_  _____
 / /|_/ / __ `/ ___/ __ \/ / __ \/ /   / __ `/ __ \/ ___/
/ /  / / /_/ / /__/ / / / / / / / /___/ /_/ / /_/ (__  ) 
/_/  /_/\__,_/\___/_/ /_/_/_/ /_/_____/\__,_/_.___/____/  
                                                         
We build what speaks back.
```

**MachinLabs** — AI-powered Umamusume automation agent

---

## Supported API Providers

| # | Provider | Models | Free Tier | Vision | Recommended |
|---|----------|--------|-----------|--------|-------------|
| 1 | **Qwen 3.6-Plus** | qwen3.6-plus | ✅ FREE! | ✅ | ⭐ **BEST** |
| 2 | NVIDIA NIM | Qwen3.5-397B | ✅ 1,000 credits | ✅ | Good |
| 3 | OpenAI | GPT-4o | ❌ Pay per use | ✅ | Good |
| 4 | Anthropic | Claude 3.5 | ❌ Pay per use | ✅ | Good |
| 5 | Google AI | Gemini Pro | ✅ Free tier | ✅ | Good |
| 6 | OpenRouter | ALL models | ✅ Many free! | ✅ | Flexible |
| 7 | Together AI | Qwen, Llama | ❌ Pay per use | ✅ | Good |
| 8 | Ollama | Qwen2.5-VL | ✅ 100% FREE | ✅ | Local |

---

## Why Qwen 3.6-Plus? ⭐

| Feature | Qwen 3.6-Plus | Qwen 3.5 |
|---------|---------------|----------|
| **Vision** | ✅ | ✅ |
| **Agentic Coding** | ✅ Best-in-class | Good |
| **Context Window** | 1M tokens | 128K tokens |
| **Task Breakdown** | ✅ Superior | Good |
| **Code from Screenshots** | ✅ | ❌ |
| **Price** | FREE! | Free credits |

---

## Quick Start

```bash
cd /home/or/stablehold
./setup.sh      # Configure your API keys
./run_agent.sh  # Start the agent
```

---

## Setup Wizard

Run `./setup.sh` and you'll be guided through:

1. **Select Provider** — Choose from 7 options
2. **Enter API Key** — Paste your key (masked for security)
3. **Select Model** — Choose from available models
4. **Configure Discord** — Bot token and channel
5. **Set Display** — :0 for physical, :99 for Xvfb
6. **Save** — Everything goes into `.env`

---

## Switching Providers

```bash
./setup.sh
# Select new provider
# Enter new API key
# Done!
```

All settings persist in `.env`.

---

## Requirements

| Requirement | Status |
|-------------|--------|
| **Umamusume running** | On display :0 |
| **NVIDIA NIM API key** | In `.api_keys` |
| **Python 3.10+** | Via uv |
| **X11 display** | Physical or Xvfb |

---

## Files

| File | Purpose |
|------|---------|
| `run_memory.py` | Main agent with memory system |
| `run.py` | Original agent (no memory) |
| `uma_agent.sh` | Quick launch script |
| `discord_reporter.py` | Discord live updates |
| `UMAMUSUME_MEMORY.md` | Agent's learned knowledge |
| `.api_keys` | API credentials |

---

## API Keys

Stored in `.api_keys`:

```
NVIDIA_NIM_API_KEY=nvapi-xxx
NVIDIA_NIM_API_KEY_BACKUP=nvapi-xxx
DISCORD_BOT_TOKEN=xxx
DISCORD_CHANNEL_ID=xxx
```

---

## How It Works

```
┌─────────────────────────────────────────┐
│  1. Take Screenshot                     │
│     └── Capture display :0              │
├─────────────────────────────────────────┤
│  2. Send to Vision Model                │
│     └── Qwen3.5-397B via NVIDIA NIM     │
├─────────────────────────────────────────┤
│  3. Model Decides Action                │
│     └── Click coordinates, type, etc.   │
├─────────────────────────────────────────┤
│  4. Execute Action                      │
│     └── pyautogui moves mouse/clicks    │
├─────────────────────────────────────────┤
│  5. Remember Discoveries                │
│     └── Save to UMAMUSUME_MEMORY.md     │
├─────────────────────────────────────────┤
│  6. Repeat                              │
│     └── Until max turns or terminate    │
└─────────────────────────────────────────┘
```

---

## Running the Agent

### Basic Run
```bash
./run_agent.sh
```

### With Custom Task
```bash
./run_agent.sh "Click the Training button and explore the options."
```

### Manual Run
```bash
export DISPLAY=:0
uv run python run_memory.py \
    --task "Your task here" \
    --max-turns 30
```

---

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--task` | Explore prompt | What the agent should do |
| `--max-turns` | 30 | Maximum actions before stopping |
| `--history-window` | 2 | Context size (keep low for NVIDIA limit) |
| `--memory-file` | UMAMUSUME_MEMORY.md | Where discoveries are saved |

---

## Memory System

The agent learns and remembers! Each session:

1. **Reads** `UMAMUSUME_MEMORY.md` at start
2. **Uses** prior knowledge to make better decisions
3. **Saves** new discoveries via `remember()` function
4. **Accumulates** knowledge over multiple sessions

### Memory Categories:
- **UI Discoveries** — What buttons/menus look like
- **Navigation** — How to move between screens
- **Buttons & Actions** — What specific buttons do
- **Tips & Tricks** — Optimal strategies
- **Mistakes to Avoid** — What not to do

---

## Discord Integration

Live updates sent to Discord via **MachinU.M.A** bot.

### Bot Token: In `.api_keys`
### Channel: Configured in `discord_reporter.py`

### What Gets Sent:
- 🎭 Session start
- 📸 Screenshots with actions
- 🧠 Discoveries
- 🏁 Session end summary

---

## Rate Limits

**NVIDIA NIM: 40 requests per minute**

If you hit rate limit:
1. Wait 1 minute
2. Use backup API key
3. Reduce request frequency

---

## Troubleshooting

### "Display not found"
```bash
export DISPLAY=:0
# Or start Xvfb:
Xvfb :99 -screen 0 1920x1080x24 &
export DISPLAY=:99
```

### "Game not running"
```bash
# Check if Umamusume is running
pgrep -a Umamusume
```

### "Rate limit hit"
```bash
# Wait 60 seconds, or use backup key
```

### "pyautogui not working"
```bash
# Make sure display is accessible
xdpyinfo -display :0
```

---

## Project Structure

```
stablehold/
├── README.md              # This file
├── run_memory.py          # Main agent
├── run.py                 # Original agent
├── uma_agent.sh           # Launch script
├── run_agent.sh           # Simple launcher
├── discord_reporter.py    # Discord integration
├── UMAMUSUME_MEMORY.md    # Agent memory
├── .api_keys              # API credentials
├── pyproject.toml         # Python deps
├── screenshots/           # Captured screenshots
└── .venv/                 # Virtual environment
```

---

## Future Improvements

- [ ] Better thinking extraction for Discord
- [ ] Retry logic for rate limits
- [ ] Multiple game profiles
- [ ] Scheduled training sessions
- [ ] Performance metrics tracking

---

## Credits

**MachinLabs** — We build what speaks back.

- Agent: Qwen3.5-397B-A17B (Vision Language Model)
- API: NVIDIA NIM
- Framework: Based on `qwen3_computer_use` by Klc26

---

*Last updated: 2026-04-04*