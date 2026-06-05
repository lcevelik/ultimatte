# Ultimatte 12 TCP Protocol Reference

Plain text over TCP. Default port: `9998`.

## Command Format

```
CONTROL:
Parameter Name: Value

```

- Header: `CONTROL:`
- Newline
- Parameter + colon + space + value
- Double newline to terminate

## Sending Commands

### Netcat (one-liner)

```bash
echo -e "CONTROL:\nMonitor Out: FG\n\n" | nc 192.168.10.220 9998
```

### Python

```python
import socket

def send(param, value):
    cmd = f"CONTROL:\n{param}: {value}\n\n"
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(3)
        s.connect(("192.168.10.220", 9998))
        s.send(cmd.encode("ascii"))

send("Monitor Out", "FG")
```

## Parameters

### Monitor Out

Sets what image appears on the unit's monitor output.

| Value | Description |
|-------|-------------|
| Program | Final composited output |
| FG | Foreground (camera) only |
| BG | Background only |
| Combined Matte | Combined matte channel |
| Internal Matte | Internal matte |
| Fill | Fill signal |
| Layer In | Layer input |
| Background Matte In | Background matte input |
| Garbage Matte In | Garbage matte input |
| Holdout Matte In | Holdout matte input |
| Layer Matte In | Layer matte input |
| Processed LM | Processed layer matte |
| Processed HM | Processed holdout matte |
| Processed GM | Processed garbage matte |
| Processed BM | Processed background matte |
| Screen Correction | Screen correction |

### Keying Controls

All values 0–10000 unless noted.

| Parameter | Description |
|-----------|-------------|
| Matte Density | Matte density level |
| Black Gloss | Black gloss level |
| Shadow Level | Shadow level |
| Shadow Threshold | Shadow threshold |
| Veil Master | Veil master level |
| Cleanup Level | Cleanup level |
| Matte Enable | On / Off |

### Cursor Controls

| Parameter | Values | Description |
|-----------|--------|-------------|
| Cursor X | 0–10000 | Primary cursor X position |
| Cursor Y | 0–10000 | Primary cursor Y position |
| Cursor 2 X | 0–10000 | Secondary cursor X position |
| Cursor 2 Y | 0–10000 | Secondary cursor Y position |
| Dual Cursor | On / Off | Enable dual cursor mode |
| Wall Cursor Position Enable | On / Off | Wall cursor position |
| Floor Cursor Position Enable | On / Off | Floor cursor position |

### Mix / Fade

| Parameter | Values | Description |
|-----------|--------|-------------|
| LY Fade Mix | 0–10000 | Layer fade mix level |

### Presets

| Parameter | Values | Description |
|-----------|--------|-------------|
| Quick Load | 1–5, On/Off | Load preset |
| Quick Save | 1–5, On/Off | Save preset |

### Other

| Parameter | Values | Description |
|-----------|--------|-------------|
| Backing Color | Red, Green, Blue | Backing color selection |
| Video Format | Auto Detect, 720p–4320p | Video format |
| Talent Mirror | On / Off | Talent mirror |
| GM Enable | On / Off | Garbage matte enable |
| Sample Wall | trigger | Sample wall color |
| Sample Floor | trigger | Sample floor color |
| Auto Screen Sample | trigger | Auto screen sample |

### Additional Controls (via protocol)

These are available in the protocol but not exposed as actions in the Companion module:

- Veil Red/Green/Blue
- Wall Color Red/Green/Blue
- Floor Color Red/Green/Blue
- Cleanup Dark Recover, Light Recover, Strength
- GM Cleanup Level/Dark Recover/Light Recover/Strength
- FG/BG/LY Saturation, Contrast, Black, White (per channel + master)
- Window Position, Softness, Skew (Top/Bottom/Left/Right)
- Transition Rate (1–120)
- BM/GM/HM/LM Process, Filter, Input Level/Offset
- FG Input Frame Delay, UV Position
- Noise Level, Cursor X/Y
- Correction Level
- Black/Gray/White Balance
- Flare Level
- Cool, Skin Tone, Light Warm, Dark Warm
- Ambiance Master/Red/Green/Blue, Strength
- Direct Light Red/Green/Blue, Mix
- Vertical Blur
- Output Offset (-1500 to 1500)
- GP Out Delay, GP 1-5 Input Delay (1–120)
- Test Signal Master/Red/Green/Blue
- Lighting Level Red/Green/Blue/Master, Minimum Level

## Headers

| Header | Purpose |
|--------|---------|
| CONTROL | Send control commands |
| FILE | File operations |
| GPI | GPI trigger |
| PING | Connection keepalive |
| QUIT | Disconnect |
