#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

PORT="${PORT:-1313}"
BASE_URL="${BASE_URL:-http://localhost:${PORT}/}"
HOST="${HOST:-127.0.0.1}"
LOG_DIR="$ROOT/.deploy"
LOG_FILE="$LOG_DIR/hugo-server.log"
PID_FILE="$LOG_DIR/hugo-server.pid"
HUGO_BIN="${HUGO_BIN:-hugo}"

if ! command -v "$HUGO_BIN" >/dev/null 2>&1; then
  WINGET_HUGO="/c/Users/Qiang/AppData/Local/Microsoft/WinGet/Packages/Hugo.Hugo.Extended_Microsoft.Winget.Source_8wekyb3d8bbwe/hugo.exe"
  if [ -x "$WINGET_HUGO" ]; then
    HUGO_BIN="$WINGET_HUGO"
  else
    echo "未找到 Hugo。请先安装 Hugo 0.122.0，或通过 HUGO_BIN 指定 hugo.exe 路径。" >&2
    exit 1
  fi
fi

mkdir -p "$LOG_DIR"

if [ -f "$PID_FILE" ]; then
  OLD_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
  if [ -n "${OLD_PID:-}" ] && kill -0 "$OLD_PID" >/dev/null 2>&1; then
    kill "$OLD_PID" >/dev/null 2>&1 || true
    sleep 1
  fi
fi

nohup "$HUGO_BIN" server \
  --source exampleSite \
  --themesDir ../.. \
  --baseURL "$BASE_URL" \
  --bind "$HOST" \
  --port "$PORT" \
  --disableFastRender \
  > "$LOG_FILE" 2>&1 &

SERVER_PID="$!"
echo "$SERVER_PID" > "$PID_FILE"

if command -v disown >/dev/null 2>&1; then
  disown "$SERVER_PID" || true
fi

echo "Hugo 本地预览已后台启动"
echo "地址: $BASE_URL"
echo "PID: $SERVER_PID"
echo "日志: $LOG_FILE"
