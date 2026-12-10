# Trạng thái kiểm chứng Flutter

## Cập nhật Android — 03/12/2026

- Android Studio đã mở dự án và chọn thiết bị ChillHub API 36. Đã cài Command-line Tools, NDK 28.2.13676358, SDK Platforms 35/36, CMake 3.22.1 và image Google APIs x86_64 API 36; tạo AVD ChillHub_API_36 (Pixel 6), WHPX khả dụng. AVD API 37 cũ thiếu system image, không xóa AVD đó.
- Sửa cache Kotlin giữa dự án ổ D và Pub cache ổ C bằng kotlin.incremental=false (không tắt lint/test). Khai báo và đăng ký Dart-only PathProviderAndroid trước khi AudioService/cached images dùng directory; cập nhật JNI bị thu hồi từ 1.2.0 lên 1.2.1 để sửa ClassNotFoundException với descriptor android/content/Context.
- flutter build apk --debug thành công; APK tại build/app/outputs/flutter-apk/app-debug.apk. ADB cài thành công, mở MainActivity, qua onboarding vào Trang chủ; đã quan sát ảnh màn hình Android thật từ emulator. flutter analyze: No issues found. Chưa nghiệm thu đầy đủ phát nền, cuộc gọi, audio focus hoặc thiết bị Android vật lý. Các ghi chú chưa build được Android phía dưới là lịch sử trước cập nhật này.

Cập nhật mới nhất: Radio nhạc YouTube dùng thumbnail phủ phần hình video đang phát; nút Phát/Tạm dừng, tua và âm lượng bên ngoài vẫn điều khiển cùng player. Chuyển Video để xem và thao tác trực tiếp. Bản chỉ có banner tĩnh không phát đã được thay thế. Đây không phải nguồn audio riêng và không bảo đảm tuân thủ chính sách YouTube.
Ngày 2026-11-19. Không dùng kết quả prototype HTML để ghi nhận nghiệm thu Flutter.

## Cập nhật chạy web sau khi người dùng khởi động Flutter từ PowerShell

- Dart 3.14.0 và Flutter 3.50.0 hiện đã chạy được khi gọi ngoài sandbox. Không thay đổi chính sách Windows.
- `flutter create --platforms=web --project-name chillhub .`, `flutter pub get`, `dart format lib test`, SQLite WASM setup: hoàn thành. Đã sinh `pubspec.lock`.
- Đã sửa xung đột `PlayerState`, chuyển import sang package `material_ui` theo Flutter 3.50 và sửa lint. `flutter analyze`: **No issues found**.
- `flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8080`: biên dịch thành công. Chrome hiển thị onboarding; đã bấm Bỏ qua vào Trang chủ (5 tab), mở màn nghe nhạc và quan sát thanh tiến trình cập nhật. Đây là app Flutter Web thật, không phải HTML prototype.
- SQLite web dùng `sqflite_common_ffi_web` (WASM/IndexedDB). Web không khởi tạo `JustAudioBackground`; Android giữ nguyên tích hợp riêng.
- Phát hiện RSS trực tiếp bị CORS trên trình duyệt. Thêm gateway dev localhost:8081 chỉ đọc ba feed cố định, khai báo origin localhost:8080 và cấu hình bằng `RSS_PROXY_BASE`; không tắt bảo mật trình duyệt. Android vẫn truy cập nguồn trực tiếp.
- Kiểm tra gateway từ localhost: HTTP 200, 60 item RSS Giải trí. Đã sửa `whenComplete` trả nhầm Future đang được hoàn tất, khiến loading RSS treo; callback cleanup nay trả void.
- Sau sửa: Chrome hiển thị danh sách tin thật từ VnExpress, nút Làm mới đã trở lại khả dụng, chuyển về Trang chủ thành công. Quan sát khôi phục bài nghe ở trạng thái tạm dừng sau reload. Analyzer lần cuối không còn vấn đề. Không suy ra từ đây rằng toàn bộ test hoặc Android đã đạt.
- `flutter test` native: không chạy test body vì Windows chặn `flutter_tester.exe`. Thử các test tương thích Chrome: test iframe bị stalled, đã dừng lượt chạy; **không có kết quả PASS cho bộ test**. Không xem đây là lỗi nghiệp vụ đã xác định.
- Android doctor còn thiếu cmdline-tools/license và ADB không khởi động; chưa build APK hoặc chạy Android. Các mục bị chặn bên dưới là lịch sử trước cập nhật này, không phản ánh trạng thái Dart hiện tại.

## Đã thực hiện

### Sửa xử lý nguồn YouTube bị chặn nhúng — 19/11/2026

