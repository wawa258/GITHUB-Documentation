import 'dart:async' as async;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/cache.dart';
import 'package:flame/collisions.dart';
import 'package:flame/camera.dart' show MaxViewport;
import 'package:flame/components.dart';
import 'package:flame/effects.dart' show ReadOnlyPositionProvider;
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flame_tiled/flame_tiled.dart' hide Text;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_display_settings.dart';
import 'create_player_screen.dart' as cp show bodyRow, hairRow, backRow;
import 'create_player_screen.dart' show PlayerConfig;
import 'data/l1_t1_dialogue.dart';
import 'data/l1_t1_puzzle_data.dart';
import 'data/l1_t2_dialogue.dart';
import 'data/l1_t3_dialogue.dart';
import 'data/l1_t4_dialogue.dart';
import 'data/l1_t5_dialogue.dart';
import 'data/building_levels_data.dart';
import 'data/ending_walk_data.dart';
import 'data/l2_t1_dialogue.dart';
import 'data/l2_t1_puzzle_data.dart';
import 'data/l2_t2_dialogue.dart';
import 'data/l2_t2_puzzle_data.dart';
import 'data/l2_t3_dialogue.dart';
import 'data/l2_t3_puzzle_data.dart';
import 'data/l2_t4_dialogue.dart';
import 'data/l2_t4_puzzle_data.dart';
import 'data/l2_t5_dialogue.dart';
import 'data/l2_t5_puzzle_data.dart';
import 'data/l3_t1_dialogue.dart';
import 'data/l3_t1_puzzle_data.dart';
import 'data/l3_t2_dialogue.dart';
import 'data/l3_t2_puzzle_data.dart';
import 'data/l3_t3_dialogue.dart';
import 'data/l3_t3_puzzle_data.dart';
import 'data/l3_t4_dialogue.dart';
import 'data/l3_t4_puzzle_data.dart';
import 'data/l3_t5_dialogue.dart';
import 'data/l3_t5_puzzle_data.dart';
import 'data/l3_t6_dialogue.dart';
import 'data/l3_t6_puzzle_data.dart';
import 'data/l3_final_test_dialogue.dart';
import 'data/l4_final_test_dialogue.dart';
import 'data/l4_t1_dialogue.dart';
import 'data/l4_t1_puzzle_data.dart';
import 'data/l4_t2_dialogue.dart';
import 'data/l4_t2_puzzle_data.dart';
import 'data/l4_t3_dialogue.dart';
import 'data/l4_t3_puzzle_data.dart';
import 'data/l4_t4_dialogue.dart';
import 'data/l4_t4_puzzle_data.dart';
import 'data/l4_t5_dialogue.dart';
import 'data/l4_t5_puzzle_data.dart';
import 'data/map_object_ids.dart';
import 'data/story_progress.dart';
import 'data/townsfolk_data.dart';
import 'data/intro_dialogue.dart' as intro_data;
import 'data/tutorial_data.dart';
import 'data/game_hud_strings.dart';
import 'townsfolk.dart';
import 'ui/computer_screen.dart';
import 'ui/door_transition.dart';
import 'ui/exit_blocked_popup.dart';
import 'ui/game_hud.dart';
import 'ui/game_pause_menu.dart';
import 'ui/intro_dialogue.dart';
import 'ui/mia_dialogue_screen.dart';
import 'ui/level_one_final_test_screen.dart';
import 'ui/level_two_final_test_screen.dart';
import 'ui/level_three_final_test_screen.dart';
import 'ui/level_four_final_test_screen.dart';
import 'ui/level_five_final_test_screen.dart';
import 'ui/level_six_final_test_screen.dart';
import 'ui/level_seven_final_test_screen.dart';
import 'ui/level_eight_final_test_screen.dart';
import 'ui/level_nine_final_test_screen.dart';
import 'ui/level_ten_final_test_screen.dart';
import 'ui/hud_widgets.dart';
import 'ui/lesson_screen.dart';
import 'ui/puzzle_screen.dart';
import 'ui/map_transition_overlay.dart';
import 'ui/test_screen.dart';
import 'ui/task_guide_panel.dart';
import 'ui/town_map_panel.dart';
import 'ui/trail_screen.dart';
import 'models/game_flow_progress.dart';
import 'models/l1_t1_progress.dart';
import 'models/l1_t2_progress.dart';
import 'models/l1_t3_progress.dart';
import 'models/l1_t4_progress.dart';
import 'models/l1_t5_progress.dart';
import 'models/l2_t1_progress.dart';
import 'models/l2_t2_progress.dart';
import 'models/l2_t3_progress.dart';
import 'models/l2_t4_progress.dart';
import 'models/l2_t5_progress.dart';
import 'models/l3_t1_progress.dart';
import 'models/l3_t2_progress.dart';
import 'models/l3_t3_progress.dart';
import 'models/l3_t4_progress.dart';
import 'models/l3_t5_progress.dart';
import 'models/l3_t6_progress.dart';
import 'models/l4_t1_progress.dart';
import 'models/l4_t2_progress.dart';
import 'models/l4_t3_progress.dart';
import 'models/l4_t4_progress.dart';
import 'models/l4_t5_progress.dart';
import 'models/level_task_progress.dart';
import 'models/task_guide_entry.dart';
import 'models/player_journey.dart';
import 'services/game_audio.dart';
import 'services/game_state.dart';
import 'services/journey_tracker.dart';
import 'services/player_stats_service.dart';
import 'ui/ending_cutscene_overlay.dart';
import 'ui/guide_trail.dart';

const int kLessonsRequiredToExit = 9;

Paint _tiledLayerPaint(double opacity) => Paint()
  ..color = Color.fromRGBO(255, 255, 255, opacity)
  ..isAntiAlias = false
  ..filterQuality = FilterQuality.none;

Paint _pixelArtSpritePaint() => Paint()
  ..isAntiAlias = false
  ..filterQuality = FilterQuality.none;

const double playerFootHitboxX = 9;
const double playerFootHitboxY = 24;
const double playerFootHitboxWidth = 14;
const double playerFootHitboxHeight = 8;

class MapTransitionConfig {
  const MapTransitionConfig({
    required this.videoPath,
    required this.nextMapName,
    this.spawnPoint,
    this.spawnObjectName,
    this.marksBusVideoSeen = false,
  });

  final String videoPath;
  final String nextMapName;
  final Offset? spawnPoint;
  final String? spawnObjectName;
  final bool marksBusVideoSeen;
}

class PlayerOutfit {
  const PlayerOutfit({
    required this.body,
    required this.hair,
    required this.back,
  });

  static const male = PlayerOutfit(
    body: 'codenect_m_body.png',
    hair: 'codenect_m_hair.png',
    back: 'codenect_m_back.png',
  );
  static const female = PlayerOutfit(
    body: 'codenect_f_body.png',
    hair: 'codenect_f_hair.png',
    back: 'codenect_f_back.png',
  );

  final String body;
  final String hair;
  final String back;
}

/// How the player's character looks, as chosen when it was made: which
/// rows of the sprite sheets to draw.
class PlayerLook {
  const PlayerLook({
    this.skin = 0,
    this.hairLength = 1,
    this.hairColor = 1,
    this.outfit = 1,
  });

  factory PlayerLook.of(PlayerConfig player) => PlayerLook(
    skin: player.skin,
    hairLength: player.hairLength,
    hairColor: player.hairColor,
    outfit: player.outfit,
  );

  final int skin;
  final int hairLength;
  final int hairColor;
  final int outfit;

  int get bodyRow => cp.bodyRow(skin, outfit);
  int get hairRow => cp.hairRow(hairLength, hairColor);
  int get backRow => cp.backRow(hairColor);

  /// The hair behind the head only shows with long hair.
  bool get showBack => hairLength == 2;
}

/// Overlays that cover the whole screen, edge to edge (the videos and
/// the fade to black). Every other overlay is kept inside the safe area.
const fullScreenOverlays = {
  'mapTransition',
  'endingCutscene',
  'doorTransition',
};

Map<String, Widget Function(BuildContext, RoomGame)> overlaysInsideSafeArea(
  Map<String, Widget Function(BuildContext, RoomGame)> builders,
) => {
  for (final MapEntry(key: name, value: build) in builders.entries)
    name: fullScreenOverlays.contains(name)
        ? build
        : (context, game) => SafeArea(child: build(context, game)),
};

class RoomScreen extends StatefulWidget {
  const RoomScreen({
    super.key,
    this.playerName = 'Player',
    this.initialOutfit = PlayerOutfit.male,
    this.initialLook = const PlayerLook(),
    this.userId = '__guest__',
    this.gameState,
    this.resetProgressOnReturn = false,
    this.startAtTown = false,
    this.freeWalk = false,
    this.onPuzzleRequested,
    this.onDialogueRequested,
    this.showHudDuringPuzzle = false,
    this.showHudDuringVideo = false,
    this.exitTransition = const MapTransitionConfig(
      videoPath: 'assets/videos/town_bus_night_drive_sound.mp4',
      nextMapName: MapNames.town,
      spawnObjectName: MapObjectIds.townSpawn,
      marksBusVideoSeen: true,
    ),
  });

  final String playerName;
  final PlayerOutfit initialOutfit;

  /// The skin, hair and outfit chosen for the character.
  final PlayerLook initialLook;
  final String userId;
  final GameState? gameState;
  final bool resetProgressOnReturn;
  final bool startAtTown;

  /// Just walking around after the game is finished: no missions.
  final bool freeWalk;
  final MapTransitionConfig exitTransition;
  final void Function(String puzzleId)? onPuzzleRequested;
  final void Function(String dialogueId)? onDialogueRequested;
  final bool showHudDuringPuzzle;
  final bool showHudDuringVideo;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final RoomGame _game;
  late final AnimationController _roomFadeController;
  late final CurvedAnimation _roomFadeCurve;
  final FocusNode _keyboardFocusNode = FocusNode(
    debugLabel: 'Room movement controls',
  );
  final Set<LogicalKeyboardKey> _pressedKeys = {};
  final GlobalKey<MovementDpadState> _joystickKey =
      GlobalKey<MovementDpadState>();
  late final Future<void> _roomDisplayModeFuture;
  async.Timer? _introDelayTimer;
  bool _showBlackCover = true;
  bool _pauseMenuIsOpen = false;
  bool _taskGuideIsOpen = false;
  TownMapSnapshot? _townMap;

  /// The town picture behind the always-on minimap; captured once the town
  /// is loaded.
  TownMapSnapshot? _minimap;
  bool _minimapLoading = false;

