import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../create_player_screen.dart';
import '../room_game.dart';
import '../services/game_progress_service.dart';
import '../services/offline_progress_sync_service.dart';
import '../ui/animated_codenect_background.dart';
import '../ui/pixel_wordmark.dart';
import 'lobby_section_page.dart';

/// The lobby is drawn with native widgets on a 844x390 landscape stage.
class LobbyScreen extends StatefulWidget {
  const LobbyScreen({
    super.key,
    required this.player,
    required this.onSignOut,
    required this.userId,
    this.progressStore,
    this.onLinkAccount,
    this.resetProgressOnReturn = false,
    this.onReturnFromGame,
  });

  final PlayerConfig player;
  final VoidCallback onSignOut;
  final String userId;
  final GameProgressStore? progressStore;
  final VoidCallback? onLinkAccount;
  final bool resetProgressOnReturn;

  /// Called when the player leaves the game and is back in the lobby, e.g. to
  /// sync the save.
  final VoidCallback? onReturnFromGame;

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  SheetSet? _sheets;
  GameProgress _progress = GameProgress.initial;
  bool _isLoadingProgress = true;
  bool _isSavingProgress = false;
  Object? _progressLoadError;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  GameProgressStore get _progressStore =>
      widget.progressStore ?? GameProgressService.instance;

  @override
  void initState() {
    super.initState();
    _loadSprite();
    _loadProgress();
    if (_progressStore is SyncedGameProgressStore) {
      _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
        (results) {
          if (results.any((result) => result != ConnectivityResult.none)) {
            _loadProgress(retry: true);
          }
        },
        onError: (Object error) {
          _showProgressError('check network status', error);
        },
      );
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadProgress({bool retry = false}) async {
    if (retry && (_isLoadingProgress || _isSavingProgress)) return;
    if (retry && mounted) {
      setState(() {
        _isLoadingProgress = true;
        _progressLoadError = null;
      });
    }

    try {
      final progress = await _progressStore.load(widget.userId);
      if (mounted) {
        setState(() {
          _progress = progress;
          _progressLoadError = null;
        });
        if (retry) _showProgressMessage('Progress synced to your account.');
      }
    } catch (error) {
      if (error is ProgressSyncPendingException) {
        if (mounted) {
          setState(() {
            _progress = error.progress;
            _progressLoadError = null;
          });
          _showProgressMessage(
            'Progress is saved on this device. Cloud sync is pending: ${error.cause}',
            canRetry: true,
          );
        }
        return;
      }
      if (mounted) {
        setState(() => _progressLoadError = error);
        _showProgressError('load', error, canRetry: true);
      }
    } finally {
      if (mounted) setState(() => _isLoadingProgress = false);
    }
  }

  Future<void> _completeQuest(int questId) async {
    if (_isLoadingProgress || _isSavingProgress) return;
    if (_progressLoadError != null) {
      _showProgressError('load', _progressLoadError!, canRetry: true);
      return;
    }
    if (_progress.completedQuestIds.contains(questId)) return;

    setState(() => _isSavingProgress = true);

    try {
      final updatedProgress = await _progressStore.completeQuest(
        widget.userId,
        questId,
      );
      if (mounted) setState(() => _progress = updatedProgress);
    } on ProgressSyncPendingException catch (error) {
      if (mounted) {
        setState(() => _progress = error.progress);
        _showProgressMessage(
          'Quest saved on this device. Cloud sync is pending: ${error.cause}',
          canRetry: true,
        );
      }
    } catch (error) {
      if (mounted) _showProgressError('save', error);
    } finally {
      if (mounted) setState(() => _isSavingProgress = false);
    }
  }

  void _showProgressError(
    String operation,
    Object error, {
    bool canRetry = false,
  }) {
    _showProgressMessage(
      'Unable to $operation game progress: $error',
      canRetry: canRetry,
    );
  }

  void _showProgressMessage(String message, {bool canRetry = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: canRetry
              ? SnackBarAction(
                  label: 'RETRY',
                  onPressed: () {
                    _loadProgress(retry: true);
                  },
                )
              : null,
        ),
      );
  }

