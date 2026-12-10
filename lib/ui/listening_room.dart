import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import '../app/app_controller.dart';
import '../domain/models.dart';
import '../playback/playback_controller.dart';
import 'components.dart';
import 'platform_video.dart'
    if (dart.library.js_interop) 'platform_video_web.dart';

class ListeningRoomScreen extends StatefulWidget {
  const ListeningRoomScreen({
    super.key,
    required this.tracks,
    required this.title,
  });
  final List<Content> tracks;
  final String title;
  @override
  State<ListeningRoomScreen> createState() => _ListeningRoomScreenState();
}

class _ListeningRoomScreenState extends State<ListeningRoomScreen> {
  late List<Content> _videos;
  int _index = 0;
  int _videoGeneration = 0;
  bool _repeat = false, _shuffle = false, _autoPlay = false;
  bool get _audio => widget.tracks.first.kind == ContentKind.audio;
  @override
  void initState() {
    super.initState();
    _videos = List.of(widget.tracks);
    if (_audio) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final p = context.read<PlaybackController>();
          if (p.queue.isEmpty) {
            unawaited(p.load(widget.tracks, autoPlay: false));
          }
        }
      });
    }
  }

  void _move(int direction, {bool ended = false}) {
    if (_videos.isEmpty) return;
    var next = _index + direction;
    if (_shuffle && _videos.length > 1) {
      next =
          (_index + 1 + Random().nextInt(_videos.length - 1)) % _videos.length;
    }
    if (next >= _videos.length) {
      if (!_repeat) {
        if (ended) message(context, 'Đã phát hết hàng chờ.');
        return;
      }
      next = 0;
    }
    if (next < 0) return;
    setState(() {
      _index = next;
      _videoGeneration++;
      _autoPlay = true;
    });
  }

  Future<void> _add() async {
    final app = context.read<AppController>();
    final all = app.content
        .where(
          (c) => _audio
              ? c.kind == ContentKind.audio
              : c.kind == ContentKind.video && c.tags.contains('music'),
        )
        .toList();
    final selected = await showModalBottomSheet<Content>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _TrackPicker(all),
    );
    if (selected == null || !mounted) return;
    if (_audio) {
      final added = await context.read<PlaybackController>().enqueue(selected);
      if (mounted) {
        message(
          context,
          added ? 'Đã thêm vào hàng chờ' : 'Bài đã có hoặc player đang tải.',
        );
      }
    } else {
      if (_videos.any((c) => c.id == selected.id)) {
        message(context, 'Bài đã có trong hàng chờ.');
        return;
      }
      setState(() => _videos.add(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlaybackController>();
    final queue = _audio ? p.queue : _videos;
    final selected = _audio
        ? p.current
        : (_videos.isEmpty ? null : _videos[_index]);
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final queuePanel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Hàng chờ · ${queue.length}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: 'Thêm bài',
              onPressed: p.loading ? null : _add,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: p.loading ? null : _add,
          icon: const Icon(Icons.search),
          label: const Text('Tìm bài để thêm'),
        ),
        const SizedBox(height: 12),
        if (queue.isEmpty)
          const EmptyState(
            title: 'Hàng chờ còn trống',
            detail: 'Thêm một bài để bắt đầu nghe.',
          ),
        ...queue.indexed.map((entry) {
          final c = entry.$2;
          final active = c.id == selected?.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: active
                  ? Theme.of(context).colorScheme.secondaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: Cover(c, size: 44),
                title: Text(
                  c.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  active ? 'Đang chọn' : c.creator,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: p.loading
                    ? null
                    : () {
                        if (_audio) {
                          unawaited(p.jump(entry.$1));
                        } else {
                          setState(() {
                            _index = entry.$1;
                            _videoGeneration++;
                            _autoPlay = true;
                          });
                        }
                      },
                trailing: IconButton(
                  tooltip: active ? 'Bài đang chọn' : 'Xóa khỏi hàng chờ',
                  onPressed: active || p.loading
                      ? null
                      : () {
                          if (_audio) {
                            unawaited(p.removeQueued(c.id));
                          } else {
                            setState(() {
                              final before = entry.$1 < _index;
                              _videos.removeAt(entry.$1);
                              if (before) _index--;
                            });
                          }
                        },
                  icon: Icon(active ? Icons.equalizer : Icons.close),
                ),
              ),
            ),
          );
        }),
      ],
    );
    final playerPanel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_audio) ...[
          _RadioDeck(
            content: selected,
            playing: p.audio.playing,
            onPlay: p.loading || selected == null ? null : () => p.toggle(),
          ),
          const SizedBox(height: 24),
          Text(
            selected?.title ?? 'Góc nghe của bạn',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          if (selected != null)
            Text(selected.creator, textAlign: TextAlign.center),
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
                        ? (v) => p.seek(Duration(milliseconds: v.round()))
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Ngẫu nhiên',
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
                onPressed: p.loading || selected == null
                    ? null
                    : () => p.toggle(),
                child: Icon(
                  p.audio.playing ? Icons.pause : Icons.play_arrow,
                  semanticLabel: p.audio.playing ? 'Tạm dừng' : 'Phát nhạc',
                ),
              ),
              IconButton(
                tooltip: 'Bài tiếp',
                onPressed: p.loading ? null : () => p.next(),
                icon: const Icon(Icons.skip_next),
              ),
              IconButton(
                tooltip: 'Đổi chế độ lặp',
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
          Row(
            children: [
              const Icon(Icons.volume_up_outlined),
              Expanded(
                child: Slider(
                  label: 'Âm lượng ${(p.audio.volume * 100).round()}%',
                  value: p.audio.volume.clamp(0, 1),
                  onChanged: p.volume,
                ),
              ),
            ],
          ),
          if (p.loading) const LinearProgressIndicator(),
          if (p.error != null)
            Text(
              p.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ] else if (selected != null) ...[
          SizedBox(
            height: MediaQuery.sizeOf(
              context,
            ).height.clamp(500, 700).toDouble(),
            child: KeyedSubtree(
              key: ValueKey('${selected.id}:$_videoGeneration'),
              child: platformVideoScreen(
                selected,
                embedded: true,
                autoPlay: _autoPlay,
                onEnded: () => _move(1, ended: true),
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              IconButton(
                tooltip: 'Ngẫu nhiên',
                isSelected: _shuffle,
                onPressed: () => setState(() => _shuffle = !_shuffle),
                icon: const Icon(Icons.shuffle),
              ),
              OutlinedButton.icon(
                onPressed: _index > 0 ? () => _move(-1) : null,
                icon: const Icon(Icons.skip_previous),
                label: const Text('Bài trước'),
              ),
              OutlinedButton.icon(
                onPressed: _index < _videos.length - 1 || _repeat
                    ? () => _move(1)
                    : null,
                icon: const Icon(Icons.skip_next),
                label: const Text('Bài tiếp'),
              ),
              IconButton(
                tooltip: 'Lặp hàng chờ',
                isSelected: _repeat,
                onPressed: () => setState(() => _repeat = !_repeat),
                icon: const Icon(Icons.repeat),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Chọn Radio để nghe với ảnh bìa hoặc Video để hiện hình. Hàng chờ tự chọn bài tiếp khi bài hiện tại kết thúc; nếu trình duyệt chặn tự phát, bấm Phát nhạc.',
          ),
        ],
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text('Phòng nghe · ${widget.title}'),
        actions: [
          IconButton(
            tooltip: 'Thêm vào hàng chờ',
            onPressed: p.loading ? null : _add,
            icon: const Icon(Icons.playlist_add),
          ),
        ],
      ),
      body: SafeArea(
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 330,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: queuePanel,
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: playerPanel,
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [playerPanel, const SizedBox(height: 28), queuePanel],
              ),
      ),
    );
  }
}

