import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/map_object_ids.dart';
import 'hud_widgets.dart';

/// Names shown on the town map for the door objects in `town_new.tmx`.
///
/// To label another building, add its door object's name from Tiled here.
const townMapPlaceNames = <String, String>{
  MapObjectIds.playerDoor: 'Home',
  MapObjectIds.door1: "Mia's House",
  MapObjectIds.door2: 'Store',
  MapObjectIds.door3: 'Sari-Sari Store',
  MapObjectIds.clinicDoor: 'Clinic',
  MapObjectIds.schoolDoor: 'School',
  MapObjectIds.libraryDoor: 'Library',
  'water_station_door': 'Water Station',
  'town_hall': 'Town Hall',
  'airport_map_road': 'To Airport',
  MapObjectIds.busStationDoor: 'Bus Station',
};

/// A labelled place on the town map, in map pixels.
class TownMapPlace {
  const TownMapPlace(this.label, this.position);

  final String label;
  final Offset position;
}

/// Everything the town map shows: a picture of the map, where the player
/// stands and the labelled places, all in map pixels.
class TownMapSnapshot {
  const TownMapSnapshot({
    required this.image,
    required this.mapSize,
    required this.player,
    required this.places,
  });

  final ui.Image image;
  final Size mapSize;
  final Offset player;
  final List<TownMapPlace> places;
}

/// Full-screen town map opened from the HUD's MAP button.
class TownMapPanel extends StatelessWidget {
  const TownMapPanel({
    super.key,
    required this.snapshot,
    required this.onClose,
    this.playerName = 'You',
  });

  final TownMapSnapshot snapshot;
  final VoidCallback onClose;
  final String playerName;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('town-map-scrim'),
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: const ColoredBox(color: HudColors.dim),
          ),
        ),
        Positioned.fill(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Header 34 + footer 22 + padding and borders.
                    const chrome = 34.0 + 22.0 + 28.0;
                    final aspect =
                        snapshot.mapSize.width / snapshot.mapSize.height;
                    var mapHeight = math.max(
                      120.0,
                      constraints.maxHeight - chrome,
                    );
                    var mapWidth = mapHeight * aspect;
                    if (mapWidth > constraints.maxWidth - 26) {
                      mapWidth = constraints.maxWidth - 26;
                      mapHeight = mapWidth / aspect;
                    }
                    return HudPanel(
                      key: const ValueKey('town-map-panel'),
                      width: mapWidth + 26,
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _header(),
                          SizedBox(
                            width: mapWidth,
                            height: mapHeight,
                            child: _TownMapView(
                              snapshot: snapshot,
                              playerName: playerName,
                            ),
                          ),
                          _footer(),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _header() => SizedBox(
    height: 34,
    child: Row(
      children: [
        const Icon(Icons.map_outlined, size: 16, color: HudColors.yellowIcon),
        const SizedBox(width: 8),
        Text('TOWN MAP', style: hudPixel(8, HudColors.yellow)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'WILLOWMERE HAMLET',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: hudPixel(6, HudColors.soft),
          ),
        ),
        Tooltip(
          message: 'Close map',
          child: Semantics(
            button: true,
            label: 'Close map',
            child: InkWell(
              key: const ValueKey('town-map-close'),
              onTap: onClose,
              child: const SizedBox(
                width: 34,
                height: 34,
                child: Icon(Icons.close, size: 18, color: HudColors.text),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _footer() => SizedBox(
    height: 22,
    child: Row(
      children: [
        const _YouDot(size: 9),
        const SizedBox(width: 6),
        Text('YOU', style: hudPixel(5.5, HudColors.text)),
        const SizedBox(width: 14),
        const _PlaceDot(),
        const SizedBox(width: 6),
        Text('PLACES', style: hudPixel(5.5, HudColors.text)),
        const Spacer(),
        Text('M / ESC TO CLOSE', style: hudPixel(5, HudColors.soft)),
      ],
    ),
  );
}

class _TownMapView extends StatelessWidget {
  const _TownMapView({required this.snapshot, required this.playerName});

  final TownMapSnapshot snapshot;
  final String playerName;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / snapshot.mapSize.width;
        Offset toView(Offset mapPoint) => mapPoint * scale;
        final player = toView(snapshot.player);
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: HudColors.deepBorder, width: 2),
          ),
          child: ClipRect(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: RawImage(
                    key: const ValueKey('town-map-image'),
                    image: snapshot.image,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                // A light night tint so the labels stand out.
                const Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(color: Color(0x2A0D0620)),
                  ),
                ),
                for (final place in snapshot.places)
                  _placeLabel(place, toView(place.position), constraints),
                Positioned(
                  left: player.dx - 40,
                  top: player.dy - 33,
                  width: 80,
                  height: 58,
                  child: Semantics(
                    label: '$playerName is here',
                    child: ExcludeSemantics(
                      child: _PlayerMarker(name: playerName),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _placeLabel(
    TownMapPlace place,
    Offset point,
    BoxConstraints constraints,
  ) {
    const width = 96.0;
    // Keep labels inside the map near the edges.
    final left = (point.dx - width / 2)
        .clamp(0.0, math.max(0.0, constraints.maxWidth - width))
        .toDouble();
    final top = (point.dy - 21)
        .clamp(0.0, math.max(0.0, constraints.maxHeight - 26))
        .toDouble();
    return Positioned(
      left: left,
      top: top,
      width: width,
      child: IgnorePointer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(
                color: HudColors.panel,
                border: Border.all(color: HudColors.panelBorder),
              ),
              child: Text(
                place.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: hudPixel(5, HudColors.text),
              ),
            ),
            const SizedBox(height: 3),
            const _PlaceDot(),
          ],
        ),
      ),
    );
  }
}

class _PlayerMarker extends StatefulWidget {
  const _PlayerMarker({required this.name});

  final String name;

  @override
  State<_PlayerMarker> createState() => _PlayerMarkerState();
}

class _PlayerMarkerState extends State<_PlayerMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (!reduceMotion) _pulse.repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('town-map-player'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          // Fixed height, so the dot below lands exactly on the player.
          height: 14,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: HudColors.yellow,
            border: Border.all(color: HudColors.ink),
            boxShadow: const [
              BoxShadow(color: HudColors.shadow, offset: Offset(0, 2)),
            ],
          ),
          child: Center(
            widthFactor: 1,
            child: Text('YOU', style: hudPixel(5.5, HudColors.ink)),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 30,
          height: 30,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) =>
                CustomPaint(painter: _PulsePainter(_pulse.value), child: child),
            child: const Center(child: _YouDot(size: 12)),
          ),
        ),
      ],
    );
  }
}