  /// The player closed the minimap with its X button.
  bool _minimapHidden = false;
  bool _townMapOpening = false;
  bool _resumeEngineAfterTownMap = false;
  bool _inputLockedBeforeTownMap = false;
  bool _allowPop = false;
  bool _resumeEngineAfterPauseMenu = false;
  bool _inputLockedBeforePauseMenu = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _roomDisplayModeFuture = _enterRoomDisplayMode();
    _game = RoomGame(
      initialOutfit: widget.initialOutfit,
      initialLook: widget.initialLook,
      exitTransition: widget.exitTransition,
      startAtTown: widget.startAtTown,
      freeWalk: widget.freeWalk,
      gameState: widget.gameState ?? GameState(userId: widget.userId),
      onPuzzleRequested: widget.onPuzzleRequested,
      onDialogueRequested: widget.onDialogueRequested,
    )..inputLocked.value = !widget.startAtTown;
    _game.uiOpen.addListener(_handleGameOverlayChanged);
    _game.currentMap.addListener(_refreshMinimap);
    _roomFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: kFadeInMs),
      value: 1,
    )..addStatusListener(_handleRoomFadeStatus);
    _roomFadeCurve = CurvedAnimation(
      parent: _roomFadeController,
      curve: Curves.easeIn,
      reverseCurve: Curves.easeOut,
    );
    if (!widget.startAtTown) {
      _game.introSequenceStarted.addListener(_beginRoomFade);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.startAtTown && mounted) _roomFadeController.reverse();
      if (mounted) _keyboardFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    async.unawaited(_restoreDisplayMode());
    _introDelayTimer?.cancel();
    _game.uiOpen.removeListener(_handleGameOverlayChanged);
    _game.currentMap.removeListener(_refreshMinimap);
    _game.introSequenceStarted.removeListener(_beginRoomFade);
    _roomFadeCurve.dispose();
    _roomFadeController
      ..removeStatusListener(_handleRoomFadeStatus)
      ..dispose();
    _keyboardFocusNode.dispose();
    async.unawaited(_game.journey.flush());
    // Leaving the game: no music in the lobby. Any video's silence ends
    // with it.
    GameAudio.instance
      ..music(null)
      ..duck(false)
      ..resume('mapTransition')
      ..resume('endingCutscene');
    super.dispose();
  }

  void _togglePauseMenu() {
    if (_showBlackCover ||
        _game.isDoorTransitionActive ||
        (_game.isMapTransitionActive && !_game.mapTransitionReady.value)) {
      return;
    }
    if (_pauseMenuIsOpen) {
      _closePauseMenu();
    } else {
      _openPauseMenu();
    }
  }

  void _openPauseMenu() {
    if (_pauseMenuIsOpen ||
        _showBlackCover ||
        _game.isDoorTransitionActive ||
        (_game.isMapTransitionActive && !_game.mapTransitionReady.value)) {
      return;
    }
    _resumeEngineAfterPauseMenu = !_game.paused;
    _inputLockedBeforePauseMenu = _game.inputLocked.value;
    _clearHeldMovement();
    _game.inputLocked.value = true;
    _game.pauseMenuOpen.value = true;
    if (!_game.paused) _game.pauseEngine();
    GameAudio.instance
      ..play(Sfx.pause)
      ..duck(true);
    setState(() => _pauseMenuIsOpen = true);
  }

  void _closePauseMenu() {
    if (!_pauseMenuIsOpen) return;
    GameAudio.instance
      ..play(Sfx.back)
      ..duck(false);
    _clearHeldMovement();
    _game.pauseMenuOpen.value = false;
    _game.inputLocked.value = _inputLockedBeforePauseMenu;
    setState(() => _pauseMenuIsOpen = false);
    if (_resumeEngineAfterPauseMenu && !_game.uiOpen.value) {
      _game.resumeEngine();
    }
    _requestKeyboardFocus();
  }

  bool get _canOpenTownMap =>
      _game.currentMap.value == MapNames.town &&
      _townMap == null &&
      !_townMapOpening &&
      !_pauseMenuIsOpen &&
      !_showBlackCover &&
      !_game.uiOpen.value &&
      !_game.isDoorTransitionActive &&
      !_game.isMapTransitionActive;

  Future<void> _openTownMap() async {
    if (!_canOpenTownMap) return;
    _townMapOpening = true;
    final TownMapSnapshot? snapshot;
    try {
      snapshot = await _game.captureTownMap();
    } finally {
      _townMapOpening = false;
    }
    if (!mounted || snapshot == null || !_canOpenTownMap) return;
    _resumeEngineAfterTownMap = !_game.paused;
    _inputLockedBeforeTownMap = _game.inputLocked.value;
    _clearHeldMovement();
    _game.inputLocked.value = true;
    if (!_game.paused) _game.pauseEngine();
    setState(() {
      _taskGuideIsOpen = false;
      _townMap = snapshot;
    });
  }

  void _closeTownMap() {
    if (_townMap == null) return;
    _clearHeldMovement();
    _game.inputLocked.value = _inputLockedBeforeTownMap;
    setState(() => _townMap = null);
    if (_resumeEngineAfterTownMap && !_pauseMenuIsOpen && !_game.uiOpen.value) {
      _game.resumeEngine();
    }
    _requestKeyboardFocus();
  }

  Future<void> _refreshMinimap() async {
    if (_game.currentMap.value != MapNames.town ||
        _minimap != null ||
        _minimapLoading) {
      return;
    }
    _minimapLoading = true;
    try {
      final snapshot = await _game.captureTownMap();
      if (mounted && snapshot != null) setState(() => _minimap = snapshot);
    } finally {
      _minimapLoading = false;
    }
  }

  Widget _minimapWithHideButton() => Stack(
    clipBehavior: Clip.none,
    children: [
      // Its own layer, so the redraws while walking don't repaint the HUD.
      RepaintBoundary(
        child: ValueListenableBuilder<Offset?>(
          valueListenable: _game.townPlayerPosition,
          builder: (context, player, _) => TownMinimap(
            snapshot: _minimap!,
            player: player ?? _minimap!.player,
            screenArea: _game.visibleWorldSize,
            onOpen: _openTownMap,
          ),
        ),
      ),
      Positioned(
        right: 5,
        top: 5,
        child: Tooltip(
          message: 'Hide the map',
          child: Material(
            color: HudColors.ink.withValues(alpha: 0.85),
            child: InkWell(
              key: const ValueKey('hud-minimap-hide'),
              onTap: () => setState(() => _minimapHidden = true),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  border: Border.all(color: HudColors.panelBorder),
                ),
                child: const Icon(Icons.close, size: 13, color: HudColors.text),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  /// Brings the hidden minimap back.
  Widget _minimapShowButton() => Tooltip(
    message: 'Show the map',
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey('hud-minimap-show'),
        onTap: () => setState(() => _minimapHidden = false),
        child: HudPanel(
          width: 40,
          height: 40,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.map_outlined,
                size: 18,
                color: HudColors.yellowIcon,
              ),
              const SizedBox(height: 2),
              Text('MAP', style: hudPixel(5.5, HudColors.label)),
            ],
          ),
        ),
      ),
    ),
  );

  void _handleGameOverlayChanged() {
    if (_game.uiOpen.value && _townMap != null) _closeTownMap();
    if (_game.uiOpen.value) {
      _clearHeldMovement();
    } else {
      _requestKeyboardFocus();
    }
  }

  void _requestKeyboardFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_pauseMenuIsOpen && !_game.controlsLocked) {
        _keyboardFocusNode.requestFocus();
      }
    });
  }

  void _clearHeldMovement() {
    _pressedKeys.clear();
    _joystickKey.currentState?.clearMovement();
    _game.setMovementDirection(Vector2.zero());
  }

  Future<void> _leaveGame() async {
    await _game.persistProgress();
    if (widget.resetProgressOnReturn) {
      await _game.clearProgress();
    }
    if (!mounted) return;
    _allowPop = true;
    setState(() {});
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) {
      Navigator.of(context).pop(widget.resetProgressOnReturn);
    }
  }

  Future<void> _showSettings() => showGameSettingsDialog(context);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The music pauses in the background app-wide (GameAudioLifecycle).
    if (state == AppLifecycleState.resumed) {
      _game.journey.resumeClock();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _game.journey.pauseClock();
      async.unawaited(_game.journey.flush());
    }
    if (state == AppLifecycleState.resumed) {
      if (_pauseMenuIsOpen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _pauseMenuIsOpen && !_game.paused) {
            _game.pauseEngine();
          }
        });
      } else {
        _requestKeyboardFocus();
      }
      return;
    }
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _pressedKeys.clear();
      if (_pauseMenuIsOpen) {
        _game.pauseEngine();
        return;
      }
      _game.closeTaskOverlayForInterruption();
    }
  }

  void _beginRoomFade() {
    if (_showBlackCover &&
        _roomFadeController.status == AnimationStatus.completed) {
      _roomFadeController.reverse();
    }
  }

  void _handleRoomFadeStatus(AnimationStatus status) {
    if (status != AnimationStatus.dismissed || !_showBlackCover) return;
    setState(() => _showBlackCover = false);
    _introDelayTimer = async.Timer(
      const Duration(milliseconds: kIntroDelayMs),
      () {
        if (!mounted || !_game.inputLocked.value) return;
        _game.showInitialPrompt();
      },
    );
  }

  Future<void> _enterRoomDisplayMode() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await SystemChrome.setPreferredOrientations(appPreferredOrientations);
    }
    await enterFullScreen();
  }

  Future<void> _restoreDisplayMode() async {
    await _roomDisplayModeFuture;
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await SystemChrome.setPreferredOrientations(appPreferredOrientations);
    }
    await enterFullScreen();
  }

  @override
  Widget build(BuildContext context) {
    final platform = defaultTargetPlatform;
    final showKeyboardHint =
        kIsWeb ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.macOS ||
        platform == TargetPlatform.linux;

    return PopScope<void>(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_allowPop) _togglePauseMenu();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        resizeToAvoidBottomInset: false,
        body: Focus(
          focusNode: _keyboardFocusNode,
          autofocus: true,
          onKeyEvent: _handleKeyEvent,
          onFocusChange: (hasFocus) {
            if (!hasFocus) {
              _pressedKeys.clear();
              _updateKeyboardMovement();
              if (WidgetsBinding.instance.lifecycleState ==
                  AppLifecycleState.resumed) {
                _requestKeyboardFocus();
              }
            }
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // The game and its videos fill the whole screen, notch area
              // included; the other overlays keep clear of the notch.
              Positioned.fill(
                child: GameWidget(
                  game: _game,
                  overlayBuilderMap: overlaysInsideSafeArea({
                    'intro': (context, game) => IntroDialogue(
                      pages: intro_data.introPagesFor(widget.playerName),
                      onFinished: _game.finishInitialDialogue,
                      onPause: _togglePauseMenu,
                      pauseMenuOpen: _game.pauseMenuOpen,
                    ),
                    'tutorialChoice': (context, game) =>
                        ValueListenableBuilder<
                          intro_data.IntroDialogueChoiceStep?
                        >(
                          valueListenable: _game.activeTutorialChoice,
                          builder: (context, step, child) {
                            if (step == null) {
                              throw StateError(
                                'A tutorial choice overlay requires an active choice.',
                              );
                            }
                            return IntroDialogueChoice(
                              step: step,
                              onSelected: _game.handleTutorialChoice,
                              onPause: _togglePauseMenu,
                            );
                          },
                        ),
                    'mapTransition': (context, game) {
                      final transition = _game.activeTransition;
                      if (transition == null) {
                        throw StateError(
                          'A map transition overlay requires an active transition.',
                        );
                      }
                      return MapTransitionOverlay(
                        videoPath: transition.videoPath,
                        nextMapName: transition.nextMapName,
                        pauseMenuOpen: _game.pauseMenuOpen,
                        pauseMenuReady: _game.mapTransitionReady,
                        onVideoFinished: _game.loadTransitionDestination,
                        onTransitionFinished: _game.finishMapTransition,
                      );
                    },
                    'endingCutscene': (context, game) => EndingCutsceneOverlay(
                      playerName: widget.playerName,
                      avatarImages: _game.avatarImages,
                      pauseMenuOpen: _game.pauseMenuOpen,
                      onEnding: _game.reachEnding,
                      onFinished: _leaveGame,
                    ),
                    'doorTransition': (context, game) => DoorTransition(
                      onFadeOut: _game.loadDoorDestination,
                      onFinished: _game.finishDoorTransition,
                    ),
                    'miaDialogue': (context, game) {
                      final lines = _game.activeDialogue;
                      if (lines == null) {
                        throw StateError(
                          'Dialogue requires an active dialogue script.',
                        );
                      }
                      return MiaDialogueScreen(
                        lines: lines,
                        onFinished: _game.finishMiaDialogue,
                        onCancel: _game.cancelMiaDialogue,
                        onPause: _togglePauseMenu,
                      );
                    },
                    'levelOneFinalTest': (context, game) =>
                        LevelOneFinalTestScreen(
                          onExit: _game.leaveLevelOneFinalTest,
                        ),
                    'levelTwoFinalTest': (context, game) =>
                        LevelTwoFinalTestScreen(
                          onExit: _game.leaveLevelTwoFinalTest,
                          onComplete: _game.completeLevelTwoFinalTest,
                        ),
                    'levelThreeFinalTest': (context, game) =>
                        LevelThreeFinalTestScreen(
                          onExit: _game.leaveLevelThreeFinalTest,
                          onComplete: _game.completeLevelThreeFinalTest,
                        ),
                    'levelFourFinalTest': (context, game) =>
                        LevelFourFinalTestScreen(
                          onExit: _game.leaveLevelFourFinalTest,
                          onComplete: _game.completeLevelFourFinalTest,
                        ),
                    'levelFiveFinalTest': (context, game) =>
                        LevelFiveFinalTestScreen(
                          onExit: _game.leaveLevelFiveFinalTest,
                          onComplete: _game.completeLevelFiveFinalTest,
                        ),
                    'levelSixFinalTest': (context, game) =>
                        LevelSixFinalTestScreen(
                          onExit: _game.leaveLevelSixFinalTest,
                          onComplete: _game.completeLevelSixFinalTest,
                        ),
                    'levelSevenFinalTest': (context, game) =>
                        LevelSevenFinalTestScreen(
                          onExit: _game.leaveLevelSevenFinalTest,
                          onComplete: _game.completeLevelSevenFinalTest,
                        ),
                    'levelEightFinalTest': (context, game) =>
                        LevelEightFinalTestScreen(
                          onExit: _game.leaveLevelEightFinalTest,
                          onComplete: _game.completeLevelEightFinalTest,
                        ),
                    'levelNineFinalTest': (context, game) =>
                        LevelNineFinalTestScreen(
                          onExit: _game.leaveLevelNineFinalTest,
                          onComplete: _game.completeLevelNineFinalTest,
                        ),
                    'levelTenFinalTest': (context, game) =>
                        LevelTenFinalTestScreen(
                          onExit: _game.leaveLevelTenFinalTest,
                          onComplete: _game.completeLevelTenFinalTest,
                        ),
                    'puzzle': (context, game) {
                      final buildingPuzzle = _game.activeBuildingPuzzleData;
                      if (buildingPuzzle != null) {
                        final puzzleId = _game.activePuzzleId;
                        return PuzzleScreen<LevelTaskProgress>(
                          data: buildingPuzzle,
                          progress: _game.buildingTaskProgress(puzzleId),
                          onProgressChanged: (progress) => _game
                              .saveBuildingTaskProgress(puzzleId, progress),
                          onDone: _game.closePuzzle,
                          onPause: _togglePauseMenu,
                        );
                      }
                      return _game.activePuzzleId == l3T6Puzzle.id
                          ? PuzzleScreen<L3T6Progress>(
                              data: l3T6Puzzle,
                              progress: _game.levelThreeClinicTask6Progress,
                              onProgressChanged:
                                  _game.saveLevelThreeClinicTask6Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l3T5Puzzle.id
                          ? PuzzleScreen<L3T5Progress>(
                              data: l3T5Puzzle,
                              progress: _game.levelThreeClinicTask5Progress,
                              onProgressChanged:
                                  _game.saveLevelThreeClinicTask5Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l3T4Puzzle.id
                          ? PuzzleScreen<L3T4Progress>(
                              data: l3T4Puzzle,
                              progress: _game.levelThreeClinicTask4Progress,
                              onProgressChanged:
                                  _game.saveLevelThreeClinicTask4Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l3T3Puzzle.id
                          ? PuzzleScreen<L3T3Progress>(
                              data: l3T3Puzzle,
                              progress: _game.levelThreeClinicTask3Progress,
                              onProgressChanged:
                                  _game.saveLevelThreeClinicTask3Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l3T2Puzzle.id
                          ? PuzzleScreen<L3T2Progress>(
                              data: l3T2Puzzle,
                              progress: _game.levelThreeClinicTask2Progress,
                              onProgressChanged:
                                  _game.saveLevelThreeClinicTask2Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l3T1Puzzle.id
                          ? PuzzleScreen<L3T1Progress>(
                              data: l3T1Puzzle,
                              progress: _game.levelThreeClinicProgress,
                              onProgressChanged:
                                  _game.saveLevelThreeClinicProgress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l4T5Puzzle.id
                          ? PuzzleScreen<L4T5Progress>(
                              data: l4T5Puzzle,
                              progress: _game.levelFourGradesTask5Progress,
                              onProgressChanged:
                                  _game.saveLevelFourGradesTask5Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l4T4Puzzle.id
                          ? PuzzleScreen<L4T4Progress>(
                              data: l4T4Puzzle,
                              progress: _game.levelFourGradesTask4Progress,
                              onProgressChanged:
                                  _game.saveLevelFourGradesTask4Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l4T3Puzzle.id
                          ? PuzzleScreen<L4T3Progress>(
                              data: l4T3Puzzle,
                              progress: _game.levelFourGradesTask3Progress,
                              onProgressChanged:
                                  _game.saveLevelFourGradesTask3Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l4T2Puzzle.id
                          ? PuzzleScreen<L4T2Progress>(
                              data: l4T2Puzzle,
                              progress: _game.levelFourGradesTask2Progress,
                              onProgressChanged:
                                  _game.saveLevelFourGradesTask2Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l4T1Puzzle.id
                          ? PuzzleScreen<L4T1Progress>(
                              data: l4T1Puzzle,
                              progress: _game.levelFourGradesTask1Progress,
                              onProgressChanged:
                                  _game.saveLevelFourGradesTask1Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l2T5Puzzle.id
                          ? PuzzleScreen<L2T5Progress>(
                              data: l2T5Puzzle,
                              progress: _game.levelTwoAttendanceTask5Progress,
                              onProgressChanged:
                                  _game.saveLevelTwoAttendanceTask5Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l2T4Puzzle.id
                          ? PuzzleScreen<L2T4Progress>(
                              data: l2T4Puzzle,
                              progress: _game.levelTwoAttendanceTask4Progress,
                              onProgressChanged:
                                  _game.saveLevelTwoAttendanceTask4Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l2T3Puzzle.id
                          ? PuzzleScreen<L2T3Progress>(
                              data: l2T3Puzzle,
                              progress: _game.levelTwoAttendanceTask3Progress,
                              onProgressChanged:
                                  _game.saveLevelTwoAttendanceTask3Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l2T2Puzzle.id
                          ? PuzzleScreen<L2T2Progress>(
                              data: l2T2Puzzle,
                              progress: _game.levelTwoAttendanceTask2Progress,
                              onProgressChanged:
                                  _game.saveLevelTwoAttendanceTask2Progress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l2T1Puzzle.id
                          ? PuzzleScreen<L2T1Progress>(
                              data: l2T1Puzzle,
                              progress: _game.levelTwoAttendanceProgress,
                              onProgressChanged:
                                  _game.saveLevelTwoAttendanceProgress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l1T5Puzzle.id
                          ? PuzzleScreen<L1T5Progress>(
                              data: l1T5Puzzle,
                              progress: _game.levelFiveProgress,
                              onProgressChanged: _game.saveLevelFiveProgress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l1T4Puzzle.id
                          ? PuzzleScreen<L1T4Progress>(
                              data: l1T4Puzzle,
                              progress: _game.levelFourProgress,
                              onProgressChanged: _game.saveLevelFourProgress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l1T3Puzzle.id
                          ? PuzzleScreen<L1T3Progress>(
                              data: l1T3Puzzle,
                              progress: _game.levelThreeProgress,
                              onProgressChanged: _game.saveLevelThreeProgress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : _game.activePuzzleId == l1T2Puzzle.id
                          ? PuzzleScreen<L1T2Progress>(
                              data: l1T2Puzzle,
                              progress: _game.levelTwoProgress,
                              onProgressChanged: _game.saveLevelTwoProgress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            )
                          : PuzzleScreen<L1T1Progress>(
                              data: l1T1Puzzle,
                              progress: _game.levelOneProgress,
                              onProgressChanged: _game.saveLevelOneProgress,
                              onDone: _game.closePuzzle,
                              onPause: _togglePauseMenu,
                            );
                    },
                    'computer': (context, game) => ComputerScreen(
                      onLeave: () {
                        _game.hideOverlay('computer');
                        if (!_game.uiOpen.value) {
                          _game.resumeEngine();
                        }
                      },
                      onStart: () {
                        // TODO: Show tutorial-complete messaging or a
                        // "REVIEW TUTORIAL" label here.
                        _game.hideOverlay('computer');
                        _game.showOverlay('trail');
                      },
                    ),
                    'trail': (context, game) =>
                        ValueListenableBuilder<Set<int>>(
                          valueListenable: _game.completedLessons,
                          builder: (context, completed, child) => TrailScreen(
                            completed: completed,
                            onSkip: _game.openTutorialSkipConfirmation,
                            onPause: _togglePauseMenu,
                            onOpenLesson: (number) {
                              _game.currentLesson.value = number;
                              _game.hideOverlay('trail');
                              _game.showOverlay('lesson');
                            },
                            onClose: () {
                              _game.hideOverlay('trail');
                              _game.showOverlay('computer');
                            },
                          ),
                        ),
                    'exitBlocked': (context, game) => ExitBlockedPopup(
                      completedCount: _game.completedLessons.value.length,
                      onClose: () {
                        _game.hideOverlay('exitBlocked');
                        if (!_game.uiOpen.value) {
                          _game.resumeEngine();
                        }
                      },
                    ),
                    'test': (context, game) => ValueListenableBuilder<int>(
                      valueListenable: _game.currentLesson,
                      builder: (context, number, child) {
                        final lesson = lessonByNumber(number);
                        if (lesson == null) {
                          throw StateError(
                            'No tutorial lesson with number $number',
                          );
                        }
                        return TestScreen(
                          lesson: lesson,
                          onExit: () {
                            _game.hideOverlay('test');
                            _game.showOverlay('lesson');
                          },
                          onPassed: (score) {
                            _game.completeLessonTest(
                              lessonNumber: lesson.number,
                              score: score,
                            );
                          },
                          onPause: _togglePauseMenu,
                        );
                      },
                    ),
                    'lesson': (context, game) => ValueListenableBuilder<int>(
                      valueListenable: _game.currentLesson,
                      builder: (context, number, child) {
                        void onBack() {
                          _game.hideOverlay('lesson');
                          _game.showOverlay('trail');
                        }

                        final lesson = lessonByNumber(number);
                        if (lesson == null) {
                          throw StateError(
                            'No tutorial lesson with number $number',
                          );
                        }
                        return LessonScreen(
                          lesson: lesson,
                          onBack: onBack,
                          onTakeTest: () {
                            _game.hideOverlay('lesson');
                            _game.showOverlay('test');
                          },
                        );
                      },
                    ),
                  }),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _game.uiOpen,
                    _game.pauseMenuOpen,
                  ]),
                  builder: (context, child) {
                    final hudHidden =
                        _game.uiOpen.value ||
                        _game.pauseMenuOpen.value ||
                        (_game.isPuzzleOverlayActive &&
                            !widget.showHudDuringPuzzle) ||
                        (_game.isMapTransitionActive &&
                            !widget.showHudDuringVideo);
                    return Offstage(offstage: hudHidden, child: child);
                  },
                  child: GameHud(
                    playerName: widget.playerName,
                    level: _game.hudLevel,
                    entries: _game.taskGuideEntries,
                    objective: _game.objectiveHint,
                    score: _game.totalPoints,
                    scoreReady: _game.scoreReady,
                    avatarImages: _game.avatarImages,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                bottom: 0,
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _game.inputLocked,
                    _game.uiOpen,
                  ]),
                  builder: (context, child) {
                    final locked = _game.controlsLocked;
                    final uiOpen = _game.uiOpen.value;
                    return Offstage(
                      offstage: uiOpen,
                      child: IgnorePointer(
                        ignoring: locked || uiOpen,
                        child: AnimatedOpacity(
                          opacity: locked ? 0 : 1,
                          duration: const Duration(milliseconds: kHudFadeMs),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 0, 18),
                      child: MovementDpad(
                        key: _joystickKey,
                        onChanged: (direction) =>
                            _game.setMovementDirection(switch (direction) {
                              DpadDirection.up => Vector2(0, -1),
                              DpadDirection.down => Vector2(0, 1),
                              DpadDirection.left => Vector2(-1, 0),
                              DpadDirection.right => Vector2(1, 0),
                              null => Vector2.zero(),
                            }),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _game.nearZone,
                    _game.uiOpen,
                    _game.inputLocked,
                    _game.lockedDoorMessage,
                  ]),
                  builder: (context, child) {
                    final zone = _game.nearZone.value;
                    final message = _game.lockedDoorMessage.value;
                    final locked = _game.controlsLocked;
                    final uiOpen = _game.uiOpen.value;
                    final label = switch (zone) {
                      MapObjectIds.miaNpc ||
                      MapObjectIds.clinicNpc ||
                      MapObjectIds.schoolTeacherCharacter ||
                      MapObjectIds.schoolTeacherLevel4Character => 'TALK',
                      MapObjectIds.door1 ||
                      MapObjectIds.playerDoor ||
                      MapObjectIds.door2 ||
                      MapObjectIds.door3 ||
                      MapObjectIds.door4 ||
                      MapObjectIds.schoolDoor ||
                      MapObjectIds.libraryDoor ||
                      MapObjectIds.clinicDoor ||
                      MapObjectIds.waterStationDoor ||
                      MapObjectIds.airportRoad ||
                      MapObjectIds.hotelDoor ||
                      MapObjectIds.busStationDoor ||
                      MapObjectIds.airportTerminalDoor => 'ENTER',
                      MapObjectIds.endingDoor => 'BOARD',
                      MapObjectIds.libraryExit ||
                      MapObjectIds.tutorialExit ||
                      MapObjectIds.miaExit ||
                      MapObjectIds.interiorExit ||
                      MapObjectIds.airportTownRoad => 'EXIT',
                      final String id
                          when id.startsWith(townsfolkObjectPrefix) =>
                        'TALK',
                      _ => 'USE',
                    };
                    return Offstage(
                      offstage: uiOpen,
                      child: IgnorePointer(
                        ignoring: locked || uiOpen,
                        child: AnimatedOpacity(
                          opacity: locked ? 0 : 1,
                          duration: const Duration(milliseconds: kHudFadeMs),
                          child: SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 0, 20, 18),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (message != null) ...[
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 220,
                                      ),
                                      child: HudPanel(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 7,
                                        ),
                                        child: Text(
                                          message,
                                          textAlign: TextAlign.right,
                                          style: hudBody(10, HudColors.text),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (showKeyboardHint)
                                        const Padding(
                                          padding: EdgeInsets.only(
                                            right: 14,
                                            bottom: 8,
                                          ),
                                          child: _WASDHint(),
                                        ),
                                      HudUseButton(
                                        key: const ValueKey('hud-use-button'),
                                        label: label,
                                        onPressed: zone == null
                                            ? null
                                            : () => _game.interact(zone),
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
                  },
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _game.uiOpen,
                    _game.pauseMenuOpen,
                  ]),
                  builder: (context, child) => Offstage(
                    offstage:
                        !_taskGuideIsOpen ||
                        _game.uiOpen.value ||
                        _game.pauseMenuOpen.value ||
                        _showBlackCover,
                    child: child,
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          key: const ValueKey('quest-journal-scrim'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _taskGuideIsOpen = false),
                          child: const ColoredBox(color: HudColors.dim),
                        ),
                      ),
                      Positioned.fill(
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 84, 16),
                            child: Align(
                              alignment: Alignment.topRight,
                              child: SizedBox(
                                width: 246,
                                child:
                                    ValueListenableBuilder<
                                      List<TaskGuideEntry>
                                    >(
                                      valueListenable: _game.taskGuideEntries,
                                      builder: (context, entries, child) =>
                                          TaskGuidePanel(
                                            entries: entries,
                                            controlsHint: showKeyboardHint
                                                ? 'Move with WASD. Press E or tap USE near characters, doors and computers.'
                                                : 'Move with the D-pad. Tap USE when you are near someone, a door or a computer.',
                                            onClose: () => setState(
                                              () => _taskGuideIsOpen = false,
                                            ),
                                          ),
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 16, 16, 0),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _game.uiOpen,
                        _game.pauseMenuOpen,
                        _game.mapTransitionReady,
                        _game.taskGuideEntries,
                        _game.currentMap,
                      ]),
                      builder: (context, child) {
                        final activeTasks = _game.taskGuideEntries.value
                            .where(
                              (entry) => entry.status == TaskGuideStatus.active,
                            )
                            .length;
                        return Offstage(
                          offstage:
                              _game.uiOpen.value ||
                              _game.pauseMenuOpen.value ||
                              _showBlackCover,
                          child: IgnorePointer(
                            ignoring:
                                _showBlackCover ||
                                _game.isDoorTransitionActive ||
                                (_game.isMapTransitionActive &&
                                    !_game.mapTransitionReady.value),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Out of the way while the task guide is
                                // open; back when it closes.
                                if (_game.currentMap.value == MapNames.town &&
                                    _minimap != null &&
                                    !_taskGuideIsOpen)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: _minimapHidden
                                        ? _minimapShowButton()
                                        : _minimapWithHideButton(),
                                  ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    HudIconButton(
                                      tooltip: GameHudStrings.menuTooltip,
                                      label: 'MENU',
                                      icon: Icons.menu,
                                      onPressed: _togglePauseMenu,
                                    ),
                                    const SizedBox(height: 12),
                                    HudIconButton(
                                      tooltip: _taskGuideIsOpen
                                          ? 'Hide task guide'
                                          : 'Show task guide',
                                      label: 'TASKS',
                                      icon: Icons.assignment_turned_in_outlined,
                                      iconColor: HudColors.yellowIcon,
                                      badge: activeTasks,
                                      active: _taskGuideIsOpen,
                                      onPressed: () => setState(
                                        () => _taskGuideIsOpen =
                                            !_taskGuideIsOpen,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (_townMap case final townMap?)
                Positioned.fill(
                  child: TownMapPanel(
                    snapshot: townMap,
                    playerName: widget.playerName,
                    onClose: _closeTownMap,
                  ),
                ),
              if (_showBlackCover)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _roomFadeCurve,
                      builder: (context, child) =>
                          Opacity(opacity: _roomFadeCurve.value, child: child),
                      child: const ColoredBox(color: Colors.black),
                    ),
                  ),
                ),
              if (_pauseMenuIsOpen)
                Positioned.fill(
                  child: GamePauseMenu(
                    onContinue: _closePauseMenu,
                    onSettings: _showSettings,
                    onBackToLobby: _leaveGame,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static final _movementKeys = {
    LogicalKeyboardKey.keyW,
    LogicalKeyboardKey.keyA,
    LogicalKeyboardKey.keyS,
    LogicalKeyboardKey.keyD,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (_townMap != null) {
      if (event is KeyDownEvent &&
          (event.logicalKey == LogicalKeyboardKey.escape ||
              event.logicalKey == LogicalKeyboardKey.keyM)) {
        _closeTownMap();
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyM && event is KeyDownEvent) {
      if (!_game.controlsLocked) _openTownMap();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape &&
        event is KeyDownEvent) {
      _togglePauseMenu();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyE && event is KeyDownEvent) {
      if (_game.controlsLocked) {
        return KeyEventResult.handled;
      }
      final zone = _game.nearZone.value;
      if (zone != null) {
        _game.interact(zone);
      }
      return KeyEventResult.handled;
    }

    final key = event.logicalKey;
    if (!_movementKeys.contains(key)) return KeyEventResult.ignored;
    if (_game.controlsLocked) {
      _pressedKeys.clear();
      _game.setMovementDirection(Vector2.zero());
      return KeyEventResult.handled;
    }

    if (event is KeyUpEvent) {
      _pressedKeys.remove(key);
    } else if (event is KeyDownEvent || event is KeyRepeatEvent) {
      _pressedKeys.add(key);
    } else {
      return KeyEventResult.ignored;
    }

    _updateKeyboardMovement();
    return KeyEventResult.handled;
  }

  void _updateKeyboardMovement() {
    if (_game.controlsLocked) {
      _pressedKeys.clear();
      _game.setMovementDirection(Vector2.zero());
      return;
    }
    final direction = Vector2(
      (_pressedKeys.contains(LogicalKeyboardKey.keyD) ||
                  _pressedKeys.contains(LogicalKeyboardKey.arrowRight)
              ? 1
              : 0) -
          (_pressedKeys.contains(LogicalKeyboardKey.keyA) ||
                  _pressedKeys.contains(LogicalKeyboardKey.arrowLeft)
              ? 1
              : 0),
      (_pressedKeys.contains(LogicalKeyboardKey.keyS) ||
                  _pressedKeys.contains(LogicalKeyboardKey.arrowDown)
              ? 1
              : 0) -
          (_pressedKeys.contains(LogicalKeyboardKey.keyW) ||
                  _pressedKeys.contains(LogicalKeyboardKey.arrowUp)
              ? 1
              : 0),
    );
    _game.setMovementDirection(direction);
  }
}

class _WASDHint extends StatelessWidget {
  const _WASDHint();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xDD0D0620),
        border: Border.all(color: const Color(0xFF8F6BFF), width: 2),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'WASD',
              style: TextStyle(
                color: Color(0xFFFFC933),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _KeyCap('W'),
                SizedBox(width: 3),
                _KeyCap('A'),
                SizedBox(width: 3),
                _KeyCap('S'),
                SizedBox(width: 3),
                _KeyCap('D'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF2A1668),
        border: Border.all(color: const Color(0xFF8F6BFF)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class RoomGame extends FlameGame with HasCollisionDetection {
  RoomGame({
    this.initialOutfit = PlayerOutfit.male,
    this.initialLook = const PlayerLook(),
    this.onExitTown,
    this.exitTransition,
    this.startAtTown = false,
    this.freeWalk = false,
    this.gameState,
    this.onPuzzleRequested,
    this.onDialogueRequested,
    this.townsfolkEnabled = true,
    math.Random? townsfolkRandom,
    this.enforceLevelOrder = true,
  }) : _townsfolkRandom = townsfolkRandom ?? math.Random() {
    debugMode = false;
  }

  /// Levels are played in order: a place's door stays locked until every
  /// level before it is finished.
  final bool enforceLevelOrder;

  /// Whether level [number] (1-10) is finished.
  bool isLevelDone(int number) => switch (number) {
    1 => _levelFiveProgress.completed,
    2 => _levelTwoAttendanceTask5Progress.testCompleted,
    3 => _levelThreeClinicTask6Progress.testCompleted,
    4 => _levelFourGradesTask5Progress.testCompleted,
    5 || 6 || 7 || 8 || 9 || 10 =>
      _buildingTaskProgress[_buildingLevel(number).tasks.last.puzzle.id]
              ?.testCompleted ??
          false,
    _ => false,
  };

  /// The level the player is on: the first one not finished yet.
  int get storyLevelNumber {
    for (final level in storyLevels) {
      if (!level.available || !isLevelDone(level.number)) return level.number;
    }
    return storyLevels.last.number;
  }

  /// The message for a locked story door, or null when it can be used.
  String? _lockedStoryDoor(String objectId) {
    if (!enforceLevelOrder || freeWalk) return null;
    if (_activeMapName != MapNames.town && _activeMapName != MapNames.airport) {
      return null;
    }
    final doorLevel = storyDoorLevels[objectId];
    final current = storyLevelNumber;
    if (doorLevel == null || doorLevel <= current) return null;
    return lockedStoryDoorMessage(doorLevel: doorLevel, current: current);
  }

  /// Music and sound effects. Silent unless a backend is attached (the app
  /// attaches one in `main()`).
  GameAudio get audio => GameAudio.instance;

  /// Play time, distance walked, doors, talks and the finished game.
  late final JourneyTracker journey = JourneyTracker(
    load: () async => await gameState?.loadJourney() ?? PlayerJourney.initial,
    save: (journey) async => gameState?.saveJourney(journey),
  );

  /// The music for [mapName]: the town theme outdoors, a calmer one inside.
  static MusicTrack musicForMap(String mapName) =>
      townCameraMaps.contains(mapName) ? MusicTrack.town : MusicTrack.indoor;

  /// Overlays where the player solves code (puzzle music plays).
  static bool isCodingOverlay(String name) =>
      name == 'puzzle' ||
      name == 'trail' ||
      name == 'lesson' ||
      name == 'test' ||
      name.endsWith('FinalTest');

  /// Pixels walked between two footstep sounds.
  static const stepLength = 18.0;
  final Vector2 _lastPlayerPosition = Vector2.zero();
  bool _hasLastPlayerPosition = false;
  double _distanceSinceStep = 0;

  void _trackWalking() {
    final player = _player;
    if (player == null || paused) {
      _hasLastPlayerPosition = false;
      return;
    }
    if (_hasLastPlayerPosition) {
      final moved = player.position.distanceTo(_lastPlayerPosition);
      // A jump of more than two tiles is a teleport (door, spawn), not a walk.
      if (moved > 0.01 && moved < _tileSize * 2) {
        journey.walked(moved / _tileSize);
        _distanceSinceStep += moved;
        if (_distanceSinceStep >= stepLength) {
          _distanceSinceStep = 0;
          audio.play(Sfx.step);
        }
      }
    }
    _lastPlayerPosition.setFrom(player.position);
    _hasLastPlayerPosition = true;
  }

  void _overlayOpened(String name) {
    if (isCodingOverlay(name)) {
      audio.play(Sfx.open);
      audio.music(MusicTrack.puzzle);
      if (name == 'puzzle') journey.openedPuzzle();
    }
    switch (name) {
      case 'miaDialogue':
        audio.play(Sfx.npc);
        journey.talked();
      case 'doorTransition':
        audio.play(Sfx.door);
        journey.enteredDoor();
      case 'mapTransition':
      case 'endingCutscene':
        audio.suspend(name);
      case 'exitBlocked':
        audio.play(Sfx.bump);
    }
  }

  void _overlayClosed(String name) {
    if (name == 'mapTransition' || name == 'endingCutscene') {
      audio.resume(name);
    }
    if (isCodingOverlay(name) &&
        !_activeUiOverlays.any(isCodingOverlay) &&
        _activeMapName.isNotEmpty) {
      audio.music(musicForMap(_activeMapName));
    }
  }

  /// Whether people walk around the town.
  final bool townsfolkEnabled;
  final math.Random _townsfolkRandom;
  TownCrowd? _townCrowd;
  String? _talkingTownspersonId;

  /// The people walking around town, while the town is loaded.
  TownCrowd? get townCrowd => _townCrowd;

  static const _imageDirectory = 'assets/maps/';
  static const _tileSize = 32.0;
  static const _doorExitGap = 8.0;
  static const _edgeTriggerDepth = 4.0;
  static const _roomCameraFitPadding = 1.1;
  static const _homeMapName = MapNames.tutorialRoom;
  static const _taskRoomMapName = MapNames.miaRoom;
  static const _schoolMapName = MapNames.schoolInterior;
  static const _legacyLayeredHomeMapName = 'player_home';
  static const _schoolTeacherSpritePath =
      'assets/maps/tilesets/su1 Student male 13.png';
  static const _schoolTeacherLevel4SpritePath =
      'assets/maps/tilesets/Teacher fmale 04.png';
  static const _clinicDoctorSpritePath = 'assets/maps/tilesets/Male 04-2.png';
  // Resolve the current TMX's old source paths to the bundled tileset copies.
  static const _roomTilesetSourceAliases = <String, String>{
    '[Base]BaseChip_pipo.tsx': 'tilesets/base_chip.tsx',
    'tilesets/Female 06-2.tsx': 'tilesets/task_room_female.tsx',
    '../../../OfficeComputer_Carpet_pipo_style.tsx':
        'tilesets/task_room_office.tsx',
    'Teacher fmale 04.tsx': 'tilesets/Teacher fmale 04.tsx',
  };
  // The same picture under two names. A map drawn with both would pack it
  // twice, which does not fit in one atlas (and the map would not open).
  static const _sharedTilesetSourceAliases = <String, String>{
    '[Base]BaseChip_pipo.tsx': 'tilesets/base_chip.tsx',
  };
  static const _townTilesetSourceAliases = <String, String>{
    'town_tileset (1).tsx': 'tilesets/town_tileset_1.tsx',
  };
  static const _miaSpritePath = 'assets/maps/tilesets/Female 02-1.png';
  /// The largest texture every phone can hold. Many cheaper phones' GPUs
  /// stop at 4096 x 4096: a bigger map atlas would show black or not load.
  /// Tileset pictures taller than this are rearranged by
  /// tool/maps/reshape_tall_tilesets.py so every atlas fits.
  static const double maxAtlasSize = 4096;
  static const townCameraTilesWide = 15;
  static const townCameraTilesHigh = 10;
  static const _baseLayerNames = {'floor', 'Tile Layer 2', 'design', 'wall'};
  final PlayerOutfit initialOutfit;

  /// The skin, hair and outfit chosen for the character.
  final PlayerLook initialLook;
  final VoidCallback? onExitTown;
  final MapTransitionConfig? exitTransition;
  final bool startAtTown;

  /// Walking around after the game is finished: every door is open, people
  /// chat, and there are no tasks, tests or markers.
  final bool freeWalk;
  final GameState? gameState;
  final void Function(String puzzleId)? onPuzzleRequested;
  final void Function(String dialogueId)? onDialogueRequested;
  final ValueNotifier<String?> nearZone = ValueNotifier<String?>(null);
  final ValueNotifier<Offset?> interactionButtonPosition =
      ValueNotifier<Offset?>(null);
  final ValueNotifier<String?> lockedDoorMessage = ValueNotifier<String?>(null);
  final ValueNotifier<bool> uiOpen = ValueNotifier<bool>(false);
  final ValueNotifier<bool> inputLocked = ValueNotifier<bool>(false);
  final ValueNotifier<bool> introSequenceStarted = ValueNotifier<bool>(false);
  final ValueNotifier<intro_data.IntroDialogueChoiceStep?>
  activeTutorialChoice = ValueNotifier<intro_data.IntroDialogueChoiceStep?>(
    null,
  );
  final ValueNotifier<int> currentLesson = ValueNotifier<int>(1);
  final ValueNotifier<Set<int>> completedLessons = ValueNotifier<Set<int>>(
    <int>{},
  );
  final ValueNotifier<Map<int, int>> lessonTestScores =
      ValueNotifier<Map<int, int>>(<int, int>{});

  /// The player's points (PointsRules), shown by the star in the HUD.
  final ValueNotifier<int> totalPoints = ValueNotifier<int>(0);
  bool _watchingPoints = false;
  bool _countingPoints = false;
  bool _pointsOutdated = false;

  /// Works the points out again when this game saves progress.
  void _watchPoints() {
    final state = gameState;
    if (state == null || _watchingPoints) return;
    _watchingPoints = true;
    state.saves.addListener(_pointsChanged);
  }

  void _pointsChanged() => async.unawaited(refreshPoints());

  /// Counts the points again from the saved progress. Saves made while
  /// counting are covered by one more count, not one count each.
  Future<void> refreshPoints() async {
    final state = gameState;
    if (state == null) return;
    if (_countingPoints) {
      _pointsOutdated = true;
      return;
    }
    _countingPoints = true;
    try {
      do {
        _pointsOutdated = false;
        final points = await state.points();
        if (!_disposedPoints) totalPoints.value = points;
      } while (_pointsOutdated && !_disposedPoints);
    } on Object catch (error) {
      debugPrint('Could not count points: $error');
    } finally {
      _countingPoints = false;
    }
  }

  bool _disposedPoints = false;
  final ValueNotifier<bool> scoreReady = ValueNotifier<bool>(false);
  final ValueNotifier<List<ui.Image>?> avatarImages =
      ValueNotifier<List<ui.Image>?>(null);
  final ValueNotifier<bool> pauseMenuOpen = ValueNotifier<bool>(false);
  final ValueNotifier<bool> mapTransitionReady = ValueNotifier<bool>(false);
  final Set<String> _activeUiOverlays = <String>{};
  final Set<InteractZone> _activeInteractionZones = <InteractZone>{};
  InteractZone? _activeInteractionZone;
  final Vector2 _movementDirection = Vector2.zero();
  final Images _mapImages = Images(prefix: _imageDirectory);
  final Images _spriteImages = Images(prefix: 'assets/sprites/');
  List<Rect> _collisionBounds = const [];
  Vector2 _mapSize = Vector2.zero();
  Vector2 _viewportSize = Vector2.zero();

  /// How much of the map is on screen, in map pixels (for the minimap).
  Size get visibleWorldSize {
    final zoom = camera.viewfinder.zoom;
    if (_viewportSize.x <= 0 || zoom <= 0) return Size.zero;
    return Size(_viewportSize.x / zoom, _viewportSize.y / zoom);
  }

  List<Component> _mapComponents = [];
  MapTransitionConfig? _activeTransition;
  Future<void>? _destinationLoadFuture;
  Future<void>? _doorDestinationLoadFuture;
  String? _doorDestinationName;
  Offset? _doorDestinationSpawnPoint;
  String? _doorDestinationSpawnObjectName;
  String? _doorDestinationSpawnDoorName;
  Map<String, Offset> _townDoorSpawnPoints = const {};
  String _activeMapName = '';
  bool _transitionStarted = false;
  bool introShown = false;
  bool _showIntroOnStart = false;
  bool _showTutorialChoiceOnStart = false;
  bool _initialLoadReady = false;
  bool _isTownMap = false;

  /// Outdoor maps (and the school) where the camera follows the player as
  /// closely as on the town map.
  static const townCameraMaps = {
    MapNames.town,
    MapNames.schoolInterior,
    MapNames.airport,
  };
  bool _usesTownCamera = false;
  bool _isCloseCameraMap = false;

  /// Small indoor maps where the camera follows the player a little closer
  /// instead of showing the whole room.
  static const _closeCameraMaps = {
    MapNames.clinic,
    MapNames.library,
    MapNames.store,
    MapNames.hotel,
    MapNames.waterStation,
    MapNames.busStation,
    MapNames.airportTerminal,
  };

  /// How much closer than "whole room on screen" those maps are shown, at
  /// the least.
  static const closeCameraZoom = 1.4;

  /// Indoors the camera stays near the player: about this many tiles of the
  /// room fit on the screen from top to bottom.
  static const closeCameraTilesHigh = 8;

  /// The zoom for an indoor map that follows the player.
  static double closeCameraZoomFor({
    required Vector2 viewportSize,
    required Vector2 mapSize,
    double tileSize = 32,
  }) {
    final roomZoom = math.min(
      viewportSize.x / (mapSize.x * _roomCameraFitPadding),
      viewportSize.y / (mapSize.y * _roomCameraFitPadding),
    );
    return math.max(
      roomZoom * closeCameraZoom,
      viewportSize.y / (closeCameraTilesHigh * tileSize),
    );
  }

  bool _isSchoolMap = false;
  bool _isClinicMap = false;
  bool _isTaskRoom = false;
  bool _isShowingFinalTestIntro = false;
  bool _isShowingFinaleClosingDialogue = false;
  bool _isShowingL2FinalTestIntro = false;
  bool _isShowingL2FinaleClosingDialogue = false;
  bool _isShowingL3FinalTestIntro = false;
  bool _isShowingL3FinaleClosingDialogue = false;
  bool _isShowingL4FinalTestIntro = false;
  bool _isShowingL4FinaleClosingDialogue = false;
  bool _isShowingBuildingFinalTestIntro = false;
  bool _isShowingBuildingFinaleClosingDialogue = false;
  int? _activeBuildingDialogueLevel;
  int? _activeBuildingDialogueTask;
  int? _activeClinicDialogueTask;
  int? _activeAttendanceDialogueTask;
  int? _activeGradeDialogueTask;
  bool _l1FinaleStarted = false;
  FacingCharacter? _miaCharacter;
  FacingCharacter? _schoolTeacherCharacter;
  FacingCharacter? _clinicDoctorCharacter;
  TiledMap? _loadedTiledMap;
  List<DialogueLine>? _activeDialogue;
  GameFlowProgress _flowProgress = GameFlowProgress.initial;
  L1T1Progress _levelOneProgress = L1T1Progress.initial;
  L1T2Progress _levelTwoProgress = L1T2Progress.initial;
  L1T3Progress _levelThreeProgress = L1T3Progress.initial;
  L1T4Progress _levelFourProgress = L1T4Progress.initial;
  L1T5Progress _levelFiveProgress = L1T5Progress.initial;
  L2T1Progress _levelTwoAttendanceProgress = L2T1Progress.initial;
  L2T2Progress _levelTwoAttendanceTask2Progress = L2T2Progress.initial;
  L2T3Progress _levelTwoAttendanceTask3Progress = L2T3Progress.initial;
  L2T4Progress _levelTwoAttendanceTask4Progress = L2T4Progress.initial;
  L2T5Progress _levelTwoAttendanceTask5Progress = L2T5Progress.initial;
  L3T1Progress _levelThreeClinicProgress = L3T1Progress.initial;
  L3T2Progress _levelThreeClinicTask2Progress = L3T2Progress.initial;
  L3T3Progress _levelThreeClinicTask3Progress = L3T3Progress.initial;
  L3T4Progress _levelThreeClinicTask4Progress = L3T4Progress.initial;
  L3T5Progress _levelThreeClinicTask5Progress = L3T5Progress.initial;
  L3T6Progress _levelThreeClinicTask6Progress = L3T6Progress.initial;
  L4T1Progress _levelFourGradesTask1Progress = L4T1Progress.initial;
  L4T2Progress _levelFourGradesTask2Progress = L4T2Progress.initial;
  L4T3Progress _levelFourGradesTask3Progress = L4T3Progress.initial;
  L4T4Progress _levelFourGradesTask4Progress = L4T4Progress.initial;
  L4T5Progress _levelFourGradesTask5Progress = L4T5Progress.initial;
  final Map<String, LevelTaskProgress> _buildingTaskProgress = {
    for (final level in buildingLevels)
      for (final task in level.tasks) task.puzzle.id: LevelTaskProgress.initial,
  };
  String _activePuzzleId = l1T1Puzzle.id;
  Future<void> _pendingFlowSave = Future<void>.value();
  Player? _player;

  Player get player {
    final value = _player;
    if (value == null) throw StateError('The room player is not loaded yet.');
    return value;
  }

  Vector2 get movementDirection => _movementDirection.clone();

  List<Rect> get collisionBounds => List.unmodifiable(_collisionBounds);

  bool get canExit =>
      _flowProgress.tutorialCompleted ||
      completedLessons.value.length >= kLessonsRequiredToExit;

  bool get isIntroActive => _activeUiOverlays.contains('intro');

  bool get isMapTransitionActive => _activeUiOverlays.contains('mapTransition');

  bool get isPuzzleOverlayActive => _activeUiOverlays.contains('puzzle');

  bool get isDoorTransitionActive =>
      _activeUiOverlays.contains('doorTransition');

  bool get controlsLocked => inputLocked.value || uiOpen.value;

  bool get isTaskOverlayActive => _activeUiOverlays.any(
    const {
      'intro',
      'tutorialChoice',
      'doorTransition',
      'miaDialogue',
      'puzzle',
      'levelOneFinalTest',
      'levelTwoFinalTest',
      'levelThreeFinalTest',
      'levelFourFinalTest',
      'levelFiveFinalTest',
      'levelSixFinalTest',
      'levelSevenFinalTest',
      'levelEightFinalTest',
      'levelNineFinalTest',
      'levelTenFinalTest',
    }.contains,
  );

  MapTransitionConfig? get activeTransition => _activeTransition;

  L1T1Progress get levelOneProgress => _levelOneProgress;

  L1T2Progress get levelTwoProgress => _levelTwoProgress;

  L1T3Progress get levelThreeProgress => _levelThreeProgress;

  L1T4Progress get levelFourProgress => _levelFourProgress;

  L1T5Progress get levelFiveProgress => _levelFiveProgress;

  L2T1Progress get levelTwoAttendanceProgress => _levelTwoAttendanceProgress;

  L2T2Progress get levelTwoAttendanceTask2Progress =>
      _levelTwoAttendanceTask2Progress;

  L2T3Progress get levelTwoAttendanceTask3Progress =>
      _levelTwoAttendanceTask3Progress;

  L2T4Progress get levelTwoAttendanceTask4Progress =>
      _levelTwoAttendanceTask4Progress;

  L2T5Progress get levelTwoAttendanceTask5Progress =>
      _levelTwoAttendanceTask5Progress;

  L3T1Progress get levelThreeClinicProgress => _levelThreeClinicProgress;

  L3T2Progress get levelThreeClinicTask2Progress =>
      _levelThreeClinicTask2Progress;

  L3T3Progress get levelThreeClinicTask3Progress =>
      _levelThreeClinicTask3Progress;

  L3T4Progress get levelThreeClinicTask4Progress =>
      _levelThreeClinicTask4Progress;

  L3T5Progress get levelThreeClinicTask5Progress =>
      _levelThreeClinicTask5Progress;

  L3T6Progress get levelThreeClinicTask6Progress =>
      _levelThreeClinicTask6Progress;

  L4T1Progress get levelFourGradesTask1Progress =>
      _levelFourGradesTask1Progress;

  L4T2Progress get levelFourGradesTask2Progress =>
      _levelFourGradesTask2Progress;

  L4T3Progress get levelFourGradesTask3Progress =>
      _levelFourGradesTask3Progress;

  L4T4Progress get levelFourGradesTask4Progress =>
      _levelFourGradesTask4Progress;

  L4T5Progress get levelFourGradesTask5Progress =>
      _levelFourGradesTask5Progress;

  String get activePuzzleId => _activePuzzleId;

  PuzzleData? get activeBuildingPuzzleData =>
      buildingPuzzlesById[_activePuzzleId];

  LevelTaskProgress buildingTaskProgress(String puzzleId) {
    final progress = _buildingTaskProgress[puzzleId];
    if (progress == null) {
      throw ArgumentError.value(puzzleId, 'puzzleId', 'Unknown building task.');
    }
    return progress;
  }

  GameFlowProgress get gameFlowProgress => _flowProgress;

  String get activeMapName => _activeMapName;

  /// The map the player is on; the HUD shows the minimap in the town.
  final ValueNotifier<String> currentMap = ValueNotifier<String>('');

  /// Where the player stands in the town (center, in map pixels), for the
  /// HUD's minimap.
  final ValueNotifier<Offset?> townPlayerPosition = ValueNotifier<Offset?>(
    null,
  );

  ui.Image? _townMapImage;

  /// A picture of the town with the player's position and labelled places,
  /// for the HUD's town map. Null when the player is not in the town.
  Future<TownMapSnapshot?> captureTownMap() async {
    final map = _loadedTiledMap;
    final player = _player;
    if (!_isTownMap || map == null || player == null) return null;
    final mapSize = Size(_mapSize.x, _mapSize.y);
    if (mapSize.isEmpty) return null;

    // The tiles never change while playing, so one picture is enough.
    var image = _townMapImage;
    if (image == null) {
      const scale = 0.5;
      final maps = _mapComponents.whereType<TiledComponent>().toList()
        ..sort((a, b) => a.priority.compareTo(b.priority));
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(scale);
      for (final tiled in maps) {
        // The tile map itself, without the see-through effect around the
        // player that the foreground component adds.
        tiled.tileMap.render(canvas);
      }
      final picture = recorder.endRecording();
      image = await picture.toImage(
        (mapSize.width * scale).ceil(),
        (mapSize.height * scale).ceil(),
      );
      picture.dispose();
      _townMapImage = image;
    }

    final toWorldX = _tileSize / map.tileWidth;
    final toWorldY = _tileSize / map.tileHeight;
    final places = <TownMapPlace>[
      for (final layer in map.layers.whereType<ObjectGroup>())
        for (final object in layer.objects)
          if (townMapPlaceNames[object.name] case final label?)
            TownMapPlace(
              label,
              Offset(
                ((object.x + object.width / 2) * toWorldX).clamp(
                  0,
                  mapSize.width,
                ),
                ((object.y + object.height / 2) * toWorldY).clamp(
                  0,
                  mapSize.height,
                ),
              ),
            ),
    ];
    return TownMapSnapshot(
      image: image,
      mapSize: mapSize,
      player: Offset(
        player.position.x + player.size.x / 2,
        player.position.y + player.size.y / 2,
      ),
      places: places,
    );
  }

  List<DialogueLine>? get activeDialogue => _activeDialogue;

  final ValueNotifier<String?> objectiveHint = ValueNotifier<String?>(null);

  /// Curriculum level shown in the HUD's LV badge (1 to 4).
  final ValueNotifier<int> hudLevel = ValueNotifier<int>(1);
  final ValueNotifier<List<TaskGuideEntry>> taskGuideEntries =
      ValueNotifier<List<TaskGuideEntry>>([]);
  final ValueNotifier<bool> taskPcMarkerVisible = ValueNotifier<bool>(false);
  final ValueNotifier<bool> tutorialPcMarkerVisible = ValueNotifier<bool>(
    false,
  );

  void showOverlay(String name) {
    if (!_activeUiOverlays.contains(name)) _overlayOpened(name);
    overlays.add(name);
    _activeUiOverlays.add(name);
    uiOpen.value = _activeUiOverlays.isNotEmpty;
    if (uiOpen.value) {
      _movementDirection.setZero();
      _player?.setMovementDirection(_movementDirection);
    }
  }

  void hideOverlay(String name) {
    overlays.remove(name);
    final wasOpen = _activeUiOverlays.remove(name);
    uiOpen.value = _activeUiOverlays.isNotEmpty;
    if (wasOpen) _overlayClosed(name);
  }

  void showInitialPrompt() {
    if (!_initialLoadReady || !inputLocked.value) return;
    if (introShown) {
      showOverlay('intro');
    } else if (_showTutorialChoiceOnStart) {
      _showTutorialChoice(intro_data.tutorialChoiceStep);
    }
  }

  Future<void> finishInitialDialogue() async {
    final progress = _flowProgress.copyWith(introDialogueSeen: true);
    if (gameState case final state?) {
      await state.saveGameFlowProgress(progress);
    }
    _flowProgress = progress;
    introShown = false;
    _showIntroOnStart = false;
    _showTutorialChoiceOnStart = false;
    hideOverlay('intro');
    _showTutorialChoice(intro_data.tutorialChoiceStep);
  }

  void _showTutorialChoice(intro_data.IntroDialogueChoiceStep step) {
    activeTutorialChoice.value = step;
    showOverlay('tutorialChoice');
  }

  void openTutorialSkipConfirmation() {
    for (final name in const ['computer', 'trail', 'lesson', 'test']) {
      hideOverlay(name);
    }
    inputLocked.value = true;
    pauseEngine();
    _showTutorialChoice(intro_data.tutorialSkipConfirmationStep);
  }

  Future<void> handleTutorialChoice(
    intro_data.IntroDialogueChoiceAction action,
  ) async {
    switch (action) {
      case intro_data.IntroDialogueChoiceAction.takeTutorial:
        await _finishTutorialChoice(skipped: false);
      case intro_data.IntroDialogueChoiceAction.requestSkip:
        activeTutorialChoice.value = intro_data.tutorialSkipConfirmationStep;
      case intro_data.IntroDialogueChoiceAction.confirmSkip:
        await _finishTutorialChoice(skipped: true);
      case intro_data.IntroDialogueChoiceAction.goBack:
        activeTutorialChoice.value = intro_data.tutorialChoiceStep;
    }
  }

  Future<void> _finishTutorialChoice({required bool skipped}) async {
    final progress = _flowProgress.copyWith(
      tutorialCompleted: skipped ? true : null,
      tutorialChoiceMade: true,
      tutorialSkipped: skipped,
    );
    if (gameState case final state?) {
      await state.saveGameFlowProgress(progress);
    }
    _flowProgress = progress;
    _showTutorialChoiceOnStart = false;
    hideOverlay('tutorialChoice');
    activeTutorialChoice.value = null;
    inputLocked.value = false;
    setMovementDirection(Vector2.zero());
    _updateObjectiveHints();
    resumeEngine();
  }

  void completeLessonTest({required int lessonNumber, required int score}) {
    final wasAlreadyComplete = canExit;
    lessonTestScores.value = {...lessonTestScores.value, lessonNumber: score};
    completedLessons.value = {...completedLessons.value, lessonNumber};

    if (canExit && !_flowProgress.tutorialCompleted) {
      _saveGameFlowProgressInBackground(
        _flowProgress.copyWith(tutorialCompleted: true),
      );
    }

    hideOverlay('test');
    showOverlay(!wasAlreadyComplete && canExit ? 'computer' : 'trail');
  }

  void setMovementDirection(Vector2 direction) {
    if (controlsLocked) {
      _movementDirection.setZero();
      _player?.setMovementDirection(_movementDirection);
      return;
    }
    if (direction.length2 == 0) {
      _movementDirection.setZero();
    } else if (direction.x.abs() >= direction.y.abs()) {
      _movementDirection.setValues(direction.x.sign, 0);
    } else {
      _movementDirection.setValues(0, direction.y.sign);
    }
    _player?.setMovementDirection(_movementDirection);
  }

  void interact(String objectId, {MapTransitionConfig? transition}) {
    if (controlsLocked) return;
    if (objectId.startsWith(townsfolkObjectPrefix)) {
      if (nearZone.value == objectId) {
        _talkToTownsperson(objectId.substring(townsfolkObjectPrefix.length));
      }
      return;
    }

    MapTriggerDefinition? trigger;
    for (final definition in mapTriggerRegistry) {
      if (definition.mapName == _activeMapName &&
          definition.objectId == objectId) {
        trigger = definition;
        break;
      }
    }
    if (trigger == null) return;
    if ((trigger.action == MapTriggerAction.clinicNpc ||
            trigger.action == MapTriggerAction.clinicPc ||
            trigger.action == MapTriggerAction.buildingNpc ||
            trigger.action == MapTriggerAction.buildingPc ||
            trigger.action == MapTriggerAction.idlePc) &&
        nearZone.value != objectId) {
      return;
    }
    lockedDoorMessage.value = null;

    if (trigger.action == MapTriggerAction.townDoor) {
      if (_lockedStoryDoor(objectId) case final message?) {
        lockedDoorMessage.value = message;
        audio.play(Sfx.bump);
        return;
      }
    }

    if (freeWalk && _freeWalkInteraction(trigger.action)) return;

    switch (trigger.action) {
      case MapTriggerAction.endingDoor:
        if (isLevelDone(storyLevels.last.number)) {
          startEnding();
        } else {
          lockedDoorMessage.value = gateClosedMessage;
          audio.play(Sfx.bump);
        }
        return;
      case MapTriggerAction.tutorialPc:
        pauseEngine();
        showOverlay('computer');
        return;
      case MapTriggerAction.tutorialExit:
        _leaveTutorial(transition);
        return;
      case MapTriggerAction.miaPc:
        if (_isTaskRoom && _levelFiveProgress.completed && _l1FinaleStarted) {
          showOverlay('levelOneFinalTest');
        } else if (_isTaskRoom) {
          _openPuzzle();
        }
        return;
      case MapTriggerAction.miaNpc:
        if (_isTaskRoom) _openMiaDialogue();
        return;
      case MapTriggerAction.schoolNpc:
        if (!_isSchoolMap) return;
        if (objectId == MapObjectIds.schoolTeacherCharacter &&
            !_levelTwoAttendanceTask5Progress.testCompleted) {
          _openMrCruzDialogue();
        } else if (objectId == MapObjectIds.schoolTeacherLevel4Character &&
            _levelTwoAttendanceTask5Progress.testCompleted) {
          if (enforceLevelOrder && !isLevelDone(3)) {
            lockedDoorMessage.value = _finishClinicFirstMessage;
            return;
          }
          _openMsSantosDialogue();
        }
        return;
      case MapTriggerAction.clinicNpc:
        if (_isClinicMap) _openDrReyesDialogue();
        return;
      case MapTriggerAction.buildingNpc:
        _openBuildingLevelDialogue();
        return;
      case MapTriggerAction.buildingPc:
        _openBuildingLevelPuzzle();
        return;
      case MapTriggerAction.clinicPc:
        if (!_isClinicMap) return;
        if (!_levelThreeClinicProgress.completed) {
          if (!_levelThreeClinicProgress.introSeen) {
            lockedDoorMessage.value = l3T1TalkToDoctorFirstMessage;
            return;
          }
          _activePuzzleId = l3T1Puzzle.id;
          onPuzzleRequested?.call(l3T1Puzzle.id.toLowerCase());
        } else if (!_levelThreeClinicTask2Progress.completed) {
          if (!_levelThreeClinicTask2Progress.introSeen) {
            lockedDoorMessage.value = l3T2TalkToDoctorFirstMessage;
            return;
          }
          _activePuzzleId = l3T2Puzzle.id;
          onPuzzleRequested?.call(l3T2Puzzle.id.toLowerCase());
        } else if (!_levelThreeClinicTask3Progress.completed) {
          if (!_levelThreeClinicTask3Progress.introSeen) {
            lockedDoorMessage.value = l3T3TalkToDoctorFirstMessage;
            return;
          }
          _activePuzzleId = l3T3Puzzle.id;
          onPuzzleRequested?.call(l3T3Puzzle.id.toLowerCase());
        } else if (!_levelThreeClinicTask4Progress.completed) {
          if (!_levelThreeClinicTask4Progress.introSeen) {
            lockedDoorMessage.value = l3T4TalkToDoctorFirstMessage;
            return;
          }
          _activePuzzleId = l3T4Puzzle.id;
          onPuzzleRequested?.call(l3T4Puzzle.id.toLowerCase());
        } else if (!_levelThreeClinicTask5Progress.completed) {
          if (!_levelThreeClinicTask5Progress.introSeen) {
            lockedDoorMessage.value = l3T5TalkToDoctorFirstMessage;
            return;
          }
          _activePuzzleId = l3T5Puzzle.id;
          onPuzzleRequested?.call(l3T5Puzzle.id.toLowerCase());
        } else if (!_levelThreeClinicTask6Progress.completed) {
          if (!_levelThreeClinicTask6Progress.introSeen) {
            lockedDoorMessage.value = l3T6TalkToDoctorFirstMessage;
            return;
          }
          _activePuzzleId = l3T6Puzzle.id;
          onPuzzleRequested?.call(l3T6Puzzle.id.toLowerCase());
        } else {
          lockedDoorMessage.value = l3T6TaskAlreadyCompletedMessage;
          return;
        }
        pauseEngine();
        showOverlay('puzzle');
        return;
      case MapTriggerAction.schoolPc:
        if (!_isSchoolMap) return;
        if (_levelTwoAttendanceTask5Progress.testCompleted &&
            enforceLevelOrder &&
            !isLevelDone(3)) {
          lockedDoorMessage.value = _finishClinicFirstMessage;
          return;
        }
        if (objectId != _activeSchoolPc) {
          lockedDoorMessage.value = _activeSchoolPc == MapObjectIds.schoolPc
              ? 'This is Ms. Santos\u2019s computer. Use Mr. Cruz\u2019s computer.'
              : 'This is Mr. Cruz\u2019s computer. Use Ms. Santos\u2019s computer.';
          return;
        }
        if (_levelTwoAttendanceTask5Progress.testCompleted) {
          if (!_levelFourGradesTask1Progress.completed) {
            if (!_levelFourGradesTask1Progress.introSeen) {
              lockedDoorMessage.value = l4T1TalkToTeacherFirstMessage;
              return;
            }
            _activePuzzleId = l4T1Puzzle.id;
            onPuzzleRequested?.call(l4T1Puzzle.id.toLowerCase());
          } else if (!_levelFourGradesTask2Progress.completed) {
            if (!_levelFourGradesTask2Progress.introSeen) {
              lockedDoorMessage.value = l4T2TalkToTeacherFirstMessage;
              return;
            }
            _activePuzzleId = l4T2Puzzle.id;
            onPuzzleRequested?.call(l4T2Puzzle.id.toLowerCase());
          } else if (!_levelFourGradesTask3Progress.completed) {
            if (!_levelFourGradesTask3Progress.introSeen) {
              lockedDoorMessage.value = l4T3TalkToTeacherFirstMessage;
              return;
            }
            _activePuzzleId = l4T3Puzzle.id;
            onPuzzleRequested?.call(l4T3Puzzle.id.toLowerCase());
          } else if (!_levelFourGradesTask4Progress.completed) {
            if (!_levelFourGradesTask4Progress.introSeen) {
              lockedDoorMessage.value = l4T4TalkToTeacherFirstMessage;
              return;
            }
            _activePuzzleId = l4T4Puzzle.id;
            onPuzzleRequested?.call(l4T4Puzzle.id.toLowerCase());
          } else if (!_levelFourGradesTask5Progress.completed) {
            if (!_levelFourGradesTask5Progress.introSeen) {
              lockedDoorMessage.value = l4T5TalkToTeacherFirstMessage;
              return;
            }
            _activePuzzleId = l4T5Puzzle.id;
            onPuzzleRequested?.call(l4T5Puzzle.id.toLowerCase());
          } else {
            lockedDoorMessage.value = l4T5TaskAlreadyCompletedMessage;
            return;
          }
        } else if (!_levelTwoAttendanceProgress.completed) {
          if (!_levelTwoAttendanceProgress.introSeen) {
            lockedDoorMessage.value = l2T1TalkToMrCruzFirstMessage;
            return;
          }
          _activePuzzleId = l2T1Puzzle.id;
          onPuzzleRequested?.call(l2T1Puzzle.id.toLowerCase());
        } else if (!_levelTwoAttendanceTask2Progress.completed) {
          if (!_levelTwoAttendanceTask2Progress.introSeen) {
            lockedDoorMessage.value = l2T2TalkToMrCruzFirstMessage;
            return;
          }
          _activePuzzleId = l2T2Puzzle.id;
          onPuzzleRequested?.call(l2T2Puzzle.id.toLowerCase());
        } else if (!_levelTwoAttendanceTask3Progress.completed) {
          if (!_levelTwoAttendanceTask3Progress.introSeen) {
            lockedDoorMessage.value = l2T3TalkToMrCruzFirstMessage;
            return;
          }
          _activePuzzleId = l2T3Puzzle.id;
          onPuzzleRequested?.call(l2T3Puzzle.id.toLowerCase());
        } else if (!_levelTwoAttendanceTask4Progress.completed) {
          if (!_levelTwoAttendanceTask4Progress.introSeen) {
            lockedDoorMessage.value = l2T4TalkToMrCruzFirstMessage;
            return;
          }
          _activePuzzleId = l2T4Puzzle.id;
          onPuzzleRequested?.call(l2T4Puzzle.id.toLowerCase());
        } else if (!_levelTwoAttendanceTask5Progress.completed) {
          if (!_levelTwoAttendanceTask5Progress.introSeen) {
            lockedDoorMessage.value = l2T5TalkToMrCruzFirstMessage;
            return;
          }
          _activePuzzleId = l2T5Puzzle.id;
          onPuzzleRequested?.call(l2T5Puzzle.id.toLowerCase());
        } else {
          lockedDoorMessage.value = l2T5TaskAlreadyCompletedMessage;
          return;
        }
        pauseEngine();
        showOverlay('puzzle');
        return;
      case MapTriggerAction.townDoor:
      case MapTriggerAction.miaExit:
        _startRouteTransition(trigger);
        return;
      case MapTriggerAction.lockedDoor:
      case MapTriggerAction.idlePc:
        lockedDoorMessage.value = trigger.lockedMessage;
        audio.play(Sfx.bump);
        return;
    }
  }

  /// What people, computers and the boarding gate do on a free walk. False
  /// for doors, which work as always.
  bool _freeWalkInteraction(MapTriggerAction action) {
    switch (action) {
      case MapTriggerAction.miaNpc:
      case MapTriggerAction.schoolNpc:
      case MapTriggerAction.clinicNpc:
      case MapTriggerAction.buildingNpc:
        final line = freeWalkTalk[_activeMapName];
        if (line == null) return true;
        final player = _player;
        if (player != null) {
          _miaCharacter?.facePosition(player.center);
          _schoolTeacherCharacter?.facePosition(player.center);
          _clinicDoctorCharacter?.facePosition(player.center);
        }
        _isFreeWalkTalk = true;
        _activeDialogue = [line];
        pauseEngine();
        showOverlay('miaDialogue');
        return true;
      case MapTriggerAction.tutorialPc:
      case MapTriggerAction.miaPc:
      case MapTriggerAction.schoolPc:
      case MapTriggerAction.clinicPc:
      case MapTriggerAction.buildingPc:
      case MapTriggerAction.idlePc:
        lockedDoorMessage.value = freeWalkComputerMessage;
        return true;
      case MapTriggerAction.endingDoor:
        lockedDoorMessage.value = freeWalkGateMessage;
        return true;
      case MapTriggerAction.tutorialExit:
      case MapTriggerAction.townDoor:
      case MapTriggerAction.lockedDoor:
      case MapTriggerAction.miaExit:
        return false;
    }
  }

  bool _isFreeWalkTalk = false;

  /// Ends a chat on a free walk; true if one was going on.
  bool _endFreeWalkTalk() {
    if (!_isFreeWalkTalk) return false;
    _isFreeWalkTalk = false;
    _activeDialogue = null;
    _releaseTaskOverlay('miaDialogue');
    return true;
  }

  void _leaveTutorial(MapTransitionConfig? transitionOverride) {
    if (!canExit) {
      if (_flowProgress.tutorialChoiceMade) {
        lockedDoorMessage.value = intro_data.tutorialExitBlockedMessage;
        return;
      }
      pauseEngine();
      showOverlay('exitBlocked');
      return;
    }

    if (_flowProgress.busVideoSeen) {
      startDoorTransition(
        MapNames.town,
        spawnObjectName: MapObjectIds.townSpawn,
      );
      return;
    }

    final configuredTransition = transitionOverride ?? exitTransition;
    if (configuredTransition == null) {
      throw StateError(
        'The tutorial exit in "${tiledMapFileName(_activeMapName)}" '
        'has no configured bus transition.',
      );
    }

    startMapTransition(
      MapTransitionConfig(
        videoPath: configuredTransition.videoPath,
        nextMapName: configuredTransition.nextMapName,
        spawnPoint: configuredTransition.spawnPoint,
        spawnObjectName:
            configuredTransition.spawnObjectName ?? MapObjectIds.townSpawn,
        marksBusVideoSeen: true,
      ),
    );
  }

  void _startRouteTransition(MapTriggerDefinition route) {
    final targetMap = route.targetMap;
    if (targetMap == null) {
      throw StateError(
        'Route "${route.objectId}" in '
        '"${tiledMapFileName(_activeMapName)}" has no target map.',
      );
    }

    lockedDoorMessage.value = null;
    final returnsToTown = targetMap == MapNames.town;
    final targetSpawnPoint = route.targetDoorId == null || !returnsToTown
        ? null
        : _townDoorSpawnPoints[route.targetDoorId];
    if (returnsToTown &&
        route.targetDoorId != null &&
        targetSpawnPoint == null) {
      throw StateError(
        'Map "${tiledMapFileName(MapNames.town)}" is missing the return '
        'point for "${route.targetDoorId}".',
      );
    }
    startDoorTransition(
      targetMap,
      spawnPoint: targetSpawnPoint,
      spawnObjectName: route.targetSpawnObjectId,
      // Other maps (the airport's hotel door) are read when they load.
      spawnDoorName: returnsToTown ? null : route.targetDoorId,
    );
  }

  void _saveGameFlowProgressInBackground(GameFlowProgress progress) {
    _flowProgress = progress;
    final state = gameState;
    if (state == null) return;
    _pendingFlowSave = _pendingFlowSave
        .then((_) => state.saveGameFlowProgress(progress))
        .catchError((Object error, StackTrace stackTrace) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'game progress',
              context: ErrorDescription(
                'while saving tutorial completion for "$_activeMapName"',
              ),
            ),
          );
        });
  }

  void startMapTransition(MapTransitionConfig transition) {
    if (_transitionStarted) return;
    _transitionStarted = true;
    mapTransitionReady.value = false;
    _activeTransition = transition;
    inputLocked.value = true;
    nearZone.value = null;
    setMovementDirection(Vector2.zero());
    pauseEngine();
    showOverlay('mapTransition');
  }

  Future<void> loadTransitionDestination() {
    final transition = _activeTransition;
    if (transition == null) {
      throw StateError('There is no active map transition to load.');
    }
    return _destinationLoadFuture ??= _installMap(
      transition.nextMapName,
      spawnPoint: transition.spawnPoint,
      spawnObjectName: transition.spawnObjectName,
      waitForMount: true,
      markBusVideoSeen: transition.marksBusVideoSeen,
    );
  }

  void finishMapTransition() {
    if (!_transitionStarted) return;
    mapTransitionReady.value = false;
    hideOverlay('mapTransition');
    _activeTransition = null;
    _destinationLoadFuture = null;
    _transitionStarted = false;
    nearZone.value = null;
    setMovementDirection(Vector2.zero());
    inputLocked.value = false;
    resumeEngine();
  }

  void startDoorTransition(
    String destination, {
    Offset? spawnPoint,
    String? spawnObjectName,
    String? spawnDoorName,
  }) {
    if (_transitionStarted) return;
    _transitionStarted = true;
    _doorDestinationName = destination;
    _doorDestinationSpawnPoint = spawnPoint;
    _doorDestinationSpawnObjectName = spawnObjectName;
    _doorDestinationSpawnDoorName = spawnDoorName;
    inputLocked.value = true;
    nearZone.value = null;
    lockedDoorMessage.value = null;
    setMovementDirection(Vector2.zero());
    pauseEngine();
    showOverlay('doorTransition');
  }

  Future<void> loadDoorDestination() async {
    final destination = _doorDestinationName;
    if (destination == null) {
      throw StateError('There is no active door transition to load.');
    }
    try {
      await (_doorDestinationLoadFuture ??= _installMap(
        destination,
        spawnPoint: _doorDestinationSpawnPoint,
        spawnObjectName: _doorDestinationSpawnObjectName,
        spawnDoorName: _doorDestinationSpawnDoorName,
        waitForMount: true,
      ));
    } catch (_) {
      _doorDestinationLoadFuture = null;
      rethrow;
    }
  }

  void finishDoorTransition() {
    if (!_transitionStarted) return;
    hideOverlay('doorTransition');
    _doorDestinationName = null;
    _doorDestinationSpawnPoint = null;
    _doorDestinationSpawnObjectName = null;
    _doorDestinationSpawnDoorName = null;
    _doorDestinationLoadFuture = null;
    _transitionStarted = false;
    nearZone.value = null;
    setMovementDirection(Vector2.zero());
    inputLocked.value = false;
    resumeEngine();
  }

  void _talkToTownsperson(String id) {
    final lines = _townCrowd?.beginTalk(id);
    if (lines == null) return;
    lockedDoorMessage.value = null;
    _talkingTownspersonId = id;
    _activeDialogue = lines;
    pauseEngine();
    showOverlay('miaDialogue');
  }

  /// Ends a chat with someone in town; true if one was going on.
  bool _endTownspersonTalk() {
    final id = _talkingTownspersonId;
    if (id == null) return false;
    _talkingTownspersonId = null;
    _townCrowd?.endTalk(id);
    _activeDialogue = null;
    _releaseTaskOverlay('miaDialogue');
    return true;
  }

  Future<void> finishMiaDialogue() async {
    if (_endTownspersonTalk() || _endFreeWalkTalk()) return;
    final buildingDialogueLevel = _activeBuildingDialogueLevel;
    if (buildingDialogueLevel != null) {
      if (_isShowingBuildingFinalTestIntro) {
        _isShowingBuildingFinalTestIntro = false;
        _activeBuildingDialogueLevel = null;
        _activeDialogue = null;
        hideOverlay('miaDialogue');
        showOverlay(_buildingFinalTestOverlayName(buildingDialogueLevel));
        return;
      }
      if (_isShowingBuildingFinaleClosingDialogue) {
        _isShowingBuildingFinaleClosingDialogue = false;
        _activeBuildingDialogueLevel = null;
        _activeDialogue = null;
        // After the last level the player walks to the boarding gate
        // themselves; the ending plays there.
        _updateObjectiveHints();
        _releaseTaskOverlay('miaDialogue');
        return;
      }
      final taskNumber = _activeBuildingDialogueTask;
      if (taskNumber != null) {
        final level = _buildingLevel(buildingDialogueLevel);
        final task = level.tasks[taskNumber - 1];
        await saveBuildingTaskProgress(
          task.puzzle.id,
          _buildingTaskProgress[task.puzzle.id]!.copyWith(introSeen: true),
        );
        _activeBuildingDialogueLevel = null;
        _activeBuildingDialogueTask = null;
        _activeDialogue = null;
        _releaseTaskOverlay('miaDialogue');
        return;
      }
    }
    final attendanceTask = _activeAttendanceDialogueTask;
    if (attendanceTask == 1) {
      await saveLevelTwoAttendanceProgress(
        _levelTwoAttendanceProgress.copyWith(introSeen: true),
      );
    } else if (attendanceTask == 2) {
      await saveLevelTwoAttendanceTask2Progress(
        _levelTwoAttendanceTask2Progress.copyWith(introSeen: true),
      );
    } else if (attendanceTask == 3) {
      await saveLevelTwoAttendanceTask3Progress(
        _levelTwoAttendanceTask3Progress.copyWith(introSeen: true),
      );
    } else if (attendanceTask == 4) {
      await saveLevelTwoAttendanceTask4Progress(
        _levelTwoAttendanceTask4Progress.copyWith(introSeen: true),
      );
    } else if (attendanceTask == 5) {
      await saveLevelTwoAttendanceTask5Progress(
        _levelTwoAttendanceTask5Progress.copyWith(introSeen: true),
      );
    }
    if (attendanceTask != null) {
      _activeAttendanceDialogueTask = null;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    final clinicDialogueTask = _activeClinicDialogueTask;
    if (clinicDialogueTask == 1) {
      await saveLevelThreeClinicProgress(
        _levelThreeClinicProgress.copyWith(introSeen: true),
      );
    } else if (clinicDialogueTask == 2) {
      await saveLevelThreeClinicTask2Progress(
        _levelThreeClinicTask2Progress.copyWith(introSeen: true),
      );
    } else if (clinicDialogueTask == 3) {
      await saveLevelThreeClinicTask3Progress(
        _levelThreeClinicTask3Progress.copyWith(introSeen: true),
      );
    } else if (clinicDialogueTask == 4) {
      await saveLevelThreeClinicTask4Progress(
        _levelThreeClinicTask4Progress.copyWith(introSeen: true),
      );
    } else if (clinicDialogueTask == 5) {
      await saveLevelThreeClinicTask5Progress(
        _levelThreeClinicTask5Progress.copyWith(introSeen: true),
      );
    } else if (clinicDialogueTask == 6) {
      await saveLevelThreeClinicTask6Progress(
        _levelThreeClinicTask6Progress.copyWith(introSeen: true),
      );
    }
    if (clinicDialogueTask != null) {
      _activeClinicDialogueTask = null;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    final gradeDialogueTask = _activeGradeDialogueTask;
    if (gradeDialogueTask == 1) {
      await saveLevelFourGradesTask1Progress(
        _levelFourGradesTask1Progress.copyWith(introSeen: true),
      );
      _activeGradeDialogueTask = null;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (gradeDialogueTask == 2) {
      await saveLevelFourGradesTask2Progress(
        _levelFourGradesTask2Progress.copyWith(introSeen: true),
      );
      _activeGradeDialogueTask = null;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (gradeDialogueTask == 3) {
      await saveLevelFourGradesTask3Progress(
        _levelFourGradesTask3Progress.copyWith(introSeen: true),
      );
      _activeGradeDialogueTask = null;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (gradeDialogueTask == 4) {
      await saveLevelFourGradesTask4Progress(
        _levelFourGradesTask4Progress.copyWith(introSeen: true),
      );
      _activeGradeDialogueTask = null;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (gradeDialogueTask == 5) {
      await saveLevelFourGradesTask5Progress(
        _levelFourGradesTask5Progress.copyWith(introSeen: true),
      );
      _activeGradeDialogueTask = null;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (_isShowingL2FinalTestIntro) {
      _isShowingL2FinalTestIntro = false;
      _activeDialogue = null;
      hideOverlay('miaDialogue');
      showOverlay('levelTwoFinalTest');
      return;
    }
    if (_isShowingL3FinalTestIntro) {
      _isShowingL3FinalTestIntro = false;
      _activeDialogue = null;
      hideOverlay('miaDialogue');
      showOverlay('levelThreeFinalTest');
      return;
    }
    if (_isShowingL4FinalTestIntro) {
      _isShowingL4FinalTestIntro = false;
      _activeDialogue = null;
      hideOverlay('miaDialogue');
      showOverlay('levelFourFinalTest');
      return;
    }
    if (_isShowingL2FinaleClosingDialogue) {
      _isShowingL2FinaleClosingDialogue = false;
      _activeDialogue = null;
      await _refreshSchoolTeacher();
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (_isShowingL3FinaleClosingDialogue) {
      _isShowingL3FinaleClosingDialogue = false;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (_isShowingL4FinaleClosingDialogue) {
      _isShowingL4FinaleClosingDialogue = false;
      _activeDialogue = null;
      await _refreshSchoolTeacher();
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (_isShowingFinalTestIntro) {
      _isShowingFinalTestIntro = false;
      _activeDialogue = null;
      hideOverlay('miaDialogue');
      if (_player?.isMounted == true && _miaCharacter?.isMounted == true) {
        _beginL1Finale();
      } else {
        showOverlay('levelOneFinalTest');
      }
      return;
    }
    if (_isShowingFinaleClosingDialogue) {
      _isShowingFinaleClosingDialogue = false;
      _activeDialogue = null;
      _releaseTaskOverlay('miaDialogue');
      return;
    }
    if (!_levelOneProgress.introSeen && !_levelOneProgress.completed) {
      await saveLevelOneProgress(_levelOneProgress.copyWith(introSeen: true));
    } else if (_levelOneProgress.completed &&
        !_levelTwoProgress.introSeen &&
        !_levelTwoProgress.completed) {
      await saveLevelTwoProgress(_levelTwoProgress.copyWith(introSeen: true));
    } else if (_levelTwoProgress.completed &&
        !_levelThreeProgress.introSeen &&
        !_levelThreeProgress.completed) {
      await saveLevelThreeProgress(
        _levelThreeProgress.copyWith(introSeen: true),
      );
    } else if (_levelThreeProgress.completed &&
        !_levelFourProgress.introSeen &&
        !_levelFourProgress.completed) {
      await saveLevelFourProgress(_levelFourProgress.copyWith(introSeen: true));
    } else if (_levelFourProgress.completed &&
        !_levelFiveProgress.introSeen &&
        !_levelFiveProgress.completed) {
      await saveLevelFiveProgress(_levelFiveProgress.copyWith(introSeen: true));
    }
    _activeDialogue = null;
    _releaseTaskOverlay('miaDialogue');
  }

  Future<void> saveLevelOneProgress(L1T1Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL1T1(progress);
    _levelOneProgress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelTwoProgress(L1T2Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL1T2(progress);
    _levelTwoProgress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelThreeProgress(L1T3Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL1T3(progress);
    _levelThreeProgress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelFourProgress(L1T4Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL1T4(progress);
    _levelFourProgress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelFiveProgress(L1T5Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL1T5(progress);
    _levelFiveProgress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelTwoAttendanceProgress(L2T1Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL2T1(progress);
    _levelTwoAttendanceProgress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelTwoAttendanceTask2Progress(
    L2T2Progress progress,
  ) async {
    final store = gameState;
    if (store != null) await store.saveL2T2(progress);
    _levelTwoAttendanceTask2Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelTwoAttendanceTask3Progress(
    L2T3Progress progress,
  ) async {
    final store = gameState;
    if (store != null) await store.saveL2T3(progress);
    _levelTwoAttendanceTask3Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelTwoAttendanceTask4Progress(
    L2T4Progress progress,
  ) async {
    final store = gameState;
    if (store != null) await store.saveL2T4(progress);
    _levelTwoAttendanceTask4Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelTwoAttendanceTask5Progress(
    L2T5Progress progress,
  ) async {
    final store = gameState;
    if (store != null) await store.saveL2T5(progress);
    _levelTwoAttendanceTask5Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelThreeClinicProgress(L3T1Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL3T1(progress);
    _levelThreeClinicProgress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelThreeClinicTask2Progress(L3T2Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL3T2(progress);
    _levelThreeClinicTask2Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelThreeClinicTask3Progress(L3T3Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL3T3(progress);
    _levelThreeClinicTask3Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelThreeClinicTask4Progress(L3T4Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL3T4(progress);
    _levelThreeClinicTask4Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelThreeClinicTask5Progress(L3T5Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL3T5(progress);
    _levelThreeClinicTask5Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelThreeClinicTask6Progress(L3T6Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL3T6(progress);
    _levelThreeClinicTask6Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelFourGradesTask1Progress(L4T1Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL4T1(progress);
    _levelFourGradesTask1Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelFourGradesTask2Progress(L4T2Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL4T2(progress);
    _levelFourGradesTask2Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelFourGradesTask3Progress(L4T3Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL4T3(progress);
    _levelFourGradesTask3Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelFourGradesTask4Progress(L4T4Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL4T4(progress);
    _levelFourGradesTask4Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveLevelFourGradesTask5Progress(L4T5Progress progress) async {
    final store = gameState;
    if (store != null) await store.saveL4T5(progress);
    _levelFourGradesTask5Progress = progress;
    _updateObjectiveHints();
  }

  Future<void> saveBuildingTaskProgress(
    String puzzleId,
    LevelTaskProgress progress,
  ) async {
    if (!_buildingTaskProgress.containsKey(puzzleId)) {
      throw ArgumentError.value(puzzleId, 'puzzleId', 'Unknown building task.');
    }
    final store = gameState;
    if (store != null) await store.saveBuildingTask(puzzleId, progress);
    _buildingTaskProgress[puzzleId] = progress;
    _updateObjectiveHints();
  }

  Future<void> persistProgress() async {
    final state = gameState;
    if (state == null) return;
    await _pendingFlowSave;
    await state.saveL1T1(_levelOneProgress);
    await state.saveL1T2(_levelTwoProgress);
    await state.saveL1T3(_levelThreeProgress);
    await state.saveL1T4(_levelFourProgress);
    await state.saveL1T5(_levelFiveProgress);
    await state.saveL2T1(_levelTwoAttendanceProgress);
    await state.saveL2T2(_levelTwoAttendanceTask2Progress);
    await state.saveL2T3(_levelTwoAttendanceTask3Progress);
    await state.saveL2T4(_levelTwoAttendanceTask4Progress);
    await state.saveL2T5(_levelTwoAttendanceTask5Progress);
    await state.saveL3T1(_levelThreeClinicProgress);
    await state.saveL3T2(_levelThreeClinicTask2Progress);
    await state.saveL3T3(_levelThreeClinicTask3Progress);
    await state.saveL3T4(_levelThreeClinicTask4Progress);
    await state.saveL3T5(_levelThreeClinicTask5Progress);
    await state.saveL3T6(_levelThreeClinicTask6Progress);
    await state.saveL4T1(_levelFourGradesTask1Progress);
    await state.saveL4T2(_levelFourGradesTask2Progress);
    await state.saveL4T3(_levelFourGradesTask3Progress);
    await state.saveL4T4(_levelFourGradesTask4Progress);
    await state.saveL4T5(_levelFourGradesTask5Progress);
    for (final entry in _buildingTaskProgress.entries) {
      await state.saveBuildingTask(entry.key, entry.value);
    }
    await state.saveGameFlowProgress(_flowProgress);
    await journey.flush();
  }

  Future<void> clearProgress() async {
    final state = gameState;
    if (state == null) return;
    await state.clearProgress();
  }

  void closePuzzle() {
    _releaseTaskOverlay('puzzle');
  }

  /// Whether the ending cutscene is playing.
  bool get isEndingActive => _activeUiOverlays.contains('endingCutscene');

  /// The game is finished: the player's character looks back on the journey
  /// while their plane takes off (the ending video), then "The End".
  void startEnding() {
    if (isEndingActive) return;
    _movementDirection.setZero();
    _player?.setMovementDirection(_movementDirection);
    pauseEngine();
    showOverlay('endingCutscene');
  }

  /// The ending video is over (or was skipped): saves that the player saw
  /// the ending and returns their results for the last screen.
  Future<PlayerStats?> reachEnding() async {
    await journey.reachedEnding();
    return gameState?.stats();
  }

  /// Level 10 is done but the player has not boarded their plane yet.
  bool get needsBoarding =>
      !freeWalk &&
      isLevelDone(storyLevels.last.number) &&
      !journey.current.endingWatched;

  void _beginL1Finale() {
    if (_l1FinaleStarted) return;
    _l1FinaleStarted = true;
    inputLocked.value = true;
    resumeEngine();
    async.unawaited(_startL1FinaleSequence());
  }

  Future<void> _startL1FinaleSequence() async {
    await player.walkTo(Vector2(128, 128));
    if (!isMounted) return;
    pauseEngine();
    showOverlay('levelOneFinalTest');
  }

  void leaveLevelOneFinalTest() {
    hideOverlay('levelOneFinalTest');
    audio.play(Sfx.levelDone);
    final player = _player;
    if (player != null) _miaCharacter?.facePosition(player.center);
    _activeDialogue = l1T5FinaleDialogue;
    _isShowingFinaleClosingDialogue = true;
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void leaveLevelTwoFinalTest() {
    _isShowingL2FinalTestIntro = false;
    _activeDialogue = null;
    _releaseTaskOverlay('levelTwoFinalTest');
  }

  Future<void> completeLevelTwoFinalTest() async {
    await saveLevelTwoAttendanceTask5Progress(
      _levelTwoAttendanceTask5Progress.copyWith(testCompleted: true),
    );
    hideOverlay('levelTwoFinalTest');
    audio.play(Sfx.levelDone);
    final player = _player;
    if (player != null) _miaCharacter?.facePosition(player.center);
    _activeDialogue = l2T5FinaleDialogue;
    _isShowingL2FinaleClosingDialogue = true;
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void leaveLevelThreeFinalTest() {
    _isShowingL3FinalTestIntro = false;
    _activeDialogue = null;
    _releaseTaskOverlay('levelThreeFinalTest');
  }

  Future<void> completeLevelThreeFinalTest() async {
    await saveLevelThreeClinicTask6Progress(
      _levelThreeClinicTask6Progress.copyWith(testCompleted: true),
    );
    hideOverlay('levelThreeFinalTest');
    audio.play(Sfx.levelDone);
    final player = _player;
    if (player != null) _clinicDoctorCharacter?.facePosition(player.center);
    _activeDialogue = l3FinaleDialogue;
    _isShowingL3FinaleClosingDialogue = true;
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void leaveLevelFourFinalTest() {
    _isShowingL4FinalTestIntro = false;
    _activeDialogue = null;
    _releaseTaskOverlay('levelFourFinalTest');
  }

  Future<void> completeLevelFourFinalTest() async {
    await saveLevelFourGradesTask5Progress(
      _levelFourGradesTask5Progress.copyWith(testCompleted: true),
    );
    hideOverlay('levelFourFinalTest');
    audio.play(Sfx.levelDone);
    final player = _player;
    if (player != null) _schoolTeacherCharacter?.facePosition(player.center);
    _activeDialogue = l4FinaleDialogue;
    _isShowingL4FinaleClosingDialogue = true;
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void leaveLevelFiveFinalTest() => _leaveBuildingFinalTest(5);

  void leaveLevelSixFinalTest() => _leaveBuildingFinalTest(6);

  void leaveLevelSevenFinalTest() => _leaveBuildingFinalTest(7);

  void leaveLevelEightFinalTest() => _leaveBuildingFinalTest(8);

  void leaveLevelNineFinalTest() => _leaveBuildingFinalTest(9);

  void leaveLevelTenFinalTest() => _leaveBuildingFinalTest(10);

  Future<void> completeLevelFiveFinalTest() => _completeBuildingFinalTest(5);

  Future<void> completeLevelSixFinalTest() => _completeBuildingFinalTest(6);

  Future<void> completeLevelSevenFinalTest() => _completeBuildingFinalTest(7);

  Future<void> completeLevelEightFinalTest() => _completeBuildingFinalTest(8);

  Future<void> completeLevelNineFinalTest() => _completeBuildingFinalTest(9);

  Future<void> completeLevelTenFinalTest() => _completeBuildingFinalTest(10);

  void _leaveBuildingFinalTest(int levelNumber) {
    hideOverlay(_buildingFinalTestOverlayName(levelNumber));
    _activeBuildingDialogueLevel = null;
    _releaseTaskOverlay(_buildingFinalTestOverlayName(levelNumber));
  }

  Future<void> _completeBuildingFinalTest(int levelNumber) async {
    final level = _buildingLevel(levelNumber);
    final lastTask = level.tasks.last;
    await saveBuildingTaskProgress(
      lastTask.puzzle.id,
      _buildingTaskProgress[lastTask.puzzle.id]!.copyWith(testCompleted: true),
    );
    hideOverlay(_buildingFinalTestOverlayName(levelNumber));
    audio.play(Sfx.levelDone);
    if (levelNumber == storyLevels.last.number) {
      await journey.finishGame();
    }
    _activeBuildingDialogueLevel = levelNumber;
    _activeDialogue = level.finaleDialogue;
    _isShowingBuildingFinaleClosingDialogue = true;
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void cancelMiaDialogue() {
    if (_endTownspersonTalk() || _endFreeWalkTalk()) return;
    _isShowingFinalTestIntro = false;
    _isShowingFinaleClosingDialogue = false;
    _isShowingL2FinalTestIntro = false;
    _isShowingL2FinaleClosingDialogue = false;
    _isShowingL3FinalTestIntro = false;
    _isShowingL3FinaleClosingDialogue = false;
    _isShowingL4FinalTestIntro = false;
    _isShowingL4FinaleClosingDialogue = false;
    _isShowingBuildingFinalTestIntro = false;
    _isShowingBuildingFinaleClosingDialogue = false;
    _activeBuildingDialogueLevel = null;
    _activeBuildingDialogueTask = null;
    _activeClinicDialogueTask = null;
    _activeAttendanceDialogueTask = null;
    _activeGradeDialogueTask = null;
    _activeDialogue = null;
    _releaseTaskOverlay('miaDialogue');
  }

  void closeTaskOverlayForInterruption() {
    if (_activeUiOverlays.contains('miaDialogue')) {
      cancelMiaDialogue();
    }
    if (_activeUiOverlays.contains('puzzle')) {
      closePuzzle();
    }
    if (_activeUiOverlays.contains('levelTwoFinalTest')) {
      leaveLevelTwoFinalTest();
    }
    if (_activeUiOverlays.contains('levelThreeFinalTest')) {
      leaveLevelThreeFinalTest();
    }
    if (_activeUiOverlays.contains('levelFourFinalTest')) {
      leaveLevelFourFinalTest();
    }
    if (_activeUiOverlays.contains('levelFiveFinalTest')) {
      leaveLevelFiveFinalTest();
    }
    if (_activeUiOverlays.contains('levelSixFinalTest')) {
      leaveLevelSixFinalTest();
    }
    if (_activeUiOverlays.contains('levelSevenFinalTest')) {
      leaveLevelSevenFinalTest();
    }
    if (_activeUiOverlays.contains('levelEightFinalTest')) {
      leaveLevelEightFinalTest();
    }
    if (_activeUiOverlays.contains('levelNineFinalTest')) {
      leaveLevelNineFinalTest();
    }
    if (_activeUiOverlays.contains('levelTenFinalTest')) {
      leaveLevelTenFinalTest();
    }
  }

  void _releaseTaskOverlay(String name) {
    hideOverlay(name);
    setMovementDirection(Vector2.zero());
    if (!uiOpen.value && !_transitionStarted && !pauseMenuOpen.value) {
      inputLocked.value = false;
      resumeEngine();
    }
  }

  void _openMiaDialogue() {
    onDialogueRequested?.call('mia');
    if (!_levelOneProgress.completed) {
      _activeDialogue = l1T1IntroDialogue;
    } else if (!_levelTwoProgress.completed) {
      _activeDialogue = l1T2IntroDialogue;
    } else if (!_levelThreeProgress.completed) {
      _activeDialogue = l1T3IntroDialogue;
    } else if (!_levelFourProgress.completed) {
      _activeDialogue = l1T4IntroDialogue;
    } else if (!_levelFiveProgress.completed) {
      _activeDialogue = l1T5IntroDialogue;
    } else if (!_l1FinaleStarted) {
      _activeDialogue = l1T5FinalTestDialogue;
      _isShowingFinalTestIntro = true;
    } else {
      _activeDialogue = [l1T5ClosingDialogue];
    }
    final player = _player;
    if (player != null) _miaCharacter?.facePosition(player.center);
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void _openMrCruzDialogue() {
    final player = _player;
    if (player != null) _schoolTeacherCharacter?.facePosition(player.center);
    if (!_levelTwoAttendanceProgress.completed) {
      if (_levelTwoAttendanceProgress.introSeen) {
        lockedDoorMessage.value = l2T1GoToComputerHint;
        return;
      }
      _activeAttendanceDialogueTask = 1;
      _activeDialogue = l2T1IntroDialogue;
    } else if (!_levelTwoAttendanceTask2Progress.completed) {
      if (_levelTwoAttendanceTask2Progress.introSeen) {
        lockedDoorMessage.value = l2T2GoToComputerHint;
        return;
      }
      _activeAttendanceDialogueTask = 2;
      _activeDialogue = l2T2IntroDialogue;
    } else if (!_levelTwoAttendanceTask3Progress.completed) {
      if (_levelTwoAttendanceTask3Progress.introSeen) {
        lockedDoorMessage.value = l2T3GoToComputerHint;
        return;
      }
      _activeAttendanceDialogueTask = 3;
      _activeDialogue = l2T3IntroDialogue;
    } else if (!_levelTwoAttendanceTask4Progress.completed) {
      if (_levelTwoAttendanceTask4Progress.introSeen) {
        lockedDoorMessage.value = l2T4GoToComputerHint;
        return;
      }
      _activeAttendanceDialogueTask = 4;
      _activeDialogue = l2T4IntroDialogue;
    } else if (!_levelTwoAttendanceTask5Progress.completed) {
      if (_levelTwoAttendanceTask5Progress.introSeen) {
        lockedDoorMessage.value = l2T5GoToComputerHint;
        return;
      }
      _activeAttendanceDialogueTask = 5;
      _activeDialogue = l2T5IntroDialogue;
    } else {
      if (_levelTwoAttendanceTask5Progress.testCompleted) {
        lockedDoorMessage.value = l2LevelCompleteHint;
        return;
      }
      _activeDialogue = l2T5FinalTestDialogue;
      _isShowingL2FinalTestIntro = true;
    }
    onDialogueRequested?.call('mr_cruz');
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void _openMsSantosDialogue() {
    final player = _player;
    if (player != null) _schoolTeacherCharacter?.facePosition(player.center);
    if (!_levelFourGradesTask1Progress.completed) {
      if (_levelFourGradesTask1Progress.introSeen) {
        lockedDoorMessage.value = l4T1GoToComputerHint;
        return;
      }
      _activeGradeDialogueTask = 1;
      _activeDialogue = l4T1IntroDialogue;
    } else if (!_levelFourGradesTask2Progress.completed) {
      if (_levelFourGradesTask2Progress.introSeen) {
        lockedDoorMessage.value = l4T2GoToComputerHint;
        return;
      }
      _activeGradeDialogueTask = 2;
      _activeDialogue = l4T2IntroDialogue;
    } else if (!_levelFourGradesTask3Progress.completed) {
      if (_levelFourGradesTask3Progress.introSeen) {
        lockedDoorMessage.value = l4T3GoToComputerHint;
        return;
      }
      _activeGradeDialogueTask = 3;
      _activeDialogue = l4T3IntroDialogue;
    } else if (!_levelFourGradesTask4Progress.completed) {
      if (_levelFourGradesTask4Progress.introSeen) {
        lockedDoorMessage.value = l4T4GoToComputerHint;
        return;
      }
      _activeGradeDialogueTask = 4;
      _activeDialogue = l4T4IntroDialogue;
    } else if (!_levelFourGradesTask5Progress.completed) {
      if (_levelFourGradesTask5Progress.introSeen) {
        lockedDoorMessage.value = l4T5GoToComputerHint;
        return;
      }
      _activeGradeDialogueTask = 5;
      _activeDialogue = l4T5IntroDialogue;
    } else if (_levelFourGradesTask5Progress.testCompleted) {
      lockedDoorMessage.value = l4LevelCompleteHint;
      return;
    } else {
      _isShowingL4FinalTestIntro = true;
      _activeDialogue = l4FinalTestIntroDialogue;
    }
    onDialogueRequested?.call('ms_santos');
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void _openDrReyesDialogue() {
    final player = _player;
    if (player != null) _clinicDoctorCharacter?.facePosition(player.center);
    if (!_levelThreeClinicProgress.completed) {
      if (_levelThreeClinicProgress.introSeen) {
        lockedDoorMessage.value = l3T1GoToComputerHint;
        return;
      }
      _activeClinicDialogueTask = 1;
      _activeDialogue = l3T1IntroDialogue;
    } else if (!_levelThreeClinicTask2Progress.completed) {
      if (_levelThreeClinicTask2Progress.introSeen) {
        lockedDoorMessage.value = l3T2GoToComputerHint;
        return;
      }
      _activeClinicDialogueTask = 2;
      _activeDialogue = l3T2IntroDialogue;
    } else if (!_levelThreeClinicTask3Progress.completed) {
      if (_levelThreeClinicTask3Progress.introSeen) {
        lockedDoorMessage.value = l3T3GoToComputerHint;
        return;
      }
      _activeClinicDialogueTask = 3;
      _activeDialogue = l3T3IntroDialogue;
    } else if (!_levelThreeClinicTask4Progress.completed) {
      if (_levelThreeClinicTask4Progress.introSeen) {
        lockedDoorMessage.value = l3T4GoToComputerHint;
        return;
      }
      _activeClinicDialogueTask = 4;
      _activeDialogue = l3T4IntroDialogue;
    } else if (!_levelThreeClinicTask5Progress.completed) {
      if (_levelThreeClinicTask5Progress.introSeen) {
        lockedDoorMessage.value = l3T5GoToComputerHint;
        return;
      }
      _activeClinicDialogueTask = 5;
      _activeDialogue = l3T5IntroDialogue;
    } else if (!_levelThreeClinicTask6Progress.completed) {
      if (_levelThreeClinicTask6Progress.introSeen) {
        lockedDoorMessage.value = l3T6GoToComputerHint;
        return;
      }
      _activeClinicDialogueTask = 6;
      _activeDialogue = l3T6IntroDialogue;
    } else if (_levelThreeClinicTask6Progress.testCompleted) {
      lockedDoorMessage.value = l3LevelCompleteHint;
      return;
    } else {
      _activeDialogue = l3FinalTestIntroDialogue;
      _isShowingL3FinalTestIntro = true;
    }
    onDialogueRequested?.call('dr_reyes');
    pauseEngine();
    showOverlay('miaDialogue');
  }

  static const _finishClinicFirstMessage =
      'Finish Level 3 first: go to the clinic and help Dr. Reyes.';

  /// The quest journal outside the task rooms: every level in order, with
  /// where to go next.
  void _showStoryJournal() {
    final current = storyLevelNumber;
    final level = storyLevel(current);
    objectiveHint.value = level.goHint;
    hudLevel.value = current;
    tutorialPcMarkerVisible.value = false;
    taskPcMarkerVisible.value = false;
    taskGuideEntries.value = [
      for (final story in storyLevels)
        TaskGuideEntry(
          title: 'Level ${story.number} · ${story.place}',
          description: isLevelDone(story.number)
              ? 'Level complete.'
              : story.number == current
              ? story.goHint
              : !story.available
              ? 'Coming soon.'
              : 'Unlocks after Level ${story.number - 1}.',
          status: isLevelDone(story.number)
              ? TaskGuideStatus.complete
              : story.number == current && story.available
              ? TaskGuideStatus.active
              : TaskGuideStatus.locked,
        ),
    ];
  }

  void _openBuildingLevelDialogue() {
    final level = buildingLevelsByMap[_activeMapName];
    if (level == null) return;
    final currentIndex = level.tasks.indexWhere(
      (task) => !_buildingTaskProgress[task.puzzle.id]!.completed,
    );
    if (currentIndex < 0) {
      final lastProgress = _buildingTaskProgress[level.tasks.last.puzzle.id]!;
      if (lastProgress.testCompleted) {
        lockedDoorMessage.value = needsBoarding
            ? boardingHintOn(_activeMapName)
            : level.levelCompleteHint;
        return;
      }
      _activeBuildingDialogueLevel = level.number;
      _isShowingBuildingFinalTestIntro = true;
      _activeDialogue = level.finalTestIntroDialogue;
    } else {
      final task = level.tasks[currentIndex];
      final progress = _buildingTaskProgress[task.puzzle.id]!;
      if (progress.introSeen) {
        lockedDoorMessage.value = task.computerHint;
        return;
      }
      _activeBuildingDialogueLevel = level.number;
      _activeBuildingDialogueTask = currentIndex + 1;
      _activeDialogue = task.introDialogue;
    }
    lockedDoorMessage.value = null;
    pauseEngine();
    showOverlay('miaDialogue');
  }

  void _openBuildingLevelPuzzle() {
    final level = buildingLevelsByMap[_activeMapName];
    if (level == null) return;
    final taskIndex = level.tasks.indexWhere(
      (candidate) => !_buildingTaskProgress[candidate.puzzle.id]!.completed,
    );
    if (taskIndex < 0) {
      final lastProgress = _buildingTaskProgress[level.tasks.last.puzzle.id]!;
      lockedDoorMessage.value = lastProgress.testCompleted
          ? needsBoarding
                ? boardingHintOn(_activeMapName)
                : level.levelCompleteHint
          : level.finalTestHint;
      return;
    }
    final task = level.tasks[taskIndex];
    final progress = _buildingTaskProgress[task.puzzle.id]!;
    if (!progress.introSeen) {
      lockedDoorMessage.value = task.talkHint;
      return;
    }
    lockedDoorMessage.value = null;
    _activePuzzleId = task.puzzle.id;
    onPuzzleRequested?.call(task.puzzle.id.toLowerCase());
    pauseEngine();
    showOverlay('puzzle');
  }

  BuildingLevelContent _buildingLevel(int levelNumber) =>
      buildingLevels.singleWhere((level) => level.number == levelNumber);

  String _buildingFinalTestOverlayName(int levelNumber) =>
      'level${switch (levelNumber) {
        5 => 'Five',
        6 => 'Six',
        7 => 'Seven',
        8 => 'Eight',
        9 => 'Nine',
        10 => 'Ten',
        _ => throw ArgumentError.value(levelNumber, 'levelNumber'),
      }}FinalTest';

  bool _buildingNpcMarkerVisible(String mapName) {
    final level = buildingLevelsByMap[mapName];
    if (level == null) return false;
    final currentIndex = level.tasks.indexWhere(
      (task) => !_buildingTaskProgress[task.puzzle.id]!.completed,
    );
    if (currentIndex >= 0) {
      return !_buildingTaskProgress[level.tasks[currentIndex].puzzle.id]!
          .introSeen;
    }
    return !_buildingTaskProgress[level.tasks.last.puzzle.id]!.testCompleted;
  }

  bool _buildingPcMarkerVisible(String mapName) {
    final level = buildingLevelsByMap[mapName];
    if (level == null) return false;
    final currentIndex = level.tasks.indexWhere(
      (task) => !_buildingTaskProgress[task.puzzle.id]!.completed,
    );
    return currentIndex >= 0 &&
        _buildingTaskProgress[level.tasks[currentIndex].puzzle.id]!.introSeen;
  }

  void _updateBuildingLevelHints(BuildingLevelContent level) {
    final currentIndex = level.tasks.indexWhere(
      (task) => !_buildingTaskProgress[task.puzzle.id]!.completed,
    );
    final finalProgress = _buildingTaskProgress[level.tasks.last.puzzle.id]!;
    objectiveHint.value = currentIndex >= 0
        ? _buildingTaskProgress[level.tasks[currentIndex].puzzle.id]!.introSeen
              ? level.tasks[currentIndex].computerHint
              : level.tasks[currentIndex].talkHint
        : finalProgress.testCompleted
        ? level.levelCompleteHint
        : level.finalTestHint;
    hudLevel.value = level.number;
    tutorialPcMarkerVisible.value = false;
    taskPcMarkerVisible.value = _buildingPcMarkerVisible(level.mapName);
    taskGuideEntries.value = [
      for (var index = 0; index < level.tasks.length; index++)
        _buildingTaskGuideEntry(level, index, currentIndex),
      if (currentIndex < 0)
        TaskGuideEntry(
          title: 'L${level.number}-END · Final program test',
          description: finalProgress.testCompleted
              ? 'Level complete.'
              : 'Talk to ${level.managerName} to run the final test.',
          status: finalProgress.testCompleted
              ? TaskGuideStatus.complete
              : TaskGuideStatus.active,
        ),
    ];
    for (final zone in _mapComponents.whereType<InteractZone>()) {
      if (zone.action == level.pcObjectId) {
        zone.setTaskMarkerVisible(taskPcMarkerVisible.value);
      } else if (zone.action == level.npcObjectId) {
        zone.setTaskMarkerVisible(_buildingNpcMarkerVisible(level.mapName));
      }
    }
  }

  TaskGuideEntry _buildingTaskGuideEntry(
    BuildingLevelContent level,
    int index,
    int currentIndex,
  ) {
    final task = level.tasks[index];
    final progress = _buildingTaskProgress[task.puzzle.id]!;
    final description = progress.completed
        ? 'Task complete.'
        : index > currentIndex
        ? 'Complete Task $index to unlock this task.'
        : progress.introSeen
        ? 'Go to the ${_buildingPlaceName(level)} computer to finish Task ${index + 1}.'
        : 'Talk to ${level.managerName} to get started.';
    return TaskGuideEntry(
      title: 'L${level.number}-T${index + 1} · ${task.puzzle.fileName}',
      description: description,
      status: progress.completed
          ? TaskGuideStatus.complete
          : index == currentIndex
          ? TaskGuideStatus.active
          : TaskGuideStatus.locked,
    );
  }

  String _buildingPlaceName(BuildingLevelContent level) =>
      switch (level.number) {
        5 => 'library',
        6 => 'water-station',
        7 => 'store',
        8 => 'reception',
        9 => 'ticket office',
        10 => 'airport office',
        _ => throw ArgumentError.value(level.number, 'level'),
      };

  void _openPuzzle() {
    if (!_levelOneProgress.completed) {
      if (!_levelOneProgress.introSeen) {
        lockedDoorMessage.value = l1T1TalkToMiaFirstMessage;
        return;
      }
      _activePuzzleId = l1T1Puzzle.id;
      onPuzzleRequested?.call(l1T1Puzzle.id.toLowerCase());
    } else if (!_levelTwoProgress.completed) {
      if (!_levelTwoProgress.introSeen) {
        lockedDoorMessage.value = l1T2TalkToMiaFirstMessage;
        return;
      }
      _activePuzzleId = l1T2Puzzle.id;
      onPuzzleRequested?.call(l1T2Puzzle.id.toLowerCase());
    } else if (!_levelThreeProgress.completed) {
      if (!_levelThreeProgress.introSeen) {
        lockedDoorMessage.value = l1T3TalkToMiaFirstMessage;
        return;
      }
      _activePuzzleId = l1T3Puzzle.id;
      onPuzzleRequested?.call(l1T3Puzzle.id.toLowerCase());
    } else if (!_levelFourProgress.completed) {
      if (!_levelFourProgress.introSeen) {
        lockedDoorMessage.value = l1T4TalkToMiaFirstMessage;
        return;
      }
      _activePuzzleId = l1T4Puzzle.id;
      onPuzzleRequested?.call(l1T4Puzzle.id.toLowerCase());
    } else if (_levelFiveProgress.completed) {
      lockedDoorMessage.value = l1T5TaskAlreadyCompletedMessage;
      return;
    } else {
      if (!_levelFiveProgress.introSeen) {
        lockedDoorMessage.value = l1T5TalkToMiaFirstMessage;
        return;
      }
      _activePuzzleId = l1T5Puzzle.id;
      onPuzzleRequested?.call(l1T5Puzzle.id.toLowerCase());
    }
    pauseEngine();
    showOverlay('puzzle');
  }

  void _updateObjectiveHints() {
    _updateLevelHints();
    final boarding = needsBoarding;
    if (freeWalk) {
      objectiveHint.value = freeWalkHint;
      taskGuideEntries.value = const [
        TaskGuideEntry(
          title: freeWalkTitle,
          description: freeWalkDescription,
          status: TaskGuideStatus.complete,
        ),
      ];
    } else if (boarding) {
      final hint = boardingHintOn(_activeMapName);
      objectiveHint.value = hint;
      taskGuideEntries.value = [
        TaskGuideEntry(
          title: boardingGuideTitle,
          description: hint,
          status: TaskGuideStatus.active,
        ),
        ...taskGuideEntries.value,
      ];
    }
    guideTrail?.visible = boarding;
    for (final zone in _mapComponents.whereType<InteractZone>()) {
      if (zone.action == MapObjectIds.endingDoor) {
        zone.setTaskMarkerVisible(boarding);
      }
    }
  }

  /// The gold arrows on this map's floor; seen while [needsBoarding].
  GuideTrail? get guideTrail =>
      _mapComponents.whereType<GuideTrail>().firstOrNull;

  GuideTrail? _guideTrailFor(
    String mapName, {
    required Vector2 mapSize,
    required List<Rect> walls,
    required List<InteractZone> zones,
    required Player player,
  }) {
    final target = zones
        .where((zone) => zone.action == boardingRoute[mapName])
        .firstOrNull;
    if (target == null) return null;
    final area = target.toRect();
    return GuideTrail(
      playerFeet: () => player.footBounds,
      route: () => WalkingRoute(
        mapSize: Size(mapSize.x, mapSize.y),
        walls: walls,
        target: area,
        feetSize: const Size(playerFootHitboxWidth, playerFootHitboxHeight),
        reachable: Rect.fromLTRB(
          playerFootHitboxX + playerFootHitboxWidth / 2,
          playerFootHitboxY + playerFootHitboxHeight / 2,
          mapSize.x -
              _tileSize +
              playerFootHitboxX +
              playerFootHitboxWidth / 2,
          mapSize.y -
              _tileSize +
              playerFootHitboxY +
              playerFootHitboxHeight / 2,
        ),
      ),
    );
  }

  void _updateLevelHints() {
    if (_activeMapName == _homeMapName) {
      hudLevel.value = 1;
      final choiceMade = _flowProgress.tutorialChoiceMade;
      final tutorialComplete = _flowProgress.tutorialCompleted;
      objectiveHint.value = !choiceMade
          ? null
          : tutorialComplete
          ? intro_data.tutorialHeadOutHint
          : intro_data.tutorialGoToComputerHint;
      tutorialPcMarkerVisible.value = choiceMade && !tutorialComplete;
      taskPcMarkerVisible.value = false;
      taskGuideEntries.value = tutorialComplete
          ? const [
              TaskGuideEntry(
                title: 'Tutorial complete',
                description: 'You are ready to explore the town.',
                status: TaskGuideStatus.complete,
              ),
              TaskGuideEntry(
                title: 'Head out through the door',
                description: 'Follow the exit marker to continue.',
                status: TaskGuideStatus.active,
              ),
            ]
          : [
              TaskGuideEntry(
                title: 'Start your adventure',
                description:
                    objectiveHint.value ??
                    'Finish your introduction to get started.',
                status: TaskGuideStatus.active,
              ),
            ];
      for (final zone in _mapComponents.whereType<InteractZone>()) {
        if (zone.action == MapObjectIds.tutorialPc) {
          zone.setTaskMarkerVisible(tutorialPcMarkerVisible.value);
        }
      }
      return;
    }

    if (_isClinicMap) {
      hudLevel.value = 3;
      final taskOne = _levelThreeClinicProgress;
      final taskTwo = _levelThreeClinicTask2Progress;
      final taskThree = _levelThreeClinicTask3Progress;
      final taskFour = _levelThreeClinicTask4Progress;
      final taskFive = _levelThreeClinicTask5Progress;
      final taskSix = _levelThreeClinicTask6Progress;
      objectiveHint.value = !taskOne.completed
          ? taskOne.introSeen
                ? l3T1GoToComputerHint
                : l3T1TalkToDoctorHint
          : !taskTwo.completed
          ? taskTwo.introSeen
                ? l3T2GoToComputerHint
                : l3T2TalkToDoctorHint
          : !taskThree.completed
          ? taskThree.introSeen
                ? l3T3GoToComputerHint
                : l3T3TalkToDoctorHint
          : !taskFour.completed
          ? taskFour.introSeen
                ? l3T4GoToComputerHint
                : l3T4TalkToDoctorHint
          : !taskFive.completed
          ? taskFive.introSeen
                ? l3T5GoToComputerHint
                : l3T5TalkToDoctorHint
          : !taskSix.completed
          ? taskSix.introSeen
                ? l3T6GoToComputerHint
                : l3T6TalkToDoctorHint
          : taskSix.testCompleted
          ? l3LevelCompleteHint
          : l3FinalTestHint;
      tutorialPcMarkerVisible.value = false;
      taskPcMarkerVisible.value = !taskOne.completed
          ? taskOne.introSeen
          : !taskTwo.completed
          ? taskTwo.introSeen
          : !taskThree.completed
          ? taskThree.introSeen
          : !taskFour.completed
          ? taskFour.introSeen
          : !taskFive.completed
          ? taskFive.introSeen
          : taskSix.introSeen && !taskSix.completed;
      taskGuideEntries.value = [
        TaskGuideEntry(
          title: 'L3-T1 · appointment_functions.h',
          description: taskOne.completed
              ? 'Task complete.'
              : taskOne.introSeen
              ? 'Go to the clinic computer to finish Task 1.'
              : 'Talk to Dr. Reyes to get started.',
          status: taskOne.completed
              ? TaskGuideStatus.complete
              : TaskGuideStatus.active,
        ),
        TaskGuideEntry(
          title: 'L3-T2 · bookAppointment()',
          description: taskTwo.completed
              ? 'Task complete.'
              : !taskOne.completed
              ? 'Complete Task 1 to unlock this task.'
              : taskTwo.introSeen
              ? 'Go to the clinic computer to finish Task 2.'
              : 'Talk to Dr. Reyes to get started.',
          status: taskTwo.completed
              ? TaskGuideStatus.complete
              : taskOne.completed
              ? TaskGuideStatus.active
              : TaskGuideStatus.locked,
        ),
        TaskGuideEntry(
          title: 'L3-T3 · viewAppointments()',
          description: taskThree.completed
              ? 'Task complete.'
              : !taskTwo.completed
              ? 'Complete Task 2 to unlock this task.'
              : taskThree.introSeen
              ? 'Go to the clinic computer to finish Task 3.'
              : 'Talk to Dr. Reyes to get started.',
          status: taskThree.completed
              ? TaskGuideStatus.complete
              : taskTwo.completed
              ? TaskGuideStatus.active
              : TaskGuideStatus.locked,
        ),
        TaskGuideEntry(
          title: 'L3-T4 · searchAppointment()',
          description: taskFour.completed
              ? 'Task complete.'
              : !taskThree.completed
              ? 'Complete Task 3 to unlock this task.'
              : taskFour.introSeen
              ? 'Go to the clinic computer to finish Task 4.'
              : 'Talk to Dr. Reyes to get started.',
          status: taskFour.completed
              ? TaskGuideStatus.complete
              : taskThree.completed
              ? TaskGuideStatus.active
              : TaskGuideStatus.locked,
        ),
        TaskGuideEntry(
          title: 'L3-T5 · cancelAppointment()',
          description: taskFive.completed
              ? 'Task complete.'
              : !taskFour.completed
              ? 'Complete Task 4 to unlock this task.'
              : taskFive.introSeen
              ? 'Go to the clinic computer to finish Task 5.'
              : 'Talk to Dr. Reyes to get started.',
          status: taskFive.completed
              ? TaskGuideStatus.complete
              : taskFour.completed
              ? TaskGuideStatus.active
              : TaskGuideStatus.locked,
        ),
        TaskGuideEntry(
          title: 'L3-T6 · main.c',
          description: taskSix.completed
              ? 'Task complete.'
              : !taskFive.completed
              ? 'Complete Task 5 to unlock this task.'
              : taskSix.introSeen
              ? 'Go to the clinic computer to finish Task 6.'
              : 'Talk to Dr. Reyes to get started.',
          status: taskSix.completed
              ? TaskGuideStatus.complete
              : taskFive.completed
              ? TaskGuideStatus.active
              : TaskGuideStatus.locked,
        ),
      ];
      for (final zone in _mapComponents.whereType<InteractZone>()) {
        if (zone.action == MapObjectIds.clinicComputer) {
          zone.setTaskMarkerVisible(taskPcMarkerVisible.value);
        }
      }
      return;
    }

    if (_isSchoolMap) {
      final taskOne = _levelTwoAttendanceProgress;
      final taskTwo = _levelTwoAttendanceTask2Progress;
      final taskThree = _levelTwoAttendanceTask3Progress;
      final taskFour = _levelTwoAttendanceTask4Progress;
      final taskFive = _levelTwoAttendanceTask5Progress;
      final currentIntroSeen = !taskOne.completed
          ? taskOne.introSeen
          : !taskTwo.completed
          ? taskTwo.introSeen
          : !taskThree.completed
          ? taskThree.introSeen
          : !taskFour.completed
          ? taskFour.introSeen
          : taskFive.introSeen;
      final currentCompleted =
          taskOne.completed &&
          taskTwo.completed &&
          taskThree.completed &&
          taskFour.completed &&
          taskFive.completed;
      final levelTwoComplete = taskFive.testCompleted;
      if (levelTwoComplete && enforceLevelOrder && !isLevelDone(3)) {
        // Level 3 (the clinic) comes before Ms. Santos's Level 4.
        _showStoryJournal();
        for (final zone in _mapComponents.whereType<InteractZone>()) {
          if (zone.action == MapObjectIds.schoolPc ||
              zone.action == MapObjectIds.schoolPcLevel4 ||
              zone.action == MapObjectIds.schoolTeacherLevel4Character) {
            zone.setTaskMarkerVisible(false);
          }
        }
        return;
      }
      hudLevel.value = levelTwoComplete ? 4 : 2;
      final gradeTaskOne = _levelFourGradesTask1Progress;
      final gradeTaskTwo = _levelFourGradesTask2Progress;
      final gradeTaskThree = _levelFourGradesTask3Progress;
      final gradeTaskFour = _levelFourGradesTask4Progress;
      final gradeTaskFive = _levelFourGradesTask5Progress;
      objectiveHint.value = levelTwoComplete
          ? !gradeTaskOne.completed
                ? gradeTaskOne.introSeen
                      ? l4T1GoToComputerHint
                      : l4T1TalkToTeacherHint
                : !gradeTaskTwo.completed
                ? gradeTaskTwo.introSeen
                      ? l4T2GoToComputerHint
                      : l4T2TalkToTeacherHint
                : !gradeTaskThree.completed
                ? gradeTaskThree.introSeen
                      ? l4T3GoToComputerHint
                      : l4T3TalkToTeacherHint
                : !gradeTaskFour.completed
                ? gradeTaskFour.introSeen
                      ? l4T4GoToComputerHint
                      : l4T4TalkToTeacherHint
                : !gradeTaskFive.completed
                ? gradeTaskFive.introSeen
                      ? l4T5GoToComputerHint
                      : l4T5TalkToTeacherHint
                : gradeTaskFive.testCompleted
                ? l4LevelCompleteHint
                : l4FinalTestHint
          : !taskOne.completed
          ? currentIntroSeen
                ? l2T1GoToComputerHint
                : l2T1TalkToMrCruzHint
          : !taskTwo.completed
          ? currentIntroSeen
                ? l2T2GoToComputerHint
                : l2T1TalkToMrCruzHint
          : !taskThree.completed
          ? currentIntroSeen
                ? l2T3GoToComputerHint
                : l2T1TalkToMrCruzHint
          : !taskFour.completed
          ? currentIntroSeen
                ? l2T4GoToComputerHint
                : l2T1TalkToMrCruzHint
          : !taskFive.completed
          ? currentIntroSeen
                ? l2T5GoToComputerHint
                : l2T1TalkToMrCruzHint
          : taskFive.testCompleted
          ? l2LevelCompleteHint
          : l2T5TaskCompleteHint;
      taskPcMarkerVisible.value = levelTwoComplete
          ? !gradeTaskOne.completed
                ? gradeTaskOne.introSeen
                : !gradeTaskTwo.completed
                ? gradeTaskTwo.introSeen
                : !gradeTaskThree.completed
                ? gradeTaskThree.introSeen
                : !gradeTaskFour.completed
                ? gradeTaskFour.introSeen
                : gradeTaskFive.introSeen && !gradeTaskFive.completed
          : currentIntroSeen && !currentCompleted;
      taskGuideEntries.value = [
        // Only the level being played: Level 4's tasks stay hidden while
        // the player is still on Level 2 in the same school.
        if (!levelTwoComplete) ...[
          TaskGuideEntry(
            title: 'L2-T1 · Attendance header',
            description: taskOne.completed
                ? 'Task complete.'
                : taskOne.introSeen
                ? 'Go to Mr. Cruz’s computer to finish Task 1.'
                : 'Talk to Mr. Cruz to get started.',
            status: taskOne.completed
                ? TaskGuideStatus.complete
                : TaskGuideStatus.active,
          ),
          TaskGuideEntry(
            title: 'L2-T2 · Add a student',
            description: taskTwo.completed
                ? 'Task complete.'
                : !taskOne.completed
                ? 'Complete Task 1 to unlock this task.'
                : taskTwo.introSeen
                ? 'Go to Mr. Cruz’s computer to finish Task 2.'
                : 'Talk to Mr. Cruz to get started.',
            status: taskTwo.completed
                ? TaskGuideStatus.complete
                : taskOne.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
          TaskGuideEntry(
            title: 'L2-T3 · View report',
            description: taskThree.completed
                ? 'Task complete.'
                : !taskTwo.completed
                ? 'Complete Task 2 to unlock this task.'
                : taskThree.introSeen
                ? 'Go to Mr. Cruz’s computer to finish Task 3.'
                : 'Talk to Mr. Cruz to get started.',
            status: taskThree.completed
                ? TaskGuideStatus.complete
                : taskTwo.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
          TaskGuideEntry(
            title: 'L2-T4 · Mark attendance',
            description: taskFour.completed
                ? 'Task complete.'
                : !taskThree.completed
                ? 'Complete Task 3 to unlock this task.'
                : taskFour.introSeen
                ? 'Go to Mr. Cruz’s computer to finish Task 4.'
                : 'Talk to Mr. Cruz to get started.',
            status: taskFour.completed
                ? TaskGuideStatus.complete
                : taskThree.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
          TaskGuideEntry(
            title: 'L2-T5 · main.c',
            description: taskFive.testCompleted
                ? 'Level 2 complete.'
                : taskFive.completed
                ? 'Talk to Mr. Cruz to test the complete program.'
                : !taskFour.completed
                ? 'Complete Task 4 to unlock this task.'
                : taskFive.introSeen
                ? 'Go to Mr. Cruz’s computer to finish Task 5.'
                : 'Talk to Mr. Cruz to get started.',
            status: taskFive.completed
                ? TaskGuideStatus.complete
                : taskFour.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
        ] else ...[
          TaskGuideEntry(
            title: 'L4-T1 · grade_functions.h',
            description: gradeTaskOne.completed
                ? 'Task complete.'
                : !levelTwoComplete
                ? 'Complete Level 2 to unlock this task.'
                : gradeTaskOne.introSeen
                ? 'Go to Ms. Santos’s computer to finish Task 1.'
                : 'Talk to Ms. Santos to get started.',
            status: gradeTaskOne.completed
                ? TaskGuideStatus.complete
                : levelTwoComplete
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
          TaskGuideEntry(
            title: 'L4-T2 · grade_functions.c',
            description: gradeTaskTwo.completed
                ? 'Task complete.'
                : !levelTwoComplete
                ? 'Complete Level 2 to unlock this task.'
                : !gradeTaskOne.completed
                ? 'Complete Task 1 to unlock this task.'
                : gradeTaskTwo.introSeen
                ? 'Go to Ms. Santos’s computer to finish Task 2.'
                : 'Talk to Ms. Santos to get started.',
            status: gradeTaskTwo.completed
                ? TaskGuideStatus.complete
                : levelTwoComplete && gradeTaskOne.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
          TaskGuideEntry(
            title: 'L4-T3 · viewGrades()',
            description: gradeTaskThree.completed
                ? 'Task complete.'
                : !levelTwoComplete
                ? 'Complete Level 2 to unlock this task.'
                : !gradeTaskOne.completed || !gradeTaskTwo.completed
                ? 'Complete Tasks 1 and 2 to unlock this task.'
                : gradeTaskThree.introSeen
                ? 'Go to Ms. Santos’s computer to finish Task 3.'
                : 'Talk to Ms. Santos to get started.',
            status: gradeTaskThree.completed
                ? TaskGuideStatus.complete
                : levelTwoComplete &&
                      gradeTaskOne.completed &&
                      gradeTaskTwo.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
          TaskGuideEntry(
            title: 'L4-T4 · showSummary()',
            description: gradeTaskFour.completed
                ? 'Task complete.'
                : !levelTwoComplete
                ? 'Complete Level 2 to unlock this task.'
                : !gradeTaskOne.completed ||
                      !gradeTaskTwo.completed ||
                      !gradeTaskThree.completed
                ? 'Complete Tasks 1, 2, and 3 to unlock this task.'
                : gradeTaskFour.introSeen
                ? 'Go to Ms. Santos’s computer to finish Task 4.'
                : 'Talk to Ms. Santos to get started.',
            status: gradeTaskFour.completed
                ? TaskGuideStatus.complete
                : levelTwoComplete &&
                      gradeTaskOne.completed &&
                      gradeTaskTwo.completed &&
                      gradeTaskThree.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
          TaskGuideEntry(
            title: 'L4-T5 · main.c',
            description: gradeTaskFive.testCompleted
                ? 'Level 4 complete.'
                : gradeTaskFive.completed
                ? 'Talk to Ms. Santos to test the complete program.'
                : !levelTwoComplete
                ? 'Complete Level 2 to unlock this task.'
                : !gradeTaskOne.completed ||
                      !gradeTaskTwo.completed ||
                      !gradeTaskThree.completed ||
                      !gradeTaskFour.completed
                ? 'Complete Tasks 1–4 to unlock this task.'
                : gradeTaskFive.introSeen
                ? 'Go to Ms. Santos’s computer to finish Task 5.'
                : 'Talk to Ms. Santos to get started.',
            status: gradeTaskFive.completed
                ? TaskGuideStatus.complete
                : levelTwoComplete &&
                      gradeTaskOne.completed &&
                      gradeTaskTwo.completed &&
                      gradeTaskThree.completed &&
                      gradeTaskFour.completed
                ? TaskGuideStatus.active
                : TaskGuideStatus.locked,
          ),
        ],
      ];
      for (final zone in _mapComponents.whereType<InteractZone>()) {
        if (zone.action == MapObjectIds.schoolPc ||
            zone.action == MapObjectIds.schoolPcLevel4) {
          zone.setTaskMarkerVisible(
            zone.action == _activeSchoolPc && taskPcMarkerVisible.value,
          );
        } else if (zone.action == MapObjectIds.schoolTeacherLevel4Character) {
          zone.setTaskMarkerVisible(
            levelTwoComplete &&
                (!gradeTaskOne.completed
                    ? !gradeTaskOne.introSeen
                    : !gradeTaskTwo.completed
                    ? !gradeTaskTwo.introSeen
                    : !gradeTaskThree.completed
                    ? !gradeTaskThree.introSeen
                    : !gradeTaskFour.completed
                    ? !gradeTaskFour.introSeen
                    : !gradeTaskFive.completed && !gradeTaskFive.introSeen),
          );
        }
      }
      return;
    }

    final buildingLevel = buildingLevelsByMap[_activeMapName];
    if (buildingLevel != null) {
      _updateBuildingLevelHints(buildingLevel);
      return;
    }

    if (!_isTaskRoom) {
      _showStoryJournal();
      return;
    }

    tutorialPcMarkerVisible.value = false;
    hudLevel.value = 1;
    final (
      completed,
      introSeen,
      talkHint,
      goHint,
      doneHint,
    ) = !_levelOneProgress.completed
        ? (
            _levelOneProgress.completed,
            _levelOneProgress.introSeen,
            l1T1TalkToMiaHint,
            l1T1GoToComputerHint,
            l1T1TaskCompleteHint,
          )
        : !_levelTwoProgress.completed
        ? (
            _levelTwoProgress.completed,
            _levelTwoProgress.introSeen,
            l1T2TalkToMiaHint,
            l1T2GoToComputerHint,
            l1T2TaskCompleteHint,
          )
        : !_levelThreeProgress.completed
        ? (
            _levelThreeProgress.completed,
            _levelThreeProgress.introSeen,
            l1T3TalkToMiaHint,
            l1T3GoToComputerHint,
            l1T3TaskCompleteHint,
          )
        : !_levelFourProgress.completed
        ? (
            _levelFourProgress.completed,
            _levelFourProgress.introSeen,
            l1T4TalkToMiaHint,
            l1T4GoToComputerHint,
            l1T4TaskCompleteHint,
          )
        : (
            _levelFiveProgress.completed,
            _levelFiveProgress.introSeen,
            l1T5TalkToMiaHint,
            l1T5GoToComputerHint,
            l1T5TaskCompleteHint,
          );
    objectiveHint.value = completed
        ? doneHint
        : introSeen
        ? goHint
        : talkHint;
    taskGuideEntries.value = [
      _taskGuideEntry(
        title: 'Task 1 · Set up the task list',
        completed: _levelOneProgress.completed,
        unlocked: true,
        introSeen: _levelOneProgress.introSeen,
        taskNumber: 1,
      ),
      _taskGuideEntry(
        title: 'Task 2 · Add a task',
        completed: _levelTwoProgress.completed,
        unlocked: _levelOneProgress.completed,
        introSeen: _levelTwoProgress.introSeen,
        taskNumber: 2,
      ),
      _taskGuideEntry(
        title: 'Task 3 · View the task list',
        completed: _levelThreeProgress.completed,
        unlocked: _levelTwoProgress.completed,
        introSeen: _levelThreeProgress.introSeen,
        taskNumber: 3,
      ),
      _taskGuideEntry(
        title: 'Task 4 · Fix the task index bug',
        completed: _levelFourProgress.completed,
        unlocked: _levelThreeProgress.completed,
        introSeen: _levelFourProgress.introSeen,
        taskNumber: 4,
      ),
      _taskGuideEntry(
        title: 'Task 5 · Build the main menu',
        completed: _levelFiveProgress.completed,
        unlocked: _levelFourProgress.completed,
        introSeen: _levelFiveProgress.introSeen,
        taskNumber: 5,
      ),
    ];
    final showMarker = introSeen && !completed;
    taskPcMarkerVisible.value = showMarker;
    for (final zone in _mapComponents.whereType<InteractZone>()) {
      if (zone.action == MapObjectIds.miaPc) {
        zone.setTaskMarkerVisible(showMarker);
      }
    }
  }

  TaskGuideEntry _taskGuideEntry({
    required String title,
    required bool completed,
    required bool unlocked,
    required bool introSeen,
    required int taskNumber,
  }) {
    if (completed) {
      return TaskGuideEntry(
        title: title,
        description: 'Task complete.',
        status: TaskGuideStatus.complete,
      );
    }
    if (!unlocked) {
      return TaskGuideEntry(
        title: title,
        description: 'Complete the previous task to unlock this one.',
        status: TaskGuideStatus.locked,
      );
    }
    return TaskGuideEntry(
      title: title,
      description: introSeen
          ? 'Go to the computer and finish Task $taskNumber.'
          : 'Talk to Mia to get started.',
      status: TaskGuideStatus.active,
    );
  }

  Future<void> toggleOutfit() async {
    await setOutfit(
      player.outfit == PlayerOutfit.male
          ? PlayerOutfit.female
          : PlayerOutfit.male,
    );
  }

  Future<void> setOutfit(PlayerOutfit outfit) async {
    final sheets = await _loadOutfit(outfit);
    player.setOutfit(outfit, sheets);
    avatarImages.value = [_avatarImage(sheets)];
  }

  static List<Rect> collisionBoundsFromMap(
    TiledMap map, {
    String mapName = 'Tiled map',
  }) {
    final layers = map.layers
        .whereType<ObjectGroup>()
        .where((objectGroup) => objectGroup.name == 'collision')
        .toList(growable: false);
    if (layers.length != 1) {
      throw StateError(
        'Map "$mapName" must contain exactly one "collision" object layer; '
        'found ${layers.length}.',
      );
    }
    final layer = layers.single;

    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    final bounds = layer.objects
        .where(
          (object) =>
              object.name != MapObjectIds.townSpawn &&
              object.width > 0 &&
              object.height > 0,
        )
        .map((object) {
          if (!object.isRectangle || object.rotation != 0) {
            throw FormatException(
              'Collision object ${object.id} in "$mapName" must be an '
              'unrotated rectangle.',
            );
          }
          return Rect.fromLTWH(
            object.x * xScale,
            object.y * yScale,
            object.width * xScale,
            object.height * yScale,
          );
        })
        .toList(growable: false);
    final miaLayers = map.layers.whereType<ObjectGroup>().where(
      (objectGroup) => objectGroup.name == 'girl',
    );
    if (miaLayers.isNotEmpty) {
      return [...bounds, miaCollisionBoundsFromMap(map, mapName: mapName)];
    }
    return bounds;
  }

  /// The spawn objects for [objectName]: the objects with that name, or
  /// else what a `PLAYER_SPAWN_POINT` layer holds (its point needs no name).
  static List<TiledObject> _spawnObjects(TiledMap map, String objectName) {
    final groups = map.layers.whereType<ObjectGroup>();
    final named = [
      for (final layer in groups)
        for (final object in layer.objects)
          if (object.name == objectName) object,
    ];
    if (named.isNotEmpty) return named;
    return [
      for (final layer in groups)
        if (layer.name.toLowerCase() == 'player_spawn_point') ...layer.objects,
    ];
  }

  static Vector2 playerSpawnFromMap(
    TiledMap map, {
    String objectName = MapObjectIds.townSpawn,
    String mapName = 'Tiled map',
  }) {
    final spawn = _spawnObjects(map, objectName);
    if (spawn.length != 1) {
      throw StateError(
        'Map "$mapName" must contain exactly one object named "$objectName"; '
        'found ${spawn.length}.',
      );
    }
    return Vector2(
      spawn.single.x * _tileSize / map.tileWidth,
      spawn.single.y * _tileSize / map.tileHeight,
    );
  }

  static Offset townDoorSpawnPointFromMap(
    TiledMap map, {
    required String doorName,
    String mapName = 'town_new.tmx',
  }) {
    final doors = map.layers
        .whereType<ObjectGroup>()
        .expand((layer) => layer.objects)
        .where((object) => object.name == doorName)
        .toList(growable: false);
    if (doors.length != 1 ||
        !doors.single.isRectangle ||
        doors.single.width <= 0 ||
        doors.single.height <= 0 ||
        doors.single.rotation != 0) {
      throw StateError(
        'Map "$mapName" must contain exactly one unrotated rectangular '
        '"$doorName" object; found ${doors.length}.',
      );
    }
    final door = doors.single;
    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    final mapHeight = map.height * _tileSize;
    final below = (door.y + door.height) * yScale + _doorExitGap;
    // A door on the bottom edge of the map (a road out of town) has no room
    // below it, so the player comes back just above it instead.
    final y = below + _tileSize <= mapHeight
        ? below
        : door.y * yScale - _tileSize - _doorExitGap;
    return Offset(
      (door.x * xScale + (door.width * xScale - _tileSize) / 2).clamp(
        0,
        map.width * _tileSize - _tileSize,
      ),
      y.clamp(0, mapHeight - _tileSize),
    );
  }

  static Offset townDoor1SpawnPointFromMap(TiledMap map) =>
      townDoorSpawnPointFromMap(map, doorName: MapObjectIds.door1);

  static Map<String, Offset> townDoorSpawnPointsFromMap(
    TiledMap map, {
    String mapName = 'town_new.tmx',
  }) {
    final targetDoors = mapTriggerRegistry
        .where((route) => route.targetMap == MapNames.town)
        .map((route) => route.targetDoorId)
        .whereType<String>()
        .toSet();
    return Map.unmodifiable({
      for (final doorName in targetDoors)
        doorName: townDoorSpawnPointFromMap(
          map,
          doorName: doorName,
          mapName: mapName,
        ),
    });
  }

  static Vector2 miaPositionFromMap(
    TiledMap map, {
    String mapName = 'room_1_task_1.tmx',
  }) {
    final layers = map.layers
        .whereType<ObjectGroup>()
        .where((objectGroup) => objectGroup.name == 'girl')
        .toList(growable: false);
    if (layers.length != 1 || layers.single.objects.length != 1) {
      throw StateError(
        'Map "$mapName" must contain exactly one Mia marker in "girl"; '
        'found ${layers.fold<int>(0, (count, layer) => count + layer.objects.length)}.',
      );
    }
    final mia = layers.single.objects.single;
    return Vector2(
      mia.x * _tileSize / map.tileWidth,
      mia.y * _tileSize / map.tileHeight,
    );
  }

  /// Characters placed as tile objects in a map's `NPC` object layer, for
  /// maps that have no character code of their own (store, hotel, water
  /// station, library).
  Future<List<FacingCharacter>> _npcCharactersFromMap(TiledMap map) async {
    final characters = <FacingCharacter>[];
    final objects = map.layers
        .whereType<ObjectGroup>()
        .where((layer) => layer.name == 'NPC')
        .expand((layer) => layer.objects)
        .where((object) => object.gid != null && object.rotation == 0);
    for (final object in objects) {
      final gid = object.gid! & 0x1fffffff;
      final tileset = map.tilesetByTileGId(gid);
      final imageSource = tileset.image?.source;
      final columns = tileset.columns;
      final firstGid = tileset.firstGid;
      if (imageSource == null ||
          columns == null ||
          columns <= 0 ||
          firstGid == null) {
        continue;
      }
      // The image path is relative to the tileset file.
      final tilesetSource = tileset.source;
      final folder = tilesetSource == null || !tilesetSource.contains('/')
          ? ''
          : tilesetSource.substring(0, tilesetSource.lastIndexOf('/') + 1);
      final path = _normalizeAssetPath('$_imageDirectory$folder$imageSource');
      try {
        final image = await Images(prefix: '').load(path);
        final tileId = gid - firstGid;
        final xScale = _tileSize / map.tileWidth;
        final yScale = _tileSize / map.tileHeight;
        characters.add(
          FacingCharacter(
            position: Vector2(
              object.x * xScale,
              (object.y - object.height) * yScale,
            ),
            spriteSheet: SpriteSheet(
              image: image,
              srcSize: Vector2.all(_tileSize),
            ),
            initialRow: tileId ~/ columns,
            initialColumn: tileId % columns,
          )..priority = 1,
        );
      } on Object catch (error) {
        debugPrint('Warning: could not draw "${object.name}": $error');
      }
    }
    return characters;
  }

  /// Resolves `.` and `..` in an asset path.
  static String _normalizeAssetPath(String path) {
    final parts = <String>[];
    for (final part in path.split('/')) {
      if (part == '..') {
        if (parts.isNotEmpty) parts.removeLast();
      } else if (part.isNotEmpty && part != '.') {
        parts.add(part);
      }
    }
    return parts.join('/');
  }

  Future<FacingCharacter> _schoolTeacherFromMap(TiledMap map) async {
    final teacherObjectId = _levelTwoAttendanceTask5Progress.testCompleted
        ? MapObjectIds.schoolTeacherLevel4Character
        : MapObjectIds.schoolTeacherCharacter;
    final characters = map.layers
        .whereType<ObjectGroup>()
        .expand((layer) => layer.objects)
        .where((object) => object.name == teacherObjectId)
        .toList(growable: false);
    if (characters.length != 1 ||
        characters.single.gid == null ||
        characters.single.width <= 0 ||
        characters.single.height <= 0 ||
        characters.single.rotation != 0) {
      throw StateError(
        'Map "${tiledMapFileName(_schoolMapName)}" must contain exactly one '
        'unrotated tile object named "$teacherObjectId".',
      );
    }

    final character = characters.single;
    final gid = character.gid! & 0x1fffffff;
    final tilesets = map.tilesets
        .where((tileset) {
          final firstGid = tileset.firstGid;
          final tileCount = tileset.tileCount;
          return firstGid != null &&
              tileCount != null &&
              gid >= firstGid &&
              gid < firstGid + tileCount;
        })
        .toList(growable: false);
    if (tilesets.length != 1 ||
        tilesets.single.columns == null ||
        tilesets.single.columns! <= 0) {
      throw StateError(
        'Map "${tiledMapFileName(_schoolMapName)}" has no tileset for '
        '"${MapObjectIds.schoolTeacherCharacter}" tile $gid.',
      );
    }

    final tileset = tilesets.single;
    final tileId = gid - tileset.firstGid!;
    final spritePath =
        teacherObjectId == MapObjectIds.schoolTeacherLevel4Character
        ? _schoolTeacherLevel4SpritePath
        : _schoolTeacherSpritePath;
    final image = await Images(prefix: '').load(spritePath);
    final spriteSheet = SpriteSheet(
      image: image,
      srcSize: Vector2.all(_tileSize),
    );
    final columns = tileset.columns!;
    if (tileId >= spriteSheet.rows * spriteSheet.columns ||
        columns != spriteSheet.columns) {
      throw StateError(
        'Map "${tiledMapFileName(_schoolMapName)}" references tile $tileId '
        'outside the bundled school character sheet.',
      );
    }

    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    return FacingCharacter(
      position: Vector2(
        character.x * xScale,
        (character.y - character.height) * yScale,
      ),
      spriteSheet: spriteSheet,
      initialRow: tileId ~/ columns,
      initialColumn: tileId % columns,
    )..priority = 1;
  }

  Future<void> _refreshSchoolTeacher() async {
    if (!_isSchoolMap) return;
    final map = _loadedTiledMap;
    if (map == null) {
      throw StateError('The school map is not loaded.');
    }
    final previous = _schoolTeacherCharacter;
    final next = await _schoolTeacherFromMap(map);
    if (previous != null) {
      world.remove(previous);
      _mapComponents.remove(previous);
    }
    _schoolTeacherCharacter = next;
    _mapComponents.add(next);
    world.add(next);
  }

  Future<FacingCharacter> _clinicDoctorFromMap(TiledMap map) async {
    final characters = map.layers
        .whereType<ObjectGroup>()
        .expand((layer) => layer.objects)
        .where((object) => object.name == MapObjectIds.clinicDoctorCharacter)
        .toList(growable: false);
    if (characters.length != 1 ||
        characters.single.gid == null ||
        characters.single.width <= 0 ||
        characters.single.height <= 0 ||
        characters.single.rotation != 0) {
      throw StateError(
        'Map "${tiledMapFileName(MapNames.clinic)}" must contain exactly one '
        'unrotated tile object named '
        '"${MapObjectIds.clinicDoctorCharacter}".',
      );
    }

    final character = characters.single;
    final gid = character.gid! & 0x1fffffff;
    final tilesets = map.tilesets
        .where((tileset) {
          final firstGid = tileset.firstGid;
          final tileCount = tileset.tileCount;
          return firstGid != null &&
              tileCount != null &&
              gid >= firstGid &&
              gid < firstGid + tileCount;
        })
        .toList(growable: false);
    if (tilesets.length != 1 ||
        tilesets.single.columns == null ||
        tilesets.single.columns! <= 0) {
      throw StateError(
        'Map "${tiledMapFileName(MapNames.clinic)}" has no tileset for '
        '"${MapObjectIds.clinicDoctorCharacter}" tile $gid.',
      );
    }

    final tileset = tilesets.single;
    final tileId = gid - tileset.firstGid!;
    final image = await Images(prefix: '').load(_clinicDoctorSpritePath);
    final spriteSheet = SpriteSheet(
      image: image,
      srcSize: Vector2.all(_tileSize),
    );
    final columns = tileset.columns!;
    if (tileId >= spriteSheet.rows * spriteSheet.columns ||
        columns != spriteSheet.columns) {
      throw StateError(
        'Map "${tiledMapFileName(MapNames.clinic)}" references tile $tileId '
        'outside the bundled clinic character sheet.',
      );
    }

    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    return FacingCharacter(
      position: Vector2(
        character.x * xScale,
        (character.y - character.height) * yScale,
      ),
      spriteSheet: spriteSheet,
      initialRow: tileId ~/ columns,
      initialColumn: tileId % columns,
    )..priority = 1;
  }

  static Rect miaCollisionBoundsFromMap(
    TiledMap map, {
    String mapName = 'room_1_task_1.tmx',
  }) {
    final layers = map.layers
        .whereType<ObjectGroup>()
        .where((objectGroup) => objectGroup.name == 'girl')
        .toList(growable: false);
    if (layers.length != 1 || layers.single.objects.length != 1) {
      throw StateError(
        'Map "$mapName" must contain exactly one Mia marker in "girl".',
      );
    }
    final mia = layers.single.objects.single;
    if (mia.width <= 0 || mia.height <= 0) {
      throw FormatException(
        'Mia marker in "$mapName" must have a positive Tiled object size.',
      );
    }
    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    return Rect.fromLTWH(
      mia.x * xScale,
      mia.y * yScale,
      mia.width * xScale,
      mia.height * yScale,
    );
  }

  /// Moves a player whose spawn touches an exit just above it. Without this
  /// they would leave the map the moment they enter it.
  static void _keepOffExits(Player player, List<InteractZone> zones) {
    for (final zone in zones) {
      if (!zone.activateOnTouch) continue;
      final exit = zone.toRect();
      if (!exit.overlaps(player.footBounds)) continue;
      player
        ..position.y =
            exit.top - playerFootHitboxY - playerFootHitboxHeight - 1
        .._snapSpritePositionToPixelGrid();
    }
  }

  /// Moves a trigger that sits on or past the map edge (an exit door drawn
  /// under the bottom wall, a road leaving the map) so the player's feet can
  /// go at least [_edgeTriggerDepth] into it.
  ///
  /// The whole player stays inside the map, so the feet never reach its top
  /// [playerFootHitboxY] pixels or the strips along its sides: a road drawn
  /// there (the airport's town_road) could otherwise never be touched.
  static Rect _insideMap(Rect rect, Size mapSize) {
    const depth = _edgeTriggerDepth;
    var left = rect.left;
    var top = rect.top;
    var right = rect.right;
    var bottom = rect.bottom;
    if (bottom > mapSize.height) {
      bottom = mapSize.height;
      top = math.min(top, bottom - depth);
    }
    if (top < 0) {
      top = 0;
      bottom = math.max(bottom, depth);
    }
    if (right > mapSize.width) {
      right = mapSize.width;
      left = math.min(left, right - depth);
    }
    if (left < 0) {
      left = 0;
      right = math.max(right, depth);
    }
    const sideGap = _tileSize - playerFootHitboxX - playerFootHitboxWidth;
    return Rect.fromLTRB(
      math.min(left, mapSize.width - sideGap - depth),
      top,
      math.max(right, playerFootHitboxX + depth),
      math.max(bottom, playerFootHitboxY + depth),
    );
  }

  static const _talkAndUseActions = <MapTriggerAction>{
    MapTriggerAction.tutorialPc,
    MapTriggerAction.miaPc,
    MapTriggerAction.miaNpc,
    MapTriggerAction.schoolPc,
    MapTriggerAction.schoolNpc,
    MapTriggerAction.clinicPc,
    MapTriggerAction.clinicNpc,
    MapTriggerAction.buildingPc,
    MapTriggerAction.buildingNpc,
    MapTriggerAction.idlePc,
  };

  List<InteractZone> interactZonesFromMap(
    TiledMap map, {
    String mapName = 'Tiled map',
  }) {
    final normalizedMapName = _normalizeMapName(mapName);
    final mapFileName = tiledMapFileName(normalizedMapName);
    final mapDefinition = mapObjectMaps[normalizedMapName];
    final namedObjects = <({TiledObject object, String layerName})>[];
    for (final layer in map.layers.whereType<ObjectGroup>()) {
      for (final object in layer.objects) {
        if (object.name.isNotEmpty) {
          namedObjects.add((object: object, layerName: layer.name));
        }
      }
    }

    if (mapDefinition != null) {
      for (final entry in namedObjects) {
        if (entry.layerName != 'collision' &&
            !mapDefinition.objectIds.contains(entry.object.name)) {
          debugPrint(
            'Warning: map "$mapFileName" contains unregistered object '
            '"${entry.object.name}" in object layer "${entry.layerName}".',
          );
        }
      }
      for (final objectId in mapDefinition.objectIds) {
        final count = namedObjects
            .where((entry) => entry.object.name == objectId)
            .length;
        if (count == 0 &&
            objectId == mapDefinition.spawnObjectId &&
            _spawnObjects(map, objectId).length == 1) {
          continue;
        }
        if (count == 0) {
          debugPrint(
            'Error: map "$mapFileName" is missing registered object '
            '"$objectId".',
          );
        } else if (count > 1) {
          debugPrint(
            'Error: map "$mapFileName" has $count objects named "$objectId"; '
            'expected exactly one.',
          );
        }
      }
    } else {
      for (final entry in namedObjects) {
        debugPrint(
          'Warning: map "$mapFileName" contains unregistered object '
          '"${entry.object.name}" in object layer "${entry.layerName}".',
        );
      }
    }

    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    final zones = <InteractZone>[];

    for (final route in mapTriggerRegistry.where(
      (trigger) => trigger.mapName == normalizedMapName,
    )) {
      final matches = namedObjects
          .where((entry) => entry.object.name == route.objectId)
          .toList(growable: false);
      if (matches.length != 1) continue;

      final object = matches.single.object;
      if ((!object.isRectangle && object.gid == null) ||
          object.width <= 0 ||
          object.height <= 0 ||
          object.rotation != 0) {
        throw FormatException(
          'Trigger "${route.objectId}" in "$mapFileName" must be a '
          'non-empty, unrotated rectangle or tile object.',
        );
      }
      final activateOnTouch = switch (route.action) {
        MapTriggerAction.tutorialPc ||
        MapTriggerAction.miaPc ||
        MapTriggerAction.miaNpc ||
        MapTriggerAction.schoolPc ||
        MapTriggerAction.schoolNpc ||
        MapTriggerAction.clinicPc ||
        MapTriggerAction.clinicNpc ||
        MapTriggerAction.buildingPc ||
        MapTriggerAction.buildingNpc ||
        MapTriggerAction.idlePc => false,
        _ => true,
      };
      final zoneRect = _insideMap(
        Rect.fromLTWH(
          object.x * xScale,
          object.y * yScale,
          object.width * xScale,
          object.height * yScale,
        ),
        Size(map.width * _tileSize, map.height * _tileSize),
      );
      final zonePosition = Vector2(zoneRect.left, zoneRect.top);
      final zoneSize = Vector2(zoneRect.width, zoneRect.height);
      // Computers and people are used from the spot in front of them, so the
      // zone is grown around the object. Doors keep their exact size.
      if (_talkAndUseActions.contains(route.action)) {
        const talkProximityPadding = 20.0;
        // The front of a desk or counter is where the player stands, and
        // furniture collision stops the feet short of the object, so the
        // zone reaches further toward the player.
        const talkFrontPadding = 36.0;
        zonePosition.sub(Vector2.all(talkProximityPadding));
        zoneSize.add(Vector2.all(talkProximityPadding * 2));
        zoneSize.y += talkFrontPadding - talkProximityPadding;
      }
      final attendanceMarkerVisible = !_levelTwoAttendanceProgress.completed
          ? _levelTwoAttendanceProgress.introSeen
          : !_levelTwoAttendanceTask2Progress.completed
          ? _levelTwoAttendanceTask2Progress.introSeen
          : !_levelTwoAttendanceTask3Progress.completed
          ? _levelTwoAttendanceTask3Progress.introSeen
          : !_levelTwoAttendanceTask4Progress.completed
          ? _levelTwoAttendanceTask4Progress.introSeen
          : _levelTwoAttendanceTask5Progress.introSeen &&
                !_levelTwoAttendanceTask5Progress.completed;
      final gradeTeacherMarkerVisible =
          _levelTwoAttendanceTask5Progress.testCompleted &&
          (!enforceLevelOrder || isLevelDone(3)) &&
          (!_levelFourGradesTask1Progress.completed
              ? !_levelFourGradesTask1Progress.introSeen
              : !_levelFourGradesTask2Progress.completed
              ? !_levelFourGradesTask2Progress.introSeen
              : !_levelFourGradesTask3Progress.completed
              ? !_levelFourGradesTask3Progress.introSeen
              : !_levelFourGradesTask4Progress.completed
              ? !_levelFourGradesTask4Progress.introSeen
              : _levelFourGradesTask5Progress.completed
              ? !_levelFourGradesTask5Progress.testCompleted
              : !_levelFourGradesTask5Progress.introSeen);
      final clinicMarkerVisible = !_levelThreeClinicProgress.completed
          ? _levelThreeClinicProgress.introSeen
          : !_levelThreeClinicTask2Progress.completed
          ? _levelThreeClinicTask2Progress.introSeen
          : !_levelThreeClinicTask3Progress.completed
          ? _levelThreeClinicTask3Progress.introSeen
          : !_levelThreeClinicTask4Progress.completed
          ? _levelThreeClinicTask4Progress.introSeen
          : _levelThreeClinicTask5Progress.introSeen &&
                !_levelThreeClinicTask5Progress.completed;
      zones.add(
        InteractZone(
          action: route.objectId,
          onProximityChanged: _onInteractionZoneChanged,
          onActivate: interact,
          lockedDoorMessage: lockedDoorMessage,
          activateOnTouch: activateOnTouch,
          hasTaskMarker: switch (route.action) {
            MapTriggerAction.tutorialPc ||
            MapTriggerAction.miaPc ||
            MapTriggerAction.schoolPc ||
            MapTriggerAction.clinicPc ||
            MapTriggerAction.buildingPc ||
            MapTriggerAction.buildingNpc ||
            MapTriggerAction.endingDoor ||
            MapTriggerAction.idlePc => true,
            _ => route.objectId == MapObjectIds.schoolTeacherLevel4Character,
          },
          taskMarkerVisible: normalizedMapName == MapNames.tutorialRoom
              ? _flowProgress.tutorialChoiceMade &&
                    !_flowProgress.tutorialCompleted
              : normalizedMapName == MapNames.miaRoom &&
                        (_levelOneProgress.completed
                            ? _levelTwoProgress.completed
                                  ? _levelThreeProgress.completed
                                        ? _levelFourProgress.completed
                                              ? _levelFiveProgress.introSeen &&
                                                    !_levelFiveProgress
                                                        .completed
                                              : _levelFourProgress.introSeen &&
                                                    !_levelFourProgress
                                                        .completed
                                        : _levelThreeProgress.introSeen &&
                                              !_levelThreeProgress.completed
                                  : _levelTwoProgress.introSeen &&
                                        !_levelTwoProgress.completed
                            : _levelOneProgress.introSeen &&
                                  !_levelOneProgress.completed) ||
                    normalizedMapName == MapNames.schoolInterior &&
                        route.action == MapTriggerAction.schoolPc &&
                        route.objectId == _activeSchoolPc &&
                        (attendanceMarkerVisible ||
                            (_levelTwoAttendanceTask5Progress.testCompleted &&
                                (!_levelFourGradesTask1Progress.completed
                                    ? _levelFourGradesTask1Progress.introSeen
                                    : !_levelFourGradesTask2Progress.completed
                                    ? _levelFourGradesTask2Progress.introSeen
                                    : !_levelFourGradesTask3Progress.completed
                                    ? _levelFourGradesTask3Progress.introSeen
                                    : !_levelFourGradesTask4Progress.completed
                                    ? _levelFourGradesTask4Progress.introSeen
                                    : _levelFourGradesTask5Progress.introSeen &&
                                          !_levelFourGradesTask5Progress
                                              .completed))) ||
                    normalizedMapName == MapNames.schoolInterior &&
                        route.objectId ==
                            MapObjectIds.schoolTeacherLevel4Character &&
                        gradeTeacherMarkerVisible ||
                    normalizedMapName == MapNames.clinic &&
                        route.action == MapTriggerAction.clinicPc &&
                        clinicMarkerVisible ||
                    route.action == MapTriggerAction.buildingPc &&
                        _buildingPcMarkerVisible(normalizedMapName) ||
                    route.action == MapTriggerAction.buildingNpc &&
                        _buildingNpcMarkerVisible(normalizedMapName),
          position: zonePosition,
          size: zoneSize,
        ),
      );
    }
    return zones;
  }

  @override
  Future<void> onLoad() async {
    if (gameState case final state?) {
      _levelOneProgress = await state.loadL1T1();
      _levelTwoProgress = await state.loadL1T2();
      _levelThreeProgress = await state.loadL1T3();
      _levelFourProgress = await state.loadL1T4();
      _levelFiveProgress = await state.loadL1T5();
      _levelTwoAttendanceProgress = await state.loadL2T1();
      _levelTwoAttendanceTask2Progress = await state.loadL2T2();
      _levelTwoAttendanceTask3Progress = await state.loadL2T3();
      _levelTwoAttendanceTask4Progress = await state.loadL2T4();
      _levelTwoAttendanceTask5Progress = await state.loadL2T5();
      _levelThreeClinicProgress = await state.loadL3T1();
      _levelThreeClinicTask2Progress = await state.loadL3T2();
      _levelThreeClinicTask3Progress = await state.loadL3T3();
      _levelThreeClinicTask4Progress = await state.loadL3T4();
      _levelThreeClinicTask5Progress = await state.loadL3T5();
      _levelThreeClinicTask6Progress = await state.loadL3T6();
      _levelFourGradesTask1Progress = await state.loadL4T1();
      _levelFourGradesTask2Progress = await state.loadL4T2();
      _levelFourGradesTask3Progress = await state.loadL4T3();
      _levelFourGradesTask4Progress = await state.loadL4T4();
      _levelFourGradesTask5Progress = await state.loadL4T5();
      for (final puzzleId in _buildingTaskProgress.keys.toList()) {
        _buildingTaskProgress[puzzleId] = await state.loadBuildingTask(
          puzzleId,
        );
      }
      _flowProgress = await state.loadGameFlowProgress();
    }
    await journey.start();
    await refreshPoints();
    _watchPoints();
    scoreReady.value = true;
    final hasSavedLocation = _flowProgress.lastMapName != null;
    if (!hasSavedLocation &&
        (_levelOneProgress.introSeen || _levelOneProgress.completed)) {
      _flowProgress = _flowProgress.copyWith(
        introDialogueSeen: true,
        tutorialChoiceMade: true,
        tutorialCompleted: true,
        busVideoSeen: true,
        lastMapName: _taskRoomMapName,
      );
    }

    final initialMapName = _normalizeMapName(
      startAtTown ? MapNames.town : _flowProgress.lastMapName ?? _homeMapName,
    );
    if (!mapObjectMaps.containsKey(initialMapName)) {
      throw StateError(
        'Saved map "$initialMapName" is not registered for this game.',
      );
    }
    _showIntroOnStart =
        !startAtTown &&
        initialMapName == _homeMapName &&
        !_flowProgress.introDialogueSeen &&
        !_flowProgress.tutorialCompleted;
    _showTutorialChoiceOnStart =
        !startAtTown &&
        initialMapName == _homeMapName &&
        _flowProgress.introDialogueSeen &&
        !_flowProgress.tutorialChoiceMade;

    if (initialMapName != MapNames.town) {
      final town = await loadMap(MapNames.town);
      _townDoorSpawnPoints = townDoorSpawnPointsFromMap(town.tileMap.map);
    }
    await _installMap(initialMapName);
  }

  @override
  void update(double dt) {
    if (!_initialLoadReady && _player != null) {
      _initialLoadReady = true;
      introShown = _showIntroOnStart;
      inputLocked.value = _showIntroOnStart || _showTutorialChoiceOnStart;
      _movementDirection.setZero();
      _player?.setMovementDirection(_movementDirection);
      introSequenceStarted.value = true;
    }
    super.update(dt);
    _trackWalking();
    journey.tick();
    _updateTalkProximity();
    _updateInteractionButtonPosition();
    _updateTownPlayerPosition();
  }

  void _updateTownPlayerPosition() {
    final player = _player;
    if (!_isTownMap || player == null) return;
    final center = Offset(
      player.position.x + player.size.x / 2,
      player.position.y + player.size.y / 2,
    );
    final previous = townPlayerPosition.value;
    // 2 world px is under one minimap pixel on a phone: redrawing for less
    // only costs frames.
    if (previous == null || (previous - center).distanceSquared > 4) {
      townPlayerPosition.value = center;
    }
  }

  /// Computers and people become "near" when the player's feet overlap their
  /// zone. This is checked every frame rather than through the physics
  /// collision callbacks, which missed overlaps that furniture collision
  /// caused and so left the TALK / USE button hidden.
  void _updateTalkProximity() {
    final player = _player;
    if (player == null || !player.isMounted) return;
    final feet = player.footBounds;
    for (final zone in _mapComponents.whereType<InteractZone>()) {
      if (zone.activateOnTouch) continue;
      final near =
          !_isAbsentTeacher(zone.action) && zone.toRect().overlaps(feet);
      if (near == zone.isNearPlayer) continue;
      zone.isNearPlayer = near;
      if (near) lockedDoorMessage.value = null;
      _onInteractionZoneChanged(zone, near);
    }
    // When zones overlap (a desk next to a person), use the one whose center
    // is closest to the player's feet.
    if (_activeInteractionZones.length > 1) {
      final feetCenter = Offset(feet.center.dx, feet.center.dy);
      final closest = _activeInteractionZones.reduce(
        (a, b) =>
            (a.toRect().center - feetCenter).distanceSquared <=
                (b.toRect().center - feetCenter).distanceSquared
            ? a
            : b,
      );
      _activeInteractionZone = closest;
      if (nearZone.value != closest.action) nearZone.value = closest.action;
    }
  }

  /// Mr. Cruz teaches Level 2 and Ms. Santos Level 4; only one of them is in
  /// the school at a time, and each has their own computer.
  bool get _msSantosTeaches => _levelTwoAttendanceTask5Progress.testCompleted;

  String get _activeSchoolPc =>
      _msSantosTeaches ? MapObjectIds.schoolPcLevel4 : MapObjectIds.schoolPc;

  bool _isAbsentTeacher(String action) =>
      action ==
      (_msSantosTeaches
          ? MapObjectIds.schoolTeacherCharacter
          : MapObjectIds.schoolTeacherLevel4Character);

  void _onInteractionZoneChanged(InteractZone zone, bool active) {
    if (active) {
      _activeInteractionZones.add(zone);
    } else {
      _activeInteractionZones.remove(zone);
    }

    _activeInteractionZone = _activeInteractionZones.isEmpty
        ? null
        : _activeInteractionZones.last;
    final nextAction = _activeInteractionZone?.action;
    if (nearZone.value != nextAction) {
      nearZone.value = nextAction;
    }
    _updateInteractionButtonPosition();
  }

  void _updateInteractionButtonPosition() {
    final zone = _activeInteractionZone;
    final worldPosition = zone == null
        ? null
        : zone.position + Vector2(zone.size.x / 2, -8);
    final nextPosition =
        worldPosition == null || _viewportSize.x <= 0 || _viewportSize.y <= 0
        ? null
        : Vector2(
            _viewportSize.x / 2 +
                (worldPosition.x - camera.viewfinder.position.x) *
                    camera.viewfinder.zoom,
            _viewportSize.y / 2 +
                (worldPosition.y - camera.viewfinder.position.y) *
                    camera.viewfinder.zoom,
          );
    // Whole pixels: the button looks the same, and the HUD isn't rebuilt
    // for every fraction of a pixel the camera moves.
    final nextOffset = nextPosition == null
        ? null
        : Offset(
            nextPosition.x.roundToDouble(),
            nextPosition.y.roundToDouble(),
          );
    if (interactionButtonPosition.value != nextOffset) {
      interactionButtonPosition.value = nextOffset;
    }
  }

  static String _normalizeMapName(String mapName) {
    final normalizedName = mapName.endsWith('.tmx')
        ? mapName.substring(0, mapName.length - 4)
        : mapName;
    return normalizedName == MapNames.legacyMiaRoom
        ? _taskRoomMapName
        : normalizedName;
  }

  /// Loads [mapName]. With [fadingForeground], the map is returned as a
  /// [FadingForegroundMap]: depth-sorted against the player and see-through
  /// around them where it covers them.
  Future<TiledComponent> loadMap(
    String mapName, {
    bool fadingForeground = false,
  }) async {
    final normalizedName = _normalizeMapName(mapName);
    try {
      if (normalizedName == _homeMapName ||
          normalizedName == _taskRoomMapName ||
          normalizedName == _schoolMapName ||
          normalizedName == _legacyLayeredHomeMapName) {
        return await _loadMapWithHiddenObjectLayers(normalizedName);
      }
      if (normalizedName != MapNames.town) {
        final source = await rootBundle.loadString(
          '$_imageDirectory$normalizedName.tmx',
        );
        final map = await TiledMap.fromString(
          _normalizeTilesetSources(source, _sharedTilesetSourceAliases),
          (path) => FlameTsxProvider.parse(path, rootBundle, _imageDirectory),
        );
        final used = _usedTilesets(map);
        final renderableMap = await RenderableTiledMap.fromTiledMap(
          map,
          Vector2.all(_tileSize),
          atlasMaxX: maxAtlasSize,
          atlasMaxY: maxAtlasSize,
          images: _mapImages,
          layerPaintFactory: _tiledLayerPaint,
          // Only pack the tilesets the tile layers draw from: maps often
          // keep unused tilesets around, and packing those can overflow the
          // texture atlas.
          tsxPackingFilter: used.contains,
        );
        return fadingForeground
            ? FadingForegroundMap(renderableMap)
            : TiledComponent(renderableMap);
      }

      final mapFileName = tiledMapFileName(MapNames.town);
      final source = await rootBundle.loadString(
        '$_imageDirectory$mapFileName',
      );
      final contents = _normalizeTilesetSources(
        source,
        _townTilesetSourceAliases,
      );
      final map = await TiledMap.fromString(
        contents,
        (path) => FlameTsxProvider.parse(path, rootBundle, _imageDirectory),
      );
      for (final layer in map.layers) {
        layer.visible = layer is! ObjectGroup;
      }
      final renderableMap = await RenderableTiledMap.fromTiledMap(
        map,
        Vector2.all(_tileSize),
        atlasMaxX: maxAtlasSize,
        atlasMaxY: maxAtlasSize,
        images: _mapImages,
        layerPaintFactory: _tiledLayerPaint,
      );
      return fadingForeground
          ? FadingForegroundMap(renderableMap)
          : TiledComponent(renderableMap);
    } on Object catch (error, stackTrace) {
      Error.throwWithStackTrace(
        StateError(
          'Unable to load "${tiledMapFileName(normalizedName)}": $error',
        ),
        stackTrace,
      );
    }
  }

  /// The tilesets that the map's tile layers actually use.
  static Set<Tileset> _usedTilesets(TiledMap map) {
    final used = <Tileset>{};
    void addLayer(Layer layer) {
      if (layer is Group) {
        layer.layers.forEach(addLayer);
      } else if (layer is TileLayer) {
        for (final gid in layer.data ?? const <int>[]) {
          final id = gid & 0x1fffffff;
          if (id != 0) used.add(map.tilesetByTileGId(id));
        }
      }
    }

    map.layers.forEach(addLayer);
    return used;
  }

  Future<TiledComponent> _loadMapWithHiddenObjectLayers(String mapName) async {
    final source = await rootBundle.loadString('$_imageDirectory$mapName.tmx');
    final contents = mapName == _taskRoomMapName || mapName == _schoolMapName
        ? _normalizeRoomTilesetSources(source)
        : source;
    final map = await TiledMap.fromString(
      contents,
      (path) => FlameTsxProvider.parse(path, rootBundle, _imageDirectory),
    );
    for (final layer in map.layers) {
      if (layer is ObjectGroup) {
        layer.visible = false;
      }
    }
    final renderableMap = await RenderableTiledMap.fromTiledMap(
      map,
      Vector2.all(_tileSize),
      atlasMaxX: maxAtlasSize,
      atlasMaxY: maxAtlasSize,
      images: _mapImages,
      layerPaintFactory: _tiledLayerPaint,
    );
    return TiledComponent(renderableMap);
  }

  String _normalizeRoomTilesetSources(String contents) {
    return _normalizeTilesetSources(contents, _roomTilesetSourceAliases);
  }

  String _normalizeTilesetSources(
    String contents,
    Map<String, String> aliases,
  ) {
    var normalized = contents;
    for (final entry in aliases.entries) {
      normalized = normalized.replaceAll(
        'source="${entry.key}"',
        'source="${entry.value}"',
      );
    }
    return normalized;
  }

  /// Doors, spawn points and interaction spots, where townsfolk should not
  /// stand around.
  static List<Rect> townsfolkNoLoiterAreas(TiledMap map) => [
    for (final layer in map.layers.whereType<ObjectGroup>())
      if (layer.name != 'collision')
        for (final object in layer.objects)
          Rect.fromLTWH(
            object.x * _tileSize / map.tileWidth,
            (object.gid == null ? object.y : object.y - object.height) *
                _tileSize /
                map.tileHeight,
            math.max(object.width * _tileSize / map.tileWidth, 16),
            math.max(object.height * _tileSize / map.tileHeight, 16),
          ),
  ];

  /// What townsfolk walk around: collision boxes and the feet of the
  /// characters drawn from the map's NPC layer.
  static List<Rect> townsfolkObstacles(TiledMap map, List<Rect> collisions) {
    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    return [
      ...collisions,
      for (final layer in map.layers.whereType<ObjectGroup>())
        if (layer.name == 'NPC')
          for (final object in layer.objects)
            if (object.gid != null)
              Rect.fromLTWH(
                (object.x + 6) * xScale,
                (object.y - 12) * yScale,
                (object.width - 12) * xScale,
                12 * yScale,
              ),
    ];
  }

  Future<void> _installMap(
    String mapName, {
    Offset? spawnPoint,
    String? spawnObjectName,
    String? spawnDoorName,
    bool waitForMount = false,
    bool markBusVideoSeen = false,
  }) async {
    final normalizedName = _normalizeMapName(mapName);
    final lowerMap = await loadMap(normalizedName);
    lowerMap.debugMode = false;
    final map = lowerMap.tileMap.map;
    final isTaskRoom = normalizedName == _taskRoomMapName;
    final nextCollisionBounds = collisionBoundsFromMap(
      map,
      mapName: tiledMapFileName(normalizedName),
    );
    final nextMapSize = Vector2(map.width * _tileSize, map.height * _tileSize);
    if (normalizedName == MapNames.town) {
      _townDoorSpawnPoints = townDoorSpawnPointsFromMap(map);
    }
    final mapDefinition = mapObjectMaps[normalizedName];
    final doorSpawn = spawnDoorName == null
        ? null
        : townDoorSpawnPointFromMap(
            map,
            doorName: spawnDoorName,
            mapName: tiledMapFileName(normalizedName),
          );
    final nextSpawn = doorSpawn != null
        ? Vector2(doorSpawn.dx, doorSpawn.dy)
        : spawnPoint == null
        ? playerSpawnFromMap(
            map,
            objectName:
                spawnObjectName ??
                mapDefinition?.spawnObjectId ??
                MapObjectIds.townSpawn,
            mapName: tiledMapFileName(normalizedName),
          )
        : Vector2(
            spawnPoint.dx * _tileSize / map.tileWidth,
            spawnPoint.dy * _tileSize / map.tileHeight,
          );

    // Maps arranged like the town: layers named above_* draw over the player
    // and turn see-through around them.
    final usesAboveLayers =
        normalizedName != _legacyLayeredHomeMapName &&
        normalizedName != _schoolMapName &&
        map.layers.any(
          (layer) => layer is! ObjectGroup && isForegroundLayerName(layer.name),
        );
    final loadedUpperMap =
        normalizedName == _legacyLayeredHomeMapName ||
            usesAboveLayers ||
            normalizedName == _schoolMapName
        ? await loadMap(normalizedName, fadingForeground: usesAboveLayers)
        : null;
    // The school's layers above its "player" layer are depth-sorted against
    // the player like the above_ layers, without fading.
    final upperMap = normalizedName == _schoolMapName
        ? FadingForegroundMap(loadedUpperMap!.tileMap, fades: false)
        : loadedUpperMap;
    if (normalizedName == _legacyLayeredHomeMapName) {
      _setVisibleLayers(lowerMap, _baseLayerNames);
      upperMap!
        ..debugMode = false
        ..priority = 2;
      _setVisibleLayers(upperMap, const {'wall.2'});
    }
    if (usesAboveLayers) {
      final foregroundLayerNames = map.layers
          .where(
            (layer) =>
                layer is! ObjectGroup && isForegroundLayerName(layer.name),
          )
          .map((layer) => layer.name)
          .toSet();
      final backgroundLayerNames = map.layers
          .where(
            (layer) =>
                layer is! ObjectGroup &&
                !foregroundLayerNames.contains(layer.name),
          )
          .map((layer) => layer.name)
          .toSet();
      _setVisibleLayers(lowerMap, backgroundLayerNames);
      upperMap!
        ..debugMode = false
        ..priority = 2;
      _setVisibleLayers(upperMap, foregroundLayerNames);
    }
    if (normalizedName == _schoolMapName) {
      final playerLayerIndex = map.layers.indexWhere(
        (layer) => layer.name.toLowerCase() == 'player',
      );
      if (playerLayerIndex < 0) {
        throw StateError(
          'Map "${tiledMapFileName(normalizedName)}" must contain a "PLAYER" '
          'layer: the layers above it are drawn over the player.',
        );
      }
      final backgroundLayers = map.layers
          .take(playerLayerIndex)
          .where((layer) => layer is! ObjectGroup)
          .map((layer) => layer.name)
          .toSet();
      final foregroundLayers = map.layers
          .skip(playerLayerIndex + 1)
          .where((layer) => layer is! ObjectGroup)
          .map((layer) => layer.name)
          .toSet();
      _setVisibleLayers(lowerMap, backgroundLayers);
      upperMap!
        ..debugMode = false
        ..priority = 2;
      _setVisibleLayers(upperMap, foregroundLayers);
    }

    final outfit = _player?.outfit ?? initialOutfit;
    final sheets = await _loadOutfit(outfit);
    avatarImages.value = [_avatarImage(sheets)];
    final mia = isTaskRoom
        ? FacingCharacter(
            position: miaPositionFromMap(map, mapName: '$normalizedName.tmx'),
            spriteSheet: SpriteSheet(
              image: await Images(prefix: '').load(_miaSpritePath),
              srcSize: Vector2.all(_tileSize),
            ),
          )
        : null;
    final schoolTeacher = normalizedName == _schoolMapName
        ? await _schoolTeacherFromMap(map)
        : null;
    final clinicDoctor = normalizedName == MapNames.clinic
        ? await _clinicDoctorFromMap(map)
        : null;
    final otherCharacters =
        _closeCameraMaps.contains(normalizedName) &&
            normalizedName != MapNames.clinic
        ? await _npcCharactersFromMap(map)
        : const <FacingCharacter>[];
    final crowd = townsfolkEnabled && townsfolkOn(normalizedName).isNotEmpty
        ? await TownCrowd.load(
            images: _spriteImages,
            mapName: normalizedName,
            mapSize: Size(nextMapSize.x, nextMapSize.y),
            obstacles: townsfolkObstacles(map, nextCollisionBounds),
            noLoiter: townsfolkNoLoiterAreas(map),
            random: _townsfolkRandom,
          )
        : null;
    final townsfolkZones = <InteractZone>[
      for (final person in crowd?.people ?? const <Townsperson>[])
        if (person.info.talkable)
          person.talkZone = InteractZone(
            action: person.info.objectId,
            onProximityChanged: _onInteractionZoneChanged,
            onActivate: interact,
            lockedDoorMessage: lockedDoorMessage,
            activateOnTouch: false,
            taskMarkerVisible: false,
            position: Vector2(
              person.feet.dx - Townsperson.talkZoneSize.x / 2,
              person.feet.dy - Townsperson.talkZoneSize.y / 2,
            ),
            size: Townsperson.talkZoneSize.clone(),
          ),
    ];
    final newPlayer =
        Player._(
            outfit: outfit,
            sheets: sheets,
            collisionBounds: () => _collisionBounds,
            mapSize: nextMapSize.clone(),
          )
          ..position = nextSpawn
          .._snapSpritePositionToPixelGrid()
          ..priority = 1;
    if (upperMap is FadingForegroundMap) {
      upperMap
        ..focus = newPlayer
        ..solids = nextCollisionBounds;
    }
    if (crowd != null) {
      crowd
        ..playerFootBounds = (() => newPlayer.footBounds)
        ..cameraZoom = (() => camera.viewfinder.zoom);
    }

    final interactZones = interactZonesFromMap(map, mapName: normalizedName);
    if (spawnPoint == null) _keepOffExits(newPlayer, interactZones);

    final nextComponents = <Component>[
      lowerMap,
      ?_guideTrailFor(
        normalizedName,
        mapSize: nextMapSize,
        walls: nextCollisionBounds,
        zones: interactZones,
        player: newPlayer,
      ),
      if (upperMap is FadingForegroundMap) upperMap.behindPass,
      ...nextCollisionBounds.map((bounds) => StaticObstacle(bounds: bounds)),
      ...interactZones,
      ...townsfolkZones,
      ?crowd,
      newPlayer,
      ?crowd?.frontPass,
      ?crowd?.bubblePass,
      ?schoolTeacher,
      ?upperMap,
      ?clinicDoctor,
      ?mia,
      ...otherCharacters,
    ];

    if (_mapComponents.isNotEmpty) {
      world.removeAll(_mapComponents);
    }
    _collisionBounds = nextCollisionBounds;
    _activeInteractionZones.clear();
    _activeInteractionZone = null;
    nearZone.value = null;
    interactionButtonPosition.value = null;
    _mapSize = nextMapSize;
    _player = newPlayer;
    _townCrowd = crowd;
    _talkingTownspersonId = null;
    _miaCharacter = mia;
    _schoolTeacherCharacter = schoolTeacher;
    _clinicDoctorCharacter = clinicDoctor;
    _isTownMap = normalizedName == MapNames.town;
    _isSchoolMap = normalizedName == _schoolMapName;
    _usesTownCamera = townCameraMaps.contains(normalizedName);
    _isClinicMap = normalizedName == MapNames.clinic;
    _isCloseCameraMap = _closeCameraMaps.contains(normalizedName);
    _isTaskRoom = isTaskRoom;
    _mapComponents = nextComponents;
    _loadedTiledMap = map;
    _activeMapName = normalizedName;
    currentMap.value = normalizedName;
    journey.onMap(normalizedName);
    _hasLastPlayerPosition = false;
    if (!_activeUiOverlays.any(isCodingOverlay)) {
      audio.music(musicForMap(normalizedName));
    }
    _updateObjectiveHints();
    world.addAll(nextComponents);
    _updateCamera();

    if (waitForMount) {
      resumeEngine();
      await Future.wait(nextComponents.map((component) => component.mounted));
      _updateCamera();
    }

    _flowProgress = _flowProgress.copyWith(
      lastMapName: normalizedName,
      busVideoSeen: markBusVideoSeen ? true : null,
    );
    if (gameState case final state?) {
      await state.saveGameFlowProgress(_flowProgress);
    }
  }

  Future<PlayerSpriteSheets> _loadOutfit(PlayerOutfit outfit) async {
    final imagesToLoad = await Future.wait([
      _spriteImages.load(outfit.body),
      _spriteImages.load(outfit.hair),
      _spriteImages.load(outfit.back),
    ]);
    return PlayerSpriteSheets(
      body: SpriteSheet(image: imagesToLoad[0], srcSize: Vector2.all(32)),
      hair: SpriteSheet(image: imagesToLoad[1], srcSize: Vector2.all(32)),
      back: SpriteSheet(image: imagesToLoad[2], srcSize: Vector2.all(32)),
      look: initialLook,
    );
  }

  /// The character facing down, all three columns, with the chosen look:
  /// what the HUD portrait shows.
  static ui.Image _avatarImage(PlayerSpriteSheets sheets) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..filterQuality = FilterQuality.none;
    final look = sheets.look;
    for (final (sheet, row) in [
      if (look.showBack) (sheets.back, look.backRow),
      (sheets.body, look.bodyRow),
      (sheets.hair, look.hairRow),
    ]) {
      canvas.drawImageRect(
        sheet.image,
        Rect.fromLTWH(0, row * 32, 96, 32),
        const Rect.fromLTWH(0, 0, 96, 32),
        paint,
      );
    }
    return recorder.endRecording().toImageSync(96, 32);
  }

  /// Tile layers drawn over the player: `above_trees`, `above_house`, ...
  static bool isForegroundLayerName(String name) => name.startsWith('above_');

  void _setVisibleLayers(TiledComponent tiledComponent, Set<String> names) {
    for (final layer in tiledComponent.tileMap.map.layers) {
      layer.visible = names.contains(layer.name);
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _viewportSize = size.clone();
    _updateCamera();
    _updateInteractionButtonPosition();
  }

  void _updateCamera() {
    if (_mapSize.x <= 0 ||
        _mapSize.y <= 0 ||
        _viewportSize.x <= 0 ||
        _viewportSize.y <= 0) {
      return;
    }
    if (_usesTownCamera) {
      if (camera.viewport is! MaxViewport) {
        camera.viewport = MaxViewport();
      }
      final viewportZoom = math.max(
        _viewportSize.x / (townCameraTilesWide * _tileSize),
        _viewportSize.y / (townCameraTilesHigh * _tileSize),
      );
      final fitZoom = math.max(1.0, viewportZoom.roundToDouble());
      final zoom = fitZoom == 1 ? 0.75 : fitZoom - 0.5;
      final cameraTarget = _PixelSnappedPlayerPositionProvider(
        player: player,
        zoom: () => camera.viewfinder.zoom,
        viewportSize: () => _viewportSize,
        mapSize: _mapSize,
      );
      camera
        ..viewfinder.zoom = zoom
        ..setBounds(null)
        ..follow(cameraTarget, snap: true);
      return;
    }

    final roomZoom = math.min(
      _viewportSize.x / (_mapSize.x * _roomCameraFitPadding),
      _viewportSize.y / (_mapSize.y * _roomCameraFitPadding),
    );
    if (_isCloseCameraMap) {
      if (camera.viewport is! MaxViewport) {
        camera.viewport = MaxViewport();
      }
      final cameraTarget = _PixelSnappedPlayerPositionProvider(
        player: player,
        zoom: () => camera.viewfinder.zoom,
        viewportSize: () => _viewportSize,
        mapSize: _mapSize,
      );
      camera
        ..viewfinder.zoom = closeCameraZoomFor(
          viewportSize: _viewportSize,
          mapSize: _mapSize,
          tileSize: _tileSize,
        )
        ..setBounds(null)
        ..follow(cameraTarget, snap: true);
      return;
    }

    camera
      ..stop()
      ..setBounds(null);
    if (camera.viewport is! MaxViewport) {
      camera.viewport = MaxViewport();
    }
    camera.viewfinder
      ..position = _mapSize / 2
      ..zoom = roomZoom;
  }

  @override
  void dispose() {
    super.dispose();
    interactionButtonPosition.dispose();
    _disposedPoints = true;
    if (_watchingPoints) gameState?.saves.removeListener(_pointsChanged);
    totalPoints.dispose();
    scoreReady.dispose();
    avatarImages.dispose();
    pauseMenuOpen.dispose();
    currentMap.dispose();
    townPlayerPosition.dispose();
    mapTransitionReady.dispose();
    objectiveHint.dispose();
    hudLevel.dispose();
    taskGuideEntries.dispose();
    taskPcMarkerVisible.dispose();
    tutorialPcMarkerVisible.dispose();
  }
}

class _PixelSnappedPlayerPositionProvider implements ReadOnlyPositionProvider {
  const _PixelSnappedPlayerPositionProvider({
    required this.player,
    required this.zoom,
    required this.viewportSize,
    this.mapSize,
  });

  final Player player;
  final double Function() zoom;
  final Vector2 Function() viewportSize;
  final Vector2? mapSize;

  @override
  Vector2 get position {
    final scale = zoom();
    final viewportCenter = viewportSize() / 2;
    final target = player.center;
    final screenOriginX = (viewportCenter.x - target.x * scale).roundToDouble();
    final screenOriginY = (viewportCenter.y - target.y * scale).roundToDouble();

    final position = Vector2(
      (viewportCenter.x - screenOriginX) / scale,
      (viewportCenter.y - screenOriginY) / scale,
    );
    if (mapSize case final mapSize?) {
      final halfVisibleSize = viewportSize() / (2 * scale);
      position
        ..x = position.x
            .clamp(
              math.min(halfVisibleSize.x, mapSize.x / 2),
              math.max(mapSize.x - halfVisibleSize.x, mapSize.x / 2),
            )
            .toDouble()
        ..y = position.y
            .clamp(
              math.min(halfVisibleSize.y, mapSize.y / 2),
              math.max(mapSize.y - halfVisibleSize.y, mapSize.y / 2),
            )
            .toDouble();
    }
    return position;
  }
}

class InteractZone extends PositionComponent with CollisionCallbacks {
  InteractZone({
    required this.action,
    required this.onProximityChanged,
    required this.onActivate,
    required this.lockedDoorMessage,
    required this.activateOnTouch,
    required bool taskMarkerVisible,
    required Vector2 position,
    required Vector2 size,
    bool hasTaskMarker = false,
  }) : super(position: position, size: size) {
    debugMode = false;
    if (hasTaskMarker) {
      final marker = TaskMarker(
        position: Vector2(size.x / 2, -6),
        visible: taskMarkerVisible,
      );
      _taskMarker = marker;
      add(marker);
    }
  }

  final String action;
  final void Function(InteractZone zone, bool active) onProximityChanged;
  final ValueNotifier<String?> lockedDoorMessage;
  final void Function(String) onActivate;
  final bool activateOnTouch;
  TaskMarker? _taskMarker;
  bool _touchActivated = false;

  /// Whether the player's feet are inside this zone (talk and use zones).
  bool isNearPlayer = false;

  /// The "!" above this computer or character, if it has one.
  TaskMarker? get taskMarker => _taskMarker;

  void setTaskMarkerVisible(bool visible) {
    _taskMarker?.visible = visible;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox(size: size.clone()));
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Player) {
      isNearPlayer = true;
      lockedDoorMessage.value = null;
      onProximityChanged(this, true);
      if (!_touchActivated && activateOnTouch) {
        _touchActivated = true;
        onActivate(action);
      }
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Player) {
      isNearPlayer = false;
      _touchActivated = false;
      lockedDoorMessage.value = null;
      onProximityChanged(this, false);
    }
  }
}

/// The bouncing pixel "!" badge over a computer (or character) that has a
/// task waiting.
class TaskMarker extends PositionComponent {
  TaskMarker({required Vector2 position, this.visible = false})
    : super(
        position: position,
        size: Vector2(_columns * _pixel, _rows * _pixel),
        anchor: Anchor.bottomCenter,
        priority: 10,
      );

  static const _pixel = 2.0;
  static const _columns = 12;
  static const _rows = 18;
  static const _ink = Color(0xFF1A0D33);
  static const _yellow = Color(0xFFFFDA3E);
  static const _light = Color(0xFFFFF1B8);
  static const _shade = Color(0xFFC6A326);

  /// Shown only while a task is waiting here.
  bool visible;
  double _time = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  void _px(Canvas canvas, double x, double y, double w, double h, Color c) {
    canvas.drawRect(
      Rect.fromLTWH(x * _pixel, y * _pixel, w * _pixel, h * _pixel),
      Paint()
        ..isAntiAlias = false
        ..color = c,
    );
  }

  @override
  void render(Canvas canvas) {
    if (!visible) return;
    // Bob up and down so it catches the eye.
    final bob = (math.sin(_time * 4) * 1.5).roundToDouble();
    canvas.save();
    canvas.translate(0, bob * _pixel);
    // Badge: dark outline, yellow face with a light top and a darker bottom.
    _px(canvas, 1, 0, 10, 1, _ink);
    _px(canvas, 0, 1, 12, 12, _ink);
    _px(canvas, 1, 13, 10, 1, _ink);
    _px(canvas, 1, 1, 10, 12, _yellow);
    _px(canvas, 1, 1, 10, 2, _light);
    _px(canvas, 1, 11, 10, 2, _shade);
    // The "!".
    _px(canvas, 5, 3, 2, 5, _ink);
    _px(canvas, 5, 9, 2, 2, _ink);
    // Pointer under the badge.
    _px(canvas, 4, 14, 4, 1, _ink);
    _px(canvas, 5, 14, 2, 1, _shade);
    _px(canvas, 5, 15, 2, 1, _ink);
    canvas.restore();
  }
}

class FacingCharacter extends PositionComponent {
  FacingCharacter({
    required Vector2 position,
    required SpriteSheet spriteSheet,
    this.initialRow = 0,
    this.initialColumn = 1,
  }) : super(position: position, size: Vector2.all(RoomGame._tileSize)) {
    debugMode = false;
    _spriteSheet = spriteSheet;
    _facingRow = initialRow;
    _sprite = SpriteAnimationComponent(
      animation: SpriteAnimation.spriteList([
        spriteSheet.getSprite(initialRow, initialColumn),
      ], stepTime: 1),
      size: Vector2.all(RoomGame._tileSize),
      paint: _pixelArtSpritePaint(),
      playing: false,
    );
    add(_sprite);
  }

  late final SpriteAnimationComponent _sprite;
  late final SpriteSheet _spriteSheet;
  final int initialRow;
  final int initialColumn;
  int _facingRow = 0;

  int get facingRow => _facingRow;

  void facePosition(Vector2 target) {
    final delta = target - center;
    if (delta.x.abs() > delta.y.abs()) {
      _facingRow = delta.x > 0 ? 2 : 1;
    } else {
      _facingRow = delta.y > 0 ? 0 : 3;
    }
    _sprite
      ..animation = SpriteAnimation.spriteList([
        _spriteSheet.getSprite(_facingRow, initialColumn),
      ], stepTime: 1)
      ..playing = false;
  }
}

/// The tile layers that can draw over the player: `above_` layers (trees,
/// roofs, shelf tops...) and, in the school, the layers above its "player"
/// layer.
///
/// They are depth-sorted against the player: each group of touching
/// foreground tiles stands on a base line (the bottom of the solid thing
/// under it, such as a tree trunk or a house wall). A player whose feet are
/// below that line is in front of it, so those tiles are drawn under the
/// player by [behindPass]; otherwise they are drawn over the player. A sign
/// or banner with nothing solid under it is crossed in its middle, so the
/// player walking through a doorway under it stays in front.
///
/// With [fades], tiles that do cover the player turn see-through around them
/// so the character stays visible.
class FadingForegroundMap extends TiledComponent {
  FadingForegroundMap(super.tileMap, {this.fades = true});

  /// Whether covering tiles fade around [focus].
  final bool fades;

  /// The character to keep visible.
  PositionComponent? focus;

  /// The map's collision areas: they tell where each foreground group's
  /// solid base ends.
  List<Rect> solids = const [];

  /// Draws, under the player, the foreground tiles the player is in front of.
  late final Component behindPass = _ForegroundBehindPass(this);

  /// How see-through the foreground is around [focus] when fully faded.
  static const fadedOpacity = 0.35;
  static const _radius = 46.0;
  static const _fadeSeconds = 0.18;

  /// Per cell: the y the player's feet must reach to be in front of the
  /// tile there, or null where there is no foreground tile.
  List<double?>? _depth;
  int _columns = 0;
  int _rows = 0;
  double _cellWidth = 32;
  double _cellHeight = 32;
  double _fade = 0;
  List<Rect> _inFrontCells = const [];

  /// 0 when the foreground is drawn normally, 1 when fully faded.
  double get fade => _fade;

  /// The foreground cells drawn under [focus] this frame (it is in front of
  /// them); empty when none.
  List<Rect> get cellsBehindFocus => _inFrontCells;

  bool _solidAt(int column, int row) {
    // The middle of the cell, so a wall that only brushes its edge does not
    // count.
    final cell = Rect.fromLTWH(
      column * _cellWidth + _cellWidth / 4,
      row * _cellHeight + _cellHeight / 4,
      _cellWidth / 2,
      _cellHeight / 2,
    );
    for (final solid in solids) {
      if (solid.overlaps(cell)) return true;
    }
    return false;
  }

  /// Groups touching foreground tiles and gives each cell its group's base.
  void _buildDepths() {
    final map = tileMap.map;
    _columns = map.width;
    _rows = map.height;
    _cellWidth = tileMap.destTileSize.x;
    _cellHeight = tileMap.destTileSize.y;
    final count = _columns * _rows;
    final filled = List<bool>.filled(count, false);
    for (final layer in map.layers.whereType<TileLayer>()) {
      if (!layer.visible) continue;
      final data = layer.data;
      if (data == null) continue;
      for (var i = 0; i < data.length && i < count; i++) {
        if (data[i] != 0) filled[i] = true;
      }
    }
    final depth = List<double?>.filled(count, null);
    final seen = List<bool>.filled(count, false);
    for (var start = 0; start < count; start++) {
      if (!filled[start] || seen[start]) continue;
      final group = <int>[];
      final stack = <int>[start];
      seen[start] = true;
      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        group.add(i);
        final column = i % _columns;
        final row = i ~/ _columns;
        void visit(int c, int r) {
          if (c < 0 || r < 0 || c >= _columns || r >= _rows) return;
          final n = r * _columns + c;
          if (filled[n] && !seen[n]) {
            seen[n] = true;
            stack.add(n);
          }
        }

        visit(column + 1, row);
        visit(column - 1, row);
        visit(column, row + 1);
        visit(column, row - 1);
      }
      var top = _rows;
      var bottom = 0;
      var base = 0;
      var solid = false;
      for (final i in group) {
        final column = i % _columns;
        final row = i ~/ _columns;
        top = math.min(top, row);
        bottom = math.max(bottom, row + 1);
        if (_solidAt(column, row)) solid = true;
        // Follow the solid part under the tile (trunk, wall) down to its foot.
        var below = row + 1;
        while (below < _rows &&
            !filled[below * _columns + column] &&
            _solidAt(column, below)) {
          below++;
          solid = true;
        }
        base = math.max(base, below);
      }
      final double line;
      if (solid) {
        line = base * _cellHeight;
      } else if (bottom - top == 1) {
        line = (top + 0.5) * _cellHeight;
      } else {
        line = bottom * _cellHeight;
      }
      for (final i in group) {
        depth[i] = line;
      }
    }
    _depth = depth;
  }

  /// Splits the cells under [focus]'s sprite into those it is in front of
  /// and whether any tile covers it.
  bool _sortAroundFocus() {
    final target = focus;
    if (target == null) {
      _inFrontCells = const [];
      return false;
    }
    if (_depth == null) _buildDepths();
    final depth = _depth!;
    final feet = target.position.y + target.size.y;
    final left = target.position.x;
    final top = target.position.y;
    final right = left + target.size.x;
    final bottom = feet;
    final firstColumn = math.max(0, (left / _cellWidth).floor());
    final lastColumn = math.min(
      _columns - 1,
      ((right - 0.01) / _cellWidth).floor(),
    );
    final firstRow = math.max(0, (top / _cellHeight).floor());
    final lastRow = math.min(
      _rows - 1,
      ((bottom - 0.01) / _cellHeight).floor(),
    );
    // Fading uses a slightly smaller box than the 32 px sprite, so brushing
    // past the edge of a tree does not fade it.
    final fadeBox = Rect.fromLTRB(left + 7, top + 3, right - 7, bottom - 3);
    var covered = false;
    List<Rect>? inFront;
    for (var row = firstRow; row <= lastRow; row++) {
      for (var column = firstColumn; column <= lastColumn; column++) {
        final line = depth[row * _columns + column];
        if (line == null) continue;
        final cell = Rect.fromLTWH(
          column * _cellWidth,
          row * _cellHeight,
          _cellWidth,
          _cellHeight,
        );
        if (feet >= line) {
          (inFront ??= <Rect>[]).add(cell);
        } else if (cell.overlaps(fadeBox)) {
          covered = true;
        }
      }
    }
    _inFrontCells = inFront ?? const [];
    return covered;
  }

  /// Whether a foreground tile the player is behind overlaps its sprite.
  bool get isFocusCovered => _sortAroundFocus();

  @override
  void update(double dt) {
    super.update(dt);
    final covered = _sortAroundFocus();
    final target = fades && covered ? 1.0 : 0.0;
    final step = dt / _fadeSeconds;
    _fade = _fade < target
        ? math.min(target, _fade + step)
        : math.max(target, _fade - step);
  }

  @override
  void render(Canvas canvas) {
    final skip = _inFrontCells;
    if (skip.isEmpty) {
      super.render(canvas);
      return;
    }
    // Leave out the cells the player is in front of: [behindPass] draws them.
    final map = tileMap.map;
    final clip = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(
        Rect.fromLTWH(
          -_cellWidth,
          -_cellHeight,
          (map.width + 2) * _cellWidth,
          (map.height + 2) * _cellHeight,
        ),
      );
    for (final cell in skip) {
      clip.addRect(cell);
    }
    canvas
      ..save()
      ..clipPath(clip, doAntiAlias: false);
    super.render(canvas);
    canvas.restore();
  }

  @override
  void renderTree(Canvas canvas) {
    final target = focus;
    if (target == null || _fade <= 0.01) {
      super.renderTree(canvas);
      return;
    }
    final center = Offset(
      target.position.x + target.size.x / 2,
      target.position.y + target.size.y / 2 - 2,
    );
    // Only the circle needs an offscreen layer: a full-screen one is slow on
    // cheap phone GPUs. Everything outside it is drawn straight away.
    final bounds = Rect.fromCircle(center: center, radius: _radius);
    canvas
      ..save()
      ..clipRect(bounds, clipOp: ui.ClipOp.difference, doAntiAlias: false);
    super.renderTree(canvas);
    // The same rect as an exact clip, so no pixel is drawn twice.
    canvas
      ..restore()
      ..save()
      ..clipRect(bounds, doAntiAlias: false)
      ..saveLayer(bounds, Paint());
    super.renderTree(canvas);
    // Cut a soft see-through circle out of the foreground around the player.
    final strength = (1 - fadedOpacity) * _fade;
    final solid = Color.fromRGBO(0, 0, 0, strength);
    canvas.drawCircle(
      center,
      _radius,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = ui.Gradient.radial(
          center,
          _radius,
          [solid, solid, const Color(0x00000000)],
          const [0, 0.6, 1],
        ),
    );
    canvas
      ..restore() // the layer
      ..restore(); // the clip
  }
}

/// Draws the foreground cells the player stands in front of, just under the
/// player (added right after the lower map).
class _ForegroundBehindPass extends Component {
  _ForegroundBehindPass(this.foreground) : super(priority: 0);

  final FadingForegroundMap foreground;

  @override
  void renderTree(Canvas canvas) {
    final cells = foreground.cellsBehindFocus;
    if (cells.isEmpty) return;
    final clip = Path();
    for (final cell in cells) {
      clip.addRect(cell);
    }
    canvas
      ..save()
      ..translate(foreground.position.x, foreground.position.y)
      ..scale(foreground.scale.x, foreground.scale.y)
      ..clipPath(clip, doAntiAlias: false);
    foreground.tileMap.render(canvas);
    canvas.restore();
  }
}

class Player extends PositionComponent with CollisionCallbacks {
  Player._({
    required this._outfit,
    required this._sheets,
    required this.collisionBounds,
    required this.mapSize,
  }) : super(size: Vector2.all(_tileSize)) {
    debugMode = false;
    _backSprite = SpriteAnimationComponent(
      animation: _animation(_sheets.back, _sheets.look.backRow, walking: false),
      size: Vector2.all(_tileSize),
      paint: _pixelArtSpritePaint(),
      priority: 0,
      playing: false,
    );
    _bodySprite = SpriteAnimationComponent(
      animation: _animation(_sheets.body, _sheets.look.bodyRow, walking: false),
      size: Vector2.all(_tileSize),
      paint: _pixelArtSpritePaint(),
      priority: 1,
      playing: false,
    );
    _hairSprite = SpriteAnimationComponent(
      animation: _animation(_sheets.hair, _sheets.look.hairRow, walking: false),
      size: Vector2.all(_tileSize),
      paint: _pixelArtSpritePaint(),
      priority: 2,
      playing: false,
    );
    _showBackLayer();
    addAll([
      _backSprite,
      _bodySprite,
      _hairSprite,
      RectangleHitbox(
        position: Vector2(playerFootHitboxX, playerFootHitboxY),
        size: Vector2(playerFootHitboxWidth, playerFootHitboxHeight),
      ),
    ]);
  }

  static const double _tileSize = 32;
  static const int kIdleColumn = 1;
  static const List<int> kWalkColumns = [1, 0, 1, 2];
  final List<Rect> Function() collisionBounds;
  final Vector2 mapSize;
  late PlayerOutfit _outfit;
  late PlayerSpriteSheets _sheets;
  late final SpriteAnimationComponent _backSprite;
  late final SpriteAnimationComponent _bodySprite;
  late final SpriteAnimationComponent _hairSprite;
  final Vector2 _direction = Vector2.zero();
  Vector2? _walkTarget;
  async.Completer<void>? _walkCompleter;
  int _facingRow = 0;
  bool _walking = false;

  PlayerOutfit get outfit => _outfit;

  Rect get footBounds => Rect.fromLTWH(
    position.x + playerFootHitboxX,
    position.y + playerFootHitboxY,
    playerFootHitboxWidth,
    playerFootHitboxHeight,
  );

  void setMovementDirection(Vector2 direction) {
    final previousX = _direction.x;
    final previousY = _direction.y;

    if (direction.length2 == 0) {
      _direction.setZero();
    } else if (direction.x.abs() >= direction.y.abs()) {
      _direction.setValues(direction.x.sign, 0);
    } else {
      _direction.setValues(0, direction.y.sign);
    }
    if (previousX != _direction.x || previousY != _direction.y) {
      _updateAnimation();
    }
  }

  void setOutfit(PlayerOutfit outfit, PlayerSpriteSheets sheets) {
    _outfit = outfit;
    _sheets = sheets;
    _updateAnimation();
  }

  Future<void> walkTo(Vector2 target) {
    if (_walkTarget != null) {
      throw StateError('The player is already walking to a destination.');
    }
    if ((target - position).length < 1) return Future<void>.value();
    _walkTarget = target.clone();
    final completer = async.Completer<void>();
    _walkCompleter = completer;
    return completer.future;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final target = _walkTarget;
    final distance = 90 * dt.clamp(0, 0.1);
    if (target != null) {
      final delta = target - position;
      if (delta.length <= distance) {
        position.setFrom(target);
        _walkTarget = null;
        setMovementDirection(Vector2.zero());
        _snapSpritePositionToPixelGrid();
        _walkCompleter?.complete();
        _walkCompleter = null;
        return;
      }
      if (delta.x.abs() >= delta.y.abs()) {
        setMovementDirection(Vector2(delta.x.sign, 0));
      } else {
        setMovementDirection(Vector2(0, delta.y.sign));
      }
    }
    if (_direction.length2 == 0) {
      _snapSpritePositionToPixelGrid();
      return;
    }

    final steps = math.max(1, (distance / 4).ceil());
    final step = _direction * (distance / steps);
    for (var i = 0; i < steps; i++) {
      _moveAndResolve(step);
    }
    _snapSpritePositionToPixelGrid();
  }

  void _snapSpritePositionToPixelGrid() {
    final offsetX = position.x.roundToDouble() - position.x;
    final offsetY = position.y.roundToDouble() - position.y;
    _backSprite.position.setValues(offsetX, offsetY);
    _bodySprite.position.setValues(offsetX, offsetY);
    _hairSprite.position.setValues(offsetX, offsetY);
  }

  void _moveAndResolve(Vector2 movement) {
    position.add(movement);
    _clampToMap();
    for (final bounds in collisionBounds()) {
      _resolveOverlap(bounds);
    }
  }

  void _clampToMap() {
    position
      ..x = position.x.clamp(0, math.max(0, mapSize.x - size.x))
      ..y = position.y.clamp(0, math.max(0, mapSize.y - size.y));
  }

  void _resolveOverlap(Rect obstacle) {
    final feet = footBounds;
    if (!feet.overlaps(obstacle)) return;

    final overlapX =
        math.min(feet.right, obstacle.right) -
        math.max(feet.left, obstacle.left);
    final overlapY =
        math.min(feet.bottom, obstacle.bottom) -
        math.max(feet.top, obstacle.top);
    if (overlapX < overlapY) {
      position.x += feet.center.dx < obstacle.center.dx ? -overlapX : overlapX;
    } else {
      position.y += feet.center.dy < obstacle.center.dy ? -overlapY : overlapY;
    }
    _clampToMap();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    for (final bounds in collisionBounds()) {
      _resolveOverlap(bounds);
    }
    _snapSpritePositionToPixelGrid();
  }

  void _updateAnimation() {
    if (_direction.x > 0) {
      _facingRow = 2;
    } else if (_direction.x < 0) {
      _facingRow = 1;
    } else if (_direction.y > 0) {
      _facingRow = 0;
    } else if (_direction.y < 0) {
      _facingRow = 3;
    }
    _walking = _direction.length2 > 0;
    final look = _sheets.look;
    _backSprite
      ..animation = _animation(
        _sheets.back,
        look.backRow + _facingRow,
        walking: _walking,
      )
      ..playing = _walking;
    _bodySprite
      ..animation = _animation(
        _sheets.body,
        look.bodyRow + _facingRow,
        walking: _walking,
      )
      ..playing = _walking;
    _hairSprite
      ..animation = _animation(
        _sheets.hair,
        look.hairRow + _facingRow,
        walking: _walking,
      )
      ..playing = _walking;
    _showBackLayer();
  }

  /// The hair behind the head is only drawn for long hair.
  void _showBackLayer() {
    _backSprite.paint.color = _sheets.look.showBack
        ? const Color(0xFFFFFFFF)
        : const Color(0x00FFFFFF);
  }

  /// Which rows the player is drawn from (for tests).
  PlayerLook get look => _sheets.look;

  static SpriteAnimation _animation(
    SpriteSheet sheet,
    int row, {
    required bool walking,
  }) {
    if (!walking) {
      return SpriteAnimation.spriteList(
        [sheet.getSprite(row, kIdleColumn)],
        stepTime: 1,
        loop: true,
      );
    }

    return SpriteAnimation.spriteList(
      kWalkColumns
          .map((column) => sheet.getSprite(row, column))
          .toList(growable: false),
      stepTime: 0.12,
      loop: true,
    );
  }
}

class StaticObstacle extends PositionComponent {
  StaticObstacle({required Rect bounds})
    : super(
        position: Vector2(bounds.left, bounds.top),
        size: Vector2(bounds.width, bounds.height),
      ) {
    debugMode = false;
    add(
      RectangleHitbox(size: size.clone(), collisionType: CollisionType.passive),
    );
  }
}

class PlayerSpriteSheets {
  const PlayerSpriteSheets({
    required this.body,
    required this.hair,
    required this.back,
    this.look = const PlayerLook(),
  });

  final SpriteSheet body;
  final SpriteSheet hair;
  final SpriteSheet back;

  /// Which rows of the sheets to draw.
  final PlayerLook look;
}
