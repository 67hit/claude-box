# claude-box

A simple setup for running AI coding agents with restricted access, in a
<code>[podman](https://en.wikipedia.org/wiki/Podman)</code> container. (See comparison with `docker`
[here]( https://dev.to/mechcloud_academy/docker-vs-podman-an-in-depth-comparison-2025-2eia).)
It includes Claude Code, OpenAI Codex CLI and Google Antigravity CLI.

An agent running directly on your machine can read everything you can, including SSH keys and
other private files. Here, it can only reach:

- the project folder you start it from
- its own settings and login, not those of the other agents
- a small folder shared by all agents (see [What is kept](#what-is-kept))

It still has normal internet access, and can read any passwords or keys stored in the project
folder itself.

## Installation

These steps are for Linux Mint, and should also work on Debian and Ubuntu. You need Podman 4.3
or newer; check with `podman --version`.

1. **Install Podman:**
   ```bash
   sudo apt install podman catatonit
   ```
   `catatonit` is the small init process that `run.sh` starts in the container. It cleans up
   finished child processes, which could otherwise pile up in long sessions. It is often
   installed together with `podman`, but the container won't start without it.

2. **Build the image** in this folder:
   ```bash
   ./build.sh
   ```
   To change what is installed, see [Packages and tools](#packages-and-tools) first.

3. **Add aliases** to `~/.bashrc` (or `~/.zshrc` if you use zsh), so you can start the agents
   from any project folder. Replace `/path/to/claude-box` with the path of this folder:
   ```bash
   alias claude='/path/to/claude-box/claude.sh'
   alias codex='/path/to/claude-box/codex.sh'
   alias antigravity='/path/to/claude-box/antigravity.sh'
   ```
   Then open a new terminal. If an agent is also installed directly on your machine, its alias
   takes priority over it.

4. **Start an agent and log in.** Go to your project folder, run `claude`, `codex` or
   `antigravity`, and follow its login instructions. You only need to log in once per agent.

   For Codex, choose **Sign in with Device Code**. The first option, **Sign in with ChatGPT**,
   doesn't work here, because your browser can't reach Codex inside the container. You may
   need to enable device code login in your ChatGPT security settings first.

The agents won't start from your home folder, anything above it, or a hidden folder in it such
as `~/.ssh` or `~/.config`, because they could then read your private files.

## Configuration

### Agents

Each agent keeps its settings and login in your home folder. `run.sh` creates these files and
folders if they are missing. They can contain login tokens in plain text, so treat them like
passwords.

| Agent | Settings and login |
|---|---|
| Claude Code | `~/.claude/` and `~/.claude.json` |
| OpenAI Codex CLI | `~/.codex/` |
| Google Antigravity CLI | `~/.gemini/` |

The image turns off Codex's update check and analytics in `/etc/codex/config.toml`. Your own
`~/.codex/config.toml` takes priority.

You can also log in to Codex and Antigravity with a command:

```bash
codex login --device-auth       # ChatGPT plan
codex login --with-api-key      # Paste the API key, then press Enter and Ctrl+D
antigravity login --no-browser  # Open the link and paste the code back
```

### Packages and tools

Two files control what is installed besides the agents and a few essential packages:

- `packages.txt` lists Debian packages, such as Go, Python and pandoc.
- `tools.sh` installs tools that aren't Debian packages, currently Hugo.

To change them without changing the repository, copy the one you need, edit it and rebuild:

```bash
cp packages.txt packages.local.txt
cp tools.sh tools.local.sh
./build.sh
```

When a local file exists, `build.sh` uses it instead of the original, and Git ignores it. An
empty local file installs nothing from that step. For example, to leave out Hugo:

```bash
touch tools.local.sh
./build.sh
```

Your local copies don't pick up later changes to the originals, such as a new Hugo version.

## Usage

The aliases run small scripts that call `run.sh`, which you can also use directly:

```bash
./run.sh [--claude|--codex|--antigravity] [agent arguments]
./run.sh [--claude|--codex|--antigravity] --shell [command]
```

Claude is the default. The aliases accept the same arguments, for example `claude --resume`.

```bash
./run.sh                    # Start Claude
./run.sh --codex            # Start Codex
./run.sh --claude --resume  # Pass arguments to the agent
./run.sh --codex --shell    # Open zsh with Codex's login attached
./run.sh --shell ls -la     # Run a command
./run.sh --codex -- --help  # Show the agent's own help
./run.sh --help             # Show help for run.sh
```

### Updating

The agents don't update themselves in the container, and a normal build reuses steps that
haven't changed. To get the latest agents and Debian packages, rebuild everything:

```bash
./build.sh --no-cache
```

### Cleaning up

Each rebuild can leave the previous image behind, which takes 2 GB or more. To see how much
space Podman uses and remove the leftovers:

```bash
podman system df    # Show the space used by images and containers
podman images       # List images; leftovers are shown as <none>
podman image prune  # Remove the leftovers, after asking you to confirm
```

`podman image prune` covers all your Podman images, not only this one, but leaves named images
alone. Other useful commands:

```bash
podman ps                 # List running containers
podman stop <name>        # Stop a container that is stuck
podman rmi ai-agent-box   # Remove the image completely; build.sh creates it again
```

Removing images doesn't affect your projects, logins or `~/.agent-box`.

### What is kept

The container is removed when you quit. These are stored on the host and survive:

- the project folder you started from
- the chosen agent's settings and login (see [Agents](#agents))
- `~/persist` in the container, which is `~/.agent-box` on the host

`~/persist` also holds the zsh history and the Go and pip download caches. Every agent
can read and change it, so don't keep passwords or keys there. Tools you install in a running
container are lost; to keep them, see
[Packages and tools](#packages-and-tools).

## Files

- `build.sh` - Build the container image
- `run.sh` - Start an agent or a shell in the container
- `claude.sh` - Shortcut that starts Claude
- `codex.sh` - Shortcut that starts Codex
- `antigravity.sh` - Shortcut that starts Antigravity
- `Dockerfile` - Container image definition
- `packages.txt` - Debian packages to install in the image
- `tools.sh` - Installs tools that aren't Debian packages

## Credits

*Some of the inspiration came from [here](https://github.com/EvanCarroll/claude-podman).  Most of this was written by Claude with appropriate guidance.*