class _PulsePainter extends CustomPainter {
  const _PulsePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      6 + 9 * t,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = HudColors.yellow.withValues(alpha: 0.9 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.t != t;
}

class _YouDot extends StatelessWidget {
  const _YouDot({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: HudColors.yellow,
      shape: BoxShape.circle,
      border: Border.all(color: HudColors.ink, width: 2),
    ),
  );
}

class _PlaceDot extends StatelessWidget {
  const _PlaceDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: BoxDecoration(
      color: HudColors.soft,
      border: Border.all(color: HudColors.ink),
    ),
  );
}

/// The small town map always shown on the HUD. It follows the player and
/// opens the full [TownMapPanel] when tapped.
class TownMinimap extends StatelessWidget {
  const TownMinimap({
    super.key,
    required this.snapshot,
    required this.player,
    required this.onOpen,
    this.screenArea,
  });

  /// The minimap always shows more than the screen, so it helps even when
  /// the game camera is zoomed in: at least this many times the screen's
  /// height, and [widerThanScreen] times its width. (Phone screens are very
  /// wide, so a bigger width factor would make the map too small to read.)
  static const tallerThanScreen = 3.0;
  static const widerThanScreen = 2.0;

  /// Size of the minimap on tablets and computers.
  static const size = Size(176, 128);

  /// How much of the town it shows there, in map pixels: about 18 x 13
  /// tiles, more than the game screen shows (about 15 x 10).
  static const view = Size(576, 420);

  /// On phones the minimap is bigger, so its wider view stays readable.
  static const phoneSize = Size(236, 168);
  static const phoneView = Size(576, 420);

  /// Screens whose shorter side is below this are phones.
  static const phoneShortestSide = 500.0;

  static bool isPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide < phoneShortestSide;

  final TownMapSnapshot snapshot;

  /// Where the player stands now, in map pixels.
  final Offset player;
  final VoidCallback onOpen;

