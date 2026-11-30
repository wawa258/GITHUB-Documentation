import 'dart:async';
import 'dart:math' as math;

import 'package:flame/cache.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flame_tiled/flame_tiled.dart' hide Text;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_display_settings.dart';
import 'data/tutorial_data.dart';
import 'ui/computer_screen.dart';
import 'ui/exit_blocked_popup.dart';
import 'ui/lesson_screen.dart';
import 'ui/test_screen.dart';
import 'ui/trail_screen.dart';

const int kLessonsRequiredToExit = 9;

const double playerFootHitboxX = 9;
const double playerFootHitboxY = 24;
const double playerFootHitboxWidth = 14;
const double playerFootHitboxHeight = 8;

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

class RoomScreen extends StatefulWidget {
  const RoomScreen({
    super.key,
    this.playerName = 'Player',
    this.initialOutfit = PlayerOutfit.male,
  });

  final String playerName;
  final PlayerOutfit initialOutfit;

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  late final RoomGame _game;
  final FocusNode _keyboardFocusNode = FocusNode(
    debugLabel: 'Room movement controls',
  );
  final Set<LogicalKeyboardKey> _pressedKeys = {};
  late final Future<void> _roomDisplayModeFuture;

  @override
  void initState() {
    super.initState();
    _roomDisplayModeFuture = _enterRoomDisplayMode();
    _game = RoomGame(
      initialOutfit: widget.initialOutfit,
      onExitTown: () => Navigator.of(context).maybePop(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _keyboardFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    unawaited(_restoreDisplayMode());
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  Future<void> _enterRoomDisplayMode() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await SystemChrome.setPreferredOrientations(appPreferredOrientations);
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  Future<void> _restoreDisplayMode() async {
    await _roomDisplayModeFuture;
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await SystemChrome.setPreferredOrientations(appPreferredOrientations);
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      await SystemChrome.setEnabledSystemUIMode(appSystemUiMode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final platform = defaultTargetPlatform;
    final showKeyboardHint =
        kIsWeb ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.macOS ||
        platform == TargetPlatform.linux;

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: Focus(
        focusNode: _keyboardFocusNode,
        onKeyEvent: _handleKeyEvent,
        onFocusChange: (hasFocus) {
          if (!hasFocus) {
            _pressedKeys.clear();
            _updateKeyboardMovement();
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: GameWidget(
                game: _game,
                overlayBuilderMap: {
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
                  'trail': (context, game) => ValueListenableBuilder<Set<int>>(
                    valueListenable: _game.completedLessons,
                    builder: (context, completed, child) => TrailScreen(
                      completed: completed,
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
                },
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _RoomFloatingButton(
                    tooltip: 'Return to lobby',
                    icon: Icons.arrow_back,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RoomFloatingButton(
                        tooltip: 'Swap body, hair, and back layers',
                        icon: Icons.face_retouching_natural,
                        onPressed: _game.toggleOutfit,
                      ),
                      const SizedBox(width: 8),
                      _RoomFloatingButton(
                        tooltip: 'Toggle collision debug (C)',
                        icon: Icons.grid_on,
                        onPressed: _game.toggleCollisionDebug,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _VirtualJoystick(
                    onDirectionChanged: _game.setMovementDirection,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 88,
              child: SafeArea(
                child: AnimatedBuilder(
                  animation: Listenable.merge([_game.nearZone, _game.uiOpen]),
                  builder: (context, child) {
                    final zone = _game.nearZone.value;
                    if (zone == null || _game.uiOpen.value) {
                      return const SizedBox.shrink();
                    }
                    final label = zone == 'computer_interact' ? 'USE' : 'EXIT';
                    return ElevatedButton(
                      onPressed: () => _game.interact(zone),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC933),
                        foregroundColor: const Color(0xFF150B34),
                        minimumSize: const Size(96, 48),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (showKeyboardHint)
              const Positioned(bottom: 12, right: 12, child: _WASDHint()),
          ],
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
    if (event.logicalKey == LogicalKeyboardKey.keyC) {
      if (event is KeyDownEvent) _game.toggleCollisionDebug();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyE && event is KeyDownEvent) {
      if (_game.uiOpen.value) return KeyEventResult.handled;
      final zone = _game.nearZone.value;
      if (zone != null) {
        _game.interact(zone);
      }
      return KeyEventResult.handled;
    }

    final key = event.logicalKey;
    if (!_movementKeys.contains(key)) return KeyEventResult.ignored;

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

class _VirtualJoystick extends StatefulWidget {
  const _VirtualJoystick({required this.onDirectionChanged});

  final ValueChanged<Vector2> onDirectionChanged;

  @override
  State<_VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<_VirtualJoystick> {
  static const _size = 112.0;
  static const _knobSize = 48.0;
  static const _travel = (_size - _knobSize) / 2;
  Offset _offset = Offset.zero;

  void _updateDirection(Offset localPosition) {
    final delta = localPosition - const Offset(_size / 2, _size / 2);
    final limitedDelta = delta.distance > _travel
        ? delta / delta.distance * _travel
        : delta;
    setState(() => _offset = limitedDelta);

    final direction = Vector2(
      limitedDelta.dx / _travel,
      limitedDelta.dy / _travel,
    );
    widget.onDirectionChanged(
      direction.length < 0.12 ? Vector2.zero() : direction,
    );
  }

  void _stopMoving() {
    setState(() => _offset = Offset.zero);
    widget.onDirectionChanged(Vector2.zero());
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Movement joystick',
      child: GestureDetector(
        onPanStart: (details) => _updateDirection(details.localPosition),
        onPanUpdate: (details) => _updateDirection(details.localPosition),
        onPanEnd: (_) => _stopMoving(),
        onPanCancel: _stopMoving,
        child: SizedBox(
          width: _size,
          height: _size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xDD0D0620),
              border: Border.all(color: const Color(0xFF8F6BFF), width: 3),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.gamepad,
                  size: 28,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                Transform.translate(
                  offset: _offset,
                  child: Container(
                    width: _knobSize,
                    height: _knobSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFFC933),
                      border: Border.all(
                        color: const Color(0xFF2A1668),
                        width: 4,
                      ),
                      boxShadow: const [
                        BoxShadow(color: Colors.black54, offset: Offset(2, 3)),
                      ],
                    ),
                    child: const Icon(
                      Icons.control_camera,
                      color: Color(0xFF2A1668),
                    ),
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

class _RoomFloatingButton extends StatelessWidget {
  const _RoomFloatingButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xCC0D0620),
        child: InkWell(
          onTap: onPressed,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF8F6BFF), width: 1),
            ),
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        ),
      ),
    );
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
  RoomGame({this.initialOutfit = PlayerOutfit.male, this.onExitTown});

  static const _imageDirectory = 'assets/maps/';
  static const _tileSize = 32.0;
  static const _baseLayerNames = {'floor', 'Tile Layer 2', 'design', 'wall'};

  final PlayerOutfit initialOutfit;
  final VoidCallback? onExitTown;
  final ValueNotifier<String?> nearZone = ValueNotifier<String?>(null);
  final ValueNotifier<bool> uiOpen = ValueNotifier<bool>(false);
  final ValueNotifier<int> currentLesson = ValueNotifier<int>(1);
  final ValueNotifier<Set<int>> completedLessons = ValueNotifier<Set<int>>(
    <int>{},
  );
  final ValueNotifier<Map<int, int>> lessonTestScores =
      ValueNotifier<Map<int, int>>(<int, int>{});
  final Set<String> _activeUiOverlays = <String>{};
  final Vector2 _movementDirection = Vector2.zero();
  final Images _spriteImages = Images(prefix: 'assets/sprites/');
  List<Rect> _collisionBounds = const [];
  Vector2 _mapSize = Vector2.zero();
  Vector2 _viewportSize = Vector2.zero();
  bool _collisionDebugEnabled = false;
  Player? _player;
  CollisionDebugOverlay? _collisionDebugOverlay;

  Player get player {
    final value = _player;
    if (value == null) throw StateError('The room player is not loaded yet.');
    return value;
  }

  Vector2 get movementDirection => _movementDirection.clone();

  List<Rect> get collisionBounds => List.unmodifiable(_collisionBounds);

  bool get canExit => completedLessons.value.length >= kLessonsRequiredToExit;

  void showOverlay(String name) {
    overlays.add(name);
    _activeUiOverlays.add(name);
    uiOpen.value = _activeUiOverlays.isNotEmpty;
  }

  void hideOverlay(String name) {
    overlays.remove(name);
    _activeUiOverlays.remove(name);
    uiOpen.value = _activeUiOverlays.isNotEmpty;
  }

  void completeLessonTest({required int lessonNumber, required int score}) {
    final wasAlreadyComplete = canExit;
    lessonTestScores.value = {...lessonTestScores.value, lessonNumber: score};
    completedLessons.value = {...completedLessons.value, lessonNumber};

    hideOverlay('test');
    showOverlay(!wasAlreadyComplete && canExit ? 'computer' : 'trail');
  }

  void setMovementDirection(Vector2 direction) {
    if (direction.length2 == 0) {
      _movementDirection.setZero();
    } else if (direction.x.abs() >= direction.y.abs()) {
      _movementDirection.setValues(direction.x.sign, 0);
    } else {
      _movementDirection.setValues(0, direction.y.sign);
    }
    _player?.setMovementDirection(_movementDirection);
  }

  void toggleCollisionDebug() {
    _collisionDebugEnabled = !_collisionDebugEnabled;
    if (_collisionDebugOverlay case final overlay?) {
      overlay.enabled = _collisionDebugEnabled;
    }
  }

  void interact(String zone) {
    if (uiOpen.value) return;

    if (zone == 'computer_interact') {
      pauseEngine();
      showOverlay('computer');
    } else if (zone == 'exit') {
      if (canExit) {
        if (onExitTown != null) {
          onExitTown!();
        } else {
          nearZone.value = null;
          resumeEngine();
        }
      } else {
        pauseEngine();
        showOverlay('exitBlocked');
      }
    }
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
  }

  static List<Rect> collisionBoundsFromMap(TiledMap map) {
    final layer = map.layerByName('collision');
    if (layer is! ObjectGroup) {
      throw StateError(
        'The Tiled map must contain a "collision" object layer.',
      );
    }

    return layer.objects
        .map((object) {
          if (!object.isRectangle ||
              object.rotation != 0 ||
              object.width <= 0 ||
              object.height <= 0) {
            throw FormatException(
              'Collision object ${object.id} must be an unrotated rectangle with positive dimensions.',
            );
          }
          return Rect.fromLTWH(object.x, object.y, object.width, object.height);
        })
        .toList(growable: false);
  }

  static Vector2 playerSpawnFromMap(TiledMap map) {
    final layer = map.layerByName('player');
    if (layer is! ObjectGroup) {
      throw StateError('The Tiled map must contain a "player" object layer.');
    }
    final spawn = layer.objects.where(
      (object) => object.name == 'player_spawn',
    );
    if (spawn.length != 1) {
      throw StateError(
        'The "player" object layer must contain exactly one "player_spawn" object.',
      );
    }
    return Vector2(spawn.single.x, spawn.single.y);
  }

  List<InteractZone> interactZonesFromMap(TiledMap map) {
    final xScale = _tileSize / map.tileWidth;
    final yScale = _tileSize / map.tileHeight;
    final zones = <InteractZone>[];

    for (final layer in map.layers) {
      if (layer is! ObjectGroup) continue;
      for (final object in layer.objects) {
        if (object.name != 'computer_interact' && object.name != 'exit') {
          continue;
        }
        if (!object.isRectangle || object.width <= 0 || object.height <= 0) {
          continue;
        }
        zones.add(
          InteractZone(
            action: object.name,
            nearZone: nearZone,
            position: Vector2(object.x * xScale, object.y * yScale),
            size: Vector2(object.width * xScale, object.height * yScale),
          ),
        );
      }
    }
    return zones;
  }

  @override
  Future<void> onLoad() async {
    final lowerMap = await _loadMap();
    final map = lowerMap.tileMap.map;
    _collisionBounds = collisionBoundsFromMap(map);
    _mapSize = Vector2(map.width * _tileSize, map.height * _tileSize);
    final spawn = playerSpawnFromMap(map);
    _setVisibleLayers(lowerMap, _baseLayerNames);

    final upperMap = await _loadMap();
    _setVisibleLayers(upperMap, const {'wall.2'});
    upperMap.priority = 2;

    final sheets = await _loadOutfit(initialOutfit);
    final newPlayer =
        Player._(
            outfit: initialOutfit,
            sheets: sheets,
            collisionBounds: () => _collisionBounds,
            mapSize: _mapSize,
          )
          ..position = spawn
          ..priority = 1;
    _player = newPlayer;

    world.add(lowerMap);
    world.addAll(
      _collisionBounds.map((bounds) => StaticObstacle(bounds: bounds)),
    );
    for (final zone in interactZonesFromMap(map)) {
      world.add(zone);
    }
    world.add(newPlayer);
    world.add(upperMap);

    final overlay = CollisionDebugOverlay(
      collisionBounds: _collisionBounds,
      player: newPlayer,
      enabled: _collisionDebugEnabled,
    )..priority = 3;
    _collisionDebugOverlay = overlay;
    world.add(overlay);

    _updateCamera();
  }

  Future<TiledComponent> _loadMap() {
    return TiledComponent.load(
      'room.tmx',
      Vector2.all(_tileSize),
      atlasMaxY: 8192,
      prefix: _imageDirectory,
      images: Images(prefix: _imageDirectory),
    );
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
    );
  }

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
  }

  void _updateCamera() {
    if (_mapSize.x <= 0 ||
        _mapSize.y <= 0 ||
        _viewportSize.x <= 0 ||
        _viewportSize.y <= 0) {
      return;
    }
    camera.viewfinder
      ..position = _mapSize / 2
      ..zoom = math.min(
        _viewportSize.x / _mapSize.x,
        _viewportSize.y / _mapSize.y,
      );
  }
}

class InteractZone extends PositionComponent with CollisionCallbacks {
  InteractZone({
    required this.action,
    required this.nearZone,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  final String action;
  final ValueNotifier<String?> nearZone;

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
      nearZone.value = action;
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Player && nearZone.value == action) {
      nearZone.value = null;
    }
  }
}

class Player extends PositionComponent with CollisionCallbacks {
  Player._({
    required this._outfit,
    required this._sheets,
    required this.collisionBounds,
    required this.mapSize,
  }) : super(size: Vector2.all(_tileSize)) {
    _backSprite = SpriteAnimationComponent(
      animation: _animation(_sheets.back, 0, walking: false),
      size: Vector2.all(_tileSize),
      paint: Paint()..filterQuality = FilterQuality.none,
      priority: 0,
      playing: false,
    );
    _bodySprite = SpriteAnimationComponent(
      animation: _animation(_sheets.body, 0, walking: false),
      size: Vector2.all(_tileSize),
      paint: Paint()..filterQuality = FilterQuality.none,
      priority: 1,
      playing: false,
    );
    _hairSprite = SpriteAnimationComponent(
      animation: _animation(_sheets.hair, 0, walking: false),
      size: Vector2.all(_tileSize),
      paint: Paint()..filterQuality = FilterQuality.none,
      priority: 2,
      playing: false,
    );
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

  @override
  void update(double dt) {
    super.update(dt);
    if (_direction.length2 == 0) return;

    final distance = 90 * dt.clamp(0, 0.1);
    final steps = math.max(1, (distance / 4).ceil());
    final step = _direction * (distance / steps);
    for (var i = 0; i < steps; i++) {
      _moveAndResolve(step);
    }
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
    _backSprite
      ..animation = _animation(_sheets.back, _facingRow, walking: _walking)
      ..playing = _walking;
    _bodySprite
      ..animation = _animation(_sheets.body, _facingRow, walking: _walking)
      ..playing = _walking;
    _hairSprite
      ..animation = _animation(_sheets.hair, _facingRow, walking: _walking)
      ..playing = _walking;
  }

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
    add(
      RectangleHitbox(size: size.clone(), collisionType: CollisionType.passive),
    );
  }
}

class CollisionDebugOverlay extends Component {
  CollisionDebugOverlay({
    required this.collisionBounds,
    required this.player,
    required this.enabled,
  });

  final List<Rect> collisionBounds;
  final Player player;
  bool enabled;
  final Paint _outline = Paint()
    ..color = const Color(0xFFFF2020)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  @override
  void render(Canvas canvas) {
    if (!enabled) return;
    for (final bounds in collisionBounds) {
      canvas.drawRect(bounds, _outline);
    }
    canvas.drawRect(player.footBounds, _outline);
  }
}

class PlayerSpriteSheets {
  const PlayerSpriteSheets({
    required this.body,
    required this.hair,
    required this.back,
  });

  final SpriteSheet body;
  final SpriteSheet hair;
  final SpriteSheet back;
}