- Tái hiện lỗi 150 ở 9 MV US/UK ban đầu và hai MV Đen trên Chrome localhost. Blank Space vẫn trả 150 với host youtube.com và youtube-nocookie.com. Không coi đây là lỗi mạng; không thay origin/referrer giả hoặc tìm proxy né giới hạn.
- Thêm thông báo riêng cho 101/150, 100, 153, 2, 5 và network. Khi lỗi, khóa nút phát/tua/âm lượng, ngừng cập nhật progress, hiện nút mở YouTube. Retry tạo iframe mới và đặt lại trạng thái.
- Thêm ba nguồn chính thức NEFFEX Grateful, Rumors, Fight Back vào US/UK, ưu tiên đầu danh sách và hàng chờ. Thử cả ba qua IFrame API trên Chrome: state=1 và currentTime>1 giây. Không thay tên/nguồn của các MV cũ. Quan sát tại máy này không bảo đảm mọi trình duyệt/khu vực hoặc thời điểm khác.
- Kiểm tra: Node bridge 12/12 PASS; Dart kiểm tra phân loại lỗi 8/8 PASS; kiểm tra assets PASS. Các giới hạn native/Safari và Flutter test phía trên vẫn áp dụng.
- Kiểm tra giao diện sau sửa trên Chrome mô phỏng 390×844: US/UK hiển thị ba bài NEFFEX đầu tiên; mở Grateful, bấm Phát nhạc, quan sát state=1 và thời gian vượt 8 giây. Blank Space hiển thị đúng lý do lỗi 150, nút phát/âm lượng bị khóa và có nút mở YouTube. `flutter analyze`: No issues found. Chưa xác nhận việc phát trên Safari/iPhone hoặc Android thật.

### Chế độ Radio cho bài hát YouTube trên web

- Cập nhật khung radio: `flutter analyze` không có vấn đề; bridge Node 11/11 PASS. Chrome hiển thị video Sơn Tùng trong khung trang trí: viewport player 480×270px ở màn rộng và khoảng 421×237px khi viewport trình duyệt thực tế 501px; không tràn ngang, video visible. Resize giữ nguyên iframe. Chưa kiểm chứng Safari/iPhone thật hoặc phát thành công mọi nguồn nhạc.
- Yêu cầu mới nhất thay thế việc ẩn hình: bài có tag music mặc định Radio với video hiển thị trong khung trang trí, tối thiểu 200×200px. Không có lớp ảnh che video; không tải hoặc tách media thành audio. Kích thước này không tự chứng minh toàn bộ tuân thủ chính sách YouTube.
- Thêm message play/seek/volume/mode/progress, giữ xác thực origin/source/videoId, giới hạn giá trị tua/âm lượng. Trình duyệt hoặc nguồn chặn phát vẫn được báo lỗi, không tự tắt bảo mật hoặc đổi nguồn né hạn chế.
- Node bridge: 11/11 PASS, thêm ca mode mặc định không tự phát, clamp seek/volume và chặn lệnh khác origin. Chưa coi các ca JS là nghiệm thu toàn bộ Flutter/Safari/native.

### Radio và hàng chờ cá nhân

- Người dùng đã chọn “Radio + hàng chờ cá nhân”; không thêm mạng xã hội, chat hoặc đồng bộ phòng nghe.
- Thêm `ListeningRoomScreen`, tìm/thêm bài từ catalog, chặn trùng, chọn/xóa bài chờ, điều khiển audio và chuyển bài video. Video tiếp theo chỉ opt-in autoplay; sự kiện ended được chặn xử lý lặp, lặp một video tạo instance player mới.
- Chrome: đã mở nhóm Offline vào radio, bấm phát/pause, quan sát tiến trình và các bài tự chuyển; xóa một bài không phải bài hiện tại rồi thêm lại qua bộ chọn, app xác nhận thành công và queue về 12. Bài đang nghe vẫn giữ khi thay đổi queue.
- Đã xem screenshot ở khoảng rộng điện thoại và desktop 1280px: bố cục xếp dọc và queue trái/player phải. Chưa xác nhận Safari/iPhone hoặc Android thật.
- Analyzer sau triển khai: No issues found. `node --test test/web_youtube_bridge_test.cjs`: 8/8 PASS, có thêm ca autoplay chỉ bật khi opt-in và event ended mang đúng videoId. Bộ test Flutter native vẫn có hạn chế môi trường đã ghi ở trên; chưa coi kiểm thử JS là kiểm thử toàn bộ queue Dart.

### Sửa màn video trống trên web

