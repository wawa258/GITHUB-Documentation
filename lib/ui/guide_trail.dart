import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';

/// Ways to walk to one place on a map, around its walls.
///
/// The map is split into small cells, and each cell knows how far it is from
/// [target] on foot. That is worked out once; a path from anywhere is then
/// just a walk to ever closer cells.
class WalkingRoute {
  WalkingRoute({
    required this.mapSize,
    required List<Rect> walls,
    required this.target,
    required this.feetSize,
    required this.reachable,
  }) : _columns = (mapSize.width / cell).floor(),
       _rows = (mapSize.height / cell).floor() {
    _measure(walls);
  }

  static const cell = 8.0;

  /// Room the path likes to keep from walls; tighter spots are only used
  /// when there is no other way.
  static const _elbowRoom = 6.0;
  static const _tightCost = 5;

  final Size mapSize;
  final Rect target;
  final Size feetSize;

  /// Where the middle of the feet can be on the map at all.
  final Rect reachable;
  final int _columns;
  final int _rows;

  /// 0 for a wall, else what a step into the cell costs.
  late final Uint8List _cost = Uint8List(_columns * _rows);

  /// The walking cost to [target]; -1 where it can't be reached.
  late final Int32List _distance = Int32List(_columns * _rows)
    ..fillRange(0, _columns * _rows, -1);

  Offset _middle(int index) => Offset(
    (index % _columns + 0.5) * cell,
    (index ~/ _columns + 0.5) * cell,
  );

  Rect _feetAt(Offset middle) => Rect.fromCenter(
    center: middle,
    width: feetSize.width,
    height: feetSize.height,
  );

  /// Calls [visit] for each cell whose feet box touches [area].
  void _cellsTouching(Rect area, void Function(int index) visit) {
    final halfWidth = feetSize.width / 2;
    final halfHeight = feetSize.height / 2;
    final left = math.max(0, ((area.left - halfWidth) / cell).floor());
    final right = math.min(
      _columns - 1,
      ((area.right + halfWidth) / cell).floor(),
    );
    final top = math.max(0, ((area.top - halfHeight) / cell).floor());
    final bottom = math.min(
      _rows - 1,
      ((area.bottom + halfHeight) / cell).floor(),
    );
    for (var row = top; row <= bottom; row++) {
      for (var column = left; column <= right; column++) {
        final index = row * _columns + column;
        if (_feetAt(_middle(index)).overlaps(area)) visit(index);
      }
    }
  }

  void _measure(List<Rect> walls) {
    for (var i = 0; i < _cost.length; i++) {
      final middle = _middle(i);
      _cost[i] =
          middle.dx >= reachable.left &&
              middle.dx <= reachable.right &&
              middle.dy >= reachable.top &&
              middle.dy <= reachable.bottom
          ? 1
          : 0;
    }
    for (final wall in walls) {
      _cellsTouching(wall.inflate(_elbowRoom), (i) {
        if (_cost[i] == 1) _cost[i] = _tightCost;
      });
    }
    for (final wall in walls) {
      _cellsTouching(wall, (i) => _cost[i] = 0);
    }

    // Outwards from the target, nearest cells first: one bucket per
    // distance, reused in a ring.
    final buckets = List.generate(_tightCost + 1, (_) => <int>[]);
    var waiting = 0;
    _cellsTouching(target, (i) {
      if (_cost[i] == 0) return;
      _distance[i] = 0;
      buckets[0].add(i);
      waiting++;
    });
    for (var distance = 0; waiting > 0; distance++) {
      final bucket = buckets[distance % buckets.length];
      while (bucket.isNotEmpty) {
        final i = bucket.removeLast();
        waiting--;
        if (_distance[i] != distance) continue;
        for (final next in _neighbours(i)) {
          if (next < 0 || _cost[next] == 0) continue;
          final total = distance + _cost[i];
          final known = _distance[next];
          if (known >= 0 && known <= total) continue;
          _distance[next] = total;
          buckets[total % buckets.length].add(next);
          waiting++;
        }
      }
    }
  }

  /// Left, right, up, down; -1 past the edge of the map.
  List<int> _neighbours(int i) {
    final column = i % _columns;
    return [
      column > 0 ? i - 1 : -1,
      column < _columns - 1 ? i + 1 : -1,
      i - _columns,
      i + _columns < _distance.length ? i + _columns : -1,
    ];
  }

