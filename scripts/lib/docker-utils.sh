#!/bin/bash

# Docker utility functions library
# This library provides common Docker functions for container scripts

# Colors and styling - only define if not already defined by gum-utils.sh
if [ -z "${RED:-}" ]; then
    readonly RED='\033[0;31m'
    readonly GREEN='\033[0;32m'
    readonly YELLOW='\033[1;33m'
    readonly BLUE='\033[0;34m'
    readonly MAGENTA='\033[0;35m'
    readonly CYAN='\033[0;36m'
    readonly WHITE='\033[0;37m'
    readonly NC='\033[0m' # No Color
fi

# Default container settings
readonly DEFAULT_IMAGE_NAME="agent-container"
readonly DEFAULT_CONTAINER_NAME="dev-container"
readonly DEFAULT_WORKDIR="/workspace"

# Function to check if Docker is available
# Usage: if check_docker; then ...; fi
check_docker() {
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}[ERROR]${NC} Docker is not installed or not in PATH"
        return 1
    fi
    
    if ! docker info &> /dev/null; then
        echo -e "${RED}[ERROR]${NC} Docker daemon is not running"
        return 1
    fi
    
    echo -e "${GREEN}[INFO]${NC} Docker is available and running"
    return 0
}

# Function to check if Docker image exists
# Usage: if check_image "image-name"; then ...; fi
check_image() {
    local image_name="${1:-$DEFAULT_IMAGE_NAME}"
    
    if docker image inspect "$image_name" &> /dev/null; then
        echo -e "${GREEN}[INFO]${NC} Image $image_name is available"
        return 0
    else
        echo -e "${YELLOW}[WARN]${NC} Image $image_name does not exist"
        return 1
    fi
}

# Function to build Docker image
# Usage: build_image "image-name" [dockerfile-path]
build_image() {
    local image_name="${1:-$DEFAULT_IMAGE_NAME}"
    local dockerfile_path="${2:-Dockerfile}"
    local build_context="${3:-.}"
    
    echo -e "${BLUE}[INFO]${NC} Building Docker image $image_name..."
    
    if gum spin --spinner dot --title "Building image..." -- \
        docker build -t "$image_name" "$build_context" -f "$dockerfile_path" --no-cache; then
        echo -e "${GREEN}[SUCCESS]${NC} Image built successfully"
        return 0
    else
        echo -e "${RED}[ERROR]${NC} Failed to build image"
        return 1
    fi
}

# Function to remove Docker image
# Usage: remove_image "image-name"
remove_image() {
    local image_name="${1:-$DEFAULT_IMAGE_NAME}"
    
    if docker image inspect "$image_name" &> /dev/null; then
        echo -e "${BLUE}[INFO]${NC} Removing image $image_name..."
        if docker rmi "$image_name" &> /dev/null; then
            echo -e "${GREEN}[SUCCESS]${NC} Image removed successfully"
            return 0
        else
            echo -e "${RED}[ERROR]${NC} Failed to remove image"
            return 1
        fi
    else
        echo -e "${YELLOW}[WARN]${NC} Image $image_name does not exist"
        return 0
    fi
}

# Function to start development container
# Usage: start_dev_container [host-workdir] [container-name]
start_dev_container() {
    local host_workdir="${1:-$(pwd)}"
    local container_name="${2:-$DEFAULT_CONTAINER_NAME}"
    local image_name="${3:-$DEFAULT_IMAGE_NAME}"
    
    echo -e "${BLUE}[INFO]${NC} Starting development container..."
    echo -e "${BLUE}[INFO]${NC} Host workdir: $host_workdir"
    echo -e "${BLUE}[INFO]${NC} Container name: $container_name"
    
    # Check if workdir exists
    if [ ! -d "$host_workdir" ]; then
        echo -e "${RED}[ERROR]${NC} Directory does not exist: $host_workdir"
        return 1
    fi
    
    # Check for API key
    if [ -z "$OPENROUTER_API_KEY" ]; then
        echo -e "${YELLOW}[WARN]${NC} OPENROUTER_API_KEY environment variable is not set"
        if ! gum confirm "Continue without API key?"; then
            echo -e "${BLUE}[INFO]${NC} Container startup cancelled"
            return 0
        fi
    fi
    
    # Start container
    if docker run -it --rm \
        -v "$host_workdir:$DEFAULT_WORKDIR" \
        -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
        --name "$container_name" \
        "$image_name" dev; then
        echo -e "${GREEN}[SUCCESS]${NC} Development container stopped"
        return 0
    else
        echo -e "${RED}[ERROR]${NC} Development container failed"
        return 1
    fi
}

