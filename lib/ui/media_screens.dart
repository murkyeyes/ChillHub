import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app/app_controller.dart';
import '../domain/models.dart';
import '../playback/playback_controller.dart';
import 'components.dart';
import 'shell.dart';
import 'personal_screens.dart';
import 'listening_room.dart';

class VideoCatalogScreen extends StatelessWidget {
  const VideoCatalogScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final videos = context.watch<AppController>().ofKind(ContentKind.video);
    return PageBody(
      children: [
        Text(
          'Video cho giờ nghỉ',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text('Nội dung từ YouTube · cần Internet'),
        if (videos.isEmpty)
          const EmptyState(
            title: 'Chưa có video',
            detail: 'Catalog hiện chưa có video hợp lệ.',
          ),
        ...videos.map(
          (c) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Material(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: InkWell(
                      onTap: () => openContent(context, c),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            c.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, e, s) => const Center(
                              child: Icon(Icons.smart_display, size: 64),
                            ),
                            excludeFromSemantics: true,
                          ),
                          const Center(
                            child: Icon(
                              Icons.play_circle_fill,
                              size: 56,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              ContentTile(c, onTap: () => openContent(context, c)),
            ],
          ),
        ),
      ],
    );
  }
}

class VideoScreen extends StatefulWidget {
  const VideoScreen(
    this.content, {
    super.key,
    this.onEnded,
    this.autoPlay = false,
    this.embedded = false,
  });
  final Content content;
  final VoidCallback? onEnded;
  final bool autoPlay, embedded;
  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> with WidgetsBindingObserver {
  YoutubePlayerController? _controller;
  StreamSubscription<YoutubePlayerValue>? _subscription;
  bool _failed = false, _recorded = false;
  bool _endedNotified = false;
  late PlaybackController _playback;
  int _attempt = 0;
  @override
  void initState() {
    super.initState();
    _playback = context.read<PlaybackController>();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  Future<void> _load() async {
    final attempt = ++_attempt;
    await _playback.pause();
    await _subscription?.cancel();
    await _controller?.close();
    if (!mounted || attempt != _attempt) return;
    final controller = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
      ),
      onWebResourceError: (_) {
        if (mounted) setState(() => _failed = true);
      },
    );
    await _playback.prepareVideo(controller);
    _subscription = controller.stream.listen((value) {
      if (!mounted) return;
      if (value.hasError) setState(() => _failed = true);
      if (value.playerState == PlayerState.playing) _endedNotified = false;
      if (value.playerState == PlayerState.ended && !_endedNotified) {
        _endedNotified = true;
        widget.onEnded?.call();
      }
      if (value.playerState == PlayerState.playing) {
        unawaited(_playback.pause());
        if (!_recorded) {
          _recorded = true;
          unawaited(context.read<AppController>().record(widget.content));
        }
      }
    });
    setState(() {
      _controller = controller;
      _failed = false;
    });
    try {
      if (widget.autoPlay) {
        await controller.loadVideoById(videoId: widget.content.uri);
      } else {
        await controller.cueVideoById(videoId: widget.content.uri);
      }
    } on Exception {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_controller?.pauseVideo());
    }
  }

  @override
  void dispose() {
    ++_attempt;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    if (identical(_playback.video, _controller)) _playback.video = null;
    unawaited(_controller?.close());
    super.dispose();
  }

  Future<void> _openYouTube() async {
    final ok = await launchUrl(
      Uri.https('www.youtube.com', '/watch', {'v': widget.content.uri}),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) message(context, 'Không mở được YouTube.');
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.content;
    final app = context.watch<AppController>();
    return Scaffold(
      appBar: widget.embedded ? null : AppBar(title: const Text('Xem video')),
      body: SafeArea(
        child: PageBody(
          children: [
            if (_controller == null)
              const AspectRatio(
                aspectRatio: 16 / 9,
                child: Center(child: CircularProgressIndicator()),
              )
            else
              YoutubePlayer(
                key: ValueKey(_controller),
                controller: _controller!,
                aspectRatio: 16 / 9,
              ),
            if (_failed)
              EmptyState(
                title: 'Video chưa xem được',
                detail:
                    'Kiểm tra Internet. Video cũng có thể đã bị xóa hoặc không cho phép nhúng.',
                action: Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Thử lại'),
                    ),
                    OutlinedButton(
                      onPressed: _openYouTube,
                      child: const Text('Mở YouTube'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Text(c.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(c.creator.isEmpty ? c.source : c.creator),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => app.toggleFavorite(c),
              icon: Icon(
                app.favorites.contains(c.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
              label: Text(
                app.favorites.contains(c.id) ? 'Đã lưu video' : 'Lưu video',
              ),
            ),
            TextButton.icon(
              onPressed: _openYouTube,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Mở trên YouTube'),
            ),
            const Text(
              'Nhạc đã tạm dừng. Khi quay lại, bấm Phát để nghe tiếp.',
            ),
          ],
        ),
      ),
    );
  }
}

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});
  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  String region = 'Nhạc Việt';
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final offline = region == 'Offline';
    final availableTracks = offline
        ? app.ofKind(ContentKind.audio)
        : app
              .ofKind(ContentKind.video)
              .where((c) => c.tags.contains('music') && c.tags.contains(region))
              .toList();
    final tracks = [
      ...availableTracks.where((c) => c.tags.contains('embed-tested')),
      ...availableTracks.where((c) => !c.tags.contains('embed-tested')),
    ];
    return PageBody(
      children: [
        Text('Âm nhạc', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        const Text('Nhạc Việt và US/UK từ kênh nghệ sĩ trên YouTube'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Nhạc Việt', 'US/UK', 'Offline']
              .map(
                (value) => ChoiceChip(
                  label: Text(value),
                  selected: region == value,
                  onSelected: (_) => setState(() => region = value),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        Text(
          offline
              ? 'Nhạc demo gốc của ChillHub · nghe được khi mất mạng.'
              : 'Nghe qua YouTube · Radio / Video · cần Internet.',
        ),
        if (region == 'US/UK') ...[
          const SizedBox(height: 8),
          const Text(
            'Ba bản NEFFEX đầu danh sách đã được thử phát trong app. '
            'Một số MV khác chặn nhúng và cần mở trên YouTube.',
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: tracks.isEmpty
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ListeningRoomScreen(tracks: tracks, title: region),
                  ),
                ),
          icon: const Icon(Icons.radio),
          label: const Text('Mở phòng nghe · hàng chờ'),
        ),
        SectionHeading(
          offline
              ? 'Bản nhạc trên thiết bị'
              : '$region · ${tracks.length} bài hát',
        ),
        if (tracks.isEmpty)
          const EmptyState(
            title: 'Chưa có bài hát',
            detail: 'Thử nhóm nhạc khác.',
          ),
        ...tracks.map(
          (c) => ContentTile(
            c,
            onTap: () => openContent(context, c),
            trailing: offline
                ? IconButton(
                    tooltip: 'Thêm vào playlist',
                    onPressed: () => choosePlaylist(context, c),
                    icon: const Icon(Icons.playlist_add),
                  )
                : null,
          ),
        ),
        SectionHeading(
          'Playlist của bạn',
          action: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const PlaylistsScreen()),
            ),
            child: const Text('Xem tất cả'),
          ),
        ),
        if (app.playlists.isEmpty)
          const Text('Tạo playlist để gom những bản nhạc yêu thích.'),
        ...app.playlists
            .take(3)
            .map(
              (p) => ListTile(
                contentPadding: EdgeInsets.zero,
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
    );
  }
}

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlaybackController>();
    final app = context.watch<AppController>();
    final c = p.current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đang phát'),
        actions: [
          IconButton(
            tooltip: 'Hàng đợi',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const QueueScreen()),
            ),
            icon: const Icon(Icons.queue_music),
          ),
        ],
      ),
      body: SafeArea(
        child: c == null
            ? const EmptyState(
                title: 'Chọn một bản nhạc',
                detail: 'Mở tab Nhạc để bắt đầu.',
              )
            : PageBody(
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Hero(
                      tag: 'current-cover',
                      child: Cover(
                        c,
                        size:
                            MediaQuery.sizeOf(
                              context,
                            ).width.clamp(200, 400).toDouble() *
                            .7,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    c.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(c.creator),
                  const SizedBox(height: 20),
                  StreamBuilder<Duration>(
                    stream: p.audio.positionStream,
                    initialData: p.audio.position,
                    builder: (context, snapshot) {
                      final duration = p.audio.duration ?? Duration.zero;
                      final position = snapshot.data ?? Duration.zero;
                      return Column(
                        children: [
                          Slider(
                            label: durationLabel(position),
                            value: position.inMilliseconds
                                .clamp(0, duration.inMilliseconds)
                                .toDouble(),
                            max: duration.inMilliseconds > 0
                                ? duration.inMilliseconds.toDouble()
                                : 1,
                            onChanged: duration > Duration.zero
                                ? (v) =>
                                      p.seek(Duration(milliseconds: v.round()))
                                : null,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(durationLabel(position)),
                              Text(durationLabel(duration)),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  if (p.loading) const LinearProgressIndicator(),
                  if (p.error != null)
                    Text(
                      p.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: p.audio.shuffleModeEnabled
                            ? 'Tắt ngẫu nhiên'
                            : 'Phát ngẫu nhiên',
                        isSelected: p.audio.shuffleModeEnabled,
                        onPressed: () => p.shuffle(),
                        icon: const Icon(Icons.shuffle),
                      ),
                      IconButton(
                        tooltip: 'Bài trước',
                        onPressed: p.loading ? null : () => p.previous(),
                        icon: const Icon(Icons.skip_previous),
                      ),
                      FilledButton(
                        onPressed: p.loading ? null : () => p.toggle(),
                        child: Icon(
                          p.audio.playing ? Icons.pause : Icons.play_arrow,
                          size: 32,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bài tiếp',
                        onPressed: p.loading ? null : () => p.next(),
                        icon: const Icon(Icons.skip_next),
                      ),
                      IconButton(
                        tooltip: switch (p.audio.loopMode) {
                          LoopMode.off => 'Không lặp',
                          LoopMode.one => 'Lặp một bài',
                          LoopMode.all => 'Lặp danh sách',
                        },
                        isSelected: p.audio.loopMode != LoopMode.off,
                        onPressed: () => p.repeat(),
                        icon: Icon(
                          p.audio.loopMode == LoopMode.one
                              ? Icons.repeat_one
                              : Icons.repeat,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => app.toggleFavorite(c),
                        icon: Icon(
                          app.favorites.contains(c.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                        ),
                        label: Text(
                          app.favorites.contains(c.id) ? 'Đã lưu' : 'Lưu bài',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => choosePlaylist(context, c),
                        icon: const Icon(Icons.playlist_add),
                        label: const Text('Thêm playlist'),
                      ),
                    ],
                  ),
                  const SectionHeading('Hẹn giờ nghỉ'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in [15, 30, 60])
                        ActionChip(
                          label: Text('$m phút'),
                          onPressed: () => p.sleep(m),
                        ),
                      ActionChip(
                        label: const Text('Hủy'),
                        onPressed: () => p.sleep(null),
                      ),
                    ],
                  ),
                  if (p.sleepUntil != null)
                    Text(
                      'Còn ${durationLabel(p.sleepUntil!.difference(DateTime.now()).isNegative ? Duration.zero : p.sleepUntil!.difference(DateTime.now()))} trước khi dừng nhạc.',
                    ),
                  const SectionHeading('Nguồn audio'),
                  const Text(
                    'Giai điệu tổng hợp do dự án tạo bằng script, không trích xuất từ YouTube. Bản demo ngắn để kiểm tra phát nhạc và hàng đợi.',
                  ),
                ],
              ),
      ),
    );
  }
}

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlaybackController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Hàng đợi phát')),
      body: PageBody(
        children: [
          ...p.queue.indexed.map(
            (entry) => ContentTile(
              entry.$2,
              onTap: () => p.load(p.queue, index: entry.$1),
              trailing: p.current?.id == entry.$2.id
                  ? const Icon(Icons.equalizer)
                  : null,
            ),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
