# Hướng dẫn viết báo cáo BTL — ChillHub

Môn: **Phát triển ứng dụng trên thiết bị di động**. Đề tài: **ChillHub — ứng dụng xem video YouTube, nghe nhạc và đọc tin RSS theo tâm trạng** (Flutter, Android 10+).

File này đi kèm mã nguồn. Mọi sơ đồ bên dưới được vẽ theo **mã thật** trong `lib/` (tên lớp, tên hàm, bảng SQLite) và theo đặc tả `ChillHub_Dac_ta_va_Y_tuong_v1.0.docx`. Khi đưa vào báo cáo, chỉ cần render sơ đồ ra ảnh rồi dán vào Word.

---

## 0. Cách dùng file này

### 0.1. Ảnh đã render sẵn

Cả 28 sơ đồ đã được xuất sẵn thành PNG trong [`docs/diagrams/`](diagrams/) (tên file trùng tên sau `@startuml`). Mỗi sơ đồ bên dưới có ảnh ngay sau khối mã: chỉ cần chèn file PNG vào Word. Nếu sửa mã sơ đồ, render lại theo mục 0.2.

### 0.2. Render lại sơ đồ

Tất cả sơ đồ viết bằng **PlantUML** (chuẩn UML, hỗ trợ đủ Use Case, Activity, Sequence, Class, ERD). Chọn một trong ba cách:

1. **Online (nhanh nhất):** copy đoạn mã từ `@startuml` đến `@enduml`, dán vào <https://www.plantuml.com/plantuml/uml/> rồi tải PNG/SVG.
2. **VS Code:** cài extension *PlantUML* (jebbs.plantuml), mở file này, đặt con trỏ trong khối sơ đồ, nhấn `Alt + D` để xem trước, chuột phải chọn *Export Current Diagram*.
3. **Dòng lệnh (máy đã có Java):** tải `plantuml.jar` từ trang chính thức rồi chạy:

```powershell
java -jar plantuml.jar -Playout=smetana -tpng -charset UTF-8 -o diagrams docs\HUONG_DAN_BAO_CAO_BTL.md
```

PlantUML tự tìm mọi khối `@startuml` trong file Markdown và xuất mỗi khối thành một ảnh vào `docs/diagrams/`. Tùy chọn `-Playout=smetana` dùng bộ dựng layout có sẵn trong jar, nên không cần cài Graphviz.

> Mẹo: xuất **SVG** nếu dán vào Word 365 (nét không vỡ khi phóng to); xuất **PNG** nếu cần PDF đơn giản.

### 0.3. Đánh số hình

Mỗi sơ đồ đã có số hình gợi ý (Hình 3.1, 4.2…). Giữ nguyên số này khi dán vào báo cáo để khớp phần chú thích.

---

## 1. Bố cục báo cáo đề xuất

| Chương | Nội dung | Số trang gợi ý | Lấy từ mục |
| --- | --- | --- | --- |
| Bìa, lời cảm ơn, mục lục, danh mục hình/bảng | Theo mẫu của khoa | 4–5 | — |
| **1. Giới thiệu đề tài** | Bài toán, đối tượng, mục tiêu, phạm vi, điểm riêng | 3–4 | §2 |
| **2. Cơ sở lý thuyết và công nghệ** | Flutter/Dart, Provider, SQLite, just_audio, YouTube IFrame API, RSS | 4–6 | §3 |
| **3. Phân tích yêu cầu** | FR/NFR/BR, tác nhân, **sơ đồ Use Case**, đặc tả use case | 8–12 | §4 |
| **4. Thiết kế hệ thống** | Kiến trúc, class diagram, ERD, **Activity**, **Sequence** | 12–18 | §5, §6, §7 |
| **5. Hiện thực và giao diện** | Cấu trúc mã, ảnh chụp màn hình, điểm kỹ thuật đáng chú ý | 6–8 | §8 |
| **6. Kiểm thử** | Kế hoạch T01–T15, kết quả **thực tế**, giới hạn | 3–5 | §9 |
| **7. Kết luận và hướng phát triển** | Kết quả, hạn chế, mở rộng | 1–2 | §10 |
| Tài liệu tham khảo, phụ lục cài đặt | | 2–3 | §11, `README.md` |

---

## 2. Chương 1 — Giới thiệu đề tài

**Đoạn mô tả đề tài (có thể dùng nguyên văn):**

> ChillHub là ứng dụng giải trí trên điện thoại Android, tích hợp xem video YouTube, nghe nhạc và đọc tin tức trong cùng một giao diện. Ứng dụng tổ chức nội dung theo ba tâm trạng (Thư giãn, Tập trung, Năng động) và sở thích của người dùng, hỗ trợ playlist, thư viện yêu thích, lịch sử sử dụng và lưu toàn bộ dữ liệu cá nhân cục bộ bằng SQLite, không cần đăng nhập.

**Các ý cần viết:**

- **Bài toán:** người dùng nghỉ 10–20 phút phải chuyển giữa nhiều ứng dụng (YouTube, nghe nhạc, đọc báo).
- **Đối tượng:** sinh viên, người trẻ dùng điện thoại Android.
- **Ba thành phần bắt buộc:** Video YouTube nhúng · Nhạc audio riêng (12 bài tự tạo, phát offline) · Tin tức RSS VnExpress (3 chuyên mục).
- **Điểm riêng:** chế độ tâm trạng kết nối cả 3 loại nội dung trên Trang chủ; thư viện cá nhân gom yêu thích, playlist, lịch sử; **điều phối âm thanh** (chỉ một nguồn có tiếng tại một thời điểm).
- **Ngoài phạm vi:** đăng nhập, mạng xã hội, upload, thanh toán, tải/chuyển YouTube thành audio, AI.

---

## 3. Chương 2 — Công nghệ sử dụng

| Thành phần | Thư viện / công nghệ (theo `pubspec.yaml`) | Vai trò trong ChillHub |
| --- | --- | --- |
| Ngôn ngữ, UI | Flutter 3.50, Dart 3.x, Material 3 (`material_ui`) | Giao diện 5 tab, theme sáng/tối |
| Quản lý trạng thái | `provider` 6 + `ChangeNotifier` | `AppController`, `PlaybackController` |
| Lưu trữ cục bộ | `sqflite` (Android), `sqflite_common_ffi_web` (Web) | 6 bảng: content, favorite, history, playlist, playlist_item, preference |
| Phát audio | `just_audio`, `just_audio_background`, `audio_session` | Hàng đợi, repeat/shuffle, thông báo media, audio focus |
| Video | `youtube_player_iframe` 6.0.3 (YouTube IFrame API) | Nhúng player, bắt lỗi 100/101/150 |
| Mạng | `http`, `xml`, `html` | Tải RSS, parse XML, làm sạch HTML, trích đoạn mở đầu |
| Mở liên kết ngoài | `url_launcher` | Đọc bài gốc, mở YouTube |
| Kiểm thử | `flutter_test`, `sqflite_common_ffi`, `node --test` | Unit/widget test, test bridge YouTube web |

Gợi ý phần lý thuyết ngắn: kiến trúc Flutter (widget tree, StatelessWidget/StatefulWidget), mô hình **MVVM + Repository** theo *Flutter app architecture guide*, vòng đời ứng dụng (`AppLifecycleState`), **audio focus** trên Android, cấu trúc RSS 2.0.

---

## 4. Chương 3 — Phân tích yêu cầu

### 4.1. Tác nhân

| Tác nhân | Loại | Mô tả |
| --- | --- | --- |
| Người dùng | Chính | Sinh viên/người trẻ; không cần tài khoản, một hồ sơ cục bộ mỗi lần cài |
| YouTube IFrame Player | Hệ thống ngoài | Phát video nhúng, trả trạng thái/lỗi |
| VnExpress RSS | Hệ thống ngoài | Cung cấp feed Giải trí, Thể thao, Khoa học công nghệ và trang bài gốc |
| Hệ điều hành Android | Hệ thống ngoài | Audio focus, cuộc gọi, rút tai nghe, thông báo media, vòng đời app |
| Trình duyệt / ứng dụng YouTube | Hệ thống ngoài | Mở bài gốc HTTPS và video khi không nhúng được |
| Bộ hẹn giờ | Tác nhân thời gian | Dừng nhạc khi hết 15/30/60 phút |

### 4.2. Yêu cầu chức năng (bảng đưa vào báo cáo)

