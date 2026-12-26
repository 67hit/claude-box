#!/usr/bin/bash

set -e

IMAGE=ai-agent-box
MODE="claude"
BUILD_CMD="./build.sh"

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
            IMAGE=antigravity-box
            BUILD_CMD="./build.sh antigravity"
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [--claude|--codex|--antigravity] [additional arguments]"
            echo "  --claude  Run with Claude Code (default)"
            echo "  --codex   Run with OpenAI Codex CLI"
            echo "  --antigravity  Run with Google Antigravity CLI (separate Debian image)"
            echo ""
            echo "Examples:"
            echo "  $0                    # Run with Claude (default)"
            echo "  $0 --claude           # Run with Claude"
            echo "  $0 --codex            # Run with Codex"
            echo "  $0 --antigravity      # Run with Antigravity"
            echo "  $0 --claude ls -la    # Run command with Claude config"
            exit 0
            ;;
        *)
            break
            ;;
    esac
done

if ! podman image exists "$IMAGE" 2>/dev/null; then
    echo "Error: Image '$IMAGE' not found. Please build it first with $BUILD_CMD"
    exit 1
fi

# Configure volume mounts based on mode
if [ "$MODE" = "claude" ]; then
    VOLUME_MOUNTS=(
        -v "${HOME}/.claude:/home/agent/.claude"
        -v "${HOME}/.claude.json:/home/agent/.claude.json"
    )
elif [ "$MODE" = "codex" ]; then
    mkdir -p "${HOME}/.codex"
    VOLUME_MOUNTS=(
        -v "${HOME}/.codex:/home/agent/.codex"
    )
elif [ "$MODE" = "antigravity" ]; then
    mkdir -p "${HOME}/.gemini"
    VOLUME_MOUNTS=(
        -v "${HOME}/.gemini:/home/agent/.gemini"
    )
fi

podman run \
    "${VOLUME_MOUNTS[@]}" \
    -v "${PWD}:${PWD}" \
    -w "$PWD" \
    -i \
    -t \
    --rm \
    --userns keep-id:uid=1001,gid=1001 \
    --user agent \
    "$IMAGE" "$@"
