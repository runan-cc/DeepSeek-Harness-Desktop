#!/usr/bin/env bash
# Start DeepSeek Harness 桌面版 Web UI.
# Mirrors the Windows start.ps1 logic for macOS / Linux.
set -euo pipefail

# Resolve this script's real path (handle symlinked /usr/local/bin entry)
SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do
  DIR="$(cd -P "$(dirname "$SOURCE")" >/dev/null 2>&1 && pwd)"
  SOURCE="$(readlink "$SOURCE")"
  [[ $SOURCE != /* ]] && SOURCE="$DIR/$SOURCE"
done
ROOT="$(cd -P "$(dirname "$SOURCE")/.." >/dev/null 2>&1 && pwd)"
APP="$ROOT/app"
NODE="$ROOT/runtime/node"
DSH="$APP/node_modules/@deepseek-ai/dsh/lib/bin.js"

BASE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
RUN_DIR="$BASE_DIR/deepseek-harness-desktop"
PID_FILE="$RUN_DIR/dsh-web.pid"
URL_FILE="$RUN_DIR/dsh-web.url"
STDOUT="$RUN_DIR/dsh-web.stdout.log"
STDERR="$RUN_DIR/dsh-web.stderr.log"

mkdir -p "$RUN_DIR"

open_url() {
  # Skip opening the browser when launched by the native app.
  [ -n "${DSH_NO_BROWSER:-}" ] && return 0
  local url="$1"
  if command -v xdg-open >/dev/null 2>&1; then
    (xdg-open "$url" >/dev/null 2>&1 || true)
  elif command -v open >/dev/null 2>&1; then
    (open "$url" >/dev/null 2>&1 || true)
  fi
}

# Already running? Just reopen its URL.
if [ -f "$PID_FILE" ]; then
  EXISTING_PID="$(cat "$PID_FILE")"
  if [ -n "$EXISTING_PID" ] && kill -0 "$EXISTING_PID" 2>/dev/null; then
    if [ -f "$URL_FILE" ]; then
      EXISTING_URL="$(cat "$URL_FILE" | tr -d '[:space:]')"
      if [ -n "$EXISTING_URL" ]; then
        open_url "$EXISTING_URL"
        exit 0
      fi
    fi
  fi
fi

rm -f "$STDOUT" "$STDERR"

PATH="$ROOT/runtime:$PATH"
nohup "$NODE" "$DSH" web --host 127.0.0.1 --port 0 >"$STDOUT" 2>"$STDERR" &
PID=$!
echo "$PID" >"$PID_FILE"

URL=""
for _ in $(seq 1 80); do
  sleep 0.5
  if [ -f "$STDOUT" ]; then
    URL="$(sed -n 's/.*dsh web: \(http:\/\/127\.0\.0\.1:[0-9][0-9]*\).*/\1/p' "$STDOUT" 2>/dev/null | head -n1 || true)"
    if [ -n "$URL" ]; then
      break
    fi
  fi
  if ! kill -0 "$PID" 2>/dev/null; then
    break
  fi
done

if [ -z "$URL" ]; then
  rm -f "$PID_FILE"
  echo "DeepSeek Harness did not start. See $STDERR" >&2
  exit 1
fi

echo "$URL" >"$URL_FILE"
open_url "$URL"
