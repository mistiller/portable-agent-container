# Gum Integration Implementation Plan

## Overview
This document outlines the implementation plan for migrating the current shell scripts to use gum for enhanced interactivity, with gum running inside the container to avoid host dependencies.

## Architecture Overview

```mermaid
graph TD
    A[Host Machine] --> B[Simplified Shell Script]
    B --> C{Environment Selection}
    C -->|dev| D[Start Dev Container]
    C -->|prod| E[Start Prod Container]
    C -->|test| F[Start Test Container]
    C -->|build| G[Rebuild Docker Image]
    C -->|status| H[Show Container Status]
    
    D --> I[Container with gum]
    E --> I
    F --> I
    G --> I
    H --> I
    
    I --> J[Gum-powered Interactive Menu]
    J --> K[Tool Selection]
    J --> L[Environment Actions]
    J --> M[Configuration Management]
    J --> N[Health Monitoring]
    J --> O[Help System]
    
    N --> P[Container Health Status]
    N --> Q[System Resource Usage]
    N --> R[Security Status]
    N --> S[Service Status]
```

## Implementation Steps

### 1. Modify Dockerfile to Include Gum

**Location**: `Dockerfile`

**Changes**:
- Add gum installation in the `cache` stage
- Include gum in the final `app` stage
- Create entrypoint script for gum-powered interface

**Code Changes**:
```dockerfile
# In cache stage, after existing installations
# Install gum
RUN curl -fsSL https://github.com/charmbracelet/gum/releases/latest/download/gum_linux_amd64.tar.gz | tar -xz -C /tmp && \
    mv /tmp/gum /usr/local/bin/gum && \
    chmod +x /usr/local/bin/gum

# In app stage, ensure gum is available
COPY --from=cache /usr/local/bin/gum /usr/local/bin/gum
```

### 2. Create Container Entrypoint Script

**Location**: `scripts/container-entrypoint.sh`

**Features**:
- Environment detection and routing
- Gum-powered main menu
- Health monitoring interface
- Tool selection menu
- Configuration management

**Structure**:
```bash
#!/bin/bash
set -e

# Environment detection
ENVIRONMENT=${1:-dev}

# Gum-powered main menu
case $ENVIRONMENT in
    "dev")
        show_dev_menu
        ;;
    "prod")
        show_prod_menu
        ;;
    "test")
        show_test_menu
        ;;
    "health")
        show_health_monitor
        ;;
    *)
        echo "Unknown environment: $ENVIRONMENT"
        exit 1
        ;;
esac
```

### 3. Create Simplified Host Script

**Location**: `scripts/run.sh`

**Features**:
- Simple environment selection using shell built-ins
- Direct Docker commands
- Container status checking
- No external dependencies

**Structure**:
```bash
#!/bin/bash
# Simple environment selection
echo "Select environment:"
select env in "Development" "Production" "Security Testing" "Build & Rebuild" "Container Status" "Exit"; do
    case $env in
        "Development") 
            docker run -it --rm -v "$(pwd):/workspace" --name dev-container agent-container dev
            break
            ;;
        "Production") 
            docker run -d --rm -v "$(pwd):/workspace:ro" --name prod-container agent-container prod
            break
            ;;
        "Container Status") 
            docker exec gum-container ./health-monitor.sh
            break
            ;;
        # ... other cases
    esac
done
```

### 4. Implement Health Monitoring with Gum

**Location**: `scripts/health-monitor.sh`

**Features**:
- Real-time container health status
- Resource usage monitoring
- Security status display
- Interactive health actions

**Structure**:
```bash
#!/bin/bash
# Health monitoring with gum
gum style --border double --border-foreground 212 "🏥 Container Health Monitor"

while true; do
    # Get health status
    HEALTH=$(docker inspect --format='{{.State.Health.Status}}' $(hostname))
    CPU=$(docker stats --no-stream --format='{{.CPUPerc}}' $(hostname))
    MEMORY=$(docker stats --no-stream --format='{{.MemUsage}}' $(hostname))
    
    # Display with gum styling
    gum table \
      --width 80 \
      --header "Health Status" \
      --align center \
      < <(echo -e "METRIC\tVALUE\nHealth\t$HEALTH\nCPU\t$CPU\nMemory\t$MEMORY")
    
    # Interactive options
    ACTION=$(gum choose "Refresh" "View Logs" "Restart Services" "Exit")
    case $ACTION in
        "Exit") exit 0 ;;
    esac
done
```

