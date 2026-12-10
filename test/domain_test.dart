import 'package:flutter_test/flutter_test.dart';
import 'package:chillhub/domain/models.dart';

void main() {
  test('BR02 mood is 3, any interest is 2; ties by date then id', () {
    final a = Content(
      id: 'a',
      kind: ContentKind.audio,
      title: 'A',
      source: 'test',
      tags: ['Thư giãn', 'Âm nhạc'],
      published: DateTime(2026),
    );
    final b = Content(
      id: 'b',
      kind: ContentKind.audio,
      title: 'B',
      source: 'test',
      tags: ['Thư giãn'],
    );
    final c = Content(
      id: 'c',
      kind: ContentKind.audio,
      title: 'C',
      source: 'test',
      tags: ['Âm nhạc'],
    );
    expect(recommendationScore(a, 'Thư giãn', ['Âm nhạc']), 5);
    expect(rankContent([c, b, a], 'Thư giãn', ['Âm nhạc']).map((x) => x.id), [
      'a',
      'b',
      'c',
    ]);
  });
  test('playlist trims whitespace and enforces Unicode character bounds', () {
    expect(playlistNameError('   '), isNotNull);
    expect(playlistNameError('  Thư giãn  '), isNull);
    expect(playlistNameError(List.filled(50, 'đ').join()), isNull);
    expect(playlistNameError(List.filled(51, 'đ').join()), isNotNull);
  });
  test('external URLs must be HTTPS, not scripts, HTTP or credentials', () {
    expect(validHttps('https://vnexpress.net/a.html?x=1'), isTrue);
    for (final invalid in [
      'http://example.com',
      'javascript:alert(1)',
      'https://',
      'https://user:pass@example.com',
    ]) {
      expect(validHttps(invalid), isFalse);
    }
  });
  test(
    'content roundtrip preserves identity, kind, tags and UTC timestamp',
    () {
      final c = Content(
        id: 'a',
        kind: ContentKind.article,
        title: 'Tiếng Việt',
        source: 'test',
        tags: ['Thư giãn'],
        published: DateTime.utc(2026, 11, 19),
      );
      final copy = Content.fromJson(c.toJson());
      expect(copy.toJson(), c.toJson());
    },
  );
}