  Future<void> _loadSprite() async {
    try {
      final sheets = await loadSheets(widget.player.male ? 'm' : 'f');
      if (mounted) setState(() => _sheets = sheets);
    } catch (error) {
      debugPrint('Lobby sprite failed to load: $error');
    }
  }

  Future<void> _openGame() async {
    final reset = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RoomScreen(
          playerName: widget.player.name,
          initialOutfit: widget.player.male
              ? PlayerOutfit.male
              : PlayerOutfit.female,
          initialLook: PlayerLook.of(widget.player),
          userId: widget.userId,
          resetProgressOnReturn: widget.resetProgressOnReturn,
        ),
      ),
    );
    widget.onReturnFromGame?.call();
    if (reset == true && mounted) await _loadProgress();
  }

  Future<void> _openSection(LobbySection section) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LobbySectionPage(
          section: section,
          player: widget.player,
          progress: _progress,
          sheets: _sheets,
          onStartAdventure: _openGame,
          onSignOut: widget.onSignOut,
          onLinkAccount: widget.onLinkAccount,
          onOpenPoints: section == LobbySection.points
              ? null
              : () => _openSection(LobbySection.points),
        ),
      ),
    );
  }

  Future<void> _panel(
    String title,
    String message, {
    bool signOut = false,
    VoidCallback? linkAccount,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .6),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cPreviewPanel,
                border: Border.all(color: cLineHi, width: 4),
                boxShadow: const [BoxShadow(color: cInk, offset: Offset(8, 8))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: px(14, cGold)),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: inter(14, cLav, w: FontWeight.w500, ls: 0),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (signOut) ...[
                        PixelButton(
                          label: 'SIGN OUT',
                          width: 170,
                          height: 48,
                          fontSize: 10,
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            widget.onSignOut();
                          },
                        ),
                        const SizedBox(width: 16),
                      ],
                      if (linkAccount != null) ...[
                        PixelButton(
                          label: 'SIGN IN & SYNC',
                          width: 180,
                          height: 48,
                          fontSize: 9,
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            linkAccount();
                          },
                        ),
                        const SizedBox(width: 16),
                      ],
                      PixelButton(
                        label: 'CLOSE',
                        width: 130,
                        height: 48,
                        fontSize: 10,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _soon(String title, String blurb) =>
      _panel(title, '$blurb\n\nComing soon.');

  Future<void> _showQuests() => showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .6),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: StatefulBuilder(
        builder: (context, setDialogState) => ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 360),
          child: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cPreviewPanel,
                border: Border.all(color: cLineHi, width: 3),
                boxShadow: const [BoxShadow(color: cInk, offset: Offset(6, 6))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CURRENT MISSION', style: px(12, cGold)),
                  const SizedBox(height: 8),
                  Text(
                    'Level ${_progress.level} · Mission 1',
                    style: inter(18, Colors.white, w: FontWeight.w700, ls: 0),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Complete a daily quest to earn points and experience.',
                    style: inter(12, cLav, w: FontWeight.w500, ls: 0),
                  ),
                  const SizedBox(height: 14),
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(height: 6),
                    Semantics(
                      button: true,
                      label: 'Daily quest ${i + 1}',
                      excludeSemantics: true,
                      child: InkWell(
                        onTap: _progress.completedQuestIds.contains(i)
                            ? null
                            : () async {
                                await _completeQuest(i);
                                setDialogState(() {});
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: cInk,
                            border: Border.all(color: cLine),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _progress.completedQuestIds.contains(i)
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: 18,
                                color: _progress.completedQuestIds.contains(i)
                                    ? cGold
                                    : cLav,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Daily quest ${i + 1}',
                                  style: inter(
                                    12,
                                    Colors.white,
                                    w: FontWeight.w600,
                                    ls: 0,
                                  ),
                                ),
                              ),
                              Text('+10 PTS', style: px(7, cGold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text('CLOSE', style: px(9, cGold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _outlinedButton({
    required String label,
    required Widget child,
    required VoidCallback onPressed,
    double? width,
    double height = 44,
  }) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: SizedBox(
      width: width,
      height: height,
      child: Material(
        color: cPreviewPanel.withValues(alpha: .94),
        child: InkWell(
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: cLineHi, width: 1.5),
            ),
            child: child,
          ),
        ),
      ),
    ),
  );

  Widget _bottomButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required bool primary,
    required double width,
  }) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: SizedBox(
      width: width,
      height: 56,
      child: Material(
        color: primary ? cGold : cPreviewPanel.withValues(alpha: .96),
        child: InkWell(
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: primary ? cGold : cLineHi,
                width: primary ? 2 : 1.5,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: primary ? cBrown : cGold),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: px(
                      primary ? 11 : 9,
                      primary ? cBrown : Colors.white,
                    ),
                  ),
                ),
                if (primary) ...[
                  const Spacer(),
                  const Icon(Icons.arrow_forward, color: cBrown, size: 18),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.player;
    final sheets = _sheets;
    final missionProgress = (_progress.experience % 100) / 100;

    return Scaffold(
      backgroundColor: cInk,
      body: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 844,
            height: 390,
            child: Stack(
              children: [
                const Positioned.fill(child: AnimatedCodenectBackground()),
                const Positioned.fill(
                  child: ColoredBox(color: Color(0x520D0620)),
                ),
                Positioned(
                  left: 24,
                  top: 18,
                  child: _outlinedButton(
                    label: 'Profile',
                    width: 250,
                    height: 48,
                    onPressed: () => _openSection(LobbySection.profile),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          margin: const EdgeInsets.only(left: 2),
                          decoration: BoxDecoration(
                            color: cInk,
                            border: Border.all(color: cGold, width: 1.5),
                          ),
                          child: sheets == null
                              ? const Icon(Icons.person, color: cGold)
                              : CustomPaint(
                                  painter: SpritePainter(
                                    sheets,
                                    p.skin,
                                    p.hairLength,
                                    p.hairColor,
                                    p.outfit,
                                    0,
                                    kIdleCol,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: inter(
                                  12,
                                  Colors.white,
                                  w: FontWeight.w700,
                                  ls: 0,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'LEVEL ${_progress.level}',
                                style: px(7, cLav),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 28,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Center(child: PixelWordmark(size: 17)),
                  ),
                ),
                Positioned(
                  right: 24,
                  top: 16,
                  child: Row(
                    children: [
                      _outlinedButton(
                        label: 'Points',
                        width: 104,
                        height: 44,
                        onPressed: () => _openSection(LobbySection.points),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.star, color: cGold, size: 21),
                            const SizedBox(width: 8),
                            Text(
                              '${_progress.points} PTS',
                              style: inter(
                                11,
                                Colors.white,
                                w: FontWeight.w700,
                                ls: 0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _outlinedButton(
                        label: 'Notifications',
                        width: 44,
                        height: 44,
                        onPressed: () =>
                            _openSection(LobbySection.notifications),
                        child: const Icon(
                          Icons.notifications_none,
                          color: cLav,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _outlinedButton(
                        label: 'Settings',
                        width: 44,
                        height: 44,
                        onPressed: () => _openSection(LobbySection.settings),
                        child: const Icon(
                          Icons.settings_outlined,
                          color: cLav,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 24,
                  top: 78,
                  width: 310,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('YOUR NEXT CHAPTER', style: px(9, cLav)),
                      const SizedBox(height: 10),
                      Text(
                        'Ready, ${p.name}?',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: inter(
                          20,
                          Colors.white,
                          w: FontWeight.w700,
                          ls: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                if (sheets != null)
                  Positioned(
                    left: 194,
                    top: 117,
                    width: 176,
                    height: 184,
                    child: _BobbingSprite(sheets: sheets, player: p),
                  ),
                Positioned(
                  left: 80,
                  top: 274,
                  child: Text('LV ${_progress.level}', style: px(9, cGold)),
                ),
                Positioned(
                  left: 540,
                  top: 76,
                  width: 292,
                  height: 230,
                  child: Semantics(
                    button: true,
                    label: 'Current mission',
                    excludeSemantics: true,
                    child: Material(
                      color: cPreviewPanel.withValues(alpha: .95),
                      child: InkWell(
                        onTap: _showQuests,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            border: Border.all(color: cLineHi, width: 1.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('CURRENT MISSION', style: px(9, cGold)),
                              const SizedBox(height: 14),
                              Text(
                                'Level ${_progress.level} · Mission 1',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: inter(
                                  17,
                                  Colors.white,
                                  w: FontWeight.w700,
                                  ls: 0,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Your adventure starts here. Enter the world and begin your first mission.',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: inter(
                                  12,
                                  cLav,
                                  w: FontWeight.w500,
                                  ls: 0,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Mission progress',
                                    style: inter(
                                      10,
                                      cLav,
                                      w: FontWeight.w500,
                                      ls: 0,
                                    ),
                                  ),
                                  Text(
                                    '${(missionProgress * 100).round()}%',
                                    style: inter(
                                      10,
                                      cLav,
                                      w: FontWeight.w700,
                                      ls: 0,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: missionProgress,
                                minHeight: 6,
                                color: cGold,
                                backgroundColor: cLine,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  bottom: 16,
                  child: Row(
                    children: [
                      _bottomButton(
                        label: 'Wardrobe',
                        icon: Icons.checkroom,
                        primary: false,
                        width: 176,
                        onPressed: () => _openSection(LobbySection.wardrobe),
                      ),
                      const SizedBox(width: 12),
                      _bottomButton(
                        label: 'Ranks',
                        icon: Icons.emoji_events_outlined,
                        primary: false,
                        width: 176,
                        onPressed: () => _soon(
                          'RANKS',
                          'See how you compare with other players.',
                        ),
                      ),
                      const SizedBox(width: 12),
                      _bottomButton(
                        label: 'Start adventure',
                        icon: Icons.play_arrow,
                        primary: true,
                        width: 420,
                        onPressed: () => _openSection(LobbySection.adventure),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Idle character that hops up and down a few pixels.
class _BobbingSprite extends StatefulWidget {
  const _BobbingSprite({required this.sheets, required this.player});

  final SheetSet sheets;
  final PlayerConfig player;

  @override
  State<_BobbingSprite> createState() => _BobbingSpriteState();
}

class _BobbingSpriteState extends State<_BobbingSprite> {
  Timer? _timer;
  bool _up = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (mounted) setState(() => _up = !_up);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.player;
    return Transform.translate(
      offset: Offset(0, _up ? -4 : 0),
      child: SizedBox.expand(
        child: CustomPaint(
          painter: SpritePainter(
            widget.sheets,
            p.skin,
            p.hairLength,
            p.hairColor,
            p.outfit,
            0,
            kIdleCol,
          ),
        ),
      ),
    );
  }
}

class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width = 360,
    this.height = 68,
    this.fontSize = 16,
  });

  final String label;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final double fontSize;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _pressed = false;

  static const _outline = Color(0xFF0D0620);
  static const _face = Color(0xFFFFC933);
  static const _highlight = Color(0xFFFFF0A8);
  static const _shadow = Color(0xFFD98E04);
  static const _text = Color(0xFF2A1608);

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? 6.0 : 0.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: SizedBox(
        width: widget.width,
        height: widget.height + 12,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 12,
              height: widget.height,
              child: const ColoredBox(color: _outline),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 60),
              left: 0,
              right: 0,
              top: offset,
              height: widget.height,
              child: Container(
                color: _outline,
                padding: const EdgeInsets.all(4),
                child: Stack(
                  children: [
                    const Positioned.fill(child: ColoredBox(color: _face)),
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 5,
                      child: ColoredBox(color: _highlight),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 7,
                      child: ColoredBox(color: _shadow),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          widget.label,
                          style: GoogleFonts.pressStart2p(
                            fontSize: widget.fontSize,
                            color: _text,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
