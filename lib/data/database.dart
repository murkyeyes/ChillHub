import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../domain/models.dart';

class AppDatabase {
  AppDatabase(this.db);
  final Database db;
  static Future<AppDatabase> open({String? path}) async {
    final db = await openDatabase(
      path ?? '${await getDatabasesPath()}/chillhub.db',
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE content(id TEXT PRIMARY KEY, kind TEXT NOT NULL, body TEXT NOT NULL, feed TEXT, published INTEGER NOT NULL DEFAULT 0)',
        );
        await db.execute(
          'CREATE TABLE favorite(content_id TEXT PRIMARY KEY REFERENCES content(id), saved_at TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE history(id INTEGER PRIMARY KEY AUTOINCREMENT, content_id TEXT NOT NULL REFERENCES content(id), occurred_at TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE playlist(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL CHECK(length(trim(name)) BETWEEN 1 AND 50))',
        );
        await db.execute(
          'CREATE TABLE playlist_item(playlist_id INTEGER REFERENCES playlist(id) ON DELETE CASCADE, content_id TEXT REFERENCES content(id), sort_order INTEGER NOT NULL, PRIMARY KEY(playlist_id,content_id))',
        );
        await db.execute(
          'CREATE TABLE preference(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
      },
    );
    return AppDatabase(db);
  }

  Future<void> upsert(Iterable<Content> items, {String? feed}) async {
    final batch = db.batch();
    for (final c in items) {
      batch.rawInsert(
        'INSERT INTO content(id,kind,body,feed,published) VALUES(?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET body=excluded.body,published=excluded.published',
        [
          c.id,
          c.kind.name,
          jsonEncode(c.toJson()),
          feed,
          c.published?.millisecondsSinceEpoch ?? 0,
        ],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Content>> all() async => (await db.query('content'))
      .map(
        (r) => Content.fromJson(
          jsonDecode(r['body'] as String) as Map<String, dynamic>,
        ),
      )
      .toList();
  Future<String?> preference(String key) async {
    final rows = await db.query('preference', where: 'key=?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setPreference(String key, String value) async {
    await db.insert('preference', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Set<String>> favorites() async => (await db.query(
    'favorite',
    orderBy: 'saved_at DESC',
  )).map((r) => r['content_id'] as String).toSet();
  Future<void> favorite(String id, bool save) async {
    if (save) {
      await db.insert('favorite', {
        'content_id': id,
        'saved_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await db.delete('favorite', where: 'content_id=?', whereArgs: [id]);
    }
  }

  Future<void> record(String id) async {
    await db.transaction((txn) async {
      await txn.insert('history', {
        'content_id': id,
        'occurred_at': DateTime.now().toUtc().toIso8601String(),
      });
      await txn.rawDelete(
        'DELETE FROM history WHERE id NOT IN (SELECT id FROM history ORDER BY id DESC LIMIT 500)',
      );
    });
  }

  Future<List<String>> history() async => (await db.query(
    'history',
    orderBy: 'id DESC',
  )).map((r) => r['content_id'] as String).toList();
  Future<void> clearHistory() async {
    await db.delete('history');
  }

  Future<List<Playlist>> playlists() async {
    final rows = await db.query('playlist', orderBy: 'id DESC');
    return Future.wait(
      rows.map(
        (r) async => Playlist(
          r['id'] as int,
          r['name'] as String,
          (await db.query(
            'playlist_item',
            where: 'playlist_id=?',
            whereArgs: [r['id']],
            orderBy: 'sort_order',
          )).map((i) => i['content_id'] as String).toList(),
        ),
      ),
    );
  }

  Future<void> savePlaylist(String name, {int? id}) async {
    final error = playlistNameError(name);
    if (error != null) throw ArgumentError(error);
    if (id == null) {
      await db.insert('playlist', {'name': name.trim()});
    } else {
      await db.update(
        'playlist',
        {'name': name.trim()},
        where: 'id=?',
        whereArgs: [id],
      );
    }
  }

  Future<void> deletePlaylist(int id) async {
    await db.delete('playlist', where: 'id=?', whereArgs: [id]);
  }

  Future<bool> addToPlaylist(int playlist, Content content) async {
    if (content.kind != ContentKind.audio) {
      throw ArgumentError('Playlist chỉ nhận audio.');
    }
    return db.transaction((txn) async {
      final existing = await txn.query(
        'playlist_item',
        where: 'playlist_id=? AND content_id=?',
        whereArgs: [playlist, content.id],
      );
      if (existing.isNotEmpty) return false;
      final count =
          Sqflite.firstIntValue(
            await txn.rawQuery(
              'SELECT COALESCE(MAX(sort_order),-1)+1 FROM playlist_item WHERE playlist_id=?',
              [playlist],
            ),
          ) ??
          0;
      await txn.insert('playlist_item', {
        'playlist_id': playlist,
        'content_id': content.id,
        'sort_order': count,
      });
      return true;
    });
  }

  Future<void> removeFromPlaylist(int playlist, String id) async {
    await db.delete(
      'playlist_item',
      where: 'playlist_id=? AND content_id=?',
      whereArgs: [playlist, id],
    );
  }

  Future<void> pruneFeed(String feed) async {
    await db.rawDelete(
      '''DELETE FROM content WHERE feed=? AND id NOT IN
      (SELECT id FROM content WHERE feed=? ORDER BY published DESC,id DESC LIMIT 100)
      AND id NOT IN (SELECT content_id FROM favorite)
      AND id NOT IN (SELECT content_id FROM history)
      AND id NOT IN (SELECT content_id FROM playlist_item)''',
      [feed, feed],
    );
  }

  Future<void> reset() async {
    await db.transaction((t) async {
      for (final table in [
        'playlist_item',
        'playlist',
        'favorite',
        'history',
        'preference',
      ]) {
        await t.delete(table);
      }
    });
  }
}
