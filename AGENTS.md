# Hướng dẫn cho agent — ChillHub

## Ngữ cảnh và thứ tự ưu tiên

- Giữ nguyên các quy tắc riêng, kiến trúc, quy ước mã nguồn và design system hiện có của dự án. Đọc hướng dẫn trong thư mục đang sửa, tài liệu sản phẩm, `PRODUCT.md`, `DESIGN.md`, tokens và component hiện hữu nếu có trước khi thay đổi.
- Tuân thủ hướng dẫn cấp cao hơn và yêu cầu cụ thể của người dùng. Trong phạm vi đó, ưu tiên quy tắc và design system của dự án trước các gợi ý mặc định của skill; không tự thay phong cách, stack hay thư viện chỉ vì skill đề xuất.
- Tài liệu sản phẩm gốc: `ChillHub_Dac_ta_va_Y_tuong_v1.0.docx`. Ứng dụng Flutter Android nằm ở gốc (`lib/`, `android/`, `pubspec.yaml`); prototype cũ ở `design-demos/`. Đọc `PRODUCT.md`, `README.md` và `VERIFICATION.md` để biết phạm vi, lệnh chạy và giới hạn kiểm chứng. Không coi mã nguồn hoặc kiểm tra tĩnh là bằng chứng build/test Flutter đã đạt.

## Chọn và phối hợp skill

Đọc `SKILL.md` của skill được chọn trước khi áp dụng, rồi chỉ đọc reference cần cho tác vụ. Thông báo ngắn gọn skill đang sử dụng. Không nạp toàn bộ danh mục ECC hoặc toàn bộ reference thiết kế.

| Bộ skill | Khi dùng và vai trò |
| --- | --- |
| **ECC** (`ecc:*`) | Dùng các skill phù hợp cho lập trình, sửa lỗi, review và kiểm chứng. Chọn theo tác vụ và stack thực tế: ví dụ `coding-standards` cho chất lượng mã nguồn, skill framework/ngôn ngữ cho triển khai, `source-command-build-fix` cho lỗi build, `source-command-review-pr` cho review PR, `verification-loop` cho kiểm chứng. Đọc phạm vi skill trước khi dùng; không áp dụng một workflow lớn cho mọi thay đổi nhỏ. |
| **UI/UX Pro Max** (`ui-ux-pro-max`) | Dùng khi thiết kế hoặc cải thiện UI/UX: cấu trúc màn hình, luồng tương tác, accessibility, responsive, typography, màu sắc và hướng dẫn theo nền tảng. Tra cứu cục bộ theo vấn đề cụ thể bằng `scripts/search.py`; dùng `--design-system` khi cần đề xuất hệ thống cho bề mặt mới, không tự ghi đè hệ thống hiện có. |
| **Impeccable** (`impeccable`) | Dùng khi xây dựng, đánh giá và hoàn thiện giao diện. Chọn playbook đúng mục tiêu như critique, audit, polish, harden hoặc adapt. Khi thực hiện UI, theo quy trình context của skill, đọc craft floor trước khi sửa và kiểm tra kết quả đã render ở kích thước mục tiêu. Báo rõ nếu không chạy hoặc không xem được kết quả. |
| **Huashu Design** (`huashu-design`) | Dùng cho prototype HTML, HTML slide/deck, animation, infographic và visualization thuộc phạm vi skill. Đọc module tương ứng; không dùng làm workflow mặc định cho ứng dụng production hoặc hệ thống cần backend. |

- Khi nhiều skill phù hợp, phối hợp theo vai trò: UI/UX Pro Max hỗ trợ quyết định UX và hướng dẫn nền tảng; Impeccable phụ trách chất lượng giao diện và đánh giá trực quan; ECC phụ trách triển khai, review và kiểm chứng kỹ thuật; Huashu phụ trách quy trình tạo tác phẩm HTML trong phạm vi của nó. Không chạy lặp các bước tương đương hoặc tạo nhiều design system cạnh tranh.
- Với thiết kế mới thuộc Huashu, thực hiện quy trình ba hướng bản nháp để người dùng chọn trước khi triển khai hướng cuối. Chỉ ghi lựa chọn hoặc miễn trừ vào `direction-approved.md` khi có bằng chứng thực tế; theo đúng các ngoại lệ trong skill. Không tự coi lời “tiếp tục” là xác nhận bỏ gate.
- Với sửa lỗi hoặc tinh chỉnh hẹp, giữ phạm vi thay đổi và áp dụng đúng workflow của skill; không tự biến thành thiết kế lại toàn bộ.
- Kiểm chứng bằng lệnh build, lint, type-check và test thực sự được dự án hỗ trợ, phù hợp mức ảnh hưởng. Báo những gì đã chạy, kết quả và phần chưa kiểm chứng; không tuyên bố kiểm tra đạt khi chưa chạy.

