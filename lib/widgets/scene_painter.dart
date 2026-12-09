import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// Draws a diagram lesson (boxes, arrows, travelling packets) for step [step]
/// at progress [t] (0..1). Everything is derived from the steps so far, so
/// jumping to any step shows the right picture.
class ScenePainter extends CustomPainter {
  final Lesson lesson;
  final int step;
  final double t, pulse;
  ScenePainter(this.lesson, this.step, this.t, this.pulse);

  static double _e(double x) =>
      Curves.easeOutCubic.transform(x.clamp(0.0, 1.0));

  @override
  void paint(Canvas c, Size s) {
    final sc = lesson.scene;
    if (sc == null) return;
    final k = (s.width / 700).clamp(.8, 1.1);

    _grid(c, s);

    // ── state accumulated over steps 0..step ──
    final shownAt = <String, int>{};
    final goneAt = <String, int>{};
    final pos = <String, Offset>{
      for (final n in sc.nodes) n.id: Offset(n.x, n.y),
    };
    final prevPos = <String, Offset>{};
    final movedAt = <String, int>{};
    final vals = <String, String>{};
    final valAt = <String, int>{};
    final tint = <String, Color>{};
    final tintPrev = <String, Color>{};
    final tintAt = <String, int>{};
    final base = {for (final n in sc.nodes) n.id: n.color};
    for (var i = 0; i <= step && i < lesson.steps.length; i++) {
      final st = lesson.steps[i];
      for (final id in st.show) {
        shownAt[id] = i;
        goneAt.remove(id);
      }
      for (final id in st.gone) {
        goneAt[id] = i;
      }
      st.moves.forEach((id, o) {
        prevPos[id] = pos[id] ?? o;
        pos[id] = o;
        movedAt[id] = i;
      });
      st.vals.forEach((id, v) {
        vals[id] = v;
        valAt[id] = i;
      });
      st.tints.forEach((id, col) {
        tintPrev[id] = tint[id] ?? base[id] ?? col;
        tint[id] = col;
        tintAt[id] = i;
      });
    }
    final cur = lesson.steps[step.clamp(0, lesson.steps.length - 1).toInt()];

    double alphaOf(String id) {
      final sa = shownAt[id];
      if (sa == null) return 0;
      var a = sa == step ? _e((t - .04) / .25) : 1.0;
      final ga = goneAt[id];
      if (ga != null) a = ga == step ? 1 - _e(t / .3) : 0;
      return a;
    }

    Offset center(String id) {
      var p = pos[id] ?? const Offset(.5, .5);
      if (movedAt[id] == step) {
        p = Offset.lerp(prevPos[id], p, _e((t - .05) / .4)) ?? p;
      }
      return Offset(p.dx * s.width, p.dy * s.height);
    }

    final byId = {for (final n in sc.nodes) n.id: n};
    Size sizeOf(SNode n) {
      final w = math.max(n.w * s.width, 46 * k);
      final h = n.h > 0 ? n.h * s.height : (n.sub.isEmpty ? 40 : 54) * k;
      return Size(w, h);
    }

    // ── edges ──
    final keys = {for (final e in sc.edges) e.key};
    for (final e in sc.edges) {
      final a = byId[e.from], b = byId[e.to];
      if (a == null || b == null) continue;
      final ea = shownAt[e.key];
      if (ea == null) continue;
      final al = math.min(
        alphaOf(e.key),
        math.min(alphaOf(e.from), alphaOf(e.to)),
      );
      if (al <= 0) continue;
      final grow = ea == step ? _e((t - .1) / .35) : 1.0;
      final off = keys.contains('${e.to}>${e.from}') ? 7 * k : 0.0;
      final (p1, p2) = _edgeEnds(
        center(e.from),
        sizeOf(a),
        center(e.to),
        sizeOf(b),
        off,
      );
      final end = Offset.lerp(p1, p2, grow)!;
      final col = e.color.withOpacity(.85 * al);
      final paint = Paint()
        ..color = col
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      c.drawLine(p1, end, paint);
      if (grow > .92) _arrowHead(c, p1, p2, col, 8 * k);
      final label = vals[e.key] ?? e.label;
      if (label.isNotEmpty && grow > .5) {
        var mid = Offset.lerp(p1, p2, .5)!;
        final dv = p2 - p1;
        if (off > 0 && dv.distance > 1) {
          mid += Offset(-dv.dy, dv.dx) / dv.distance * off * 2.2;
        }
        _chip(c, label, mid, e.color.withOpacity(al), k, al);
      }
    }

    // ── nodes ──
    for (final n in sc.nodes) {
      final al = alphaOf(n.id);
      if (al <= 0) continue;
      final ctr = center(n.id);
      final sz = sizeOf(n);
      final rect = Rect.fromCenter(
        center: ctr,
        width: sz.width,
        height: sz.height,
      );
      var col = tint[n.id] ?? n.color;
      if (tintAt[n.id] == step) {
        col = Color.lerp(tintPrev[n.id] ?? n.color, col, _e(t / .3)) ?? col;
      }
      final r = switch (n.shape) {
        NShape.round => Radius.circular(sz.height / 2),
        NShape.db => Radius.circular(10 * k),
        NShape.box => Radius.circular(10 * k),
      };
      final rr = RRect.fromRectAndRadius(rect, r);
      final hot = cur.hot.contains(n.id);
      final changed = valAt[n.id] == step && t < .7;
      if (hot || changed) {
        final g = hot ? (.35 + .25 * pulse) : (.55 * (1 - t / .7));
        c.drawRRect(
          rr.inflate(2),
          Paint()
            ..color = col.withOpacity(g * al)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
      }
      c.drawRRect(rr, Paint()..color = C.panel.withOpacity(al));
      c.drawRRect(rr, Paint()..color = col.withOpacity(.14 * al));
      c.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = hot ? 2.4 : 1.4
          ..color = col.withOpacity((hot ? 1.0 : .8) * al),
      );
      if (n.shape == NShape.db) {
        c.drawLine(
          Offset(rect.left, rect.top + 9 * k),
          Offset(rect.right, rect.top + 9 * k),
          Paint()
            ..color = col.withOpacity(.5 * al)
            ..strokeWidth = 1,
        );
      }
      final label = vals[n.id] ?? n.label;
      final lblStyle = mono(
        12.5 * k,
        color: C.text.withOpacity(al),
        w: FontWeight.w800,
      );
      final shift = n.shape == NShape.db ? 4.0 * k : 0.0;
      if (n.sub.isEmpty) {
        _text(c, label, ctr + Offset(0, shift), lblStyle, sz.width - 8);
      } else {
        _text(
          c,
          label,
          ctr + Offset(0, -9 * k + shift),
          lblStyle,
          sz.width - 8,
        );
        _text(
          c,
          n.sub,
          ctr + Offset(0, 11 * k + shift),
          mono(9.5 * k, color: C.dim.withOpacity(al), w: FontWeight.w500),
          sz.width - 8,
        );
      }
    }

    // ── travelling packets ──
    for (final key in cur.flow) {
      final e = sc.edges.where((x) => x.key == key);
      if (e.isEmpty) continue;
      final ed = e.first;
      final a = byId[ed.from], b = byId[ed.to];
      if (a == null || b == null) continue;
      final p = ((t - .12) / .72);
      if (p <= 0) continue;
      final (p1, p2) = _edgeEnds(
        center(ed.from),
        sizeOf(a),
        center(ed.to),
        sizeOf(b),
        keys.contains('${ed.to}>${ed.from}') ? 7 * k : 0,
      );
      for (var j = 0; j < 3; j++) {
        final q = p - j * .1;
        if (q < 0 || q > 1) continue;
        final pt = Offset.lerp(p1, p2, _e(q))!;
        final fade = (1 - j * .35) * (q > .9 ? (1 - q) * 10 : 1);
        c.drawCircle(
          pt,
          9 * k,
          Paint()
            ..color = ed.color.withOpacity(.35 * fade)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
        c.drawCircle(
          pt,
          (5 - j) * k,
          Paint()..color = C.text.withOpacity(fade.clamp(0.0, 1.0)),
        );
      }
    }
  }

  void _grid(Canvas c, Size s) {
    final p = Paint()
      ..color = C.line.withOpacity(.35)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= s.width; x += 44) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (var y = 0.0; y <= s.height; y += 44) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  /// Start and end of an edge, trimmed to the node borders (and shifted sideways
  /// by [off] so two opposite arrows do not overlap).
  (Offset, Offset) _edgeEnds(Offset a, Size sa, Offset b, Size sb, double off) {
    final d = b - a;
    final len = d.distance;
    if (len < 1) return (a, b);
    final dir = d / len;
    final nrm = Offset(-dir.dy, dir.dx) * off;
    Offset trim(Offset from, Size sz, Offset dd) {
      final tx = dd.dx.abs() < 1e-6
          ? double.infinity
          : (sz.width / 2) / dd.dx.abs();
      final ty = dd.dy.abs() < 1e-6
          ? double.infinity
          : (sz.height / 2) / dd.dy.abs();
      return from + dd * (math.min(tx, ty) + 4);
    }

    final p1 = trim(a, sa, dir) + nrm;
    final p2 = trim(b, sb, -dir) + nrm;
    return (p1, p2);
  }

  void _arrowHead(Canvas c, Offset from, Offset to, Color col, double sz) {
    final d = to - from;
    if (d.distance < 1) return;
    final dir = d / d.distance;
    final n = Offset(-dir.dy, dir.dx);
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(
        (to - dir * sz + n * sz * .5).dx,
        (to - dir * sz + n * sz * .5).dy,
      )
      ..lineTo(
        (to - dir * sz - n * sz * .5).dx,
        (to - dir * sz - n * sz * .5).dy,
      )
      ..close();
    c.drawPath(path, Paint()..color = col);
  }

  void _chip(Canvas c, String text, Offset at, Color col, double k, double al) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: mono(9.5 * k, color: col, w: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: 150 * k);
    final r = Rect.fromCenter(
      center: at,
      width: tp.width + 12,
      height: tp.height + 8,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(8)),
      Paint()..color = C.bg.withOpacity(.92 * al),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(8)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = col.withOpacity(.45)
        ..strokeWidth = 1,
    );
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  }

  void _text(Canvas c, String s, Offset at, TextStyle st, double maxW) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: st),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: math.max(20, maxW));
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(ScenePainter o) =>
      o.t != t || o.pulse != pulse || o.step != step || o.lesson != lesson;
}
