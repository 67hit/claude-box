#!/usr/bin/bash

set -eo pipefail

IMAGE=ai-agent-box

podman build --format docker -t "$IMAGE" . 2>&1 | tee build.log