### 5. Create Tool Selection Interface

**Location**: `scripts/tool-menu.sh`

**Features**:
- Interactive tool selection
- Tool-specific configuration
- Visual feedback with gum

**Structure**:
```bash
#!/bin/bash
# Tool selection with gum
gum style --border double --border-foreground 212 "🛠️ Tool Selection"

TOOL=$(gum choose \
  "crush" \
  "goose" \
  "opencode" \
  "aider" \
  "shell" \
  "back")

case $TOOL in
    "crush")
        run_crush_tool
        ;;
    "goose")
        run_goose_tool
        ;;
    # ... other tools
    "back")
        return 0
        ;;
esac
```

### 6. Create Configuration Management Interface

**Location**: `scripts/config-manager.sh`

**Features**:
- Interactive configuration editing
- Environment variable management
- File selection with gum

**Structure**:
```bash
#!/bin/bash
# Configuration management with gum
gum style --border double --border-foreground 212 "⚙️ Configuration Manager"

CONFIG_ACTION=$(gum choose \
  "Edit API Keys" \
  "Select Work Directory" \
  "View Current Config" \
  "Reset to Defaults" \
  "Back")

case $CONFIG_ACTION in
    "Edit API Keys")
        edit_api_keys
        ;;
    # ... other actions
esac
```

### 7. Create Help System with Gum

**Location**: `scripts/help-system.sh`

**Features**:
- Gum-styled help documentation
- Interactive help navigation
- Context-sensitive help

**Structure**:
```bash
#!/bin/bash
# Help system with gum
gum style --border double --border-foreground 212 "❓ Help System"

HELP_TOPIC=$(gum choose \
  "Getting Started" \
  "Development Environment" \
  "Production Deployment" \
  "Security Features" \
  "Troubleshooting" \
  "Back")

case $HELP_TOPIC in
    "Getting Started")
        show_getting_started
        ;;
    # ... other topics
esac
```

### 8. Update README with New Usage Instructions

**Location**: `README.md`

**Changes**:
- Update Quick Start section
- Add gum-powered workflow examples
- Document new features
- Update configuration instructions

## File Structure

```
scripts/
├── run.sh                    # Simplified host script
├── container-entrypoint.sh   # Main container interface
├── health-monitor.sh         # Health monitoring with gum
├── tool-menu.sh             # Tool selection interface
├── config-manager.sh        # Configuration management
├── help-system.sh           # Help documentation
└── lib/
    ├── gum-utils.sh         # Gum utility functions
    └── docker-utils.sh      # Docker utility functions
```

## Gum Installation Methods

### Method 1: Direct Download (Recommended)
```bash
# Download and install gum
curl -fsSL https://github.com/charmbracelet/gum/releases/latest/download/gum_linux_amd64.tar.gz | tar -xz -C /tmp
mv /tmp/gum /usr/local/bin/gum
chmod +x /usr/local/bin/gum
```

### Method 2: Package Manager
```bash
# For Ubuntu/Debian
sudo apt install gum

# For macOS
brew install gum
```

### Method 3: Go Install
```bash
go install github.com/charmbracelet/gum@latest
```

## Security Considerations

1. **Container Isolation**: All gum operations run inside the container
2. **Host Dependencies**: No gum installation required on host
3. **Permission Management**: Proper user permissions maintained
4. **Network Security**: Container network isolation preserved
5. **Resource Limits**: Existing resource constraints remain in effect

## Testing Plan

1. **Unit Testing**: Test individual gum components
2. **Integration Testing**: Test container startup and gum interface
3. **End-to-End Testing**: Test complete workflow from host to container
4. **Performance Testing**: Verify gum doesn't impact container performance
5. **Security Testing**: Ensure no security implications

## Rollout Strategy

1. **Phase 1**: Deploy gum to Dockerfile and basic container interface
2. **Phase 2**: Implement health monitoring and status display
3. **Phase 3**: Add tool selection and configuration management
4. **Phase 4**: Implement help system and documentation
5. **Phase 5**: Update documentation and user guides

## Benefits

1. **No Host Dependencies**: gum runs inside container
2. **Rich User Experience**: Interactive menus and visual feedback
3. **Better Monitoring**: Real-time health and status display
4. **Improved Usability**: Simplified host scripts with rich container interface
5. **Maintainable**: Single source of truth for container environment
6. **Secure**: All interactive operations containerized