  /// The cell of [feet], or the nearest one the target can be reached from.
  int? cellNear(Offset feet) {
    final column = (feet.dx / cell).floor().clamp(0, _columns - 1);
    final row = (feet.dy / cell).floor().clamp(0, _rows - 1);
    int? best;
    var bestDistance = double.infinity;
    const around = 4;
    for (var dy = -around; dy <= around; dy++) {
      for (var dx = -around; dx <= around; dx++) {
        final c = column + dx;
        final r = row + dy;
        if (c < 0 || r < 0 || c >= _columns || r >= _rows) continue;
        final i = r * _columns + c;
        if (_distance[i] < 0) continue;
        final distance = (_middle(i) - feet).distanceSquared;
        if (distance < bestDistance) {
          bestDistance = distance;
          best = i;
        }
      }
    }
    return best;
  }

  /// The way from [start] (see [cellNear]) to the target, cell by cell,
  /// with as few turns as possible.
  List<Offset> pathFrom(int start) {
    final path = [_middle(start)];
    var current = start;
    var direction = -1;
    while (_distance[current] > 0) {
      final neighbours = _neighbours(current);
      var next = -1;
      for (var side = 0; side < neighbours.length; side++) {
        final candidate = neighbours[side];
        if (candidate < 0 || _distance[candidate] < 0) continue;
        if (_distance[candidate] + _cost[candidate] != _distance[current]) {
          continue;
        }
        if (next < 0 || side == direction) next = candidate;
      }
      if (next < 0) break;
      direction = neighbours.indexOf(next);
      current = next;
      path.add(_middle(current));
    }
    return path;
  }
}

/// Moving gold arrows on the floor that show the player where to walk.
class GuideTrail extends Component {
  GuideTrail({
    required WalkingRoute Function() route,
    required this.playerFeet,
  }) : _buildRoute = route;

  final WalkingRoute Function() _buildRoute;
  final Rect Function() playerFeet;

  /// Built the first time the arrows are needed on this map.
  late final WalkingRoute _route = _buildRoute();

  /// Shown only while the player has somewhere to be guided to.
  bool visible = false;

  static const _spacing = 24.0;
  static const _clearOfPlayer = 22.0;
  static const _gold = Color(0xFFFFDA3E);
  static const _shade = Color(0xFF6B3F00);

  int? _cell;
  List<({Offset at, double turn, double along})> _arrows = const [];
  double _time = 0;

  /// Where the arrows are now, from the player to the target.
  List<Offset> get arrows => [
    if (visible)
      for (final arrow in _arrows) arrow.at,
  ];

  @override
  void update(double dt) {
    super.update(dt);
    if (!visible) return;
    _time += dt;
    final cell = _route.cellNear(playerFeet().center);
    if (cell == _cell) return;
    _cell = cell;
    _arrows = cell == null ? const [] : _arrowsAlong(_route.pathFrom(cell));
  }

  static List<({Offset at, double turn, double along})> _arrowsAlong(
    List<Offset> path,
  ) {
    final arrows = <({Offset at, double turn, double along})>[];
    // Counted from the target, so the arrows stay put while the player
    // walks towards it.
    final length = (path.length - 1) * WalkingRoute.cell;
    for (var i = 1; i < path.length; i++) {
      final left = length - i * WalkingRoute.cell;
      if (left % _spacing != 0 || i * WalkingRoute.cell < _clearOfPlayer) {
        continue;
      }
      final step = path[i] - path[i - 1];
      arrows.add((at: path[i], turn: step.direction, along: left));
    }
    return arrows;
  }

  @override
  void render(Canvas canvas) {
    if (!visible) return;
    for (final arrow in _arrows) {
      // A light running along the trail towards the target.
      final wave = math.sin(arrow.along / 26 + _time * 5);
      final paint = Paint()
        ..isAntiAlias = false
        ..color = _gold.withValues(alpha: 0.62 + 0.38 * wave.clamp(0.0, 1.0));
      final shade = Paint()
        ..isAntiAlias = false
        ..color = _shade.withValues(alpha: 0.7);
      canvas
        ..save()
        ..translate(arrow.at.dx, arrow.at.dy + 1.5);
      _chevron(canvas, arrow.turn, shade);
      canvas.translate(0, -1.5);
      _chevron(canvas, arrow.turn, paint);
      canvas.restore();
    }
  }

  static void _chevron(Canvas canvas, double turn, Paint paint) {
    canvas
      ..save()
      ..rotate(turn);
    for (final (x, y) in const [(-4.0, -6.0), (-1.0, -3.5), (2.0, -1.5)]) {
      canvas.drawRect(Rect.fromLTWH(x, y, 4, 3), paint);
      canvas.drawRect(Rect.fromLTWH(x, -y - 3, 4, 3), paint);
    }
    canvas.restore();
  }
}
