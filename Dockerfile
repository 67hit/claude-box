FROM docker.io/debian:13.8-slim
LABEL description="Claude Code, Codex and Antigravity in a restricted Podman container"

# Fail the build when a download in a "curl | sh" pipe fails.
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Essential packages for the build, run.sh and the agents. Others are in packages.txt.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        less \
        procps \
        ripgrep \
        zsh \
    && rm -rf /var/lib/apt/lists/*

# Hugo static site generator installation. When changing the version, also update the
# checksum, from hugo_<version>_checksums.txt on the Hugo release page.
ENV HUGO_VERSION=0.172.0
ENV HUGO_SHA256=6c945801f805c730c37dfc6ab98a06f98bd75f105bb5f9d8ce8ad4c1b7f15034
RUN set -eux; \
    archive="hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz"; \
    release_url="https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}"; \
    curl -fsSLo "/tmp/${archive}" "${release_url}/${archive}"; \
    echo "${HUGO_SHA256}  /tmp/${archive}" | sha256sum -c -; \
    tar -xz --no-same-owner -C /usr/local/bin -f "/tmp/${archive}" hugo; \
    rm -f "/tmp/${archive}"

# Codex has no environment variables for these, so use its system-wide config.
# Settings in ~/.codex/config.toml take priority over this file.
RUN mkdir -p /etc/codex \
    && printf '%s\n' \
        'check_for_update_on_startup = false' \
        '[analytics]' \
        'enabled = false' \
        > /etc/codex/config.toml

RUN useradd -m -u 1001 -s /bin/zsh agent
USER agent
WORKDIR /home/agent

# An empty .zshrc keeps zsh from offering its first-run setup menu.
RUN touch /home/agent/.zshrc

# The installer leaves a starter config behind. Remove it so that containers for the
# other agents have no Claude config; run.sh mounts the real one for Claude.
RUN curl -fsSL https://claude.ai/install.sh | bash \
    && rm -rf /home/agent/.claude /home/agent/.claude.json

# The Codex installer puts its binary under CODEX_HOME (default ~/.codex), which
# run.sh mounts from the host. Install it elsewhere so the mount doesn't hide it.
RUN curl -fsSL https://chatgpt.com/codex/install.sh \
    | CODEX_HOME=/home/agent/.local/share/codex CODEX_NON_INTERACTIVE=1 sh

RUN curl -fsSL https://antigravity.google/cli/install.sh | bash

# Packages from packages.txt, or from packages.local.txt if build.sh finds one. This comes
# after the agents so that changing the list doesn't install them again.
ARG PACKAGES_FILE=packages.txt
USER root
COPY ${PACKAGES_FILE} /tmp/packages.txt
RUN apt-get update \
    && sed 's/#.*//' /tmp/packages.txt \
        | xargs -r apt-get install -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/* /tmp/packages.txt
USER agent

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/agent/.local/bin
ENV SHELL=/bin/zsh
ENV LANG=C.UTF-8

# Claude Code
ENV DISABLE_TELEMETRY=1
ENV DISABLE_AUTOUPDATER=1
ENV ANTHROPIC_MODEL=claude-opus-5-6
ENV CLAUDE_CODE_EFFORT_LEVEL=high

# Antigravity. There is no keyring in the container, so keep the login in
# ~/.gemini, which run.sh mounts from the host.
ENV AGY_CLI_DISABLE_AUTO_UPDATE=true
ENV AGY_CLI_FORCE_FILE_TOKEN_STORAGE=true

CMD ["zsh"]
