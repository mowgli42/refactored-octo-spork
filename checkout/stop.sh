#!/usr/bin/env bash
set -euo pipefail
: "${CHECKOUT_ARTIFACTS:?}"

kill_tree() {
  local pid="${1:-}"
  [[ "$pid" =~ ^[0-9]+$ ]] || return 0
  if ! kill -0 "$pid" 2>/dev/null; then
    return 0
  fi
  kill -TERM "-${pid}" 2>/dev/null || kill -TERM "${pid}" 2>/dev/null || true
  sleep 0.25
  kill -KILL "-${pid}" 2>/dev/null || kill -KILL "${pid}" 2>/dev/null || true
}

if [[ -f "${CHECKOUT_ARTIFACTS}/pids.txt" ]]; then
  while read -r pid; do
    [[ -n "$pid" ]] && kill_tree "$pid"
  done <"${CHECKOUT_ARTIFACTS}/pids.txt"
fi