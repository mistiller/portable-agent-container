#!/bin/bash

set -e  # Exit on any error

# Configuration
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

# Check if required files exist
check_files() {
    local missing_files=()
    
    if [ ! -f "$DOCKERFILE" ]; then
        missing_files+=("$DOCKERFILE")
    fi
    
    if [ ! -f "$CONFIG_FILE" ]; then
        missing_files+=("$CONFIG_FILE")
    fi
    
    if [ ${#missing_files[@]} -ne 0 ]; then
        log_error "Missing required files: ${missing_files[*]}"
        exit 1
    fi
    
    log_info "All required files found"
}

# Check if image exists and is up to date
check_image_fresh() {
    if ! docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
        log_info "Image $IMAGE_NAME does not exist"
        return 1
    fi
    
    # Get image creation time
    local image_created=$(docker inspect --format='{{.Created}}' "$IMAGE_NAME" | cut -d'T' -f1)
    
    # Get file modification time with platform compatibility
    if command -v stat >/dev/null 2>&1; then
        if [[ "$(uname -s)" == "Darwin" ]]; then
            local file_modified=$(stat -f "%Sm" "$DOCKERFILE" | cut -d'T' -f1)
            local config_modified=$(stat -f "%Sm" "$CONFIG_FILE" | cut -d'T' -f1)
        else
            local file_modified=$(stat -c "%y" "$DOCKERFILE" | cut -d'T' -f1)
            local config_modified=$(stat -c "%y" "$CONFIG_FILE" | cut -d'T' -f1)
        fi
    else
        log_warn "stat command not available, skipping file modification time checks"
        return 0
    fi
    
    if [[ "$image_created" < "$file_modified" ]]; then
        log_warn "Image is older than Dockerfile, rebuild needed"
        return 1
    fi
    
    # Check if crush.json is newer than image
    if [[ "$image_created" < "$config_modified" ]]; then
        log_warn "Configuration file is newer than image, rebuild needed"
        return 1
    fi
    
    log_info "Image $IMAGE_NAME is up to date"
    return 0
}

# Clean up old images
cleanup_old_images() {
    local keep_latest=3
    local old_images=$(docker images "$IMAGE_NAME" --format "{{.ID}} {{.CreatedAt}}" | sort -r | tail -n +$((keep_latest + 1)))
    
    if [ -n "$old_images" ]; then
        log_info "Cleaning up old images..."
        echo "$old_images" | while read -r image_id created; do
            log_info "Removing old image: $image_id (created: $created)"
            docker rmi "$image_id" >/dev/null 2>&1 || true
        done
    fi
}

# Build the Docker image
build_image() {
    log_info "Building Docker image $IMAGE_NAME..."
    
    # Build without cache from current directory context
    if docker build -t "$IMAGE_NAME" . --no-cache; then
        log_info "Image built successfully"
    else
        log_error "Failed to build image"
        exit 1
    fi
}

# Run the Docker container
run_container() {
    log_info "Starting container..."
    log_info "Binding host directory '$HOST_WORKDIR' to container '$CONTAINER_WORKDIR'"
    
    # Check if host workdir exists
    if [ ! -d "$HOST_WORKDIR" ]; then
        log_error "Host working directory '$HOST_WORKDIR' does not exist"
        exit 1
    fi
    
    # Check if OPENROUTER_API_KEY is set
    if [ -z "$OPENROUTER_API_KEY" ]; then
        log_warn "OPENROUTER_API_KEY environment variable is not set"
        read -p "Do you want to continue without the API key? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "Exiting..."
            exit 0
        fi
    fi
    
    # Run container with enhanced security configuration
    SECURITY_OPTS="
    --read-only \
    --tmpfs /tmp:rw,noexec,nosuid,size=100m \
    --tmpfs /var/tmp:rw,noexec,nosuid,size=100m \
    --tmpfs /home/devuser/.cache:rw,noexec,nosuid,size=50m \
    --tmpfs /home/devuser/.local:rw,noexec,nosuid,size=50m \
    --security-opt=no-new-privileges \
    --security-opt=seccomp="$(pwd)/config/security/seccomp-profile.json" \
    --security-opt=apparmor="$(pwd)/config/security/apparmor-profile" \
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
    --health-cmd=\"crush --version\" \
    --health-interval=30s \
    --health-timeout=10s \
    --health-retries=3 \
    "
    
    # Run container with volume mount and working directory
    if docker run -it \
        -v "$HOST_WORKDIR:$CONTAINER_WORKDIR" \
        -w "$CONTAINER_WORKDIR" \
        -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
        --rm \
        $SECURITY_OPTS \
        "$IMAGE_NAME"; then
        log_info "Container stopped successfully"
    else
        log_error "Container failed to start or run"
        exit 1
    fi
}

# Parse command line arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -w|--workdir)
                HOST_WORKDIR="$2"
                shift 2
                ;;
            -h|--help)
                echo "Usage: $0 [OPTIONS]"
                echo "Options:"
                echo "  -w, --workdir PATH    Host directory to bind to container (default: current directory)"
                echo "  -h, --help            Show this help message"
                echo ""
                echo "Environment variables:"
                echo "  HOST_WORKDIR          Host directory to bind to container"
                echo "  OPENROUTER_API_KEY    API key for OpenRouter service"
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                echo "Use -h or --help for usage information"
                exit 1
                ;;
        esac
    done
}

# Main execution
main() {
    # Parse command line arguments first
    parse_args "$@"
    
    log_info "Starting Docker workflow..."
    log_info "Using host workdir: $HOST_WORKDIR"
    
    # Check required files
    check_files
    
    # Check if we need to rebuild
    if ! check_image_fresh; then
        build_image
    else
        log_info "Using existing image"
    fi
    
    # Clean up old images periodically
    cleanup_old_images
    
    # Run the container
    run_container
    
    log_info "Docker workflow completed successfully"
}

# Handle script interruption
trap 'log_error "Script interrupted"; exit 1' INT TERM

# Run main function
main "$@"
