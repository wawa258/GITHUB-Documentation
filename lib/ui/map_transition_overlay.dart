import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class MapTransitionOverlay extends StatefulWidget {
  const MapTransitionOverlay({
    required this.videoPath,
    required this.nextMapName,
    required this.onVideoFinished,
    required this.onTransitionFinished,
    this.pauseMenuOpen,
    this.pauseMenuReady,
    super.key,
  });

  final String videoPath;
  final String nextMapName;
  final Future<void> Function() onVideoFinished;
  final VoidCallback onTransitionFinished;
  final ValueListenable<bool>? pauseMenuOpen;
  final ValueNotifier<bool>? pauseMenuReady;

  @override
  State<MapTransitionOverlay> createState() => _MapTransitionOverlayState();
}

class _MapTransitionOverlayState extends State<MapTransitionOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blackController;
  VideoPlayerController? _videoController;
  bool _blackReached = false;
  bool _videoReady = false;
  bool _videoInitialized = false;
  bool _videoUnavailable = false;
  bool _videoFinishedPending = false;
  bool _videoStarting = false;
  bool _completionStarted = false;
  String? _mapLoadError;

  @override
  void initState() {
    super.initState();
    widget.pauseMenuReady?.value = false;
    _blackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    widget.pauseMenuOpen?.addListener(_handlePauseMenuChanged);
    final controller = VideoPlayerController.asset(widget.videoPath);
    _videoController = controller;
    controller.addListener(_handleVideoChanged);
    unawaited(_prepareVideo(controller));
    unawaited(_fadeToBlack());
  }

  @override
  void didUpdateWidget(covariant MapTransitionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pauseMenuOpen != widget.pauseMenuOpen) {
      oldWidget.pauseMenuOpen?.removeListener(_handlePauseMenuChanged);
      widget.pauseMenuOpen?.addListener(_handlePauseMenuChanged);
      _handlePauseMenuChanged();
    }
  }

  @override
  void dispose() {
    widget.pauseMenuOpen?.removeListener(_handlePauseMenuChanged);
    final controller = _videoController;
    if (controller != null) {
      controller.removeListener(_handleVideoChanged);
      unawaited(controller.dispose());
    }
    _blackController.dispose();
    super.dispose();
  }

  Future<void> _prepareVideo(VideoPlayerController controller) async {
    try {
      await controller.initialize();
      _videoInitialized = true;
      await controller.setLooping(false);
      if (!mounted || _completionStarted) return;
      setState(() => _videoReady = true);
      if (_blackReached) {
        widget.pauseMenuReady?.value = true;
        unawaited(_startVideo());
      }
    } catch (error, stackTrace) {
      _reportVideoFailure(error, stackTrace);
      _videoUnavailable = true;
      if (!mounted) return;
      if (_blackReached) {
        _requestTransition();
      } else {
        _videoFinishedPending = true;
      }
    }
  }

  Future<void> _fadeToBlack() async {
    await _blackController.forward();
    if (!mounted) return;
    _blackReached = true;
    if (_videoUnavailable || _videoFinishedPending) {
      _requestTransition();
    } else if (_videoReady) {
      widget.pauseMenuReady?.value = true;
      unawaited(_startVideo());
    }
  }

  Future<void> _startVideo() async {
    if (_videoStarting ||
        _completionStarted ||
        !_videoReady ||
        (widget.pauseMenuOpen?.value ?? false)) {
      return;
    }
    final controller = _videoController;
    if (controller == null) return;
    _videoStarting = true;
    try {
      await controller.play();
      if (widget.pauseMenuOpen?.value ?? false) {
        await _pauseVideo(controller);
      }
    } catch (error, stackTrace) {
      _reportVideoFailure(error, stackTrace);
      _videoUnavailable = true;
      _requestTransition();
    }
  }

  void _handleVideoChanged() {
    if (_videoController?.value.isCompleted ?? false) {
      if (widget.pauseMenuOpen?.value ?? false) {
        _videoFinishedPending = true;
      } else {
        _requestTransition();
      }
    }
  }

  void _handlePauseMenuChanged() {
    final controller = _videoController;
    if (controller == null || !_videoReady || _completionStarted) return;
    if (widget.pauseMenuOpen?.value ?? false) {
      unawaited(_pauseVideo(controller));
    } else if (_videoFinishedPending) {
      _requestTransition();
    } else if (_blackReached) {
      unawaited(_startVideo());
    }
  }

  Future<void> _pauseVideo(VideoPlayerController controller) async {
    try {
      await controller.pause();
    } catch (error, stackTrace) {
      _reportVideoFailure(error, stackTrace);
    }
  }

  void _requestTransition() {
    if (_completionStarted) return;
    if (!_blackReached) {
      _videoFinishedPending = true;
      return;
    }
    unawaited(_completeTransition());
  }

  Future<void> _completeTransition() async {
    if (_completionStarted) return;
    _completionStarted = true;
    widget.pauseMenuReady?.value = false;
    if (mounted) setState(() {});
    await _disposeVideoController(waitForDispose: _videoInitialized);
    if (!mounted) return;

    try {
      await widget.onVideoFinished();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'map transition',
          context: ErrorDescription(
            'while loading the destination map "${widget.nextMapName}"',
          ),
        ),
      );
      if (mounted) {
        setState(
          () => _mapLoadError =
              'Could not load "${widget.nextMapName}". Return to the room and try again.',
        );
      }
      return;
    }

    if (!mounted) return;
    await _blackController.reverse();
    if (mounted) widget.onTransitionFinished();
  }

  Future<void> _disposeVideoController({bool waitForDispose = true}) async {
    final controller = _videoController;
    if (controller == null) return;
    _videoController = null;
    controller.removeListener(_handleVideoChanged);
    final disposal = controller.dispose();
    if (waitForDispose) {
      await disposal;
    } else {
      unawaited(
        disposal.catchError((Object error, StackTrace stackTrace) {
          _reportVideoFailure(error, stackTrace);
        }),
      );
    }
  }

  void _reportVideoFailure(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'map transition',
        context: ErrorDescription(
          'while loading or playing ${widget.videoPath}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _videoController;
    final showVideo =
        _blackReached &&
        _videoReady &&
        !_completionStarted &&
        controller != null;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (showVideo)
          ColoredBox(
            color: Colors.black,
            child: FullScreenVideo(controller: controller),
          ),
        if (!_blackReached || !_videoReady || _completionStarted)
          IgnorePointer(
            child: FadeTransition(
              opacity: _blackController,
              child: const ColoredBox(color: Colors.black),
            ),
          ),
        if (_blackReached && !_completionStarted)
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TextButton(
                  onPressed: _requestTransition,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.black54,
                  ),
                  child: const Text('Skip'),
                ),
              ),
            ),
          ),
        if (_completionStarted && _mapLoadError == null)
          const Center(child: CircularProgressIndicator(color: Colors.white)),
        if (_mapLoadError case final error?)
          ColoredBox(
            color: Colors.black,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: widget.onTransitionFinished,
                      child: const Text('Return to room'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A video that fills the whole screen like a game cutscene: scaled to
/// cover it (a little of the picture's edges may be cut on phones that are
/// wider or narrower than 16:9) instead of showing black bars.
class FullScreenVideo extends StatelessWidget {
  const FullScreenVideo({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    final size = controller.value.size;
    final width = size.width > 0 ? size.width : 1920.0;
    final height = size.height > 0 ? size.height : 1080.0;
    return SizedBox.expand(
      child: FittedBox(
        key: const ValueKey('full-screen-video'),
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: width,
          height: height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}
