import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart' as audio;
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../theme/apron_design_theme.dart';

@immutable
class ApronVideoSource {
  const ApronVideoSource({
    required this.url,
    this.title,
    this.summary,
    this.poster,
    this.cc,
  });

  final String url;
  final String? title;
  final String? summary;
  final String? poster;
  final String? cc;
}

/// Apron video player with poster, captions, speed, volume, playlist and
/// standard fullscreen playback. Theater mode is intentionally not included.
class ApronVideo extends StatefulWidget {
  const ApronVideo({
    this.url,
    this.src,
    this.source,
    this.poster,
    this.cc,
    this.primaryColor,
    this.autoPlay = false,
    this.looping = false,
    this.aspectRatio = 16 / 9,
    super.key,
  }) : assert(url != null || src != null || source != null);

  final String? url;
  final String? src;

  /// Accepts [String] and [ApronVideoSource] items.
  final List<Object>? source;
  final String? poster;
  final String? cc;
  final Color? primaryColor;
  final bool autoPlay;
  final bool looping;
  final double aspectRatio;

  @override
  State<ApronVideo> createState() => _ApronVideoState();
}

class _ApronVideoState extends State<ApronVideo> {
  VideoPlayerController? _controller;
  late List<ApronVideoSource> _items;
  int _index = 0;
  bool _loading = true;
  bool _showPoster = true;
  bool _captionsEnabled = true;
  bool _controlsVisible = true;
  bool _wasPlaying = false;
  bool _muted = false;
  double _speed = 1;
  Object? _error;
  Timer? _controlsTimer;

  ApronVideoSource get _current => _items[_index];

  @override
  void initState() {
    super.initState();
    _items = _videoItems(widget);
    _initialize();
  }

