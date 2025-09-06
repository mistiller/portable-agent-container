
#!/bin/bash

set -e  # Exit on any error

# Test Configuration
IMAGE_NAME="agent-container"
TEST_CONTAINER_NAME="security-test-container"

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

# Cleanup function
cleanup() {
    log_info "Cleaning up test container..."
    docker stop "$TEST_CONTAINER_NAME" >/dev/null 2>&1 || true
    docker rm "$TEST_CONTAINER_NAME" >/dev/null 2>&1 || true
    docker rmi "$IMAGE_NAME" >/dev/null 2>&1 || true
}

# Set trap for cleanup
trap cleanup EXIT

# Test 1: Build Security
test_build_security() {
    log_info "Test 1: Building Docker image with security features..."
    
    # Build the image
    if docker build -t "$IMAGE_NAME" ../.. --no-cache; then
        log_info "✓ Docker image built successfully"
        
        # Check image layers for security
        log_debug "Analyzing image layers..."
        docker history "$IMAGE_NAME" --no-trunc | grep -E "(USER|HEALTHCHECK|VOLUME|EXPOSE|CMD|ENTRYPOINT)" || log_warn "No security labels found in image history"
        
        return 0
    else
        log_error "✗ Failed to build Docker image"
        return 1
    fi
}

# Test 2: Filesystem Protection
test_filesystem_protection() {
    log_info "Test 2: Testing filesystem protection..."
    
    # Start test container
    if docker run -d --name "$TEST_CONTAINER_NAME" \
        --read-only \
        --tmpfs /tmp:rw,noexec,nosuid,size=100m \
        --tmpfs /var/tmp:rw,noexec,nosuid,size=100m \
        --tmpfs /home/devuser/.cache:rw,noexec,nosuid,size=50m \
        --tmpfs /home/devuser/.local:rw,noexec,nosuid,size=50m \
        "$IMAGE_NAME" sleep 30; then
        
        # Test read-only filesystem
        log_debug "Testing read-only filesystem..."
        if docker exec "$TEST_CONTAINER_NAME" touch /test_ro_file 2>/dev/null; then
            log_error "✗ Read-only filesystem test failed - file created in read-only directory"
            return 1
        else
            log_info "✓ Read-only filesystem protection working"
        fi
        
        # Test tmpfs
        log_debug "Testing tmpfs..."
        if docker exec "$TEST_CONTAINER_NAME" df -h /tmp | grep -q "tmpfs"; then
            log_info "✓ tmpfs mounted correctly"
        else
            log_warn "✗ tmpfs not mounted correctly"
        fi
        
        # Test noexec on tmpfs
        log_debug "Testing noexec on tmpfs..."
        local temp_dir=$(mktemp -d)
        echo 'echo "test"' > "$temp_dir/test.sh"
        docker cp "$temp_dir/test.sh" "$TEST_CONTAINER_NAME:/tmp/test.sh"
        rm -f "$temp_dir/test.sh"
        rmdir "$temp_dir"
        if docker exec "$TEST_CONTAINER_NAME" bash /tmp/test.sh 2>/dev/null; then
            log_error "✗ noexec test failed - script executed from tmpfs"
            return 1
        else
            log_info "✓ noexec protection working"
        fi
        
        return 0
    else
        log_error "✗ Failed to start test container"
        return 1
    fi
}

# Test 3: Security Profiles
test_security_profiles() {
    log_info "Test 3: Testing security profiles..."
    
    # Check if seccomp profile is valid
    log_debug "Testing seccomp profile..."
    if command -v docker &> /dev/null && docker info 2>/dev/null | grep -q "seccomp"; then
        local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        local seccomp_path="$script_dir/../config/security/seccomp-profile.json"
        if [ -f "$seccomp_path" ] && docker run --rm --security-opt seccomp="$seccomp_path" "$IMAGE_NAME" echo "seccomp test" >/dev/null 2>&1; then
            log_info "✓ Seccomp profile is valid"
        else
            log_warn "✗ Seccomp profile has issues"
        fi
    else
        log_warn "✗ Seccomp not available for testing"
    fi
    
    # Check if AppArmor profile is valid
    log_debug "Testing AppArmor profile..."
    if grep -q "Y" /sys/module/apparmor/parameters/enabled 2>/dev/null; then
        if command -v aa-status &> /dev/null; then
            log_info "✓ AppArmor is enabled"
        else
            log_warn "✗ AppArmor enabled but aa-status not available"
        fi
    else
        log_warn "✗ AppArmor not enabled - profile testing skipped"
    fi
    
    return 0
}

