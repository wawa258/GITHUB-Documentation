import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const appPreferredOrientations = <DeviceOrientation>[
  DeviceOrientation.landscapeLeft,
  DeviceOrientation.landscapeRight,
];

/// The game hides the status bar and the navigation bar on every screen.
/// A swipe from the edge shows them for a moment; they hide again by
/// themselves.
const appSystemUiMode = SystemUiMode.immersiveSticky;

/// Phones and tablets have system bars to hide; desktops and the web don't.
bool get hasSystemBars =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Hides the status bar and the navigation bar.
Future<void> enterFullScreen() async {
  if (!hasSystemBars) return;
  await SystemChrome.setEnabledSystemUIMode(appSystemUiMode);
}

/// Keeps the game full screen on every screen (sign-in, lobby, game,
/// videos).
///
/// Android brings the bars back after the keyboard, a dialog, Google
/// sign-in, or coming back from the background. This hides them again: when
/// the app resumes, when the keyboard closes, and shortly after the system
/// reports the bars visible.
class FullScreenKeeper with WidgetsBindingObserver {
  FullScreenKeeper._();

  static final FullScreenKeeper instance = FullScreenKeeper._();

  /// How long bars that appeared stay before they are hidden again.
  static const hideAgainAfter = Duration(seconds: 2);

  bool _started = false;
  Timer? _hideTimer;
  double _keyboardHeight = 0;

  Future<void> start() async {
    if (_started || !hasSystemBars) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    await SystemChrome.setSystemUIChangeCallback((barsVisible) async {
      if (barsVisible) _hideSoon();
    });
    await enterFullScreen();
  }

  void _hideSoon([Duration delay = hideAgainAfter]) {
    _hideTimer?.cancel();
    _hideTimer = Timer(delay, () => unawaited(enterFullScreen()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(enterFullScreen());
      _hideSoon(const Duration(milliseconds: 600));
    }
  }

  @override
  void didChangeMetrics() {
    // The keyboard closing (its height dropping to 0) often leaves the
    // navigation bar showing.
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;
    final keyboard = views.first.viewInsets.bottom;
    if (_keyboardHeight > 0 && keyboard == 0) {
      _hideSoon(const Duration(milliseconds: 300));
    }
    _keyboardHeight = keyboard;
  }
}
