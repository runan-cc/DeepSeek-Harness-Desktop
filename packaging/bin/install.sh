#!/usr/bin/env bash
# Install DeepSeek Harness 桌面版 to /opt/deepseek-harness-desktop and
# expose start/stop commands. Requires sudo.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${DEST:-/opt/deepseek-harness-desktop}"

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required to install to $DEST" >&2
  exit 1
fi

sudo mkdir -p "$DEST"
sudo cp -R "$SRC/app" "$SRC/runtime" "$SRC/bin" "$DEST/"
sudo chmod +x "$DEST/runtime/node" "$DEST/bin/"*.sh

sudo ln -sf "$DEST/bin/start.sh" /usr/local/bin/deepseek-harness
sudo ln -sf "$DEST/bin/stop.sh" /usr/local/bin/stop-deepseek-harness

echo
echo "DeepSeek Harness 桌面版 installed to $DEST"
echo "Run:  deepseek-harness     (starts the Web UI and opens the browser)"
echo "Stop: stop-deepseek-harness"