| Mã | Yêu cầu | Hiện thực trong mã |
| --- | --- | --- |
| FR01 | Giới thiệu, chọn/bỏ qua sở thích | `OnboardingScreen`, `AppController.completeOnboarding` |
| FR02 | Trang chủ theo tâm trạng | `HomeScreen`, `AppController.recommended`, `rankContent` |
| FR03 | Tìm kiếm theo tiêu đề, lọc loại | `SearchScreen` |
| FR04 | Yêu thích / lưu tin | `AppController.toggleFavorite` → bảng `favorite` |
| FR05 | Lịch sử (tối đa 500 sự kiện) | `AppDatabase.record`, `PlaybackController._record` |
| FR06 | Cài đặt, xóa lịch sử, xóa toàn bộ dữ liệu | `SettingsScreen`, `AppController.reset` |
| FR07–09 | Danh mục video, phát YouTube, xử lý lỗi | `VideoCatalogScreen`, `VideoScreen`, `youtube_failure.dart` |
| FR10–12 | Thư viện nhạc, điều khiển, hàng đợi repeat/shuffle | `MusicScreen`, `PlayerScreen`, `QueueScreen`, `ListeningRoomScreen` |
| FR13 | Playlist (tên 1–50 ký tự, chỉ audio, không trùng) | `PlaylistNameDialog`, `AppDatabase.addToPlaylist` |
| FR14 | Mini player, phát nền, thông báo media | `MiniPlayer`, `JustAudioBackground.init` |
| FR15 | Hẹn giờ 15/30/60 phút | `PlaybackController.sleep` |
| FR16–19 | Chuyên mục tin, làm mới, tóm tắt, mở bài gốc | `NewsScreen`, `NewsRepository`, `ArticleScreen` |
| FR20 | Loading/rỗng/lỗi/offline | `EmptyState`, `feedErrors`, cache SQLite |
| FR21 | Điều phối âm thanh | `PlaybackController.load/_play/prepareVideo` |
| FR22 | Lưu và khôi phục phiên (trạng thái tạm dừng) | `PlaybackController.save` (5 giây/lần), `init` |

**Quy tắc nghiệp vụ** (nên có bảng riêng):

- **BR01:** loại nội dung cố định (video/audio/article); playlist chỉ chứa audio, không trùng bài.
- **BR02:** điểm gợi ý = 3 (khớp tâm trạng) + 2 (khớp ít nhất một sở thích); hòa điểm thì ngày mới hơn, rồi theo ID.
- **BR03:** lịch sử chỉ ghi khi phát thành công hoặc mở tóm tắt tin.
- **BR04:** app vào nền thì dừng video; cuộc gọi/rút tai nghe thì dừng nhạc, không tự phát lại.
- **BR05:** xóa playlist không xóa audio; xóa lịch sử không xóa yêu thích; reset giữ catalog.

**Yêu cầu phi chức năng:** NFR01 khởi động ≤ 3 giây · NFR02 phiên 30 phút không crash · NFR03 màn 360 dp, vùng chạm 48 dp, chữ 130% · NFR04 timeout RSS 15 giây, giữ cache · NFR05 RSS tự tải khi cache quá 15 phút, tối đa 100 tin/feed · NFR06 không lưu mật khẩu/secret · NFR07 tách UI/state/repository · NFR08 ghi nguồn nội dung.

### 4.3. Sơ đồ Use Case tổng quát

**Hình 3.1 — Use Case tổng quát của ChillHub**

```plantuml
@startuml UC_TongQuat
left to right direction
skinparam packageStyle rectangle
skinparam usecase {
  BackgroundColor #F5F3FF
  BorderColor #6941A5
}

actor "Người dùng" as User
actor "YouTube\nIFrame Player" as YT
actor "VnExpress RSS" as RSS
actor "Hệ điều hành\nAndroid" as OS
actor "Bộ hẹn giờ" as Timer

rectangle "ChillHub" {
  usecase "Giới thiệu và\nchọn sở thích" as UC01
  usecase "Khám phá theo\ntâm trạng" as UC02
  usecase "Tìm kiếm nội dung" as UC03
  usecase "Xem video YouTube" as UC04
  usecase "Nghe nhạc" as UC05
  usecase "Quản lý playlist" as UC06
  usecase "Quản lý hàng chờ\n(Phòng nghe)" as UC07
  usecase "Đọc tin tức" as UC08
  usecase "Quản lý thư viện\n(yêu thích, lịch sử)" as UC09
  usecase "Cài đặt và\nquản lý dữ liệu" as UC10
  usecase "Hẹn giờ dừng nhạc" as UC11
  usecase "Khôi phục phiên\nkhi mở lại app" as UC12
  usecase "Điều phối âm thanh" as UC13
}

User --> UC01
User --> UC02
User --> UC03
User --> UC04
User --> UC05
User --> UC06
User --> UC07
User --> UC08
User --> UC09
User --> UC10
User --> UC11
User --> UC12

UC04 --> YT
UC08 --> RSS
OS --> UC13
Timer --> UC11

UC04 ..> UC13 : <<include>>
UC05 ..> UC13 : <<include>>
@enduml
```

![UC_TongQuat](diagrams/UC_TongQuat.png)

*Chú thích viết trong báo cáo:* Người dùng là tác nhân chính, không cần đăng nhập. Hai use case phát media (UC04, UC05) đều **include** “Điều phối âm thanh” để bảo đảm chỉ một nguồn có tiếng (FR21). Hệ điều hành kích hoạt điều phối khi có cuộc gọi hoặc rút tai nghe (BR04). Từ Trang chủ theo tâm trạng (UC02), người dùng mở tiếp video, nhạc hoặc tin; luồng này được thể hiện chi tiết ở Hình 4.6.

### 4.4. Use Case phân rã

**Hình 3.2 — Use Case phân hệ Video**

```plantuml
@startuml UC_Video
left to right direction
skinparam packageStyle rectangle
actor "Người dùng" as User
actor "YouTube\nIFrame Player" as YT
actor "Ứng dụng YouTube /\nTrình duyệt" as Ext

rectangle "Phân hệ Video" {
  usecase "Xem danh mục video" as V1
  usecase "Xem video" as V2
  usecase "Phát / tạm dừng /\ntoàn màn hình" as V3
  usecase "Tạm dừng nhạc đang phát" as V4
  usecase "Ghi lịch sử khi\nphát thành công" as V5
  usecase "Lưu yêu thích" as V6
  usecase "Thử lại khi lỗi" as V7
  usecase "Mở trên YouTube" as V8
}
User --> V1
User --> V2
User --> V3
User --> V6
V2 ..> V4 : <<include>>
V2 ..> V5 : <<include>>
V3 ..> V2 : <<extend>>
V6 ..> V2 : <<extend>>
V7 ..> V2 : <<extend>>\nlỗi nhúng/mạng
V8 ..> V2 : <<extend>>\nlỗi 100/101/150
V2 --> YT
V8 --> Ext
@enduml
```

![UC_Video](diagrams/UC_Video.png)

**Hình 3.3 — Use Case phân hệ Âm nhạc**

```plantuml
@startuml UC_Music
left to right direction
skinparam packageStyle rectangle
actor "Người dùng" as User
actor "Hệ điều hành\nAndroid" as OS
actor "Bộ hẹn giờ" as Timer

rectangle "Phân hệ Âm nhạc" {
  usecase "Duyệt nhạc theo nhóm\n(Việt / US-UK / Offline)" as M1
  usecase "Phát bài hát" as M2
  usecase "Điều khiển phát\n(play, pause, tua, trước/sau)" as M3
  usecase "Đổi chế độ lặp / ngẫu nhiên" as M4
  usecase "Dùng mini player" as M5
  usecase "Nghe nền +\nthông báo media" as M6
  usecase "Tạo / đổi tên / xóa playlist" as M7
  usecase "Thêm / xóa bài\ntrong playlist" as M8
  usecase "Kiểm tra tên 1–50 ký tự" as M9
  usecase "Chặn bài trùng,\nchỉ nhận audio" as M10
  usecase "Phòng nghe: thêm / xóa\nbài trong hàng chờ" as M11
  usecase "Hẹn giờ 15/30/60 phút" as M12
  usecase "Tạm dừng khi\nmất audio focus" as M13
}
User --> M1
User --> M2
User --> M3
User --> M4
User --> M5
User --> M7
User --> M8
User --> M11
User --> M12
M2 ..> M1 : <<extend>>
M7 ..> M9 : <<include>>
M8 ..> M10 : <<include>>
M2 ..> M6 : <<include>>
OS --> M6
OS --> M13
Timer --> M12
@enduml
```

![UC_Music](diagrams/UC_Music.png)

**Hình 3.4 — Use Case phân hệ Tin tức**

```plantuml
@startuml UC_News
left to right direction
skinparam packageStyle rectangle
actor "Người dùng" as User
actor "VnExpress RSS" as RSS
actor "Trình duyệt hệ thống" as Browser

rectangle "Phân hệ Tin tức" {
  usecase "Chọn chuyên mục" as N1
  usecase "Xem danh sách tin\n(đọc cache)" as N2
  usecase "Làm mới tin\n(kéo xuống / nút)" as N3
  usecase "Tự làm mới khi cache\nquá 15 phút" as N4
  usecase "Xem tóm tắt tin" as N5
  usecase "Trích lược đoạn mở đầu\n(tối đa 3 câu, 120 từ)" as N6
  usecase "Lưu tin" as N7
  usecase "Đọc bài gốc" as N8
  usecase "Ghi lịch sử đọc" as N9
}
User --> N1
User --> N3
User --> N5
User --> N7
User --> N8
N1 ..> N2 : <<include>>
N4 ..> N2 : <<extend>>
N5 ..> N9 : <<include>>
N6 ..> N5 : <<extend>>
N3 --> RSS
N4 --> RSS
N6 --> RSS
N8 --> Browser
@enduml
```