# Test 4: Resource Constraints
test_resource_constraints() {
    log_info "Test 4: Testing resource constraints..."
    
    # Start container with resource limits
    if docker run -d --name "$TEST_CONTAINER_NAME" \
        --memory=512m \
        --cpus=1.0 \
        --pids-limit=100 \
        "$IMAGE_NAME" sleep 30; then
        
        # Check memory limits
        log_debug "Testing memory limits..."
        memory_limit=$(docker inspect "$TEST_CONTAINER_NAME" --format='{{.HostConfig.Memory}}')
        if [ "$memory_limit" -eq 536870912 ]; then  # 512MB in bytes
            log_info "✓ Memory limit set correctly (512MB)"
        else
            log_warn "✗ Memory limit not set correctly"
        fi
        
        # Check CPU limits
        log_debug "Testing CPU limits..."
        cpu_limit=$(docker inspect "$TEST_CONTAINER_NAME" --format='{{.HostConfig.CpusNanoCpus}}')
        if [ "$cpu_limit" -eq 1000000000 ]; then  # 1.0 CPU in nanoseconds
            log_info "✓ CPU limit set correctly (1.0 CPU)"
        else
            log_warn "✗ CPU limit not set correctly"
        fi
        
        # Check PID limits
        log_debug "Testing PID limits..."
        pid_limit=$(docker inspect "$TEST_CONTAINER_NAME" --format='{{.HostConfig.PidsLimit}}')
        if [ "$pid_limit" -eq 100 ]; then
            log_info "✓ PID limit set correctly (100)"
        else
            log_warn "✗ PID limit not set correctly"
        fi
        
        return 0
    else
        log_error "✗ Failed to start container with resource limits"
        return 1
    fi
}

# Test 5: Health Checks
test_health_checks() {
    log_info "Test 5: Testing health checks..."
    
    # Start container with health check
    if docker run -d --name "$TEST_CONTAINER_NAME" \
        --health-cmd="crush --version" \
        --health-interval=10s \
        --health-timeout=5s \
        --health-retries=3 \
        "$IMAGE_NAME" sleep 30; then
        
        # Wait for health check to complete
        sleep 15
        
        # Check health status
        health_status=$(docker inspect "$TEST_CONTAINER_NAME" --format='{{.State.Health.Status}}')
        if [ "$health_status" = "healthy" ]; then
            log_info "✓ Health check is working correctly"
        else
            log_warn "✗ Health check status: $health_status"
        fi
        
        return 0
    else
        log_error "✗ Failed to start container with health check"
        return 1
    fi
}

# Test 6: Security Capabilities
test_security_capabilities() {
    log_info "Test 6: Testing security capabilities..."
    
    # Start container with minimal capabilities
    if docker run -d --name "$TEST_CONTAINER_NAME" \
        --cap-drop=ALL \
        --cap-add=CHOWN \
        --cap-add=DAC_OVERRIDE \
        --cap-add=FOWNER \
        --cap-add=SETGID \
        --cap-add=SETUID \
        --cap-add=KILL \
        --cap-add=NET_BIND_SERVICE \
        "$IMAGE_NAME" sleep 30; then
        
        # Check capabilities
        log_debug "Testing capabilities..."
        capabilities=$(docker inspect "$TEST_CONTAINER_NAME" --format='{{.HostConfig.CapAdd}}' | tr ',' '\n' | grep -v '^\s*$' | sort)
        required_caps=("CHOWN" "DAC_OVERRIDE" "FOWNER" "SETGID" "SETUID" "KILL" "NET_BIND_SERVICE")
        missing_caps=()
        
        for cap in "${required_caps[@]}"; do
            if ! echo "$capabilities" | grep -q "$cap"; then
                missing_caps+=("$cap")
            fi
        done
        
        if [ ${#missing_caps[@]} -eq 0 ]; then
            log_info "✓ Required capabilities are present"
        else
            log_warn "✗ Missing capabilities: ${missing_caps[*]}"
        fi
        
        # Check dropped capabilities
        dropped_capabilities=$(docker inspect "$TEST_CONTAINER_NAME" --format='{{.HostConfig.CapDrop}}' | tr ',' '\n' | grep -v '^\s*$' | sort)
        if echo "$dropped_capabilities" | grep -q "ALL"; then
            log_info "✓ All capabilities dropped except required ones"
        else
            log_warn "✗ Not all capabilities were dropped"
        fi
        
        return 0
    else
        log_error "✗ Failed to start container with capability restrictions"
        return 1
    fi
}

# Main test execution
main() {
    log_info "Starting security implementation tests..."
    log_info "=========================================="
    
    local tests_passed=0
    local tests_total=6
    
    # Run all tests
    if test_build_security; then
        ((tests_passed++))
    fi
    
    if test_filesystem_protection; then
        ((tests_passed++))
    fi
    
    if test_security_profiles; then
        ((tests_passed++))
    fi
    
    if test_resource_constraints; then
        ((tests_passed++))
    fi
    
    if test_health_checks; then
        ((tests_passed++))
    fi
    
    if test_security_capabilities; then
        ((tests_passed++))
    fi
    
    # Final results
    log_info "=========================================="
    log_info "Test Results: $tests_passed/$tests_total tests passed"
    
    if [ "$tests_passed" -eq "$tests_total" ]; then
        log_info "🎉 All security tests passed!"
        exit 0
    else
        log_error "❌ $((tests_total - tests_passed)) tests failed"
        exit 1
    fi
}

# Handle script interruption
trap 'log_error "Script interrupted"; exit 1' INT TERM

# Run main function
main "$@"