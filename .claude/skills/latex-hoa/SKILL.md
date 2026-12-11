---
name: latex-hoa
description: LaTeX hoá đề thi cũ từ ảnh chụp. Dùng khi người dùng đưa ảnh chụp / scan / PDF một đề thi, bài kiểm tra, đề cương và muốn tái tạo lại bằng LaTeX (gõ lại đề, số hoá đề, lưu trữ đề). Đối số: <ten> và/hoặc đường dẫn ảnh.
---

# LaTeX hoá đề thi từ ảnh

Pipeline 3 giai đoạn: **nguồn (`Input/<ten>/`)** → **Markdown hoá chuẩn (`Temp/<ten>/<ten>.md`)** → **LaTeX (`Temp/<ten>/<ten>.tex`)** → **PDF hoàn chỉnh (`Output/<ten>/`)**.

```
Temp/<ten>/
  anh/trang_XX.jpg   ảnh đã chuẩn hoá (đọc từ đây)
  nguon.md           bản nháp Markdown do MarkItDown / markitdown-ocr (Tesseract/LLM) trích xuất
  nguon_meta.json    thống kê số trang, backend trích xuất, danh sách trang trống
  <ten>.md           bản Markdown chuẩn đã soát từ ảnh gốc (khung từ templates/de.md)
  <ten>.tex          mã LaTeX (sinh từ <ten>.md qua scripts/md2tex.sh hoặc chỉnh trực tiếp)
  hinh/              hình cắt từ ảnh (khi không vẽ lại được bằng TikZ)
  build/             aux, log, pdf trung gian
  preview/           PNG của PDF đã dựng, để so với ảnh gốc
  ghichu.md          nhật ký: ánh xạ trang → câu, chỗ chưa chắc, lịch sử build
Output/<ten>/        <ten>.pdf, <ten>.tex, (<ten>.md), dethi.sty, hinh/, (<ten>_loigiai.pdf)
```

## Các bước

1. **Đặt tên** `<ten>`: không dấu, không khoảng trắng, dạng `Mon_Lop_KiThi_NamHoc[_MaDe]`
   (vd `Toan12_HK1_2023-2024_MD101`). Nếu người dùng chưa đặt, tự đề xuất từ nội dung ảnh.
2. **Khởi tạo & Trích xuất nháp**: `scripts/moi.sh <ten>` (lấy ảnh/tài liệu trong `Input/<ten>/`) hoặc
   `scripts/moi.sh <ten> /duong/dan/anh1.jpg anh2.heic ...`. Hỗ trợ JPG/PNG/HEIC/WEBP/TIFF/PDF/DOCX/XLSX/PPTX.
   Script tự gọi `scripts/trichxuat.sh` (dùng MarkItDown từ `tools/markitdown` + `markitdown-ocr` / Tesseract offline) để tạo `Temp/<ten>/nguon.md` và `nguon_meta.json`.
   **Quy tắc bắt buộc**: `nguon.md` chỉ là bản nháp hỗ trợ tăng tốc đọc/tìm kiếm; với PDF scan/ảnh chụp, vẫn BẮT BUỘC mở đối chiếu trực tiếp từng `Temp/<ten>/anh/trang_XX.jpg` để chuẩn hoá dấu tiếng Việt, số liệu, cấu trúc bảng và công thức.
3. **Đọc ảnh**: dùng Read trên từng `Temp/<ten>/anh/trang_XX.jpg`, theo thứ tự (kết hợp `nguon.md`).
   Ảnh bị xoay/ngược → `scripts/xoay.sh <ten> trang_XX.jpg 90|180|270` rồi đọc lại.
   Ghi bảng ánh xạ trang → câu vào `ghichu.md`.