![UC_News](diagrams/UC_News.png)

**Hình 3.5 — Use Case Thư viện cá nhân và Cài đặt**

```plantuml
@startuml UC_Library
left to right direction
skinparam packageStyle rectangle
actor "Người dùng" as User

rectangle "Thư viện và Cài đặt" {
  usecase "Xem nội dung đã lưu\n(lọc Video/Nhạc/Tin)" as L1
  usecase "Bỏ yêu thích" as L2
  usecase "Xem lịch sử" as L3
  usecase "Xóa lịch sử" as L4
  usecase "Đổi giao diện sáng/tối" as L5
  usecase "Sửa sở thích" as L6
  usecase "Xóa toàn bộ\ndữ liệu cá nhân" as L7
  usecase "Xác nhận thao tác" as L8
  usecase "Dừng media,\nhủy hẹn giờ" as L9
  usecase "Tìm kiếm nội dung" as L10
}
User --> L1
User --> L3
User --> L5
User --> L6
User --> L7
User --> L10
L2 ..> L1 : <<extend>>
L4 ..> L3 : <<extend>>
L4 ..> L8 : <<include>>
L7 ..> L8 : <<include>>
L7 ..> L9 : <<include>>
@enduml
```

![UC_Library](diagrams/UC_Library.png)

### 4.5. Đặc tả use case (bảng mẫu)

Mỗi use case chính nên có một bảng. Đã điền sẵn 6 use case cốt lõi theo đặc tả §7–8 và mã nguồn.

**UC04 — Xem video YouTube**

| Mục | Nội dung |
| --- | --- |
| Tác nhân | Người dùng; YouTube IFrame Player |
| Tiền điều kiện | Có `videoId` hợp lệ trong `assets/catalog.json`; có Internet |
| Kích hoạt | Chạm thẻ video ở Trang chủ, tab Video, Tìm kiếm hoặc Thư viện |
| Luồng chính | 1. Mở `VideoScreen`, gọi `PlaybackController.pause()` để dừng nhạc. 2. Tạo `YoutubePlayerController`, gọi `prepareVideo()`. 3. `cueVideoById` tải video (không tự phát). 4. Người dùng bấm phát. 5. Khi trạng thái `playing`: tạm dừng audio lần nữa và ghi lịch sử (một lần). 6. Người dùng thao tác hoặc lưu yêu thích. 7. Rời màn: đóng controller. |
| Luồng ngoại lệ | 3a. Lỗi nhúng (101/150), video bị xóa (100) hoặc mất mạng: hiện lý do, khóa điều khiển, nút **Thử lại** và **Mở YouTube**. 5a. App chuyển nền: `pauseVideo()`. |
| Hậu điều kiện | Không còn video phát khi rời màn; nhạc vẫn tạm dừng đến khi người dùng bấm phát |
| Liên kết | FR07–09, FR21, BR03, BR04 |

**UC05 — Nghe nhạc**

| Mục | Nội dung |
| --- | --- |
| Tác nhân | Người dùng; Hệ điều hành Android |
| Tiền điều kiện | Có ít nhất 1 audio trong `assets/audio/` |
| Kích hoạt | Chọn một bài ở tab Nhạc, Trang chủ hoặc playlist |
| Luồng chính | 1. `openContent` gọi `PlaybackController.load(danhSachAudio, index)`. 2. Dừng video và audio cũ. 3. Tạo hàng đợi `AudioSource` kèm `MediaItem`. 4. `setAudioSources`, tự phát. 5. Khi `playing` và `ready`: ghi lịch sử. 6. Lưu phiên (queue, bài, vị trí, repeat, shuffle) mỗi 5 giây và khi pause. 7. Mini player và thông báo media cập nhật cùng trạng thái. |
| Luồng ngoại lệ | 4a. File lỗi: “Bài này không phát được. Hãy chọn bài khác.” 6a. Cuộc gọi/mất focus/rút tai nghe: tạm dừng, không tự phát lại. 7a. Hết hàng đợi và không bật lặp: dừng. |
| Hậu điều kiện | Chỉ một nguồn có tiếng; phiên được lưu |
| Liên kết | FR10–12, FR14, FR21–22 |

**UC06 — Quản lý playlist**

| Mục | Nội dung |
| --- | --- |
| Tiền điều kiện | Đang ở danh sách nhạc, player hoặc Thư viện |
| Luồng chính | 1. Chọn **Thêm vào playlist**. 2. Nếu chưa có playlist: mở `PlaylistNameDialog` tạo mới. 3. Chọn playlist trong bottom sheet. 4. `AppDatabase.addToPlaylist` kiểm tra loại audio, kiểm tra trùng trong transaction, chèn với `sort_order` kế tiếp. 5. Thông báo “Đã thêm bài vào playlist”. |
| Ngoại lệ | 2a. Tên rỗng hoặc quá 50 ký tự sau trim: báo lỗi tại ô nhập. 4a. Bài đã có: “Bài đã có trong playlist.” 4b. Không phải audio: từ chối. |
| Hậu điều kiện | Dữ liệu ghi SQLite, còn sau khi tắt app; xóa playlist xóa `playlist_item` (cascade) nhưng không xóa audio |
| Liên kết | FR13, BR01, BR05 |

**UC08 — Đọc tin tức**

| Mục | Nội dung |
| --- | --- |
| Tác nhân | Người dùng; VnExpress RSS; Trình duyệt |
| Luồng chính | 1. Chọn chuyên mục. 2. Hiển thị cache; nếu cache quá 15 phút thì `NewsRepository.refresh` tải RSS (timeout 15 giây), parse, bỏ trùng, upsert, giữ tối đa 100 tin. 3. Chọn tin, mở `ArticleScreen`, ghi lịch sử. 4. `expandSummary` lấy tối đa 3 câu mở đầu từ trang gốc, gắn nhãn “Trích lược”. 5. Bấm lưu hoặc **Đọc bài gốc** (chỉ HTTPS). |
| Ngoại lệ | 2a. Lỗi mạng/XML/HTTP khác 200: giữ cache, hiện “Chưa tải được tin…”, không tự thử lại. 4a. Không trích được: giữ tóm tắt RSS. 5a. Không mở được trình duyệt: thông báo. |
| Liên kết | FR04–05, FR16–20, NFR04–05 |

**UC10 — Xóa toàn bộ dữ liệu cá nhân**

| Mục | Nội dung |
| --- | --- |
| Luồng chính | 1. Cài đặt, chọn **Xóa dữ liệu cá nhân**. 2. Hộp thoại liệt kê dữ liệu sẽ xóa. 3. Xác nhận. 4. `PlaybackController.clear()`: hủy hẹn giờ, dừng video/audio, xóa hàng đợi. 5. `AppController.reset()`: xóa `playlist_item`, `playlist`, `favorite`, `history`, `preference` trong một transaction. 6. Về màn Giới thiệu. |
| Ngoại lệ | 3a. Hủy: không thay đổi gì. |
| Hậu điều kiện | Catalog và audio mẫu vẫn còn; app như mới cài |
| Liên kết | FR06, BR05, NFR06 |

**UC12 — Khôi phục phiên khi mở lại app**

| Mục | Nội dung |
| --- | --- |
| Luồng chính | 1. `Bootstrap._init` mở database, nạp catalog, sở thích, theme. 2. `PlaybackController.init` đọc khóa `playback`. 3. Lọc ID còn tồn tại và là audio. 4. `load(..., autoPlay: false)` đặt đúng bài và vị trí. 5. Khôi phục repeat/shuffle. 6. Chỉ phát khi người dùng bấm. |
| Ngoại lệ | 2a. JSON hỏng: báo “Phiên nghe cũ không hợp lệ”, không xóa thư viện. Khởi động lỗi: nút **Thử lại**, dữ liệu không bị xóa. |
| Liên kết | FR22 |

---

## 5. Chương 4 — Thiết kế hệ thống

### 5.1. Kiến trúc tổng thể

**Hình 4.1 — Kiến trúc phân tầng**

