# Development department workstation: Herdr (agent runtime) + a browser terminal (ttyd).
# Tim 2026-12-18: the dev team is isolated from home infra (no cluster/LAN access; see k8s home/dev-herdr).
FROM node:22-bookworm-slim

ARG HERDR_VERSION=0.9.5
ARG HERDR_SHA256=14d9e8bc8b4a9e0118d77c32266f76d461f09b40342eb23752960bd89f59929d
ARG TTYD_VERSION=1.7.7
ARG TTYD_SHA256=8a217c968aba172e0dbf3f34447218dc015bc4d5e59bf51db2f2cd12b7be4f55
ARG GH_VERSION=2.108.0
ARG CLAUDE_CODE_VERSION=2.1.353
ARG CODEX_VERSION=0.179.0
ARG PI_VERSION=1.10.0

RUN apt-get update && apt-get install -y --no-install-recommends \
      git openssh-client ca-certificates curl wget ripgrep fd-find jq less nano vim-tiny \
      python3 python3-pip python3-venv build-essential procps tini locales unzip zip \
 && sed -i 's/# en_GB.UTF-8/en_GB.UTF-8/' /etc/locale.gen && locale-gen \
 && rm -rf /var/lib/apt/lists/*

# Shared libraries Playwright's Chromium needs. Agents run as uid 1000 with no capabilities and cannot install them, so
# without this the Dev burns time unpacking .deb files (2026-12-22). Browsers themselves live in the persistent $HOME.
RUN npx -y playwright@1.66.1 install-deps chromium && rm -rf /var/lib/apt/lists/* /root/.npm

RUN curl -fsSL -o /usr/local/bin/herdr https://github.com/herdrdev/herdr/releases/download/v${HERDR_VERSION}/herdr-linux-x86_64 \
 && echo "${HERDR_SHA256}  /usr/local/bin/herdr" | sha256sum -c - \
 && curl -fsSL -o /usr/local/bin/ttyd https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/ttyd.x86_64 \
 && echo "${TTYD_SHA256}  /usr/local/bin/ttyd" | sha256sum -c - \
 && chmod 755 /usr/local/bin/herdr /usr/local/bin/ttyd \
 && curl -fsSL https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_amd64.tar.gz | tar -xz -C /tmp \
 && mv /tmp/gh_${GH_VERSION}_linux_amd64/bin/gh /usr/local/bin/gh && rm -rf /tmp/gh_*

RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION} @openai/codex@${CODEX_VERSION} @earendil-works/pi-coding-agent@${PI_VERSION} \
 && npm cache clean --force

# Antigravity CLI (agy, Google). Installer verifies the SHA-512 from Google's release manifest; the binary goes
# to /usr/local/bin so it does not depend on the persistent $HOME. Version is whatever Google ships at build time.
RUN mkdir -p /tmp/agy-home && curl -fsSL https://antigravity.google/cli/install.sh -o /tmp/agy-install.sh \
 && HOME=/tmp/agy-home bash /tmp/agy-install.sh --dir /usr/local/bin \
 && /usr/local/bin/agy --version && rm -rf /tmp/agy-home /tmp/agy-install.sh

# Login shells (Herdr panes) reset PATH from /etc/profile: keep the user tool dirs on it.
RUN printf '%s\n' 'export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$PATH"' 'export NPM_CONFIG_PREFIX="$HOME/.npm-global"' > /etc/profile.d/dev-path.sh

COPY defaults/ /etc/dev-herdr/
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 755 /usr/local/bin/entrypoint.sh

ENV LANG=en_GB.UTF-8 TERM=xterm-256color COLORTERM=truecolor HOME=/home/node \
    NPM_CONFIG_PREFIX=/home/node/.npm-global PATH=/home/node/.npm-global/bin:/home/node/.local/bin:$PATH
USER node
WORKDIR /home/node
EXPOSE 7681
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
