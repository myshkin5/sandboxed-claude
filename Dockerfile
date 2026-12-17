FROM node:24-bookworm-slim

# Tool versions are required build args, normally supplied by sandboxed-claude
# (which looks up the latest release unless you pin one). To build by hand:
#   podman build --build-arg CLAUDE_CODE_VERSION=2.1.348 \
#     --build-arg OPENTOFU_VERSION=1.13.11 --build-arg AWSCLI_VERSION=2.44.1 .
# Each ARG sits just before the step that uses it, so bumping one tool only
# rebuilds from there.

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl direnv dnsutils gh git jq rsync unzip \
 && rm -rf /var/lib/apt/lists/*

# OpenTofu (checksum checked against the release's SHA256SUMS)
ARG OPENTOFU_VERSION
RUN set -eux; \
    : "${OPENTOFU_VERSION:?build arg OPENTOFU_VERSION is required}"; \
    arch="$(dpkg --print-architecture)"; \
    cd /tmp; \
    curl -fsSLO "https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_linux_${arch}.zip"; \
    curl -fsSLO "https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_SHA256SUMS"; \
    grep " tofu_${OPENTOFU_VERSION}_linux_${arch}.zip\$" "tofu_${OPENTOFU_VERSION}_SHA256SUMS" | sha256sum -c -; \
    unzip -q "tofu_${OPENTOFU_VERSION}_linux_${arch}.zip" tofu -d /usr/local/bin; \
    rm -f /tmp/tofu_*; \
    tofu version

# AWS CLI v2
ARG AWSCLI_VERSION
RUN set -eux; \
    : "${AWSCLI_VERSION:?build arg AWSCLI_VERSION is required}"; \
    cd /tmp; \
    curl -fsSL -o awscliv2.zip "https://awscli.amazonaws.com/awscli-exe-linux-$(uname -m)-${AWSCLI_VERSION}.zip"; \
    unzip -q awscliv2.zip; \
    ./aws/install; \
    rm -rf /tmp/aws /tmp/awscliv2.zip; \
    aws --version

ARG CLAUDE_CODE_VERSION
RUN : "${CLAUDE_CODE_VERSION:?build arg CLAUDE_CODE_VERSION is required}"; \
    npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}"

ENV DISABLE_AUTOUPDATER=1
USER node
WORKDIR /workspace