```plantuml
@startuml Architecture
skinparam componentStyle rectangle
skinparam shadowing false

package "Presentation (lib/ui)" {
  [AppShell + 5 tab] as Shell
  [Home / Search / Onboarding] as HomeUI
  [VideoCatalog / VideoScreen] as VideoUI
  [Music / Player / Queue /\nListeningRoom / MiniPlayer] as MusicUI
  [News / Article] as NewsUI
  [Library / Playlists / Settings] as PersonalUI
}

package "State (lib/app, lib/playback)" {
  [AppController\n(ChangeNotifier)] as App
  [PlaybackController\n(ChangeNotifier)] as Play
}

package "Domain (lib/domain)" {
  [Content, Playlist,\nrankContent, validHttps,\nplaylistNameError] as Domain
}

package "Data (lib/data)" {
  [AppDatabase\n(sqflite)] as DB
  [NewsRepository\n(http + xml + html)] as News
}

database "SQLite\nchillhub.db" as SQL
folder "assets/\ncatalog.json, audio/*.wav" as Assets
cloud "VnExpress RSS" as RSS
cloud "YouTube IFrame API" as YT
node "Android OS\n(audio focus, notification)" as OS

Shell --> HomeUI
Shell --> VideoUI
Shell --> MusicUI
Shell --> NewsUI
Shell --> PersonalUI
HomeUI ..> App : Provider
MusicUI ..> Play : Provider
VideoUI ..> Play : Provider
NewsUI ..> App : Provider
PersonalUI ..> App : Provider
VideoUI --> YT
App --> DB
App --> News
App --> Domain
Play --> DB
Play --> Domain
News --> DB
News --> RSS
DB --> SQL
App --> Assets : nạp catalog
Play --> Assets : phát audio
Play --> OS : just_audio_background,\naudio_session
@enduml
```

![Architecture](diagrams/Architecture.png)

*Viết trong báo cáo:* widget không gọi SQLite hay HTTP trực tiếp; mọi thay đổi đi qua hai `ChangeNotifier` được cấp bằng `MultiProvider` trong `main.dart`. `PlaybackController` giữ **duy nhất một `AudioPlayer`** và tham chiếu tới player video hiện tại, nhờ vậy điều phối được âm thanh (NFR07, FR21).

### 5.2. Sơ đồ lớp

**Hình 4.2 — Class diagram các lớp chính**

```plantuml
@startuml ClassDiagram
skinparam classAttributeIconSize 0
hide empty members

enum ContentKind {
  video
  audio
  article
}

class Content {
  +id: String
  +kind: ContentKind
  +title: String
  +source: String
  +creator: String
  +uri: String
  +image: String
  +summary: String
  +summaryOrigin: String
  +tags: List<String>
  +category: String
  +published: DateTime?
  +toJson(): Map
  +{static} fromJson(Map): Content
}

class Playlist {
  +id: int
  +name: String
  +items: List<String>
}

class AppController <<ChangeNotifier>> {
  -_content: List<Content>
  +favorites: Set<String>
  +history: List<String>
  +playlists: List<Playlist>
  +preferences: List<String>
  +mood: String
  +dark: bool
  +onboarded: bool
  +loadingFeeds: Set<String>
  +feedErrors: Map<String, String>
  +init()
  +recommended(kind): List<Content>
  +setMood(value)
  +completeOnboarding(selected)
  +setDark(value)
  +toggleFavorite(c)
  +record(c)
  +refresh(category, force)
  +expandSummary(c): Content
  +playlist(name, id)
  +deletePlaylist(id)
  +addToPlaylist(id, c): bool
  +removeFromPlaylist(id, contentId)
  +clearHistory()
  +reset()
}

class PlaybackController <<ChangeNotifier>> {
  +audio: AudioPlayer
  +video: YoutubePlayerController?
  +queue: List<Content>
  +current: Content?
  +error: String?
  +loading: bool
  +sleepUntil: DateTime?
  -_generation: int
  +init(catalog)
  +load(tracks, index, start, autoPlay)
  +toggle()
  +pause()
  +next()
  +previous()
  +seek(position)
  +repeat()
  +shuffle()
  +jump(index)
  +enqueue(c): bool
  +removeQueued(id)
  +prepareVideo(controller)
  +save()
  +sleep(minutes)
  +clear()
}

class AppDatabase {
  +db: Database
  +{static} open(path): AppDatabase
  +upsert(items, feed)
  +all(): List<Content>
  +preference(key): String?
  +setPreference(key, value)
  +favorites(): Set<String>
  +favorite(id, save)
  +record(id)
  +history(): List<String>
  +clearHistory()
  +playlists(): List<Playlist>
  +savePlaylist(name, id)
  +deletePlaylist(id)
  +addToPlaylist(playlist, content): bool
  +removeFromPlaylist(playlist, id)
  +pruneFeed(feed)
  +reset()
}

class NewsRepository {
  +{static} feeds: Map<String, String>
  -_pending: Map<String, Future>
  +refresh(category, force)
  +{static} parseRss(source, category): List<Content>
  +expandSummary(article): Content
  +{static} openingParagraph(html): String
  +{static} parseDate(raw): DateTime?
}

Content --> ContentKind
AppController o-- "*" Content
AppController o-- "*" Playlist
AppController --> AppDatabase
AppController --> NewsRepository
NewsRepository --> AppDatabase
PlaybackController --> AppDatabase
PlaybackController o-- "*" Content : queue
PlaybackController ..> AppController : onHistory = reloadPersonal
@enduml
```

![ClassDiagram](diagrams/ClassDiagram.png)

### 5.3. Thiết kế cơ sở dữ liệu

**Hình 4.3 — ERD SQLite (theo `AppDatabase.open`)**

```plantuml
@startuml ERD
hide circle
skinparam linetype ortho

entity "content" as content {
  * id : TEXT <<PK>>
  --
  * kind : TEXT (video/audio/article)
  * body : TEXT (JSON của Content)
  feed : TEXT (chuyên mục RSS)
  * published : INTEGER
}

entity "favorite" as favorite {
  * content_id : TEXT <<PK, FK>>
  --
  * saved_at : TEXT (UTC ISO-8601)
}

entity "history" as history {
  * id : INTEGER <<PK>>
  --
  * content_id : TEXT <<FK>>
  * occurred_at : TEXT
}

entity "playlist" as playlist {
  * id : INTEGER <<PK>>
  --
  * name : TEXT CHECK 1..50 ký tự
}

entity "playlist_item" as item {
  * playlist_id : INTEGER <<PK, FK>> ON DELETE CASCADE
  * content_id : TEXT <<PK, FK>>
  --
  * sort_order : INTEGER
}

entity "preference" as pref {
  * key : TEXT <<PK>>
  --
  * value : TEXT
}

content ||--o| favorite
content ||--o{ history
content ||--o{ item
playlist ||--o{ item

note right of pref
  Các khóa đang dùng:
  interests, onboarded, theme,
  feed:<chuyên mục> (lần tải cuối),
  playback (queue, current, position,
  repeat, shuffle)
end note
@enduml
```

![ERD](diagrams/ERD.png)

*Điểm thiết kế nên nêu:* bật `PRAGMA foreign_keys`; khóa chính ghép `(playlist_id, content_id)` chặn trùng bài; `history` chỉ giữ 500 bản ghi gần nhất, xóa trong cùng transaction với lệnh ghi; `pruneFeed` giữ 100 tin mỗi feed nhưng **không xóa** tin đang được yêu thích, có trong lịch sử hoặc playlist; `upsert` dùng `ON CONFLICT DO UPDATE` để không phá khóa ngoại.

### 5.4. Sơ đồ điều hướng màn hình

**Hình 4.4 — Luồng màn hình**

```plantuml
@startuml Navigation
hide empty description
state "Bootstrap\n(khởi tạo)" as Bootstrap
state "Giới thiệu" as GioiThieu
state "Trang chủ" as TrangChu
state "Video" as Video
state "Nhạc" as Nhac
state "Tin tức" as TinTuc
state "Thư viện" as ThuVien
state "Tìm kiếm" as TimKiem
state "Cài đặt" as CaiDat
state "Xem video" as XemVideo
state "Đang phát" as Player
state "Phòng nghe" as PhongNghe
state "Hàng chờ" as HangCho
state "Tóm tắt tin" as TomTatTin
state "Danh sách playlist" as DanhSachPlaylist
state "Chi tiết playlist" as ChiTietPlaylist
state "Trình duyệt" as TrinhDuyet
state "Ứng dụng YouTube" as UngDungYouTube

[*] --> Bootstrap
Bootstrap --> GioiThieu : onboarded = false
Bootstrap --> TrangChu : onboarded = true
GioiThieu --> TrangChu : Tiếp tục / Bỏ qua
TrangChu --> Video : tab
TrangChu --> Nhac : tab
TrangChu --> TinTuc : tab
TrangChu --> ThuVien : tab
TrangChu --> TimKiem
TrangChu --> CaiDat
ThuVien --> CaiDat
Video --> XemVideo
Nhac --> Player
Nhac --> PhongNghe
Player --> HangCho
TinTuc --> TomTatTin
ThuVien --> DanhSachPlaylist
DanhSachPlaylist --> ChiTietPlaylist
CaiDat --> GioiThieu : Sửa sở thích / Xóa dữ liệu
TomTatTin --> TrinhDuyet : Đọc bài gốc
XemVideo --> UngDungYouTube : Mở YouTube
@enduml
```

![Navigation](diagrams/Navigation.png)

---

## 6. Sơ đồ hoạt động (Activity Diagram)

### 6.1. Khởi động và giới thiệu lần đầu

**Hình 4.5 — Activity: Khởi động ứng dụng**

