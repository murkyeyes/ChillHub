# Mocktest ChillHub

Mở `design-demos/index.html`, chọn A/B/C rồi “Mở riêng”. Dữ liệu được lưu theo từng hướng trong localStorage, không phải SQLite. Các khung trên bảng so sánh có trạng thái độc lập; dùng trang mở riêng khi chạy trọn luồng.

## Ma trận màn hình

| Mã | Màn hình | Cách truy cập | Liên kết |
| --- | --- | --- | --- |
| SCR01 | Giới thiệu/chọn sở thích | Cài đặt → Sửa sở thích; hoặc `?screen=onboarding` | FR01 |
| SCR02 | Trang chủ theo tâm trạng | Tab Trang chủ | FR02 |
| SCR03 | Tìm kiếm | Kính lúp trên Trang chủ | FR03 |
| SCR04 | Danh sách video | Tab Video | FR07,20 |
| SCR05 | Xem video và lỗi | Chọn video; nút Mô phỏng lỗi | FR08,09,21 |
| SCR06 | Nhạc | Tab Nhạc | FR10 |
| SCR07 | Đang phát/hàng đợi/hẹn giờ | Chọn bài từ Trang chủ; mini player; Hàng đợi | FR11,12,14,15 |
| SCR08 | Quản lý playlist | Nhạc → Playlist | FR13 |
| SCR09 | Tin theo chuyên mục | Tab Tin tức | FR16,17 |
| SCR10 | Tóm tắt tin | Chọn một tiêu đề | FR18,19 |
| SCR11 | Yêu thích và lịch sử | Tab Thư viện | FR04,05,22 |
| SCR12 | Cài đặt | Biểu tượng cài đặt trên header | FR06 |

## Kịch bản thao tác thủ công

Đây là kế hoạch thử, không phải toàn bộ kết quả đã chạy. So sánh thêm với các ca T01… trong mục 13 của đặc tả.

| Ca | Thao tác | Kết quả mong đợi | Phạm vi |
| --- | --- | --- | --- |
| M01 | Chọn/bỏ sở thích, Tiếp tục, tải lại | Sở thích lưu; vào Trang chủ | Prototype |
| M02 | Bỏ qua giới thiệu | Dùng ngay, không đăng nhập | Prototype |
| M03 | Đổi ba tâm trạng | Gợi ý thay đổi, không tự phát | Prototype, catalog nhỏ |
| M04 | Tìm tiêu đề, lọc Video/Nhạc/Tin, gõ từ không tồn tại | Kết quả đúng loại; hiển thị rỗng | Prototype |
| M05 | Lưu/bỏ lưu từ thẻ hoặc chi tiết | Thư viện cập nhật, không trùng | Prototype |
| M06 | Phát bài → Tin tức → mở tóm tắt | Mini player giữ bài/trạng thái; lịch sử có tin | Mô phỏng |
| M07 | Phát nhạc → mở video → quay lại | Nhạc dừng và không tự bật lại | Mô phỏng |
| M08 | Mở video nhưng chưa bấm phát | Chưa ghi lịch sử video | Mô phỏng |
| M09 | Thử offline hoặc lỗi video | Lý do rõ, có Thử lại, dữ liệu không mất | Mô phỏng; chưa có URL YouTube để mở ngoài |
| M10 | Play/pause, trước/sau, tua | Thay trạng thái bài/vị trí | Mô phỏng, không có âm thanh thật |
| M11 | Chọn repeat/shuffle và xem hàng đợi | Trạng thái được thể hiện | Nháp; chưa mô phỏng tiến trình thời gian và kết thúc tự động |
| M12 | Tạo tên rỗng/toàn dấu cách/>50 ký tự | Báo lỗi ngay bên ô, không tạo | Prototype |
| M13 | Tạo tên hợp lệ; thêm cùng bài 2 lần | Một bản ghi; thông báo đã có | Prototype; thêm vào playlist đầu tiên |
| M14 | Đổi tên/xóa bài/xóa playlist, hủy xác nhận | Cập nhật đúng; hủy không xóa; catalog giữ nguyên | Prototype; dùng dialog trình duyệt |
| M15 | Đổi chuyên mục tin, làm mới khi offline | Đúng chuyên mục; thông báo giữ cache | Fixture; chưa request RSS thật |
| M16 | Mở tin thiếu ngày và URL | “Không có ngày xuất bản”; nút bài gốc vô hiệu | Prototype |
| M17 | Chuyển loading/rỗng/lỗi ở danh sách Video/Nhạc/Tin | Có trạng thái thích hợp và thử lại khi lỗi | Prototype; công cụ ở cuối màn |
| M18 | Lưu bài/tin, tạo playlist, tải lại trang | Dữ liệu còn; media tạm dừng | localStorage; kiểm tra trình duyệt cho phép lưu |
| M19 | Xóa lịch sử và hủy/thực hiện xóa toàn bộ | Xóa lịch sử giữ yêu thích; xóa hết về chọn sở thích | Prototype |
| M20 | Theme sáng/tối | Nội dung và nút đọc được | B mặc định sáng; chưa kiểm chứng tương phản toàn bộ màn |
| M21 | Hẹn 15/30/60, hủy | Hiển thị thời lượng; hủy không dừng nhạc | Timer JS khi trang hoạt động; chưa đồng hồ đếm ngược |
| M22 | Rộng 360px, zoom chữ 130%, dùng Tab/Enter | Không tràn ngang; truy cập được điều khiển | Cần kiểm tra từng màn và sửa trước bản cuối |

## Kết quả kiểm tra thực tế

2026-11-19, Chrome qua ECC DevTools, bản A ở 390×844: 9/9 kiểm tra logic đạt bằng thực thi JS trong trang: audio giữ trạng thái khi đổi tab; mở video dừng audio; chưa phát video không ghi lịch sử; mở tin ghi lịch sử; toggle yêu thích không trùng; thêm audio playlist không trùng; tìm không thấy; chặn video offline; Trang chủ không tràn ngang. Đây là kiểm tra state/DOM, chưa thay thế thử bằng thao tác người dùng hoặc Android.

## Chưa nghiệm thu

- YouTube IFrame, audio thật/giấy phép, RSS/timeout/dedup/cache, URL bài gốc HTTPS và mở ứng dụng ngoài.
- Phát nền, khóa màn hình, thông báo media, cuộc gọi, rút tai nghe và audio focus trên Android thật.
- SQLite/transaction, dữ liệu lỗi, ranking đầy đủ BR02, catalog tối thiểu 12 video/12 audio và 3 feed.
- Queue chọn playlist, chọn playlist đích, tự chuyển cuối bài, lặp một bài theo thời gian và đếm ngược timer.
- NFR hiệu năng, phiên 30 phút, accessibility toàn bộ màn và thiết bị thật.

Không ghi PASS cho các mục này dựa trên prototype HTML.
