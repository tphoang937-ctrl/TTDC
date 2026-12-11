# Hướng dẫn chạy hàng loạt (dành cho agent)

Dự án: /Users/hqthai/Documents/TTDC — phục dựng (LaTeX hoá) đề thi cũ từ ảnh chụp.

## Việc cần làm
1. Đọc /Users/hqthai/Documents/TTDC/.claude/skills/latex-hoa/SKILL.md (bỏ phần frontmatter), README.md và templates/dethi.sty. Làm đúng quy trình trong đó.
2. Lấy danh sách đề: mảng JSON /Users/hqthai/Documents/TTDC/Temp/danhsach.json, mỗi phần tử có "ten", "mon", "nhan", "anh" (đường dẫn ảnh theo thứ tự trang).
   Xem các phần tử được giao: `python3 -I -c "import json;d=json.load(open('/Users/hqthai/Documents/TTDC/Temp/danhsach.json'));print(json.dumps(d[A:B+1],ensure_ascii=False,indent=1))"` (A, B là chỉ số được giao).
3. **Bỏ qua** đề nào đã có sẵn `Output/<ten>/<ten>.pdf` hoặc `Temp/<ten>/ghichu.md` (đã làm rồi).
4. Với MỖI đề còn lại, lần lượt:
   - `cd /Users/hqthai/Documents/TTDC && scripts/moi.sh <ten> "<anh1>" "<anh2>" ...` (đường dẫn để trong ngoặc kép).
   - Read từng `Temp/<ten>/anh/trang_XX.jpg`. Ảnh xoay/ngược → `scripts/xoay.sh`. Ảnh không phải đề thi (trang sách, ảnh rỗng) hoặc không đọc nổi → ghi lý do vào ghichu.md, báo BỎ QUA, KHÔNG bịa nội dung.
   - Gõ lại toàn bộ đề vào `Temp/<ten>/<ten>.tex`: trung thực từng chữ, từng số, kể cả lỗi chính tả của bản gốc; bố cục sát bản gốc.
   - `scripts/build.sh <ten>`; sửa lỗi biên dịch nếu có.
   - **Mở preview `Temp/<ten>/preview/trang-*.png` của TỪNG đề**, so từng câu/từng số/từng ô bảng với ảnh gốc, sửa chỗ lệch, build lại. Build không lỗi chưa tính là đã soát.
   - Ghi vào `Temp/<ten>/ghichu.md`: ánh xạ ảnh→câu, lỗi đã sửa, chỗ chưa chắc.

## Quy tắc bắt buộc
- Nhãn `\phucdung` (ĐỀ PHỤC DỰNG) ở tiêu đề; KHÔNG ghi "ĐỀ CHÍNH THỨC" kể cả khi bản gốc có.
- Không chép chữ viết tay (họ tên, MSSV, đáp án/lời giải sinh viên, gạch chân, khoanh tròn, điểm số). Dòng họ tên/MSSV để chấm trống. Không tự giải, không thêm đáp án.
- Chỗ mờ/không chắc: bọc `\kiemtra{..}` chỉ quanh cụm NGẮN (1–3 từ), KHÔNG bọc cả câu (hộp không xuống dòng, sẽ tràn lề). Liệt kê trong ghichu.md.
- Macro có sẵn: `\tieude`, `\tieudetudo`, `\gachtieude` (đã tự kết thúc dòng bằng `\\[2pt]`, KHÔNG thêm `\\` ngay sau), `\khoisv{HK}{Năm học}{Trình độ}{Hình thức}` (khối Học kỳ/Năm học/Họ tên SV/MSSV + kẻ ngang), `\chantrang`, `\hetsao`, `\hetde`, `\hetdeco` (dòng "❧ Hết ❧" khi bản gốc có hoa văn hai bên chữ Hết; KHÔNG thay bằng dấu ~; đề đã dùng `\usepackage{pifont}` riêng thì bỏ dòng đó), `\begin{spss}`, `\choice`, `\dungsai`, `\begin{ynho}`. Kiểu "Hết"/chân trang không khớp bản gốc → tự dựng trong file .tex của đề (không sửa macro cũ). Đề gốc không có số trang → thêm `\pagestyle{empty}` hoặc `\chantrang` đúng kiểu gốc.
- Hình vẽ: vẽ lại bằng TikZ nếu đơn giản; phức tạp thì cắt từ ảnh bằng `scripts/catanh.sh`.
- Được thêm macro MỚI vào templates/dethi.sty (chỉ thêm, không đổi hành vi macro cũ vì nhiều agent dùng chung). Không sửa SKILL.md/README.md.
- File tạm (nếu cần) đặt trong thư mục scratchpad riêng có tên chứa `<ten>` của đề, KHÔNG dùng tên chung như gen.py (các agent chạy song song sẽ ghi đè nhau).
- Không chạy git. Không đụng tới đề ngoài các chỉ số được giao.

## Báo cáo cuối (rất ngắn)
Mỗi đề đúng 1 dòng: `<ten> | số trang PDF | OK/BỎ QUA | số \kiemtra | ghi chú ≤12 từ`.
Cuối cùng tối đa 2 dòng về lỗi/thiếu sót của dethi.sty hoặc quy trình (chỉ nếu có).

## Lưu ý kỹ thuật bổ sung
- `scripts/catanh.sh` cắt theo pixel lưu thật, KHÔNG theo thẻ xoay EXIF; `scripts/xoay.sh` giữ nguyên thẻ EXIF. Ảnh hiển thị xoay (ngang/ngược) thì kiểm tra kích thước thật bằng `sips -g pixelWidth -g pixelHeight -g orientation <ảnh>` trước khi cắt, và đọc lại ảnh cắt để chắc đúng hướng.
- Sau khi sửa nhãn/tiêu đề rồi build lại, PHẢI mở lại preview (lỗi hay gặp: `\phucdung` hiện thành chữ "phucdung" do thiếu dấu `\`).
