import 'dart:math' as math;

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/l1_t1_dialogue.dart' show DialogueLine;
import 'data/townsfolk_data.dart';

typedef Cell = math.Point<int>;

/// Which 16 px cells of the town a townsperson's feet fit in, and how to get
/// from one to another.
class TownWalkGrid {
  TownWalkGrid({
    required this.mapSize,
    required List<Rect> obstacles,
    required List<Rect> areas,
    this.cellSize = 16,
  }) : columns = (mapSize.width / cellSize).floor(),
       rows = (mapSize.height / cellSize).floor() {
    _walkable = List<bool>.filled(columns * rows, false);
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        // Feet can stand where walk areas meet, so each corner only needs
        // to be in one of them.
        final feet = feetAt(Cell(c, r));
        _walkable[r * columns + c] =
            [
              feet.topLeft,
              feet.topRight,
              feet.bottomLeft,
              feet.bottomRight,
            ].every(
              (corner) => areas.any(
                (a) =>
                    a.left <= corner.dx &&
                    corner.dx <= a.right &&
                    a.top <= corner.dy &&
                    corner.dy <= a.bottom,
              ),
            );
      }
    }
    for (final obstacle in obstacles) {
      final c0 = math.max(0, (obstacle.left / cellSize).floor() - 1);
      final c1 = math.min(columns - 1, (obstacle.right / cellSize).ceil());
      final r0 = math.max(0, (obstacle.top / cellSize).floor() - 1);
      final r1 = math.min(rows - 1, (obstacle.bottom / cellSize).ceil());
      for (var r = r0; r <= r1; r++) {
        for (var c = c0; c <= c1; c++) {
          if (feetAt(Cell(c, r)).overlaps(obstacle)) {
            _walkable[r * columns + c] = false;
          }
        }
      }
    }
    _labelRegions();
  }

  final Size mapSize;
  final double cellSize;
  final int columns;
  final int rows;
  late final List<bool> _walkable;
  late final List<int> _region;

  /// The space a townsperson's feet take when standing in [cell].
  Rect feetAt(Cell cell) =>
      Rect.fromCenter(center: centerOf(cell), width: 16, height: 10);

  bool isWalkable(Cell cell) =>
      cell.x >= 0 &&
      cell.y >= 0 &&
      cell.x < columns &&
      cell.y < rows &&
      _walkable[cell.y * columns + cell.x];

  /// Cells with the same region number are connected.
  int regionOf(Cell cell) =>
      isWalkable(cell) ? _region[cell.y * columns + cell.x] : -1;

  Cell cellAt(Offset point) => Cell(
    (point.dx / cellSize).floor().clamp(0, columns - 1),
    (point.dy / cellSize).floor().clamp(0, rows - 1),
  );

  Offset centerOf(Cell cell) =>
      Offset((cell.x + 0.5) * cellSize, (cell.y + 0.5) * cellSize);

  Cell? nearestWalkable(Offset point, {int maxRadius = 6}) {
    final origin = cellAt(point);
    for (var radius = 0; radius <= maxRadius; radius++) {
      for (var dy = -radius; dy <= radius; dy++) {
        for (var dx = -radius; dx <= radius; dx++) {
          if (math.max(dx.abs(), dy.abs()) != radius) continue;
          final cell = Cell(origin.x + dx, origin.y + dy);
          if (isWalkable(cell)) return cell;
        }
      }
    }
    return null;
  }

  void _labelRegions() {
    _region = List<int>.filled(columns * rows, -1);
    var next = 0;
    for (var i = 0; i < _walkable.length; i++) {
      if (!_walkable[i] || _region[i] >= 0) continue;
      final queue = <int>[i];
      _region[i] = next;
      for (var q = 0; q < queue.length; q++) {
        final index = queue[q];
        final x = index % columns;
        final y = index ~/ columns;
        for (final (nx, ny) in [
          (x + 1, y),
          (x - 1, y),
          (x, y + 1),
          (x, y - 1),
        ]) {
          if (nx < 0 || ny < 0 || nx >= columns || ny >= rows) continue;
          final n = ny * columns + nx;
          if (_walkable[n] && _region[n] < 0) {
            _region[n] = next;
            queue.add(n);
          }
        }
      }
      next++;
    }
  }

  static const _directions = [(1, 0), (-1, 0), (0, 1), (0, -1)];

  /// The cells to walk through from [start] to [goal] (start excluded), or
  /// null when there is no way. Paths prefer fewer turns so people walk in
  /// straight lines.
  List<Cell>? findPath(
    Cell start,
    Cell goal, {
    Set<Cell> avoid = const {},
    int maxVisited = 6000,
  }) {
    if (!isWalkable(start) || !isWalkable(goal)) return null;
    if (regionOf(start) != regionOf(goal)) return null;
    if (start == goal) return const [];
    final total = columns * rows;
    final cost = List<double>.filled(total, double.infinity);
    final from = List<int>.filled(total, -1);
    final heading = List<int>.filled(total, -1);
    final closed = List<bool>.filled(total, false);
    final open = _MinHeap();
    final startIndex = start.y * columns + start.x;
    final goalIndex = goal.y * columns + goal.x;
    cost[startIndex] = 0;
    open.push(0, startIndex);
    var visited = 0;
    while (open.isNotEmpty) {
      final index = open.pop();
      if (closed[index]) continue;
      if (index == goalIndex) break;
      closed[index] = true;
      if (++visited > maxVisited) return null;
      final x = index % columns;
      final y = index ~/ columns;
      for (var d = 0; d < _directions.length; d++) {
        final nx = x + _directions[d].$1;
        final ny = y + _directions[d].$2;
        if (nx < 0 || ny < 0 || nx >= columns || ny >= rows) continue;
        final n = ny * columns + nx;
        if (!_walkable[n] || closed[n]) continue;
        if (n != goalIndex && avoid.contains(Cell(nx, ny))) continue;
        final turn = heading[index] >= 0 && heading[index] != d ? 0.6 : 0.0;
        final next = cost[index] + 1 + turn;
        if (next < cost[n]) {
          cost[n] = next;
          from[n] = index;
          heading[n] = d;
          final h = (goal.x - nx).abs() + (goal.y - ny).abs();
          open.push(next + h, n);
        }
      }
    }
    if (from[goalIndex] < 0) return null;
    final path = <Cell>[];
    for (var i = goalIndex; i != startIndex; i = from[i]) {
      path.add(Cell(i % columns, i ~/ columns));
    }
    return path.reversed.toList(growable: false);
  }
}