  @override
  void didUpdateWidget(covariant ApronVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        oldWidget.src != widget.src ||
        oldWidget.source != widget.source) {
      _items = _videoItems(widget);
      _index = 0;
      _initialize();
    }
  }

  Future<void> _initialize({bool play = false}) async {
    final old = _controller;
    _controller = null;
    await old?.dispose();
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _showPoster = true;
    });
    final controller =
        VideoPlayerController.networkUrl(Uri.parse(_current.url));
    _controller = controller;
    controller.addListener(_onVideoChanged);
    try {
      await controller.initialize();
      await controller.setLooping(widget.looping && _items.length == 1);
      await controller.setVolume(1);
      await controller.setPlaybackSpeed(_speed);
      if (_current.cc case final cc?) {
        await controller.setClosedCaptionFile(_loadCaption(cc));
      }
      if (play || widget.autoPlay) {
        await controller.play();
        _showPoster = false;
      }
      if (mounted) setState(() => _loading = false);
    } catch (error) {
      if (mounted && identical(controller, _controller)) {
        setState(() {
          _loading = false;
          _error = error;
        });
      }
    }
  }

  Future<ClosedCaptionFile> _loadCaption(String url) async {
    final data = await NetworkAssetBundle(Uri.parse(url)).loadString(url);
    return SubRipCaptionFile(data);
  }

  void _onVideoChanged() {
    final controller = _controller;
    if (!mounted || controller == null) return;
    if (controller.value.isCompleted && _items.length > 1) {
      _select((_index + 1) % _items.length, play: true);
      return;
    }
    _syncPlaybackState(controller.value.isPlaying);
    setState(() {});
  }

  void _syncPlaybackState(bool playing) {
    if (_wasPlaying == playing) return;
    _wasPlaying = playing;
    if (playing) {
      unawaited(WakelockPlus.enable());
      _scheduleControlHide();
    } else {
      unawaited(WakelockPlus.disable());
      _controlsTimer?.cancel();
      if (!_controlsVisible && mounted) {
        setState(() => _controlsVisible = true);
      }
    }
  }

  void _scheduleControlHide() {
    _controlsTimer?.cancel();
    if (!_wasPlaying) return;
    _controlsTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _controller?.value.isPlaying == true) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _onVideoSurfaceTap() {
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
      _scheduleControlHide();
    } else if (_controller?.value.isPlaying == true) {
      setState(() => _controlsVisible = false);
      _controlsTimer?.cancel();
    } else {
      _togglePlay();
    }
  }

  Future<void> _select(int index, {bool play = false}) async {
    if (index == _index && _controller != null) return;
    setState(() => _index = index);
    await _initialize(play: play);
  }

  Future<void> _togglePlay() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      setState(() => _showPoster = false);
      await controller.play();
    }
  }

  @override
  void dispose() {
    _controlsTimer?.cancel();
    if (_wasPlaying) unawaited(WakelockPlus.disable());
    _controller?.removeListener(_onVideoChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final accent = widget.primaryColor ?? ApronColors.secondary500;
    final controller = _controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: ColoredBox(
            color: Colors.black,
            child: AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (controller != null && controller.value.isInitialized)
                    FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: controller.value.size.width,
                        height: controller.value.size.height,
                        child: VideoPlayer(controller),
                      ),
                    ),
                  if (_showPoster && _current.poster != null)
                    Image.network(
                      _current.poster!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  if (_loading)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  if (_error != null) _MediaError(onRetry: _initialize),
                  if (!_loading && _error == null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _onVideoSurfaceTap,
                    ),
                  if (!_loading &&
                      _error == null &&
                      controller?.value.isPlaying != true &&
                      _controlsVisible)
                    Center(
                      child: _RoundMediaButton(
                        icon: Icons.play_arrow_rounded,
                        size: 58,
                        onPressed: _togglePlay,
                      ),
                    ),
                  if (_captionsEnabled &&
                      controller != null &&
                      controller.value.caption.text.isNotEmpty)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      left: 20,
                      right: 20,
                      bottom: _controlsVisible ? 58 : 12,
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: .72),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Text(
                              controller.value.caption.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (!_loading && _error == null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Listener(
                        onPointerDown: (_) => _scheduleControlHide(),
                        child: AnimatedOpacity(
                          opacity: _controlsVisible ? 1 : 0,
                          duration: const Duration(milliseconds: 180),
                          child: IgnorePointer(
                            ignoring: !_controlsVisible,
                            child: _videoControls(theme, accent),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_items.length > 1) ...[
          const SizedBox(height: 12),
          _Playlist<ApronVideoSource>(
            items: _items,
            selected: _index,
            title: (item, index) => item.title ?? '视频 ${index + 1}',
            summary: (item) => item.summary,
            poster: (item) => item.poster,
            onSelected: (index) => _select(index, play: true),
          ),
        ],
      ],
    );
  }

  Widget _videoControls(ApronDesignTheme theme, Color accent) {
    final controller = _controller!;
    final value = controller.value;
    final duration = value.duration;
    final position = value.position > duration ? duration : value.position;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xD9000000)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  activeTrackColor: accent,
                  inactiveTrackColor: Colors.white38,
                  thumbColor: accent,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: SliderComponentShape.noOverlay,
                ),
                child: Slider(
                  key: const ValueKey('apron_video_progress_slider'),
                  value: position.inMilliseconds.toDouble(),
                  max: duration.inMilliseconds
                      .clamp(1, double.maxFinite)
                      .toDouble(),
                  onChanged: (value) =>
                      controller.seekTo(Duration(milliseconds: value.round())),
                ),
              ),
            ),
            Row(
              children: [
                _MediaIconButton(
                  icon: value.isPlaying ? Icons.pause : Icons.play_arrow,
                  tooltip: value.isPlaying ? '暂停' : '播放',
                  onPressed: _togglePlay,
                ),
                if (_items.length > 1)
                  _MediaIconButton(
                    icon: Icons.skip_next,
                    tooltip: '下一个',
                    onPressed: () =>
                        _select((_index + 1) % _items.length, play: true),
                  ),
                Flexible(
                  child: Text(
                    '${_time(position)} / ${_time(duration)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
                const Spacer(),
                _MediaIconButton(
                  icon: _muted ? Icons.volume_off : Icons.volume_up,
                  tooltip: _muted ? '取消静音' : '静音',
                  onPressed: () async {
                    _muted = !_muted;
                    await controller.setVolume(_muted ? 0 : 1);
                    setState(() {});
                  },
                ),
                PopupMenuButton<double>(
                  initialValue: _speed,
                  tooltip: '播放速度',
                  color: theme.backgroundElevated,
                  onSelected: (speed) async {
                    _speed = speed;
                    await controller.setPlaybackSpeed(speed);
                    setState(() {});
                  },
                  itemBuilder: (_) => [0.5, 1.0, 1.25, 1.5, 2.0]
                      .map(
                        (speed) => PopupMenuItem(
                          value: speed,
                          child: Text('${speed}x'),
                        ),
                      )
                      .toList(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(
                      '${_speed}x',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
                if (_current.cc != null)
                  _MediaIconButton(
                    icon: Icons.closed_caption,
                    tooltip: _captionsEnabled ? '关闭字幕' : '打开字幕',
                    color: _captionsEnabled ? accent : Colors.white,
                    onPressed: () =>
                        setState(() => _captionsEnabled = !_captionsEnabled),
                  ),
                _MediaIconButton(
                  icon: Icons.fullscreen,
                  tooltip: '全屏',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _VideoFullscreen(
                        controller: controller,
                        captionsEnabled: _captionsEnabled,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

@immutable
class ApronAudioSource {
  const ApronAudioSource({
    required this.url,
    this.title,
    this.summary,
    this.poster,
    this.lyrics,
  });

  final String url;
  final String? title;
  final String? summary;
  final String? poster;
  final String? lyrics;
}

/// Apron audio player with playlist, artwork, volume and synchronized LRC.
class ApronAudio extends StatefulWidget {
  const ApronAudio({
    this.url,
    this.src,
    this.source,
    this.title,
    this.summary,
    this.poster,
    this.lyrics,
    this.primaryColor,
    this.autoPlay = false,
    super.key,
  }) : assert(url != null || src != null || source != null);

  final String? url;
  final String? src;

  /// Accepts [String] and [ApronAudioSource] items.
  final List<Object>? source;
  final String? title;
  final String? summary;
  final String? poster;
  final String? lyrics;
  final Color? primaryColor;
  final bool autoPlay;

  @override
  State<ApronAudio> createState() => _ApronAudioState();
}

class _ApronAudioState extends State<ApronAudio> {
  final _player = audio.AudioPlayer();
  late List<ApronAudioSource> _items;
  final _subscriptions = <StreamSubscription<Object?>>[];
  int _index = 0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _playing = false;
  bool _loading = true;
  bool _muted = false;
  Object? _error;
  List<_LyricLine> _lyrics = const [];
  late final FixedExtentScrollController _lyricController =
      FixedExtentScrollController();
  int _lastLyricIndex = -1;

  ApronAudioSource get _current => _items[_index];

  @override
  void initState() {
    super.initState();
    _items = _audioItems(widget);
    _subscriptions.addAll([
      _player.positionStream.listen((value) {
        if (!mounted) return;
        final lyricIndex = _activeLyric(_lyrics, value);
        setState(() => _position = value);
        if (lyricIndex >= 0 && lyricIndex != _lastLyricIndex) {
          _lastLyricIndex = lyricIndex;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_lyricController.hasClients && lyricIndex < _lyrics.length) {
              _lyricController.animateToItem(
                lyricIndex,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
        }
      }),
      _player.durationStream.listen((value) {
        if (mounted) setState(() => _duration = value ?? Duration.zero);
      }),
      _player.playerStateStream.listen((value) {
        if (!mounted) return;
        setState(() {
          _playing = value.playing;
          _loading = value.processingState == audio.ProcessingState.loading ||
              value.processingState == audio.ProcessingState.buffering;
        });
        if (value.processingState == audio.ProcessingState.completed) {
          if (_items.length > 1 && _index < _items.length - 1) {
            _select(_index + 1, play: true);
          } else {
            _player.seek(Duration.zero);
            _player.pause();
          }
        }
      }),
    ]);
    _initialize();
  }

  Future<void> _initialize({bool play = false}) async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
        _position = Duration.zero;
        _lyrics = const [];
        _lastLyricIndex = -1;
      });
    }
    try {
      await _player.setUrl(_current.url);
      await _player.setVolume(_muted ? 0 : 1);
      if (_current.lyrics case final lyrics?) {
        final data = lyrics.trimLeft().startsWith('[')
            ? lyrics
            : await NetworkAssetBundle(Uri.parse(lyrics)).loadString(lyrics);
        _lyrics = _parseLyrics(data);
      }
      if (play || widget.autoPlay) await _player.play();
      if (mounted) setState(() => _loading = false);
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error;
        });
      }
    }
  }

  Future<void> _select(int index, {bool play = false}) async {
    if (index == _index && !_loading) return;
    setState(() => _index = index);
    await _initialize(play: play);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _lyricController.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    final accent = widget.primaryColor ?? theme.secondary;
    final lyricIndex = _activeLyric(_lyrics, _position);
    final hasPoster = _current.poster != null;
    final height = hasPoster ? 200.0 : 60.0;
    final timeStyle = const TextStyle(
      color: Colors.white,
      fontSize: 11,
      fontFamily: 'monospace',
    );
    final playButton = SizedBox.square(
      dimension: 28,
      child: Material(
        color: Colors.white70,
        shape: const CircleBorder(),
        child: IconButton(
          padding: EdgeInsets.zero,
          onPressed: _loading || _error != null
              ? null
              : () => _playing ? _player.pause() : _player.play(),
          icon: Icon(
            _loading
                ? Icons.hourglass_top_rounded
                : _playing
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
            color: Colors.black,
            size: 18,
          ),
        ),
      ),
    );
    final controls = SizedBox(
      height: 40,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _time(_position),
              maxLines: 1,
              style: timeStyle.copyWith(fontSize: 10),
            ),
          ),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_items.length > 1)
                  _MediaIconButton(
                    icon: Icons.skip_previous_rounded,
                    tooltip: '上一首',
                    onPressed: _index > 0
                        ? () => _select(_index - 1, play: true)
                        : null,
                  ),
                playButton,
                if (_items.length > 1)
                  _MediaIconButton(
                    icon: Icons.skip_next_rounded,
                    tooltip: '下一首',
                    onPressed: _index < _items.length - 1
                        ? () => _select(_index + 1, play: true)
                        : null,
                  ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _MediaIconButton(
              icon: _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              tooltip: _muted ? '取消静音' : '静音',
              onPressed: () {
                _muted = !_muted;
                _player.setVolume(_muted ? 0 : 1);
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
    final playerSurface = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: const Color(0xFF393939),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasPoster)
                Image.network(
                  _current.poster!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              if (_lyrics.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: hasPoster ? 0 : 60,
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: hasPoster ? .4 : .3),
                    child: Center(
                      child: SizedBox(
                        height: 120,
                        child: ListWheelScrollView.useDelegate(
                          controller: _lyricController,
                          physics: const NeverScrollableScrollPhysics(),
                          itemExtent: 32,
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: _lyrics.length,
                            builder: (_, index) => Center(
                              child: Text(
                                _lyrics[index].text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: index == lyricIndex
                                      ? Colors.white
                                      : Colors.white54,
                                  fontSize: index == lyricIndex ? 17 : 14,
                                  fontWeight: index == lyricIndex
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  shadows: const [
                                    Shadow(blurRadius: 8, color: Colors.black),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (_loading)
                Center(
                  child: SizedBox.square(
                    dimension: 34,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: hasPoster ? Colors.white : accent,
                    ),
                  ),
                ),
              if (_error != null)
                Center(
                  child: TextButton(
                    onPressed: _initialize,
                    child: const Text('加载失败，点击重试'),
                  ),
                ),
              if (hasPoster)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 100,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xB3000000)],
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 32),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              activeTrackColor: accent,
                              inactiveTrackColor: Colors.white38,
                              thumbColor: Colors.white,
                              thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 0),
                              overlayShape: SliderComponentShape.noOverlay,
                            ),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Slider(
                                key: const ValueKey(
                                    'apron_audio_progress_slider'),
                                value: _position.inMilliseconds
                                    .clamp(0, _duration.inMilliseconds)
                                    .toDouble(),
                                max: _duration.inMilliseconds
                                    .clamp(1, 1 << 53)
                                    .toDouble(),
                                onChanged: _error == null
                                    ? (value) => _player.seek(
                                        Duration(milliseconds: value.round()))
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: SizedBox(height: 40, child: controls),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: controls,
                ),
            ],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasPoster)
          AspectRatio(aspectRatio: 16 / 9, child: playerSurface)
        else
          playerSurface,
        if (_current.title != null || _current.summary != null) ...[
          const SizedBox(height: 8),
          if (_current.title != null)
            Text(_current.title!,
                style: TextStyle(
                    color: theme.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          if (_current.summary != null)
            Text(_current.summary!,
                style: TextStyle(color: theme.textSecondary, fontSize: 12)),
        ],
        if (_items.length > 1) ...[
          const SizedBox(height: 12),
          _Playlist<ApronAudioSource>(
            items: _items,
            selected: _index,
            title: (item, index) => item.title ?? '音频 ${index + 1}',
            summary: (item) => item.summary,
            poster: (item) => item.poster,
            onSelected: (index) => _select(index, play: true),
          ),
        ],
      ],
    );
  }
}

class _VideoFullscreen extends StatefulWidget {
  const _VideoFullscreen({
    required this.controller,
    required this.captionsEnabled,
  });

  final VideoPlayerController controller;
  final bool captionsEnabled;

  @override
  State<_VideoFullscreen> createState() => _VideoFullscreenState();
}

class _VideoFullscreenState extends State<_VideoFullscreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    widget.controller.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: widget.controller.value.aspectRatio,
                  child: VideoPlayer(widget.controller),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.controller.value.isPlaying
                    ? widget.controller.pause()
                    : widget.controller.play(),
              ),
              if (widget.captionsEnabled &&
                  widget.controller.value.caption.text.isNotEmpty)
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 36,
                  child: Text(
                    widget.controller.value.caption.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                    ),
                  ),
                ),
              Positioned(
                right: 12,
                top: 8,
                child: _RoundMediaButton(
                  icon: Icons.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Center(
                child: _RoundMediaButton(
                  icon: widget.controller.value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 58,
                  onPressed: () => widget.controller.value.isPlaying
                      ? widget.controller.pause()
                      : widget.controller.play(),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Playlist<T> extends StatelessWidget {
  const _Playlist({
    required this.items,
    required this.selected,
    required this.title,
    required this.summary,
    required this.poster,
    required this.onSelected,
  });

  final List<T> items;
  final int selected;
  final String Function(T, int) title;
  final String? Function(T) summary;
  final String? Function(T) poster;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.backgroundElevated,
        border: Border.all(color: theme.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final active = selected == index;
          return InkWell(
            onTap: () => onSelected(index),
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  _Artwork(url: poster(item), size: 44),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title(item, index),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: active ? theme.secondary : theme.text,
                            fontWeight:
                                active ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        if (summary(item) != null)
                          Text(
                            summary(item)!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: theme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    active ? Icons.graphic_eq : Icons.play_arrow_rounded,
                    color: active ? theme.secondary : theme.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.url, required this.size});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * .15),
      child: ColoredBox(
        color: theme.backgroundSecondary,
        child: SizedBox.square(
          dimension: size,
          child: url == null
              ? Icon(Icons.music_note, color: theme.textSecondary)
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.music_note, color: theme.textSecondary),
                ),
        ),
      ),
    );
  }
}