# Function to start production container
# Usage: start_prod_container [host-workdir] [container-name]
start_prod_container() {
    local host_workdir="${1:-$(pwd)}"
    local container_name="${2:-prod-container}"
    local image_name="${3:-$DEFAULT_IMAGE_NAME}"
    
    echo -e "${BLUE}[INFO]${NC} Starting production container..."
    echo -e "${BLUE}[INFO]${NC} Host workdir: $host_workdir"
    echo -e "${BLUE}[INFO]${NC} Container name: $container_name"
    
    # Check if workdir exists
    if [ ! -d "$host_workdir" ]; then
        echo -e "${RED}[ERROR]${NC} Directory does not exist: $host_workdir"
        return 1
    fi
    
    # Check for API key
    if [ -z "$OPENROUTER_API_KEY" ]; then
        echo -e "${RED}[ERROR]${NC} OPENROUTER_API_KEY environment variable is required for production"
        return 1
    fi
    
    # Start production container
    if docker run -d --rm \
        -v "$host_workdir:$DEFAULT_WORKDIR:ro" \
        -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
        -e NODE_ENV=production \
        --name "$container_name" \
        "$image_name" prod; then
        echo -e "${GREEN}[SUCCESS]${NC} Production container started"
        echo -e "${BLUE}[INFO]${NC} Container name: $container_name"
        echo -e "${BLUE}[INFO]${NC} To view logs: docker logs $container_name"
        echo -e "${BLUE}[INFO]${NC} To stop container: docker stop $container_name"
        return 0
    else
        echo -e "${RED}[ERROR]${NC} Production container failed to start"
        return 1
    fi
}

# Function to start test container
# Usage: start_test_container [container-name]
start_test_container() {
    local container_name="${1:-test-container}"
    local image_name="${2:-$DEFAULT_IMAGE_NAME}"
    
    echo -e "${BLUE}[INFO]${NC} Starting security test container..."
    echo -e "${BLUE}[INFO]${NC} Container name: $container_name"
    
    if docker run --rm \
        --name "$container_name" \
        "$image_name" test; then
        echo -e "${GREEN}[SUCCESS]${NC} Security tests completed"
        return 0
    else
        echo -e "${RED}[ERROR]${NC} Security tests failed"
        return 1
    fi
}

# Function to stop container
# Usage: stop_container "container-name"
stop_container() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Stopping container $container_name..."
        if docker stop "$container_name" &> /dev/null; then
            echo -e "${GREEN}[SUCCESS]${NC} Container stopped successfully"
            return 0
        else
            echo -e "${RED}[ERROR]${NC} Failed to stop container"
            return 1
        fi
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        return 0
    fi
}

# Function to show container status
# Usage: show_container_status [container-name]
show_container_status() {
    echo -e "${BLUE}[INFO]${NC} Checking container status..."
    
    # Get running containers
    local running_containers=$(docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Image}}" 2>/dev/null || echo "No running containers")
    
    if [ "$running_containers" = "No running containers" ]; then
        echo -e "${YELLOW}[INFO]${NC} No containers are currently running"
    else
        echo -e "${GREEN}[INFO]${NC} Running containers:"
        echo "$running_containers"
    fi
    
    # Get all containers
    local all_containers=$(docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Image}}" 2>/dev/null || echo "No containers found")
    
    if [ "$all_containers" != "No running containers" ] && [ "$all_containers" != "No containers found" ]; then
        echo ""
        echo -e "${GREEN}[INFO]${NC} All containers:"
        echo "$all_containers"
    fi
}

