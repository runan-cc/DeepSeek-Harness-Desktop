#!/usr/bin/env bash
# Stop DeepSeek Harness 桌面版 Web UI.
# Mirrors the Windows stop.ps1 logic for macOS / Linux.
set -euo pipefail

BASE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
RUN_DIR="$BASE_DIR/deepseek-harness-desktop"
PID_FILE="$RUN_DIR/dsh-web.pid"

[ -f "$PID_FILE" ] || exit 0

PID_TEXT="$(cat "$PID_FILE" | tr -d '[:space:]')"
case "$PID_TEXT" in
  '' | *[!0-9]*)
    rm -f "$PID_FILE"
    exit 0
    ;;
esac

if kill -0 "$PID_TEXT" 2>/dev/null; then
  kill "$PID_TEXT" 2>/dev/null || true
fi

rm -f "$PID_FILE"
