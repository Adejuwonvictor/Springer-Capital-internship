#!/usr/bin/env bash

set -euo pipefail

LOG_FILE="${1:-}"

if [[ -z "$LOG_FILE" ]]; then
  echo "Usage: $0 <path-to-log-file>"
  exit 2
fi

if [[ ! -f "$LOG_FILE" ]]; then
  echo "Log file not found: $LOG_FILE"
  exit 2
fi

EMAIL_PATTERN='[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}'
PHONE_PATTERN='(\+[0-9]{1,3}[-. ])?\(?[0-9]{3}\)?[-. ][0-9]{3}[-. ][0-9]{4}'
ACCOUNT_PATTERN='ACC-[0-9]{6,}'

FOUND=0

check_pattern() {
  local label="$1"
  local pattern="$2"
  local matches
  matches=$(grep -nE "$pattern" "$LOG_FILE" || true)
  if [[ -n "$matches" ]]; then
    echo "UNMASKED $label FOUND:"
    echo "$matches"
    FOUND=1
  fi
}

echo "Scanning $LOG_FILE for unmasked PII..."
echo "---"

check_pattern "EMAIL" "$EMAIL_PATTERN"
check_pattern "PHONE NUMBER" "$PHONE_PATTERN"
check_pattern "ACCOUNT ID" "$ACCOUNT_PATTERN"

echo "---"

if [[ "$FOUND" -eq 1 ]]; then
  echo "RESULT: FAILED - raw PII detected in logs."
  exit 1
else
  echo "RESULT: PASSED - no raw PII detected."
  exit 0
fi
