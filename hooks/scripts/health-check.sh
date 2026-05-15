#!/usr/bin/env bash
# health-check.sh — Recurring project health check.
# Usage: bash hooks/scripts/health-check.sh
#
# Designed for cronjob scheduling:
#   cronjob(action='create', script='hooks/scripts/health-check.sh',
#           schedule='30m', name='health-check', no_agent=True)
#
# Reports issues silently (no output = all good). Only emits messages
# when problems are detected, following the watchdog pattern.

set -euo pipefail

ISSUES=()

# Check git status
if command -v git &> /dev/null && [ -d ".git" ]; then
    DIRTY=$(git status --porcelain 2>/dev/null | wc -l)
    if [ "$DIRTY" -gt 0 ]; then
        ISSUES+=("Uncommitted changes: ${DIRTY} file(s)")
    fi
fi

# Check for common error logs
for logfile in *.log *.err; do
    if [ -f "$logfile" ]; then
        ERRORS=$(grep -ci 'error\|fatal\|critical' "$logfile" 2>/dev/null || echo 0)
        if [ "$ERRORS" -gt 0 ]; then
            ISSUES+=("Errors found in ${logfile}: ${ERRORS} occurrence(s)")
        fi
    fi
done

# Report issues (silent if none)
if [ ${#ISSUES[@]} -gt 0 ]; then
    echo "Health check issues:"
    for issue in "${ISSUES[@]}"; do
        echo "  - ${issue}"
    done
fi
