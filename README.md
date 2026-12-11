# TTDC — Chuyển đề thi cũ (ảnh chụp) sang LaTeX

```
Input/<ten>/       ảnh chụp đề gốc (JPG, PNG, HEIC, PDF scan...) hoặc tài liệu (DOCX, XLSX, PPTX)
Temp/<ten>/        quá trình: ảnh chuẩn hoá, nguon.md (nháp), <ten>.md (Markdown chuẩn), <ten>.tex, hình cắt, log build, ảnh xem trước, ghichu.md
Output/<ten>/      kết quả: <ten>.pdf, <ten>.tex, <ten>.md (nếu có), dethi.sty, hinh/, <ten>_loigiai.pdf (nếu có)
templates/         dethi.sty, de.tex, de.md, md2tex.lua, pandoc_dethi.tex, pandoc_tailieu.tex
scripts/           cai_markitdown.sh, moi.sh, trichxuat.sh, md2tex.sh, build.sh, catanh.sh, xoay.sh
```

## Cách dùng (với Claude Code)

1. Chép ảnh vào `Input/<ten>/`, ví dụ `Input/Toan12_HK1_2023/IMG_01.jpg ...`
   (hoặc kéo thả ảnh thẳng vào khung chat).
2. Nhắn: **"LaTeX hoá đề Toan12_HK1_2023"** (hoặc `/latex-hoa Toan12_HK1_2023`).
3. Claude sẽ: chuẩn hoá ảnh + trích xuất nháp (`nguon.md`) → Markdown hoá chuẩn (`<ten>.md`) → dựng LaTeX (`md2tex.sh`) & biên dịch → so bản dựng với ảnh gốc → báo các chỗ cần soát (tô vàng trong PDF).

## Chạy tay

```bash
scripts/cai_markitdown.sh                               # cài MarkItDown + markitdown-ocr từ GitHub vào .venv/
scripts/moi.sh   Toan12_HK1_2023                       # tạo Temp/Toan12_HK1_2023 + nguon.md + <ten>.md
scripts/trichxuat.sh Toan12_HK1_2023                    # trích xuất lại nguon.md (MarkItDown / Tesseract / --llm-model)
scripts/md2tex.sh Toan12_HK1_2023                       # dựng <ten>.tex từ <ten>.md (Pandoc + md2tex.lua)
scripts/build.sh Toan12_HK1_2023 [--from-md] [--loigiai]  # biên dịch -> Output/ (--from-md tự chạy md2tex.sh)
scripts/catanh.sh Toan12_HK1_2023 trang_02.jpg 120 800 900 600 hinh_cau5   # cắt hình
scripts/xoay.sh  Toan12_HK1_2023 trang_01.jpg 90                           # xoay ảnh
```

## Macro chính (`templates/dethi.sty`)

| Macro | Ý nghĩa |
|---|---|
| `\tieude{Sở}{Trường/\chinhthuc}{Kì thi}{Môn}{Thời gian}` | Tiêu đề 2 cột |
| `\made{101}`, `\hoten` | Mã đề, dòng họ tên/SBD |
| `\phan{PHẦN I.}{...}`, `\datlaicau` | Phần đề, đánh số lại câu |
| `\cau`, `\cau[1 điểm]` | Câu hỏi |
| `\choice{A}{B}{C}{D}` | Trắc nghiệm, tự xếp 1/2/4 cột |
| `\dungsai{a}{b}{c}{d}` | Đúng/Sai |
| `\traloi{..}` | Đáp số trả lời ngắn |
| `\dung` | Đánh dấu phương án/mệnh đề đúng |
| `\begin{loigiai}..\end{loigiai}` | Lời giải (chỉ hiện khi `--loigiai`) |
| `\kiemtra{..}` | Tô vàng chỗ đọc ảnh chưa chắc |
| `\hetde`, `\hetsao` | Dòng "HẾT" / "⋆⋆⋆ Hết ⋆⋆⋆" |
| `\phucdung` | Hộp "ĐỀ PHỤC DỰNG" (bắt buộc trên mọi đề tái tạo; `\chinhthuc` cũng in nhãn này) |
| `\tieudetudo[0.4]{trái}{phải}`, `\gachtieude` | Tiêu đề 2 cột tự do |
| `\chantrang{Cán bộ coi thi ...}` | Chân trang: chữ bên trái, "Trang x/y" bên phải, có kẻ ngang |
| `\begin{spss}{Tiêu đề}..\end{spss}`, `\spssnote{..}` | Bảng kết quả kiểu SPSS (Arial, không ngắt trang) |
| `\usepackage[lmodern]{dethi}` | Dùng font Latin Modern khi đề gốc soạn bằng LaTeX |
