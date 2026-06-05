#!/usr/bin/env node

import { spawn } from 'child_process';
import { exec } from 'child_process';
import { existsSync, statSync } from 'fs';
import { join, dirname } from 'path';
import { platform } from 'os';
import { createInterface } from 'readline';

const PORT = process.env.COMPANION_PORT || '8000';
const HOST = process.env.COMPANION_HOST || '127.0.0.1';
const URL = `http://${HOST}:${PORT}`;

// Find the companion dist directory relative to this executable/script
function findCompanionDist() {
  // When running as pkg binary, process.argv[0] is the exe path
  // When running as node script, process.argv[1] is this file
  const exeDir = dirname(process.argv[0]);
  
  // Check relative to executable
  const candidates = [
    join(exeDir, 'companion', 'dist', 'main.js'),
    join(exeDir, 'dist', 'main.js'),
    join(exeDir, '..', 'companion', 'dist', 'main.js'),
  ];
  
  for (const p of candidates) {
    if (existsSync(p)) return p;
  }
  
  console.error('ERROR: Cannot find companion/dist/main.js');
  console.error('Searched:', candidates.join('\n  '));
  process.exit(1);
}

function findNodeBinary(exeDir) {
  // When bundled, the companion dir might have its own node runtime
  const isWin = platform() === 'win32';
  const runtimeDir = join(exeDir, 'companion', '.cache', 'node-runtime');
  
  if (existsSync(runtimeDir)) {
    const entries = (() => {
      try { return require('fs').readdirSync(runtimeDir); } catch { return []; }
    })();
    for (const entry of entries) {
      const nodeBin = isWin
        ? join(runtimeDir, entry, 'node.exe')
        : join(runtimeDir, entry, 'bin', 'node');
      if (existsSync(nodeBin)) return nodeBin;
    }
  }
  
  // Fall back to system node
  return 'node';
}

function openBrowser(url) {
  const cmd = platform() === 'win32'
    ? `start "" "${url}"`
    : platform() === 'darwin'
      ? `open "${url}"`
      : `xdg-open "${url}"`;
  
  exec(cmd, (err) => {
    if (err) {
      console.error('Could not open browser automatically.');
      console.error(`Please open manually: ${url}`);
    }
  });
}

async function waitForServer(url, timeoutMs = 30000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      const resp = await fetch(url);
      if (resp.ok) return true;
    } catch {
      // Server not ready yet
    }
    await new Promise(r => setTimeout(r, 500));
  }
  return false;
}

// --- Main ---

const exeDir = dirname(process.argv[0]);
const mainJs = findCompanionDist();
const nodeBin = findNodeBinary(exeDir);

console.log('='.repeat(50));
console.log('  Bitfocus Companion Launcher');
console.log('='.repeat(50));
console.log('');
console.log(`  Server:  ${mainJs}`);
console.log(`  Node:    ${nodeBin}`);
console.log(`  URL:     ${URL}`);
console.log('');

const args = [
  mainJs,
  '--admin-address', HOST,
  '--admin-port', PORT,
  '--log-level', 'info',
];

console.log('Starting Companion server...');
console.log('');

const child = spawn(nodeBin, args, {
  stdio: 'inherit',
  cwd: dirname(mainJs),
  env: {
    ...process.env,
    NODE_NO_WARNINGS: '1',
  },
});

// Open browser after a delay
setTimeout(async () => {
  const ready = await waitForServer(URL, 15000);
  if (ready) {
    console.log('');
    console.log(`Server ready at ${URL}`);
    console.log('Opening browser...');
    console.log('');
    openBrowser(URL);
  } else {
    console.log('');
    console.log(`Server may still be starting. Try: ${URL}`);
    openBrowser(URL);
  }
}, 3000);

// Handle exit
child.on('exit', (code) => {
  console.log(`\nCompanion exited with code ${code}`);
  process.exit(code || 0);
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\nShutting down...');
  child.kill('SIGTERM');
});

process.on('SIGTERM', () => {
  child.kill('SIGTERM');
});
