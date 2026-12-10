import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../domain/models.dart';
import '../data/database.dart';
import '../data/news_repository.dart';

class AppController extends ChangeNotifier {
  AppController(this.database, this.news);
  final AppDatabase database;
  final NewsRepository news;
  Future<Content> expandSummary(Content c) async {
    try {
      final expanded = await news.expandSummary(c);
      _content = _content
          .map((old) => old.id == expanded.id ? expanded : old)
          .toList();
      notifyListeners();
      return expanded;
    } on Exception {
      return c;
    }
  }

  List<Content> _content = [];
  List<Content> get content => List.unmodifiable(_content);
  Set<String> favorites = {};
  List<String> history = [];
  List<Playlist> playlists = [];
  List<String> preferences = [];
  String mood = moods.first;
  bool dark = true, onboarded = false;
  final Set<String> loadingFeeds = {};
  final Map<String, String> feedErrors = {};
  final Map<String, DateTime?> feedUpdated = {};
  Future<void> init() async {
    final raw =
        jsonDecode(await rootBundle.loadString('assets/catalog.json'))
            as List<dynamic>;
    await database.upsert(
      raw.map((e) => Content.fromJson(e as Map<String, dynamic>)),
    );
    _content = await database.all();
    preferences =
        (jsonDecode(await database.preference('interests') ?? '[]')
                as List<dynamic>)
            .cast<String>();
    dark = await database.preference('theme') != 'light';
    onboarded = await database.preference('onboarded') == 'true';
    await reloadPersonal();
    for (final category in categories) {
      feedUpdated[category] = DateTime.tryParse(
        await database.preference('feed:$category') ?? '',
      );
    }
  }

  Content? find(String id) {
    for (final c in _content) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Content> ofKind(ContentKind kind) =>
      _content.where((c) => c.kind == kind).toList();
  List<Content> recommended(ContentKind kind) {
    final all = ofKind(kind);
    final matched = all.where((c) => c.tags.contains(mood)).toList();
    return rankContent(matched.isEmpty ? all : matched, mood, preferences);
  }

  void setMood(String value) {
    mood = value;
    notifyListeners();
  }

  Future<void> reloadPersonal() async {
    favorites = await database.favorites();
    history = await database.history();
    playlists = await database.playlists();
    notifyListeners();
  }

  Future<void> completeOnboarding(List<String> selected) async {
    preferences = List.of(selected);
    await database.setPreference('interests', jsonEncode(selected));
    await database.setPreference('onboarded', 'true');
    onboarded = true;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    dark = value;
    await database.setPreference('theme', value ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> toggleFavorite(Content c) async {
    await database.favorite(c.id, !favorites.contains(c.id));
    await reloadPersonal();
  }

  Future<void> record(Content c) async {
    await database.record(c.id);
    await reloadPersonal();
  }

  Future<void> refresh(String category, {bool force = false}) async {
    if (loadingFeeds.contains(category)) return;
    loadingFeeds.add(category);
    feedErrors.remove(category);
    notifyListeners();
    try {
      await news.refresh(category, force: force);
      _content = await database.all();
      feedUpdated[category] = DateTime.tryParse(
        await database.preference('feed:$category') ?? '',
      );
    } on Exception {
      feedErrors[category] =
          'Chưa tải được tin. Kiểm tra kết nối rồi thử lại; dữ liệu đã lưu vẫn được giữ.';
    } finally {
      loadingFeeds.remove(category);
      notifyListeners();
    }
  }

  Future<void> playlist(String name, {int? id}) async {
    await database.savePlaylist(name, id: id);
    await reloadPersonal();
  }

  Future<void> deletePlaylist(int id) async {
    await database.deletePlaylist(id);
    await reloadPersonal();
  }

  Future<bool> addToPlaylist(int id, Content c) async {
    final added = await database.addToPlaylist(id, c);
    await reloadPersonal();
    return added;
  }

  Future<void> removeFromPlaylist(int id, String content) async {
    await database.removeFromPlaylist(id, content);
    await reloadPersonal();
  }

  Future<void> clearHistory() async {
    await database.clearHistory();
    await reloadPersonal();
  }

  Future<void> reset() async {
    await database.reset();
    preferences = [];
    mood = moods.first;
    dark = true;
    onboarded = false;
    await reloadPersonal();
  }
}
