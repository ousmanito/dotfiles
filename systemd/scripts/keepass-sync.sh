#!/usr/bin/env bash
set -euo pipefail

: "${LOCAL_DIR:?LOCAL_DIR doit être défini}"
: "${REMOTE_DIR:?REMOTE_DIR doit être défini}"

exec /usr/bin/rclone bisync "$LOCAL_DIR" "$REMOTE_DIR" \
  --resilient \
  --recover \
  --max-delete 50 \
  --conflict-resolve newer \
  --conflict-loser num \
  --check-sync true \
  --retries 3 \
  --log-level INFO
