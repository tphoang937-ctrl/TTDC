#!/usr/bin/env bash
# Cài đặt markitdown và markitdown-ocr từ repo chỉ định vào .venv/ của dự án.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

REPO_URL="${MARKITDOWN_REPO:-https://github.com/tphoang937-ctrl/markitdown.git}"
TOOLS_DIR="$ROOT/tools/markitdown"

mkdir -p "$ROOT/tools"
if [ -d "$TOOLS_DIR/.git" ]; then
  echo "Cập nhật $TOOLS_DIR ..."
  git -C "$TOOLS_DIR" pull --ff-only
else
  echo "Clone $REPO_URL -> $TOOLS_DIR ..."
  git clone --depth 1 "$REPO_URL" "$TOOLS_DIR"
fi

if [ ! -d "$ROOT/.venv" ]; then
  echo "Tạo môi trường .venv ..."
  if command -v uv >/dev/null 2>&1; then
    uv venv --python 3.12 "$ROOT/.venv" || uv venv "$ROOT/.venv"
  else
    python3 -m venv "$ROOT/.venv"
  fi
fi

echo "Cài đặt markitdown[all] và markitdown-ocr (editable) ..."
if command -v uv >/dev/null 2>&1; then
  uv pip install --python "$ROOT/.venv/bin/python" \
    -e "$TOOLS_DIR/packages/markitdown[all]" \
    -e "$TOOLS_DIR/packages/markitdown-ocr"
else
  "$ROOT/.venv/bin/pip" install --upgrade pip
  "$ROOT/.venv/bin/pip" install \
    -e "$TOOLS_DIR/packages/markitdown[all]" \
    -e "$TOOLS_DIR/packages/markitdown-ocr"
fi

echo "Kiểm tra cài đặt:"
"$ROOT/.venv/bin/markitdown" --version
"$ROOT/.venv/bin/markitdown" --list-plugins