class _MinHeap {
  final List<double> _keys = [];
  final List<int> _values = [];

  bool get isNotEmpty => _keys.isNotEmpty;

  void push(double key, int value) {
    _keys.add(key);
    _values.add(value);
    var i = _keys.length - 1;
    while (i > 0) {
      final parent = (i - 1) >> 1;
      if (_keys[parent] <= _keys[i]) break;
      _swap(i, parent);
      i = parent;
    }
  }

  int pop() {
    final top = _values.first;
    final lastKey = _keys.removeLast();
    final lastValue = _values.removeLast();
    if (_keys.isNotEmpty) {
      _keys[0] = lastKey;
      _values[0] = lastValue;
      var i = 0;
      while (true) {
        final l = i * 2 + 1;
        final r = l + 1;
        var smallest = i;
        if (l < _keys.length && _keys[l] < _keys[smallest]) smallest = l;
        if (r < _keys.length && _keys[r] < _keys[smallest]) smallest = r;
        if (smallest == i) break;
        _swap(i, smallest);
        i = smallest;
      }
    }
    return top;
  }

  void _swap(int a, int b) {
    final k = _keys[a];
    _keys[a] = _keys[b];
    _keys[b] = k;
    final v = _values[a];
    _values[a] = _values[b];
    _values[b] = v;
  }
}