```plantuml
@startuml Act_Startup
|Người dùng|
start
:Mở ứng dụng ChillHub;
|Hệ thống|
:Khởi tạo JustAudioBackground\n(kênh thông báo media);
:Mở SQLite chillhub.db\n(tạo bảng nếu lần đầu);
:Nạp assets/catalog.json\nvà upsert vào bảng content;
:Đọc sở thích, theme, trạng thái onboarded;
:Nạp yêu thích, lịch sử, playlist;
:PlaybackController.init\n- cấu hình audio session\n- khôi phục phiên ở trạng thái tạm dừng;
if (Khởi tạo thành công?) then (lỗi)
  :Hiển thị "Chưa khởi động được ChillHub.\nDữ liệu của bạn chưa bị xóa."\nkèm nút Thử lại;
  stop
else (có)
endif
if (Đã onboarded?) then (chưa)
  |Người dùng|
  :Xem giới thiệu;
  if (Chọn sở thích?) then (có)
    :Chọn các sở thích;
  else (bỏ qua)
  endif
  |Hệ thống|
  :Lưu interests và onboarded = true;
else (rồi)
endif
:Hiển thị AppShell (Trang chủ);
:Làm mới 3 feed RSS nếu cache quá 15 phút;
stop
@enduml
```

![Act_Startup](diagrams/Act_Startup.png)

### 6.2. Khám phá theo tâm trạng (BR02)

**Hình 4.6 — Activity: Gợi ý nội dung theo tâm trạng**

```plantuml
@startuml Act_Mood
|Người dùng|
start
:Chọn tâm trạng\n(Thư giãn / Tập trung / Năng động);
|Hệ thống|
:setMood(value);
repeat :Lấy loại nội dung tiếp theo\n(Video, Nhạc, Tin);
  :Lọc nội dung có thẻ trùng tâm trạng;
  if (Có nội dung khớp?) then (có)
    :Dùng danh sách đã lọc;
  else (không)
    :Dùng toàn bộ danh sách\n(gợi ý chung);
  endif
  :Tính điểm = 3 nếu khớp tâm trạng\n+ 2 nếu khớp ít nhất 1 sở thích;
  :Sắp xếp điểm giảm dần,\nhòa thì ngày mới hơn, rồi theo ID;
repeat while (Còn loại nội dung?) is (còn)
->hết;
:Hiển thị các hàng Video, Nhạc, Tin tức;
|Người dùng|
:Chạm một nội dung;
|Hệ thống|
switch (Loại nội dung?)
case (audio)
  :Nạp hàng đợi audio và mở Player;
case (video)
  :Mở màn Xem video;
case (article)
  :Mở màn Tóm tắt tin;
endswitch
stop
@enduml
```

![Act_Mood](diagrams/Act_Mood.png)

### 6.3. Xem video YouTube (có xử lý lỗi)

**Hình 4.7 — Activity: Xem video**

```plantuml
@startuml Act_Video
|Người dùng|
start
:Chạm vào thẻ video;
|Hệ thống|
:Mở VideoScreen;
:Tạm dừng audio đang phát;
:Tạo YoutubePlayerController\nvà đăng ký với PlaybackController;
:cueVideoById (tải, chưa phát);
|YouTube|
:Tải player nhúng;
|Hệ thống|
if (Tải player thành công?) then (lỗi 100/101/150, mạng)
  :Hiển thị lý do lỗi dễ hiểu,\nkhóa điều khiển phát;
  :Hiện nút Thử lại và Mở YouTube;
  if (Người dùng chọn?) then (Thử lại)
    :Tạo player mới, tải lại;
  else (Mở YouTube)
    :Mở youtube.com/watch?v=...\nbằng ứng dụng ngoài;
  endif
  stop
else (có)
endif
|Người dùng|
:Bấm phát;
|YouTube|
:Trạng thái playing;
|Hệ thống|
:Tạm dừng audio (kiểm tra lại);
if (Đã ghi lịch sử?) then (chưa)
  :Ghi lịch sử video;
else (rồi)
endif
|Người dùng|
:Xem, tua, toàn màn hình,\nlưu yêu thích;
:Rời màn hoặc chuyển app ra nền;
|Hệ thống|
:pauseVideo, đóng controller;
note right: Nhạc vẫn tạm dừng\ncho đến khi người dùng bấm phát
stop
@enduml
```

![Act_Video](diagrams/Act_Video.png)

### 6.4. Nghe nhạc và thêm vào playlist

**Hình 4.8 — Activity: Nghe nhạc**

```plantuml
@startuml Act_Music
|Người dùng|
start
:Chọn một bài hát;
|Hệ thống|
:Tăng generation, loading = true;
:Tạm dừng video và audio cũ;
:Tạo hàng đợi AudioSource + MediaItem;
:setAudioSources(initialIndex);
if (Nạp thành công?) then (có)
  :Phát audio;
  :Cập nhật mini player,\nthông báo media;
  :Ghi lịch sử khi playing và ready;
  note right
    Chạy song song suốt phiên nghe:
    mỗi 5 giây lưu phiên
    (queue, bài, vị trí, repeat, shuffle)
  end note
  |Người dùng|
  :Play/Pause, tua, trước/sau,\nlặp, ngẫu nhiên;
  |Hệ thống|
  :Cập nhật player và lưu phiên;
  if (Hết hàng đợi?) then (có, không lặp)
    :Dừng phát;
  else (còn hoặc đang lặp)
    :Chuyển bài tiếp theo;
  endif
else (lỗi)
  :Hiện "Không mở được audio.\nThử bài khác";
endif
stop
@enduml
```

![Act_Music](diagrams/Act_Music.png)

**Hình 4.9 — Activity: Thêm bài vào playlist**

```plantuml
@startuml Act_Playlist
|Người dùng|
start
:Chọn "Thêm vào playlist";
|Hệ thống|
if (Đã có playlist?) then (chưa)
  repeat
    |Người dùng|
    :Nhập tên playlist;
    |Hệ thống|
    :Trim, đếm ký tự;
  repeat while (Tên 1–50 ký tự?) is (không hợp lệ, báo lỗi)
  ->hợp lệ;
  :INSERT playlist;
else (có)
endif
:Hiển thị bottom sheet danh sách playlist;
|Người dùng|
:Chọn playlist đích;
|Hệ thống|
if (Nội dung là audio?) then (không)
  :Từ chối: "Playlist chỉ nhận audio";
  stop
else (có)
endif
:Bắt đầu transaction;
if (Bài đã có trong playlist?) then (có)
  :Kết thúc transaction, không ghi;
  :Thông báo "Bài đã có trong playlist.";
else (chưa)
  :sort_order = MAX + 1;
  :INSERT playlist_item;
  :Commit;
  :Thông báo "Đã thêm bài vào playlist";
endif
:reloadPersonal() cập nhật giao diện;
stop
@enduml
```

![Act_Playlist](diagrams/Act_Playlist.png)

### 6.5. Đọc tin tức và làm mới RSS

**Hình 4.10 — Activity: Làm mới tin RSS**

```plantuml
@startuml Act_RSS
|Người dùng|
start
:Mở tab Tin tức hoặc kéo để làm mới;
|Hệ thống|
if (Chuyên mục đang tải?) then (có)
  :Bỏ qua, dùng request đang chạy;
  stop
else (không)
endif
:Đánh dấu loading, xóa lỗi cũ;
if (force hoặc cache quá 15 phút?) then (không)
  :Giữ cache hiện có;
else (có)
  |VnExpress|
  :GET feed RSS (timeout 15 giây);
  |Hệ thống|
  if (HTTP 200 và là RSS hợp lệ?) then (có)
    :Parse item: bỏ tin thiếu tiêu đề\nhoặc link không HTTPS;
    :Bỏ trùng theo guid/link;
    :Giữ đoạn trích lược đã có;
    :Upsert vào content;
    :pruneFeed: giữ 100 tin,\ntrừ tin đã lưu/lịch sử/playlist;
    :Lưu thời điểm tải thành công;
  else (lỗi mạng, XML, timeout)
    :Giữ nguyên cache;
    :Hiện "Chưa tải được tin.\nKiểm tra kết nối rồi thử lại";
  endif
endif
:Bỏ loading, cập nhật danh sách;
stop
@enduml
```

![Act_RSS](diagrams/Act_RSS.png)

**Hình 4.11 — Activity: Xem tóm tắt và mở bài gốc**

```plantuml
@startuml Act_Article
|Người dùng|
start
:Chạm một tin;
|Hệ thống|
:Mở ArticleScreen;
fork
  :Ghi lịch sử đọc;
fork again
  if (Đã có trích lược\nhoặc URL không phải bài vnexpress.net?) then (có)
    :Dùng tóm tắt hiện tại;
  else (không)
    :GET trang bài gốc (15 giây);
    :Lấy tối đa 3 câu, 120 từ\ntừ đoạn mở đầu;
    if (Dài hơn tóm tắt RSS?) then (có)
      :Lưu summaryOrigin = article;
    else (không)
      :Giữ tóm tắt RSS;
    endif
  endif
end fork
:Hiển thị tiêu đề, nguồn, ngày,\nảnh (hoặc ảnh thay thế), tóm tắt;
|Người dùng|
if (Thao tác?) then (Lưu tin)
  |Hệ thống|
  :toggleFavorite, ghi bảng favorite;
else (Đọc bài gốc)
  |Hệ thống|
  :launchUrl ở trình duyệt hệ thống;
  if (Mở được?) then (có)
    :Chuyển sang trình duyệt;
  else (không)
    :Thông báo "Không mở được trình duyệt";
  endif
endif
stop
@enduml
```

