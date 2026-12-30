#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <count> <script-or-command> [args...]" >&2
  exit 1
fi

COUNT="$1"
shift

if ! [[ "$COUNT" =~ ^[1-9][0-9]*$ ]]; then
  echo "Error: <count> must be a positive integer." >&2
  exit 1
fi

LOG_DIR="$(mktemp -d /tmp/parallel_run.XXXXXX)"
PIDS=()
FAILED=0

cleanup() {
  if [[ ${#PIDS[@]} -gt 0 ]]; then
    kill "${PIDS[@]}" 2>/dev/null || true
    wait "${PIDS[@]}" 2>/dev/null || true
  fi
}
trap cleanup INT TERM

for ((i = 1; i <= COUNT; i++)); do
  LOG_FILE="${LOG_DIR}/worker_${i}.log"
  echo "[$(date +%H:%M:%S)] Starting worker #$i/$COUNT -> $LOG_FILE"
  "$@" >"$LOG_FILE" 2>&1 &
  PIDS+=("$!")
done

for idx in "${!PIDS[@]}"; do
  PID="${PIDS[$idx]}"
  WORKER_NUM=$((idx + 1))
  if ! wait "$PID"; then
    echo "[!] Worker #${WORKER_NUM} (PID ${PID}) exited non-zero." >&2
    FAILED=1
  fi
done

# Clear trap before normal exit so we don't re-run kill on finished PIDs
PIDS=()

echo "All ${COUNT} workers finished. Logs in: ${LOG_DIR}"
exit "$FAILED"
