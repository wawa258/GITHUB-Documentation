import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

const int kFadeInMs = 800;
const int kIntroDelayMs = 300;
const int kBoxFadeMs = 250;
const int kHudFadeMs = 300;

class IntroDialogue extends StatefulWidget {
  const IntroDialogue({
    super.key,
    required this.pages,
    required this.onFinished,
  }) : assert(pages.length > 0);

  final List<String> pages;
  final VoidCallback onFinished;

  @override
  State<IntroDialogue> createState() => _IntroDialogueState();
}

class _IntroDialogueState extends State<IntroDialogue>
    with SingleTickerProviderStateMixin {
  static const _typingInterval = Duration(milliseconds: 29);
  static const _blinkInterval = Duration(milliseconds: 500);

  final FocusNode _focusNode = FocusNode(debugLabel: 'Intro dialogue');
  late final AnimationController _fadeController;
  late final CurvedAnimation _fadeCurve;
  Timer? _typingTimer;
  Timer? _blinkTimer;
  int _pageIndex = 0;
  int _visibleCharacters = 0;
  bool _pageComplete = false;
  bool _indicatorVisible = true;
  bool _entranceComplete = false;
  bool _closing = false;
  bool _finished = false;

  String get _currentPage => widget.pages[_pageIndex];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: kBoxFadeMs),
    )..addStatusListener(_handleFadeStatus);
    _fadeCurve = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
    _fadeController.forward();
  }

  void _handleFadeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_closing) {
      _entranceComplete = true;
      _startTyping();
    } else if (status == AnimationStatus.dismissed &&
        _closing &&
        mounted &&
        !_finished) {
      _finished = true;
      widget.onFinished();
    }
  }

  @override
  void didUpdateWidget(covariant IntroDialogue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pages != widget.pages) {
      _typingTimer?.cancel();
      _blinkTimer?.cancel();
      _pageIndex = 0;
      _visibleCharacters = 0;
      _pageComplete = false;
      _indicatorVisible = true;
      _finished = false;
      if (_entranceComplete) _startTyping();
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _blinkTimer?.cancel();
    _fadeCurve.dispose();
    _fadeController
      ..removeStatusListener(_handleFadeStatus)
      ..dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startTyping() {
    if (_currentPage.isEmpty) {
      _completePage();
      return;
    }
    _typingTimer = Timer.periodic(_typingInterval, (_) {
      if (!mounted) return;
      setState(() {
        _visibleCharacters++;
        if (_visibleCharacters >= _currentPage.length) {
          _visibleCharacters = _currentPage.length;
          _typingTimer?.cancel();
          _typingTimer = null;
          _pageComplete = true;
          _startBlinking();
        }
      });
    });
  }

  void _startBlinking() {
    _blinkTimer?.cancel();
    _indicatorVisible = true;
    _blinkTimer = Timer.periodic(_blinkInterval, (_) {
      if (!mounted) return;
      setState(() => _indicatorVisible = !_indicatorVisible);
    });
  }

  void _completePage() {
    _typingTimer?.cancel();
    _typingTimer = null;
    setState(() {
      _visibleCharacters = _currentPage.length;
      _pageComplete = true;
      _startBlinking();
    });
  }

  void _advance() {
    if (!_entranceComplete || _closing || _finished) return;
    if (!_pageComplete) {
      _completePage();
      return;
    }
    if (_pageIndex == widget.pages.length - 1) {
      _closing = true;
      _typingTimer?.cancel();
      _blinkTimer?.cancel();
      _fadeController.reverse();
      return;
    }
    _typingTimer?.cancel();
    _blinkTimer?.cancel();
    setState(() {
      _pageIndex++;
      _visibleCharacters = 0;
      _pageComplete = false;
      _indicatorVisible = true;
      _startTyping();
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final advanceKeys = {
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.numpadEnter,
      LogicalKeyboardKey.keyE,
    };
    if (!advanceKeys.contains(event.logicalKey)) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) _advance();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(math.max(0.0, constraints.maxWidth - 48), 720.0);
        final fontSize = (constraints.maxWidth * 0.021).clamp(12.0, 18.0);
        final textStyle = GoogleFonts.getFont(
          'Press Start 2P',
          textStyle: TextStyle(
            color: const Color(0xFFF5F0FF),
            fontSize: fontSize,
            height: 1.7,
            letterSpacing: 1,
          ),
        );

        return Focus(
          focusNode: _focusNode,
          onKeyEvent: _handleKeyEvent,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _advance,
            child: SizedBox.expand(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FadeTransition(
                    opacity: _fadeCurve,
                    child: AnimatedBuilder(
                      animation: _fadeCurve,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(0, 12 * (1 - _fadeCurve.value)),
                        child: child,
                      ),
                      child: SizedBox(
                        width: width,
                        child: Container(
                          color: const Color(0xFF120A26),
                          padding: const EdgeInsets.all(2),
                          child: Container(
                            color: const Color(0xFFFFD93D),
                            padding: const EdgeInsets.all(4),
                            child: Container(
                              color: const Color(0xFFE0A020),
                              padding: const EdgeInsets.all(2),
                              child: Container(
                                color: const Color(0xFF2A1B4D),
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Stack(
                                      alignment: Alignment.topLeft,
                                      children: [
                                        Text(
                                          _currentPage,
                                          textAlign: TextAlign.left,
                                          style: textStyle.copyWith(
                                            color: Colors.transparent,
                                          ),
                                        ),
                                        Text(
                                          _currentPage.substring(
                                            0,
                                            _visibleCharacters,
                                          ),
                                          textAlign: TextAlign.left,
                                          style: textStyle,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      height: 10,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Opacity(
                                          opacity:
                                              _pageComplete && _indicatorVisible
                                              ? 1
                                              : 0,
                                          child: const CustomPaint(
                                            size: Size(14, 10),
                                            painter: _DownTrianglePainter(),
                                          ),
                                        ),
                                      ),
                                    ),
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
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DownTrianglePainter extends CustomPainter {
  const _DownTrianglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFD93D));
  }

  @override
  bool shouldRepaint(covariant _DownTrianglePainter oldDelegate) => false;
}
