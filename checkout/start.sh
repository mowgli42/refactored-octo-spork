#!/usr/bin/env bash
# Start FastAPI + demo-mode frontend preview on assigned checkout ports.
set -euo pipefail
: "${CHECKOUT_ARTIFACTS:?}"
: "${PORT:?}"
: "${API_PORT:?}"
: "${LOOP_ROOT:?}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$CHECKOUT_ARTIFACTS"
: >"${CHECKOUT_ARTIFACTS}/pids.txt"

# shellcheck source=/dev/null
source "${LOOP_ROOT}/scripts/checkout/_lib.sh"

record_pid() {
  echo "$1" >>"${CHECKOUT_ARTIFACTS}/pids.txt"
}

ensure_backend_venv() {
  if [[ -x "${ROOT}/backend/.venv/bin/python" ]]; then
    return 0
  fi
  python3 -m venv "${ROOT}/backend/.venv"
  "${ROOT}/backend/.venv/bin/pip" install -q -r "${ROOT}/backend/requirements.txt" "pandas<3"
}

ensure_frontend_deps() {
  if [[ -d "${ROOT}/frontend/node_modules" ]]; then
    return 0
  fi
  (cd "${ROOT}/frontend" && npm ci)
}

ensure_backend_venv
ensure_frontend_deps

PY="${ROOT}/backend/.venv/bin/python"

setsid env PYTHONPATH="${ROOT}" \
  "${PY}" -m uvicorn backend.main:app \
  --host 127.0.0.1 --port "${API_PORT}" \
  >>"${CHECKOUT_ARTIFACTS}/backend.log" 2>&1 &
record_pid "$!"
wait_for_port "${API_PORT}" 45

(
  cd "${ROOT}/frontend"
  VITE_DEMO_MODE=true npm run build >>"${CHECKOUT_ARTIFACTS}/frontend-build.log" 2>&1
)

setsid bash -c "cd '${ROOT}/frontend' && exec npm run preview -- --host 127.0.0.1 --port '${PORT}'" \
  >>"${CHECKOUT_ARTIFACTS}/frontend.log" 2>&1 &
record_pid "$!"
wait_for_port "${PORT}" 45