![Act_Article](diagrams/Act_Article.png)

### 6.6. Điều phối âm thanh khi có sự kiện hệ thống

**Hình 4.12 — Activity: Xử lý audio focus và vòng đời app**

```plantuml
@startuml Act_AudioFocus
|Android OS|
start
:Phát sinh sự kiện hệ thống;
|Hệ thống|
switch (Loại sự kiện?)
case (Cuộc gọi đến / mất focus)
  :Nhận interruptionEventStream (begin);
  :pause() và lưu phiên;
  :Không tự phát lại sau cuộc gọi;
case (Rút tai nghe)
  :Nhận becomingNoisyEventStream;
  :pause() và lưu phiên;
case (App chuyển nền)
  :didChangeAppLifecycleState;
  :pauseVideo() và lưu phiên;
  :Audio tiếp tục phát nền\nqua just_audio_background;
case (Khóa màn hình)
  :Thông báo media điều khiển\ncùng một AudioPlayer;
endswitch
stop
@enduml
```

![Act_AudioFocus](diagrams/Act_AudioFocus.png)

### 6.7. Hẹn giờ và xóa dữ liệu

**Hình 4.13 — Activity: Hẹn giờ dừng nhạc**

```plantuml
@startuml Act_Sleep
|Người dùng|
start
:Mở Player, chọn hẹn giờ;
|Hệ thống|
:Hủy timer cũ (nếu có);
if (Lựa chọn?) then (15 / 30 / 60 phút)
  :sleepUntil = now + số phút;
  :Tạo Timer;
  :Hiển thị thời gian còn lại;
  |Bộ hẹn giờ|
  :Đến hạn;
  |Hệ thống|
  :sleepUntil = null;
  :pause() và lưu phiên;
else (Hủy)
  :sleepUntil = null;
endif
stop
@enduml
```

![Act_Sleep](diagrams/Act_Sleep.png)

**Hình 4.14 — Activity: Xóa toàn bộ dữ liệu cá nhân**

```plantuml
@startuml Act_Reset
|Người dùng|
start
:Cài đặt → Xóa dữ liệu cá nhân;
|Hệ thống|
:Hiện hộp thoại liệt kê dữ liệu sẽ xóa;
|Người dùng|
if (Xác nhận?) then (Hủy)
  stop
else (Đồng ý)
endif
|Hệ thống|
:PlaybackController.clear()\n- hủy hẹn giờ\n- dừng video, audio\n- xóa hàng đợi;
:Transaction xóa playlist_item, playlist,\nfavorite, history, preference;
:Đặt lại tâm trạng, theme tối,\nonboarded = false;
:Giữ catalog và audio mẫu;
:Quay về màn Giới thiệu;
stop
@enduml
```

![Act_Reset](diagrams/Act_Reset.png)

---

## 7. Sơ đồ tuần tự (Sequence Diagram)

### 7.1. Khởi động và khôi phục phiên

**Hình 4.15 — Sequence: Khởi động app**

```plantuml
@startuml Seq_Startup
autonumber
actor "Người dùng" as U
participant "Bootstrap" as B
participant "JustAudioBackground" as JAB
participant "AppDatabase" as DB
participant "AppController" as App
participant "PlaybackController" as P
participant "AudioSession" as AS
participant "AudioPlayer" as AP
participant "ChillHubApp" as Root

U -> B : Mở ứng dụng
B -> JAB : init(channelId "vn.chillhub.audio")
B -> DB : open() — tạo bảng nếu chưa có
create App
B -> App : new AppController(db, NewsRepository(db))
B -> App : init()
App -> App : đọc assets/catalog.json
App -> DB : upsert(catalog)
App -> DB : all()
App -> DB : preference(interests, theme, onboarded)
App -> DB : favorites(), history(), playlists()
create P
B -> P : new PlaybackController(db)
B -> P : init(app.content)
P -> AS : configure(music)
P -> AS : lắng nghe interruption, becomingNoisy
P -> DB : preference("playback")
alt Có phiên cũ hợp lệ
  P -> P : lọc ID còn tồn tại và là audio
  P -> AP : setAudioSources(queue, index, position)
  note right : autoPlay = false\n(khôi phục ở trạng thái tạm dừng)
  P -> AP : setLoopMode, setShuffleModeEnabled
else JSON hỏng
  P -> P : error = "Phiên nghe cũ không hợp lệ"
end
B -> Root : MultiProvider(app, playback)
alt onboarded = false
  Root --> U : Màn Giới thiệu
else onboarded = true
  Root --> U : AppShell — Trang chủ
  Root -> App : refresh(3 chuyên mục)
end
@enduml
```

![Seq_Startup](diagrams/Seq_Startup.png)

### 7.2. Phát nhạc

**Hình 4.16 — Sequence: Chọn bài và phát nhạc**

```plantuml
@startuml Seq_PlayAudio
autonumber
actor "Người dùng" as U
participant "MusicScreen" as UI
participant "PlaybackController" as P
participant "YoutubePlayerController" as V
participant "AudioPlayer\n(just_audio)" as AP
participant "AppDatabase" as DB
participant "AppController" as App
participant "Thông báo media\nAndroid" as N

U -> UI : Chạm bài hát
UI -> P : load(danhSachAudio, index)
P -> P : ++generation, loading = true
P -> V : pauseVideo()
P -> AP : pause()
P -> AP : setAudioSources(sources, initialIndex)
AP --> P : ok
P -> P : loading = false
P -> AP : play()
P -> DB : save() — lưu phiên
AP -> N : cập nhật MediaItem
AP --> P : playerStateStream(playing, ready)
P -> DB : record(contentId)
P -> App : onHistory() = reloadPersonal()
App -> DB : favorites(), history(), playlists()
P --> UI : notifyListeners()
UI --> U : Player và MiniPlayer cập nhật

loop Mỗi 5 giây
  P -> DB : save() — queue, current, position, repeat, shuffle
end

alt File audio lỗi
  AP --> P : errorStream
  P --> UI : error = "Bài này không phát được..."
end
@enduml
```

![Seq_PlayAudio](diagrams/Seq_PlayAudio.png)

### 7.3. Mở video khi đang nghe nhạc (điều phối âm thanh — FR21)

**Hình 4.17 — Sequence: Chuyển từ audio sang video**

```plantuml
@startuml Seq_Video
autonumber
actor "Người dùng" as U
participant "VideoScreen" as VS
participant "PlaybackController" as P
participant "AudioPlayer" as AP
participant "YoutubePlayerController" as YC
participant "YouTube\nIFrame API" as YT
participant "AppController" as App
participant "AppDatabase" as DB

note over AP : Nhạc đang phát
U -> VS : Chạm thẻ video
VS -> P : pause()
P -> AP : pause()
P -> DB : save()
create YC
VS -> YC : new YoutubePlayerController(showControls, fullscreen)
VS -> P : prepareVideo(controller)
P -> P : ++generation, video = controller
VS -> YC : cueVideoById(videoId)
YC -> YT : tải player (chưa phát)
alt Tải thành công
  YT --> VS : player sẵn sàng
  U -> YC : Bấm phát
  YC -> YT : playVideo
  YT --> VS : stream: playerState = playing
  VS -> P : pause() — kiểm tra lại, tránh chồng tiếng
  opt Chưa ghi lịch sử
    VS -> App : record(video)
    App -> DB : record(id)
  end
else Lỗi 100/101/150 hoặc mạng
  YT --> VS : hasError / onWebResourceError
  VS --> U : Lý do lỗi + Thử lại + Mở YouTube
end

== Người dùng bấm phát nhạc lại ==
U -> P : toggle()
P -> YC : pauseVideo()
P -> AP : play()

== Rời màn video ==
U -> VS : Back
VS -> P : video = null
VS -> YC : close()
@enduml
```

![Seq_Video](diagrams/Seq_Video.png)

### 7.4. Thêm bài vào playlist

**Hình 4.18 — Sequence: Thêm vào playlist**

