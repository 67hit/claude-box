#!/usr/bin/bash

set -e

IMAGE=ai-agent-box
MODE="claude"
OPEN_SHELL=false

usage() {
    cat <<USAGE
Usage: $0 [--claude|--codex|--antigravity] [agent arguments]
       $0 [--claude|--codex|--antigravity] --shell [command]

  --claude       Start Claude Code (default)
  --codex        Start OpenAI Codex CLI
  --antigravity  Start Google Antigravity CLI
  --shell        Open zsh, or run a command, instead of starting the agent
  --             Pass everything after this to the agent, even options like --help

Examples:
  $0                              # Start Claude
  $0 --codex                      # Start Codex
  $0 --codex login --device-auth  # Pass arguments to Codex
  $0 --codex --shell              # Open zsh with Codex's login attached
  $0 --shell ls -la               # Run a command
USAGE
}

# Parse command-line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --claude)
            MODE="claude"
            shift
            ;;
        --codex)
            MODE="codex"
            shift
            ;;
        --antigravity)
            MODE="antigravity"
            shift
            ;;
        --shell)
            OPEN_SHELL=true
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        *)
            break
            ;;
    esac
done

# The current folder is shared with the agent. Refuse to share the home folder or anything
# above it, which would expose every agent's login, SSH keys and other private files.
HERE=$(pwd -P)
HOME_REAL=$(readlink -f "$HOME")
if [[ "${HOME_REAL}/" == "${HERE%/}/"* ]]; then
    echo "Error: Not starting in '$PWD', because the agent could read your whole home folder."
    echo "Change to a project folder first."
    exit 1
fi

# Also refuse hidden folders in the home folder, such as ~/.ssh, ~/.gnupg or ~/.config, and
# anything inside them. Check $PWD too, in case one of them is a link to another place.
if [[ "$HERE" == "${HOME_REAL%/}"/.* || "$PWD" == "${HOME%/}"/.* ]]; then
    echo "Error: Not starting in '$PWD', because hidden folders in your home folder"
    echo "often hold keys, passwords or logins. Change to a project folder first."
    exit 1
fi

if ! podman image exists "$IMAGE" 2>/dev/null; then
    echo "Error: Image '$IMAGE' not found. Please build it first with ./build.sh"
    exit 1
fi

# Attach only the chosen agent's settings and login. Podman needs these paths to exist,
# so create any that are missing, readable only by you.
OLD_UMASK=$(umask)
umask 077
if [ "$MODE" = "claude" ]; then
    AGENT_CMD=claude
    mkdir -p "${HOME}/.claude"
    [ -e "${HOME}/.claude.json" ] || echo '{}' > "${HOME}/.claude.json"
    VOLUME_MOUNTS=(
        -v "${HOME}/.claude:/home/agent/.claude"
        -v "${HOME}/.claude.json:/home/agent/.claude.json"
    )
elif [ "$MODE" = "codex" ]; then
    AGENT_CMD=codex
    mkdir -p "${HOME}/.codex"
    VOLUME_MOUNTS=(
        -v "${HOME}/.codex:/home/agent/.codex"
    )
elif [ "$MODE" = "antigravity" ]; then
    AGENT_CMD=agy
    mkdir -p "${HOME}/.gemini"
    VOLUME_MOUNTS=(
        -v "${HOME}/.gemini:/home/agent/.gemini"
    )
fi

# ~/persist is shared by all agents and survives when the container is removed
PERSIST_HOST="${HOME}/.agent-box"
PERSIST=/home/agent/persist
mkdir -p "$PERSIST_HOST"
chmod 700 "$PERSIST_HOST"
umask "$OLD_UMASK"
VOLUME_MOUNTS+=(-v "${PERSIST_HOST}:${PERSIST}")
PERSIST_ENV=(
    -e "HISTFILE=${PERSIST}/zsh_history"
    -e HISTSIZE=10000
    -e SAVEHIST=10000
    -e "GOMODCACHE=${PERSIST}/cache/go-mod"
    -e "GOCACHE=${PERSIST}/cache/go-build"
    -e "PIP_CACHE_DIR=${PERSIST}/cache/pip"
)

if [ "$OPEN_SHELL" = true ]; then
    CMD=("${@:-zsh}")
else
    CMD=("$AGENT_CMD" "$@")
fi

# --init cleans up finished child processes. The other options stop the agent from gaining
# extra privileges and limit runaway processes.
podman run \
    --init \
    --cap-drop=all \
    --security-opt=no-new-privileges \
    --pids-limit=2048 \
    "${VOLUME_MOUNTS[@]}" \
    "${PERSIST_ENV[@]}" \
    -v "${PWD}:${PWD}" \
    -w "$PWD" \
    -i \
    -t \
    --rm \
    --userns keep-id:uid=1001,gid=1001 \
    --user agent \
    "$IMAGE" "${CMD[@]}"