# Function to show container logs
# Usage: show_container_logs "container-name" [lines]
show_container_logs() {
    local container_name="$1"
    local lines="${2:-50}"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing logs for container $container_name..."
        docker logs --tail "$lines" "$container_name" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing recent logs for container $container_name..."
        docker logs --tail "$lines" "$container_name" | gum pager
    fi
}

# Function to execute command in container
# Usage: exec_container "container-name" "command"
exec_container() {
    local container_name="$1"
    local command="$2"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Executing command in container $container_name..."
        docker exec -it "$container_name" $command
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to get container health status
# Usage: get_container_health "container-name"
get_container_health() {
    local container_name="$1"
    
    if docker inspect --format='{{.State.Health.Status}}' "$container_name" 2>/dev/null; then
        return 0
    else
        echo "unknown"
        return 1
    fi
}

# Function to get container resource usage
# Usage: get_container_resources "container-name"
get_container_resources() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        local cpu=$(docker stats --no-stream --format='{{.CPUPerc}}' "$container_name" 2>/dev/null || echo "N/A")
        local memory=$(docker stats --no-stream --format='{{.MemUsage}}' "$container_name" 2>/dev/null || echo "N/A")
        
        echo "CPU: $cpu"
        echo "Memory: $memory"
    else
        echo "Container not running"
        return 1
    fi
}

# Function to clean up old containers
# Usage: cleanup_old_containers [keep-count]
cleanup_old_containers() {
    local keep_count="${1:-3}"
    
    echo -e "${BLUE}[INFO]${NC} Cleaning up old containers..."
    
    # Get old containers
    local old_containers=$(docker ps -a --format "{{.Names}} {{.CreatedAt}}" | sort -r | tail -n +$((keep_count + 1)))
    
    if [ -n "$old_containers" ]; then
        echo -e "${YELLOW}[INFO]${NC} Found old containers to clean up:"
        echo "$old_containers"
        
        if gum confirm "Remove these old containers?"; then
            echo "$old_containers" | while read -r container_name created; do
                echo -e "${BLUE}[INFO]${NC} Removing container: $container_name"
                docker rm -f "$container_name" &> /dev/null || true
            done
            echo -e "${GREEN}[SUCCESS]${NC} Cleanup completed"
        else
            echo -e "${BLUE}[INFO]${NC} Cleanup cancelled"
        fi
    else
        echo -e "${GREEN}[INFO]${NC} No old containers to clean up"
    fi
}

# Function to clean up old images
# Usage: cleanup_old_images [keep-count]
cleanup_old_images() {
    local keep_count="${1:-3}"
    
    echo -e "${BLUE}[INFO]${NC} Cleaning up old images..."
    
    # Get old images
    local old_images=$(docker images "$DEFAULT_IMAGE_NAME" --format "{{.ID}} {{.CreatedAt}}" | sort -r | tail -n +$((keep_count + 1)))
    
    if [ -n "$old_images" ]; then
        echo -e "${YELLOW}[INFO]${NC} Found old images to clean up:"
        echo "$old_images"
        
        if gum confirm "Remove these old images?"; then
            echo "$old_images" | while read -r image_id created; do
                echo -e "${BLUE}[INFO]${NC} Removing image: $image_id"
                docker rmi "$image_id" &> /dev/null || true
            done
            echo -e "${GREEN}[SUCCESS]${NC} Cleanup completed"
        else
            echo -e "${BLUE}[INFO]${NC} Cleanup cancelled"
        fi
    else
        echo -e "${GREEN}[INFO]${NC} No old images to clean up"
    fi
}

