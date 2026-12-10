enum ContentKind { video, audio, article }

const moods = ['Thư giãn', 'Tập trung', 'Năng động'];
const categories = ['Giải trí', 'Thể thao', 'Khoa học công nghệ'];
const interests = ['Âm nhạc', 'Đời sống', 'Thể thao', 'Công nghệ'];

class Content {
  const Content({
    required this.id,
    required this.kind,
    required this.title,
    required this.source,
    this.creator = '',
    this.uri = '',
    this.image = '',
    this.summary = '',
    this.summaryOrigin = 'rss',
    this.tags = const [],
    this.category = '',
    this.published,
  });
  final String id, title, source, creator, uri, image, summary, category;
  final String summaryOrigin;
  final ContentKind kind;
  final List<String> tags;
  final DateTime? published;
  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'source': source,
    'creator': creator,
    'uri': uri,
    'image': image,
    'summary': summary,
    'summaryOrigin': summaryOrigin,
    'tags': tags,
    'category': category,
    'published': published?.toUtc().toIso8601String(),
  };
  factory Content.fromJson(Map<String, dynamic> j) => Content(
    id: j['id'] as String,
    kind: ContentKind.values.byName(j['kind'] as String),
    title: j['title'] as String,
    source: j['source'] as String,
    creator: j['creator'] as String? ?? '',
    uri: j['uri'] as String? ?? '',
    image: j['image'] as String? ?? '',
    summary: j['summary'] as String? ?? '',
    summaryOrigin: j['summaryOrigin'] as String? ?? 'rss',
    category: j['category'] as String? ?? '',
    tags: (j['tags'] as List<dynamic>? ?? []).cast<String>(),
    published: DateTime.tryParse(j['published'] as String? ?? ''),
  );
}

int recommendationScore(Content c, String mood, Iterable<String> preferences) =>
    (c.tags.contains(mood) ? 3 : 0) +
    (preferences.any(c.tags.contains) ? 2 : 0);

List<Content> rankContent(
  Iterable<Content> content,
  String mood,
  Iterable<String> preferences,
) {
  final result = content.toList();
  result.sort((a, b) {
    final score = recommendationScore(
      b,
      mood,
      preferences,
    ).compareTo(recommendationScore(a, mood, preferences));
    if (score != 0) return score;
    final date = (b.published ?? DateTime(1970)).compareTo(
      a.published ?? DateTime(1970),
    );
    return date != 0 ? date : a.id.compareTo(b.id);
  });
  return result;
}

String? playlistNameError(String name) {
  final length = name.trim().runes.length;
  return length < 1 || length > 50 ? 'Tên cần từ 1–50 ký tự.' : null;
}

bool validHttps(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty;
}

class Playlist {
  const Playlist(this.id, this.name, this.items);
  final int id;
  final String name;
  final List<String> items;
}