enum TownspersonMode {
  idle,
  walking,

  /// Standing still while someone comes over to chat.
  waiting,

  /// Walking over to someone to chat.
  approaching,
  chatting,

  /// Stopped and looking at the player, who is close by.
  attentive,

  /// Talking with the player.
  talking,
}

/// One of the people walking around town. Rows of the sprite sheet: down,
/// left, right, up; columns: step, stand, step.
class Townsperson extends PositionComponent {
  Townsperson({
    required this.info,
    required this.crowd,
    required this.grid,
    required SpriteSheet sheet,
    required Cell start,
    required this.wanderCells,
  }) : homeCell = start,
       super(size: Vector2.all(32)) {
    final feet = grid.centerOf(start);
    position.setValues(feet.dx - 16, feet.dy - 28);
    final stepTime = (0.15 * 45 / info.speed).clamp(0.09, 0.2);
    for (var row = 0; row < 4; row++) {
      _standing.add(
        SpriteAnimation.spriteList([sheet.getSprite(row, 1)], stepTime: 1),
      );
      _walking.add(
        SpriteAnimation.spriteList([
          for (final c in const [1, 0, 1, 2]) sheet.getSprite(row, c),
        ], stepTime: stepTime),
      );
    }
    _sprite = SpriteAnimationComponent(
      animation: _standing[0],
      size: Vector2.all(32),
      paint: Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
      playing: false,
    );
    add(_sprite);
  }

  static const _attentionDistance = 40.0;
  static const _releaseDistance = 58.0;

  /// The area around a townsperson where the player can talk to them.
  static final talkZoneSize = Vector2(64, 56);

  final TownspersonInfo info;
  final TownCrowd crowd;
  final TownWalkGrid grid;
  final Cell homeCell;

  /// Spots they may wander to (connected, near home, away from doors).
  final List<Cell> wanderCells;

  final List<SpriteAnimation> _standing = [];
  final List<SpriteAnimation> _walking = [];
  late final SpriteAnimationComponent _sprite;

  /// The player's TALK zone; it follows this townsperson around.
  PositionComponent? talkZone;

  TownspersonMode mode = TownspersonMode.idle;
  int facingRow = 0;
  bool _isWalkingPose = false;
  double _timer = 0;
  final List<Offset> _path = [];
  double _blocked = 0;
  int _repaths = 0;
  Townsperson? partner;
  double chatCooldown = 0;
  int _routeIndex = 0;
  int _talkIndex = 0;
  String? bubbleText;
  double _bubbleLeft = 0;
  double bubbleAge = 0;
  TextPainter? bubblePainter;

  Offset get feet => Offset(position.x + 16, position.y + 28);

  /// Same size and place as the player's foot hitbox.
  Rect get footBounds => Rect.fromLTWH(position.x + 9, position.y + 24, 14, 8);

  Cell get cell => grid.cellAt(feet);

  bool get isWalking =>
      mode == TownspersonMode.walking || mode == TownspersonMode.approaching;

  /// Where they are heading, if anywhere.
  Offset? get destination => _path.isEmpty ? null : _path.last;

  double get bubbleOpacity => (_bubbleLeft / 0.25).clamp(0.0, 1.0);

  void idleFor(double seconds) {
    _path.clear();
    mode = TownspersonMode.idle;
    _timer = seconds;
    _setPose(facingRow, walking: false);
  }

  void faceTowards(Offset target) {
    final delta = target - feet;
    final row = delta.dx.abs() > delta.dy.abs()
        ? (delta.dx > 0 ? 2 : 1)
        : (delta.dy > 0 ? 0 : 3);
    _setPose(row, walking: false);
  }

  void face(int row) => _setPose(row, walking: false);

  void say(String text, {double? seconds}) {
    bubbleText = text;
    bubblePainter = null;
    bubbleAge = 0;
    _bubbleLeft = seconds ?? (1.4 + text.length * 0.07).clamp(2.2, 4.2);
  }

