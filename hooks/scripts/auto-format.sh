#!/usr/bin/env bash
# auto-format.sh — Auto-format project files after changes.
# Usage: bash hooks/scripts/auto-format.sh [pattern]
#
# Hermes equivalent of Cursor's afterFileEdit hook for auto-formatting.
# Default patterns cover common project types.

set -euo pipefail

PATTERN="${1:-}"

# Detect project type and run appropriate formatter
if [ -f "package.json" ]; then
    # JavaScript/TypeScript project
    if command -v npx &> /dev/null; then
        if [ -n "$PATTERN" ]; then
            npx prettier --write "$PATTERN" 2>/dev/null || true
        else
            npx prettier --write 'src/**/*.{js,jsx,ts,tsx,json,css,md}' 2>/dev/null || true
        fi
        echo "Formatted JS/TS files with prettier"
    fi
fi

if [ -f "pyproject.toml" ] || [ -f "requirements.txt" ]; then
    # Python project
    if command -v python &> /dev/null; then
        if [ -n "$PATTERN" ]; then
            python -m black "$PATTERN" 2>/dev/null || true
        else
            python -m black src/ 2>/dev/null || true
        fi
        echo "Formatted Python files with black"
    fi
fi

if [ -f "go.mod" ]; then
    # Go project
    if command -v go &> /dev/null; then
        if [ -n "$PATTERN" ]; then
            gofmt -w "$PATTERN" 2>/dev/null || true
        else
            find . -name '*.go' -not -path './vendor/*' -exec gofmt -w {} \; 2>/dev/null || true
        fi
        echo "Formatted Go files with gofmt"
    fi
fi

echo "Auto-format complete"
