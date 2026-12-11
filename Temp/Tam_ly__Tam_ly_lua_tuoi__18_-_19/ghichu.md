# Tam_ly__Tam_ly_lua_tuoi__18_-_19

## Ánh xạ ảnh -> đề
- trang_01.jpg -> toàn bộ đề (1 trang). Ảnh gốc 1 tờ, không có tài liệu/sách giáo khoa đính kèm.

## Xử lý ảnh / nhãn
- ảnh gốc bị xoay ngược (xoay 90 rồi 180 độ). Gốc ghi 'ĐỀ THI CHÍNH THỨC' -> thêm \phucdung phía trên, giữ dòng chữ gốc.

## Chỗ chưa chắc / ghi chú
- Chữ 'HẾT' cuối đề bị mờ/nhòe, chỉ thấy 'ẾT' -> \kiemtra{HẾT} (1 chỗ).
- Ở 'sở thích, tính tình' ảnh có một chấm nhỏ sau dấu phẩy, coi là vết bẩn, không chép.
- Gốc không có số trang -> \pagestyle{empty}.

## Soát lại
- Đã mở preview sau lần build cuối và so từng câu với ảnh. Nhãn \phucdung hiển thị đúng 'ĐỀ PHỤC DỰNG'.
- Lỗi đã sửa: ulem nạp trùng gây lỗi build (bỏ); hạ tầng \hang/\chanct tự định nghĩa trong .tex.
