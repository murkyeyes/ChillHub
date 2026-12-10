# ChillHub

**Android cập nhật 03/12/2026:** Đã build APK debug, cài và mở Trang chủ trên emulator Pixel 6 / Android API 36. Trong Android Studio chọn thiết bị **ChillHub API 36 (mobile)**, cấu hình **main.dart**, rồi Run. Nếu máy ảo đã tắt, mở Device Manager và chạy AVD `ChillHub_API_36`. APK nằm ở `build/app/outputs/flutter-apk/app-debug.apk`. Chưa nghiệm thu trên điện thoại vật lý hoặc toàn bộ hành vi phát nền/audio focus; các cảnh báo SDK/ADB cũ phía dưới là lịch sử.

Cập nhật mới nhất: Radio nhạc YouTube dùng thumbnail phủ phần hình video đang phát; nút Phát/Tạm dừng, tua và âm lượng bên ngoài vẫn điều khiển cùng player. Chuyển Video để xem và thao tác trực tiếp. Bản chỉ có banner tĩnh không phát đã được thay thế. Đây không phải nguồn audio riêng và không bảo đảm tuân thủ chính sách YouTube.
Ứng dụng Flutter Android cho bài tập Phát triển ứng dụng trên thiết bị di động: video YouTube, audio riêng và tin RSS trong cùng một thư viện cục bộ. Giao diện Material 3 bám bảng màu và prototype tối trong đặc tả; hỗ trợ theme sáng.

**Cập nhật: Flutter Web đã biên dịch và hiển thị trên Chrome tại http://127.0.0.1:8080.** `flutter pub get`, format và analyzer đã chạy được; analyzer không còn vấn đề. Windows vẫn chặn `flutter_tester.exe` và ADB, nên chưa nghiệm thu test native hoặc Android/APK. Xem `VERIFICATION.md`.

## Chạy trên Chrome

Nhóm US/UK có ba bản chính thức NEFFEX (Grateful, Rumors, Fight Back) được ưu tiên đầu danh sách sau khi thử phát thành công trên Chrome ngày 19/11/2026. Các MV cũ vẫn giữ nguyên. Lỗi YouTube 101/150 nghĩa là nguồn không cho phát nhúng trong lượt truy cập đó; app khóa điều khiển phát và cung cấp nút mở YouTube, không thể bảo đảm gỡ giới hạn của nguồn. Kiểm tra phân loại lỗi: `dart run tool/check_youtube_errors.dart`; bridge: `node --test test/web_youtube_bridge_test.cjs`.

Mở hai terminal ở gốc dự án. Terminal đầu chạy gateway RSS cục bộ (chỉ ba feed VnExpress, không phải proxy URL tùy ý):

```powershell
python tool/rss_proxy.py
```

Terminal thứ hai:

```powershell
.\.tools\flutter\bin\flutter.bat pub get
.\.tools\flutter\bin\dart.bat run sqflite_common_ffi_web:setup
.\.tools\flutter\bin\flutter.bat run -d chrome --web-port=8080 --web-hostname=127.0.0.1 --dart-define=RSS_PROXY_BASE=http://127.0.0.1:8081
```

Nếu Chrome đang mở từ server của Codex, dùng tab http://127.0.0.1:8080 thay vì khởi động server thứ hai cùng cổng. Dữ liệu web lưu SQLite/WASM trong IndexedDB theo origin, riêng với dữ liệu Android. Đổi host/cổng sẽ có bộ dữ liệu khác. Không có thông báo media Android trên web; kiểm chứng Android vẫn thực hiện riêng.

## Chạy ứng dụng

### Mở trên Safari iPhone cùng Wi-Fi

Dùng hai cổng riêng 8090/8091 để không đụng bản desktop đang chạy. Thay `10.127.30.43` bằng IPv4 Wi-Fi thực tế của máy (kiểm tra lại bằng `ipconfig` nếu đổi mạng). iPhone không dùng `127.0.0.1` để truy cập máy tính.

Terminal PowerShell thứ nhất, ở gốc dự án:

```powershell
$env:CHILLHUB_RSS_HOST='0.0.0.0'
$env:CHILLHUB_RSS_PORT='8091'
$env:CHILLHUB_WEB_ORIGIN='http://10.127.30.43:8090'
python tool/rss_proxy.py
```

Terminal PowerShell thứ hai:

```powershell
.\.tools\flutter\bin\flutter.bat run -d web-server --web-hostname=0.0.0.0 --web-port=8090 --dart-define=RSS_PROXY_BASE=http://10.127.30.43:8091
```

Giữ cả hai terminal mở và vào `http://10.127.30.43:8090` trên Safari. Nếu Windows hỏi truy cập mạng, chỉ cho phép trên mạng riêng đáng tin cậy. Không tắt Firewall. Nếu Wi-Fi trường/công ty chặn thiết bị giao tiếp nhau, dùng Wi-Fi riêng/hotspot rồi kiểm tra lại IP. Bản Safari trên iPhone chưa được kiểm thử thiết bị thật; không xem việc chạy Chrome là bằng chứng iOS đã đạt.