# Function to get container info
# Usage: get_container_info "container-name"
get_container_info() {
    local container_name="$1"
    
    if docker inspect "$container_name" &> /dev/null; then
        echo -e "${BLUE}[INFO]${NC} Container information:"
        docker inspect "$container_name" --format 'table {{.Name}}\t{{.State.Status}}\t{{.Config.Image}}\t{{.NetworkSettings.IPAddress}}' | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name does not exist"
        return 1
    fi
}

# Function to list volumes
# Usage: list_volumes
list_volumes() {
    echo -e "${BLUE}[INFO]${NC} Docker volumes:"
    docker volume ls | gum pager
}

# Function to create volume
# Usage: create_volume "volume-name"
create_volume() {
    local volume_name="$1"
    
    if docker volume inspect "$volume_name" &> /dev/null; then
        echo -e "${YELLOW}[WARN]${NC} Volume $volume_name already exists"
        return 0
    else
        echo -e "${BLUE}[INFO]${NC} Creating volume $volume_name..."
        docker volume create "$volume_name"
        echo -e "${GREEN}[SUCCESS]${NC} Volume created successfully"
        return 0
    fi
}

# Function to remove volume
# Usage: remove_volume "volume-name"
remove_volume() {
    local volume_name="$1"
    
    if docker volume inspect "$volume_name" &> /dev/null; then
        echo -e "${BLUE}[INFO]${NC} Removing volume $volume_name..."
        docker volume rm "$volume_name"
        echo -e "${GREEN}[SUCCESS]${NC} Volume removed successfully"
        return 0
    else
        echo -e "${YELLOW}[WARN]${NC} Volume $volume_name does not exist"
        return 0
    fi
}

# Function to show system info
# Usage: show_docker_system_info
show_docker_system_info() {
    echo -e "${BLUE}[INFO]${NC} Docker system information:"
    docker info | gum pager
}

# Function to show disk usage
# Usage: show_docker_disk_usage
show_docker_disk_usage() {
    echo -e "${BLUE}[INFO]${NC} Docker disk usage:"
    docker system df | gum pager
}

# Function to prune Docker system
# Usage: prune_docker_system
prune_docker_system() {
    echo -e "${BLUE}[INFO]${NC} Pruning Docker system..."
    
    if gum confirm "This will remove unused containers, networks, images, and build cache. Continue?"; then
        gum spin --spinner dot --title "Pruning Docker system..." -- \
            docker system prune -f
        echo -e "${GREEN}[SUCCESS]${NC} Docker system pruned successfully"
    else
        echo -e "${BLUE}[INFO]${NC} Prune cancelled"
    fi
}