class _RadioDeck extends StatelessWidget {
  const _RadioDeck({
    required this.content,
    required this.playing,
    required this.onPlay,
  });
  final Content? content;
  final bool playing;
  final VoidCallback? onPlay;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.radio_outlined),
              Text(
                'ChillHub Radio',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Icon(
                playing ? Icons.graphic_eq : Icons.music_note,
                color: colors.primary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Icon(Icons.speaker_outlined, size: 48, color: colors.outline),
              if (content != null)
                ClipOval(child: Cover(content!, size: 96))
              else
                Icon(Icons.album_outlined, size: 96, color: colors.primary),
              Icon(Icons.speaker_outlined, size: 48, color: colors.outline),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: onPlay,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            label: Text(playing ? 'Tạm dừng' : 'Bấm để nghe'),
          ),
          const SizedBox(height: 8),
          Text(
            'Audio · nghe trên thiết bị này',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TrackPicker extends StatefulWidget {
  const _TrackPicker(this.tracks);
  final List<Content> tracks;
  @override
  State<_TrackPicker> createState() => _TrackPickerState();
}

class _TrackPickerState extends State<_TrackPicker> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final results = widget.tracks
        .where(
          (c) => '${c.title} ${c.creator}'.toLowerCase().contains(
            query.trim().toLowerCase(),
          ),
        )
        .toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .75,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Text(
              'Thêm bài vào hàng chờ',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Tên bài hoặc nghệ sĩ trong catalog',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => query = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  if (results.isEmpty)
                    const EmptyState(
                      title: 'Chưa tìm thấy bài',
                      detail: 'Thử từ khóa khác.',
                    ),
                  ...results.map(
                    (c) => ListTile(
                      leading: Cover(c, size: 44),
                      title: Text(
                        c.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(c.creator),
                      trailing: const Icon(Icons.add),
                      onTap: () => Navigator.pop(context, c),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