## Vị trí skill trên máy hiện tại

- ECC: `C:/Users/khaip/.codex/plugins/cache/ecc/ecc/2.2.3/skills/<skill>/SKILL.md`; các skill tương thích lệnh nằm trong `.codex-plugin/migrated-command-skills/<skill>/SKILL.md` của cùng plugin.
- UI/UX Pro Max: `C:/Users/khaip/.agents/skills/ui-ux-pro-max/SKILL.md`.
- Impeccable: `C:/Users/khaip/.agents/skills/impeccable/SKILL.md`.
- Huashu Design: `C:/Users/khaip/.agents/skills/huashu-design/SKILL.md`.

Đây là vị trí đã kiểm tra trên máy ngày 2026-11-19, không phải đường dẫn portable. Khi đổi máy hoặc cập nhật plugin, tìm lại qua danh mục skill của phiên; không tự cài thêm hay khẳng định skill có sẵn nếu chưa kiểm tra.

## Hook và tính trung thực của kiểm tra

- Hook được Codex chạy theo cấu hình sự kiện, matcher và trạng thái bật/trust thực tế. `AGENTS.md` chỉ hướng dẫn chọn skill; không đăng ký, thay thế, duyệt hoặc chứng minh hook đã chạy.
- Không tự bỏ qua hook, tắt kiểm tra, thay matcher để né kiểm tra, đặt biến bypass (ví dụ `SKIP_DESIGN_GATE=1`) hoặc tạo bằng chứng phê duyệt giả. Không ghi rằng người dùng đã duyệt thiết kế khi chưa có xác nhận thực tế. Nếu hook chặn, xử lý nguyên nhân và báo rõ phần còn vướng.
- Không sửa cấu hình hook toàn cục khi chỉ thực hiện tác vụ của dự án; thay đổi đăng ký hoặc duyệt hook cần phạm vi ủy quyền riêng. Kiểm tra trạng thái thực tế trước khi kết luận thiếu hook; không mặc định mỗi skill đều cần hook.

### Hiện trạng đã kiểm tra ngày 2026-11-19

| Thành phần | Khai báo thực tế |
| --- | --- |
| ECC | Plugin `ecc@ecc` được bật trong `C:/Users/khaip/.codex/config.toml`. `hooks/codex-hooks.json` của plugin chỉ khai báo `SessionStart` để bootstrap context/package manager; có bản ghi trust tương ứng. Không suy ra rằng các hook dành cho Claude của ECC cũng được Codex chạy. |
| Impeccable | `C:/Users/khaip/.codex/hooks.json` khai báo `PostToolUse` với matcher `Edit|Write|apply_patch` và `Stop`, gọi launcher `impeccable hook`; launcher Windows `scripts/impeccable.cmd` tồn tại. Có bản ghi trust trong `config.toml`. |
| Huashu Design | Cùng tệp toàn cục khai báo `PreToolUse`, matcher `Bash|exec_command|shell_command|functions.exec_command`, gọi `scripts/design-gate-codex.cjs` bằng Node. Adapter tồn tại; kiểm tra một số mẫu lệnh render có thời lượng xác định từ 45 giây và sự hiện diện của `direction-approved.md`. Hook này không xác thực nội dung phê duyệt và không bao phủ mọi tác vụ thiết kế. Có bản ghi trust tương ứng. |
| UI/UX Pro Max | Có skill và `scripts/search.py`; không thấy hook riêng trong cấu hình Codex đã kiểm tra. Dùng theo hướng dẫn skill, không coi thiếu hook riêng là lỗi cài đặt. |

Chưa có `.codex/hooks.json` hoặc cấu hình Impeccable riêng trong dự án tại thời điểm kiểm tra. Cấu hình toàn cục còn có hook ORCA độc lập; không thay đổi chúng. Khai báo và bản ghi trust không phải bằng chứng thực thi thành công trong phiên; trạng thái có thể thay đổi, cần kiểm tra lại khi xử lý sự cố. Không chạy thủ công các hook sự kiện để giả lập việc Codex đã chạy chúng.