Đã cấu hình SDK cục bộ cho VS Code (`.vscode/`) và thêm script tự thiết lập biến môi trường trong phiên PowerShell, kiểm tra, tải thư viện, analyze/test và chạy Android. Sau khi Windows cho phép chạy Dart:

```powershell
cd D:\HCMUT\HCMUT_HK261\MOBILE\ChillHub
.\tool\run_android.ps1 -StartEmulator
```

Dùng điện thoại đã kết nối: `.\tool\run_android.ps1 -DeviceId <device-id>`. Chỉ kiểm tra môi trường: `.\tool\run_android.ps1 -CheckOnly`. Trong VS Code đã có cấu hình F5 `ChillHub Android` và đề xuất extension Flutter/Dart. Script không đổi PATH toàn cục, không tự chấp nhận license và không tắt chính sách bảo mật. Nếu PowerShell cũng chặn script, không dùng ExecutionPolicy bypass; xử lý qua chính sách được quản trị viên cho phép.

Cần Flutter stable **3.50.0**, Android SDK và JDK 17; thiết bị/emulator Android 10+ (API 29). Flutter SDK đã tải tại `.tools/flutter`, được bỏ qua bởi Git. Chỉ dùng SDK này nếu chính sách máy cho phép thực thi Dart; nếu tiếp tục bị Device Guard chặn, dùng môi trường Flutter được quản trị viên cho phép. Không đổi chính sách hoặc né chặn để chạy app.

Từ thư mục gốc bằng PowerShell, với Flutter được cấu hình trong PATH:

```powershell
flutter doctor -v
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter devices
flutter run -d <device-id>
```

Nếu SDK cục bộ được phép chạy, thay `flutter` bằng `.\.tools\flutter\bin\flutter.bat`, và `dart` bằng `.\.tools\flutter\bin\dart.bat`. Không cần tạo lại project, vì cấu hình Android và Gradle wrapper đã có.

Build APK dùng thử:

```powershell
flutter build apk --debug
```

Đầu ra dự kiến: `build/app/outputs/flutter-apk/app-debug.apk`. Cấu hình release hiện dùng debug key cho demo, **không dùng để phát hành**. Không có key ký phát hành/secret trong repo.

Prototype HTML cũ vẫn mở độc lập ở `design-demos/index.html`; bản Flutter thật dùng thư mục `web/` và lệnh Flutter ở trên.

## Các chức năng đã có trong mã nguồn

### Phòng nghe cá nhân

Vào **Nhạc → chọn Nhạc Việt / US/UK / Offline → Mở phòng nghe · hàng chờ**.

- Màn hình rộng: hàng chờ bên trái, player bên phải; màn hình hẹp: player phía trên, hàng chờ phía dưới.
- Tìm theo bài/nghệ sĩ trong catalog để thêm; chặn bài trùng, chọn bài đang chờ, xóa bài khác khỏi hàng chờ. Audio queue giữ trong phiên nghe và được lưu cùng trạng thái playback; queue MV thuộc phiên phòng nghe hiện tại.
- Audio: radio, play/pause, trước/sau, tua, âm lượng, shuffle và các chế độ repeat; dùng cùng AudioPlayer với mini player. Chỉnh queue không xóa audio gốc.
- YouTube trên web: bài hát mặc định Radio với video hiển thị trong khung radio gỗ; viewport tối thiểu 200×200px, trang trí nằm ngoài video. Có nút Video để xem khung lớn. Thanh tua, âm lượng và phát/tạm dừng gửi lệnh đến cùng YouTube IFrame API, không tải hoặc tách file audio. Có trước/sau, shuffle/lặp hàng chờ và chuyển bài khi kết thúc. Autoplay hoặc nhúng video vẫn có thể bị nguồn/trình duyệt chặn; khi đó mở YouTube. Android vẫn dùng player hiện tại.
- Không có chat, tài khoản hoặc đồng bộ nhiều người. Đây là phạm vi người dùng đã chọn.

