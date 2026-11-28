import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';

import '../../theme/apron_design_theme.dart';

/// Embedded network video player with standard playback controls.
class ApronVideo extends StatefulWidget {
  const ApronVideo(
      {required this.url,
      this.autoPlay = false,
      this.looping = false,
      this.aspectRatio = 16 / 9,
      super.key});
  final String url;
  final bool autoPlay;
  final bool looping;
  final double aspectRatio;
  @override
  State<ApronVideo> createState() => _ApronVideoState();
}

class _ApronVideoState extends State<ApronVideo> {
  late VideoPlayerController _controller;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    try {
      await _controller.initialize();
      await _controller.setLooping(widget.looping);
      if (widget.autoPlay) await _controller.play();
      if (mounted) setState(() {});
    } catch (error) {
      _error = error;
      if (mounted) setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant ApronVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _controller.dispose();
      _error = null;
      _initialize();
    } else if (oldWidget.looping != widget.looping &&
        _controller.value.isInitialized) {
      _controller.setLooping(widget.looping);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    if (_error != null) {
      return _MediaError(
          message: '视频加载失败',
          onRetry: () => setState(() {
                _error = null;
                _initialize();
              }));
    }
    if (!_controller.value.isInitialized) {
      return const AspectRatio(
          aspectRatio: 16 / 9,
          child: Center(child: CircularProgressIndicator()));
    }
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(alignment: Alignment.bottomCenter, children: [
          Center(child: VideoPlayer(_controller)),
          Container(
            color: Colors.black54,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              IconButton(
                color: Colors.white,
                icon: Icon(_controller.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow),
                onPressed: () => setState(() => _controller.value.isPlaying
                    ? _controller.pause()
                    : _controller.play()),
              ),
              Expanded(
                  child: VideoProgressIndicator(_controller,
                      allowScrubbing: true,
                      colors:
                          VideoProgressColors(playedColor: theme.secondary))),
              IconButton(
                  color: Colors.white,
                  icon: const Icon(Icons.replay),
                  onPressed: () => _controller.seekTo(Duration.zero)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Audio player with play/pause, seek bar, and volume control.
class ApronAudio extends StatefulWidget {
  const ApronAudio(
      {required this.url,
      this.title = 'Audio',
      this.autoPlay = false,
      super.key});
  final String url;
  final String title;
  final bool autoPlay;
  @override
  State<ApronAudio> createState() => _ApronAudioState();
}

class _ApronAudioState extends State<ApronAudio> {
  final AudioPlayer _player = AudioPlayer();
  Object? _error;
  double _volume = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await _player.setUrl(widget.url);
      if (widget.autoPlay) await _player.play();
    } catch (error) {
      _error = error;
      if (mounted) setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant ApronAudio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _error = null;
      _load();
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApronDesignTheme.of(context);
    if (_error != null) {
      return _MediaError(
          message: '音频加载失败',
          onRetry: () => setState(() {
                _error = null;
                _load();
              }));
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: theme.backgroundElevated,
          border: Border.all(color: theme.border),
          borderRadius: BorderRadius.circular(10)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          IconButton.filledTonal(
              onPressed: () =>
                  _player.playing ? _player.pause() : _player.play(),
              icon: StreamBuilder<PlayerState>(
                  stream: _player.playerStateStream,
                  builder: (context, snapshot) => Icon(
                      snapshot.data?.playing == true
                          ? Icons.pause
                          : Icons.play_arrow))),
          const SizedBox(width: 8),
          Expanded(
              child: Text(widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: theme.text, fontWeight: FontWeight.w500))),
        ]),
        StreamBuilder<Duration>(
          stream: _player.positionStream,
          builder: (context, snapshot) {
            final position = snapshot.data ?? Duration.zero;
            final duration = _player.duration ?? Duration.zero;
            return Row(children: [
              Text(_format(position),
                  style: TextStyle(color: theme.textSecondary, fontSize: 11)),
              Expanded(
                  child: Slider(
                      value: duration.inMilliseconds == 0
                          ? 0
                          : position.inMilliseconds
                              .clamp(0, duration.inMilliseconds)
                              .toDouble(),
                      min: 0,
                      max: duration.inMilliseconds == 0
                          ? 1
                          : duration.inMilliseconds.toDouble(),
                      onChanged: duration.inMilliseconds == 0
                          ? null
                          : (value) => _player
                              .seek(Duration(milliseconds: value.round())))),
              Text(_format(duration),
                  style: TextStyle(color: theme.textSecondary, fontSize: 11)),
            ]);
          },
        ),
        Row(children: [
          Icon(Icons.volume_down, size: 18, color: theme.textSecondary),
          Expanded(
              child: Slider(
                  value: _volume,
                  onChanged: (value) {
                    setState(() => _volume = value);
                    _player.setVolume(value);
                  })),
          Icon(Icons.volume_up, size: 18, color: theme.textSecondary),
        ]),
      ]),
    );
  }
}

class _MediaError extends StatelessWidget {
  const _MediaError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(message),
        TextButton(onPressed: onRetry, child: const Text('重试'))
      ]));
}