  void clearBubble() {
    bubbleText = null;
    bubblePainter = null;
  }

  /// Walks along [cells]; false if there is nowhere to go.
  bool followCells(
    List<Cell> cells, {
    TownspersonMode as = TownspersonMode.walking,
  }) {
    _path
      ..clear()
      ..add(grid.centerOf(cell))
      ..addAll(cells.map(grid.centerOf));
    _blocked = 0;
    _repaths = 0;
    mode = as;
    return true;
  }

  /// Picks the next conversation for the player.
  List<DialogueLine> nextTalk() {
    final talk = info.talks[_talkIndex % info.talks.length];
    _talkIndex++;
    return talk;
  }

  void think(double dt) {
    chatCooldown = math.max(0, chatCooldown - dt);
    if (bubbleText != null) {
      bubbleAge += dt;
      _bubbleLeft -= dt;
      if (_bubbleLeft <= 0) clearBubble();
    }

    final player = crowd.playerFeet;
    if (info.talkable &&
        player != null &&
        (mode == TownspersonMode.idle || mode == TownspersonMode.walking) &&
        (player - feet).distance < _attentionDistance) {
      _path.clear();
      mode = TownspersonMode.attentive;
    }

    switch (mode) {
      case TownspersonMode.idle:
        _timer -= dt;
        if (_timer <= 0) crowd.decide(this);
      case TownspersonMode.walking:
      case TownspersonMode.approaching:
        _followPath(dt);
      case TownspersonMode.waiting:
        _timer -= dt;
        if (partner case final p?) {
          faceTowards(p.feet);
        }
        if (_timer <= 0) crowd.cancelChat(this);
      case TownspersonMode.attentive:
        if (player == null || (player - feet).distance > _releaseDistance) {
          idleFor(0.6 + crowd.random.nextDouble() * 0.8);
        } else {
          faceTowards(player);
        }
      case TownspersonMode.chatting:
      case TownspersonMode.talking:
        break;
    }
  }

  void _followPath(double dt) {
    if (_path.isEmpty) {
      _arrive();
      return;
    }
    final here = feet;
    final target = _path.first;
    final dx = target.dx - here.dx;
    final dy = target.dy - here.dy;
    if (dx.abs() < 0.01 && dy.abs() < 0.01) {
      _path.removeAt(0);
      if (_path.isEmpty) _arrive();
      return;
    }
    final distance = info.speed * dt;
    final move = dx.abs() >= 0.01
        ? Offset(dx.sign * math.min(distance, dx.abs()), 0)
        : Offset(0, dy.sign * math.min(distance, dy.abs()));
    final current = footBounds;
    if (crowd.isBlocked(this, current, current.shift(move))) {
      _blocked += dt;
      _setPose(facingRow, walking: false);
      if (_blocked > 0.7 + crowd.random.nextDouble() * 0.6) {
        _blocked = 0;
        _repaths++;
        if (_repaths > 3 || !crowd.repath(this)) _giveUp();
      }
      return;
    }
    _blocked = 0;
    position.add(Vector2(move.dx, move.dy));
    final row = move.dx.abs() > 0
        ? (move.dx > 0 ? 2 : 1)
        : (move.dy > 0 ? 0 : 3);
    _setPose(row, walking: true);
  }

  void _arrive() {
    if (mode == TownspersonMode.approaching) {
      crowd.beginChat(this);
      return;
    }
    if (info.route != null) {
      idleFor(0.1 + crowd.random.nextDouble() * 0.5);
      return;
    }
    idleFor(1.5 + crowd.random.nextDouble() * 3.5);
  }

  void _giveUp() {
    if (mode == TownspersonMode.approaching) {
      crowd.cancelChat(this);
      return;
    }
    idleFor(0.8 + crowd.random.nextDouble() * 1.5);
  }