class _MediaError extends StatelessWidget {
  const _MediaError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white70, size: 30),
            const SizedBox(height: 6),
            const Text('媒体加载失败', style: TextStyle(color: Colors.white)),
            TextButton(
              onPressed: onRetry,
              child: const Text('重试'),
            ),
          ],
        ),
      );
}

class _RoundMediaButton extends StatelessWidget {
  const _RoundMediaButton({
    required this.icon,
    required this.onPressed,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: Material(
          color: Colors.black.withValues(alpha: .62),
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, color: Colors.white),
            padding: EdgeInsets.zero,
          ),
        ),
      );
}

class _MediaIconButton extends StatelessWidget {
  const _MediaIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = Colors.white,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
        padding: EdgeInsets.zero,
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon,
            color: onPressed == null ? color.withValues(alpha: .35) : color,
            size: 21),
      );
}

List<ApronVideoSource> _videoItems(ApronVideo widget) {
  final source = widget.source;
  if (source != null && source.isNotEmpty) {
    return source.map((item) {
      if (item is ApronVideoSource) return item;
      if (item is String) return ApronVideoSource(url: item);
      throw ArgumentError.value(item, 'source', 'Unsupported video source');
    }).toList(growable: false);
  }
  return [
    ApronVideoSource(
      url: widget.url ?? widget.src!,
      poster: widget.poster,
      cc: widget.cc,
    ),
  ];
}

