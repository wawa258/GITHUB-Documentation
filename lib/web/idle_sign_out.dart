import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// How long the admin panel stays open without any mouse, touch or key.
const adminIdleLimit = Duration(minutes: 15);

/// Calls [onIdle] once nobody has used the page for [limit].
///
/// It listens to the whole page, so typing in a dialog counts too. The time
/// of day is compared (not only a timer), so a computer that slept through
/// the limit signs out when it wakes up.
class IdleSignOut extends StatefulWidget {
  const IdleSignOut({
    super.key,
    required this.limit,
    required this.onIdle,
    required this.child,
  });

  final Duration limit;
  final VoidCallback onIdle;
  final Widget child;

  @override
  State<IdleSignOut> createState() => _IdleSignOutState();
}

class _IdleSignOutState extends State<IdleSignOut> {
  late DateTime _lastUsed;
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _lastUsed = clock.now();
    _timer = Timer(widget.limit, _check);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    _timer?.cancel();
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  void _onPointer(PointerEvent event) => _used();

  bool _onKey(KeyEvent event) {
    _used();
    return false;
  }

  void _used() {
    if (_done) return;
    final now = clock.now();
    // Moving the mouse after the limit must not bring the session back.
    if (now.difference(_lastUsed) >= widget.limit) return _finish();
    _lastUsed = now;
  }

  void _check() {
    if (_done) return;
    final left = widget.limit - clock.now().difference(_lastUsed);
    if (left <= Duration.zero) return _finish();
    _timer = Timer(left, _check);
  }

  void _finish() {
    _done = true;
    _timer?.cancel();
    widget.onIdle();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
