# BMD Ultimatte 12 — Stream Deck Control

Control your Blackmagic Design Ultimatte 12 from a Stream Deck (or any TCP client).

## What's Included

- `monitor_toggle.py` — Toggle Monitor Out between Program and FG
- `SETUP.md` — Full setup guide for Stream Deck + Companion
- `PROTOCOL.md` — Ultimatte TCP protocol reference

## Quick Start

```bash
# Test connection
echo -e "CONTROL:\nMonitor Out: FG\n\n" | nc 192.168.10.220 9998

# Toggle monitor output
python3 monitor_toggle.py
```

## Requirements

- Blackmagic Ultimatte 12 with ethernet (IP configured, default: 192.168.10.220)
- Python 3.x
- Network access to port 9998

## Stream Deck Setup

See [SETUP.md](SETUP.md) for detailed instructions.

### Option A: Companion (recommended)
1. Install Bitfocus Companion
2. Add BMD Ultimatte module
3. Map buttons to actions

### Option B: Direct (no Companion)
1. Install Stream Deck "Advanced Launcher" plugin
2. Point button to `monitor_toggle.py`

## License

MIT
