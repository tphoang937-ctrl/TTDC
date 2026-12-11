#!/usr/bin/env bash
# Tạo thư mục làm việc Temp/<ten> cho một đề mới.
#   scripts/moi.sh <ten> [anh1 anh2 ...]
# Nếu không đưa ảnh, lấy toàn bộ ảnh trong Input/<ten>/ (sắp theo tên).
# Ảnh được chuẩn hoá: HEIC/PNG/... -> JPG, cạnh dài tối đa 2400px, đặt tên trang_01.jpg ...
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

[ $# -ge 1 ] || { echo "Dùng: scripts/moi.sh <ten> [anh ...]"; exit 1; }
TEN="$(echo "$1" | tr ' ' '_')"; shift
DIR="$ROOT/Temp/$TEN"

if [ $# -gt 0 ]; then
  ANH=("$@")
else
  [ -d "$ROOT/Input/$TEN" ] || { echo "Không thấy Input/$TEN/ và không có ảnh truyền vào."; exit 1; }
  ANH=()
  while IFS= read -r f; do ANH+=("$f"); done < <(
    find "$ROOT/Input/$TEN" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
      -o -iname '*.heic' -o -iname '*.heif' -o -iname '*.webp' -o -iname '*.tif' -o -iname '*.tiff' \
      -o -iname '*.pdf' -o -iname '*.docx' -o -iname '*.xlsx' -o -iname '*.xls' -o -iname '*.pptx' -o -iname '*.html' \) | sort)
fi
[ ${#ANH[@]} -gt 0 ] || { echo "Không có tệp nguồn nào."; exit 1; }

mkdir -p "$DIR"/{anh,hinh,build,preview}

copy_or_resize() {
  local src="$1" dst="$2"
  local max_dim
  max_dim="$(sips -g pixelWidth -g pixelHeight "$src" 2>/dev/null | awk '/pixel/{if($2+0>m) m=$2+0} END{print m+0}')"
  if [ "${max_dim:-0}" -gt 0 ] && [ "${max_dim:-0}" -le 2400 ]; then
    cp "$src" "$dst"
  else
    sips -Z 2400 "$src" --out "$dst" >/dev/null
  fi
}

i=$(ls "$DIR/anh" 2>/dev/null | grep -c '^trang_' || true)
for f in "${ANH[@]}"; do
  case "$(echo "${f##*.}" | tr '[:upper:]' '[:lower:]')" in
    pdf)  # đề dạng PDF: ưu tiên rút JPEG gốc nếu mỗi trang là 1 ảnh JPEG, ngược lại render 2400px
      tmp="$(mktemp -d)"
      pages="$(pdfinfo "$f" 2>/dev/null | awk '/^Pages:/ {print $2}')"
      use_pdfimages=0
      if [ -n "$pages" ] && [ "$pages" -gt 0 ]; then
        img_stats="$(pdfimages -list "$f" 2>/dev/null | awk 'NR>2 {c++; if($9=="jpeg") j++} END{print c+0, j+0}')"
        img_total="${img_stats% *}"
        img_jpeg="${img_stats#* }"
        if [ "$img_total" -eq "$pages" ] && [ "$img_jpeg" -eq "$pages" ]; then
          use_pdfimages=1
        fi
      fi
      if [ "$use_pdfimages" -eq 1 ]; then
        pdfimages -j "$f" "$tmp/p"
      else
        pdftoppm -scale-to 2400 -jpeg "$f" "$tmp/p"
      fi
      for p in "$tmp"/p*.jpg; do
        [ -f "$p" ] || continue
        i=$((i+1)); out=$(printf "%s/anh/trang_%02d.jpg" "$DIR" "$i")
        copy_or_resize "$p" "$out"
        echo "  + $(basename "$f") -> $(basename "$out")"
      done
      rm -rf "$tmp" ;;
    docx|xlsx|xls|pptx|html|htm)
      echo "  + $(basename "$f") (tài liệu văn phòng -> trích xuất qua MarkItDown)" ;;
    *)
      i=$((i+1)); out=$(printf "%s/anh/trang_%02d.jpg" "$DIR" "$i")
      sips -s format jpeg -s formatOptions 90 -Z 2400 "$f" --out "$out" >/dev/null
      echo "  + $(basename "$f") -> $(basename "$out")" ;;
  esac
done

if [ -x "$ROOT/scripts/trichxuat.sh" ] && [ -x "$ROOT/.venv/bin/python" ]; then
  echo "Trích xuất Markdown nháp -> Temp/$TEN/nguon.md ..."
  "$ROOT/scripts/trichxuat.sh" "$TEN" "${ANH[@]}" || echo "  cảnh báo: trích xuất MarkItDown/OCR gặp lỗi, vẫn tiếp tục."
fi

if [ ! -f "$DIR/$TEN.md" ] && [ -f "$ROOT/templates/de.md" ]; then
  cp "$ROOT/templates/de.md" "$DIR/$TEN.md"
  echo "  + tạo $TEN.md từ mẫu"
fi

if [ ! -f "$DIR/$TEN.tex" ]; then
  sed "s/__TEN__/$TEN/g" "$ROOT/templates/de.tex" > "$DIR/$TEN.tex"
  echo "  + tạo $TEN.tex từ mẫu"
fi

if [ ! -f "$DIR/ghichu.md" ]; then
  cat > "$DIR/ghichu.md" <<EOF
# Nhật ký LaTeX hoá: $TEN

- Ngày tạo: $(date +%Y-%m-%d)
- Ảnh nguồn: $(printf '%s, ' "${ANH[@]##*/}" | sed 's/, $//')

## Ánh xạ trang ảnh -> câu

| Ảnh | Nội dung |
|-----|----------|

## Chỗ chưa chắc chắn (đã đánh dấu \\kiemtra{} trong .tex)

## Hình vẽ
<!-- vẽ lại TikZ / cắt từ ảnh (hinh/...) -->

## Lịch sử biên dịch
EOF
fi

echo "Sẵn sàng: Temp/$TEN  ($i trang ảnh)"
