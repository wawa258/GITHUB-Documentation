import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Keeps a full-size screen when the phone keyboard opens, and slides it up
/// just enough for the text box being typed in to stay above the keyboard.
///
/// Use it with `Scaffold(resizeToAvoidBottomInset: false)`: otherwise the
/// screen would be squeezed into the space above the keyboard (on a phone in
/// landscape that is less than half the screen, so everything gets tiny).
class KeyboardLift extends StatefulWidget {
  const KeyboardLift({super.key, required this.child, this.gap = 12});

  final Widget child;

  /// Space left between the text box and the keyboard.
  final double gap;

  @override
  State<KeyboardLift> createState() => _KeyboardLiftState();
}

class _KeyboardLiftState extends State<KeyboardLift> {
  double _lift = 0;
  double _keyboard = 0;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_measureSoon);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_measureSoon);
    super.dispose();
  }

  void _measureSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final focused =
        FocusManager.instance.primaryFocus?.context?.findRenderObject()
            as RenderBox?;
    var lift = 0.0;
    if (_keyboard > 0 &&
        box != null &&
        box.hasSize &&
        focused != null &&
        focused.attached &&
        focused.hasSize) {
      // Where the box would be without the current lift.
      final top = box.localToGlobal(Offset.zero).dy;
      final fieldBottom =
          focused.localToGlobal(Offset(0, focused.size.height)).dy -
          top +
          _lift;
      final visible = box.size.height - _keyboard;
      lift = (fieldBottom + widget.gap - visible).clamp(0.0, _keyboard);
    }
    if ((lift - _lift).abs() > 0.5) setState(() => _lift = lift);
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = math.max(0.0, MediaQuery.viewInsetsOf(context).bottom);
    if (keyboard != _keyboard) {
      _keyboard = keyboard;
      _measureSoon();
    }
    final lift = keyboard > 0 ? _lift : 0.0;
    return ClipRect(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: lift),
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        builder: (context, value, child) =>
            Transform.translate(offset: Offset(0, -value), child: child),
        child: widget.child,
      ),
    );
  }
}
