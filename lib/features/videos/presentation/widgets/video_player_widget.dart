import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:haditv/config/theme/app_theme.dart';
import 'package:haditv/core/utils/extension.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final bool isLive;
  final VoidCallback? onPlaybackError;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    this.isLive = false,
    this.onPlaybackError,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late final Player _player;
  late final VideoController _controller;
  late final StreamSubscription<String> _errors;
  late final StreamSubscription<Duration> _positions;
  Timer? _startupTimer;
  int _openVersion = 0;
  bool _opening = true;
  bool _waitingForPlayback = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _player = Player(
      configuration: widget.isLive
          ? const PlayerConfiguration(bufferSize: 8 * 1024 * 1024)
          : const PlayerConfiguration(),
    );
    _controller = VideoController(_player);

    _errors = _player.stream.error.listen((_) {
      if (!_opening) _handleError();
    });
    _positions = _player.stream.position.listen((position) {
      if (!_opening &&
          _waitingForPlayback &&
          !_failed &&
          position > Duration.zero) {
        _startupTimer?.cancel();
        if (mounted) setState(() => _waitingForPlayback = false);
      }
    });
    unawaited(_open());
  }

  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.videoUrl != oldWidget.videoUrl) unawaited(_open());
  }

  Future<void> _open() async {
    final version = ++_openVersion;
    _startupTimer?.cancel();
    _opening = true;
    _waitingForPlayback = true;
    _failed = false;
    if (widget.isLive) {
      _startupTimer = Timer(const Duration(seconds: 10), _handleError);
    }
    try {
      await _player.open(Media(widget.videoUrl));
      if (!mounted || version != _openVersion || _failed) return;
      setState(() {
        _opening = false;
        if (!widget.isLive || _player.state.position > Duration.zero) {
          _waitingForPlayback = false;
          _startupTimer?.cancel();
        }
      });
    } catch (_) {
      if (version == _openVersion) _handleError();
    }
  }

  void _handleError() {
    if (!mounted || _failed) return;
    _startupTimer?.cancel();
    setState(() => _failed = true);
    final fallback = widget.onPlaybackError;
    if (fallback != null) {
      final version = _openVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && version == _openVersion) fallback();
      });
    } else {
      unawaited(_player.stop());
    }
  }

  void _retry() {
    setState(() {
      unawaited(_open());
    });
  }

  @override
  void dispose() {
    _startupTimer?.cancel();
    unawaited(_positions.cancel());
    unawaited(_errors.cancel());
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            if (!_failed)
              Video(controller: _controller, controls: MaterialVideoControls),
            if (_failed)
              Center(
                child: TextButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.tr('retry')),
                ),
              )
            else if (_waitingForPlayback)
              const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryColor),
              ),
          ],
        ),
      ),
    );
  }
}
