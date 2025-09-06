#!/bin/bash

set -e  # Exit on any error

# Production Configuration
IMAGE_NAME="agent-container"
BUILD_CONTEXT="../.."
DOCKERFILE="Dockerfile"
CONFIG_FILE="config/crush.json"
HOST_WORKDIR="${HOST_WORKDIR:-$(pwd)}"
CONTAINER_WORKDIR="/workspace"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_debug() {
    echo -e "${BLUE}[DEBUG]${NC} $1"
}

# Enhanced security checks
security_check() {
    log_info "Performing security checks..."
    
    # Get script directory for relative paths
    local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    local project_root="$(cd "$script_dir/../.." && pwd)"
    
    # Check if required files exist
    local missing_files=()
    if [ ! -f "$project_root/$DOCKERFILE" ]; then
        missing_files+=("$DOCKERFILE")
    fi
    if [ ! -f "$project_root/$CONFIG_FILE" ]; then
        missing_files+=("$CONFIG_FILE")
    fi
    if [ ! -f "$project_root/config/security/seccomp-profile.json" ]; then
        missing_files+=("config/security/seccomp-profile.json")
    fi
    if [ ! -f "$project_root/config/security/apparmor-profile" ]; then
        missing_files+=("config/security/apparmor-profile")
    fi
    
    if [ ${#missing_files[@]} -ne 0 ]; then
        log_error "Missing required files: ${missing_files[*]}"
        exit 1
    fi
    
    # Check if AppArmor is enabled
    if [ -f /sys/module/apparmor/parameters/enabled ] && [ "$(cat /sys/module/apparmor/parameters/enabled)" != "Y" ]; then
        log_warn "AppArmor is not enabled. Container security will be reduced."
    fi
    
    # Check if seccomp is available
    if ! docker info 2>/dev/null | grep -q "seccomp"; then
        log_warn "Seccomp support not detected. Container security will be reduced."
    fi
    
    log_info "Security checks completed"
}

# Build with security scanning
build_image() {
    log_info "Building Docker image with security scanning..."
    
    # Build with security scanning from current directory
    if docker build -t "$IMAGE_NAME" . --no-cache; then
        log_info "Image built successfully"
        
        # Run vulnerability scan
        log_info "Running vulnerability scan..."
        if command -v trivy &> /dev/null; then
            trivy image --severity "CRITICAL,HIGH" "$IMAGE_NAME" || log_warn "Vulnerability scan completed with issues"
        else
            log_warn "Trivy not found. Skipping vulnerability scan."
        fi
    else
        log_error "Failed to build image"
        exit 1
    fi
}

# Production container run with enhanced security
run_production_container() {
    log_info "Starting production container with enhanced security..."
    
    # Enhanced security options for production
    PRODUCTION_SECURITY_OPTS="
    --read-only \
    --tmpfs /tmp:rw,noexec,nosuid,size=100m \
    --tmpfs /var/tmp:rw,noexec,nosuid,size=100m \
    --tmpfs /home/devuser/.cache:rw,noexec,nosuid,size=50m \
    --tmpfs /home/devuser/.local:rw,noexec,nosuid,size=50m \
    --security-opt=no-new-privileges \
    --security-opt=seccomp="$project_root/config/security/seccomp-profile.json" \
    --security-opt=apparmor="$project_root/config/security/apparmor-profile" \
    --cap-drop=ALL \
    --cap-add=CHOWN \
    --cap-add=DAC_OVERRIDE \
    --cap-add=FOWNER \
    --cap-add=SETGID \
    --cap-add=SETUID \
    --cap-add=KILL \
    --cap-add=NET_BIND_SERVICE \
    --cap-add=SYS_ADMIN \
    --cap-add=SYS_RESOURCE \
    --cap-add=SYS_CHROOT \
    --cap-add=IPC_LOCK \
    --cap-add=SYS_PTRACE \
    --cap-add=SYS_NICE \
    --cap-add=SYS_TIME \
    --cap-add=SYS_TTY_CONFIG \
    --cap-add=AUDIT_WRITE \
    --cap-add=SETPCAP \
    --cap-add=NET_RAW \
    --cap-add=IPC_OWNER \
    --cap-add=SYS_MODULE \
    --cap-add=SYS_RAWIO \
    --cap-add=SYS_PACCT \
    --memory=2g \
    --memory-swap=2g \
    --cpus=2.0 \
    --pids-limit=512 \
    --ulimit nofile=1024:1024 \
    --ulimit nproc=512:512 \
    --ulimit stack=8192:8192 \
    --log-driver=json-file \
    --log-opt=max-size=10m \
    --log-opt=max-file=3 \
    --log-opt=compress=true \
    --restart=unless-stopped \
    --network=none \
    "
    
    # Production environment variables
    PRODUCTION_ENVS="
    -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
    -e NODE_ENV=production \
    -e PYTHONUNBUFFERED=1 \
    -e GOMAXPROCS=2 \
    -e RUST_BACKTRACE=0 \
    "
    
    # Check if host workdir exists
    if [ ! -d "$HOST_WORKDIR" ]; then
        log_error "Host working directory '$HOST_WORKDIR' does not exist"
        exit 1
    fi
    
    # Check if OPENROUTER_API_KEY is set
    if [ -z "$OPENROUTER_API_KEY" ]; then
        log_error "OPENROUTER_API_KEY environment variable is required for production"
        exit 1
    fi
    
    # Run production container
    if docker run -d \
        -v "$HOST_WORKDIR:$CONTAINER_WORKDIR:ro" \
        -w "$CONTAINER_WORKDIR" \
        $PRODUCTION_ENVS \
        $PRODUCTION_SECURITY_OPTS \
        "$IMAGE_NAME"; then
        log_info "Production container started successfully"
        
        # Monitor container health
        log_info "Monitoring container health..."
        sleep 5
        if docker ps --filter "name=$IMAGE_NAME" --filter "health=healthy" | grep -q "$IMAGE_NAME"; then
            log_info "Container is healthy"
        else
            log_warn "Container health check failed"
        fi
    else
        log_error "Container failed to start"
        exit 1
    fi
}

# Main execution
main() {
    log_info "Starting production deployment..."
    
    # Security checks
    security_check
    
    # Build image
    build_image
    
    # Run production container
    run_production_container
    
    log_info "Production deployment completed successfully"
}

# Handle script interruption
trap 'log_error "Script interrupted"; exit 1' INT TERM

# Run main function
main "$@"
