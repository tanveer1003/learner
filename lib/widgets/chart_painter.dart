import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// Draws a lesson's candles + animated overlays for step [step] at progress [t] (0..1).
class ChartPainter extends CustomPainter {
  final Lesson lesson;
  final int step;
  final double t;
  final double pulse; // 0..1 looping, for glows
  ChartPainter(this.lesson, this.step, this.t, this.pulse);

  late Rect _r;
  late double _dx, _lo, _hi;

  double _x(double i) => _r.left + (i + .5) * _dx;
  double _y(double p) => _r.bottom - (p - _lo) / (_hi - _lo) * _r.height;

  /// The plot area inside a canvas of [size].
  static Rect frame(Size size) =>
      Rect.fromLTWH(10, 14, size.width - 20, size.height - 28);

  static (double, double) _range(Lesson l) {
    final pad = (l.maxP - l.minP) * .18;
    return (l.minP - pad, l.maxP + pad);
  }

  /// The price under a vertical position [dy] (used by tap-the-chart drills).
  static double priceAt(Lesson l, Size size, double dy) {
    final r = frame(size);
    final (lo, hi) = _range(l);
    return lo + (r.bottom - dy) / r.height * (hi - lo);
  }

  /// The candle index under a horizontal position [dx] (fractional).
  static double indexAt(Lesson l, Size size, double dx) {
    final r = frame(size);
    return (dx - r.left) / (r.width / (l.candles.length + 3)) - .5;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _r = frame(size);
    final n = lesson.candles.length + 3;
    _dx = _r.width / n;
    final (lo, hi) = _range(lesson);
    _lo = lo;
    _hi = hi;

    _grid(canvas);

    final s = lesson.steps[step];
    final prevV = step == 0 ? 0 : lesson.steps[step - 1].visible;
    final k = Curves.easeOutCubic.transform((t / .55).clamp(0.0, 1.0));
    final reveal = prevV + (s.visible - prevV) * k;

    _candles(canvas, reveal);

    // Annotations carry across steps. An annotation with an id is replaced by the
    // latest step that declares the same id (crossfade while the new one animates in).
    final latest = <String, int>{};
    for (var i = 0; i <= step; i++) {
      for (final o in lesson.steps[i].overlays) {
        if (o.id.isNotEmpty) latest[o.id] = i;
      }
    }
    for (var i = 0; i <= step; i++) {
      for (final o in lesson.steps[i].overlays) {
        final newerStep = o.id.isEmpty ? i : latest[o.id]!;
        if (i < step) {
          if (o.temp) continue;
          if (newerStep < step && newerStep > i) continue; // replaced earlier
          var a = 1.0;
          if (newerStep == step && newerStep > i) {
            final n = lesson.steps[step].overlays.firstWhere(
              (e) => e.id == o.id,
            );
            final pn = ((t - n.start) / (n.end - n.start)).clamp(0.0, 1.0);
            a = 1 - Curves.easeOutCubic.transform(pn);
          }
          if (a > 0) _overlay(canvas, o, 1, fade: a);
        } else {
          if (newerStep != i)
            continue; // (cannot happen) duplicate id in same step
          final p = ((t - o.start) / (o.end - o.start)).clamp(0.0, 1.0);
          if (p > 0) _overlay(canvas, o, Curves.easeOutCubic.transform(p));
        }
      }
    }
  }

  void _grid(Canvas c) {
    final p = Paint()
      ..color = C.line.withOpacity(.45)
      ..strokeWidth = 1;
    for (var i = 1; i < 5; i++) {
      final y = _r.top + _r.height * i / 5;
      c.drawLine(Offset(_r.left, y), Offset(_r.right, y), p);
    }
  }

  void _candles(Canvas canvas, double reveal) {
    final bw = _dx * .56;
    for (var i = 0; i < lesson.candles.length; i++) {
      final f = (reveal - i).clamp(0.0, 1.0);
      if (f <= 0) break;
      final cd = lesson.candles[i];
      final col = cd.bull ? C.green : C.red;
      final cl = cd.o + (cd.c - cd.o) * f;
      final hi = math.max(cd.o, cl) + (cd.h - math.max(cd.o, cd.c)) * f;
      final lo = math.min(cd.o, cl) - (math.min(cd.o, cd.c) - cd.l) * f;
      final x = _x(i.toDouble());
      final wick = Paint()
        ..color = col
        ..strokeWidth = 1.4;
      canvas.drawLine(Offset(x, _y(hi)), Offset(x, _y(lo)), wick);
      final top = _y(math.max(cd.o, cl));
      final bot = _y(math.min(cd.o, cl));
      final rect = Rect.fromLTRB(
        x - bw / 2,
        top,
        x + bw / 2,
        math.max(bot, top + 1.5),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        Paint()..color = col,
      );
    }
  }

