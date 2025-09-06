# Base stage with system dependencies and security hardening
FROM ubuntu:22.04 as base

# Create a dedicated user for better security
RUN groupadd -r devuser && useradd -r -g devuser -d /home/devuser -s /bin/bash -c "Development User" devuser
ENV HOME /home/devuser

# Single apt-get update for all system packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    gcc \
    bzip2 \
    file \
    libxcb1 \
    libx11-6 \
    libxcomposite1 \
    libxcursor1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxi6 \
    libxrandr2 \
    libxrender1 \
    libxss1 \
    libxtst6 \
    python3 \
    python3-pip \
    python3-pylsp \
    golang-go \
    gopls \
    && rm -rf /var/lib/apt/lists/* && \
    apt-get clean && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/* && \
    apt-get clean

# Install Node.js 18+ from NodeSource repository for modern JavaScript support
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs && \
    node --version && npm --version

# Install uv
RUN curl -LsSf https://astral.sh/uv/install.sh | sh

# Install gum for glamorous shell scripts
RUN curl -fsSL https://github.com/charmbracelet/gum/releases/download/v0.12.0/gum_0.12.0_Linux_x86_64.tar.gz | tar -xzf - -C /tmp && \
    mv /tmp/gum /usr/local/bin/gum && \
    chmod +x /usr/local/bin/gum

# Copy container entrypoint script
COPY scripts/container-entrypoint.sh /usr/local/bin/container-entrypoint.sh
RUN chmod +x /usr/local/bin/container-entrypoint.sh

# Set up environment for devuser with security hardening
ENV PATH="/home/devuser/.cargo/bin:/home/devuser/.local/bin:/home/devuser/.npm-global/bin:/go/bin:/usr/bin:${PATH}"
ENV PYTHONUNBUFFERED=1
ENV GOROOT /usr/lib/go
ENV GOPATH /home/devuser/go
ENV NPM_CONFIG_PREFIX "/home/devuser/.npm-global"

# Create necessary directories with proper permissions
RUN mkdir -p /workspace /tmp /var/tmp /var/account && \
    chmod 1777 /tmp /var/tmp && \
    chown -R root:root /tmp /var/tmp /var/account && \
    touch /var/account/acct && \
    chmod 644 /var/account/acct && \
    mkdir -p /home/devuser/.config /home/devuser/.cache /home/devuser/.local && \
    chown -R devuser:devuser /home/devuser && \
    chmod 750 /home/devuser

# Cache stage to pre-install Rust, Python, and Go tools
FROM base as cache
USER devuser

# Install Rust and set default toolchain
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
RUN ~/.cargo/bin/rustup default stable

# Ensure uv is available in PATH
ENV PATH="/home/devuser/.local/bin:${PATH}"

# Set up GOPATH and install global Go tools
RUN mkdir -p /home/devuser/go
RUN chown -R devuser:devuser /home/devuser/go
ENV GOPATH /home/devuser/go

# Install global NPM tools
RUN mkdir -p /home/devuser/.npm-global
RUN chown -R devuser:devuser /home/devuser/.npm-global
RUN npm install -g typescript@4.9.5 typescript-language-server @charmland/crush opencode-ai

# Install Goose CLI (codename goose) from official installer
USER root
RUN curl -fsSL https://github.com/block/goose/releases/download/stable/download_cli.sh | CONFIGURE=false bash && \
    goose --version && \
    chown devuser:devuser /home/devuser/.local/bin/goose

# Install aider using uv and fix permissions
RUN ~/.local/bin/uv tool install --force --python python3.12 aider-chat@latest && \
    find /home/devuser/.local/bin -name "aider*" -exec chmod +x {} \; && \
    find /home/devuser/.local/share/uv/tools -name "aider" -exec chmod +x {} \;

# Final application stage with filesystem protection
FROM base as app
USER devuser

# Copy cached dependencies from cache stage
COPY --from=cache /home/devuser/.cargo /home/devuser/.cargo
COPY --from=cache /home/devuser/.npm-global /home/devuser/.npm-global
COPY --from=cache /home/devuser/.local /home/devuser/.local
COPY --from=cache /usr/local/bin/gum /usr/local/bin/gum
COPY --from=cache /home/devuser/.local/bin/goose /home/devuser/.local/bin/goose

# Fix permissions immediately after copying (before restrictive chmod)
USER root
RUN find /home/devuser/.npm-global -type f -name "crush" -exec chmod +x {} \; && \
    find /home/devuser/.local/bin -type f -exec chmod +x {} \;
USER devuser

# Set up read-only filesystem structure with proper permissions
RUN mkdir -p /home/devuser/workspace /home/devuser/.config/crush /home/devuser/.config/opencode /home/devuser/.config/goose /home/devuser/.aider && \
    chown -R devuser:devuser /home/devuser/workspace /home/devuser/.config /home/devuser/.aider && \
    chmod 755 /home/devuser/workspace /home/devuser/.config && \
    chmod 700 /home/devuser/.config

# Set proper permissions for user home and key executables only
USER root
RUN chmod 750 /home/devuser && \
    find /home/devuser -type d -exec chmod 755 {} \; && \
    chmod +x /home/devuser/.local/bin/aider && \
    chmod +x /home/devuser/.npm-global/bin/crush && \
    chmod +x /home/devuser/.npm-global/lib/node_modules/@charmland/crush/run-crush.js && \
    chmod +x /home/devuser/.npm-global/bin/opencode && \
    chmod +x /home/devuser/.npm-global/lib/node_modules/opencode-ai/node_modules/opencode-linux-x64/bin/opencode && \
    chmod +x /home/devuser/.local/bin/uv && \
    chmod +x /home/devuser/.local/bin/uvx

# Create and set permissions for Goose logging directories and OpenCode directories
RUN mkdir -p /home/devuser/.local/state/goose/logs/cli/$(date +%Y-%m-%d) && \
    mkdir -p /home/devuser/.local/share/opencode /home/devuser/.local/state/opencode && \
    chown -R devuser:devuser /home/devuser/.local/state /home/devuser/.local/share && \
    chmod -R 755 /home/devuser/.local/state /home/devuser/.local/share
USER devuser

# Ensure PATH includes uv-installed tools, npm global tools, and go binaries
ENV PATH="/home/devuser/.local/bin:/home/devuser/.npm-global/bin:/go/bin:${PATH}"

# Copy configuration files as read-only
COPY --chown=devuser:devuser config/crush.json /home/devuser/.config/crush/crush.json
COPY --chown=devuser:devuser config/opencode.json /home/devuser/.config/opencode/opencode.json
COPY --chown=devuser:devuser config/goose/config.yaml /home/devuser/.config/goose/config.yaml
# Note: .aider.conf is now mounted at runtime if needed, not built into image

# Set working directory
WORKDIR /home/devuser/workspace

# Set entrypoint to gum-powered script
ENTRYPOINT ["container-entrypoint.sh"]
