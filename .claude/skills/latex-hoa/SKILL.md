---
name: latex-hoa
description: LaTeX hoá đề thi cũ từ ảnh chụp. Dùng khi người dùng đưa ảnh chụp / scan / PDF một đề thi, bài kiểm tra, đề cương và muốn tái tạo lại bằng LaTeX (gõ lại đề, số hoá đề, lưu trữ đề). Đối số: <ten> và/hoặc đường dẫn ảnh.
---

# LaTeX hoá đề thi từ ảnh

Pipeline: **ảnh (Input/<ten>/ hoặc đường dẫn người dùng đưa)** → **Temp/<ten>/** (toàn bộ quá trình) → **Output/<ten>/** (đề hoàn chỉnh).

```
Temp/<ten>/
  anh/trang_XX.jpg   ảnh đã chuẩn hoá (đọc từ đây)
  <ten>.tex          mã LaTeX của đề
  hinh/              hình cắt từ ảnh (khi không vẽ lại được bằng TikZ)
  build/             aux, log, pdf trung gian
  preview/           PNG của PDF đã dựng, để so với ảnh gốc
  ghichu.md          nhật ký: ánh xạ trang → câu, chỗ chưa chắc, lịch sử build
Output/<ten>/        <ten>.pdf, <ten>.tex, dethi.sty, hinh/, (<ten>_loigiai.pdf)
```

## Các bước

1. **Đặt tên** `<ten>`: không dấu, không khoảng trắng, dạng `Mon_Lop_KiThi_NamHoc[_MaDe]`
   (vd `Toan12_HK1_2023-2024_MD101`). Nếu người dùng chưa đặt, tự đề xuất từ nội dung ảnh.
2. **Khởi tạo**: `scripts/moi.sh <ten>` (lấy ảnh trong `Input/<ten>/`) hoặc
   `scripts/moi.sh <ten> /duong/dan/anh1.jpg anh2.heic ...`. Hỗ trợ JPG/PNG/HEIC/WEBP/TIFF/PDF.
3. **Đọc ảnh**: dùng Read trên từng `Temp/<ten>/anh/trang_XX.jpg`, theo thứ tự.
   Ảnh bị xoay/ngược → `scripts/xoay.sh <ten> trang_XX.jpg 90|180|270` rồi đọc lại.
   Ghi bảng ánh xạ trang → câu vào `ghichu.md`.
4. **Gõ lại** vào `Temp/<ten>/<ten>.tex` (đã có sẵn khung từ `templates/de.tex`), dùng macro của `dethi.sty`:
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
6. **Biên dịch**: `scripts/build.sh <ten>` (thêm `--loigiai` nếu đề có đáp án/lời giải).
   Lỗi → đọc trích log in ra, sửa, build lại.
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
