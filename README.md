# ai-agent-box

A simple setup for running AI agents (Claude Code, OpenAI Codex CLI and Google Antigravity CLI) with restricted access, under `podman`.

## Quick Start

1. **Build the image:**
   ```bash
   ./build.sh
   ```

2. **Run with Claude (default):**
   ```bash
   ./run.sh
   # or use the convenience script
   ./claude.sh
   ```
   Once running, type `claude` to start the session.

3. **Run with Codex:**
   ```bash
   ./run.sh --codex
   # or use the convenience script
   ./codex.sh
   ```
   Once running, type `codex` to start the session.

4. **Run with Antigravity** (uses its own Debian image, because it doesn't support Alpine):
   ```bash
   ./build.sh antigravity
   ./run.sh --antigravity
   # or use the convenience script
   ./antigravity.sh
   ```
   Once running, type `agy` to start the session.

## Configuration

### Claude Code
Claude Code uses configuration from:
- `~/.claude/` - Claude configuration directory
- `~/.claude.json` - Claude settings file

### OpenAI Codex CLI
Codex uses `~/.codex/`, which holds its settings (`config.toml`) and login (`auth.json`).
`auth.json` contains access tokens in plain text, so treat it like a password.

To log in, start the container with `./codex.sh` and use one of:
- **ChatGPT plan:** enable device code login in your ChatGPT security settings, then run
  `codex login --device-auth` and open the link in your browser.
- **API key:** run `codex login --with-api-key`, paste the key, then press Enter and Ctrl+D.

### Google Antigravity CLI
Antigravity replaces Gemini CLI for individual Google accounts. It uses `~/.gemini/`,
which also holds its login token in a file, so treat that directory like a password.

To log in, start the container with `./antigravity.sh`, run `agy login --no-browser`,
open the link in your browser and paste the code back into the terminal.

## Usage

### Basic usage
```bash
./run.sh [--claude|--codex|--antigravity] [additional arguments]
```

### Examples
```bash
# Run Claude interactively (default)
./run.sh

# Run Codex interactively
./run.sh --codex

# Execute a command with Claude configuration
./run.sh --claude ls -la

# Execute a command with Codex configuration
./run.sh --codex python3 script.py
```

### Help
```bash
./run.sh --help
```

## Files

- `build.sh` - Build the main image, or the Antigravity one with `./build.sh antigravity`
- `run.sh` - Run the container with mode selection
- `claude.sh` - Convenience wrapper for Claude mode
- `codex.sh` - Convenience wrapper for Codex mode
- `antigravity.sh` - Convenience wrapper for Antigravity mode
- `Dockerfile` - Main container image definition
- `Dockerfile.antigravity` - Antigravity image definition (Debian)
- `.env.example` - Example environment variables

## Credits

*Some of this was taken from [here](https://github.com/EvanCarroll/claude-podman).*
