import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'l1_puzzle_theme.dart';

class DoorTransition extends StatefulWidget {
  const DoorTransition({
    super.key,
    required this.onFadeOut,
    required this.onFinished,
  });

  final Future<void> Function() onFadeOut;
  final VoidCallback onFinished;

  @override
  State<DoorTransition> createState() => _DoorTransitionState();
}

class _DoorTransitionState extends State<DoorTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Object? _error;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    unawaited(_runTransition());
  }

  Future<void> _runTransition() async {
    if (_started) return;
    _started = true;
    try {
      await _controller.forward();
      await widget.onFadeOut();
      if (!mounted) return;
      await _controller.reverse();
      if (mounted) widget.onFinished();
    } catch (error, stackTrace) {
      if (mounted) setState(() => _error = error);
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'door transition',
          context: ErrorDescription('while loading a destination map'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return Material(
        color: L1PuzzleTheme.background,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Could not load this room.',
                  style: TextStyle(color: L1PuzzleTheme.text, fontSize: 18),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Please try again. If it keeps happening, report it from '
                  'your profile.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: L1PuzzleTheme.muted),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _error = null;
                      _started = false;
                    });
                    unawaited(_runTransition());
                  },
                  child: Text(
                    'RETRY',
                    style: GoogleFonts.pressStart2p(fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _controller,
      child: const ColoredBox(color: Colors.black),
    );
  }
}