List<ApronAudioSource> _audioItems(ApronAudio widget) {
  final source = widget.source;
  if (source != null && source.isNotEmpty) {
    return source.map((item) {
      if (item is ApronAudioSource) return item;
      if (item is String) return ApronAudioSource(url: item);
      throw ArgumentError.value(item, 'source', 'Unsupported audio source');
    }).toList(growable: false);
  }
  return [
    ApronAudioSource(
      url: widget.url ?? widget.src!,
      title: widget.title,
      summary: widget.summary,
      poster: widget.poster,
      lyrics: widget.lyrics,
    ),
  ];
}

String _time(Duration value) {
  final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (value.inHours > 0) {
    return '${value.inHours.toString().padLeft(2, '0')}:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

@immutable
class _LyricLine {
  const _LyricLine(this.time, this.text);

  final Duration time;
  final String text;
}

List<_LyricLine> _parseLyrics(String data) {
  final pattern = RegExp(r'^\[(\d{1,2}):(\d{2})(?:[.:](\d{1,3}))?\](.*)$');
  final result = <_LyricLine>[];
  for (final raw in data.split(RegExp(r'\r?\n'))) {
    final match = pattern.firstMatch(raw.trim());
    if (match == null) continue;
    final fraction = match.group(3) ?? '0';
    final milliseconds = fraction.length == 3
        ? int.parse(fraction)
        : int.parse(fraction) * (fraction.length == 1 ? 100 : 10);
    result.add(
      _LyricLine(
        Duration(
          minutes: int.parse(match.group(1)!),
          seconds: int.parse(match.group(2)!),
          milliseconds: milliseconds,
        ),
        match.group(4)!.trim(),
      ),
    );
  }
  result.sort((a, b) => a.time.compareTo(b.time));
  return result;
}

int _activeLyric(List<_LyricLine> lyrics, Duration position) {
  for (var index = lyrics.length - 1; index >= 0; index--) {
    if (position >= lyrics[index].time) return index;
  }
  return -1;
}
