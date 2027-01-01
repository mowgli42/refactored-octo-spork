#!/usr/bin/env bash
set -euo pipefail
: "${PORT:?}"
: "${API_PORT:?}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

html="$(curl -fsS "http://127.0.0.1:${PORT}/")"
echo "$html" | grep -q 'Open Arsenal'
echo "$html" | grep -q 'Analyze'

events="$(curl -fsS "http://127.0.0.1:${API_PORT}/events/")"
echo "$events" | grep -q '^\['

if [[ -x "${ROOT}/backend/.venv/bin/python" ]]; then
  PY="${ROOT}/backend/.venv/bin/python"
else
  PY=python3
fi
PYTHONPATH="${ROOT}" "${PY}" -m pytest "${ROOT}/backend/tests/" -q