#!/usr/bin/env bash
# Xoay ảnh trang chụp bị nghiêng/ngược: scripts/xoay.sh <ten> <trang_XX.jpg> <90|180|270>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ $# -eq 3 ] || { echo "Dùng: scripts/xoay.sh <ten> <trang.jpg> <độ>"; exit 1; }
sips -r "$3" "$ROOT/Temp/$1/anh/$2" >/dev/null && echo "Đã xoay $2 $3°"