# Function to backup container
# Usage: backup_container "container-name" "backup-path"
backup_container() {
    local container_name="$1"
    local backup_path="$2"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Backing up container $container_name..."
        
        # Create backup directory
        mkdir -p "$backup_path"
        
        # Create backup
        local backup_file="$backup_path/${container_name}_backup_$(date +%Y%m%d_%H%M%S).tar"
        docker export "$container_name" | gzip > "$backup_file"
        
        echo -e "${GREEN}[SUCCESS]${NC} Backup created: $backup_file"
        return 0
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to restore container from backup
# Usage: restore_container "backup-file" "container-name"
restore_container() {
    local backup_file="$1"
    local container_name="$2"
    
    if [ -f "$backup_file" ]; then
        echo -e "${BLUE}[INFO]${NC} Restoring container from backup: $backup_file"
        
        # Create container from backup
        gunzip -c "$backup_file" | docker import - "$container_name-backup"
        
        echo -e "${GREEN}[SUCCESS]${NC} Container restored successfully"
        return 0
    else
        echo -e "${RED}[ERROR]${NC} Backup file not found: $backup_file"
        return 1
    fi
}

# Function to monitor container resources
# Usage: monitor_container_resources "container-name" [interval]
monitor_container_resources() {
    local container_name="$1"
    local interval="${2:-5}"
    
    echo -e "${BLUE}[INFO]${NC} Monitoring container resources..."
    echo -e "${BLUE}[INFO]${NC} Container: $container_name"
    echo -e "${BLUE}[INFO]${NC} Interval: $interval seconds"
    echo -e "${BLUE}[INFO]${NC} Press Ctrl+C to stop monitoring"
    echo ""
    
    # Create header
    echo "TIMESTAMP,CPU(%),MEMORY(USAGE),MEMORY(%),NETWORK_IN,NETWORK_OUT"
    
    # Monitor loop
    while true; do
        local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
        local cpu=$(docker stats --no-stream --format='{{.CPUPerc}}' "$container_name" 2>/dev/null | sed 's/%//' || echo "0")
        local mem_usage=$(docker stats --no-stream --format='{{.MemUsage}}' "$container_name" 2>/dev/null | awk '{print $1}' || echo "0")
        local mem_percent=$(docker stats --no-stream --format='{{.MemPerc}}' "$container_name" 2>/dev/null | sed 's/%//' || echo "0")
        local net_in=$(docker stats --no-stream --format='{{.NetIO}}' "$container_name" 2>/dev/null | awk '{print $1}' || echo "0")
        local net_out=$(docker stats --no-stream --format='{{.NetIO}}' "$container_name" 2>/dev/null | awk '{print $3}' || echo "0")
        
        echo "$timestamp,$cpu,$mem_usage,$mem_percent,$net_in,$net_out"
        
        sleep "$interval"
    done
}

# Function to get container environment variables
# Usage: get_container_env "container-name"
get_container_env() {
    local container_name="$1"
    
    if docker inspect "$container_name" &> /dev/null; then
        echo -e "${BLUE}[INFO]${NC} Container environment variables:"
        docker inspect "$container_name" --format '{{range .Config.Env}}{{println .}}{{end}}' | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name does not exist"
        return 1
    fi
}

# Function to get container ports
# Usage: get_container_ports "container-name"
get_container_ports() {
    local container_name="$1"
    
    if docker inspect "$container_name" &> /dev/null; then
        echo -e "${BLUE}[INFO]${NC} Container ports:"
        docker inspect "$container_name" --format '{{range $p, $conf := .Config.ExposedPorts}}{{$p}} {{end}}' | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name does not exist"
        return 1
    fi
}

# Function to get container mounts
# Usage: get_container_mounts "container-name"
get_container_mounts() {
    local container_name="$1"
    
    if docker inspect "$container_name" &> /dev/null; then
        echo -e "${BLUE}[INFO]${NC} Container mounts:"
        docker inspect "$container_name" --format '{{range .Mounts}}{{println .Source "->" .Destination}}{{end}}' | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name does not exist"
        return 1
    fi
}

# Function to get container networks
# Usage: get_container_networks "container-name"
get_container_networks() {
    local container_name="$1"
    
    if docker inspect "$container_name" &> /dev/null; then
        echo -e "${BLUE}[INFO]${NC} Container networks:"
        docker inspect "$container_name" --format '{{range $n, $conf := .NetworkSettings.Networks}}{{$n}}{{end}}' | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name does not exist"
        return 1
    fi
}

# Function to restart container
# Usage: restart_container "container-name"
restart_container() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Restarting container $container_name..."
        if docker restart "$container_name" &> /dev/null; then
            echo -e "${GREEN}[SUCCESS]${NC} Container restarted successfully"
            return 0
        else
            echo -e "${RED}[ERROR]${NC} Failed to restart container"
            return 1
        fi
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to pause container
# Usage: pause_container "container-name"
pause_container() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Pausing container $container_name..."
        if docker pause "$container_name" &> /dev/null; then
            echo -e "${GREEN}[SUCCESS]${NC} Container paused successfully"
            return 0
        else
            echo -e "${RED}[ERROR]${NC} Failed to pause container"
            return 1
        fi
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to unpause container
# Usage: unpause_container "container-name"
unpause_container() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Unpausing container $container_name..."
        if docker unpause "$container_name" &> /dev/null; then
            echo -e "${GREEN}[SUCCESS]${NC} Container unpaused successfully"
            return 0
        else
            echo -e "${RED}[ERROR]${NC} Failed to unpause container"
            return 1
        fi
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to kill container
# Usage: kill_container "container-name"
kill_container() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Killing container $container_name..."
        if docker kill "$container_name" &> /dev/null; then
            echo -e "${GREEN}[SUCCESS]${NC} Container killed successfully"
            return 0
        else
            echo -e "${RED}[ERROR]${NC} Failed to kill container"
            return 1
        fi
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to wait for container to be ready
# Usage: wait_for_container "container-name" [timeout]
wait_for_container() {
    local container_name="$1"
    local timeout="${2:-30}"
    
    echo -e "${BLUE}[INFO]${NC} Waiting for container $container_name to be ready..."
    
    local start_time=$(date +%s)
    
    while true; do
        local current_time=$(date +%s)
        local elapsed=$((current_time - start_time))
        
        if [ "$elapsed" -ge "$timeout" ]; then
            echo -e "${RED}[ERROR]${NC} Timeout waiting for container to be ready"
            return 1
        fi
        
        if docker ps -q -f name="$container_name" | grep -q .; then
            echo -e "${GREEN}[SUCCESS]${NC} Container is ready"
            return 0
        fi
        
        sleep 1
    done
}

# Function to check if container is healthy
# Usage: is_container_healthy "container-name"
is_container_healthy() {
    local container_name="$1"
    
    local health=$(get_container_health "$container_name")
    
    if [ "$health" = "healthy" ]; then
        return 0
    else
        return 1
    fi
}

# Function to get container uptime
# Usage: get_container_uptime "container-name"
get_container_uptime() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        local start_time=$(docker inspect --format='{{.State.StartedAt}}' "$container_name")
        local uptime=$(date -u -d "$start_time" +%s)
        local now=$(date -u +%s)
        local seconds=$((now - uptime))
        
        echo $seconds
        return 0
    else
        echo "Container not running"
        return 1
    fi
}

