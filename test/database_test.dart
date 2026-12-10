import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:chillhub/data/database.dart';
import 'package:chillhub/domain/models.dart';
import 'package:chillhub/data/news_repository.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;

void main() {
  late AppDatabase db;
  late Directory temporary;
  setUpAll(() {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    temporary = await Directory.systemTemp.createTemp('chillhub-test');
    db = await AppDatabase.open(path: '${temporary.path}/test.db');
  });
  tearDown(() async {
    await db.db.close();
    await temporary.delete(recursive: true);
  });
  const audio = Content(
    id: 'a',
    kind: ContentKind.audio,
    title: 'Audio',
    source: 'test',
  );
  const video = Content(
    id: 'v',
    kind: ContentKind.video,
    title: 'Video',
    source: 'test',
  );
  test(
    'playlist prevents duplicate and rejects non-audio; content survives deletion',
    () async {
      await db.upsert([audio, video]);
      await db.savePlaylist('  Nghỉ ngơi  ');
      final p = (await db.playlists()).single;
      expect(p.name, 'Nghỉ ngơi');
      expect(await db.addToPlaylist(p.id, audio), isTrue);
      expect(await db.addToPlaylist(p.id, audio), isFalse);
      await expectLater(db.addToPlaylist(p.id, video), throwsArgumentError);
      await db.deletePlaylist(p.id);
      expect(await db.playlists(), isEmpty);
      expect((await db.all()).length, 2);
    },
  );
  test('upserting a saved content does not break foreign keys', () async {
    await db.upsert([audio]);
    await db.favorite('a', true);
    await db.upsert([audio]);
    expect(await db.favorites(), {'a'});
  });
  test(
    'clear history preserves favorite; reset clears personal data but not catalog',
    () async {
      await db.upsert([audio]);
      await db.favorite('a', true);
      await db.record('a');
      await db.savePlaylist('Test');
      await db.setPreference('playback', '{}');
      await db.clearHistory();
      expect(await db.history(), isEmpty);
      expect(await db.favorites(), {'a'});
      await db.reset();
      expect(await db.playlists(), isEmpty);
      expect(await db.favorites(), isEmpty);
      expect(await db.preference('playback'), isNull);
      expect((await db.all()).single.id, 'a');
    },
  );
  test('history keeps newest 500 events', () async {
    await db.upsert([audio]);
    for (var i = 0; i < 502; i++) {
      await db.record('a');
    }
    expect((await db.history()).length, 500);
  });
  test(
    'failed RSS refresh preserves good cache; refreshes are coalesced',
    () async {
      const article = Content(
        id: 'cached',
        kind: ContentKind.article,
        title: 'Cached news',
        source: 'test',
        category: 'Giải trí',
      );
      await db.upsert([article], feed: 'Giải trí');
      var requests = 0;
      final repository = NewsRepository(
        db,
        client: MockClient((request) async {
          requests++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return http.Response('<html>blocked</html>', 503);
        }),
      );
      final a = repository.refresh('Giải trí', force: true);
      final b = repository.refresh('Giải trí', force: true);
      expect(identical(a, b), isTrue);
      await expectLater(a, throwsFormatException);
      expect(requests, 1);
      expect((await db.all()).single.id, 'cached');
      expect(await db.preference('feed:Giải trí'), isNull);
      repository.close();
    },
  );
}
