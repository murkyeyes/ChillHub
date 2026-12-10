import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../domain/models.dart';
import '../data/database.dart';

class PlaybackController extends ChangeNotifier {
  PlaybackController(this.database);
  final AppDatabase database;
  final AudioPlayer audio = AudioPlayer(handleInterruptions: false);
  YoutubePlayerController? video;
  Future<void> Function()? pauseWebVideo;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  List<Content> queue = const [];
  Content? get current {
    final i = audio.currentIndex;
    return i != null && i < queue.length ? queue[i] : null;
  }

  String? error;
  bool loading = false;
  DateTime? sleepUntil;
  Timer? _sleepTimer, _checkpoint;
  int _generation = 0;
  String? _recorded;
  Future<void> Function()? onHistory;

  Future<void> init(List<Content> catalog) async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _subscriptions.add(
      session.interruptionEventStream.listen((event) {
        if (event.begin) unawaited(pause());
      }),
    );
    _subscriptions.add(
      session.becomingNoisyEventStream.listen((_) {
        unawaited(pause());
      }),
    );
    _subscriptions.add(
      audio.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          unawaited(audio.pause());
        }
        if (state.playing && state.processingState == ProcessingState.ready) {
          unawaited(_record());
        }
        notifyListeners();
      }),
    );
    _subscriptions.add(
      audio.currentIndexStream.listen((_) {
        _recorded = null;
        if (audio.playing) unawaited(_record());
        notifyListeners();
      }),
    );
    _subscriptions.add(
      audio.errorStream.listen((e) {
        error = 'Bài này không phát được. Hãy chọn bài khác.';
        notifyListeners();
      }),
    );
    _subscriptions.add(
      audio.durationStream.listen((_) {
        notifyListeners();
      }),
    );
    _checkpoint = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(save());
      notifyListeners();
    });
    final raw = await database.preference('playback');
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        final ids = (j['queue'] as List<dynamic>).cast<String>();
        final restored = ids
            .map((id) => catalog.where((c) => c.id == id))
            .expand((x) => x)
            .where((c) => c.kind == ContentKind.audio)
            .toList();
        final index = restored.indexWhere((c) => c.id == j['current']);
        if (restored.isNotEmpty) {
          await load(
            restored,
            index: index < 0 ? 0 : index,
            start: Duration(milliseconds: j['position'] as int? ?? 0),
            autoPlay: false,
          );
          await audio.setLoopMode(
            LoopMode.values[(j['repeat'] as int? ?? 0).clamp(0, 2)],
          );
          await audio.setShuffleModeEnabled(j['shuffle'] as bool? ?? false);
        }
      } on FormatException {
        error = 'Phiên nghe cũ không hợp lệ; hãy chọn lại bài.';
      }
    }
  }

  Future<void> _record() async {
    final c = current;
    if (c == null || _recorded == c.id || loading) return;
    _recorded = c.id;
    await database.record(c.id);
    await onHistory?.call();
  }

  Future<void> load(
    List<Content> tracks, {
    int index = 0,
    Duration start = Duration.zero,
    bool autoPlay = true,
  }) async {
    if (tracks.isEmpty) return;
    final generation = ++_generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await pauseWebVideo?.call();
      await video?.pauseVideo();
      await audio.pause();
      queue = List.unmodifiable(
        tracks.where((c) => c.kind == ContentKind.audio),
      );
      if (queue.isEmpty) return;
      final sources = queue
          .map(
            (c) => AudioSource.asset(
              c.uri,
              tag: MediaItem(
                id: c.id,
                title: c.title,
                artist: c.creator,
                album: 'ChillHub Originals',
              ),
            ),
          )
          .toList();
      await audio.setAudioSources(
        sources,
        initialIndex: index.clamp(0, queue.length - 1),
        initialPosition: start,
      );
      if (generation != _generation) return;
      loading = false;
      if (autoPlay) unawaited(_play());
      await save();
    } on Exception {
      error = 'Không mở được audio. Thử bài khác hoặc khởi động lại ứng dụng.';
    } finally {
      if (generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _play() async {
    try {
      await pauseWebVideo?.call();
      await video?.pauseVideo();
      await audio.play();
    } on Exception {
      error = 'Không phát được audio.';
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (audio.playing) {
      await pause();
      return;
    }
    if (audio.processingState == ProcessingState.completed) {
      await audio.seek(Duration.zero, index: 0);
    }
    unawaited(_play());
  }

  AudioSource _source(Content c) {
    final metadata = MediaItem(
      id: c.id,
      title: c.title,
      artist: c.creator,
      album: c.source,
      artUri: validHttps(c.image) ? Uri.parse(c.image) : null,
    );
    return validHttps(c.uri)
        ? AudioSource.uri(Uri.parse(c.uri), tag: metadata)
        : AudioSource.asset(c.uri, tag: metadata);
  }

  Future<void> jump(int index) async {
    if (loading || index < 0 || index >= queue.length) return;
    await audio.seek(Duration.zero, index: index);
    unawaited(_play());
    await save();
    notifyListeners();
  }

  Future<bool> enqueue(Content c) async {
    if (c.kind != ContentKind.audio) {
      throw ArgumentError('Hàng chờ audio chỉ nhận audio.');
    }
    if (loading || queue.any((item) => item.id == c.id)) return false;
    if (queue.isEmpty) {
      await load([c], autoPlay: false);
      return error == null;
    }
    loading = true;
    notifyListeners();
    try {
      await audio.addAudioSource(_source(c));
      queue = List.unmodifiable([...queue, c]);
      await save();
      return true;
    } on Exception {
      error = 'Không thêm được bài. Hãy thử lại.';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> removeQueued(String id) async {
    if (loading || current?.id == id) return;
    final index = queue.indexWhere((c) => c.id == id);
    if (index < 0) return;
    loading = true;
    notifyListeners();
    try {
      await audio.removeAudioSourceAt(index);
      queue = List.unmodifiable(queue.where((c) => c.id != id));
      await save();
    } on Exception {
      error = 'Không xóa được bài khỏi hàng chờ.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> volume(double value) async {
    await audio.setVolume(value.clamp(0, 1));
    notifyListeners();
  }

  Future<void> pause() async {
    await audio.pause();
    await save();
    notifyListeners();
  }

  Future<void> next() async {
    if (audio.hasNext) {
      await audio.seekToNext();
    } else if (audio.loopMode == LoopMode.all) {
      await audio.seek(Duration.zero, index: 0);
    } else {
      await pause();
    }
    await save();
  }

  Future<void> previous() async {
    if (audio.hasPrevious) {
      await audio.seekToPrevious();
    } else {
      await audio.seek(Duration.zero);
    }
    await save();
  }

  Future<void> seek(Duration position) async {
    await audio.seek(position);
    await save();
  }

  Future<void> repeat() async {
    await audio.setLoopMode(LoopMode.values[(audio.loopMode.index + 1) % 3]);
    await save();
    notifyListeners();
  }

  Future<void> shuffle() async {
    await audio.setShuffleModeEnabled(!audio.shuffleModeEnabled);
    await save();
    notifyListeners();
  }

  Future<void> prepareVideo(YoutubePlayerController controller) async {
    ++_generation;
    await pause();
    video = controller;
    loading = false;
    notifyListeners();
  }

  Future<void> save() async {
    final c = current;
    if (c == null) return;
    await database.setPreference(
      'playback',
      jsonEncode({
        'queue': queue.map((c) => c.id).toList(),
        'current': c.id,
        'position': audio.position.inMilliseconds,
        'repeat': audio.loopMode.index,
        'shuffle': audio.shuffleModeEnabled,
      }),
    );
  }

  void sleep(int? minutes) {
    _sleepTimer?.cancel();
    sleepUntil = minutes == null
        ? null
        : DateTime.now().add(Duration(minutes: minutes));
    if (minutes != null) {
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        sleepUntil = null;
        unawaited(pause());
        notifyListeners();
      });
    }
    notifyListeners();
  }

  Future<void> clear() async {
    ++_generation;
    _sleepTimer?.cancel();
    sleepUntil = null;
    await pauseWebVideo?.call();
    await video?.pauseVideo();
    await audio.stop();
    await audio.clearAudioSources();
    queue = const [];
    error = null;
    loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _checkpoint?.cancel();
    for (final sub in _subscriptions) {
      unawaited(sub.cancel());
    }
    unawaited(audio.dispose());
    unawaited(video?.close());
    super.dispose();
  }
}
