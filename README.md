# ai-agent-box

A simple setup for running AI agents (Claude Code, OpenAI Codex CLI and Google Antigravity CLI) with restricted access, under `podman`.

## Quick Start

1. **Build the image:**
   ```bash
   ./build.sh
   ```

2. **Start an agent from your project folder:**
   ```bash
   /path/to/claude-box/claude.sh        # Claude Code
   /path/to/claude-box/codex.sh         # OpenAI Codex CLI
   /path/to/claude-box/antigravity.sh   # Google Antigravity CLI
   ```
   The folder you start from is the project the agent can see, so `run.sh` refuses to
   start from your home folder, anything above it, or a hidden folder in it such as
   `~/.ssh` or `~/.config`. Quitting the agent removes the container; see
   [What is kept](#what-is-kept).

## Configuration

### Claude Code
Claude Code uses configuration from:
- `~/.claude/` - Claude configuration directory
- `~/.claude.json` - Claude settings file

### OpenAI Codex CLI
Codex uses `~/.codex/`, which holds its settings (`config.toml`) and login (`auth.json`).
`auth.json` contains access tokens in plain text, so treat it like a password.
The image turns off Codex's update check and analytics in `/etc/codex/config.toml`;
your own `config.toml` takes priority.

To log in, use one of:
- **ChatGPT plan:** enable device code login in your ChatGPT security settings, then run
  `./codex.sh login --device-auth` and open the link in your browser.
- **API key:** run `./codex.sh login --with-api-key`, paste the key, then press Enter and Ctrl+D.

### Google Antigravity CLI
Antigravity replaces Gemini CLI for individual Google accounts. It uses `~/.gemini/`,
which also holds its login token in a file, so treat that directory like a password.

To log in, run `./antigravity.sh login --no-browser`, open the link in your browser and
paste the code back into the terminal.

## Usage

```bash
./run.sh [--claude|--codex|--antigravity] [agent arguments]
./run.sh [--claude|--codex|--antigravity] --shell [command]
```

Claude is the default. The shortcut scripts accept the same arguments.

```bash
./run.sh                    # Start Claude
./run.sh --codex            # Start Codex
./run.sh --claude --resume  # Pass arguments to the agent
./run.sh --codex --shell    # Open zsh with Codex's login attached
./run.sh --shell ls -la     # Run a command
./run.sh --codex -- --help  # Show the agent's own help
./run.sh --help             # Show help for run.sh
```

## Choosing packages

`packages.txt` lists the Debian packages to install, such as Go, Python and pandoc. To use
your own list without changing the repository, make a copy, edit it and rebuild:

```bash
cp packages.txt packages.local.txt
./build.sh
```

When `packages.local.txt` exists, `build.sh` uses it instead of `packages.txt`, and Git
ignores it. The essential packages and Hugo are in the `Dockerfile` and always installed.

## Updating

The agents don't update themselves in the container, and a normal build reuses steps that
haven't changed. To get the latest agents and Debian packages, rebuild everything:

```bash
./build.sh --no-cache
```

## What is kept

The container is removed when you quit. These are stored on the host and survive:

- the project folder you started from
- the chosen agent's settings and login (see [Configuration](#configuration))
- `~/persist` in the container, which is `~/.agent-box` on the host

`~/persist` also holds the zsh history and the Go and pip download caches. Every agent
can read and change it, so don't keep passwords or keys there. To add tools permanently,
see [Choosing packages](#choosing-packages), or add them to the `Dockerfile` if they aren't
Debian packages.

## Files

- `build.sh` - Build the container image
- `run.sh` - Start an agent or a shell in the container
- `claude.sh` - Shortcut that starts Claude
- `codex.sh` - Shortcut that starts Codex
- `antigravity.sh` - Shortcut that starts Antigravity
- `Dockerfile` - Container image definition
- `packages.txt` - Debian packages to install in the image

## Credits

*Some of this was taken from [here](https://github.com/EvanCarroll/claude-podman).*