  /// Retargets the current walk around whoever is in the way.
  bool repathAvoiding(Set<Cell> avoid) {
    final goal = _path.isEmpty ? null : grid.cellAt(_path.last);
    if (goal == null || avoid.contains(goal)) return false;
    final cells = grid.findPath(cell, goal, avoid: avoid);
    if (cells == null) return false;
    _path
      ..clear()
      ..add(grid.centerOf(cell))
      ..addAll(cells.map(grid.centerOf));
    return true;
  }

  int nextRouteIndex() {
    final route = info.route!;
    _routeIndex = (_routeIndex + 1) % route.length;
    return _routeIndex;
  }

  void _setPose(int row, {required bool walking}) {
    if (row == facingRow && walking == _isWalkingPose) return;
    facingRow = row;
    _isWalkingPose = walking;
    _sprite
      ..animation = walking ? _walking[row] : _standing[row]
      ..playing = walking;
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Keep the sprite on whole pixels, like the player.
    _sprite.position.setValues(
      position.x.roundToDouble() - position.x,
      position.y.roundToDouble() - position.y,
    );
    talkZone?.position.setValues(
      feet.dx - talkZoneSize.x / 2,
      feet.dy - talkZoneSize.y / 2,
    );
  }
}

class _TownChat {
  _TownChat(this.first, this.second, this.lines);

  final Townsperson first;
  final Townsperson second;
  final List<String> lines;
  int index = -1;
  double timer = 0.5;
}

/// Everyone walking around town. Draws them sorted by depth around the
/// player, moves them, and starts their chats.
class TownCrowd extends Component {
  TownCrowd({required this.random}) : super(priority: 1);

  /// Loads everyone who lives on [mapName].
  static Future<TownCrowd> load({
    required Images images,
    required String mapName,
    required Size mapSize,
    required List<Rect> obstacles,
    required List<Rect> noLoiter,
    math.Random? random,
  }) async {
    final crowd = TownCrowd(random: random ?? math.Random());
    final residents = townsfolkOn(mapName).toList(growable: false);
    final grids = {
      for (final area in residents.map((person) => person.area).toSet())
        area: TownWalkGrid(
          mapSize: mapSize,
          obstacles: [...obstacles, ...?townExtraObstacles[area]],
          areas: townWalkAreas[area]!,
        ),
    };
    for (final info in residents) {
      final grid = grids[info.area]!;
      final start = grid.nearestWalkable(info.home);
      if (start == null) continue;
      final region = grid.regionOf(start);
      final wander = <Cell>[];
      final r = info.wanderRadius;
      for (var dy = -r; dy <= r; dy++) {
        for (var dx = -r; dx <= r; dx++) {
          final cell = Cell(start.x + dx, start.y + dy);
          if (grid.regionOf(cell) != region) continue;
          final feet = grid.feetAt(cell).inflate(10);
          if (noLoiter.any(feet.overlaps)) continue;
          wander.add(cell);
        }
      }
      final sheet = SpriteSheet(
        image: await images.load(info.spritePath),
        srcSize: Vector2.all(32),
      );
      final person = Townsperson(
        info: info,
        crowd: crowd,
        grid: grid,
        sheet: sheet,
        start: start,
        wanderCells: wander,
      );
      person
        ..face(crowd.random.nextInt(4))
        ..idleFor(0.3 + crowd.random.nextDouble() * 2.5);
      crowd.people.add(person);
    }
    return crowd;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addAll(people);
  }

  final math.Random random;
  final List<Townsperson> people = [];
  final List<_TownChat> _chats = [];

  /// How many chats have started (for tests and tuning).
  int chatsStarted = 0;

  /// The player's feet, so people can stop, look and step around them.
  Rect Function()? playerFootBounds;

  /// The camera zoom, so speech bubbles stay readable when zoomed out.
  double Function()? cameraZoom;

  late final Component frontPass = _CrowdFrontPass(this);
  late final Component bubblePass = _CrowdBubblePass(this);

  Offset? get playerFeet => playerFootBounds?.call().center;

