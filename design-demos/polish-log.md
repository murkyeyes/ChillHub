# Kiểm tra bản nháp

## Vòng đầu

- Đã kiểm tra state/DOM bản A bằng Chrome DevTools tại 390×844; 9 kiểm tra logic đạt, chi tiết trong MOCKTEST.md.
- Chưa có ảnh thực/audio/URL bài gốc có nguồn hợp lệ: hiển thị nhãn mẫu và không gắn nguồn thật cho tin bịa.
- Hook/skill không chứng minh nghiệm thu; không tự tạo phê duyệt thiết kế.
- Công cụ screenshot từ chối ghi vào đường dẫn dự án do workspace roots của plugin không khớp; đã nhận và xem ảnh inline: A/B ở Trang chủ, C ở Cài đặt. Nội dung đọc được, điều hướng cố định ở đáy, phần cuộn nằm trên thanh tab.
- Phát hiện nhãn icon chung chung và màu tab tím nhạt trên nền sáng: bổ sung tên truy cập cụ thể cho player/thêm bài và đổi chữ tab đang chọn sang tím đậm trên nền sáng. Sửa toggle theme bản B để chuyển được sang tối. Chưa tái kiểm tra trực quan toàn bộ 12 màn.
- `design_lint.py check` bỏ qua do thiếu Python Playwright; không ghi nhận lint này là PASS.
