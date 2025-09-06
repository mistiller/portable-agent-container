#!/bin/bash

# Simplified host script for gum-powered container environment
# This script provides a simple menu interface for starting containers

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Image name
IMAGE_NAME="agent-container"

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

# Check if Docker is available
check_docker() {
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed or not in PATH"
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        log_error "Docker daemon is not running"
        exit 1
    fi
    
    log_info "Docker is available and running"
}

# Check if image exists
check_image() {
    if ! docker image inspect "$IMAGE_NAME" &> /dev/null; then
        log_warn "Image $IMAGE_NAME does not exist"
        echo -n "Build the image now? (y/N): "
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            build_image
        else
            log_error "Image is required but not built"
            exit 1
        fi
    else
        log_info "Image $IMAGE_NAME is available"
    fi
}

# Build Docker image
build_image() {
    log_info "Building Docker image $IMAGE_NAME..."
    
    echo "Building image..."
    if docker build -t "$IMAGE_NAME" . --no-cache; then
        log_success "Image built successfully"
    else
        log_error "Failed to build image"
        exit 1
    fi
}

# Start development container
start_dev_container() {
    log_info "Starting development container..."
    
    # Get host workdir
    HOST_WORKDIR=$(pwd)
    
    # Ask for custom workdir
    echo -n "Use custom work directory? (y/N): "
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        echo -n "Enter host work directory [$HOST_WORKDIR]: "
        read -r custom_dir
        HOST_WORKDIR="${custom_dir:-$HOST_WORKDIR}"
    fi
    
    # Check if workdir exists
    if [ ! -d "$HOST_WORKDIR" ]; then
        log_error "Directory does not exist: $HOST_WORKDIR"
        return 1
    fi
    
    # Check for API key
    if [ -z "$OPENROUTER_API_KEY" ]; then
        log_warn "OPENROUTER_API_KEY environment variable is not set"
        echo -n "Continue without API key? (y/N): "
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            log_info "Starting development container without API key"
        else
            log_info "Container startup cancelled"
            return 0
        fi
    fi
    
    # Start container
    log_info "Starting development container..."
    log_info "Host workdir: $HOST_WORKDIR"
    
    if docker run -it --rm \
        -v "$HOST_WORKDIR:/workspace" \
        -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
        --name dev-container \
        "$IMAGE_NAME" dev; then
        log_success "Development container stopped"
    else
        log_error "Development container failed"
        exit 1
    fi
}

# Start production container
start_prod_container() {
    log_info "Starting production container..."
    
    # Get host workdir
    HOST_WORKDIR=$(pwd)
    
    # Ask for custom workdir
    echo -n "Use custom work directory? (y/N): "
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        echo -n "Enter host work directory [$HOST_WORKDIR]: "
        read -r custom_dir
        HOST_WORKDIR="${custom_dir:-$HOST_WORKDIR}"
    fi
    
    # Check if workdir exists
    if [ ! -d "$HOST_WORKDIR" ]; then
        log_error "Directory does not exist: $HOST_WORKDIR"
        return 1
    fi
    
    # Check for API key
    if [ -z "$OPENROUTER_API_KEY" ]; then
        log_error "OPENROUTER_API_KEY environment variable is required for production"
        return 1
    fi
    
    # Start production container
    log_info "Starting production container..."
    log_info "Host workdir: $HOST_WORKDIR"
    
    if docker run -d --rm \
        -v "$HOST_WORKDIR:/workspace:ro" \
        -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
        -e NODE_ENV=production \
        --name prod-container \
        "$IMAGE_NAME" prod; then
        log_success "Production container started"
        log_info "Container name: prod-container"
        log_info "To view logs: docker logs prod-container"
        log_info "To stop container: docker stop prod-container"
    else
        log_error "Production container failed to start"
        exit 1
    fi
}

# Start test container
start_test_container() {
    log_info "Starting security test container..."
    
    if docker run --rm \
        --name test-container \
        "$IMAGE_NAME" test; then
        log_success "Security tests completed"
    else
        log_error "Security tests failed"
        exit 1
    fi
}

