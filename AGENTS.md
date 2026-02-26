# AGENTS.md - Server Performance Stats Project

## Project Overview

This project contains a server performance analysis script (`server-stats.sh`) that collects and displays key server metrics including CPU, memory, disk usage, and top processes.

## Build / Test Commands

### Running the Script

```bash
# Make executable and run
chmod +x server-stats.sh
./server-stats.sh

# Run with specific options (if supported)
./server-stats.sh --help
```

### Linting Shell Scripts

```bash
# ShellCheck - lint bash/sh scripts
shellcheck script.sh

# Install if needed
# Ubuntu/Debian: sudo apt install shellcheck
# macOS: brew install shellcheck

# Check all shell scripts in project
shellcheck *.sh
```

### Testing

There are currently no automated tests. To add tests in the future:

```bash
# Using bats-core (Bash Automated Testing System)
bats test.bats

# Run a single test
bats test.bats --filter-test-name "test name"
```

## Code Style Guidelines

### Shell Script Conventions

- Use `#!/bin/bash` (not `/bin/sh`) for bash-specific features
- Use `set -euo pipefail` for strict error handling:
  - `e`: Exit on error
  - `u`: Treat unset variables as errors
  - `pipefail`: Catch errors in pipelines

### Formatting

- Use 2 spaces for indentation (no tabs)
- Maximum line length: 100 characters
- Use descriptive variable names with underscores: `total_memory`
- Functions use snake_case: `get_cpu_usage()`
- Constants/UPPERCASE: `MAX_PROCESSES=5`

### Imports / Sourcing

```bash
# Import guard for reusable libraries
if [[ -n "${_LIB_SOME_SH:-}" ]]; then return; fi
export _LIB_SOME_SH=1
```

### Variables

- Always quote variables: `"$variable"` not `$variable`
- Use `${var}` for clarity in complex expressions
- Declare local variables in functions: `local result=""`

### Functions

```bash
# Function template
function_name() {
    local arg1="$1"
    local arg2="${2:-default}"
    
    # Function body
    
    return 0  # Always return explicit status
}
```

### Error Handling

```bash
# Check command success
if ! command -v some_tool &> /dev/null; then
    echo "Error: Required tool 'some_tool' not found" >&2
    exit 1
fi

# Validate required arguments
if [[ -z "$1" ]]; then
    echo "Error: Missing required argument" >&2
    exit 1
fi
```

### Output Formatting

- Use printf for formatted output (not echo)
- Separate sections with blank lines
- Use consistent headers: `======= Section =======`

### Comments

- Comment complex logic, not obvious code
- Use # for single-line comments
- Document function purpose above function definition

## Naming Conventions

| Type | Convention | Example |
|------|------------|---------|
| Variables | snake_case | `cpu_usage`, `total_memory` |
| Functions | snake_case | `get_cpu_usage()`, `format_bytes()` |
| Constants | UPPER_SNAKE | `MAX_PROCESSES=5` |
| Scripts | kebab-case | `server-stats.sh` |
| Files | lowercase/snake | `utils.sh`, `config_parser.sh` |

## Best Practices

### Performance

- Use `awk`/`sed` for text processing (not multiple grep pipes)
- Cache repeated command outputs
- Avoid subshells when not needed

### Portability

- Use POSIX-compliant commands when possible
- Check for required tools before use
- Avoid GNU-specific extensions unless necessary

### Security

- Never hardcode credentials or secrets
- Validate all user input
- Use `readonly` for constants

## File Structure

```
ServerPerformanceStats/
├── server-stats.sh    # Main script
├── README.md          # Project documentation
├── AGENTS.md          # This file
└── tests/             # Test files (future)
    └── server-stats.bats
```

## Common Tasks

### Run shellcheck on a script
```bash
shellcheck -x server-stats.sh
```

### Debug a script
```bash
bash -x server-stats.sh
```

### Add a new function
1. Add function definition following naming conventions
2. Add error handling with descriptive messages
3. Test locally before committing