  /// How much of the map the game screen shows, in map pixels.
  final Size? screenArea;

  /// How tall an area the minimap shows for a box of [box] size.
  static double shownHeightFor({
    required Size box,
    required Size base,
    Size? screenArea,
  }) {
    var height = base.height;
    final screen = screenArea;
    if (screen != null && !screen.isEmpty) {
      height = math.max(height, screen.height * tallerThanScreen);
      height = math.max(
        height,
        screen.width * widerThanScreen * box.height / box.width,
      );
    }
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final phone = isPhone(context);
    final size = phone ? phoneSize : TownMinimap.size;
    final view = phone ? phoneView : TownMinimap.view;
    return Semantics(
      button: true,
      label: 'Town map. Tap to open the full map.',
      child: Tooltip(
        message: 'Open the town map',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('hud-minimap'),
            onTap: onOpen,
            child: HudPanel(
              width: size.width,
              height: size.height,
              padding: const EdgeInsets.all(3),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: CustomPaint(
                        painter: _MinimapPainter(
                          snapshot: snapshot,
                          player: player,
                          shownHeight: shownHeightFor(
                            box: size,
                            base: view,
                            screenArea: screenArea,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 4,
                    top: 4,
                    child: _MinimapTag(
                      child: Text('MAP', style: hudPixel(7, HudColors.yellow)),
                    ),
                  ),
                  const Positioned(
                    right: 4,
                    bottom: 4,
                    child: _MinimapTag(
                      child: Icon(
                        Icons.open_in_full,
                        size: 11,
                        color: HudColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MinimapTag extends StatelessWidget {
  const _MinimapTag({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: HudColors.ink.withValues(alpha: 0.82),
      border: Border.all(color: HudColors.panelBorder),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: child,
    ),
  );
}

class _MinimapPainter extends CustomPainter {
  _MinimapPainter({
    required this.snapshot,
    required this.player,
    required this.shownHeight,
  });

  final TownMapSnapshot snapshot;
  final Offset player;

  /// How tall an area of the town to show, in map pixels.
  final double shownHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final mapSize = snapshot.mapSize;
    // Keep the shown area the minimap's shape, centered on the player, and
    // inside the town.
    final viewWidth = math.min(
      mapSize.width,
      shownHeight * size.width / size.height,
    );
    final viewHeight = math.min(
      mapSize.height,
      viewWidth * size.height / size.width,
    );
    final left = (player.dx - viewWidth / 2)
        .clamp(0.0, math.max(0.0, mapSize.width - viewWidth))
        .toDouble();
    final top = (player.dy - viewHeight / 2)
        .clamp(0.0, math.max(0.0, mapSize.height - viewHeight))
        .toDouble();
    final view = Rect.fromLTWH(left, top, viewWidth, viewHeight);
    final scale = size.width / view.width;

    canvas.drawRect(Offset.zero & size, Paint()..color = HudColors.ink);
    final image = snapshot.image;
    final toImage = image.width / mapSize.width;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(
        view.left * toImage,
        view.top * toImage,
        view.width * toImage,
        view.height * toImage,
      ),
      Rect.fromLTWH(0, 0, view.width * scale, view.height * scale),
      Paint()..filterQuality = FilterQuality.medium,
    );

    Offset toMinimap(Offset point) =>
        Offset((point.dx - view.left) * scale, (point.dy - view.top) * scale);

    // Places, as small markers.
    final outline = Paint()..color = HudColors.ink;
    final placeFill = Paint()..color = HudColors.soft;
    for (final place in snapshot.places) {
      final p = toMinimap(place.position);
      if (!(Offset.zero & size).inflate(4).contains(p)) continue;
      canvas
        ..drawRect(Rect.fromCenter(center: p, width: 7, height: 7), outline)
        ..drawRect(Rect.fromCenter(center: p, width: 4, height: 4), placeFill);
    }

    // The player.
    final me = toMinimap(player);
    canvas
      ..drawCircle(me, 6, outline)
      ..drawCircle(me, 4.5, Paint()..color = HudColors.yellow)
      ..drawCircle(me, 1.8, outline);
  }

  @override
  bool shouldRepaint(_MinimapPainter old) =>
      old.player != player ||
      old.snapshot != snapshot ||
      old.shownHeight != shownHeight;
}
