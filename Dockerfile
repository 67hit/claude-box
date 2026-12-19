FROM docker.io/node:23-alpine
LABEL description="Claude Code in a restricted Podman container"

RUN apk add --no-cache bash zsh curl jq \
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


RUN npm config set os linux
RUN npm install --omit=dev --no-audit --no-fund -g @anthropic-ai/claude-code
# RUN npm install --omit=dev --no-audit --no-fund -g @google/gemini-cli
RUN rm -rf /usr/local/lib/node_modules/npm/man/

RUN adduser -D -u 1001 agent

ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
ENV SHELL=/bin/zsh
ENV DISABLE_TELEMETRY=1
ENV DISABLE_AUTOUPDATER=1

ENV ANTHROPIC_MODEL=claude-opus-5-5
ENV CLAUDE_CODE_EFFORT_LEVEL=high

CMD ["zsh"]
