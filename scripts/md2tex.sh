#!/usr/bin/env bash
# Chuyển bản Markdown chuẩn Temp/<ten>/<ten>.md thành mã nguồn LaTeX Temp/<ten>/<ten>.tex bằng Pandoc.
#   scripts/md2tex.sh <ten> [--loai dethi|tailieu] [--in path.md] [--out path.tex]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

[ $# -ge 1 ] || { echo "Dùng: scripts/md2tex.sh <ten> [--loai dethi|tailieu] [--in path.md] [--out path.tex]"; exit 1; }
TEN="$(echo "$1" | tr ' ' '_')"; shift

LOAI=""
IN_MD="$ROOT/Temp/$TEN/$TEN.md"
OUT_TEX="$ROOT/Temp/$TEN/$TEN.tex"

while [ $# -gt 0 ]; do
  case "$1" in
    --loai) LOAI="${2:-}"; shift 2 ;;
    --in)   IN_MD="${2:-}"; shift 2 ;;
    --out)  OUT_TEX="${2:-}"; shift 2 ;;
    *) echo "Tuỳ chọn không hợp lệ: $1" >&2; exit 1 ;;
  esac
done

command -v pandoc >/dev/null 2>&1 || { echo "Chưa cài pandoc (brew install pandoc)." >&2; exit 1; }
[ -f "$IN_MD" ] || { echo "Không thấy tệp Markdown: $IN_MD" >&2; exit 1; }

if [ -z "$LOAI" ]; then
  LOAI="$(awk '
    NR==1 && /^---[[:space:]]*$/ { in_yaml=1; next }
    in_yaml && /^---[[:space:]]*$/ { exit }
    in_yaml && /^loai:[[:space:]]*/ {
      sub(/^loai:[[:space:]]*/, ""); gsub(/["\047[:space:]]/, ""); print; exit
    }
  ' "$IN_MD")"
fi
LOAI="${LOAI:-dethi}"

case "$LOAI" in
  dethi)
    TEMPLATE="$ROOT/templates/pandoc_dethi.tex"
    EXTRA_ARGS=() ;;
  tailieu)
    TEMPLATE="$ROOT/templates/pandoc_tailieu.tex"
    EXTRA_ARGS=(--top-level-division=section) ;;
  *)
    echo "Loại tài liệu không hỗ trợ: $LOAI (chỉ hỗ trợ dethi | tailieu)" >&2
    exit 1 ;;
esac

mkdir -p "$(dirname "$OUT_TEX")"
pandoc "$IN_MD" \
  --from=markdown+grid_tables+pipe_tables+fenced_divs+bracketed_spans+raw_tex+tex_math_dollars \
  --to=latex \
  --lua-filter="$ROOT/templates/md2tex.lua" \
  --template="$TEMPLATE" \
  --variable="ten:$TEN" \
  "${EXTRA_ARGS[@]+"${EXTRA_ARGS[@]}"}" \
  -o "$OUT_TEX"

echo "OK ($LOAI): $IN_MD -> $OUT_TEX"
