FROM docker.io/node:23-alpine
LABEL description="Claude Code in a restricted Podman container"

RUN apk add --no-cache bash zsh curl jq libgcc libstdc++ ripgrep \
                        python3 \
                        py3-pip \
                        gcc-arm-none-eabi \
                        g++-arm-none-eabi \
                        newlib-arm-none-eabi \
                        make \
                        git \
                        go

ENV HUGO_VERSION=0.172.0
RUN wget -O hugo.tar.gz "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz"
RUN tar -xf hugo.tar.gz hugo -C /usr/bin
RUN apk add --update libc6-compat libstdc++



RUN adduser -D -u 1001 agent
USER agent

RUN curl -fsSL https://claude.ai/install.sh | bash

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/agent/.local/bin
ENV SHELL=/bin/zsh
ENV DISABLE_TELEMETRY=1
ENV DISABLE_AUTOUPDATER=1

ENV ANTHROPIC_MODEL=claude-opus-5-6
ENV CLAUDE_CODE_EFFORT_LEVEL=high

CMD ["zsh"]
