# Disable mouseinfo before pyautogui imports it
import sys
from unittest.mock import MagicMock

# Create a fake mouseinfo module
fake_mouseinfo = MagicMock()
sys.modules['mouseinfo'] = fake_mouseinfo
