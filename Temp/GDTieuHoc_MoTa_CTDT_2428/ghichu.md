# Nhật ký LaTeX hoá: GDTieuHoc_MoTa_CTDT_2428

- Ngày tạo: 2026-12-11
- Nguồn gốc: `Input/GDTieuHoc_MoTa_CTDT_2428.pdf` (80 trang scan ảnh JPEG 1600×2263, không có text layer)
- Trích xuất nháp qua pipeline MarkItDown:
  - Backend: `markitdown-ocr-tesseract` (`vie+eng`, 80 trang) -> `nguon.md`, `nguon_meta.json`
  - Trang trống phát hiện tự động: trang PDF 2, 4 (`trang_02.jpg`, `trang_04.jpg`)

## Ánh xạ trang ảnh -> nội dung

| Ảnh PDF | Trang in gốc | Nội dung | Phân đoạn |
|---|---|---|---|
| `trang_01.jpg` | Bìa | Trang bìa: Mô tả Chương trình đào tạo ngành Giáo dục Tiểu học | `khung_dau.tex` |
| `trang_02.jpg` | Trống | Mặt sau trang bìa (trang trắng) | — |
| `trang_03.jpg` | 2 | Mục lục (19 mục) | `khung_dau.tex` |
| `trang_04.jpg` | Trống | Mặt sau Mục lục (trang trắng) | — |
| `trang_05.jpg`–`trang_13.jpg` | 3–11 | Mục 1–6 (Giới thiệu, Thông tin chung + Bảng 1, Triết lý + Bảng 2, Tầm nhìn/Sứ mạng, Mục tiêu POs, Chuẩn đầu ra PLOs + Bảng 3) | `muc/phan_01.tex` |
| `trang_13.jpg`–`trang_27.jpg` | 11–25 | Mục 7–10 (Cơ hội việc làm, Chuẩn đầu vào/tốt nghiệp, Chiến lược dạy học + Bảng 4, Phương pháp/tiêu chí đánh giá + Bảng 5 + Rubric 1–7) | `muc/phan_02.tex` |
| `trang_27.jpg`–`trang_29.jpg` | 25–27 | Mục 11–12 (Hệ thống tính điểm + Bảng 6, Khối lượng học tập & Cấu trúc CTĐT + Bảng 7, Bảng 8) | `muc/phan_03.tex` |
| `trang_29.jpg`–`trang_36.jpg` | 27–34 | Mục 13–14 (Bảng 9 danh sách 87 học phần, Bảng 10 ma trận 87 học phần × 11 PLOs) | `muc/phan_04.tex` |
| `trang_36.jpg`–`trang_43.jpg` | 34–41 | Mục 15–16 (Bảng 11 kế hoạch dạy học 87 học phần, Bảng đội ngũ giảng viên 14 cột / 23 người) | `muc/phan_05.tex` |
| `trang_43.jpg`–`trang_53.jpg` | 41–51 | Mục 17–18 (17.1 Cơ sở vật chất 9 hàng, 17.2 Học liệu 92 giáo trình, Mục 18 Danh mục 19 học phần thay thế) | `muc/phan_06.tex` |
| `trang_53.jpg`–`trang_67.jpg` | 51–65 | Mục 19 Phần 1 (Mô tả học phần 1..45) | `muc/phan_07.tex` |
| `trang_68.jpg`–`trang_80.jpg` | 66–78 | Mục 19 Phần 2 (Mô tả học phần 46..87 + khối ký duyệt cuối) | `muc/phan_08.tex` |

## Chỗ chưa chắc chắn (đã đánh dấu \kiemtra{} trong .tex)

- `muc/phan_01.tex` (Bảng 1, hàng 10 — `Ban hành`, ảnh `trang_06.jpg`): số quyết định và ngày tháng được điền viết tay đè lên dấu chấm mẫu: `\kiemtra{1842}/QĐ-ĐHSG ngày \kiemtra{12} tháng \kiemtra{8} năm 2024`.