  Townsperson? byId(String id) {
    for (final person in people) {
      if (person.info.id == id) return person;
    }
    return null;
  }

  @override
  void update(double dt) {
    super.update(dt);
    step(dt);
  }

  /// Moves everyone and runs their chats by [dt] seconds.
  void step(double dt) {
    final clamped = math.min(dt, 0.1);
    for (final person in people) {
      person.think(clamped);
    }
    for (final chat in List.of(_chats)) {
      chat.timer -= clamped;
      if (chat.timer > 0) continue;
      chat.index++;
      if (chat.index >= chat.lines.length) {
        _endChat(chat);
        continue;
      }
      final speaker = chat.index.isEven ? chat.first : chat.second;
      final listener = chat.index.isEven ? chat.second : chat.first;
      final text = chat.lines[chat.index];
      final seconds = (1.4 + text.length * 0.07).clamp(2.2, 4.2);
      speaker.say(text, seconds: seconds);
      listener.clearBubble();
      chat.timer = seconds + 0.35;
    }
  }

  /// What [person] does after standing around for a while.
  void decide(Townsperson person) {
    final route = person.info.route;
    if (route != null) {
      final target = person.grid.nearestWalkable(
        route[person.nextRouteIndex()],
      );
      final cells = target == null
          ? null
          : person.grid.findPath(person.cell, target);
      if (cells == null) {
        person.idleFor(1);
      } else {
        person.followCells(cells);
      }
      return;
    }
    final roll = random.nextDouble();
    if (roll < 0.16) {
      person
        ..face(random.nextInt(4))
        ..idleFor(1 + random.nextDouble() * 1.5);
      return;
    }
    if (roll < 0.5 &&
        person.info.chatty &&
        person.chatCooldown <= 0 &&
        _tryStartChat(person)) {
      return;
    }
    if (roll < 0.56) {
      final lines = townSoloLines[person.info.area]!;
      person
        ..say(lines[random.nextInt(lines.length)])
        ..idleFor(2.5 + random.nextDouble());
      return;
    }
    if (!_wander(person)) person.idleFor(1 + random.nextDouble());
  }

  bool _wander(Townsperson person) {
    final here = person.cell;
    for (var attempt = 0; attempt < 8; attempt++) {
      if (person.wanderCells.isEmpty) return false;
      final goal =
          person.wanderCells[random.nextInt(person.wanderCells.length)];
      final distance = (goal.x - here.x).abs() + (goal.y - here.y).abs();
      if (distance < 3) continue;
      if (_occupied(goal, except: person)) continue;
      final cells = person.grid.findPath(
        here,
        goal,
        avoid: _cellsOfOthers(person),
      );
      if (cells == null || cells.isEmpty) continue;
      return person.followCells(cells);
    }
    return false;
  }

  bool _tryStartChat(Townsperson person) {
    final here = person.cell;
    final others =
        people
            .where(
              (o) =>
                  o != person &&
                  o.info.area == person.info.area &&
                  o.info.chatty &&
                  o.mode == TownspersonMode.idle &&
                  o.chatCooldown <= 0 &&
                  (o.cell.x - here.x).abs() + (o.cell.y - here.y).abs() <= 14,
            )
            .toList()
          ..shuffle(random);
    for (final other in others) {
      final sides = [2, -2]..shuffle(random);
      for (final side in sides) {
        final spot = Cell(other.cell.x + side, other.cell.y);
        if (person.grid.regionOf(spot) != person.grid.regionOf(here)) continue;
        if (_occupied(spot, except: person)) continue;
        final cells = person.grid.findPath(
          here,
          spot,
          avoid: _cellsOfOthers(person, also: other),
        );
        if (cells == null) continue;
        person
          ..partner = other
          ..followCells(cells, as: TownspersonMode.approaching);
        other
          ..partner = person
          ..idleFor(0)
          ..mode = TownspersonMode.waiting
          .._timer = 9;
        if (cells.isEmpty) beginChat(person);
        return true;
      }
    }
    return false;
  }