- Ảnh người dùng có lỗi cross-origin từ extension Chrome; không coi đó là bằng chứng duy nhất về lỗi app. Không tắt extension hoặc bảo mật trình duyệt.
- Tách nhúng web khỏi wrapper `about:srcdoc`; dùng trang cùng origin `web/youtube_player.html`, YouTube IFrame API, videoId thực và referrer/origin xác định. Android không đổi.
- Thêm xác nhận pause qua message có kiểm tra origin, source và videoId, timeout nếu không xác nhận; phân biệt tab ẩn với việc focus vào iframe.
- Kiểm tra Chrome: Tears of Steel phát trên wrapper (state=1, 22.6s); lệnh pause trả acknowledgement và state=2. Trong màn Flutter thật, cùng video phát state=1 và thời gian tăng tới 14.56s. Không có console error của app ở lần tải kiểm tra đó. Không suy ra mọi MV đều được YouTube cho nhúng.
- `flutter analyze`: No issues found. JavaScript wrapper qua `node --check` hợp lệ. Có bộ test Node cho bridge (origin/source/ID/autoplay/ack/visibility); kết quả thực thi ghi bên dưới.
- `node --test test/web_youtube_bridge_test.cjs`: 6/6 PASS, 0 fail. Đây là test JavaScript bridge, không thay thế bộ test Flutter native đang bị chặn.

### Nhạc Việt và US/UK

- Thêm catalog 6 MV Việt (Sơn Tùng M-TP, Đen Vâu) và 9 MV US/UK (Taylor Swift, Ed Sheeran, Adele, Bruno Mars, Coldplay, The Weeknd, Selena Gomez). Đã kiểm tra metadata tên bài/kênh/ảnh qua oEmbed; nguồn ghi trong `assets/music-sources.json`.
- Tab Nhạc có nhóm Nhạc Việt/US/UK/Offline; 12 audio gốc vẫn độc lập và có thể nghe offline. MV dùng nguyên player YouTube và chỉ có khi online, không tải/tách audio hoặc nhập vào playlist audio.
- Analyzer: No issues found. Kiểm tra catalog Python xác nhận đủ 6+9, tất cả MV vẫn có kind=video. Sửa regex của checker schema để tương thích mã đã dart format; kiểm tra tài nguyên/schema đạt.
- Chrome đã hiển thị 6 bài Việt, mở Hãy Trao Cho Anh đến player YouTube và tạm dừng audio cũ. Chưa coi toàn bộ 15 video đều phát được từ việc metadata hợp lệ.
- Đã kiểm tra nhóm US/UK hiển thị 9 bài. Thử Blank Space: YouTube báo “This video is unavailable” trong iframe; màn lỗi/thử lại/mở YouTube hoạt động. Hãy Trao Cho Anh tải được thumbnail/điều khiển nhưng chưa có bằng chứng phát liên tục. Không tuyên bố toàn bộ nhạc nghe trực tiếp trong app đã đạt; dùng nút mở YouTube khi nguồn hạn chế nhúng.

### Bổ sung đoạn tóm lược bài báo

- Giữ nguyên tóm tắt RSS khi offline/lỗi; khi mở chi tiết, trích tối đa 3 câu/120 từ từ `p.description` và phần mở đầu `article.fck_detail p.Normal`, loại đoạn ảnh/script/footer và không bịa nội dung.
- Lưu đoạn trích và provenance `summaryOrigin=article` trong content JSON; refresh RSS không ghi đè đoạn đã trích. Danh sách hiển thị xem trước tối đa 4 dòng; màn chi tiết hiển thị đầy đủ đoạn văn và nguồn.
- Gateway `/article` chỉ chấp nhận mẫu URL HTTPS đúng host/path bài báo VnExpress, chặn query/fragment/port và chuyển hướng ra ngoài nguồn. Các ca kiểm tra URL Python đạt; gateway bài mẫu trả HTTP 200, có 1 đoạn dẫn và 25 đoạn nội dung để chọn trích ngắn, không lưu toàn bài.
- Đã thêm ca Dart cho giới hạn độ dài/câu/loại footer; chưa chạy lại native test do hạn chế `flutter_tester.exe` đã ghi ở trên. Analyzer sau thay đổi: No issues found.
- Đã mở bài mẫu trên Chrome: trạng thái tải kết thúc, hiện một đoạn 3 câu dưới “Nội dung chính” thay cho câu RSS đơn lẻ, có nhãn trích lược từ bài gốc. Đã xem screenshot và đoạn xem trước trong danh sách. Bản web được giữ chạy tại localhost:8080.

