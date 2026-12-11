#!/usr/bin/env bash
# Wrapper chạy scripts/trichxuat.py bằng .venv của dự án (hoặc python3 hệ thống).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PY="$ROOT/.venv/bin/python"
if [ ! -x "$PY" ]; then
  PY="$(command -v python3)"
fi
exec "$PY" "$ROOT/scripts/trichxuat.py" "$@"
