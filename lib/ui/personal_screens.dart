import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../app/app_controller.dart';
import '../domain/models.dart';
import '../playback/playback_controller.dart';
import 'components.dart';
import 'shell.dart';
import 'media_screens.dart';

Future<void> editPlaylist(BuildContext context, {Playlist? playlist}) async {
  final value = await showDialog<String>(
    context: context,
    builder: (_) => PlaylistNameDialog(initial: playlist?.name),
  );
  if (value != null && context.mounted) {
    await context.read<AppController>().playlist(value, id: playlist?.id);
  }
}

class PlaylistNameDialog extends StatefulWidget {
  const PlaylistNameDialog({super.key, this.initial});
  final String? initial;
  @override
  State<PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<PlaylistNameDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial == null ? 'Tạo playlist' : 'Đổi tên playlist'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _name,
        autofocus: true,
        maxLength: 50,
        decoration: const InputDecoration(
          labelText: 'Tên playlist',
          helperText: '1–50 ký tự, không chỉ có khoảng trắng',
        ),
        validator: (v) => playlistNameError(v ?? ''),
        onFieldSubmitted: (_) => _save(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(onPressed: _save, child: const Text('Lưu')),
    ],
  );
  void _save() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.pop(context, _name.text.trim());
    }
  }
}

Future<void> choosePlaylist(BuildContext context, Content content) async {
  final app = context.read<AppController>();
  if (app.playlists.isEmpty) {
    await editPlaylist(context);
    if (!context.mounted || app.playlists.isEmpty) return;
  }
  final id = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thêm vào playlist',
                style: Theme.of(c).textTheme.titleLarge,
              ),
              ...app.playlists.map(
                (p) => ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(p.name),
                  subtitle: Text('${p.items.length} bài'),
                  onTap: () => Navigator.pop(c, p.id),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (id != null) {
    final added = await app.addToPlaylist(id, content);
    if (context.mounted) {
      message(
        context,
        added ? 'Đã thêm bài vào playlist' : 'Bài đã có trong playlist.',
      );
    }
  }
}

