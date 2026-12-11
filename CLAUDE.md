# TTDC — LaTeX hoá đề thi cũ

Mục đích: tái tạo đề thi/bài kiểm tra cũ từ ảnh chụp thành LaTeX + PDF để lưu trữ.

- Khi người dùng đưa ảnh đề (hoặc nhắc tới thư mục trong `Input/`), làm theo skill `latex-hoa`
  (`.claude/skills/latex-hoa/SKILL.md`).
- Mọi file trung gian của một đề nằm trong `Temp/<ten>/`; kết quả cuối ở `Output/<ten>/`.
- Engine: XeLaTeX (TinyTeX ở `~/Library/TinyTeX`), font Times New Roman, gói định dạng `templates/dethi.sty`.
  Thiếu gói LaTeX → `tlmgr install <goi>`.
- Không có ImageMagick/Pillow: xử lý ảnh bằng `sips` (macOS) và `pdftoppm` (poppler).
- Thêm macro dùng chung → sửa `templates/dethi.sty` (không định nghĩa lại trong từng đề).
