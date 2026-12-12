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
import '../services/player_stats_service.dart';
import 'account_pages.dart';
import 'leaderboard_page.dart';
import 'lobby_section_page.dart';
import '../services/connection_status.dart';
import '../services/offline_game_progress_store.dart';
import '../ui/play_again_dialog.dart';
import '../ui/offline_badge.dart';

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
    this.account,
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

  /// The signed-in account, for the profile page. Null when offline.
  final LobbyAccount? account;

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  SheetSet? _sheets;
  GameProgress _progress = GameProgress.initial;

  /// The real game progress (levels, points, EXP) shown on the dashboard.
  PlayerStats _stats = PlayerStats.empty;
  bool _isLoadingProgress = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  GameProgressStore get _progressStore =>
      widget.progressStore ?? GameProgressService.instance;

  @override
  void didUpdateWidget(covariant LobbyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new look from the wardrobe may switch boy/girl sprite sheets.
    if (oldWidget.player.gender != widget.player.gender) _loadSprite();
  }

  @override
  void initState() {
    super.initState();
    _loadSprite();
    _loadProgress();
    _loadStats();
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

  Future<void> _loadStats() async {
    try {
      final stats = await PlayerStatsService().load(widget.userId);
      if (mounted) setState(() => _stats = stats);
    } on Object catch (error) {
      debugPrint('Could not read game progress: $error');
    }
  }

  Future<void> _openRanks() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => LeaderboardPage(
        userId: widget.userId,
        signedIn: widget.account != null,
      ),
    ),
  );

  Future<void> _loadProgress({bool retry = false}) async {
    if (retry && _isLoadingProgress) return;
    if (retry && mounted) {
      setState(() {
        _isLoadingProgress = true;
      });
    }

    try {
      final progress = await _progressStore.load(widget.userId);
      if (mounted) {
        setState(() {
          _progress = progress;
        });
        final wasOffline = ConnectionStatus.instance.offline.value;
        if (_progressStore is SyncedGameProgressStore) {
          ConnectionStatus.instance.reportOnline();
        }
        if (retry && wasOffline) {
          _showProgressMessage('Back online. Progress synced to your account.');
        }
      }
    } catch (error) {
      if (error is ProgressSyncPendingException) {
        if (mounted) {
          setState(() {
            _progress = error.progress;
          });
          // Said once per launch; after that the offline icon shows it.
          // Checked first: the message only shows when really offline.
          unawaited(
            ConnectionStatus.instance.announceOffline().then((show) {
              if (!show) return;
              _showProgressMessage(
                'Progress is saved on this device. It will sync when you are '
                'back online.',
              );
            }),
          );
        }
        return;
      }
      if (mounted) {
        setState(() {});
        _showProgressError('load', error, canRetry: true);
      }
    } finally {
      if (mounted) setState(() => _isLoadingProgress = false);
    }
  }

  void _showProgressError(
    String operation,
    Object error, {
    bool canRetry = false,
  }) {
    debugPrint('Could not $operation game progress: $error');
    _showProgressMessage(
      'Could not $operation your progress. Please try again.',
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
          duration: Duration(seconds: canRetry ? 5 : 3),
          persist: false,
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

  /// Opens the game; a player who finished it first chooses between walking
  /// around and playing again.
  Future<void> _openGame() async {
    if (!_stats.finishedGame) return _enterGame();
    final replayId = replayUserId(widget.userId);
    PlayerStats replay;
    try {
      replay = await PlayerStatsService().load(replayId);
    } on Object catch (error) {
      debugPrint('Could not load second-game progress: $error');
      _showProgressMessage(
        'Could not load your second-game progress. Please try again.',
      );
      return;
    }
    if (!mounted) return;
    final choice = await showPlayAgainDialog(
      context,
      replayLevel: replay.started && !replay.finishedGame ? replay.level : null,
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case AfterGameChoice.explore:
        return _enterGame(freeWalk: true);
      case AfterGameChoice.continuePlaying:
        return _enterGame(userId: replayId);
      case AfterGameChoice.playAgain:
        await OfflineGameProgressStore.instance.clear(replayId);
        if (mounted) await _enterGame(userId: replayId);
    }
  }

  Future<void> _enterGame({String? userId, bool freeWalk = false}) async {
    final reset = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RoomScreen(
          playerName: widget.player.name,
          initialOutfit: widget.player.male
              ? PlayerOutfit.male
              : PlayerOutfit.female,
          initialLook: PlayerLook.of(widget.player),
          userId: userId ?? widget.userId,
          startAtTown: freeWalk,
          freeWalk: freeWalk,
          resetProgressOnReturn: widget.resetProgressOnReturn && !freeWalk,
        ),
      ),
    );
    if (userId == null) widget.onReturnFromGame?.call();
    await _loadStats();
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
          userId: widget.userId,
          account: widget.account,
          stats: _stats,
        ),
      ),
    );
  }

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
    final missionProgress = _stats.levelProgress;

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
                const Positioned(left: 284, top: 27, child: OfflineBadge()),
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
                              Text('LEVEL ${_stats.level}', style: px(7, cLav)),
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
                              '${_stats.points} PTS',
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
                  child: Text('LV ${_stats.level}', style: px(9, cGold)),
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
                        onTap: () => _openSection(LobbySection.adventure),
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
                                'Level ${_stats.level} · ${_stats.story.place}',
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
                                _stats.story.goHint,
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
                                    '${_stats.levelTasksDone}/'
                                    '${_stats.levelTasksTotal} tasks',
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
                        onPressed: _openRanks,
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
