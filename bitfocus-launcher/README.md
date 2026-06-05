# Bitfocus Companion Portable Launcher

Lightweight .exe launcher for [Bitfocus Companion](https://companion.free/) — starts the server and opens the admin UI in your default browser.

## Usage

1. Download the latest release ZIP
2. Extract to any folder
3. Double-click `companion-launcher.exe`
4. Browser opens to `http://localhost:8000`

## Build from source

Requires Node.js 22+ on Windows.

```bash
npm install
npx @yao-pkg/pkg .
```

The `.exe` will be in the `dist/` folder. Bundle it with the `companion/` directory.

## How it works

- Starts Companion server (`node companion/dist/main.js`)
- Waits for the server to be ready
- Opens the default system browser
- Keeps running until you close the window (Ctrl+C or close terminal)
