import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../app/app_controller.dart';
import '../domain/models.dart';
import '../playback/playback_controller.dart';
import 'components.dart';
import 'media_screens.dart';
import 'personal_screens.dart';
import 'news_screens.dart';
import 'platform_video.dart'
    if (dart.library.js_interop) 'platform_video_web.dart';

void openContent(BuildContext context, Content content) {
  if (content.kind == ContentKind.audio) {
    final player = context.read<PlaybackController>();
    unawaited(
      player.load(
        context.read<AppController>().ofKind(ContentKind.audio),
        index: context
            .read<AppController>()
            .ofKind(ContentKind.audio)
            .indexWhere((c) => c.id == content.id),
      ),
    );
  }
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => switch (content.kind) {
        ContentKind.audio => const PlayerScreen(),
        ContentKind.video => platformVideoScreen(content),
        ContentKind.article => ArticleScreen(content),
      },
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int tab = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        for (final c in categories) {
          unawaited(context.read<AppController>().refresh(c));
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final p = context.read<PlaybackController>();
    if (state != AppLifecycleState.resumed) {
      unawaited(p.video?.pauseVideo());
      unawaited(p.save());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Trang chủ', 'Video', 'Nhạc', 'Tin tức', 'Thư viện'];
    final pages = [
      const HomeScreen(),
      const VideoCatalogScreen(),
      const MusicScreen(),
      const NewsScreen(),
      const LibraryScreen(),
    ];
    final icons = [
      Icons.home_rounded,
      Icons.smart_display_rounded,
      Icons.music_note_rounded,
      Icons.newspaper_rounded,
      Icons.bookmarks_rounded,
    ];
    final expanded = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      appBar: AppBar(
        title: Text(tab == 0 ? 'chillhub.' : labels[tab]),
        actions: [
          IconButton(
            tooltip: 'Tìm kiếm',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Cài đặt',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (expanded)
              NavigationRail(
                selectedIndex: tab,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: (i) => setState(() => tab = i),
                destinations: List.generate(
                  5,
                  (i) => NavigationRailDestination(
                    icon: Icon(icons[i]),
                    label: Text(labels[i]),
                  ),
                ),
              ),
            Expanded(
              child: IndexedStack(index: tab, children: pages),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            if (!expanded)
              NavigationBar(
                selectedIndex: tab,
                onDestinationSelected: (i) => setState(() => tab = i),
                destinations: List.generate(
                  5,
                  (i) => NavigationDestination(
                    icon: Icon(icons[i]),
                    label: labels[i],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlaybackController>();
    final c = p.current;
    if (c == null) return const SizedBox.shrink();
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Row(
        children: [
          Expanded(
            child: ListTile(
              dense: true,
              leading: Cover(c, size: 44),
              title: Text(
                c.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                p.loading
                    ? 'Đang tải…'
                    : p.audio.playing
                    ? 'Đang phát'
                    : 'Tạm dừng',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const PlayerScreen()),
              ),
            ),
          ),
          IconButton(
            tooltip: p.audio.playing ? 'Tạm dừng' : 'Phát',
            onPressed: p.loading ? null : () => p.toggle(),
            icon: Icon(p.audio.playing ? Icons.pause : Icons.play_arrow),
          ),
          IconButton(
            tooltip: 'Bài tiếp',
            onPressed: p.loading ? null : () => p.next(),
            icon: const Icon(Icons.skip_next),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final colors = Theme.of(context).colorScheme;
    return PageBody(
      children: [
        Text(
          'Hôm nay, bạn muốn\nchill thế nào?',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: moods
              .map(
                (m) => ChoiceChip(
                  label: Text(m),
                  selected: app.mood == m,
                  onSelected: (_) => app.setMood(m),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (app.mood) {
                  'Tập trung' => 'Giữ trọn nhịp tập trung.',
                  'Năng động' => 'Nạp lại năng lượng.',
                  _ => 'Chậm lại một nhịp.',
                },
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Một bản nhạc, một khoảng riêng dành cho bạn.',
                style: TextStyle(color: colors.onPrimaryContainer),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final tracks = app.recommended(ContentKind.audio);
                  if (tracks.isNotEmpty) openContent(context, tracks.first);
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Nghe nhạc'),
              ),
            ],
          ),
        ),
        for (final kind in ContentKind.values) ...[
          SectionHeading(switch (kind) {
            ContentKind.audio => 'Nhạc dành cho bạn',
            ContentKind.video => 'Xem một chút',
            ContentKind.article => 'Đọc một chút',
          }),
          if (!app.ofKind(kind).any((c) => c.tags.contains(app.mood)))
            const Text('Gợi ý chung · chưa có nội dung khớp tâm trạng'),
          ...app
              .recommended(kind)
              .take(3)
              .map((c) => ContentTile(c, onTap: () => openContent(context, c))),
          if (app.ofKind(kind).isEmpty)
            const EmptyState(
              title: 'Chưa có nội dung',
              detail: 'Mở tab Tin tức để tải lại nguồn RSS.',
            ),
        ],
      ],
    );
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';
  ContentKind? kind;
  @override
  Widget build(BuildContext context) {
    final content = context
        .watch<AppController>()
        .content
        .where(
          (c) =>
              (kind == null || kind == c.kind) &&
              c.title.toLowerCase().contains(query.trim().toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm')),
      body: SafeArea(
        child: PageBody(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Tìm trong nội dung đã tải',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (q) => setState(() => query = q),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Tất cả'),
                  selected: kind == null,
                  onSelected: (_) => setState(() => kind = null),
                ),
                ...ContentKind.values.map(
                  (k) => ChoiceChip(
                    label: Text(kindName(k)),
                    selected: kind == k,
                    onSelected: (_) => setState(() => kind = k),
                  ),
                ),
              ],
            ),
            const Text('Không tìm trên toàn bộ YouTube hoặc web.'),
            if (content.isEmpty)
              const EmptyState(
                title: 'Chưa tìm thấy',
                detail: 'Thử từ khóa ngắn hơn hoặc đổi bộ lọc.',
              ),
            ...content.map(
              (c) => ContentTile(c, onTap: () => openContent(context, c)),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.edit = false});
  final bool edit;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Set<String>? _selected;
  @override
  Widget build(BuildContext context) {
    _selected ??= context.read<AppController>().preferences.toSet();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.edit ? 'Sở thích của bạn' : 'Chào bạn, mình là ChillHub',
        ),
      ),
      body: SafeArea(
        child: PageBody(
          children: [
            const SizedBox(height: 32),
            Text(
              'Một chỗ cho\ngiờ nghỉ của bạn.',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 16),
            const Text(
              'Xem video, nghe nhạc và đọc tin theo tâm trạng. Không cần đăng nhập.',
            ),
            const SectionHeading('Bạn quan tâm điều gì?'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: interests
                  .map(
                    (i) => FilterChip(
                      label: Text(i),
                      selected: _selected!.contains(i),
                      onSelected: (v) => setState(
                        () => v ? _selected!.add(i) : _selected!.remove(i),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _complete(_selected!.toList()),
              child: Text(widget.edit ? 'Lưu sở thích' : 'Bắt đầu khám phá'),
            ),
            if (!widget.edit)
              TextButton(
                onPressed: () => _complete([]),
                child: const Text('Bỏ qua'),
              ),
            const Text(
              'Sở thích được lưu cục bộ. Bạn có thể thay đổi hoặc xóa bất cứ lúc nào.',
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _complete(List<String> selected) async {
    await context.read<AppController>().completeOnboarding(selected);
    if (mounted && widget.edit) Navigator.pop(context);
  }
}
