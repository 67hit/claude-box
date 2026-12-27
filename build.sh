#!/usr/bin/bash

set -eo pipefail

IMAGE=ai-agent-box
BUILD_ARGS=()

usage() {
    cat <<USAGE
Usage: $0 [--no-cache]

Build the '$IMAGE' container image. The output is also saved to build.log.

The packages in packages.txt are installed in the image, and tools.sh installs tools that
aren't Debian packages. To change either, copy it to packages.local.txt or tools.local.sh and
edit that; it is used instead when it exists.

  --no-cache  Rebuild every step instead of reusing earlier ones. Slower, but gets
              the latest agents and Debian packages.
  --help, -h  Show this help
USAGE
}

while [[ $# -gt 0 ]]; do
    case $1 in
        --no-cache)
            BUILD_ARGS+=(--no-cache)
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        *)
            echo "Error: Unknown option '$1'" >&2
            usage >&2
            exit 1
            ;;
    esac
done

PACKAGES_FILE=packages.txt
if [ -e packages.local.txt ]; then
    PACKAGES_FILE=packages.local.txt
fi
TOOLS_FILE=tools.sh
if [ -e tools.local.sh ]; then
    TOOLS_FILE=tools.local.sh
fi
echo "Using $PACKAGES_FILE and $TOOLS_FILE"
BUILD_ARGS+=(--build-arg "PACKAGES_FILE=$PACKAGES_FILE" --build-arg "TOOLS_FILE=$TOOLS_FILE")

podman build --format docker "${BUILD_ARGS[@]}" -t "$IMAGE" . 2>&1 | tee build.log
