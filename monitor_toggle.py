#!/usr/bin/env python3
"""
Toggle Ultimatte 12 Monitor Out between Program and FG.
Usage:
  python3 monitor_toggle.py              # toggles each run
  python3 monitor_toggle.py program      # force Program
  python3 monitor_toggle.py fg           # force FG
  python3 monitor_toggle.py status       # query current state
"""

import socket
import sys
import os
import json

# --- Config ---
ULTIMATTE_IP = "192.168.10.220"
ULTIMATTE_PORT = 9998
TIMEOUT = 3

# State file to remember last setting across invocations
STATE_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".monitor_state")


def send_command(param, value):
    """Send a CONTROL command to the Ultimatte."""
    cmd = f"CONTROL:\n{param}: {value}\n\n"
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(TIMEOUT)
        s.connect((ULTIMATTE_IP, ULTIMATTE_PORT))
        s.send(cmd.encode("ascii"))


def get_state():
    """Read last known state from file."""
    try:
        with open(STATE_FILE, "r") as f:
            return json.load(f).get("monitor_out", "Program")
    except (FileNotFoundError, json.JSONDecodeError):
        return "Program"


def save_state(state):
    """Save state to file."""
    with open(STATE_FILE, "w") as f:
        json.dump({"monitor_out": state}, f)


def toggle():
    current = get_state()
    new_state = "FG" if current == "Program" else "Program"
    send_command("Monitor Out", new_state)
    save_state(new_state)
    print(f"Monitor Out: {current} -> {new_state}")


def force(value):
    send_command("Monitor Out", value)
    save_state(value)
    print(f"Monitor Out: {value}")


if __name__ == "__main__":
    arg = sys.argv[1].lower() if len(sys.argv) > 1 else "toggle"

    if arg == "toggle":
        toggle()
    elif arg == "program":
        force("Program")
    elif arg == "fg":
        force("FG")
    elif arg == "status":
        print(f"Last known: {get_state()}")
    else:
        print(f"Unknown: {arg}")
        print("Usage: monitor_toggle.py [toggle|program|fg|status]")
        sys.exit(1)
