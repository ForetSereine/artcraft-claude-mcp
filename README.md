# artcraft-claude-mcp

**English** | [Français](README.fr.md)

Edit videos *together* with Claude in **FilmCraft** and **EffectCraft** (the ArtCraft apps). Claude works inside the windows you already have open: it inspects the project, imports media, places clips, adds effects and keyframes, renders preview frames, and you watch every change live.

This repository does **not** contain an MCP server. Both apps ship one (`filmcraft-cli mcp` and `effectcraft-cli mcp`, stdio). What you get here is everything around it that took a while to figure out:

- two launchers that start the apps in **bridge mode** (control port open);
- a ready-to-edit `claude_desktop_config.json` example;
- the fixes for the problems hit along the way (wrong config file, broken JSON, missing transcription…).

Tested on Windows 11 with FilmCraft 0.20.1 (and a nightly build), EffectCraft 0.24.1 and Claude Desktop from the Microsoft Store, in December 2026.

## Contents

| Path | What it is |
| --- | --- |
| `launchers/FilmCraft-bridge.bat` | Starts FilmCraft with its control port on `9876` |
| `launchers/EffectCraft-bridge.bat` | Starts EffectCraft with its control port on `9877` |
| `config/claude_desktop_config.example.json` | The two `mcpServers` entries for Claude Desktop |

## Requirements

- Windows 10 or 11.
- FilmCraft and EffectCraft installed with the ArtCraft Launcher (MSI). The CLIs end up in:
  - `C:\Program Files\ArtCraft\FilmCraft\filmcraft-cli.exe`
  - `C:\Program Files\ArtCraft\EffectCraft\effectcraft-cli.exe`
- Claude Desktop.

## Setup

### 1. Create the FilmCraft control token

FilmCraft's bridge is protected by a 64-character hex token. Generate one in PowerShell and store it as a user environment variable:

```powershell
$b = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
$token = ($b | ForEach-Object { $_.ToString('x2') }) -join ''
[Environment]::SetEnvironmentVariable('FILMCRAFT_CONTROL_TOKEN', $token, 'User')
$token   # copy it, you need it in step 3
```

EffectCraft needs nothing here: the CLI reads its per-launch key automatically.

### 2. Get the launchers

Copy the two `.bat` files from `launchers/` anywhere you like (the Desktop is handy). If your apps are not in the default folder, edit the `*_EXE` line at the top of each file.

### 3. Add the servers to Claude Desktop

Find the right config file. **This is the trap:**

| Claude Desktop version | Config file |
| --- | --- |
| Microsoft Store | `%LOCALAPPDATA%\Claude-Data\claude_<id>\claude_desktop_config.json` |
| Classic installer | `%APPDATA%\Claude\claude_desktop_config.json` |

The Store version ignores `%APPDATA%\Claude\`. If your servers never show up, you are probably editing the wrong file.

Then:

1. Quit Claude completely, otherwise it rewrites the file on exit:
   ```powershell
   Stop-Process -Name claude -Force
   ```
2. Merge the content of `config/claude_desktop_config.example.json` into the existing `mcpServers` object (create it if missing) and paste your token in place of `REPLACE_WITH_YOUR_64_HEX_TOKEN`.
3. Check the JSON is valid before saving:
   ```powershell
   Get-Content "<path to claude_desktop_config.json>" -Raw | ConvertFrom-Json | Out-Null
   ```
   No output means it is valid.

### 4. Start in the right order

1. Close every FilmCraft and EffectCraft window.
2. Run `FilmCraft-bridge.bat` and `EffectCraft-bridge.bat`.
3. Start Claude Desktop.

Ask Claude something like *"inspect the open FilmCraft project"*. If it answers with your sequence, you are done.

## What Claude can do

The tools come from the apps themselves and change with their versions. With the versions above, they include:

- **FilmCraft**: inspect the project and sequences, import media, run editor commands (single or batched), render a frame or a preview, and drive the UI (screenshot, click, drag, type, keys).
- **EffectCraft**: inspect the project, comps, layers and properties, add effects and keyframes, set properties, undo and redo, render a frame or a preview, save, and drive the UI.

## Other modes

- **Headless** (no window, CPU only): `"args": ["mcp"]` without `--bridge`. Fine for scripted jobs, not for editing together.
- **Recent FilmCraft builds**: `filmcraft-cli mcp` with no option drives the open window if *Settings › AI Integrations › Let AI agents use this window* is turned on. `--control` and `--bridge` still work.

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| No *Developer* menu in Claude Desktop settings | Edit the config file by hand (step 3). |
| Servers missing after restart | Wrong config file (Store vs classic), see the table in step 3. MCP logs: `%LOCALAPPDATA%\Claude\logs\mcp.log`. |
| Servers missing and the log shows a parse error | Invalid JSON, often a block pasted after the final `}`. Put the entries inside `mcpServers` and validate (step 3.3). |
| Your edits to the config disappear | Claude was running and rewrote it. Stop it first. |
| EffectCraft runs slowly on the CPU | It started headless. Use the launcher (bridge mode) or turn on the AI agents option in the ArtCraft Launcher. |
| `sequence.transcribe` says *speech-to-text is not available in this build* | Your FilmCraft build has no Whisper. Builds published since 8 December 2026 include it: download the `…-windows-x86_64-nightly.zip` asset from a release (not `.unsigned.zip`, not `.pkg`, not *Source code*), unzip it and point `FILMCRAFT_EXE` in the launcher to its `filmcraft.exe`. The Whisper model is downloaded to `%APPDATA%\FilmCraft\models`. |

## Related

- [craftlink](https://github.com/ForetSereine/craftlink): Dynamic Link for ArtCraft, sends clips from FilmCraft to EffectCraft and brings the render back.

## License

MIT, see [LICENSE](LICENSE). FilmCraft, EffectCraft and ArtCraft belong to their authors; this repository only contains configuration and documentation.