4. **Markdown hoá chuẩn (`Temp/<ten>/<ten>.md`) → Dựng LaTeX (`scripts/md2tex.sh <ten>`)**:
   - Trước khi đụng vào LaTeX, soát và chuẩn hoá toàn bộ chữ, số liệu, công thức, cấu trúc bảng từ ảnh gốc + `nguon.md` vào `Temp/<ten>/<ten>.md` (khung từ `templates/de.md`). Việc này tách hẳn khâu đọc-soát nội dung khỏi cú pháp LaTeX.
   - YAML frontmatter chọn mẫu: `loai: dethi` (dùng `templates/pandoc_dethi.tex`, luôn có `\phucdung`) hoặc `loai: tailieu` (tài liệu dài/CTĐT/đề cương, dùng `templates/pandoc_tailieu.tex` với bìa TikZ & mục lục tự động).
   - Cú pháp Markdown mở rộng (`templates/md2tex.lua`):
     - `[cụm mờ]{.kiemtra}` → `\kiemtra{cụm mờ}` (chỉ bọc cụm 1–3 từ); `[đáp số]{.traloi}` → `\traloi{đáp số}`
     - `::: {.phan title="PHẦN I." reset="true"} ... :::` → `\phan{PHẦN I.}{...}` + `\datlaicau`
     - `::: {.cau diem="1,0 điểm"} ... :::` → `\cau[1,0 điểm] ...`
     - `::: {.choice}` (hoặc `.choiceI`, `.choiceII`, `.choiceIV`) với 4 mục `- ...` (mục đúng bắt đầu bằng `- [x] ` hoặc có `[...]{.dung}`) → `\choice{A}{B}{C}{D}`
     - `::: {.dungsai}` với 4 mệnh đề `- ...` (`- [x] ` là đúng) → `\dungsai{a}{b}{c}{d}`
     - `::: {.loigiai} ... :::` → `\begin{loigiai}..\end{loigiai}`
     - `::: {.spss title="Tiêu đề" note="a. ..."} ... :::` → `\begin{spss}{Tiêu đề}...\spssnote{...}\end{spss}`
     - Khối vẽ TikZ hoặc bảng siêu phức tạp (14 cột) đặt trong khối raw ```` ```{=latex} ... ``` ```` để đi thẳng sang `.tex`.
   - Chạy `scripts/md2tex.sh <ten>` để sinh `Temp/<ten>/<ten>.tex` (hoặc truyền `--from-md` khi gọi `scripts/build.sh`). Khi cần tinh chỉnh trình bày đặc thù sau đó, chỉnh tiếp `<ten>.tex` (khi chạy `build.sh` không có `--from-md`, `<ten>.tex` không bị ghi đè).
   - Các quy tắc định dạng LaTeX chi tiết khi dùng trực tiếp `dethi.sty` (`templates/de.tex`):
   - **Nhãn bắt buộc**: đề tái tạo luôn có hộp `\phucdung` ("ĐỀ PHỤC DỰNG") ở cột trái tiêu đề,
     không bao giờ ghi "ĐỀ CHÍNH THỨC" (kể cả khi bản gốc có — thay bằng `\phucdung`).
   - Tiêu đề: `\tieude{Sở/Trường}{\phucdung}{Kì thi}{Môn}{Thời gian}`, `\made{..}`, `\hoten`.
     Bản gốc bố cục khác → `\tieudetudo[tỉ lệ]{cột trái}{cột phải}` (dùng `\gachtieude` cho gạch ngắn),
     rồi tự dựng các dòng Học kỳ / Năm học / Họ tên bằng minipage cho giống bản gốc.
   - Khối "Học kỳ / Năm học / Trình độ / Hình thức / Họ tên SV / MSSV + kẻ ngang": `\khoisv{HK}{Năm học}{Trình độ}{Hình thức}`.
   - Scratchpad dùng chung giữa các agent: mọi file tạm phải đặt tên có `<ten>` của đề (vd `gen_<ten>.py`) để khỏi bị ghi đè.
   - `\kiemtra{..}` là hộp không xuống dòng: chỉ bọc cụm ngắn (1–3 từ), không bọc cả câu.
   - `\gachtieude` đã tự kết thúc dòng (`\\[2pt]`): không thêm `\\` ngay sau nó, nếu không lỗi "no line here to end".
   - Dòng kết đề theo đúng bản gốc ("Hết", "--- Hết ---", "***Hết***"...): tự dựng bằng `\centerline{..}` nếu `\hetsao`/`\hetde` không khớp.
   - Chân trang kiểu "Cán bộ coi thi... — Trang x/y": `\chantrang{nội dung trái}`. Kết thúc "⋆⋆⋆ Hết ⋆⋆⋆": `\hetsao`.
   - Font: đề gốc trông như soạn bằng LaTeX (Computer Modern) → `\usepackage[lmodern]{dethi}`; còn lại để Times.
   - Bảng kết quả SPSS/Excel: `\begin{spss}{Tiêu đề}` + tabular/tabularx (cột `C`/`R`/`L`), tiêu đề nhiều dòng
     bằng `\thead{..\\..}`, gộp ô bằng `\multicolumn`/`\multirow`, kẻ ngang `\cmidrule` đúng như bản gốc,
     chú thích `\spssnote{a. ...}`. Dựng lại **đúng cấu trúc** bảng gốc (header nhiều tầng, nhãn hàng
     nhóm, vị trí từng ô), không tự gộp hay tách bảng. Khối spss không bị ngắt trang.
   - Kí hiệu ý a/b/c theo bản gốc: `\begin{ynho}[label=\textbf{\alph*.}]` cho "a.", mặc định là "a)".
     Ý in nghiêng trong bản gốc thì cũng in nghiêng.
   - Không chép thông tin cá nhân viết tay (họ tên, MSSV, SBD của thí sinh) — để dòng chấm trống.
   - Phần: `\phan{PHẦN I.}{lời dẫn}`; đánh số lại câu: `\datlaicau`.
   - Câu: `\cau` hoặc `\cau[1,0 điểm]`. Ý nhỏ tự luận: `\begin{ynho}\item ...\end{ynho}`.
   - Trắc nghiệm: `\choice{A}{B}{C}{D}` (tự xếp 1/2/4 cột; ép bằng `\choiceI/\choiceII/\choiceIV`).
   - Đúng/Sai: `\dungsai{a}{b}{c}{d}`. Trả lời ngắn: `\traloi{đáp số}`.
   - Nếu ảnh có đáp án/đánh dấu đáp án: thêm `\dung` trước phương án đúng; lời giải trong `\begin{loigiai}..\end{loigiai}`.
   - Hình: ưu tiên vẽ lại bằng TikZ / `tkz-euclide` (hình học) / `tkz-tab` (bảng biến thiên) / `pgfplots` (đồ thị).
     Hình phức tạp (ảnh thật, mạch điện rối, bản đồ) → cắt từ ảnh:
     `scripts/catanh.sh <ten> trang_XX.jpg x y rong cao ten_hinh` rồi `\includegraphics[width=..]{ten_hinh}`.
     Ước lượng toạ độ pixel từ ảnh (ảnh tối đa 2400px cạnh dài); kiểm tra lại bằng Read ảnh cắt.
   - Hoá: `\ce{...}`, `\chemfig{...}`; Lý: `\SI{9,8}{m/s^2}`; vectơ `\vv{AB}`.
