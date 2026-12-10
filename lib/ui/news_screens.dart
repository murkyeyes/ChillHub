import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../domain/models.dart';
import '../app/app_controller.dart';
import 'components.dart';
import 'shell.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String category = categories.first;
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final items =
        app
            .ofKind(ContentKind.article)
            .where((c) => c.category == category)
            .toList()
          ..sort(
            (a, b) => (b.published ?? DateTime(1970)).compareTo(
              a.published ?? DateTime(1970),
            ),
          );
    final updated = app.feedUpdated[category];
    return RefreshIndicator(
      onRefresh: () => app.refresh(category, force: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Đọc một chút',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories
                .map(
                  (c) => ChoiceChip(
                    label: Text(c),
                    selected: c == category,
                    onSelected: (_) {
                      setState(() => category = c);
                      unawaited(app.refresh(c));
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  updated == null
                      ? 'Chưa tải nguồn RSS'
                      : 'Bản lưu · cập nhật ${DateFormat('HH:mm dd/MM').format(updated.toLocal())}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              IconButton(
                tooltip: 'Làm mới tin',
                onPressed: app.loadingFeeds.contains(category)
                    ? null
                    : () => app.refresh(category, force: true),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (app.loadingFeeds.contains(category))
            const LinearProgressIndicator(),
          if (app.feedErrors[category] != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                app.feedErrors[category]!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (items.isEmpty && !app.loadingFeeds.contains(category))
            EmptyState(
              title: 'Chưa có tin để đọc',
              detail:
                  'Kết nối Internet và tải nguồn tin. Tin đã lưu sẽ vẫn có trong Thư viện.',
              action: FilledButton(
                onPressed: () => app.refresh(category, force: true),
                child: const Text('Tải tin'),
              ),
            ),
          ...items.map(
            (c) => Column(
              children: [
                ContentTile(c, onTap: () => openContent(context, c)),
                if (c.summary.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      c.summary,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ),
                const Divider(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ArticleScreen extends StatefulWidget {
  const ArticleScreen(this.content, {super.key});
  final Content content;
  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  Content? _expanded;
  bool _loadingSummary = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<AppController>().record(widget.content));
        unawaited(_loadSummary());
      }
    });
  }

  Future<void> _loadSummary() async {
    final result = await context.read<AppController>().expandSummary(
      widget.content,
    );
    if (mounted) {
      setState(() {
        _expanded = result;
        _loadingSummary = false;
      });
    }
  }

  Future<void> _open() async {
    try {
      final ok = await launchUrl(
        Uri.parse(widget.content.uri),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) message(context, 'Không mở được trình duyệt.');
    } on Exception {
      if (mounted) message(context, 'Không mở được bài gốc. Kiểm tra kết nối.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _expanded ?? widget.content;
    final app = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Tóm tắt tin')),
      body: SafeArea(
        child: PageBody(
          children: [
            Text(
              '${c.source} · ${c.category}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 12),
            Text(c.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(
              c.published == null
                  ? 'Không có ngày xuất bản'
                  : DateFormat(
                      'HH:mm · dd/MM/yyyy',
                    ).format(c.published!.toLocal()),
            ),
            if (c.image.isNotEmpty) ...[
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  c.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, e, s) => const SizedBox(
                    height: 80,
                    child: Center(
                      child: Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                  excludeFromSemantics: true,
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              'Nội dung chính',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (_loadingSummary) ...[
              const LinearProgressIndicator(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Đang lấy thêm phần mở đầu bài viết…'),
              ),
            ],
            SelectableText(
              c.summary.isEmpty
                  ? 'Nguồn không cung cấp tóm tắt. Mở bài gốc để đọc thêm.'
                  : c.summary,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(height: 1.65),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => app.toggleFavorite(c),
              icon: Icon(
                app.favorites.contains(c.id)
                    ? Icons.bookmark
                    : Icons.bookmark_border,
              ),
              label: Text(
                app.favorites.contains(c.id) ? 'Đã lưu tin' : 'Lưu tin',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: validHttps(c.uri) ? _open : null,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Đọc bài gốc'),
            ),
            if (!validHttps(c.uri))
              const Text('Nguồn chưa có URL HTTPS hợp lệ.'),
            const SizedBox(height: 16),
            Text(
              c.summaryOrigin == 'article'
                  ? 'Trích lược từ phần mở đầu bài gốc · ${c.source}. Mở bài gốc để đọc đầy đủ.'
                  : 'Mô tả ngắn từ RSS · ${c.source}. Nguồn chưa cung cấp thêm nội dung; mở bài gốc để đọc đầy đủ.',
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
