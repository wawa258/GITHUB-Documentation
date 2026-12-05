import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

const _sceneWidth = 844.0;
const _sceneHeight = 390.0;
const _layerDirectory = 'assets/images/codenect_background_layers/';

class AnimatedCodenectBackground extends StatefulWidget {
  const AnimatedCodenectBackground({super.key, this.fit = BoxFit.cover});

  final BoxFit fit;

  @override
  State<AnimatedCodenectBackground> createState() =>
      _AnimatedCodenectBackgroundState();
}

class _AnimatedCodenectBackgroundState extends State<AnimatedCodenectBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      setState(() => _elapsed = elapsed);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsedSeconds =
        _elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    return ClipRect(
      key: const ValueKey('codenect-animated-background'),
      child: FittedBox(
        fit: widget.fit,
        alignment: Alignment.center,
        child: SizedBox(
          width: _sceneWidth,
          height: _sceneHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                '${_layerDirectory}scene-base.webp',
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
              for (final cloud in _clouds) _buildCloud(cloud, elapsedSeconds),
              for (final tree in _trees) _buildTree(tree, elapsedSeconds),
              CustomPaint(
                key: const ValueKey('codenect-fireflies'),
                painter: _FireflyPainter(elapsedSeconds),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCloud(_CloudLayer cloud, double elapsedSeconds) {
    final phase = _loopProgress(
      elapsedSeconds,
      cloud.duration,
      cloud.initialDelay,
    );
    final translation =
        cloud.startTranslation +
        (cloud.endTranslation - cloud.startTranslation) * phase;
    return Positioned(
      left: cloud.x + translation,
      top: cloud.y,
      width: cloud.width,
      height: cloud.height,
      child: Image.asset(
        '$_layerDirectory${cloud.asset}',
        key: ValueKey('codenect-cloud-${cloud.id}'),
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
      ),
    );
  }

  Widget _buildTree(_TreeLayer tree, double elapsedSeconds) {
    final cycle = (elapsedSeconds + tree.initialDelay) % (tree.duration * 2);
    final progress = cycle <= tree.duration
        ? cycle / tree.duration
        : (tree.duration * 2 - cycle) / tree.duration;
    final easedProgress = Curves.easeInOut.transform(progress);
    final angle = (easedProgress * 2 - 1) * 1.4 * math.pi / 180;
    return Positioned(
      left: tree.x,
      top: tree.y,
      width: tree.width,
      height: tree.height,
      child: Transform.rotate(
        alignment: Alignment.bottomCenter,
        angle: angle,
        child: Image.asset(
          '$_layerDirectory${tree.asset}',
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

double _loopProgress(double elapsed, double duration, double initialDelay) =>
    ((elapsed + initialDelay) % duration) / duration;

class _CloudLayer {
  const _CloudLayer(
    this.id,
    this.asset,
    this.x,
    this.y,
    this.width,
    this.height,
    this.startTranslation,
    this.endTranslation,
    this.duration,
    this.initialDelay,
  );

  final String id;
  final String asset;
  final double x;
  final double y;
  final double width;
  final double height;
  final double startTranslation;
  final double endTranslation;
  final double duration;
  final double initialDelay;
}

const _clouds = <_CloudLayer>[
  _CloudLayer(
    'A',
    'cloud-a.webp',
    0,
    21.804,
    67.256,
    47.035,
    -71.26,
    848,
    153.2,
    11.88,
  ),
  _CloudLayer(
    'B',
    'cloud-b.webp',
    76.927,
    9.935,
    114.731,
    58.465,
    -195.66,
    771.07,
    175.8,
    35.58,
  ),
  _CloudLayer(
    'CD',
    'cloud-cd.webp',
    244.408,
    -14.681,
    188.581,
    43.079,
    -436.99,
    603.59,
    160.1,
    67.23,
  ),
  _CloudLayer(
    'E',
    'cloud-e.webp',
    167.921,
    129.942,
    89.675,
    43.519,
    -261.6,
    680.08,
    188.3,
    52.31,
  ),
  _CloudLayer(
    'F',
    'cloud-f.webp',
    456.727,
    96.973,
    200.89,
    62.421,
    -661.62,
    391.27,
    191.4,
    120.27,
  ),
];

class _TreeLayer {
  const _TreeLayer(
    this.asset,
    this.x,
    this.y,
    this.width,
    this.height,
    this.duration,
    this.initialDelay,
  );

  final String asset;
  final double x;
  final double y;
  final double width;
  final double height;
  final double duration;
  final double initialDelay;
}

const _trees = <_TreeLayer>[
  _TreeLayer('tree-left.webp', 2.638, 91.698, 243.529, 174.075, 7, 0),
  _TreeLayer('tree-right.webp', 606.625, 80.708, 234.737, 185.065, 8.4, 3.2),
];

class _Firefly {
  const _Firefly(
    this.x,
    this.y,
    this.motionDuration,
    this.motionDelay,
    this.glowDuration,
    this.glowDelay,
    this.atOneThird,
    this.atTwoThirds,
  );

  final double x;
  final double y;
  final double motionDuration;
  final double motionDelay;
  final double glowDuration;
  final double glowDelay;
  final Offset atOneThird;
  final Offset atTwoThirds;
}

const _fireflies = <_Firefly>[
  _Firefly(
    472.91,
    209.1,
    12.3,
    6.3,
    3.06,
    2.43,
    Offset(-0.71, 0.66),
    Offset(6.36, -0.38),
  ),
  _Firefly(
    522.15,
    209.05,
    17.9,
    17.27,
    3.11,
    1.91,
    Offset(-6.09, -2.16),
    Offset(-6.14, 3.41),
  ),
  _Firefly(
    589.55,
    212.95,
    11.2,
    5.2,
    2.68,
    2.26,
    Offset(-5.14, -5.33),
    Offset(0.43, -4.84),
  ),
  _Firefly(
    563.55,
    214.46,
    18,
    17.92,
    3.48,
    2.46,
    Offset(0.29, 1.54),
    Offset(0, 1.79),
  ),
  _Firefly(
    615.33,
    215.88,
    16.9,
    6.53,
    3.72,
    3.15,
    Offset(-2.77, -2.97),
    Offset(-3.16, -4.73),
  ),
  _Firefly(
    351.39,
    216.7,
    11.5,
    7.24,
    3.36,
    0.91,
    Offset(-7.49, -3.19),
    Offset(6.15, -0.33),
  ),
  _Firefly(
    338.77,
    219.23,
    11.7,
    0.7,
    3.39,
    0.6,
    Offset(-6.19, -1.84),
    Offset(6.96, 2.84),
  ),
  _Firefly(
    461.66,
    222.46,
    11.8,
    4.96,
    2.23,
    0.6,
    Offset(0.89, -0.58),
    Offset(-4.64, 2.55),
  ),
  _Firefly(
    533.95,
    223.79,
    17,
    10.91,
    2,
    1.98,
    Offset(7.06, 3.34),
    Offset(-2.94, 4.23),
  ),
  _Firefly(
    636.45,
    231.42,
    11.6,
    6.76,
    2.29,
    1.38,
    Offset(-4.3, -2.66),
    Offset(4.09, -1.88),
  ),
  _Firefly(
    317.3,
    234.1,
    12.3,
    1.9,
    3.62,
    2.96,
    Offset(-1.92, -0.51),
    Offset(6.89, -0.18),
  ),
  _Firefly(
    596.55,
    234.6,
    17.2,
    10.38,
    2.64,
    0.27,
    Offset(-3.76, -3.41),
    Offset(3.59, 4.84),
  ),
  _Firefly(
    289.36,
    240.72,
    15.2,
    4.46,
    2.15,
    1.55,
    Offset(-6.92, 5.09),
    Offset(-3.92, 2.25),
  ),
  _Firefly(
    438.83,
    242.1,
    17.4,
    3.55,
    1.83,
    0.49,
    Offset(-6.47, -2.99),
    Offset(0.89, 3.88),
  ),
  _Firefly(
    353.85,
    245.81,
    13.5,
    12.03,
    3.76,
    2.47,
    Offset(-0.81, -4.83),
    Offset(-4.86, -1.44),
  ),
  _Firefly(
    308.42,
    245.82,
    15.9,
    15.31,
    1.84,
    1.17,
    Offset(2.87, 0.93),
    Offset(-5.39, -5.11),
  ),
  _Firefly(
    502.88,
    256.8,
    16.2,
    14.58,
    3.27,
    2.3,
    Offset(-0.27, 2.54),
    Offset(-2.72, 5.49),
  ),
  _Firefly(
    302.82,
    259.52,
    13.9,
    10.99,
    3.53,
    2.02,
    Offset(4.4, 4.57),
    Offset(-2.22, 2.04),
  ),
  _Firefly(
    613.68,
    259.66,
    18,
    15.84,
    3.26,
    1.27,
    Offset(1.87, -1.29),
    Offset(1.24, 1.2),
  ),
  _Firefly(
    516.79,
    262.15,
    11.2,
    6.73,
    2.76,
    0.64,
    Offset(3.53, 0.89),
    Offset(-0.89, 3.72),
  ),
  _Firefly(
    293.55,
    265.63,
    13.1,
    8.88,
    2.21,
    0.37,
    Offset(2.98, -0.03),
    Offset(1.72, 4.63),
  ),
  _Firefly(
    340.85,
    268.48,
    12.4,
    5.34,
    3.41,
    3.12,
    Offset(6.09, 1.76),
    Offset(-0.87, 4.31),
  ),
  _Firefly(
    309.8,
    269.62,
    16.9,
    14.34,
    3.22,
    3.06,
    Offset(5.7, -1.27),
    Offset(1.25, -2.02),
  ),
  _Firefly(
    298.99,
    272.15,
    15.4,
    7.61,
    2.43,
    2.04,
    Offset(-3.35, -3.64),
    Offset(-0.74, -2.47),
  ),
  _Firefly(
    498.27,
    280.15,
    16,
    9.13,
    2.42,
    1.92,
    Offset(7.23, -0.52),
    Offset(-6.38, -5.15),
  ),
  _Firefly(
    396.63,
    280.28,
    12,
    0.56,
    3.06,
    1.37,
    Offset(-7.21, -4.01),
    Offset(-0.68, -5.23),
  ),
  _Firefly(
    411.76,
    283.8,
    14.3,
    2.56,
    1.82,
    0.86,
    Offset(1.95, 1.71),
    Offset(4.61, 5.04),
  ),
  _Firefly(
    748.09,
    287.23,
    15.3,
    11.57,
    2.59,
    2.05,
    Offset(3.21, -3.53),
    Offset(-3.41, -1.7),
  ),
  _Firefly(
    524.95,
    288.63,
    15.4,
    14.01,
    2.55,
    1.45,
    Offset(6.09, -4.54),
    Offset(6.49, 2.45),
  ),
  _Firefly(
    293.67,
    293.38,
    16.1,
    13.18,
    3.08,
    2.21,
    Offset(5.69, 3.26),
    Offset(6.66, -0.4),
  ),
  _Firefly(
    338.85,
    292.62,
    13.2,
    12.01,
    3.51,
    1.22,
    Offset(-4.3, 4.4),
    Offset(7.21, 5.25),
  ),
  _Firefly(
    612.81,
    294.87,
    16.7,
    1.07,
    3.4,
    0.59,
    Offset(-6.26, -0.65),
    Offset(0.75, 2.95),
  ),
  _Firefly(
    540.18,
    297.93,
    16.9,
    11.65,
    3.69,
    1.82,
    Offset(-2.47, 3.17),
    Offset(-5.39, -3.86),
  ),
];

final _leftSideFireflies = _fireflies
    .where((firefly) => firefly.x >= _sceneWidth / 2)
    .take(12)
    .map(_mirrorFirefly)
    .toList(growable: false);

_Firefly _mirrorFirefly(_Firefly source) => _Firefly(
  _sceneWidth - source.x,
  source.y,
  source.motionDuration,
  (source.motionDelay + source.motionDuration * 0.37) % source.motionDuration,
  source.glowDuration,
  (source.glowDelay + source.glowDuration * 0.53) % (source.glowDuration * 2),
  Offset(-source.atOneThird.dx, source.atOneThird.dy),
  Offset(-source.atTwoThirds.dx, source.atTwoThirds.dy),
);

class _FireflyPainter extends CustomPainter {
  const _FireflyPainter(this.elapsedSeconds);

  final double elapsedSeconds;

  @override
  void paint(Canvas canvas, Size size) {
    for (final firefly in _fireflies) {
      _paintFirefly(canvas, firefly);
    }
    for (final firefly in _leftSideFireflies) {
      _paintFirefly(canvas, firefly);
    }
  }

  void _paintFirefly(Canvas canvas, _Firefly firefly) {
    final motion = _fireflyMotion(firefly, elapsedSeconds);
    final center = Offset(firefly.x, firefly.y) + motion;
    final opacity = _fireflyOpacity(firefly, elapsedSeconds);
    const radius = 2.1;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFDF0).withValues(alpha: opacity),
          const Color(0xF2FFF27A).withValues(alpha: 0.95 * opacity),
          const Color(0x00FFE45C).withValues(alpha: 0),
        ],
        stops: const [0, 0.3, 1],
      ).createShader(bounds);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _FireflyPainter oldDelegate) =>
      elapsedSeconds != oldDelegate.elapsedSeconds;
}

Offset _fireflyMotion(_Firefly firefly, double elapsedSeconds) {
  final phase = _loopProgress(
    elapsedSeconds,
    firefly.motionDuration,
    firefly.motionDelay,
  );
  if (phase < 1 / 3) {
    final t = Curves.easeInOut.transform(phase * 3);
    return Offset.lerp(Offset.zero, firefly.atOneThird, t)!;
  }
  if (phase < 2 / 3) {
    final t = Curves.easeInOut.transform((phase - 1 / 3) * 3);
    return Offset.lerp(firefly.atOneThird, firefly.atTwoThirds, t)!;
  }
  final t = Curves.easeInOut.transform((phase - 2 / 3) * 3);
  return Offset.lerp(firefly.atTwoThirds, Offset.zero, t)!;
}

double _fireflyOpacity(_Firefly firefly, double elapsedSeconds) {
  final cycle =
      (elapsedSeconds + firefly.glowDelay) % (firefly.glowDuration * 2);
  final phase = cycle <= firefly.glowDuration
      ? cycle / firefly.glowDuration
      : (firefly.glowDuration * 2 - cycle) / firefly.glowDuration;
  return 0.35 + 0.65 * Curves.easeInOut.transform(phase);
}