# Show container status
show_container_status() {
    log_info "Checking container status..."
    
    # Get running containers
    RUNNING_CONTAINERS=$(docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Image}}" 2>/dev/null || echo "No running containers")
    
    if [ "$RUNNING_CONTAINERS" = "No running containers" ]; then
        log_info "No containers are currently running"
    else
        log_info "Running containers:"
        echo "$RUNNING_CONTAINERS"
    fi
    
    # Get all containers
    ALL_CONTAINERS=$(docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Image}}" 2>/dev/null || echo "No containers found")
    
    if [ "$ALL_CONTAINERS" != "No running containers" ] && [ "$ALL_CONTAINERS" != "No containers found" ]; then
        echo ""
        log_info "All containers:"
        echo "$ALL_CONTAINERS"
    fi
}

# Rebuild Docker image
rebuild_image() {
    log_info "Rebuilding Docker image..."
    
    echo -n "This will remove existing image and rebuild. Continue? (y/N): "
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        # Remove existing image
        if docker image inspect "$IMAGE_NAME" &> /dev/null; then
            log_info "Removing existing image..."
            docker rmi "$IMAGE_NAME" &> /dev/null || true
        fi
        
        # Build new image
        echo "Building image..."
        if docker build -t "$IMAGE_NAME" . --no-cache; then
            log_success "Image rebuilt successfully"
        else
            log_error "Failed to rebuild image"
            exit 1
        fi
    else
        log_info "Rebuild cancelled"
    fi
}

# Show help
show_help() {
    echo "Secure Agentic Coding Environment - Host Script"
    echo ""
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  dev             Start development container"
    echo "  prod            Start production container"
    echo "  test            Run security tests"
    echo "  status          Show container status"
    echo "  rebuild         Rebuild Docker image"
    echo "  help            Show this help message"
    echo ""
    echo "Environment Variables:"
    echo "  OPENROUTER_API_KEY    API key for OpenRouter service"
    echo ""
    echo "Examples:"
    echo "  $0                    # Interactive menu"
    echo "  $0 dev               # Start development container"
    echo "  $0 prod              # Start production container"
    echo "  $0 test              # Run security tests"
    echo "  $0 status            # Show container status"
    echo "  $0 rebuild           # Rebuild Docker image"
    echo ""
    echo "Note: This script requires Docker to be installed and running."
}

# Main menu
show_menu() {
    echo "🚀 Secure Agentic Coding Environment"
    echo ""
    
    echo "Select an option:"
    echo "1) 🛠️  Development Environment"
    echo "2) 🏭 Production Environment"
    echo "3) 🔒 Security Testing"
    echo "4) 📊 Container Status"
    echo "5) 🔄 Rebuild Docker Image"
    echo "6) ❓ Help"
    echo "7) 🚪 Exit"
    echo -n "Enter your choice [1-7]: "
    read -r CHOICE
    
    # Convert number to choice
    case $CHOICE in
        1) CHOICE="🛠️  Development Environment" ;;
        2) CHOICE="🏭 Production Environment" ;;
        3) CHOICE="🔒 Security Testing" ;;
        4) CHOICE="📊 Container Status" ;;
        5) CHOICE="🔄 Rebuild Docker Image" ;;
        6) CHOICE="❓ Help" ;;
        7) CHOICE="🚪 Exit" ;;
        *) CHOICE="🚪 Exit" ;;
    esac
    
    case $CHOICE in
        "🛠️  Development Environment")
            start_dev_container
            ;;
        "🏭 Production Environment")
            start_prod_container
            ;;
        "🔒 Security Testing")
            start_test_container
            ;;
        "📊 Container Status")
            show_container_status
            ;;
        "🔄 Rebuild Docker Image")
            rebuild_image
            ;;
        "❓ Help")
            show_help
            ;;
        "🚪 Exit")
            log_info "Goodbye!"
            exit 0
            ;;
    esac
}

# Parse command line arguments
parse_args() {
    case "${1:-}" in
        "dev")
            check_docker
            check_image
            start_dev_container
            ;;
        "prod")
            check_docker
            check_image
            start_prod_container
            ;;
        "test")
            check_docker
            check_image
            start_test_container
            ;;
        "status")
            check_docker
            show_container_status
            ;;
        "rebuild")
            check_docker
            rebuild_image
            ;;
        "help"|"--help"|"-h")
            show_help
            ;;
        "")
            # Interactive mode
            check_docker
            check_image
            show_menu
            ;;
        *)
            log_error "Unknown command: $1"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# Handle script interruption
trap 'log_error "Script interrupted"; exit 1' INT TERM

# Run main function
parse_args "$@"