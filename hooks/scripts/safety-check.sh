#!/usr/bin/env bash
# safety-check.sh — Validate that a proposed command is safe to run.
# Usage: bash hooks/scripts/safety-check.sh "command to check"
#
# Hermes equivalent of Cursor's beforeShellExecution safety hook.
# In practice, Hermes enforces safety via AGENTS.md rules, but this script
# provides an explicit check for automation pipelines.

set -euo pipefail

COMMAND="${1:-}"

if [ -z "$COMMAND" ]; then
    echo "ERROR: No command provided"
    exit 1
fi

# Dangerous patterns
DANGEROUS_PATTERNS=(
    'rm -rf /'
    'sudo rm'
    'curl.*| *sh'
    'wget.*| *sh'
    'dd if='
    ': >'
    '> /etc'
    'mkfs'
    'fdisk'
    'git push --force'
    'git reset --hard'
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
    if echo "$COMMAND" | grep -qiE "$pattern"; then
        echo "BLOCKED: Dangerous command detected — matches pattern '${pattern}'"
        exit 1
    fi
done

echo "ALLOWED: Command appears safe"
exit 0