5. **Trung thực với bản gốc**: giữ nguyên lời văn, số liệu, thứ tự câu, kí hiệu, kể cả lỗi chính tả của đề
   (có thể ghi chú lỗi trong `ghichu.md`). Không tự giải, không tự thêm đáp án nếu ảnh không có.
   Chỗ mờ/không đọc chắc → viết phương án hợp lý nhất bọc trong `\kiemtra{...}` (tô vàng) và liệt kê trong `ghichu.md`.
6. **Biên dịch**: `scripts/build.sh <ten> --from-md` (thêm `--loigiai` nếu đề có đáp án/lời giải; bỏ `--from-md` nếu đã chỉnh tay trực tiếp `<ten>.tex`).
   Lỗi → đọc trích log in ra, sửa (ở `<ten>.md` nếu lỗi nội dung/cấu trúc, hoặc `<ten>.tex` nếu tinh chỉnh layout), build lại.
7. **Soát lại** (bắt buộc, ít nhất 1 vòng, **mở preview của TỪNG đề, không bỏ đề nào**; chỉ build không lỗi chưa tính là đã soát;
   sau vòng soát phải sửa mọi chỗ lệch tìm được rồi build lại): Read các `Temp/<ten>/preview/trang-*.png` và so **từng câu, từng ô bảng**
   với ảnh gốc:
   - Chữ: đọc lại từng câu dẫn với ảnh — không bỏ/thêm/đảo cụm từ, không sai chính tả do đọc nhầm.
   - Số: so từng con số (dấu chấm thập phân kiểu SPSS ".640", chữ số dễ nhầm 0/8, 3/5, 4/9).
   - Bảng: số cột, header nhiều tầng, giá trị nằm đúng hàng (ảnh nghiêng dễ làm lệch hàng).
   - Bố cục: tiêu đề, chân trang, tiêu đề bảng không bị tách khỏi bảng, không tràn lề.
   Ghi các lỗi đã sửa vào `ghichu.md` (mục "Soát lại"). Sửa và build lại đến khi khớp.
8. **Báo cáo** ngắn cho người dùng: số câu, đường dẫn `Output/<ten>/<ten>.pdf`, danh sách chỗ `\kiemtra` cần soát.

## Nhiều đề một lúc
Mỗi đề một `<ten>` riêng. Có thể giao mỗi đề cho một subagent, mỗi subagent làm đủ các bước trên với `<ten>` của nó.
