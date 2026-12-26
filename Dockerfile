FROM docker.io/alpine:3.22
LABEL description="Claude Code in a restricted Podman container"

RUN apk add --no-cache \
bash zsh curl jq \
libgcc libstdc++ ripgrep \
python3 \
py3-pip \
gcc-arm-none-eabi \
g++-arm-none-eabi \
newlib-arm-none-eabi \
make \
git \
go \
pandoc-cli

ENV HUGO_VERSION=0.172.0
RUN wget -O hugo.tar.gz "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz"
RUN tar -xf hugo.tar.gz hugo -C /usr/bin
RUN apk add --update libc6-compat

RUN adduser -D -u 1001 agent
USER agent

RUN curl -fsSL https://claude.ai/install.sh | bash

# The Codex installer puts its binary under CODEX_HOME (default ~/.codex), which
# run.sh mounts from the host. Install it elsewhere so the mount doesn't hide it.
RUN curl -fsSL https://chatgpt.com/codex/install.sh \
    | CODEX_HOME=/home/agent/.local/share/codex CODEX_NON_INTERACTIVE=1 sh

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/agent/.local/bin
ENV SHELL=/bin/zsh
ENV DISABLE_TELEMETRY=1
ENV DISABLE_AUTOUPDATER=1

ENV ANTHROPIC_MODEL=claude-opus-5-6
ENV CLAUDE_CODE_EFFORT_LEVEL=high

CMD ["zsh"]
