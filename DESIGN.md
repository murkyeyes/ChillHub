# ChillHub Flutter

Cập nhật mới nhất: Radio nhạc YouTube dùng thumbnail phủ phần hình video đang phát; nút Phát/Tạm dừng, tua và âm lượng bên ngoài vẫn điều khiển cùng player. Chuyển Video để xem và thao tác trực tiếp. Bản chỉ có banner tĩnh không phát đã được thay thế. Đây không phải nguồn audio riêng và không bảo đảm tuân thủ chính sách YouTube.
Tài liệu mô tả các token và component đã viết trong mã; **chưa xác nhận bằng render Android** do môi trường chặn Dart. Không phải biên bản duyệt thiết kế. Cơ sở là mục 12 đặc tả và prototype A, không phải một thế giới thiết kế mới.

## Nền tảng và vai trò

Android Material 3, chế độ Operate. Người dùng trẻ nghỉ giữa giờ học, cần chọn nhanh giữa video/nhạc/tin. Bố cục ưu tiên mood, nội dung có nguồn và thao tác media rõ ràng. Font Roboto/hệ thống hỗ trợ tiếng Việt, dùng TextTheme theo role, tôn trọng text scaling của thiết bị.

## Màu và khoảng cách

- Tối: surface `#111827`, onSurface `#F9FAFB`, primary `#A78BFA`, onPrimary `#171329`.
- Sáng: surface `#F8FAFC`, onSurface `#111827`, primary `#6941A5`, onPrimary trắng. Tím đậm cho nội dung/nút trên nền sáng để tăng khả năng đọc.
- Các role secondary/container/error/outline kế thừa ColorScheme Material 3 từ seed tím; phải đo tương phản khi render.
- Padding trang 20dp, nhóm 8/12/16dp, section 24dp, radius 12–16dp. Nút/biểu tượng tối thiểu 48dp qua theme.

## Components

Phòng nghe cá nhân là phần mở rộng trong cùng hệ màu/material hiện có, dựa trên luồng radio + hàng chờ người dùng cung cấp. Từ 1000px, queue nằm bên trái 330dp và player ở phần còn lại; dưới ngưỡng này xếp dọc. Radio audio dùng panel điều khiển gọn, ảnh bìa/biểu tượng và trạng thái phát. Theo ảnh và yêu cầu làm rõ mới nhất, bài hát YouTube trên web mặc định Radio với video vẫn hiển thị bên trong khung radio gỗ/brass. Không phủ ảnh bìa hoặc trang trí lên viewport; giữ tối thiểu 200×200px và chuyển sang Video để xem khung lớn. Video thông thường vẫn hiện hình mặc định, không thay nguồn phát hay tải audio. Đã quan sát bản web ở hai bố cục; chưa xác nhận native.

NavigationBar 5 tab ở chiều rộng compact; NavigationRail từ 760dp. AppBar chứa tìm kiếm/cài đặt. MiniPlayer nằm trong phần bottom của Scaffold, phía trên thanh điều hướng; màn đọc/tìm/playlist cũng có mini player. PageBody cuộn và dùng SafeArea ở các màn chính. Chip chọn mood/chuyên mục, Material dialogs cho xóa dữ liệu và form tên playlist. Hình nguồn dùng Image.network với fallback; audio chưa có artwork riêng dùng biểu tượng âm nhạc, không giả ảnh nhà xuất bản.

## Trạng thái

Onboarding có bỏ qua; chưa có nội dung có hướng dẫn; nguồn RSS tải lỗi vẫn giữ dữ liệu; video lỗi có thử lại và mở YouTube. Đang tải audio vô hiệu các điều khiển phát; lịch sử dựa vào sự kiện thành công, không dựa vào chạm thẻ. Xóa dữ liệu cần xác nhận thật.

## Kiểm tra còn thiếu

Render ở 360dp, chữ 130%, sáng/tối, TalkBack, orientation, font/contrast và toàn màn hình YouTube. Chỉ sau khi build được mới bổ sung ảnh/nhận xét thực tế; xem `VERIFICATION.md`.
