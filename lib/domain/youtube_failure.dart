/// YouTube IFrame API error codes, distinct from browser autoplay blocking.
String youtubeFailureMessage(Object? code) => switch (code) {
  101 || 150 =>
    'Nguồn YouTube không cho phát nhúng bài này (mã $code). '
        'Mở trên YouTube hoặc chọn bài khác; tải lại hay đổi Radio/Video không gỡ được giới hạn này.',
  100 =>
    'Video không còn khả dụng hoặc đã chuyển riêng tư (mã 100). Chọn video khác.',
  153 =>
    'YouTube không nhận được thông tin nhận diện trang phát (mã 153). '
        'Mở app qua địa chỉ máy chủ HTTP/HTTPS và kiểm tra cài đặt chặn referrer của trình duyệt.',
  2 => 'ID video không hợp lệ (mã 2). Chọn video khác.',
  5 =>
    'Trình duyệt chưa phát được định dạng video này (mã 5). Thử tải lại hoặc mở YouTube.',
  'network' =>
    'Không kết nối được player YouTube. Kiểm tra mạng hoặc tiện ích chặn nội dung rồi thử lại.',
  _ =>
    'Không phát được nguồn YouTube (mã $code). Thử lại hoặc mở trên YouTube.',
};
