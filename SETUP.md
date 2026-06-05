# Stream Deck Setup Guide

## Option 1: Bitfocus Companion (recommended)

Companion is the standard way to control broadcast gear from a Stream Deck. It bridges your Stream Deck to the Ultimatte over TCP.

### Install Companion

1. Download: https://user.bitfocus.io/download
2. Install for your OS (Windows / Mac / Linux)
3. Launch — opens web UI at http://localhost:8080

### Add Ultimatte Module

1. In the web UI, go to **Connections** tab
2. Click **Add connection**
3. Search for **Ultimatte** — select "BMD Ultimatte"
4. Configure:
   - IP: `192.168.10.220`
   - Port: `9998`
5. Click **Add** — status indicator should turn green

### Map Buttons

#### Two separate buttons (Program + FG)

1. Go to **Buttons** tab
2. Click an empty button slot
3. Under **Action**, click **Add action**
4. Search "Monitor Out" — select it
5. Set value to **Program**
6. Repeat on another button with value **FG**

#### Single toggle button (using script)

1. Go to **Buttons** tab
2. Click an empty button slot
3. Under **Action**, click **Add action**
4. Search **Run shell command**
5. Set command to:
   ```
   python3 /path/to/monitor_toggle.py
   ```
6. Each press now toggles Program ↔ FG

### Other Actions Available

The BMD Ultimatte module supports these controls:

| Action | Values |
|--------|--------|
| Monitor Out | Program, FG, BG, Combined Matte, Internal Matte, Fill, etc. |
| Matte Density | 0–10000 |
| Black Gloss | 0–10000 |
| Shadow Level | 0–10000 |
| Shadow Threshold | 0–10000 |
| Veil Master | 0–10000 |
| Cleanup Level | 0–10000 |
| Cursor X/Y | 0–10000 |
| LY Fade Mix | 0–10000 |
| Video Format | Auto Detect, 720p, 1080i/p, 2160p, 4320p |
| Backing Color | Red, Green, Blue |
| Talent Mirror | On/Off |
| Quick Load/Save | 1–5 |
| GM Enable | On/Off |
| Matte Enable | On/Off |
| Sample Wall / Sample Floor | trigger |

---

## Option 2: Direct Stream Deck Plugin (no Companion)

If you only need the toggle and don't want Companion:

1. Open **Elgato Stream Deck** app
2. Go to **Store** (icon at top)
3. Search **Advanced Launcher** — install it
4. Drag **Advanced Launcher** to a button
5. Configure:
   - Title: `MONITOR`
   - Command: `python3`
   - Arguments: `/path/to/monitor_toggle.py`
   - (Optional) Set an icon

Each press toggles Program ↔ FG. No Companion needed.

---

## Option 3: Stream Deck + Companion + Script (best of both)

Use Companion for all the native Ultimatte controls, plus add a button that runs the toggle script for quick switching:

1. Set up Companion as in Option 1
2. Add a **Run shell command** action to a button
3. Command: `python3 /path/to/monitor_toggle.py`

This gives you both the full control panel and the quick toggle.

---

## Network Notes

- Ultimatte default IP: `192.168.10.220`
- Port: `9998`
- Make sure your computer and Ultimatte are on the same network/subnet
- If running on a different machine than the Ultimatte, ensure port 9998 is not blocked by firewall
