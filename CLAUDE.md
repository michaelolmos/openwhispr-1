# OpenWhispr - AI Assistant Reference

> **Production macOS Desktop App**: OpenWhispr is a native macOS desktop application compiled and distributed as a DMG to millions of users worldwide. Built with Electron 36, React 19 + TypeScript + Tailwind CSS v4, it provides AI-powered voice dictation using OpenAI Whisper (local via Python bridge or cloud API).

## Important Context

- **This is a production app** - Not a prototype. Changes affect real users.
- **Distribution**: Compiled into signed DMG files and distributed to millions of Mac users
- **Architecture**: Electron desktop app with dual-window system (floating overlay + control panel)
- **Privacy-first**: Supports both local (on-device) and cloud processing modes

## Quick Reference

### Essential Commands
```bash
npm run dev          # Development with hot reload (run this first)
npm run start        # Production mode
npm run pack         # Build unsigned app for testing
npm run build:mac    # Signed macOS build (requires certs)
npm run format       # Format JS/TS with Prettier + Python with Ruff
npm run compile:globe # Rebuild macOS Globe key listener
```

### Key Entry Points
| File | Purpose |
|------|---------|
| `main.js` | Electron main process entry, initializes all managers |
| `preload.js` | IPC bridge between main and renderer (context isolation) |
| `src/main.jsx` | React app entry point |
| `src/App.jsx` | Main dictation interface with recording states |
| `src/components/ControlPanel.tsx` | Settings/history window |
| `src/components/OnboardingFlow.tsx` | First-time setup wizard (8 steps) |

### Directory Structure
```
/                           # Root: Electron main process files
├── main.js                 # App entry, manager initialization
├── preload.js              # IPC bridge (window.electronAPI)
├── whisper_bridge.py       # Local Whisper Python script
├── groq_bridge.py          # Groq API bridge
├── moonshine_bridge.py     # Moonshine model bridge
└── src/                    # React application
    ├── App.jsx             # Dictation overlay UI
    ├── components/         # React components (TSX preferred)
    │   ├── ui/             # shadcn/ui primitives (35 components)
    │   └── lib/utils.ts    # Utility functions (cn, etc.)
    ├── helpers/            # Main process managers (JS)
    ├── hooks/              # React hooks (13 custom hooks)
    ├── services/           # AI reasoning services (TS)
    ├── models/             # Model registry (single source of truth)
    ├── config/             # App constants and config
    ├── utils/              # Shared utilities
    └── stores/             # State management
```

---

## Architecture Deep Dive

### Dual Window System
The app uses two Electron windows:
1. **Main Window** (`App.jsx`): Minimal floating overlay for dictation
   - Always on top, draggable, transparent background
   - Click-through when not interactive
2. **Control Panel** (`ControlPanel.tsx`): Full settings/history interface
   - Normal window behavior, shows in taskbar

Both render from same React codebase with URL-based routing.

### Process Communication (IPC)
```
Renderer Process                Main Process
─────────────────              ─────────────────
window.electronAPI  ──────────▶  ipcMain handlers
   (preload.js)                  (ipcHandlers.js)
```

**Adding a new IPC channel:**
1. Add handler in `src/helpers/ipcHandlers.js`
2. Expose in `preload.js` under `contextBridge.exposeInMainWorld`
3. Use in React via `window.electronAPI.yourMethod()`

### Audio Pipeline
```
MediaRecorder → Blob → ArrayBuffer → Base64 → IPC → Temp File → FFmpeg → Whisper
                                                                         ↓
                                                              Result → Cleanup
```
- 10MB size limit for IPC transfers
- 30s timeout protection on transcription
- FFmpeg bundled via `ffmpeg-static` (unpacked from ASAR)

### Manager Pattern
All core functionality is split into manager classes in `src/helpers/`:

| Manager | Responsibility |
|---------|---------------|
| `WindowManager` | Window creation, lifecycle, always-on-top |
| `HotkeyManager` | Global keyboard shortcut registration |
| `WhisperManager` | Local/cloud transcription orchestration |
| `ClipboardManager` | Cross-platform paste with AppleScript fallback |
| `DatabaseManager` | SQLite operations for history |
| `EnvironmentManager` | API keys, .env file management |
| `TrayManager` | System tray menu and icon |
| `GlobeKeyManager` | macOS Globe/Fn key listener (Swift binary) |
| `ModelManager` | Local GGUF model downloads and management |

---

## AI Integration

### Multi-Provider Support
All models defined in `src/models/modelRegistryData.json` (single source of truth):

| Provider | Models | Notes |
|----------|--------|-------|
| **OpenAI** | GPT-5.2, GPT-5 Mini/Nano, GPT-4.1 series | Uses Responses API (`/v1/responses`) |
| **Anthropic** | Claude Opus 4.5, Sonnet 4.5, Haiku 4.5 | Routes through IPC (avoids CORS) |
| **Gemini** | 2.5 Pro/Flash/Flash-Lite, 2.0 Flash | Direct API, increased token limits |
| **Groq** | Llama, Mixtral | Ultra-fast inference |
| **Local** | Qwen, Llama, Mistral GGUF | Via llama.cpp runtime |

### ReasoningService (`src/services/ReasoningService.ts`)
Handles agent-addressed commands:
1. Detects "Hey [AgentName]" patterns in transcription
2. Routes to appropriate AI provider based on settings
3. Processes command and removes agent reference from output
4. Falls back to original text on API errors

### API Key Storage
- Persisted to `.env` file via `EnvironmentManager.saveAllKeysToEnvFile()`
- Keys: `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `GEMINI_API_KEY`, `GROQ_API_KEY`
- Reloaded automatically on app restart

---

## Development Patterns

### Adding a New Feature

**New React Component:**
```tsx
// src/components/MyFeature.tsx
import { Button } from "@/components/ui/button";  // shadcn/ui imports
import { useSettings } from "@/hooks/useSettings";

