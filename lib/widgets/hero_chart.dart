import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// Looping candle animation used as the home-screen backdrop.
class HeroChart extends StatefulWidget {
  const HeroChart({super.key});
  @override
  State<HeroChart> createState() => _HeroChartState();
}

class _HeroChartState extends State<HeroChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();
  late final List<Candle> candles = buildLegs(40, [
    [58, 5],
    [46, 4],
    [72, 6],
    [60, 4],
    [88, 7],
    [70, 4],
    [96, 6],
    [64, 8],
    [80, 5],
  ], amp: 2.2).candles;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, __) => CustomPaint(
        size: Size.infinite,
        painter: _HeroPainter(candles, _c.value),
      ),
    ),
  );
}

class _HeroPainter extends CustomPainter {
  final List<Candle> cs;
  final double t;
  _HeroPainter(this.cs, this.t);

  @override
  void paint(Canvas canvas, Size s) {
    final lo = cs.map((e) => e.l).reduce(math.min) - 4;
    final hi = cs.map((e) => e.h).reduce(math.max) + 4;
    final dx = s.width / (cs.length + 1);
    double y(double p) => s.height - (p - lo) / (hi - lo) * s.height;
    // draw-in for the first 70% of the loop, hold, fade out in the last 10%
    final draw =
        Curves.easeInOut.transform((t / .7).clamp(0.0, 1.0)) * cs.length;
    final fade = t > .9 ? 1 - (t - .9) / .1 : 1.0;
    final path = Path();
    for (var i = 0; i < cs.length; i++) {
      final f = (draw - i).clamp(0.0, 1.0);
      if (f <= 0) break;
      final c = cs[i];
      final col = (c.bull ? C.green : C.red).withOpacity(.55 * fade);
      final x = dx * (i + .5);
      final cl = c.o + (c.c - c.o) * f;
      canvas.drawLine(
        Offset(x, y(c.h)),
        Offset(x, y(c.l)),
        Paint()
          ..color = col
          ..strokeWidth = 1.3,
      );
      final top = y(math.max(c.o, cl)), bot = y(math.min(c.o, cl));
      canvas.drawRect(
        Rect.fromLTRB(
          x - dx * .27,
          top,
          x + dx * .27,
          math.max(bot, top + 1.5),
        ),
        Paint()..color = col,
      );
      i == 0 ? path.moveTo(x, y(cl)) : path.lineTo(x, y(cl));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = C.cyan.withOpacity(.7 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  @override
  bool shouldRepaint(_HeroPainter o) => o.t != t;
}