  void _overlay(Canvas c, Ann o, double p, {double fade = 1}) {
    switch (o.kind) {
      case OKind.zone:
        final gp = o.grow ? p : 1.0;
        final al = p * fade * o.dim;
        final x1 = _x(o.x1) - _dx * .5;
        final x2 = x1 + (_x(o.x2) + _dx * .5 - x1) * gp;
        final r = Rect.fromLTRB(x1, _y(o.y1), x2, _y(o.y2));
        if (o.glow) {
          c.drawRect(
            r.inflate(3),
            Paint()
              ..color = o.color.withOpacity(.42 * al * (.55 + .45 * pulse))
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
          );
        }
        c.drawRect(
          r,
          Paint()
            ..color = o.color.withOpacity(
              (.16 + (o.glow ? .08 * pulse : .02 * pulse)) * al,
            ),
        );
        c.drawRect(
          r,
          Paint()
            ..color = o.color.withOpacity(.85 * al)
            ..style = PaintingStyle.stroke
            ..strokeWidth = o.glow ? 2.2 : 1.2,
        );
        if (o.text.isNotEmpty && al > .35) {
          _text(
            c,
            o.text,
            Offset(x1 + 6, r.top + 4),
            mono(
              10,
              color: o.color.withOpacity(al.clamp(0.0, 1.0)),
              w: FontWeight.w700,
            ),
          );
        }
      case OKind.hline:
        final a = Offset(_x(o.x1), _y(o.y1));
        final b = Offset(a.dx + (_x(o.x2) - a.dx) * p, a.dy);
        final paint = Paint()
          ..color = o.color.withOpacity(fade)
          ..strokeWidth = 1.4;
        o.dashed ? _dash(c, a, b, paint) : c.drawLine(a, b, paint);
        if (o.text.isNotEmpty && p > .6) {
          _text(
            c,
            o.text,
            Offset(b.dx - 4, b.dy - 15),
            mono(10, color: o.color.withOpacity(fade), w: FontWeight.w700),
            right: true,
          );
        }
      case OKind.tag:
        final pos = Offset(_x(o.x1), _y(o.y1));
        _pill(c, o.text, pos, o.color, p * fade);
      case OKind.arrow:
        final a = Offset(_x(o.x1), _y(o.y1));
        final bFull = Offset(_x(o.x2), _y(o.y2));
        final b = Offset.lerp(a, bFull, p)!;
        final paint = Paint()
          ..color = o.color
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;
        c.drawLine(a, b, paint);
        if (p > .05) {
          final ang = math.atan2(b.dy - a.dy, b.dx - a.dx);
          final h1 = b - Offset(math.cos(ang - .5), math.sin(ang - .5)) * 9;
          final h2 = b - Offset(math.cos(ang + .5), math.sin(ang + .5)) * 9;
          c.drawLine(b, h1, paint);
          c.drawLine(b, h2, paint);
        }
      case OKind.ring:
        final pos = Offset(_x(o.x1), _y(o.y1));
        final rad = 10 + 14 * (1 - p) + 2 * pulse;
        c.drawCircle(
          pos,
          rad,
          Paint()
            ..color = o.color.withOpacity(.9 * p)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        c.drawCircle(pos, 3, Paint()..color = o.color.withOpacity(p));
      case OKind.candleHL:
        final cd = lesson.candles[o.x1.toInt()];
        final x = _x(o.x1);
        final r = Rect.fromLTRB(
          x - _dx * .48,
          _y(cd.h) - 5,
          x + _dx * .48,
          _y(cd.l) + 5,
        );
        final rr = RRect.fromRectAndRadius(r, const Radius.circular(4));
        c.drawRRect(
          rr,
          Paint()
            ..color = o.color.withOpacity(.22 * p)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
        c.drawRRect(
          rr,
          Paint()
            ..color = o.color.withOpacity(p)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      case OKind.path:
        if (o.pts.length < 2) return;
        final pts = o.pts.map((e) => Offset(_x(e.dx), _y(e.dy))).toList();
        final lens = <double>[];
        var total = 0.0;
        for (var i = 1; i < pts.length; i++) {
          final d = (pts[i] - pts[i - 1]).distance;
          lens.add(d);
          total += d;
        }
        var left = total * p;
        final path = Path()..moveTo(pts[0].dx, pts[0].dy);
        for (var i = 1; i < pts.length; i++) {
          if (left <= 0) break;
          final seg = lens[i - 1];
          if (left >= seg) {
            path.lineTo(pts[i].dx, pts[i].dy);
            left -= seg;
          } else {
            final e = Offset.lerp(pts[i - 1], pts[i], left / seg)!;
            path.lineTo(e.dx, e.dy);
            left = 0;
          }
        }
        c.drawPath(
          path,
          Paint()
            ..color = o.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  void _dash(Canvas c, Offset a, Offset b, Paint p) {
    final len = (b - a).distance;
    if (len <= 0) return;
    final dir = (b - a) / len;
    for (var d = 0.0; d < len; d += 10) {
      c.drawLine(a + dir * d, a + dir * math.min(d + 5, len), p);
    }
  }

  void _text(
    Canvas c,
    String s,
    Offset at,
    TextStyle st, {
    bool right = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: st),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, right ? Offset(at.dx - tp.width, at.dy) : at);
  }

  void _pill(Canvas c, String s, Offset pos, Color col, double p) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: mono(11, color: Colors.black, w: FontWeight.w800),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = tp.width + 16, h = tp.height + 8;
    final cy = pos.dy - 6 * p;
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(pos.dx, cy),
        width: w * (.6 + .4 * p),
        height: h * (.6 + .4 * p),
      ),
      Radius.circular(h),
    );
    c.drawRRect(
      r.inflate(3),
      Paint()
        ..color = col.withOpacity(.35 * p)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    c.drawRRect(r, Paint()..color = col.withOpacity(p));
    if (p > .55) tp.paint(c, Offset(pos.dx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(ChartPainter o) =>
      o.t != t || o.step != step || o.pulse != pulse || o.lesson != lesson;
}