## Lưu ý trung thực với bản gốc

- Giữ nguyên các điểm đặc thù của bản in gốc (không tự ý sửa): `PL 4.3`–`PL 4.5`, `PL 10.3`, `(Pear Learning)`, `(Work Assigment)`, `(Teamwork Assesment)`, `Tô chức nhóm (30%)` ở Rubric 7, `những chưa rõ ràng` ở Rubric 2, dấu chấm `61.6` ở Bảng 8, các mã học phần gốc ở Bảng 11 (`815402`, `863598`, tổng `105/175`) so với Mục 19 (`815057`, `863014`), tên tác giả biến thể trong Bảng 17.2 (`Trần Diễn Hiển` / `Trần Diêu Hiển` / `Trần Diên Hiển`), và một số lỗi đánh máy nhỏ trong mô tả học phần Mục 19 (`HP 22, 24, 30, 33, 60`).

## Hình vẽ

- Trang bìa: khung viền đôi vẽ bằng TikZ (`khung_dau.tex`).
- Không có ảnh cắt từ bản gốc.

## Soát lại

- **Vòng 1 (sau lần build đầu 64 trang)**:
  - Sửa lỗi `\\` trong `\textbf{...}` (`phan_02.tex`) và `m{\dimexpr...}` (`phan_03.tex`) thành `\newline` và `M{10.48cm}`.
  - Sửa lỗi 41 hàng trong bảng 17.2 Học liệu (`phan_06.tex`) dùng `\\` bên trong ô bảng làm tách hàng trôi sang cột STT -> chuyển sang `\newline`.
  - Căn giữa tiêu đề `MỤC LỤC` và thêm dấu chấm sau số mục (`1.`, `2.`, ...) trong `khung_dau.tex`.
  - Nới rộng cột `Mã học phần` ở Bảng 10 (`phan_04.tex`) và cột `Số tín chỉ` ở Bảng 11 (`phan_05.tex`).
- **Vòng 2 (rà soát trực quan toàn bộ 60 trang preview của 4 tổ đối chiếu ảnh gốc)**:
  - Bổ sung cụm `; ký hiệu` bị thiếu ở `Rubric 2`, Mức D, cột `Trình bày thuyết minh (15%)` (`phan_02.tex`).
  - Xử lý triệt để header lặp thừa phía trên `Rubric 6` và các tiêu đề mồ côi (`Mục 2`, `Rubric 2/4/5/6/7`, `Bảng 8`, dòng nhóm Bảng 4 & Bảng 9, toàn bộ 87 tiêu đề học phần Mục 19) bằng `\needspace`, `\nobreak` và `\\*`.
  - Ngắt 2 dòng `105/175` ở Bảng 11 (`phan_05.tex`) bằng `\makecell` để không chạm vách cột; thêm `\allowbreak` sau `On-going/` ở `phan_02.tex`.
- **Kiểm tra sau sửa**: biên dịch chốt ra **61 trang PDF** sạch đẹp (`Output/GDTieuHoc_MoTa_CTDT_2428/GDTieuHoc_MoTa_CTDT_2428.pdf`), đã mở xem lại các trang preview trọng tâm (`trang-02`, `04`, `16`, `19`, `20`, `21`, `22`, `30`, `31`, `52`, `56`, `61`) xác nhận khớp và không còn lỗi trình bày.

## Lịch sử biên dịch
- 2026-12-11: Build lần 1 -> 64 trang (`build.sh` exit 0), phát hiện lỗi bảng 17.2 và tiêu đề Mục lục qua preview.
- 2026-12-11: Build lần 2 -> 60 trang (`build.sh` exit 0), soát trực quan toàn bộ 60 trang preview.
- 2026-12-11: Build lần 3 (chốt) -> 61 trang (`build.sh` exit 0), xác minh đầu ra hoàn tất.