- Đọc đặc tả và hướng dẫn ECC `dart-flutter-patterns`, `flutter-dart-code-review`, `verification-loop`, cùng Impeccable và tra cứu UI/UX Pro Max theo stack Flutter.
- Kiểm tra API tích hợp theo tài liệu chính thức các package và lấy metadata 12 video qua YouTube oEmbed; kết quả ghi trong `assets/video-verification.json`. Không tải video/audio YouTube, không tuyên bố phát video đã đạt.
- Sinh 12 WAV gốc, 24 giây/bài, có ít nhất 3 audio/video mỗi mood. 3 URL RSS lấy theo danh mục VnExpress.
- `python tool/check_assets.py`: **PASS** cho catalog, audio hợp lệ, ID video, độ phủ mood, XML Android và SQLite schema (unique playlist item, chặn tên trống, cascade xóa playlist giữ content). Đây là kiểm tra Python đối với tài nguyên/schema, không chạy business logic Dart.
- `git diff --check`: không báo lỗi đối với diff được Git theo dõi; tệp mới chưa stage nên không xem đây là kiểm tra đầy đủ tệp untracked.
- Rà soát bằng đọc code: SQLite upsert không replace content đang có FK; chặn playlist không phải audio; không thực thi HTML RSS; URL ngoài chỉ HTTPS; player khôi phục tạm dừng; audio-session không tự phát lại sau interruption.

## Bị chặn bởi môi trường

`flutter --version` sau khi tải SDK 3.50.0 không hoàn tất. Windows trả thông báo:

```text
dart.exe was blocked by your organization's Device Guard policy.
Error (1073751882): Unable to 'pub upgrade' flutter tool.
```

Đã ngừng thử chạy Dart; không thay chính sách Windows, không di chuyển binary để né chặn. Parser Dart bằng Python cũng không nạp được DLL vì Application Control; không dùng parser này để tuyên bố cú pháp đạt.

Chưa chạy: `flutter pub get`, `dart format`, `flutter analyze`, `flutter test`, build APK, cài emulator/điện thoại, screenshot native. Chưa có `pubspec.lock`; tương thích dependency và cấu hình Gradle cần xác nhận bằng build thật. SDK/công cụ cục bộ nằm trong `.tools/`, không commit.

## Bộ test đã viết, chưa thực thi

- `domain_test.dart`: scoring và tie-break BR02, tên playlist, HTTPS, roundtrip model.
- `news_test.dart`: timezone RSS, loại trùng, thiếu ảnh/ngày, loại HTML nguồn lỗi.
- `database_test.dart`: transaction/duplicate/type audio, FK khi upsert, xóa dữ liệu giữ catalog, history 500, lỗi RSS giữ cache/gộp request.
- `playlist_widget_test.dart`: form tên playlist ở 360px với text scale 130%.

## Ma trận nghiệm thu ứng dụng

| Yêu cầu | Có mã thực hiện | Bằng chứng runtime cần bổ sung |
| --- | --- | --- |
| FR01–06 | Onboarding, mood, search, lưu, lịch sử, cài đặt | Đóng/mở app, xóa/hủy, dữ liệu còn sau restart |
| FR07–09 | Catalog, iframe, retry, mở YouTube | Phát 12 video, chặn nhúng, mất mạng, toàn màn hình, nhận diện nguồn |
| FR10–12 | Audio assets, queue, seek, repeat, shuffle | Audio phát thật, thanh tiến trình, cuối queue, lặp một bài/danh sách |
| FR13 | CRUD playlist, chọn đích, unique audio | Tên 0/1/50/51 ký tự, thêm trùng, xóa không mất file |
| FR14 | Mini player và audio service Android | Khóa màn hình, notification, chuyển tab/ứng dụng, Android 10+ và 13+ |
| FR15 | Timer 15/30/60/hủy | Đến hạn dừng thật, hoạt động nền, hủy khi reset |
| FR16–19 | RSS 3 mục, cache, summary, external URL | Feed thật, thiếu trường, HTTPS invalid, browser return |
| FR20 | Empty/error/loading/cache, assets offline | Tắt mạng thật, RSS lỗi giữ cache, video retry |
| FR21 | Audio/video coordination, interruption/noisy | Không chồng tiếng; cuộc gọi/rút tai nghe; không tự phát lại |
| FR22 | SQLite, lưu trạng thái mỗi 5s/khi pause | Kill/reopen, queue chứa ID thiếu, phục hồi tạm dừng |
| NFR01–08 | Thiết kế/cấu hình liên quan đã có | Release metrics, phiên 30 phút, 360dp/130%, TalkBack, quyền/nguồn |

CI GitHub đã được viết nhưng chưa push/kích hoạt trong tác vụ này. Khi có môi trường được phép chạy Flutter: thực hiện README, sửa lỗi analyzer/build/test nếu có, lưu lockfile rồi chạy các ca thiết bị ở bảng này. Không đánh dấu MVP hoàn tất trước các bước đó.
