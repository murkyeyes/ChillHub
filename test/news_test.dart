import 'package:flutter_test/flutter_test.dart';
import 'package:chillhub/data/news_repository.dart';

void main() {
  test(
    'opening paragraph uses complete opening sentences and excludes unrelated page text',
    () {
      const source =
          '''<p class="description">Một hoạt động mới vừa được tổ chức cho sinh viên.</p><article class="fck_detail"><p class="Normal">Chương trình có nhiều nội dung trải nghiệm nhằm kết nối người tham gia. Ban tổ chức dự kiến tiếp tục hoạt động vào tháng sau.</p></article><footer>Thông tin không thuộc bài viết.</footer>''';
      final paragraph = NewsRepository.openingParagraph(source);
      expect(paragraph, contains('Một hoạt động mới'));
      expect(paragraph, contains('Ban tổ chức'));
      expect(paragraph, isNot(contains('Thông tin không thuộc')));
      expect(paragraph.split(RegExp(r'\s+')).length, lessThanOrEqualTo(120));
    },
  );
  test('RSS date converts explicit publisher offset to UTC', () {
    expect(
      NewsRepository.parseDate('Thu, 19 Nov 2026 10:30:00 +0700'),
      DateTime.utc(2026, 11, 19, 3, 30),
    );
    expect(NewsRepository.parseDate('not a date'), isNull);
  });
  test('RSS deduplicates, strips HTML and handles missing image/date', () {
    const source = '''<rss version="2.0"><channel>
      <item><title>Tin mẫu</title><link>https://example.com/a</link><guid>1</guid><description><![CDATA[<p>Tóm tắt <b>an toàn</b></p>]]></description></item>
      <item><title>Tin mẫu</title><link>https://example.com/a</link><guid>1</guid><description>Tóm tắt</description></item>
      <item><title>Không an toàn</title><link>javascript:alert(1)</link></item>
    </channel></rss>''';
    final items = NewsRepository.parseRss(source, 'Giải trí');
    expect(items.length, 1);
    expect(items.first.uri, 'https://example.com/a');
    expect(items.first.image, isEmpty);
    expect(items.first.published, isNull);
    expect(items.first.summary, contains('Tóm tắt'));
    expect(items.first.summary, isNot(contains('<')));
  });
  test('non RSS and broken XML are rejected before writing cache', () {
    expect(
      () => NewsRepository.parseRss(
        '<html><body>blocked</body></html>',
        'Giải trí',
      ),
      throwsFormatException,
    );
    expect(
      () => NewsRepository.parseRss('<rss>', 'Giải trí'),
      throwsA(isA<Exception>()),
    );
  });
}
