#!/usr/bin/env bash
# Cắt một vùng (hình vẽ, đồ thị, bảng) từ ảnh trang để chèn vào đề bằng \includegraphics.
#   scripts/catanh.sh <ten> <trang_XX.jpg> <x> <y> <rong> <cao> <ten_hinh> [xoay_do]
# Toạ độ tính bằng pixel trên ảnh Temp/<ten>/anh/<trang>, gốc ở góc trên-trái.
# Kết quả: Temp/<ten>/hinh/<ten_hinh>.jpg  -> dùng \includegraphics[width=..]{<ten_hinh>}
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ $# -ge 7 ] || { echo "Dùng: scripts/catanh.sh <ten> <trang.jpg> <x> <y> <rong> <cao> <ten_hinh> [xoay]"; exit 1; }
TEN="$1"; SRC="$ROOT/Temp/$TEN/anh/$2"; X=$3; Y=$4; W=$5; H=$6; OUT="$ROOT/Temp/$TEN/hinh/$7.jpg"
[ -f "$SRC" ] || { echo "Không thấy $SRC"; exit 1; }
mkdir -p "$(dirname "$OUT")"
sips -c "$H" "$W" --cropOffset "$Y" "$X" "$SRC" --out "$OUT" >/dev/null
[ -n "${8:-}" ] && sips -r "$8" "$OUT" >/dev/null
echo "$OUT ($(sips -g pixelWidth -g pixelHeight "$OUT" | awk '/pixel/{printf "%s ", $2}'))"
