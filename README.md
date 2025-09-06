# Secure Agentic Coding Environment

A glamorous, interactive development environment powered by [gum](https://github.com/charmbracelet/gum) with Docker containerization and AI-powered tools.

## 🚀 Features

- **Interactive CLI**: Beautiful gum-powered interface with menus, dialogs, and visual feedback
- **Secure Container**: Docker-based development environment with security hardening
- **AI Tools**: Integrated AI coding assistants (crush, goose, opencode, aider)
- **Health Monitoring**: Real-time container health monitoring with visual indicators
- **Security Testing**: Comprehensive security testing and validation
- **Production Ready**: Optimized for production deployment with monitoring

## 🎯 Quick Start

### Prerequisites
- Docker installed and running
- gum installed (optional, but recommended for enhanced experience)
- OpenRouter API key for AI services

### Installation

1. **Install gum (optional but recommended)**:
   ```bash
   # macOS or Linux
   brew install gum
   
   # Arch Linux
   pacman -S gum
   
   # Using go
   go install github.com/charmbracelet/gum@latest
   ```

2. **Clone and setup**:
   ```bash
   git clone <repository-url>
   cd <repository-directory>
   chmod +x scripts/run.sh scripts/test-gum.sh
   ```

3. **Set environment variables**:
   ```bash
   export OPENROUTER_API_KEY="your-api-key-here"
   ```

4. **Test the setup**:
   ```bash
   ./scripts/test-gum.sh
   ```

### Basic Usage

#### Interactive Mode (Recommended)
```bash
./scripts/run.sh
```

#### Direct Commands
```bash
# Development environment
./scripts/run.sh dev

# Production environment
./scripts/run.sh prod

# Security testing
./scripts/run.sh test

# Check container status
./scripts/run.sh status

# Rebuild Docker image
./scripts/run.sh rebuild

# Show help
./scripts/run.sh help
```

## 🎨 Interactive Features

### Host Script (`./scripts/run.sh`)
- **Environment Selection**: Choose between development, production, and testing
- **Visual Feedback**: Gum-powered dialogs and confirmations
- **Container Management**: Start, stop, and monitor containers
- **Image Management**: Build and rebuild Docker images
- **Status Monitoring**: Real-time container status display

### Container Interface (`container-entrypoint.sh`)
- **Simplified Tool Menu**: Direct access to core development tools
- **Quick Sessions**: One-click start sessions for crush, goose, opencode, and aider
- **Goose Configuration**: Integrated configuration management for Goose
- **Production Dashboard**: Real-time monitoring and status display
- **Security Testing**: Comprehensive security validation
- **Health Monitoring**: Visual health indicators and metrics
- **Help System**: Integrated help with gum-powered interface

## 🛠️ Development Tools

### AI Coding Assistants

#### 🦢 **Goose** - Extensible AI Agent
Goose is an extensible open source AI agent that enhances your software development by automating coding tasks.

**Features:**
- Desktop and CLI versions available
- Extensible with MCP servers and extensions
- Supports multiple LLM providers through Tetrate Agent Router
- Built-in extensions like Computer Controller for browser automation

**Quick Start:**
```bash
# Install Goose CLI
curl -fsSL https://github.com/block/goose/releases/download/stable/download_cli.sh | bash

# Configure your LLM provider
goose configure

# Start a session
goose session
```

**Documentation:** [Goose Quickstart Guide](https://block.github.io/goose/docs/quickstart)

#### 💎 **Crush** - Glamorous Terminal AI Agent
Crush is the glamorous AI coding agent for your favorite terminal, supporting multiple models and MCP servers.

**Features:**
- Multi-model support with flexible switching
- Session-based work contexts
- LSP-enhanced development experience
- Extensible via MCP servers (stdio, http, sse)
- Works across macOS, Linux, Windows, BSD

**Quick Start:**
```bash
# Install via Homebrew
brew install charmbracelet/tap/crush

# Or via NPM
npm install -g @charmland/crush

# Start Crush (will prompt for API key)
crush
```

**Configuration:** Crush automatically detects `.crush.json` or `crush.json` files for project-specific settings.

**Documentation:** [Crush GitHub Repository](https://github.com/charmbracelet/crush)

#### 🤖 **OpenCode** - Terminal AI Coding Agent
OpenCode is an AI coding agent built specifically for the terminal with modern TUI interface.

**Features:**
- Beautiful terminal user interface
- Plan mode for reviewing changes before implementation
- Support for multiple LLM providers (Anthropic, OpenAI, Google, etc.)
- Image support for drag-and-drop reference
- Undo/redo functionality with conversation history

**Quick Start:**
```bash
# Install via script
curl -fsSL https://opencode.ai/install | bash

# Or via package managers
npm install -g opencode-ai
brew install sst/tap/opencode

# Authenticate with your provider
opencode auth login

# Initialize in your project
cd /path/to/project
opencode
/init
```

**Usage Tips:**
- Use `@` key to fuzzy search for files
- Use `Tab` to switch between Plan and Build modes
- Use `/undo` and `/redo` commands to manage changes

**Documentation:** [OpenCode Documentation](https://opencode.ai/docs/)

#### 🛠️ **Aider** - AI Pair Programming Tool
Aider is an AI coding assistant that works directly with your source code files in chat sessions.

**Features:**
- File-based chat sessions with context awareness
- Multiple LLM support (Claude, GPT, DeepSeek, etc.)
- Automatic git commits for all changes
- Undo/redo functionality with `/undo` and `/redo` commands
- Repository mapping for better code understanding

**Quick Start:**
```bash
# Install aider
pip install aider-chat

# Start aider with your source files
aider <file1> <file2> ...

# Example: Start with Python files
aider app.py utils.py tests.py
```

**Usage:**
- Add files to chat by naming them on command line or using `/add` command
- Ask for code changes directly in the chat
- Use `/help <question>` for assistance
- Use `/undo` to revert unwanted changes

**Documentation:** [Aider Usage Guide](https://aider.chat/docs/usage.html)

### Development Features
- **Simplified Tool Access**: Direct session starters for all AI tools
- **Interactive Shell**: Full shell access with custom environment
- **Configuration Management**: API key and directory management
- **Goose Configuration**: Built-in configuration editor for Goose
- **Health Monitoring**: Real-time system health checks
- **Log Management**: Structured logging with filtering

## 🔒 Security Features

### Container Security
- **Capability Dropping**: Minimal privilege principle (CAP_DROP)
- **Read-only Filesystem**: Prevents accidental modifications
- **Resource Constraints**: CPU, memory, and process limits
- **Network Isolation**: Container network isolation
- **Security Profiles**: AppArmor and seccomp profiles

### Security Testing
- **Vulnerability Scanning**: Automated security scanning
- **Compliance Checks**: Security policy validation
- **Penetration Testing**: Security validation testing
- **Audit Logging**: Comprehensive security logging

## 🏥 Health Monitoring

### Visual Indicators
- **Health Status**: Color-coded health indicators (green/yellow/red)
- **Resource Usage**: Real-time CPU, memory, and disk usage
- **Performance Metrics**: Response time and throughput monitoring
- **Service Dependencies**: Service health and dependency tracking

### Monitoring Features
- **Real-time Updates**: Live health status updates
- **Historical Data**: Performance history and trends
- **Alerting**: Configurable alerts and notifications
- **Dashboard**: Comprehensive monitoring dashboard

## 📊 Production Features

### Production Dashboard
- **System Status**: Real-time system health and status
- **Resource Monitoring**: CPU, memory, and disk usage
- **Performance Metrics**: Response time and throughput
- **Service Management**: Service restart and management

### Production Tools
- **Configuration Management**: Production configuration management
- **Security Scanning**: Automated security validation
- **Log Management**: Production log management and analysis
- **Health Checks**: Automated health validation

## 🎨 Gum Integration

### Visual Elements
- **Styled Headers**: Beautiful section headers with borders and colors
- **Interactive Menus**: Gum-powered selection dialogs
- **Progress Indicators**: Visual progress bars and spinners
- **Status Messages**: Color-coded status indicators
- **Help System**: Integrated help with gum-powered interface

### User Experience
- **Intuitive Navigation**: Easy-to-use menu system
- **Visual Feedback**: Immediate visual feedback for all actions
- **Error Handling**: User-friendly error messages
- **Help System**: Context-sensitive help and documentation

## 🔧 Configuration

### Environment Variables
```bash
# Required for AI services
export OPENROUTER_API_KEY="your-api-key-here"
export ANTHROPIC_API_KEY="your-anthropic-key"    # For OpenCode and Crush
export OPENAI_API_KEY="your-openai-key"          # For Aider and Crush
export GROQ_API_KEY="your-groq-key"              # For Crush

# Optional settings
export NODE_ENV=production          # Node environment
export HOST_WORKDIR=/path/to/project # Host working directory
export DEBUG=true                  # Enable debug mode
export AWS_ACCESS_KEY_ID="your-aws-key"          # For Crush Bedrock
export AWS_SECRET_ACCESS_KEY="your-aws-secret"  # For Crush Bedrock
export AWS_REGION="us-east-1"                    # For Crush Bedrock
```

### AI Tool Configuration

#### Crush Configuration
Create `config/crush.json` for project-specific settings:
```json
{
  "$schema": "https://charm.land/crush.json",
  "providers": {
    "anthropic": {
      "type": "anthropic",
      "api_key": "$ANTHROPIC_API_KEY"
    },
    "openai": {
      "type": "openai",
      "api_key": "$OPENAI_API_KEY"
    }
  },
  "lsp": {
    "python": {
      "command": "pylsp"
    },
    "javascript": {
      "command": "typescript-language-server",
      "args": ["--stdio"]
    }
  }
}
```

#### OpenCode Configuration
OpenCode automatically detects configuration and will prompt for API keys on first run.

#### Goose Configuration
Goose stores configuration in `~/.config/goose/` and supports multiple providers through its setup wizard.

#### Aider Configuration
Aider can be configured with `aider.conf.yml` or environment variables:
```bash
export ANTHROPIC_API_KEY="your-anthropic-key"
export OPENAI_API_KEY="your-openai-key"
```

### Docker Configuration
```bash
# Development container
docker run -it --rm \
  -v $(pwd):/workspace \
  -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
  --name dev-container \
  agent-container dev

# Production container
docker run -d --rm \
  -v $(pwd):/workspace:ro \
  -e OPENROUTER_API_KEY="$OPENROUTER_API_KEY" \
  -e NODE_ENV=production \
  --name prod-container \
  agent-container prod

# Testing container
docker run --rm \
  --name test-container \
  agent-container test
```

## 🧪 Testing

### Run Tests
```bash
# Test gum integration
./scripts/test-gum.sh

# Run security tests
./scripts/run.sh test

# Test container functionality
docker run --rm agent-container test
```

### Test Categories
- **Gum Integration**: Verify gum functionality and visual elements
- **Container Health**: Test container health monitoring
- **Security Testing**: Comprehensive security validation
- **Tool Integration**: Test development tool integration
- **Performance**: Performance and resource usage testing

## 📁 Project Structure

```
├── scripts/
│   ├── run.sh                    # Main host script
│   ├── container-entrypoint.sh   # Container interface
│   ├── test-gum.sh              # Gum integration test
│   └── lib/
│       ├── gum-utils.sh         # Gum utility functions
│       └── docker-utils.sh      # Docker utility functions
├── config/
│   ├── crush.json               # Crush configuration
│   ├── opencode.json            # OpenCode configuration
│   └── security/                # Security profiles
├── docs/                        # Documentation
├── Dockerfile                   # Container definition
└── README.md                    # This file
```

## 🚀 Development Workflow

### 1. Development
```bash
# Start development environment
./scripts/run.sh dev

# Or use interactive mode
./scripts/run.sh
# Select "Development Environment" → "🛠️ Development Tools"
# Choose from simplified tool options:
# • 🤖 crush - Start Session
# • 🦆 goose - Start Session
# • 🦆 goose - Configure
# • 🔑 opencode - Start Session
# • 🤖 aider - Start Session
# • 🐚 shell - Interactive Terminal
```

### 2. Testing
```bash
# Run security tests
./scripts/run.sh test

# Or test specific functionality
./scripts/test-gum.sh
```

### 3. Production
```bash
# Start production environment
./scripts/run.sh prod

# Monitor production container
./scripts/run.sh status
```

## 🎯 Advanced Usage

### Custom Work Directory
```bash
# Use custom work directory
./scripts/run.sh dev -w /path/to/your/project
```

### Environment-Specific Configuration
```bash
# Development configuration
export NODE_ENV=development
export DEBUG=true

# Production configuration
export NODE_ENV=production
export DEBUG=false
```

### Container Management
```bash
# View container logs
docker logs dev-container

# Stop container
docker stop dev-container

# Restart container
docker restart dev-container

# Monitor container resources
docker stats dev-container
```

## 🔍 Troubleshooting

### Common Issues

1. **Gum not found**:
   ```bash
   # Install gum
   brew install gum  # macOS
   pacman -S gum     # Arch Linux
   ```

2. **Docker daemon not running**:
   ```bash
   # Start Docker
   sudo systemctl start docker  # Linux
   open -a Docker              # macOS
   ```

3. **API key not set**:
   ```bash
   # Set API key
   export OPENROUTER_API_KEY="your-api-key-here"
   ```

4. **Container won't start**:
   ```bash
   # Check Docker logs
   docker logs dev-container
   
   # Rebuild image
   ./scripts/run.sh rebuild
   ```

### Debug Mode
```bash
# Enable debug mode
export DEBUG=true

# Run with debug output
./scripts/run.sh dev
```

## 📚 Documentation

### Gum Documentation
- [Gum GitHub Repository](https://github.com/charmbracelet/gum)
- [Gum Examples](https://github.com/charmbracelet/gum/tree/main/examples)
- [Gum Commands](https://github.com/charmbracelet/gum#commands)

### Docker Documentation
- [Docker Documentation](https://docs.docker.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Docker Security](https://docs.docker.com/engine/security/)

### AI Tool Documentation
- **[Crush](https://github.com/charmbracelet/crush)**: Glamorous AI coding agent for terminal
- **[Goose](https://block.github.io/goose/docs/quickstart)**: Extensible AI agent for software development
- **[OpenCode](https://opencode.ai/docs/)**: AI coding agent built for the terminal
- **[Aider](https://aider.chat/docs/usage.html)**: AI pair programming tool with collaborative features

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test thoroughly (`./scripts/test-gum.sh`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Development Guidelines
- Follow the existing code style
- Add tests for new features
- Update documentation as needed
- Ensure gum integration works properly

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Charmbracelet](https://charm.sh/) for the amazing gum library
- [Docker](https://www.docker.com/) for containerization
- [OpenRouter](https://openrouter.ai/) for AI services
- All contributors to the project

---

**Happy coding with gum-powered glamour! 🎀**
