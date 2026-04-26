# MachinLabs - Discord Live Reporter
# Sends agent updates to Discord in real-time

import base64
import os
import requests
from datetime import datetime
from pathlib import Path
from typing import Optional, Dict, Any

# Load environment from .env file
def _load_env():
    env_file = Path(__file__).parent / ".env"
    if env_file.exists():
        for line in env_file.read_text().splitlines():
            line = line.strip()
            if "=" in line and not line.startswith("#"):
                key, value = line.split("=", 1)
                key = key.strip()
                value = value.strip().strip('"').strip("'")
                if key and value:
                    os.environ.setdefault(key, value)

_load_env()

# Discord Bot Configuration
DISCORD_BOT_TOKEN = os.environ.get("DISCORD_BOT_TOKEN", "")
DISCORD_CHANNEL_ID = os.environ.get("DISCORD_CHANNEL_ID", "")

def send_discord_update(
    screenshot_path: Optional[str] = None,
    thinking: Optional[str] = None,
    action: Optional[str] = None,
    action_coords: Optional[tuple] = None,
    turn: int = 0,
    max_turns: int = 50,
    session_id: str = "session",
    discovery: Optional[str] = None,
    status: Optional[str] = None,
) -> bool:
    """
    Send a live update to Discord with screenshot and agent status.
    Returns True if successful, False otherwise.
    """
    try:
        # Build message content
        lines = []
        lines.append("🤖 **MachinLabs Agent**")
        lines.append("━━━━━━━━━━━━━━━━━━━━━━━━")
        lines.append("")
        
        if status:
            lines.append(f"**Status:** {status}")
            lines.append("")
        
        if thinking:
            # Truncate thinking if too long
            think_short = thinking[:500] + "..." if len(thinking) > 500 else thinking
            lines.append("💭 **Thinking:**")
            lines.append(f"> {think_short}")
            lines.append("")
        
        if action:
            lines.append("🎯 **Action:**")
            if action_coords:
                lines.append(f"• {action} at coordinates `{action_coords}`")
            else:
                lines.append(f"• {action}")
            lines.append("")
        
        if discovery:
            lines.append("🧠 **Discovery:**")
            lines.append(f"• {discovery}")
            lines.append("")
        
        lines.append("━━━━━━━━━━━━━━━━━━━━━━━━")
        lines.append(f"⏱️ Turn {turn}/{max_turns} | Session: `{session_id}`")
        
        content = "\n".join(lines)
        
        # PRINT TO TERMINAL
        print("\n" + "="*50)
        print(content)
        print("="*50 + "\n")
        
        # Prepare files if screenshot exists
        files = None
        if screenshot_path:
            try:
                with open(screenshot_path, 'rb') as f:
                    files = {
                        'files[0]': (f'screenshot_{datetime.now().strftime("%H%M%S")}.png', f)
                    }
                    
                    # Send with attachment
                    resp = requests.post(
                        f'https://discord.com/api/v10/channels/{DISCORD_CHANNEL_ID}/messages',
                        headers={
                            'Authorization': f'Bot {DISCORD_BOT_TOKEN}',
                        },
                        data={
                            'content': content
                        },
                        files=files
                    )
                    
                    if resp.status_code == 200:
                        return True
                    else:
                        # Fallback: send without screenshot
                        print(f"[Discord] Attachment failed: {resp.status_code}, sending text only")
            except Exception as e:
                print(f"[Discord] Screenshot error: {e}")
        
        # Send text only
        resp = requests.post(
            f'https://discord.com/api/v10/channels/{DISCORD_CHANNEL_ID}/messages',
            headers={
                'Authorization': f'Bot {DISCORD_BOT_TOKEN}',
                'Content-Type': 'application/json'
            },
            json={'content': content}
        )
        
        return resp.status_code == 200
        
    except Exception as e:
        print(f"[Discord] Error: {e}")
        return False


def send_session_start(task: str, session_id: str):
    """Send a session start notification."""
    content = f"""🎭 **MACHINLABS SESSION START**
━━━━━━━━━━━━━━━━━━━━━━━━

📋 **Task:** {task[:200]}
🔖 **Session:** `{session_id}`

*Agent is starting...*
"""
    # PRINT TO TERMINAL
    print("\n" + "="*50)
    print(content)
    print("="*50 + "\n")
    
    try:
        requests.post(
            f'https://discord.com/api/v10/channels/{DISCORD_CHANNEL_ID}/messages',
            headers={
                'Authorization': f'Bot {DISCORD_BOT_TOKEN}',
                'Content-Type': 'application/json'
            },
            json={'content': content}
        )
    except:
        pass


def send_session_end(status: str, summary: str, session_id: str):
    """Send a session end notification."""
    content = f"""🏁 **MACHINLABS SESSION END**
━━━━━━━━━━━━━━━━━━━━━━━━

{'✅' if status == 'success' else '❌'} **Status:** {status.upper()}
🔖 **Session:** `{session_id}`

📝 **Summary:**
{summary[:500]}

*Session complete.*
"""
    # PRINT TO TERMINAL
    print("\n" + "="*50)
    print(content)
    print("="*50 + "\n")
    
    try:
        requests.post(
            f'https://discord.com/api/v10/channels/{DISCORD_CHANNEL_ID}/messages',
            headers={
                'Authorization': f'Bot {DISCORD_BOT_TOKEN}',
                'Content-Type': 'application/json'
            },
            json={'content': content}
        )
    except:
        pass


if __name__ == "__main__":
    # Test
    send_discord_update(
        thinking="I see a game screen with a horse girl character. There are several buttons at the bottom.",
        action="Left Click",
        action_coords=(450, 520),
        turn=1,
        max_turns=50,
        session_id="test_001"
    )
    print("Test message sent!")