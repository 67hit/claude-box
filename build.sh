#!/usr/bin/bash

set -eo pipefail

case "${1:-main}" in
    main)
        IMAGE=ai-agent-box
        DOCKERFILE=Dockerfile
        ;;
    antigravity)
        IMAGE=antigravity-box
        DOCKERFILE=Dockerfile.antigravity
        ;;
    *)
        echo "Usage: $0 [main|antigravity]"
        exit 1
        ;;
esac

podman build --format docker -f "$DOCKERFILE" -t "$IMAGE" . 2>&1 | tee build.log
