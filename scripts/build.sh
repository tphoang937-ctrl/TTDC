#!/usr/bin/env bash
# Biên dịch Temp/<ten>/<ten>.tex bằng XeLaTeX, render ảnh xem trước, xuất sang Output/<ten>/.
#   scripts/build.sh <ten> [--from-md] [--loigiai]
#     --from-md : dựng lại <ten>.tex từ <ten>.md (qua scripts/md2tex.sh) trước khi biên dịch
#     --loigiai : biên dịch thêm bản có đáp án/lời giải (<ten>_loigiai.pdf)
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -d "$HOME/Library/TinyTeX/bin/universal-darwin" ] && export PATH="$HOME/Library/TinyTeX/bin/universal-darwin:$PATH"
[ $# -ge 1 ] || { echo "Dùng: scripts/build.sh <ten> [--from-md] [--loigiai]"; exit 1; }
TEN="$(echo "$1" | tr ' ' '_')"; shift

FROM_MD=0
LOIGIAI=0
while [ $# -gt 0 ]; do
  case "$1" in
    --from-md) FROM_MD=1; shift ;;
    --loigiai) LOIGIAI=1; shift ;;
    *) echo "Tuỳ chọn không hợp lệ: $1" >&2; exit 1 ;;
  esac
done

DIR="$ROOT/Temp/$TEN"
mkdir -p "$DIR/build" "$DIR/preview"

if [ "$FROM_MD" -eq 1 ]; then
  "$ROOT/scripts/md2tex.sh" "$TEN" || exit 1
fi

[ -f "$DIR/$TEN.tex" ] || { echo "Không thấy $DIR/$TEN.tex"; exit 1; }

export TEXINPUTS="$ROOT/templates//:${TEXINPUTS:-}"
cd "$DIR"

compile() {  # $1 = jobname, $2 = tex nguồn
  if ! latexmk -xelatex -interaction=nonstopmode -halt-on-error -file-line-error \
        -outdir=build -jobname="$1" "$2" > "build/$1.latexmk.txt" 2>&1; then
    echo "LỖI biên dịch ($1). Trích log:"
    grep -n -A3 -E '^(.*:[0-9]+:|!)' "build/$1.log" | head -40
    exit 2
  fi
  grep -E 'Overfull \\hbox \(([2-9][0-9]|[0-9]{3,})' "build/$1.log" | head -5 | sed 's/^/  cảnh báo: /'
}

compile "$TEN" "$TEN.tex"

rm -f preview/*.png
pdftoppm -r 100 -png "build/$TEN.pdf" preview/trang
echo "$(date '+%Y-%m-%d %H:%M') build OK ($(ls preview | wc -l | tr -d ' ') trang)" >> ghichu.md

OUT="$ROOT/Output/$TEN"
mkdir -p "$OUT"
cp "build/$TEN.pdf" "$TEN.tex" "$OUT/"
[ -f "$TEN.md" ] && cp "$TEN.md" "$OUT/"
cp "$ROOT/templates/dethi.sty" "$OUT/"
if [ -n "$(ls hinh 2>/dev/null)" ]; then mkdir -p "$OUT/hinh"; cp hinh/* "$OUT/hinh/"; fi

if [ "$LOIGIAI" -eq 1 ]; then
  sed -E 's/\\usepackage(\[([^]]*)\])?\{dethi\}/\\usepackage[\2,loigiai]{dethi}/; s/\[,/\[/' "$TEN.tex" > "build/${TEN}_loigiai.tex"
  cp build/"${TEN}_loigiai.tex" ./_lg.tex
  compile "${TEN}_loigiai" "_lg.tex"; rm -f _lg.tex
  cp "build/${TEN}_loigiai.pdf" "$OUT/"
fi

echo "OK -> Output/$TEN/"
ls "$OUT"
echo "Xem trước: Temp/$TEN/preview/"