export function MyFeature() {
  const { settings, updateSettings } = useSettings();
  // ...
}
```

**New Setting:**
1. Add to `src/hooks/useSettings.ts` type definitions
2. Add UI in `src/components/SettingsPage.tsx`
3. Handle persistence (localStorage keys listed in settings section below)

**New Main Process Feature:**
1. Create manager in `src/helpers/MyManager.js`
2. Initialize in `main.js`
3. Add IPC handlers in `src/helpers/ipcHandlers.js`
4. Expose in `preload.js`

### Settings Storage (localStorage keys)
```javascript
whisperModel         // Selected Whisper model name
useLocalWhisper      // Boolean: local vs cloud processing
openaiApiKey         // Encrypted OpenAI key
anthropicApiKey      // Encrypted Anthropic key
geminiApiKey         // Encrypted Gemini key
groqApiKey           // Encrypted Groq key
language             // Language code (e.g., "en", "auto")
agentName            // Custom AI agent name
reasoningModel       // Selected reasoning model ID
reasoningProvider    // AI provider (openai/anthropic/gemini/groq/local)
hotkey               // Custom hotkey configuration
hasCompletedOnboarding  // Onboarding completion flag
```

### Code Style
- **TypeScript** for new React components (`.tsx`)
- **JavaScript** for main process managers (`.js`)
- **shadcn/ui** patterns for UI components
- Descriptive error messages for user-facing errors
- Comprehensive debug logging with `debugLogger`
- Clean up resources (listeners, files, processes)

---

## Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| No audio detected | Check FFmpeg path, verify mic permissions, check debug logs |
| Transcription fails | Ensure Python/Whisper installed, check temp file creation |
| Clipboard not working | macOS: check accessibility permissions, uses AppleScript fallback |
| Build signing fails | Use `npm run pack` for unsigned builds, or set up Apple Developer account |
| Hotkey not working | Check for conflicts, try changing hotkey in settings |

### Debug Mode
Enable with `.env`:
```env
OPENWHISPR_LOG_LEVEL=debug
```
Or launch with `--log-level=debug`. Logs saved to platform app data directory.

### Platform-Specific Notes

**macOS:**
- Requires Accessibility permissions for clipboard paste
- Globe key requires Xcode CLI tools (`xcode-select --install`)
- Dock icon visible with activity indicator

**Windows:**
- Python PATH handled automatically by installer
- Uses standard clipboard APIs
- NSIS installer for distribution

**Linux:**
- Supports AppImage, deb, rpm, tar.gz, Flatpak
- Requires `xdotool` (X11) or `wtype` (Wayland) for paste
- KDE Wayland needs `kdotool` for terminal detection

---

## Database Schema

```sql
CREATE TABLE transcriptions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
  original_text TEXT NOT NULL,
  processed_text TEXT,
  is_processed BOOLEAN DEFAULT 0,
  processing_method TEXT DEFAULT 'none',
  agent_name TEXT,
  error TEXT
);
```

---

## Whisper Models

Local models stored in `~/.cache/whisper/`:

| Model | Size | Quality | Speed |
|-------|------|---------|-------|
| tiny | 39MB | Lowest | Fastest |
| base | 74MB | Good balance | Fast |
| small | 244MB | Better | Medium |
| medium | 769MB | High | Slower |
| large | 1.5GB | Best | Slowest |
| turbo | 809MB | Good | Fast |

---

## Build & Release

### Development Build (Unsigned)
```bash
npm run pack
# Output: dist/mac-arm64/Whispr.app (or platform equivalent)
```

### Production Build (Signed)
```bash
npm run build:mac    # Requires Apple Developer account
npm run build:win    # Requires code signing cert
npm run build:linux  # No signing required
```

### ASAR Unpacking
These are unpacked from ASAR for native module access:
- `ffmpeg-static` (bundled FFmpeg binary)
- `better-sqlite3` (native SQLite module)
- `resources/` (Python runtime, Swift binaries)

---

## Testing Checklist

Before submitting changes:
- [ ] Test both local and cloud processing modes
- [ ] Verify global hotkey works
- [ ] Check clipboard pasting works
- [ ] Test with different audio input devices
- [ ] Verify Python auto-installation flow
- [ ] Test agent naming functionality
- [ ] Check all AI providers (OpenAI, Anthropic, Gemini, Groq)
- [ ] Run `npm run format` before committing

---

## Quick Fixes

### Reset App State
```bash
# macOS
rm -rf ~/Library/Application\ Support/whispr/
rm -rf ~/.cache/whisper/

# Windows
rd /s /q %APPDATA%\whispr
rd /s /q %USERPROFILE%\.cache\whisper
```

### Rebuild Globe Listener (macOS)
```bash
npm run compile:globe
```

### Clear Python Environment
The app uses an isolated venv in app data directory. To reset:
```bash
# macOS
rm -rf ~/Library/Application\ Support/whispr/python-venv/

# Windows
rd /s /q %APPDATA%\whispr\python-venv
```


## .omi/ — Project Agent

This project has an OMI handoff log at `.omi/log.md`. **Before ending any session, call `./.omi/scripts/omi-log "<summary>"`** to log what you did. See `.omi/CLAUDE.md` for the full contract and `.omi/INTEGRITY.md` for what NEVER to log (secrets, PII).

The log is committed to git so it travels between machines. When Mike syncs this project to his iMac, OMI's SessionStart hook ingests new entries automatically — your work transfers to OMI's persistent brain without manual intervention.