  /// [person] reached their chat partner.
  void beginChat(Townsperson person) {
    final other = person.partner;
    if (other == null || other.mode != TownspersonMode.waiting) {
      person
        ..partner = null
        ..idleFor(1);
      return;
    }
    person.faceTowards(other.feet);
    other.faceTowards(person.feet);
    person.mode = TownspersonMode.chatting;
    other.mode = TownspersonMode.chatting;
    var first = person;
    var second = other;
    final staff =
        first.info.role == TownRole.staff || second.info.role == TownRole.staff;
    if (staff && first.info.role != TownRole.staff) {
      first = other;
      second = person;
    }
    final pool = staff
        ? townStaffChats
        : townChats[person.info.area] ?? townChats[TownArea.town]!;
    _chats.add(_TownChat(first, second, pool[random.nextInt(pool.length)]));
    chatsStarted++;
  }

  void _endChat(_TownChat chat, {bool interrupted = false}) {
    _chats.remove(chat);
    for (final person in [chat.first, chat.second]) {
      person
        ..partner = null
        ..chatCooldown = 18 + random.nextDouble() * 22;
      if (person.mode == TownspersonMode.chatting) {
        person.idleFor(interrupted ? 0.8 : 1 + random.nextDouble() * 2);
      }
    }
  }

  /// Stops a chat that is being set up or is going on.
  void cancelChat(Townsperson person) {
    for (final chat in _chats) {
      if (chat.first == person || chat.second == person) {
        _endChat(chat, interrupted: true);
        return;
      }
    }
    final other = person.partner;
    for (final p in [person, ?other]) {
      p.partner = null;
      if (p.mode == TownspersonMode.waiting ||
          p.mode == TownspersonMode.approaching) {
        p.idleFor(0.6 + random.nextDouble());
      }
    }
  }

  /// Whether moving [person]'s feet from [current] to [next] walks into the
  /// player or someone else. Moving away from someone they already touch
  /// is fine.
  bool isBlocked(Townsperson person, Rect current, Rect next) {
    bool hits(Rect other) => next.overlaps(other) && !current.overlaps(other);
    final player = playerFootBounds?.call();
    if (player != null && hits(player.inflate(2))) return true;
    for (final other in people) {
      if (other != person && hits(other.footBounds.inflate(1))) return true;
    }
    return false;
  }

  bool repath(Townsperson person) =>
      person.repathAvoiding(_cellsOfOthers(person));

  Set<Cell> _cellsOfOthers(Townsperson person, {Townsperson? also}) {
    final cells = <Cell>{};
    for (final other in people) {
      if (other == person || other == also) continue;
      final c = other.cell;
      cells
        ..add(c)
        ..add(Cell(c.x + 1, c.y))
        ..add(Cell(c.x - 1, c.y));
    }
    final player = playerFeet;
    if (player != null) {
      final c = person.grid.cellAt(player);
      cells
        ..add(c)
        ..add(Cell(c.x + 1, c.y))
        ..add(Cell(c.x - 1, c.y));
    }
    return cells;
  }

  bool _occupied(Cell cell, {required Townsperson except}) {
    for (final other in people) {
      if (other == except) continue;
      final c = other.cell;
      if ((c.x - cell.x).abs() <= 1 && (c.y - cell.y).abs() <= 1) return true;
      final goal = other.destination;
      if (goal != null) {
        final g = other.grid.cellAt(goal);
        if ((g.x - cell.x).abs() <= 1 && (g.y - cell.y).abs() <= 1) {
          return true;
        }
      }
    }
    return false;
  }

  /// The player walked up and pressed TALK. Returns what [id] says, or null.
  List<DialogueLine>? beginTalk(String id) {
    final person = byId(id);
    if (person == null || !person.info.talkable || person.info.talks.isEmpty) {
      return null;
    }
    cancelChat(person);
    person
      ..idleFor(0)
      ..mode = TownspersonMode.talking
      ..clearBubble();
    final player = playerFeet;
    if (player != null) person.faceTowards(player);
    return person.nextTalk();
  }