```plantuml
@startuml Seq_Playlist
autonumber
actor "Người dùng" as U
participant "choosePlaylist()" as UI
participant "PlaylistNameDialog" as D
participant "AppController" as App
participant "AppDatabase" as DB
database "SQLite" as SQL

U -> UI : "Thêm vào playlist"
opt Chưa có playlist
  UI -> D : editPlaylist()
  U -> D : Nhập tên
  D -> D : playlistNameError(name)
  alt Tên không hợp lệ
    D --> U : "Tên cần từ 1–50 ký tự."
  else Hợp lệ
    D -> App : playlist(name.trim())
    App -> DB : savePlaylist(name)
    DB -> SQL : INSERT playlist
    App -> DB : playlists()
  end
end
UI --> U : Bottom sheet các playlist
U -> UI : Chọn playlist
UI -> App : addToPlaylist(id, content)
App -> DB : addToPlaylist(id, content)
alt content.kind khác audio
  DB --> App : ArgumentError("Playlist chỉ nhận audio.")
else Là audio
  DB -> SQL : BEGIN TRANSACTION
  DB -> SQL : SELECT playlist_item theo (playlist_id, content_id)
  alt Đã tồn tại
    DB --> App : false
  else Chưa có
    DB -> SQL : SELECT MAX(sort_order) + 1
    DB -> SQL : INSERT playlist_item
    DB -> SQL : COMMIT
    DB --> App : true
  end
end
App -> DB : reloadPersonal()
App --> UI : added
UI --> U : "Đã thêm bài vào playlist" /\n"Bài đã có trong playlist."
@enduml
```

![Seq_Playlist](diagrams/Seq_Playlist.png)

### 7.5. Làm mới tin RSS

**Hình 4.19 — Sequence: Làm mới tin**

```plantuml
@startuml Seq_RSS
autonumber
actor "Người dùng" as U
participant "NewsScreen" as UI
participant "AppController" as App
participant "NewsRepository" as NR
participant "AppDatabase" as DB
participant "VnExpress RSS" as RSS

U -> UI : Kéo để làm mới
UI -> App : refresh(category, force: true)
alt Chuyên mục đang tải
  App --> UI : return (không tạo request trùng)
else Chưa tải
  App -> App : loadingFeeds.add, feedErrors.remove
  App --> UI : notifyListeners (hiện loading)
  App -> NR : refresh(category, force)
  NR -> NR : _pending.putIfAbsent (gộp request)
  NR -> DB : preference("feed:category")
  alt Không force và cache dưới 15 phút
    NR --> App : return
  else Cần tải
    NR -> RSS : GET .rss (timeout 15 giây)
    alt HTTP 200
      RSS --> NR : XML
      NR -> NR : parseRss() — lọc HTTPS, bỏ trùng guid,\ngắn thẻ tâm trạng theo chuyên mục
      NR -> DB : all() — giữ trích lược cũ
      NR -> DB : upsert(items, feed)
      NR -> DB : pruneFeed(category)
      NR -> DB : setPreference("feed:category", now)
      NR --> App : ok
      App -> DB : all()
    else Lỗi, timeout hoặc XML sai
      NR --> App : Exception
      App -> App : feedErrors[category] = "Chưa tải được tin..."
      note right : Cache cũ được giữ nguyên
    end
  end
  App -> App : loadingFeeds.remove
  App --> UI : notifyListeners
end
UI --> U : Danh sách tin hoặc thông báo lỗi
@enduml
```

![Seq_RSS](diagrams/Seq_RSS.png)

### 7.6. Đọc tóm tắt và mở bài gốc

**Hình 4.20 — Sequence: Đọc tin**

```plantuml
@startuml Seq_Article
autonumber
actor "Người dùng" as U
participant "ArticleScreen" as AS
participant "AppController" as App
participant "NewsRepository" as NR
participant "AppDatabase" as DB
participant "Trang bài VnExpress" as Web
participant "Trình duyệt\n(url_launcher)" as BR

U -> AS : Chạm tin
AS -> App : record(article)
App -> DB : record(id) — giữ 500 bản ghi
AS -> App : expandSummary(article)
App -> NR : expandSummary(article)
alt Đã trích lược hoặc URL không hợp lệ
  NR --> App : article
else Cần trích lược
  NR -> Web : GET bài gốc (15 giây)
  Web --> NR : HTML
  NR -> NR : openingParagraph() — tối đa 3 câu, 120 từ
  NR -> DB : upsert(summaryOrigin = "article")
  NR --> App : expanded
end
App --> AS : nội dung hiển thị
AS --> U : Tiêu đề, nguồn, ngày, ảnh, nhãn "Trích lược"
opt Lưu tin
  U -> AS : Bấm lưu
  AS -> App : toggleFavorite(article)
  App -> DB : favorite(id, true)
end
opt Đọc bài gốc
  U -> AS : "Đọc bài gốc"
  AS -> BR : launchUrl(https, externalApplication)
  BR --> U : Mở trang nhà xuất bản
end
@enduml
```

![Seq_Article](diagrams/Seq_Article.png)

### 7.7. Cuộc gọi đến và rút tai nghe

**Hình 4.21 — Sequence: Audio focus**

```plantuml
@startuml Seq_Interrupt
autonumber
participant "Android OS" as OS
participant "AudioSession" as AS
participant "PlaybackController" as P
participant "AudioPlayer" as AP
participant "AppDatabase" as DB
participant "MiniPlayer /\nThông báo media" as UI

note over AP : Đang phát nhạc
OS -> AS : Cuộc gọi đến (mất audio focus)
AS -> P : interruptionEventStream(begin = true)
P -> AP : pause()
P -> DB : save()
P -> UI : notifyListeners (hiện nút Phát)
OS -> AS : Kết thúc cuộc gọi
note right of P : Không tự phát lại (BR04)

OS -> AS : Rút tai nghe
AS -> P : becomingNoisyEventStream
P -> AP : pause()
P -> DB : save()
P -> UI : notifyListeners
@enduml
```

![Seq_Interrupt](diagrams/Seq_Interrupt.png)

### 7.8. Hẹn giờ và xóa dữ liệu

**Hình 4.22 — Sequence: Hẹn giờ dừng nhạc**

```plantuml
@startuml Seq_Sleep
autonumber
actor "Người dùng" as U
participant "PlayerScreen" as UI
participant "PlaybackController" as P
participant "Timer" as T
participant "AudioPlayer" as AP

U -> UI : Chọn 30 phút
UI -> P : sleep(30)
P -> P : hủy _sleepTimer cũ
P -> P : sleepUntil = now + 30 phút
create T
P -> T : Timer(30 phút)
P --> UI : hiển thị thời gian còn lại
... 30 phút sau ...
T -> P : callback
P -> P : sleepUntil = null
P -> AP : pause()
P --> UI : notifyListeners
@enduml
```

![Seq_Sleep](diagrams/Seq_Sleep.png)

**Hình 4.23 — Sequence: Xóa toàn bộ dữ liệu cá nhân**

```plantuml
@startuml Seq_Reset
autonumber
actor "Người dùng" as U
participant "SettingsScreen" as S
participant "PlaybackController" as P
participant "AppController" as App
participant "AppDatabase" as DB
participant "ChillHubApp" as Root

U -> S : "Xóa dữ liệu cá nhân"
S --> U : confirm() liệt kê dữ liệu sẽ xóa
alt Hủy
  U -> S : Hủy
else Đồng ý
  U -> S : Đồng ý
  S -> P : clear()
  P -> P : hủy sleep timer, ++generation
  P -> P : pauseVideo, audio.stop, clearAudioSources
  S -> App : reset()
  App -> DB : reset()
  DB -> DB : TRANSACTION xóa playlist_item, playlist,\nfavorite, history, preference
  App -> App : preferences = [], tâm trạng mặc định,\ndark = true, onboarded = false
  App -> DB : reloadPersonal()
  App --> Root : notifyListeners
  S -> S : popUntil(first)
  Root --> U : Màn Giới thiệu
end
@enduml
```

![Seq_Reset](diagrams/Seq_Reset.png)

---

## 8. Chương 5 — Hiện thực

### 8.1. Cấu trúc thư mục

```text
lib/
├── main.dart                        Bootstrap, MultiProvider, theme Material 3
├── domain/models.dart               Content, Playlist, rankContent (BR02), validHttps
├── domain/youtube_failure.dart      Phân loại lỗi YouTube 2/5/100/101/150/153
├── data/database.dart               AppDatabase — 6 bảng SQLite
├── data/news_repository.dart        RSS, parse ngày RFC-822, trích lược bài gốc
├── app/app_controller.dart          Trạng thái nội dung, thư viện, tin
├── playback/playback_controller.dart  Một AudioPlayer, điều phối video, hẹn giờ
└── ui/                              shell, media, news, personal, listening_room, components
assets/                              catalog.json, 12 file WAV tự tạo, báo cáo metadata
test/                                domain, news, database, widget, bridge YouTube web
android/                             Cấu hình Android 10+, media service, Gradle
```

### 8.2. Điểm kỹ thuật nên trình bày

1. **Điều phối âm thanh bằng `_generation`:** mỗi lần `load` hoặc `prepareVideo` tăng bộ đếm; kết quả của thao tác cũ bị bỏ qua nếu đã có thao tác mới, tránh hai nguồn phát cùng lúc khi người dùng bấm nhanh.
2. **Gộp request RSS:** `_pending.putIfAbsent` bảo đảm mỗi chuyên mục chỉ có một request đang chạy (NFR04).
3. **Không mất cache khi lỗi:** chỉ `upsert` sau khi parse xong toàn bộ response.
4. **Toàn vẹn dữ liệu:** khóa ngoại, khóa chính ghép, `CHECK` độ dài tên, transaction khi thêm playlist và ghi lịch sử.
5. **Khôi phục phiên an toàn:** lọc ID không còn, chỉ nhận audio, `autoPlay: false`.
6. **Bảo mật:** chỉ mở URL HTTPS không chứa thông tin đăng nhập (`validHttps`); không render HTML từ RSS; không có secret trong repo.
7. **Accessibility:** vùng chạm tối thiểu 48 dp trong `appTheme`, hỗ trợ cỡ chữ 130%.

