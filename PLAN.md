# Repository Restructuring Plan

## Current Issues
- Multiple shell scripts in the root directory create clutter
- No clear organization of related files
- Security profiles and configuration files are mixed with executable scripts
- Hard to navigate for new contributors

## Target Structure
```
.
├── README.md
├── PLAN.md
├── Dockerfile
├── .gitignore
├── config/
│   ├── crush.json
│   ├── opencode.json
│   └── security/
│       ├── apparmor-profile
│       └── seccomp-profile.json
├── scripts/
│   ├── dev/
│   │   └── run_docker.sh
│   ├── prod/
│   │   └── run_production.sh
│   ├── build/
│   │   └── rebuild_docker.sh
│   └── test/
│       └── test_security.sh
└── docs/
    └── security-implementation-plan.md
```

## Migration Steps

### Step 1: Create the new directory structure
```bash
mkdir -p config/security scripts/dev scripts/prod scripts/build scripts/test docs
```

### Step 2: Move configuration files
```bash
mv crush.json config/
mv opencode.json config/
mv apparmor-profile config/security/
mv seccomp-profile.json config/security/
```

### Step 3: Move scripts to their respective directories
```bash
mv run_docker.sh scripts/dev/
mv run_production.sh scripts/prod/
mv rebuild_docker.sh scripts/build/
mv test_security.sh scripts/test/
```

### Step 4: Move documentation files
```bash
mv security-implementation-plan.md docs/
```

### Step 5: Update script references
Update all scripts to reference the new file locations:
- In run_docker.sh, update CONFIG_FILE to "config/crush.json"
- In run_production.sh, update CONFIG_FILE to "config/crush.json"
- In all scripts, update paths to security profiles to "config/security/"

### Step 6: Update README.md
Update all script paths in the README.md to reflect the new directory structure.

### Step 7: Verify functionality
Test all scripts to ensure they work correctly with the new structure.
