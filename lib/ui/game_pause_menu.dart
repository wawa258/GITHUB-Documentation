import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/game_hud_strings.dart';
import '../services/game_audio.dart';

class GamePauseMenu extends StatefulWidget {
  const GamePauseMenu({
    super.key,
    required this.onContinue,
    required this.onSettings,
    required this.onBackToLobby,
  });

  final VoidCallback onContinue;
  final VoidCallback onSettings;
  final Future<void> Function() onBackToLobby;

  @override
  State<GamePauseMenu> createState() => _GamePauseMenuState();
}

class _GamePauseMenuState extends State<GamePauseMenu> {
  bool _leaving = false;
  String? _saveError;

  Future<void> _confirmLeave() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PauseDialog(
        title: GameHudStrings.leaveTitle,
        message: GameHudStrings.leaveConfirmation,
        actions: [
          _PauseAction(
            label: GameHudStrings.stay,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          _PauseAction(
            label: GameHudStrings.leave,
            primary: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (shouldLeave != true || !mounted) return;

    setState(() {
      _leaving = true;
      _saveError = null;
    });
    try {
      await widget.onBackToLobby();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'game pause menu',
          context: ErrorDescription('while saving before leaving the game'),
        ),
      );
      if (mounted) {
        setState(() {
          _leaving = false;
          _saveError = GameHudStrings.saveError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onContinue();
        }
        return KeyEventResult.handled;
      },
      child: Material(
        color: const Color(0xB8000000),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF160B2D),
                    border: Border.all(
                      color: const Color(0xFF8F6BFF),
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black87,
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          GameHudStrings.pauseTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'monospace',
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _PauseAction(
                          label: GameHudStrings.settings,
                          onPressed: widget.onSettings,
                        ),
                        const SizedBox(height: 10),
                        _PauseAction(
                          label: GameHudStrings.backToLobby,
                          onPressed: _leaving ? null : _confirmLeave,
                        ),
                        if (_saveError case final error?) ...[
                          const SizedBox(height: 12),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFFF657A),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        _PauseAction(
                          label: _leaving
                              ? GameHudStrings.saving
                              : GameHudStrings.continueGame,
                          primary: true,
                          onPressed: _leaving ? null : widget.onContinue,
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
    );
  }
}

Future<void> showGameSettingsDialog(BuildContext context) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _PauseDialog(
    title: GameHudStrings.settingsTitle,
    message: GameHudStrings.settingsPlaceholder,
    content: const GameAudioSettings(),
    actions: [
      _PauseAction(
        label: GameHudStrings.back,
        primary: true,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  ),
);

class _PauseDialog extends StatelessWidget {
  const _PauseDialog({
    required this.title,
    required this.message,
    required this.actions,
    this.content,
  });

  final String title;
  final String message;
  final List<Widget> actions;

  /// Shown above the message (e.g. the music and sound switches).
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF160B2D),
            border: Border.all(color: const Color(0xFF8F6BFF), width: 3),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                if (content case final content?) ...[
                  content,
                  const SizedBox(height: 14),
                ],
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFE7E4F2),
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PauseAction extends StatelessWidget {
  const _PauseAction({
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed == null
            ? null
            : () {
                GameAudio.instance.play(Sfx.click);
                onPressed!();
              },
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          backgroundColor: primary
              ? const Color(0xFFFFC933)
              : const Color(0xFF0D0620),
          foregroundColor: primary ? const Color(0xFF150B34) : Colors.white,
          side: BorderSide(
            color: primary ? const Color(0xFFFFC933) : const Color(0xFF8F6BFF),
            width: 2,
          ),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          textStyle: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Music and sound effects on/off, saved on the device.
class GameAudioSettings extends StatelessWidget {
  const GameAudioSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = GameAudio.instance;
    Widget row(
      String label,
      IconData icon,
      ValueNotifier<bool> value,
      Future<void> Function(bool) onChanged,
      Key key,
    ) => ValueListenableBuilder<bool>(
      valueListenable: value,
      builder: (context, on, _) => Row(
        children: [
          Icon(icon, color: const Color(0xFFFFC933), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          Switch(
            key: key,
            value: on,
            activeThumbColor: const Color(0xFFFFC933),
            onChanged: (next) {
              onChanged(next);
              if (next) audio.play(Sfx.confirm);
            },
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row(
          'MUSIC',
          Icons.music_note,
          audio.musicOn,
          audio.setMusicOn,
          const ValueKey('settings-music'),
        ),
        row(
          'SOUND EFFECTS',
          Icons.volume_up,
          audio.soundOn,
          audio.setSoundOn,
          const ValueKey('settings-sound'),
        ),
      ],
    );
  }
}