# Function to format uptime
# Usage: format_uptime "seconds"
format_uptime() {
    local seconds="$1"
    
    if [ "$seconds" -eq 0 ]; then
        echo "0 seconds"
        return 0
    fi
    
    local days=$((seconds / 86400))
    local hours=$((seconds % 86400 / 3600))
    local minutes=$((seconds % 3600 / 60))
    local secs=$((seconds % 60))
    
    local result=""
    
    if [ "$days" -gt 0 ]; then
        result="$days day"
        if [ "$days" -gt 1 ]; then
            result="$result"
        fi
        result="$result, "
    fi
    
    if [ "$hours" -gt 0 ]; then
        result="$result$hours hour"
        if [ "$hours" -gt 1 ]; then
            result="$result"
        fi
        result="$result, "
    fi
    
    if [ "$minutes" -gt 0 ]; then
        result="$result$minutes minute"
        if [ "$minutes" -gt 1 ]; then
            result="$result"
        fi
        result="$result, "
    fi
    
    if [ "$secs" -gt 0 ]; then
        result="$result$secs second"
        if [ "$secs" -gt 1 ]; then
            result="$result"
        fi
    fi
    
    echo "$result"
}

# Function to get container stats
# Usage: get_container_stats "container-name"
get_container_stats() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Container statistics:"
        docker stats "$container_name" --no-stream | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to get container history
# Usage: get_container_history "container-name"
get_container_history() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Container history:"
        docker history "$container_name" --no-trunc | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to get container top processes
# Usage: get_container_top "container-name"
get_container_top() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Container top processes:"
        docker top "$container_name" | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to get container diff
