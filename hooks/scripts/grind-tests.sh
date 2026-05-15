#!/usr/bin/env bash
# grind-tests.sh — Test loop: keep running tests until they pass or max attempts reached.
# Usage: bash hooks/scripts/grind-tests.sh [max_attempts] [test_command]
#
# Hermes equivalent of Cursor's "stop" hook with grind-until-green pattern.
# In Hermes, this is typically called via terminal() or execute_code().

set -euo pipefail

MAX_ATTEMPTS="${1:-10}"
TEST_CMD="${2:-npm test}"
ATTEMPT=0

echo "Starting test loop (max ${MAX_ATTEMPTS} attempts)..."

while [ "$ATTEMPT" -lt "$MAX_ATTEMPTS" ]; do
    ATTEMPT=$((ATTEMPT + 1))
    echo "--- Attempt ${ATTEMPT}/${MAX_ATTEMPTS} ---"

    if eval "$TEST_CMD" > /dev/null 2>&1; then
        echo "Tests passing on attempt ${ATTEMPT}!"
        exit 0
    fi

    echo "Tests failed on attempt ${ATTEMPT}. Agent should fix and retry..."
    if [ "$ATTEMPT" -lt "$MAX_ATTEMPTS" ]; then
        echo "Continue fixing and re-running..."
    fi
done

echo "FAILED: Tests did not pass after ${MAX_ATTEMPTS} attempts."
exit 1
