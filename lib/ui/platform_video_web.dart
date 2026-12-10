import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:web/web.dart' as web;
import '../domain/models.dart';
import '../domain/youtube_failure.dart';
import '../app/app_controller.dart';
import '../playback/playback_controller.dart';
import 'components.dart';
import 'radio_video_cabinet.dart';

Widget platformVideoScreen(
  Content content, {
  VoidCallback? onEnded,
  bool autoPlay = false,
  bool embedded = false,
}) => WebVideoScreen(
  content,
  onEnded: onEnded,
  autoPlay: autoPlay,
  embedded: embedded,
);

class WebVideoScreen extends StatefulWidget {
  const WebVideoScreen(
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
  State<WebVideoScreen> createState() => _WebVideoScreenState();
}

class _WebVideoScreenState extends State<WebVideoScreen>
    with WidgetsBindingObserver {
  web.HTMLIFrameElement? _frame;
  late final PlaybackController _playback;
  late final JSFunction _listener;
  late final Future<void> Function() _pauseCallback;
  Timer? _timeout;
  Completer<void>? _pauseAck;
  bool _ready = false, _playing = false, _recorded = false;
  bool _endedNotified = false;
  bool _failed = false;
  bool get _canControl => _ready && !_failed;
  String? _error;
  GlobalKey _viewKey = GlobalKey();
  late bool _radioMode;
  double _position = 0, _duration = 0, _volume = 100;

  @override
  void initState() {
    super.initState();
    _radioMode = widget.content.tags.contains('music');
    _playback = context.read<PlaybackController>();
    _pauseCallback = _pause;
    _playback.pauseWebVideo = _pauseCallback;
    unawaited(_playback.pause());
    WidgetsBinding.instance.addObserver(this);
    _listener = ((web.Event event) => _onMessage(
      event as web.MessageEvent,
    )).toJS;
    web.window.addEventListener('message', _listener);
    _startTimeout();
  }

  void _startTimeout() {
    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: 20), () {
      if (mounted && !_ready) {
        setState(
          () => _error =
              'Player chưa tải được. Kiểm tra mạng hoặc thử mở trên YouTube.',
        );
      }
    });
  }

  void _createFrame(Object element) {
    final frame = element as web.HTMLIFrameElement;
    _frame = frame;
    frame.title = 'YouTube · ${widget.content.title}';
    frame.allow = 'autoplay; encrypted-media; fullscreen; picture-in-picture';
    frame.allowFullscreen = true;
    frame.referrerPolicy = 'strict-origin-when-cross-origin';
    frame.style
      ..width = '100%'
      ..height = '100%'
      ..border = '0';
    frame.src = Uri.base
        .resolve('youtube_player.html')
        .replace(
          fragment: widget.content.uri,
          queryParameters: {
            'autoplay': widget.autoPlay ? '1' : '0',
            'radio': _radioMode ? '1' : '0',
          },
        )
        .toString();
  }

  void _onMessage(web.MessageEvent event) {
    if (!mounted ||
        event.origin != Uri.base.origin ||
        _frame == null ||
        event.source != _frame!.contentWindow) {
      return;
    }
    final raw = event.data;
    if (raw == null || !raw.isA<JSString>()) return;
    Object? decoded;
    try {
      decoded = jsonDecode((raw as JSString).toDart);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['channel'] != 'chillhub-youtube' ||
        decoded['videoId'] != widget.content.uri) {
      return;
    }
    switch (decoded['type']) {
      case 'ready':
        _timeout?.cancel();
        setState(() {
          _ready = true;
          if (!_failed) _error = null;
        });
      case 'state':
        if (decoded['state'] == 1) _endedNotified = false;
        if (decoded['state'] == 0 && !_endedNotified) {
          _endedNotified = true;
          widget.onEnded?.call();
        }
        _playing = decoded['state'] == 1 || decoded['state'] == 3;
        setState(() {});
        if (!_playing) _completePause();
        if (decoded['state'] == 1) {
          unawaited(_playback.pause());
          if (!_recorded) {
            _recorded = true;
            unawaited(context.read<AppController>().record(widget.content));
          }
        }
      case 'paused':
        _playing = false;
        setState(() {});
        _completePause();
      case 'progress':
        if (_failed) return;
        final seconds = decoded['seconds'];
        final duration = decoded['duration'];
        if (seconds is num &&
            duration is num &&
            seconds.isFinite &&
            duration.isFinite) {
          setState(() {
            _duration = duration.toDouble().clamp(0, double.infinity);
            _position = seconds.toDouble().clamp(0, _duration);
          });
        }
      case 'error':
        final errorCode = decoded['code'];
        _timeout?.cancel();
        _playing = false;
        _completePause();
        setState(() {
          _ready = true;
          _failed = true;
          _position = 0;
          _duration = 0;
          _error = youtubeFailureMessage(errorCode);
        });
      case 'blocked':
        setState(
          () => _error =
              'Trình duyệt chặn tự phát. Thử bấm Phát; nếu vẫn bị chặn, chuyển sang Video và bấm nút phát của YouTube.',
        );
    }
  }

  void _completePause() {
    final ack = _pauseAck;
    if (ack != null && !ack.isCompleted) ack.complete();
    _pauseAck = null;
  }

  void _command(String type, {double? value, String? mode}) {
    _frame?.contentWindow?.postMessage(
      jsonEncode({
        'channel': 'chillhub-youtube',
        'videoId': widget.content.uri,
        'type': type,
        'value': value,
        'mode': mode,
      }).toJS,
      Uri.base.origin.toJS,
    );
  }

  void _mode(bool radio) {
    setState(() => _radioMode = radio);
    _command('mode', mode: radio ? 'radio' : 'video');
  }

  Future<void> _pause() async {
    if (!_playing) return;
    final ack = _pauseAck ??= Completer<void>();
    _frame?.contentWindow?.postMessage(
      jsonEncode({
        'channel': 'chillhub-youtube',
        'videoId': widget.content.uri,
        'type': 'pause',
      }).toJS,
      Uri.base.origin.toJS,
    );
    await ack.future.timeout(const Duration(seconds: 3));
  }

  void _retry() {
    _endedNotified = false;
    setState(() {
      _viewKey = GlobalKey();
      _ready = false;
      _failed = false;
      _error = null;
      _playing = false;
    });
    _startTimeout();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Focusing the YouTube iframe makes Flutter inactive; it does not hide the tab.
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_pause());
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    web.window.removeEventListener('message', _listener);
    if (identical(_playback.pauseWebVideo, _pauseCallback)) {
      _playback.pauseWebVideo = null;
    }
    _frame?.src = 'about:blank';
    _completePause();
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final ok = await launchUrl(
        Uri.https('www.youtube.com', '/watch', {'v': widget.content.uri}),
        webOnlyWindowName: '_blank',
      );
      if (!ok && mounted) message(context, 'Không mở được YouTube.');
    } on Exception {
      if (mounted) message(context, 'Không mở được YouTube.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.content;
    final app = context.watch<AppController>();
    final frame = HtmlElementView.fromTagName(
      key: _viewKey,
      tagName: 'iframe',
      onElementCreated: _createFrame,
    );
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(
                c.tags.contains('music') ? 'Nghe nhạc · YouTube' : 'Xem video',
              ),
            ),
      body: SafeArea(
        child: PageBody(
          children: [
            if (c.tags.contains('music')) ...[
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Radio'),
                    selected: _radioMode,
                    onSelected: _ready ? (_) => _mode(true) : null,
                  ),
                  ChoiceChip(
                    label: const Text('Video'),
                    selected: !_radioMode,
                    onSelected: _ready ? (_) => _mode(false) : null,
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (_radioMode)
              RadioVideoCabinet(
                volume: _volume,
                enabled: _canControl,
                onVolumeChanged: (v) {
                  setState(() => _volume = v);
                  _command('volume', value: v);
                },
                child: frame,
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 200,
                  minHeight: 200,
                ),
                child: AspectRatio(aspectRatio: 16 / 9, child: frame),
              ),
            if (_radioMode) ...[
              const SizedBox(height: 12),
              Slider(
                label: durationLabel(Duration(seconds: _position.round())),
                value: _position.clamp(0, _duration),
                max: _duration > 0 ? _duration : 1,
                onChanged: _canControl && _duration > 0
                    ? (v) => _command('seek', value: v)
                    : null,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(durationLabel(Duration(seconds: _position.round()))),
                  Text(durationLabel(Duration(seconds: _duration.round()))),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: FilledButton.icon(
                  onPressed: _canControl
                      ? () {
                          if (_playing) {
                            unawaited(_pause());
                          } else {
                            _command('play');
                          }
                        }
                      : null,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  label: Text(_playing ? 'Tạm dừng' : 'Phát nhạc'),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.volume_up_outlined),
                  Expanded(
                    child: Slider(
                      label: 'Âm lượng ${_volume.round()}%',
                      value: _volume,
                      max: 100,
                      onChanged: _canControl
                          ? (v) {
                              setState(() => _volume = v);
                              _command('volume', value: v);
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ],
            if (!_ready)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_failed)
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: _open,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Nghe / xem trên YouTube'),
                ),
              ),
            const SizedBox(height: 20),
            Text(c.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(c.creator),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tải lại player'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => app.toggleFavorite(c),
                  icon: Icon(
                    app.favorites.contains(c.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                  label: const Text('Lưu vào Thư viện'),
                ),
                TextButton.icon(
                  onPressed: _open,
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Mở trên YouTube'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _failed
                  ? 'Nguồn này chưa phát được trong app. Chọn bài khác hoặc dùng nút mở YouTube phía trên.'
                  : _radioMode
                  ? 'Nguồn phát: YouTube · ảnh bìa phủ phần hình; nhạc vẫn phát qua YouTube. Chuyển sang Video để thao tác trực tiếp.'
                  : 'Nhạc audio đã tạm dừng. Bấm Phát trong player YouTube để xem; khi quay lại, audio không tự phát tiếp.',
            ),
          ],
        ),
      ),
    );
  }
}