- Giới thiệu, chọn/bỏ qua sở thích, Trang chủ lọc/xếp hạng theo mood và sở thích (BR02), tìm tiêu đề trong catalog và tin đã tải.
- Catalog 12 video, YouTube IFrame giữ điều khiển nền tảng, thử lại và mở YouTube khi lỗi; lịch sử chỉ ghi sau sự kiện phát.
- 12 audio WAV gốc, phát/tạm dừng/tua/trước/sau, shuffle/repeat/queue, mini player, media notification và cấu hình phát nền.
- Tab Nhạc bổ sung 15 MV từ kênh nghệ sĩ trên YouTube: 6 Nhạc Việt và 9 US/UK, có nhóm lọc riêng với Offline. MV giữ loại video, mở player YouTube hiện có, không tách audio hoặc đưa vào playlist audio. Catalog/ảnh/tên kênh lấy từ oEmbed, báo cáo tại `assets/music-sources.json`; khả năng phát phụ thuộc YouTube và từng video. Không dùng bản preview iTunes làm nguồn giải trí độc lập.
- Tạo/đổi tên/xóa playlist; chọn playlist đích, thêm/xóa audio, không trùng; tên trim 1–50 ký tự.
- RSS VnExpress 3 chuyên mục; cache SQLite, timeout 15 giây, gộp request cùng nguồn, làm mới thủ công/kéo xuống; giữ cache khi lỗi, không tự retry liên tục.
- Tóm tắt tin dưới dạng text, nguồn/ngày/ảnh fallback, mở bài gốc HTTPS bằng ứng dụng ngoài.
- Theo yêu cầu bổ sung: danh sách tin có đoạn xem trước; mở bài sẽ lấy tối đa 3 câu hoàn chỉnh (không quá 120 từ) từ phần dẫn/mở đầu VnExpress, ghi nhãn “Trích lược”, lưu lại để đọc offline. Không phải tóm tắt AI, không lưu toàn văn; nếu không lấy được phần dẫn thì giữ RSS. Gateway dev chỉ nhận URL HTTPS bài báo thuộc đúng vnexpress.net, không phải proxy mở.
- Yêu thích, lịch sử tối đa 500 sự kiện, khôi phục queue/bài/vị trí ở trạng thái tạm dừng; sở thích, theme và playlist lưu SQLite.
- Hẹn giờ 15/30/60 phút/hủy; xóa dữ liệu sau xác nhận; video dừng khi app vào nền; audio pause khi mất focus/rút tai nghe.

“Đã có trong mã nguồn” không phải khẳng định đã chạy đúng trên thiết bị. Các tích hợp media/OS và NFR phải được kiểm chứng theo `VERIFICATION.md`.

## Cấu trúc

```text
lib/domain/       Model, kiểm tra tên/URL, ranking
lib/data/         SQLite và RSS repository
lib/app/          Trạng thái ứng dụng bằng ChangeNotifier
lib/playback/     Một AudioPlayer, điều phối video, session và timer
lib/ui/           Shell, màn media/tin/thư viện/cài đặt, components
assets/           Catalog, audio tự tạo, báo cáo metadata YouTube
test/             Domain, RSS, SQLite và widget tests (chưa chạy)
tool/             Script tạo tài nguyên và kiểm tra tĩnh
android/          Cấu hình Android 10+, Gradle, media service
```

## Dữ liệu và nguồn

Audio được tạo từ `tool/prepare_assets.py`: 12 giai điệu tổng hợp dài 24 giây, mono PCM 22050Hz, không sao chép audio bên ngoài. Có thể sử dụng và sửa các file này cùng mã nguồn dự án; nhóm cần xác định giấy phép toàn dự án trước khi phân phối công khai.

Video chỉ nhúng, không tải hoặc chuyển đổi audio. `assets/video-verification.json` ghi kiểm tra metadata qua [YouTube oEmbed](https://www.youtube.com/oembed); metadata có thật không đảm bảo video phát được tại buổi demo. Catalog có phim hoạt hình và video kỹ thuật mẫu để test; nhóm nên tuyển chọn lại nội dung phù hợp trước thuyết trình.

Tin dùng các feed trong [danh mục RSS VnExpress](https://vnexpress.net/rss): Giải trí, Thể thao, Khoa học công nghệ. Chỉ giữ dữ liệu feed cung cấp và ghi nguồn; cần đối chiếu điều khoản trước phát hành.

Tham khảo tích hợp: [youtube_player_iframe](https://pub.dev/packages/youtube_player_iframe), [just_audio](https://pub.dev/packages/just_audio), [just_audio_background](https://pub.dev/packages/just_audio_background), [audio_session](https://pub.dev/packages/audio_session).

Player web dùng riêng `web/youtube_player.html` được phục vụ cùng origin, nhúng ID video trực tiếp qua [YouTube IFrame API](https://developers.google.com/youtube/iframe_api_reference) với origin/referrer rõ ràng; không dùng iframe `about:srcdoc` của wrapper mobile. Message chỉ nhận từ đúng iframe/origin/ID; audio chờ xác nhận video tạm dừng trước khi phát. Việc focus iframe không bị coi là ẩn tab. Android giữ player package hiện có. Kiểm tra bridge: `node --test test/web_youtube_bridge_test.cjs`.

Để tái tạo tài nguyên (sẽ thay catalog hiện tại bằng seed rồi cập nhật metadata):

```powershell
python tool/prepare_assets.py
python tool/verify_video_catalog.py
python tool/check_assets.py
```

`pubspec.lock` đã được tạo bởi resolver. CI có sẵn để format, analyze, test và build debug trên Linux khi mã được đưa lên GitHub; chưa có lượt CI nào được chạy trong tác vụ này.
