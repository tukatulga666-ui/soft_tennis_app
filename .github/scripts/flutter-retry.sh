#!/usr/bin/env bash
set -euo pipefail

log_file="$(mktemp)"
trap 'rm -f "$log_file"' EXIT

for attempt in 1 2 3; do
  if "$@" >"$log_file" 2>&1; then
    cat "$log_file"
    exit 0
  else
    status=$?
  fi

  cat "$log_file"
  if ! grep -Fq 'Unexpected response code: 618 jwt:expired' "$log_file" ||
    [ "$attempt" -eq 3 ]; then
    exit "$status"
  fi

  echo "Retrying after expired GitHub release download URL (attempt $((attempt + 1))/3)." >&2
  sleep 5
done
