import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/intro_dialogue.dart';
import 'computer_widgets.dart';
import 'retro_dialogue_box.dart';
import '../services/game_audio.dart';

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
    if (!listEquals(oldWidget.pages, widget.pages)) {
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
        if (_visibleCharacters.isEven) GameAudio.instance.play(Sfx.talk);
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
    GameAudio.instance.play(Sfx.click);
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
        final width = retroDialogueWidth(constraints.maxWidth);
        final compact = constraints.maxHeight < 420;
        final textStyle = retroDialogueText(compact: compact);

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
                        child: RetroDialogueBox(
                          speaker: 'CodeNect',
                          compact: compact,
                          footer: Text(
                            '${_pageIndex + 1}/${widget.pages.length}  ·  '
                            'TAP / SPACE TO CONTINUE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: retroDialogueHint(),
                          ),
                          trailing: Opacity(
                            opacity: _pageComplete && _indicatorVisible ? 1 : 0,
                            child: const RetroNextArrow(),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // The invisible full page keeps the box the
                              // same size while the text types out.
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
                                const SizedBox(height: 10),
                                Text(
                                  error,
                                  style: computerBody(
                                    12,
                                    const Color(0xFFFF8A8A),
                                    weight: FontWeight.w600,
                                  ).copyWith(decoration: TextDecoration.none),
                                ),
                              ],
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
      },
    );
  }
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
    final size = MediaQuery.sizeOf(context);
    final width = retroDialogueWidth(size.width);
    final compact = size.height < 420;

    return Focus(
      autofocus: true,
      onKeyEvent: _handleChoiceKey,
      child: Material(
        color: Colors.black54,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SizedBox(
                width: width,
                child: RetroDialogueBox(
                  speaker: 'CodeNect',
                  compact: compact,
                  footer: Text(
                    'ARROWS / WASD TO SELECT  ·  E / ENTER TO CONFIRM',
                    textAlign: TextAlign.center,
                    style: retroDialogueHint(),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.step.prompt,
                        style: retroDialogueText(compact: compact)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: compact ? 12 : 16),
                      IgnorePointer(
                        ignoring: _closing,
                        child: Row(
                          children: [
                            for (
                              var index = 0;
                              index < widget.step.options.length;
                              index++
                            ) ...[
                              if (index > 0) const SizedBox(width: 10),
                              Expanded(
                                child: _choiceButton(
                                  widget.step.options[index],
                                  index,
                                  compact,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (_errorMessage case final message?) ...[
                        const SizedBox(height: 10),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: computerBody(
                            13,
                            const Color(0xFFFF8A8A),
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _choiceButton(
    IntroDialogueChoiceOption option,
    int index,
    bool compact,
  ) {
    final selected = _selectedIndex == index;
    return Material(
      color: selected ? ComputerColors.yellow : ComputerColors.window,
      child: InkWell(
        onTap: () {
          GameAudio.instance.play(Sfx.confirm);
          unawaited(_activate(option));
        },
        hoverColor: selected ? null : ComputerColors.raised,
        child: Container(
          height: compact ? 44 : 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: selected
                ? const Border(
                    bottom: BorderSide(
                      color: ComputerColors.yellowEdge,
                      width: 4,
                    ),
                  )
                : Border.all(color: ComputerColors.border),
          ),
          child: Row(
            children: [
              Text(
                '${index + 1}',
                style: computerPixel(
                  9,
                  selected ? ComputerColors.onTile : ComputerColors.yellow,
                  height: 1,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  option.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: computerBody(
                    compact ? 13 : 14,
                    selected ? ComputerColors.onTile : ComputerColors.text,
                    weight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