  void endTalk(String id) {
    final person = byId(id);
    if (person == null || person.mode != TownspersonMode.talking) return;
    person
      ..chatCooldown = 8
      ..idleFor(1.2 + random.nextDouble());
  }

  // ---------------------------------------------------------- drawing

  List<Townsperson> _sorted() =>
      List.of(people)..sort((a, b) => a.feet.dy.compareTo(b.feet.dy));

  bool _inFront(Townsperson person) {
    final player = playerFeet;
    return player != null && person.feet.dy > player.dy;
  }

  /// Draws the people behind the player (this component sits just before
  /// the player); [frontPass] draws the rest just after it.
  @override
  void renderTree(Canvas canvas) {
    for (final person in _sorted()) {
      if (!_inFront(person)) person.renderTree(canvas);
    }
  }

  void _renderFront(Canvas canvas) {
    for (final person in _sorted()) {
      if (_inFront(person)) person.renderTree(canvas);
    }
  }

  static TextStyle? _bubbleStyle;

  void _renderBubbles(Canvas canvas) {
    for (final person in people) {
      final text = person.bubbleText;
      if (text == null) continue;
      final style = _bubbleStyle ??= GoogleFonts.pressStart2p(
        fontSize: 5,
        height: 1.5,
        color: const Color(0xFF2A1C33),
      );
      final painter = person.bubblePainter ??= TextPainter(
        text: TextSpan(text: text, style: style),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 84);
      final opacity = person.bubbleOpacity;
      // Text is about 9 screen pixels tall or more, whatever the zoom.
      final readable = math.max(1.0, 1.8 / (cameraZoom?.call() ?? 1.8));
      final pop =
          readable *
          Curves.easeOutBack.transform(
            (person.bubbleAge / 0.18).clamp(0.0, 1.0),
          );
      final width = (painter.width + 8).ceilToDouble();
      final height = (painter.height + 5).ceilToDouble();
      final tip = Offset(
        person.position.x.roundToDouble() + 16,
        person.position.y.roundToDouble() + 2,
      );
      final box = Rect.fromLTWH(
        (tip.dx - width / 2).roundToDouble(),
        tip.dy - 4 - height,
        width,
        height,
      );
      canvas
        ..save()
        ..translate(tip.dx, tip.dy)
        ..scale(pop)
        ..translate(-tip.dx, -tip.dy);
      if (opacity < 1) {
        canvas.saveLayer(
          box.inflate(4),
          Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
        );
      }
      final outline = Paint()..color = const Color(0xFF2A1C33);
      final fill = Paint()..color = const Color(0xFFFFFBF0);
      final tail = Path()
        ..moveTo(tip.dx - 3, box.bottom - 1)
        ..lineTo(tip.dx + 3, box.bottom - 1)
        ..lineTo(tip.dx, tip.dy)
        ..close();
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(box.inflate(1), const Radius.circular(3)),
          outline,
        )
        ..drawPath(tail.shift(const Offset(0, 1)), outline)
        ..drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(2.5)),
          fill,
        )
        ..drawPath(tail, fill);
      painter.paint(canvas, Offset(box.left + 4, box.top + 3));
      if (opacity < 1) canvas.restore();
      canvas.restore();
    }
  }
}

class _CrowdFrontPass extends Component {
  _CrowdFrontPass(this.crowd) : super(priority: 1);

  final TownCrowd crowd;

  @override
  void renderTree(Canvas canvas) => crowd._renderFront(canvas);
}

/// Speech bubbles go over trees and roofs so they can be read.
class _CrowdBubblePass extends Component {
  _CrowdBubblePass(this.crowd) : super(priority: 3);

  final TownCrowd crowd;

  @override
  void renderTree(Canvas canvas) => crowd._renderBubbles(canvas);
}