### 8.3. Ảnh chụp màn hình

Đã có sẵn trong `presentation/mobile-screenshots/`. Gợi ý gán hình:

| Hình | File | Màn hình |
| --- | --- | --- |
| 5.1 | `01-trang-chu.jpg` | SCR02 Trang chủ theo tâm trạng |
| 5.2 | `02-video.jpg` | SCR04 Danh sách video |
| 5.3 | `13-chi-tiet-video-youtube.jpg` | SCR05 Xem video |
| 5.4 | `03-nhac-viet.jpg`, `04-nhac-us-uk.jpg`, `07-nhac-offline.jpg` | SCR06 Thư viện nhạc |
| 5.5 | `08-player-audio-hen-gio.jpg` | SCR07 Đang phát và hẹn giờ |
| 5.6 | `05-radio-youtube.jpg`, `06-hang-cho-ca-nhan.jpg` | Phòng nghe, hàng chờ |
| 5.7 | `09-tin-tuc-rss.jpg` | SCR09 Tin tức |
| 5.8 | `10-tom-tat-bai-bao.jpg` | SCR10 Tóm tắt tin |
| 5.9 | `11-thu-vien-lich-su.jpg` | SCR11 Thư viện cá nhân |
| 5.10 | `12-cai-dat.jpg` | SCR12 Cài đặt |

Nên chụp thêm trên emulator Android: **màn Giới thiệu**, **hộp thoại tạo playlist báo lỗi tên**, **thông báo media trên màn khóa**, **màn lỗi video (150)**. Kiểm tra lại nguồn gốc ảnh trong `presentation/mobile-screenshots/README.md` (chụp từ Android hay từ trình duyệt) và ghi đúng trong chú thích.

---

## 9. Chương 6 — Kiểm thử

### 9.1. Kế hoạch kiểm thử (từ đặc tả §13)

| Ca | Thao tác và kết quả cần đạt | Yêu cầu | Kết quả (điền khi chạy) |
| --- | --- | --- | --- |
| T01 | Cài mới, chọn/bỏ qua sở thích, đóng mở lại | FR01 | |
| T02 | Đổi 3 tâm trạng, kiểm tra thứ tự gợi ý | FR02 | |
| T03 | Tìm có/không có kết quả, đổi bộ lọc | FR03 | |
| T04 | Lưu/bỏ lưu, phát nhạc, mở tin, khởi động lại | FR04–05, 22 | |
| T05 | Đổi theme, sửa sở thích, hủy rồi xác nhận xóa | FR06 | |
| T06 | Phát video hợp lệ, toàn màn hình | FR07–08 | |
| T07 | Video bị chặn nhúng, tắt mạng | FR09, 20 | |
| T08 | Phát/tua/trước/sau, repeat, shuffle | FR10–12 | |
| T09 | Tên playlist 0/1/50/51 ký tự, thêm trùng, xóa | FR13, 22 | |
| T10 | Đổi tab, khóa màn hình, thông báo media | FR14 | |
| T11 | Hẹn giờ đến hạn / hủy | FR15 | |
| T12 | Tải 3 feed, XML lỗi, thiếu ngày/ảnh | FR16–18 | |
| T13 | Mở link gốc hợp lệ / không hợp lệ | FR19 | |
| T14 | Offline: nhạc assets, mục đã lưu | FR20 | |
| T15 | Nhạc ↔ video không chồng tiếng; gọi đến/rút tai nghe | FR21 | |

### 9.2. Kiểm thử tự động có trong dự án

| File | Nội dung |
| --- | --- |
| `test/domain_test.dart` | Điểm gợi ý BR02 và tie-break, tên playlist, HTTPS, roundtrip JSON |
| `test/news_test.dart` | Ngày RSS theo múi giờ, bỏ trùng, thiếu ảnh/ngày, nguồn không phải RSS |
| `test/database_test.dart` | Transaction, chặn trùng, chỉ audio, history 500, giữ cache khi RSS lỗi |
| `test/playlist_widget_test.dart` | Form tên playlist ở 360 dp, chữ 130% |
| `test/web_youtube_bridge_test.cjs` | Bridge YouTube web: origin, videoId, autoplay, xác nhận pause |

Lệnh chạy:

```powershell
flutter analyze
```

```powershell
flutter test
```

```powershell
node --test test/web_youtube_bridge_test.cjs
```

### 9.3. Trạng thái kiểm chứng — ghi trung thực

Theo `VERIFICATION.md` và `README.md` (đọc lại trước khi nộp vì trạng thái có thể đã thay đổi):

- **Đã có bằng chứng:** `flutter analyze` không còn lỗi; `flutter build apk --debug` thành công, APK cài và mở được tới Trang chủ trên emulator Pixel 6 / API 36 (03/12/2026); bản Flutter Web chạy trên Chrome (phát nhạc, RSS thật, trích lược, khôi phục phiên); test bridge Node đạt 12/12; kiểm tra tài nguyên/schema bằng Python đạt.
- **Chưa có bằng chứng:** bộ `flutter test` native chưa có kết quả PASS vì môi trường Windows chặn `flutter_tester.exe`; chưa nghiệm thu trên điện thoại thật; chưa kiểm tra đầy đủ phát nền, cuộc gọi, audio focus; chưa đo NFR01–03.

> Trong báo cáo chỉ ghi “Đạt” cho ca nào nhóm **đã tự chạy và có ảnh hoặc log minh chứng**. Ca chưa chạy ghi “Chưa kiểm thử” kèm lý do.

---

## 10. Chương 7 — Kết luận

**Kết quả đạt được:** hoàn thành 3 module bắt buộc trên một ứng dụng Flutter; cá nhân hóa theo tâm trạng và sở thích; thư viện, playlist, lịch sử lưu SQLite; điều phối âm thanh; hẹn giờ (mức Nên có); phòng nghe với hàng chờ cá nhân và chế độ radio (mở rộng).

**Hạn chế:** một số video YouTube bị chủ sở hữu chặn nhúng (lỗi 101/150), app chỉ có thể chuyển sang mở YouTube; audio mẫu là bản tổng hợp 24 giây; chưa nghiệm thu trên thiết bị thật và chưa đo hiệu năng; tin tức phụ thuộc cấu trúc RSS/HTML của VnExpress.

**Hướng phát triển:** tài khoản và đồng bộ đa thiết bị; mở rộng nguồn tin và catalog; gợi ý dựa trên lịch sử; gói giải trí ngắn; backend quản lý nội dung.

---

## 11. Tài liệu tham khảo (định dạng IEEE)

1. Google Developers, “YouTube IFrame Player API Reference.” https://developers.google.com/youtube/iframe_api_reference
2. “youtube_player_iframe,” pub.dev. https://pub.dev/packages/youtube_player_iframe
3. Flutter, “Guide to app architecture.” https://docs.flutter.dev/app-architecture
4. Flutter, “Persist data with SQLite.” https://docs.flutter.dev/cookbook/persistence/sqlite
5. “just_audio,” pub.dev. https://pub.dev/packages/just_audio
6. “just_audio_background,” pub.dev. https://pub.dev/packages/just_audio_background
7. “audio_session,” pub.dev. https://pub.dev/packages/audio_session
8. “provider,” pub.dev. https://pub.dev/packages/provider
9. VnExpress, “RSS.” https://vnexpress.net/rss
10. Android Developers, “Manage audio focus.” https://developer.android.com/media/optimize/audio-focus

---

## 12. Checklist trước khi nộp

- [ ] Render đủ 28 hình: 5 use case, 4 thiết kế (kiến trúc, lớp, ERD, điều hướng), 10 activity, 9 sequence; đánh số khớp danh mục hình.
- [ ] Mỗi use case chính có bảng đặc tả; mỗi sơ đồ có 2–4 câu giải thích bên dưới.
- [ ] Bảng FR có cột “Hiện thực trong mã” để giảng viên đối chiếu.
- [ ] Ảnh chụp màn hình thật từ emulator/điện thoại, không dùng ảnh prototype HTML cho phần kết quả.
- [ ] Bảng kiểm thử điền kết quả thật, ghi rõ thiết bị, phiên bản Android, ngày chạy.
- [ ] Phụ lục hướng dẫn cài đặt lấy từ `README.md` (APK tại `build/app/outputs/flutter-apk/app-debug.apk`).
- [ ] Ghi nguồn nội dung: video nhúng YouTube, audio tự tạo bằng `tool/prepare_assets.py`, tin RSS VnExpress.
- [ ] Phân công công việc từng thành viên (nếu khoa yêu cầu).
