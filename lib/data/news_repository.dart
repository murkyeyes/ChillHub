import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import 'package:html/parser.dart' as html;
import '../domain/models.dart';
import 'database.dart';

class NewsRepository {
  NewsRepository(this.database, {http.Client? client})
    : client = client ?? http.Client();
  final AppDatabase database;
  final http.Client client;
  static const feeds = {
    'Giải trí': 'https://vnexpress.net/rss/giai-tri.rss',
    'Thể thao': 'https://vnexpress.net/rss/the-thao.rss',
    'Khoa học công nghệ': 'https://vnexpress.net/rss/khoa-hoc-cong-nghe.rss',
  };
  final Map<String, Future<void>> _pending = {};
  Future<void> refresh(String category, {bool force = false}) {
    return _pending.putIfAbsent(
      category,
      () => _refresh(category, force).whenComplete(() {
        _pending.remove(category);
      }),
    );
  }

  Future<void> _refresh(String category, bool force) async {
    final value = await database.preference('feed:$category');
    final last = DateTime.tryParse(value ?? '');
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 15)) {
      return;
    }
    const proxyBase = String.fromEnvironment('RSS_PROXY_BASE');
    const paths = {
      'Giải trí': 'giai-tri',
      'Thể thao': 'the-thao',
      'Khoa học công nghệ': 'khoa-hoc-cong-nghe',
    };
    final url = kIsWeb && proxyBase.isNotEmpty
        ? '$proxyBase/${paths[category]}'
        : feeds[category]!;
    final response = await client
        .get(
          Uri.parse(url),
          headers: kIsWeb
              ? {}
              : {'User-Agent': 'ChillHub student RSS reader/1.0'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw const FormatException('Nguồn tin chưa phản hồi. Hãy thử lại.');
    }
    final previous = {for (final c in await database.all()) c.id: c};
    final parsed = parseRss(utf8.decode(response.bodyBytes), category).map((c) {
      final cached = previous[c.id];
      if (cached?.summaryOrigin != 'article') return c;
      return Content.fromJson({
        ...c.toJson(),
        'summary': cached!.summary,
        'summaryOrigin': 'article',
      });
    });
    // Only commit after the complete response is parsed; a bad refresh preserves cache.
    await database.upsert(parsed, feed: category);
    await database.pruneFeed(category);
    await database.setPreference(
      'feed:$category',
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  static List<Content> parseRss(String source, String category) {
    final doc = XmlDocument.parse(source);
    if (doc.rootElement.name.local != 'rss') {
      throw const FormatException('Nguồn không phải RSS.');
    }
    final result = <String, Content>{};
    for (final item in doc.findAllElements('item')) {
      String text(String key) => item.getElement(key)?.innerText.trim() ?? '';
      final link = text('link');
      final title = text('title');
      if (title.isEmpty || !validHttps(link)) continue;
      final guid = text('guid').isEmpty ? link : text('guid');
      final description = html.parse(text('description'));
      final image = description.querySelector('img')?.attributes['src'] ?? '';
      final published = parseDate(text('pubDate'));
      final id = 'vnexpress:$guid';
      result[id] = Content(
        id: id,
        kind: ContentKind.article,
        title: title,
        source: 'VnExpress',
        uri: link,
        image: validHttps(image) ? image : '',
        summary: description.body?.text.trim() ?? '',
        category: category,
        published: published,
        tags: [
          category,
          category == 'Thể thao'
              ? 'Năng động'
              : category == 'Khoa học công nghệ'
              ? 'Tập trung'
              : 'Thư giãn',
          category == 'Khoa học công nghệ' ? 'Công nghệ' : 'Đời sống',
        ],
      );
    }
    return result.values.take(100).toList();
  }

  Future<Content> expandSummary(Content article) async {
    final uri = Uri.tryParse(article.uri);
    if (article.summaryOrigin == 'article' ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'vnexpress.net' ||
        !RegExp(r'^/[a-z0-9-]+-\d+\.html$').hasMatch(uri.path)) {
      return article;
    }
    const proxy = String.fromEnvironment('RSS_PROXY_BASE');
    if (kIsWeb && proxy.isEmpty) return article;
    final target = kIsWeb
        ? Uri.parse(
            '$proxy/article',
          ).replace(queryParameters: {'url': article.uri})
        : uri;
    final response = await client
        .get(target)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return article;
    final paragraph = openingParagraph(utf8.decode(response.bodyBytes));
    if (paragraph.split(RegExp(r'\s+')).length <=
        article.summary.split(RegExp(r'\s+')).length) {
      return article;
    }
    final expanded = Content.fromJson({
      ...article.toJson(),
      'summary': paragraph,
      'summaryOrigin': 'article',
    });
    await database.upsert([expanded]);
    return expanded;
  }

  // Extract a few complete opening sentences; no invented claims or full article storage.
  static String openingParagraph(String source) {
    final document = html.parse(source);
    final paragraphs = [
      ...document.querySelectorAll('p.description'),
      ...document.querySelectorAll('article.fck_detail p.Normal'),
    ];
    final selected = <String>[];
    final seen = <String>{};
    var words = 0;
    for (final p in paragraphs) {
      if (p.classes.contains('Image') || p.querySelector('img') != null) {
        continue;
      }
      p
          .querySelectorAll('script, style, .location, .fig-picture')
          .forEach((e) => e.remove());
      final text = p.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      for (final part in text.split(
        RegExp(r'(?<=[.!?…])\s+(?=[A-ZÀ-Ỹ0-9“"«])'),
      )) {
        final sentence = part.trim();
        final count = sentence.split(RegExp(r'\s+')).length;
        if (sentence.isEmpty || count < 5 || !seen.add(sentence)) continue;
        if (words + count > 120) continue;
        selected.add(sentence);
        words += count;
        if (selected.length >= 3 || words >= 85) return selected.join(' ');
      }
    }
    return selected.join(' ');
  }

  static DateTime? parseDate(String raw) {
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso.toUtc();
    final match = RegExp(
      r'^(?:\w{3},\s*)?(\d{1,2})\s+(\w{3})\s+(\d{4})\s+(\d{2}):(\d{2}):(\d{2})\s+(GMT|UT|[+-]\d{4})$',
    ).firstMatch(raw.trim());
    if (match == null) return null;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months.indexOf(match[2]!) + 1;
    if (month == 0) return null;
    final date = DateTime.utc(
      int.parse(match[3]!),
      month,
      int.parse(match[1]!),
      int.parse(match[4]!),
      int.parse(match[5]!),
      int.parse(match[6]!),
    );
    final zone = match[7]!;
    if (zone == 'GMT' || zone == 'UT') return date;
    final offset =
        int.parse(zone.substring(1, 3)) * 60 + int.parse(zone.substring(3, 5));
    return date.subtract(
      Duration(minutes: zone.startsWith('-') ? -offset : offset),
    );
  }

  void close() => client.close();
}
