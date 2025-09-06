#!/bin/bash

set -e

# Force rebuild script for Docker image
IMAGE_NAME="agent-container"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Remove existing image if it exists
if docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
    log_info "Removing existing image $IMAGE_NAME..."
    docker rmi "$IMAGE_NAME" >/dev/null 2>&1 || true
    log_info "Existing image removed"
else
    log_info "No existing image found"
fi

# Build fresh image from correct context
log_info "Building fresh Docker image $IMAGE_NAME..."
if docker build -t "$IMAGE_NAME" . --no-cache; then
    log_info "Image built successfully"
else
    log_error "Failed to build image"
    exit 1
fi

log_info "Force rebuild completed successfully"