class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlist'),
        actions: [
          IconButton(
            tooltip: 'Tạo playlist',
            onPressed: () => editPlaylist(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: PageBody(
        children: [
          if (app.playlists.isEmpty)
            EmptyState(
              title: 'Playlist đầu tiên của bạn',
              detail: 'Tạo một danh sách để nghe theo cách riêng.',
              action: FilledButton(
                onPressed: () => editPlaylist(context),
                child: const Text('Tạo playlist'),
              ),
            ),
          ...app.playlists.map(
            (p) => ListTile(
              leading: const Icon(Icons.queue_music),
              title: Text(p.name),
              subtitle: Text('${p.items.length} bài'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => PlaylistScreen(p.id)),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}

class PlaylistScreen extends StatelessWidget {
  const PlaylistScreen(this.id, {super.key});
  final int id;
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final matching = app.playlists.where((p) => p.id == id);
    if (matching.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Playlist')),
        body: const EmptyState(
          title: 'Playlist không còn tồn tại',
          detail: 'Quay lại để chọn playlist khác.',
        ),
      );
    }
    final playlist = matching.first;
    final tracks = playlist.items.map(app.find).whereType<Content>().toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          IconButton(
            tooltip: 'Đổi tên',
            onPressed: () => editPlaylist(context, playlist: playlist),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Xóa playlist',
            onPressed: () async {
              if (await confirm(
                context,
                'Xóa playlist?',
                'Audio gốc vẫn được giữ trên thiết bị.',
              )) {
                await app.deletePlaylist(id);
                if (context.mounted) Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: PageBody(
        children: [
          Text(
            '${tracks.length} bài hát',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: tracks.isEmpty
                ? null
                : () {
                    context.read<PlaybackController>().load(tracks);
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const PlayerScreen(),
                      ),
                    );
                  },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Phát playlist'),
          ),
          if (tracks.isEmpty)
            const EmptyState(
              title: 'Playlist còn trống',
              detail: 'Thêm bài từ danh sách bên dưới.',
            ),
          ...tracks.map(
            (c) => ContentTile(
              c,
              onTap: () {
                context.read<PlaybackController>().load(
                  tracks,
                  index: tracks.indexOf(c),
                );
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const PlayerScreen()),
                );
              },
              trailing: IconButton(
                tooltip: 'Xóa bài khỏi playlist',
                onPressed: () => app.removeFromPlaylist(id, c.id),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ),
          ),
          const SectionHeading('Thêm bài hát'),
          ...app
              .ofKind(ContentKind.audio)
              .where((c) => !playlist.items.contains(c.id))
              .map(
                (c) => ContentTile(
                  c,
                  onTap: () async {
                    final added = await app.addToPlaylist(id, c);
                    if (context.mounted) {
                      message(
                        context,
                        added ? 'Đã thêm bài' : 'Bài đã có trong playlist',
                      );
                    }
                  },
                  trailing: const Icon(Icons.add),
                ),
              ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  ContentKind? kind;
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final saved = app.favorites
        .map(app.find)
        .whereType<Content>()
        .where((c) => kind == null || kind == c.kind)
        .toList();
    return PageBody(
      children: [
        Text(
          'Một góc của bạn',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        const Text('Nội dung đã lưu trên thiết bị'),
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
        if (saved.isEmpty)
          const EmptyState(
            title: 'Chưa có nội dung đã lưu',
            detail:
                'Chạm nút yêu thích trên video, bài hát hoặc tin để giữ lại.',
          ),
        ...saved.map(
          (c) => ContentTile(c, onTap: () => openContent(context, c)),
        ),
        const SectionHeading('Playlist'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.queue_music),
          title: const Text('Quản lý playlist'),
          subtitle: Text('${app.playlists.length} danh sách'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const PlaylistsScreen()),
          ),
        ),
        SectionHeading(
          'Gần đây',
          action: TextButton(
            onPressed: () async {
              if (await confirm(
                context,
                'Xóa lịch sử?',
                'Yêu thích và playlist vẫn được giữ.',
              )) {
                await app.clearHistory();
              }
            },
            child: const Text('Xóa'),
          ),
        ),
        if (app.history.isEmpty)
          const Text('Lịch sử xuất hiện khi bạn phát hoặc mở tóm tắt tin.'),
        ...app.history.take(100).indexed.map((entry) {
          final c = app.find(entry.$2);
          return c == null
              ? const SizedBox.shrink()
              : ContentTile(
                  c,
                  key: ValueKey('history-${entry.$1}'),
                  onTap: () => openContent(context, c),
                );
        }),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: SafeArea(
        child: PageBody(
          children: [
            const SectionHeading('Giao diện'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Giao diện tối'),
              subtitle: const Text('Đổi giữa sáng và tối'),
              value: app.dark,
              onChanged: app.setDark,
            ),
            const SectionHeading('Cá nhân hóa'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.tune),
              title: const Text('Sửa sở thích'),
              subtitle: Text(
                app.preferences.isEmpty
                    ? 'Chưa chọn'
                    : app.preferences.join(', '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const OnboardingScreen(edit: true),
                ),
              ),
            ),
            const SectionHeading('Dữ liệu cá nhân'),
            const Text(
              'ChillHub lưu hồ sơ trên thiết bị, không yêu cầu tài khoản hoặc quyền danh bạ/vị trí.',
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                if (await confirm(
                  context,
                  'Xóa lịch sử?',
                  'Playlist và yêu thích vẫn được giữ.',
                )) {
                  await app.clearHistory();
                }
              },
              icon: const Icon(Icons.history),
              label: const Text('Xóa lịch sử'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                if (await confirm(
                  context,
                  'Xóa toàn bộ dữ liệu cá nhân?',
                  'Xóa playlist, yêu thích, lịch sử, sở thích, phiên nghe và hẹn giờ. Catalog vẫn còn.',
                )) {
                  if (!context.mounted) return;
                  await context.read<PlaybackController>().clear();
                  await app.reset();
                  if (context.mounted) {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  }
                }
              },
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Xóa dữ liệu cá nhân'),
            ),
            const SectionHeading('Nguồn và giấy phép'),
            const Text(
              'Video: nội dung nhúng từ YouTube, phụ thuộc kết nối và cho phép nhúng của chủ sở hữu.\n\nAudio: 12 bản tổng hợp ngắn ChillHub Originals, được tạo từ script của dự án; không dùng audio YouTube.\n\nTin tức: RSS VnExpress; chỉ tiêu đề, tóm tắt, metadata và liên kết bài gốc. Nguồn cung cấp miễn phí cho cá nhân/tổ chức phi lợi nhuận theo điều khoản của nhà xuất bản.\n\nỨng dụng phục vụ bài tập học phần. Không có đăng nhập, quảng cáo hay theo dõi vị trí.',
            ),
          ],
        ),
      ),
    );
  }
}
