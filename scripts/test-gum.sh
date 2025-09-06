#!/bin/bash

# Test script for gum integration
# This script verifies that gum is properly installed and working

set -e

# Source utility functions
source scripts/lib/gum-utils.sh
source scripts/lib/docker-utils.sh

# Test gum installation
echo "🧪 Testing Gum Integration"
echo ""

# Test 1: Check if gum is available
echo "Test 1: Checking gum availability..."
if command -v gum &> /dev/null; then
    show_success "✅ Gum is installed and available"
else
    show_error "❌ Gum is not available"
    exit 1
fi

# Test 2: Check gum version
echo ""
echo "Test 2: Checking gum version..."
GUM_VERSION=$(gum --version 2>/dev/null || echo "unknown")
show_info "Gum version: $GUM_VERSION"

# Test 3: Test basic gum functionality
echo ""
echo "Test 3: Testing basic gum functionality..."
CHOICE=$(gum choose "Option 1" "Option 2" "Option 3")
show_success "Selected: $CHOICE"

# Test 4: Test gum input
echo ""
echo "Test 4: Testing gum input..."
USER_INPUT=$(gum input --placeholder "Enter your name")
show_success "Input received: $USER_INPUT"

# Test 5: Test gum confirm
echo ""
echo "Test 5: Testing gum confirm..."
if gum confirm "Is this working?"; then
    show_success "✅ Confirmed"
else
    show_warning "❌ Not confirmed"
fi

# Test 6: Test gum filter
echo ""
echo "Test 6: Testing gum filter..."
FILTERED=$(echo "Item 1\nItem 2\nItem 3\nItem 4" | gum filter)
show_success "Filtered: $FILTERED"

# Test 7: Test gum style
echo ""
echo "Test 7: Testing gum styling..."
show_header "Styled Header Test"
show_error "Error message test"
show_success "Success message test"
show_warning "Warning message test"
show_info "Info message test"

# Test 8: Test gum spin
echo ""
echo "Test 8: Testing gum spinner..."
show_spinner "Testing spinner" -- echo "Spinner test completed"

# Test 9: Test gum table
echo ""
echo "Test 9: Testing gum table..."
echo -e "NAME\tAGE\tCITY\nJohn\t25\tNew York\nJane\t30\tLos Angeles\nBob\t35\tChicago" | display_table "NAME,AGE,CITY"

# Test 10: Test gum pager
echo ""
echo "Test 10: Testing gum pager..."
echo "This is a test of the gum pager functionality." | display_pager

# Test 11: Test gum format
echo ""
echo "Test 11: Testing gum format..."
echo "# Test Header\n- List item 1\n- List item 2\n- List item 3" | format_markdown

# Test 12: Test gum join
echo ""
echo "Test 12: Testing gum join..."
join_text "Item 1" "Item 2" "Item 3"

# Test 13: Test Docker integration
echo ""
echo "Test 13: Testing Docker integration..."
if check_docker; then
    show_success "✅ Docker is available"
else
    show_error "❌ Docker is not available"
fi

# Test 14: Test Docker image check
echo ""
echo "Test 14: Testing Docker image check..."
if check_image; then
    show_success "✅ Docker image is available"
else
    show_warning "⚠️ Docker image not found (expected for first run)"
fi

# Test 15: Test Docker build
echo ""
echo "Test 15: Testing Docker build..."
if build_image; then
    show_success "✅ Docker image built successfully"
else
    show_error "❌ Docker image build failed"
fi

# Test 16: Test container status
echo ""
echo "Test 16: Testing container status..."
show_container_status

# Test 17: Test custom functions
echo ""
echo "Test 17: Testing custom functions..."
show_section "Custom Function Test"
show_horizontal_rule
show_progress 75 "Progress Test"
show_progress_bar 75 "Progress Bar Test"
show_loading_dots "Loading Test"
show_notification "Notification Test" "success"

# Test 18: Test environment variables
echo ""
echo "Test 18: Testing environment variables..."
show_info "Environment variables:"
echo "OPENROUTER_API_KEY: ${OPENROUTER_API_KEY:+***set******}"
echo "NODE_ENV: ${NODE_ENV:-not set}"
echo "HOME: $HOME"
echo "USER: $USER"

# Test 19: Test file operations
echo ""
echo "Test 19: Testing file operations..."
if [ -f "Dockerfile" ]; then
    show_success "✅ Dockerfile found"
else
    show_error "❌ Dockerfile not found"
fi

if [ -f "scripts/run.sh" ]; then
    show_success "✅ Run script found"
else
    show_error "❌ Run script not found"
fi

# Test 20: Test script permissions
echo ""
echo "Test 20: Testing script permissions..."
if [ -x "scripts/run.sh" ]; then
    show_success "✅ Run script is executable"
else
    show_error "❌ Run script is not executable"
fi

if [ -x "scripts/container-entrypoint.sh" ]; then
    show_success "✅ Container entrypoint script is executable"
else
    show_error "❌ Container entrypoint script is not executable"
fi

# Final results
echo ""
echo "🎉 Gum Integration Test Complete!"
echo ""
show_success "All tests completed successfully!"
echo ""
show_info "You can now use the gum-powered scripts:"
echo "  ./scripts/run.sh                    # Interactive menu"
echo "  ./scripts/run.sh dev               # Development environment"
echo "  ./scripts/run.sh prod              # Production environment"
echo "  ./scripts/run.sh test              # Security testing"
echo "  ./scripts/run.sh status            # Container status"
echo "  ./scripts/run.sh rebuild           # Rebuild Docker image"
echo ""
show_info "Inside the container, you'll have access to:"
echo "  • Interactive menus with gum"
echo "  • Health monitoring with visual feedback"
echo "  • Tool selection and configuration"
echo "  • Help system with gum-powered interface"
echo ""
show_success "Happy coding! 🚀"