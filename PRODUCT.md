# ChillHub

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

Người dùng ban đầu xác nhận prototype HTML và mocktest, sau đó yêu cầu ngày 2026-11-19: “thực hiện nguyên cái app bằng flutter”. Mã Flutter Android ở gốc; prototype HTML cũ vẫn được giữ. Provider/ChangeNotifier, SQLite/sqflite, just_audio, just_audio_background và YouTube IFrame. Android tối thiểu API 29. SDK tải về là Flutter 3.50.0; Dart bị Windows Device Guard chặn nên chưa resolve dependency hoặc sinh lockfile.

## Sản phẩm

Nguồn: `ChillHub_Dac_ta_va_Y_tuong_v1.0.docx`, phiên bản 1.0. Sinh viên/người trẻ nghỉ 10–20 phút; xem video YouTube, nghe audio riêng và đọc tóm tắt RSS trong một ứng dụng. Chọn Thư giãn, Tập trung hoặc Năng động; lưu thư viện và lịch sử cục bộ. Không yêu cầu đăng nhập.

## Phạm vi bắt buộc

FR01–FR14, FR16–FR22; FR15 hẹn giờ là nên có. Điều hướng Trang chủ, Video, Nhạc, Tin tức, Thư viện; cài đặt qua header. Chỉ một nguồn media có tiếng; mở video dừng audio; không tự phát lại. Khôi phục nhạc ở trạng thái tạm dừng. Playlist chỉ nhận audio, không trùng, tên trim 1–50 ký tự.

## Giới hạn

Không upload, mạng xã hội, thanh toán, tải/chuyển đổi YouTube thành audio hoặc AI trong MVP. Offline chỉ audio đóng gói và nội dung đã lưu. Android 10+ cần kiểm tra tích hợp thực tế. NFR: 360dp không tràn ngang, vùng chạm 48dp, chữ tăng 130%.

## Thẩm quyền thiết kế

Mục 12 đặc tả: nền tối #111827, surface #1F2937, chữ #F9FAFB; nền sáng #F8FAFC, surface trắng, chữ #111827; nhấn #A78BFA với chữ tối. Roboto hoặc font hệ thống hỗ trợ tiếng Việt. Chưa có logo hoặc hình/audio cấp phép được cung cấp. Không bịa nguồn hoặc liên kết tin thật.

## Trạng thái hiện tại

Đã viết mã Flutter cho phạm vi MVP, ba feed RSS, 12 audio gốc và 12 video có metadata đã kiểm tra. Dùng prototype A và hệ màu đặc tả làm cơ sở triển khai theo yêu cầu mới, không ghi nhận người dùng đã chọn/duyệt A. Không tạo phê duyệt thiết kế giả. Flutter Web hiện đã biên dịch và hiển thị trên Chrome, dùng SQLite WASM/IndexedDB và gateway RSS dev riêng. Analyzer đạt; test chưa đạt bằng chứng do môi trường chặn native tester và browser test stalled. Chưa có bằng chứng Android/APK đạt nghiệm thu; đọc VERIFICATION.md.