# Usage: get_container_diff "container-name"
get_container_diff() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Container filesystem changes:"
        docker diff "$container_name" | gum pager
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to get container logs with timestamps
# Usage: get_container_logs_with_timestamps "container-name" [lines]
get_container_logs_with_timestamps() {
    local container_name="$1"
    local lines="${2:-50}"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing logs with timestamps for container $container_name..."
        docker logs --tail "$lines" --timestamps "$container_name" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing recent logs with timestamps for container $container_name..."
        docker logs --tail "$lines" --timestamps "$container_name" | gum pager
    fi
}

# Function to get container logs since time
# Usage: get_container_logs_since "container-name" "since-time"
get_container_logs_since() {
    local container_name="$1"
    local since_time="$2"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing logs since $since_time for container $container_name..."
        docker logs --since "$since_time" "$container_name" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing logs since $since_time for container $container_name..."
        docker logs --since "$since_time" "$container_name" | gum pager
    fi
}

# Function to get container logs until time
# Usage: get_container_logs_until "container-name" "until-time"
get_container_logs_until() {
    local container_name="$1"
    local until_time="$2"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing logs until $until_time for container $container_name..."
        docker logs --until "$until_time" "$container_name" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing logs until $until_time for container $container_name..."
        docker logs --until "$until_time" "$container_name" | gum pager
    fi
}

# Function to get container logs with follow
# Usage: get_container_logs_follow "container-name"
get_container_logs_follow() {
    local container_name="$1"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Following logs for container $container_name..."
        docker logs -f "$container_name"
    else
        echo -e "${RED}[ERROR]${NC} Container $container_name is not running"
        return 1
    fi
}

# Function to get container logs with tail
# Usage: get_container_logs_tail "container-name" "lines"
get_container_logs_tail() {
    local container_name="$1"
    local lines="$2"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing last $lines lines of logs for container $container_name..."
        docker logs --tail "$lines" "$container_name" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing last $lines lines of logs for container $container_name..."
        docker logs --tail "$lines" "$container_name" | gum pager
    fi
}

# Function to get container logs with grep
# Usage: get_container_logs_grep "container-name" "pattern"
get_container_logs_grep() {
    local container_name="$1"
    local pattern="$2"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing logs matching pattern '$pattern' for container $container_name..."
        docker logs "$container_name" | grep "$pattern" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing logs matching pattern '$pattern' for container $container_name..."
        docker logs "$container_name" | grep "$pattern" | gum pager
    fi
}

# Function to get container logs with json format
# Usage: get_container_logs_json "container-name" [lines]
get_container_logs_json() {
    local container_name="$1"
    local lines="${2:-50}"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing logs in JSON format for container $container_name..."
        docker logs --tail "$lines" --format json "$container_name" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing logs in JSON format for container $container_name..."
        docker logs --tail "$lines" --format json "$container_name" | gum pager
    fi
}

# Function to get container logs with format
# Usage: get_container_logs_format "container-name" "format"
get_container_logs_format() {
    local container_name="$1"
    local format="$2"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing logs with custom format for container $container_name..."
        docker logs --format "$format" "$container_name" | gum pager
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing logs with custom format for container $container_name..."
        docker logs --format "$format" "$container_name" | gum pager
    fi
}

# Function to get container logs with timestamps and colors
# Usage: get_container_logs_colorized "container-name" [lines]
get_container_logs_colorized() {
    local container_name="$1"
    local lines="${2:-50}"
    
    if docker ps -q -f name="$container_name" | grep -q .; then
        echo -e "${BLUE}[INFO]${NC} Showing colorized logs for container $container_name..."
        docker logs --tail "$lines" "$container_name" | gum format
    else
        echo -e "${YELLOW}[WARN]${NC} Container $container_name is not running"
        echo -e "${BLUE}[INFO]${NC} Showing colorized logs for container $container_name..."
        docker logs --tail "$lines" "$container_name" | gum format
    fi
}

# Function to get container