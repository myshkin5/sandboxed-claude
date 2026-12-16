FROM node:24-bookworm-slim

# Pinned tool versions: bump by hand, then rebuild.
#   OpenTofu: https://github.com/opentofu/opentofu/releases
#   AWS CLI:  https://github.com/aws/aws-cli/tags (v2 = 2.x)
ARG OPENTOFU_VERSION=1.13.11
ARG AWSCLI_VERSION=2.43.7

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl direnv dnsutils git rsync unzip \
 && rm -rf /var/lib/apt/lists/*

# OpenTofu (checksum checked against the release's SHA256SUMS)
RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    cd /tmp; \
    curl -fsSLO "https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_linux_${arch}.zip"; \
    curl -fsSLO "https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_SHA256SUMS"; \
    grep " tofu_${OPENTOFU_VERSION}_linux_${arch}.zip\$" "tofu_${OPENTOFU_VERSION}_SHA256SUMS" | sha256sum -c -; \
    unzip -q "tofu_${OPENTOFU_VERSION}_linux_${arch}.zip" tofu -d /usr/local/bin; \
    rm -f /tmp/tofu_*; \
    tofu version

# AWS CLI v2
RUN set -eux; \
    cd /tmp; \
    curl -fsSL -o awscliv2.zip "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m)-${AWSCLI_VERSION}.zip"; \
    unzip -q awscliv2.zip; \
    ./aws/install; \
    rm -rf /tmp/aws /tmp/awscliv2.zip; \
    aws --version

ARG CLAUDE_CODE_VERSION
RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}

ENV DISABLE_AUTOUPDATER=1
USER node
WORKDIR /workspace
