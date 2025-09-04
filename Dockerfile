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
    apt-get clean

# Install Node.js 18+ from NodeSource repository for modern JavaScript support
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs && \
    node --version && npm --version

# Install uv
RUN curl -LsSf https://astral.sh/uv/install.sh | sh

# Set up environment for devuser with security hardening
ENV PATH="/home/devuser/.cargo/bin:/home/devuser/.local/bin:/go/bin:/usr/bin:${PATH}"
ENV PYTHONUNBUFFERED=1
ENV GOROOT /usr/lib/go
ENV GOPATH /home/devuser/go
ENV NPM_CONFIG_PREFIX "/home/devuser/.npm-global"

# Create necessary directories with proper permissions
RUN mkdir -p /workspace /tmp /var/tmp && \
    chmod 1777 /tmp /var/tmp && \
    chown -R root:root /tmp /var/tmp && \
    mkdir -p /home/devuser/.config /home/devuser/.cache /home/devuser/.local && \
    chown -R devuser:devuser /home/devuser && \
    chmod 750 /home/devuser

# Cache stage to pre-install Rust, Python, and Go tools
FROM base as cache
USER devuser

# Install Rust and set default toolchain
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
RUN ~/.cargo/bin/rustup default stable

# Set up GOPATH and install global Go tools
RUN mkdir -p /home/devuser/go
RUN chown -R devuser:devuser /home/devuser/go
ENV GOPATH /home/devuser/go

# Install global NPM tools
RUN mkdir -p /home/devuser/.npm-global
RUN chown -R devuser:devuser /home/devuser/.npm-global
RUN npm install -g typescript@4.9.5 typescript-language-server @charmland/crush opencode-ai

# Final application stage with filesystem protection
FROM base as app
USER devuser

# Copy cached dependencies from cache stage
COPY --from=cache /home/devuser/.cargo /home/devuser/.cargo
COPY --from=cache /home/devuser/.npm-global /home/devuser/.npm-global

# Set up read-only filesystem structure with proper permissions
RUN mkdir -p /workspace /home/devuser/.config/crush /home/devuser/.config/opencode && \
    chown -R devuser:devuser /workspace /home/devuser/.config && \
    chmod 755 /workspace /home/devuser/.config

# Copy configuration files as read-only
ADD crush.json /home/devuser/.config/crush/crush.json
ADD opencode.json /home/devuser/.config/opencode/opencode.json
RUN chmod 644 /home/devuser/.config/crush/crush.json /home/devuser/.config/opencode/opencode.json

# Install goose
RUN curl -fsSL https://github.com/block/goose/releases/download/stable/download_cli.sh | CONFIGURE=false bash

# Set proper permissions for user home and security hardening
RUN chmod 750 /home/devuser && \
    find /home/devuser -type d -exec chmod 755 {} \; && \
    find /home/devuser -type f -exec chmod 644 {} \;

WORKDIR /workspace

#ENTRYPOINT [ "crush" , "--yolo"]
