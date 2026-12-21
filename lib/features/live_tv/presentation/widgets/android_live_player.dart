import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:haditv/core/utils/extension.dart';
import 'package:video_player/video_player.dart';

class AndroidLivePlayer extends StatefulWidget {
  const AndroidLivePlayer({super.key, required this.url, this.onPlaybackError});

  final String url;
  final VoidCallback? onPlaybackError;

  @override
  State<AndroidLivePlayer> createState() => _AndroidLivePlayerState();
}

class _AndroidLivePlayerState extends State<AndroidLivePlayer> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _hasReconnected = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  @override
  void didUpdateWidget(covariant AndroidLivePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.url != oldWidget.url) unawaited(_open());
  }

  Future<void> _open({bool reconnect = false}) async {
    final request = ++_request;
    final previous = _controller;
    _controller = null;
    _failed = false;
    _hasReconnected = reconnect;
    previous?.removeListener(_checkError);
    if (previous != null) unawaited(previous.dispose());
    final elapsed = Stopwatch()..start();
    try {
      final url = Uri.parse(widget.url);
      final controller = VideoPlayerController.networkUrl(
        url,
        formatHint: url.path.toLowerCase().endsWith('.m3u8')
            ? VideoFormat.hls
            : null,
      );
      _controller = controller;
      controller.addListener(_checkError);
      await controller.initialize().timeout(const Duration(seconds: 25));
      if (!mounted || request != _request || _failed) return;
      setState(() {});
      await controller.play();
      if (kDebugMode && mounted && request == _request) {
        debugPrint(
          '[HadiTV Live] Media3 ready in ${elapsed.elapsedMilliseconds} ms (${url.host})',
        );
      }
    } catch (error) {
      if (mounted && request == _request) _showError(error.toString());
    }
  }

  void _checkError() {
    final value = _controller?.value;
    if (value?.hasError ?? false) _showError(value?.errorDescription ?? '');
  }

  void _showError(String error) {
    if (!mounted || _failed) return;
    if (kDebugMode) {
      final sanitized = error.replaceAll(
        RegExp(r'https?://\S+'),
        '[stream URL]',
      );
      debugPrint('[HadiTV Live] Media3 error: $sanitized');
    }
    final request = _request;
    final failedController = _controller;
    // An HLS live window can move past the current position when the network stalls.
    // Reopening an established stream once lets Media3 choose the current live edge.
    final reconnect =
        !_hasReconnected && (failedController?.value.isInitialized ?? false);
    failedController?.removeListener(_checkError);
    setState(() {
      _failed = true;
      _controller = null;
    });
    if (failedController != null) unawaited(failedController.dispose());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && request == _request && _failed) {
        if (reconnect) {
          setState(() => unawaited(_open(reconnect: true)));
        } else {
          widget.onPlaybackError?.call();
        }
      }
    });
  }

  @override
  void dispose() {
    _request++;
    final controller = _controller;
    controller?.removeListener(_checkError);
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Colors.black,
        child: _failed
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.tr('live_playback_error'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => unawaited(_open())),
                      icon: const Icon(Icons.refresh),
                      label: Text(context.tr('retry')),
                    ),
                  ],
                ),
              )
            : controller != null && controller.value.isInitialized
            ? _LiveVideo(controller: controller)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _LiveVideo extends StatelessWidget {
  const _LiveVideo({required this.controller, this.fullscreen = false});

  final VideoPlayerController controller;
  final bool fullscreen;

  Future<void> _toggleFullscreen(BuildContext context) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (fullscreen) {
      navigator.pop();
      return;
    }

    final route = navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: _LiveVideo(controller: controller, fullscreen: true),
          ),
        ),
      ),
    );
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await route;
    } finally {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, child) => Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          Center(
            child: AspectRatio(aspectRatio: value.aspectRatio, child: child),
          ),
          if (value.isBuffering)
            const Center(child: CircularProgressIndicator()),
          Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: DecoratedBox(
              decoration: const BoxDecoration(color: Colors.black54),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    color: Colors.white,
                    tooltip: context.tr(
                      value.isPlaying ? 'live_pause' : 'live_play',
                    ),
                    icon: Icon(
                      value.isPlaying ? Icons.pause : Icons.play_arrow,
                    ),
                    onPressed: () => value.isPlaying
                        ? controller.pause()
                        : controller.play(),
                  ),
                  IconButton(
                    color: Colors.white,
                    tooltip: context.tr('live_fullscreen'),
                    icon: Icon(
                      fullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                    ),
                    onPressed: () => _toggleFullscreen(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      child: VideoPlayer(controller),
    );
  }
}
