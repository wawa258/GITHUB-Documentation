import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/intro_dialogue.dart';

const int kFadeInMs = 800;
const int kIntroDelayMs = 300;
const int kBoxFadeMs = 250;
const int kHudFadeMs = 300;

class IntroDialogue extends StatefulWidget {
  const IntroDialogue({
    super.key,
    required this.pages,
    required this.onFinished,
    this.onPause,
    this.pauseMenuOpen,
  }) : assert(pages.length > 0);

  final List<String> pages;
  final FutureOr<void> Function() onFinished;
  final VoidCallback? onPause;
  final ValueListenable<bool>? pauseMenuOpen;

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
  bool _pauseMenuActive = false;
  String? _completionError;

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
    _pauseMenuActive = widget.pauseMenuOpen?.value ?? false;
    widget.pauseMenuOpen?.addListener(_handlePauseMenuChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
    _fadeController.forward();
  }

  void _handleFadeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_closing) {
      _entranceComplete = true;
      if (_completionError == null) _startTyping();
    } else if (status == AnimationStatus.dismissed &&
        _closing &&
        mounted &&
        !_finished) {
      unawaited(_finishDialogue());
    }
  }

  Future<void> _finishDialogue() async {
    if (_finished) return;
    _finished = true;
    try {
      await widget.onFinished();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'intro dialogue',
          context: ErrorDescription('while saving intro progress'),
        ),
      );
      if (!mounted) return;
      setState(() {
        _finished = false;
        _closing = false;
        _completionError = 'Could not save progress. Press Enter to retry.';
        _visibleCharacters = _currentPage.length;
        _pageComplete = true;
      });
      _fadeController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant IntroDialogue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pauseMenuOpen != widget.pauseMenuOpen) {
      oldWidget.pauseMenuOpen?.removeListener(_handlePauseMenuChanged);
      widget.pauseMenuOpen?.addListener(_handlePauseMenuChanged);
      _handlePauseMenuChanged();
    }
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
    widget.pauseMenuOpen?.removeListener(_handlePauseMenuChanged);
    _typingTimer?.cancel();
    _blinkTimer?.cancel();
    _fadeCurve.dispose();
    _fadeController
      ..removeStatusListener(_handleFadeStatus)
      ..dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handlePauseMenuChanged() {
    final paused = widget.pauseMenuOpen?.value ?? false;
    if (_pauseMenuActive == paused) return;
    _pauseMenuActive = paused;
    if (paused) {
      _typingTimer?.cancel();
      _typingTimer = null;
      _blinkTimer?.cancel();
      _blinkTimer = null;
      _fadeController.stop();
    } else if (_closing) {
      _fadeController.reverse();
    } else if (!_entranceComplete) {
      _fadeController.forward();
    } else if (_pageComplete) {
      _startBlinking();
    } else {
      _startTyping();
    }
  }

  void _startTyping() {
    if (_pauseMenuActive) return;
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
    if (_pauseMenuActive) return;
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
      _completionError = null;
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
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onPause?.call();
      return KeyEventResult.handled;
    }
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
                                    if (_completionError case final error?) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        error,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFFF8A8A),
                                          fontFamily: 'monospace',
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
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

class IntroDialogueChoice extends StatefulWidget {
  const IntroDialogueChoice({
    super.key,
    required this.step,
    required this.onSelected,
    this.onPause,
  });

  final IntroDialogueChoiceStep step;
  final Future<void> Function(IntroDialogueChoiceAction action) onSelected;
  final VoidCallback? onPause;

  @override
  State<IntroDialogueChoice> createState() => _IntroDialogueChoiceState();
}

class _IntroDialogueChoiceState extends State<IntroDialogueChoice> {
  int? _selectedIndex;
  bool _closing = false;
  String? _errorMessage;

  @override
  void didUpdateWidget(covariant IntroDialogueChoice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) {
      _selectedIndex = null;
      _closing = false;
      _errorMessage = null;
    }
  }

  void _selectIndex(int index) {
    if (widget.step.options.isEmpty) return;
    setState(() {
      _selectedIndex = index.clamp(0, widget.step.options.length - 1);
      _errorMessage = null;
    });
  }

  Future<void> _activate(IntroDialogueChoiceOption option) async {
    if (_closing) return;
    setState(() {
      _closing = true;
      _errorMessage = null;
    });
    try {
      await widget.onSelected(option.action);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'intro dialogue choice',
          context: ErrorDescription('while saving choice "${option.id}"'),
        ),
      );
      if (mounted) {
        setState(() {
          _closing = false;
          _errorMessage = 'Could not save your choice. Please try again.';
        });
      }
    }
  }

  KeyEventResult _handleChoiceKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowUp:
        case LogicalKeyboardKey.keyW:
        case LogicalKeyboardKey.arrowLeft:
        case LogicalKeyboardKey.keyA:
          _selectIndex(0);
          return KeyEventResult.handled;
        case LogicalKeyboardKey.arrowDown:
        case LogicalKeyboardKey.keyS:
        case LogicalKeyboardKey.arrowRight:
        case LogicalKeyboardKey.keyD:
          _selectIndex(widget.step.options.length - 1);
          return KeyEventResult.handled;
        case LogicalKeyboardKey.keyE:
        case LogicalKeyboardKey.enter:
        case LogicalKeyboardKey.numpadEnter:
          final index = _selectedIndex;
          if (index != null && index < widget.step.options.length) {
            unawaited(_activate(widget.step.options[index]));
          }
          return KeyEventResult.handled;
      }
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onPause?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final width = math.min(
      math.max(0.0, MediaQuery.sizeOf(context).width - 48),
      720.0,
    );
    final fontSize = (MediaQuery.sizeOf(context).width * 0.021).clamp(
      12.0,
      18.0,
    );

    return Focus(
      autofocus: true,
      onKeyEvent: _handleChoiceKey,
      child: Material(
        color: Colors.black54,
        child: SafeArea(
          child: Center(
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            widget.step.prompt,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.getFont(
                              'Press Start 2P',
                              textStyle: TextStyle(
                                color: const Color(0xFFF5F0FF),
                                fontSize: fontSize,
                                height: 1.7,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          IgnorePointer(
                            ignoring: _closing,
                            child: Column(
                              children: [
                                for (
                                  var index = 0;
                                  index < widget.step.options.length;
                                  index++
                                )
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _choiceButton(
                                      widget.step.options[index],
                                      index,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_errorMessage case final message?) ...[
                            const SizedBox(height: 8),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFFF8A8A),
                                fontSize: 13,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          const Text(
                            'ARROWS / WASD TO SELECT  ·  E / ENTER TO CONFIRM',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFBDB1D5),
                              fontFamily: 'monospace',
                              fontSize: 10,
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
    );
  }

  Widget _choiceButton(IntroDialogueChoiceOption option, int index) {
    final selected = _selectedIndex == index;
    return Material(
      color: selected ? const Color(0xFFFFD93D) : const Color(0xFF3A2D58),
      child: InkWell(
        onTap: () => unawaited(_activate(option)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? const Color(0xFFFFD93D)
                  : const Color(0xFF8F7BAE),
              width: selected ? 2 : 1,
            ),
          ),
          child: Text(
            option.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? const Color(0xFF201535) : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
