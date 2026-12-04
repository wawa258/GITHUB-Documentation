import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../create_player_screen.dart';
import '../room_game.dart';
import '../services/game_progress_service.dart';
import '../services/offline_progress_sync_service.dart';

/// The lobby is designed on a 1280x720 stage (same as the SVG) and scaled to
/// fit the window, so nothing is ever cropped. Invisible "hot spots" sit on top
/// of the buttons that are drawn in the SVG.
class LobbyScreen extends StatefulWidget {
  const LobbyScreen({
    super.key,
    required this.player,
    required this.onSignOut,
    required this.userId,
    this.progressStore,
    this.onLinkAccount,
    this.resetProgressOnReturn = false,
  });

  final PlayerConfig player;
  final VoidCallback onSignOut;
  final String userId;
  final GameProgressStore? progressStore;
  final VoidCallback? onLinkAccount;
  final bool resetProgressOnReturn;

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
          userId: widget.userId,
          resetProgressOnReturn: widget.resetProgressOnReturn,
        ),
      ),
    );
    if (reset == true && mounted) await _loadProgress();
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
                boxShadow: const [
                  BoxShadow(color: cInk, offset: Offset(8, 8)),
                ],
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

  Widget _hot(
    double x,
    double y,
    double w,
    double h,
    String label,
    VoidCallback onTap,
  ) => Positioned(
    left: x,
    top: y,
    width: w,
    height: h,
    child: _Hot(label: label, onTap: onTap),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.player;
    final name = p.name.toUpperCase();
    final sheets = _sheets;

    return Scaffold(
      backgroundColor: cInk,
      body: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 1280,
            height: 720,
            child: Stack(
              children: [
                Image.asset(
                  'assets/images/login_bg.jpg',
                  width: 1280,
                  height: 720,
                  fit: BoxFit.fill,
                ),
                SvgPicture.asset(
                  'assets/images/codenect-main-lobby.svg',
                  width: 1280,
                  height: 720,
                  fit: BoxFit.fill,
                ),

                // ---------- hub scene: background photo + shadow ----------
                Positioned(
                  left: 252,
                  top: 108.569,
                  width: 676,
                  height: 479.862,
                  child: ClipRect(
                    child: Stack(
                      children: [
                        Positioned(
                          left: -252,
                          top: -7.1123 - 108.569,
                          width: 1280,
                          height: 771.207,
                          child: Image.asset(
                            'assets/images/login_bg.jpg',
                            fit: BoxFit.fill,
                          ),
                        ),
                        Positioned.fill(
                          child: ColoredBox(color: cInk.withValues(alpha: .3)),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 498,
                  top: 502,
                  width: 184,
                  height: 24,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .38),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                // ---------- real player data drawn over the SVG ----------
                if (sheets != null)
                  Positioned(
                    left: 27,
                    top: 15,
                    width: 50,
                    height: 50,
                    child: ClipRect(
                      child: Stack(
                        children: [
                          Positioned(
                            left: -4 * 50 / 24,
                            top: 0,
                            width: 32 * 50 / 24,
                            height: 32 * 50 / 24,
                            child: CustomPaint(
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
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  left: 98,
                  top: 22,
                  width: 400,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: px(13, Colors.white).copyWith(height: 1),
                  ),
                ),
                if (sheets != null)
                  Positioned(
                    left: 462,
                    top: 268,
                    width: 256,
                    height: 256,
                    child: _BobbingSprite(sheets: sheets, player: p),
                  ),
                Positioned(
                  left: 430,
                  top: 232,
                  width: 320,
                  height: 26,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 140,
                        maxWidth: 320,
                      ),
                      child: Container(
                        height: 26,
                        color: cInk.withValues(alpha: .85),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: px(10, Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ---------- completed daily-quest checkmarks ----------
                for (final i in _progress.completedQuestIds)
                  Positioned(
                    left: 977,
                    top: 428.9 + 56.4 * i,
                    width: 14,
                    height: 17.2,
                    child: const ColoredBox(color: cGold),
                  ),

                // ---------- hot spots: top bar ----------
                _hot(20, 8, 250, 64, 'Profile',
                    () => _soon(
                      'PROFILE',
                      '${p.name} · Level ${_progress.level} · ${_progress.experience} XP',
                    )),
                _hot(980, 18, 150, 44, 'Points',
                    () => _panel(
                      'POINTS',
                      '${_progress.points} points · ${_progress.experience} XP',
                    )),
                _hot(1142, 14, 52, 52, 'Notifications',
                    () => _panel('NOTIFICATIONS', 'No new notifications.')),
                _hot(1204, 14, 52, 52, 'Settings',
                    () => _panel(
                      'SETTINGS',
                      widget.onLinkAccount == null
                          ? 'Signed in as ${p.name}.'
                          : 'Offline progress is saved on this device.',
                        signOut: widget.onLinkAccount == null,
                        linkAccount: widget.onLinkAccount,
                      )),

                // ---------- left menu ----------
                _hot(24, 104, 200, 64.3, 'Code Lab',
                    () => _soon('CODE LAB', 'Practice coding lessons.')),
                _hot(24, 183.2, 200, 64.3, 'Quests',
                    () => _soon('QUESTS', 'Your active and finished quests.')),
                _hot(24, 262.3, 200, 64.3, 'Ranks',
                    () => _soon('RANKS', 'See how you compare with other players.')),
                _hot(24, 341.5, 200, 64.3, 'Wardrobe',
                    () => _soon('WARDROBE', 'Change your outfit and look.')),
                _hot(24, 420.7, 200, 64.3, 'Backpack',
                    () => _soon('BACKPACK', 'Items you have collected.')),
                _hot(24, 504.8, 200, 163.3, 'Event',
                    () => _soon('EVENT', 'Limited-time events.')),

                // ---------- hub scene ----------
                _hot(462, 268, 256, 256, 'Your character',
                    () => _soon('WARDROBE', 'Change your outfit and look.')),

                // ---------- right panel ----------
                _hot(956, 104, 300, 240.3, 'Current mission',
                    () => _soon('CHAPTER 1: MISSION 1', 'Your current mission.')),
                for (int i = 0; i < 4; i++)
                  _hot(
                    962,
                    415.5 + 56.4 * i,
                    288,
                    44,
                    'Daily quest ${i + 1}',
                    () {
                      _completeQuest(i);
                    },
                  ),

                // ---------- main action ----------
                _hot(415, 616, 360, 68, 'Start adventure', _openGame),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Invisible button area that highlights on hover / press.
class _Hot extends StatefulWidget {
  const _Hot({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_Hot> createState() => _HotState();
}

class _HotState extends State<_Hot> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final active = _hover || _down;
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() {
          _hover = false;
          _down = false;
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          onTap: widget.onTap,
          child: Container(
            decoration: BoxDecoration(
              color: cGold.withValues(alpha: _down ? .22 : (_hover ? .10 : 0)),
              border: active ? Border.all(color: cGold, width: 3) : null,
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
