import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:smc_academy/core/theme.dart';
import 'package:smc_academy/data/catalog.dart';
import 'package:smc_academy/data/trading_drills.dart';
import 'package:smc_academy/data/models.dart';

void main() {
  final r = math.Random(7);

  void validCandles(Lesson l) {
    for (final c in l.candles) {
      expect(c.h >= math.max(c.o, c.c) - 1e-9, isTrue);
      expect(c.l <= math.min(c.o, c.c) + 1e-9, isTrue);
    }
    expect(l.steps[0].visible, lessThan(l.steps[1].visible));
    expect(l.steps[1].visible, l.candles.length);
  }

  bool touched(List<Candle> cs, double y) => cs.any((c) => c.l <= y && c.h >= y);

  test('chart lessons have unique ids and valid candles', () {
    final smc = catalog.firstWhere((c) => c.id == 'smc');
    expect(smc.lessons.where((l) => l.id.startsWith('liq-')).length, 6);
    expect(catalog.any((c) => c.id == 'smc-liq'), isFalse);
    final ids = catalog.expand((c) => c.lessons.map((l) => l.id)).toList();
    expect(ids.toSet().length, ids.length);
    for (final c in catalog.where((c) => c.drills)) {
      for (final l in c.lessons) {
        expect(l.candles, isNotEmpty, reason: l.id);
        for (final k in l.candles) {
          expect(k.h >= math.max(k.o, k.c) - 1e-9 && k.l <= math.min(k.o, k.c) + 1e-9, isTrue, reason: l.id);
        }
        for (final s in l.steps) {
          expect(s.visible, lessThanOrEqualTo(l.candles.length), reason: l.id);
        }
        expect(l.quiz.answer, lessThan(l.quiz.options.length), reason: l.id);
      }
    }
    // every lesson in a drill course has practice drills
    for (final c in catalog.where((c) => c.drills)) {
      for (final l in c.lessons) {
        expect(lessonDrills.containsKey(l.id), isTrue, reason: l.id);
      }
    }
  });

  test('spot drills: the band sits at the equal highs or lows', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.spot, r);
      validCandles(d.chart);
      final q = d.chart.candles.take(d.chart.steps[0].visible);
      final maxH = q.map((c) => c.h).reduce(math.max);
      final minL = q.map((c) => c.l).reduce(math.min);
      final atHigh = d.bandLo < maxH && maxH < d.bandHi;
      final atLow = d.bandLo < minL && minL < d.bandHi;
      expect(atHigh != atLow, isTrue);
      expect(d.prompt.contains(atHigh ? 'BUY-SIDE' : 'SELL-SIDE'), isTrue);
    }
  });

  test('sweep drills: the close decides sweep vs breakout', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.sweep, r);
      validCandles(d.chart);
      final level = d.chart.steps[0].overlays.first.y1;
      final p = d.chart.candles[d.chart.steps[0].visible - 1];
      final before = d.chart.candles[d.chart.steps[0].visible - 2];
      final inside = (p.c - level).sign == (before.c - level).sign;
      final pierced = p.l < level && p.h > level;
      expect(pierced, isTrue);
      expect(d.answer, inside ? 0 : 1);
    }
  });

  test('stop drills: only the right stop survives the retest', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.stop, r);
      validCandles(d.chart);
      final after = d.chart.candles.skip(d.chart.steps[0].visible).toList();
      final lines = d.chart.steps[1].overlays.where((a) => a.id.startsWith('stop')).toList();
      expect(lines.length, 3);
      for (final a in lines) {
        final safe = a.id == 'stop2';
        expect(touched(after, a.y1), !safe, reason: 'drill $i ${a.id}');
      }
      final safeLabel = lines.firstWhere((a) => a.id == 'stop2').text;
      expect(d.options[d.answer], 'Stop at $safeLabel');
    }
  });

  test('target drills: price reaches the old swing', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.target, r);
      validCandles(d.chart);
      expect(d.options[d.answer], contains('old swing'));
      final swing = d.chart.steps[1].overlays.first.y1;
      final after = d.chart.candles.skip(d.chart.steps[0].visible).toList();
      expect(touched(after, swing), isTrue);
    }
  });

  test('structure drills: BOS beyond the last high, CHoCH beyond the last HL', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.structure, r);
      validCandles(d.chart);
      final q = d.chart.steps[0].overlays;
      final hh = q.firstWhere((a) => a.id == 'hh').y1, hl = q.firstWhere((a) => a.id == 'hl').y1;
      final c = d.chart.candles[d.chart.steps[0].visible - 1].c;
      final bos = (c - hh).sign != (hl - hh).sign;
      final choch = (c - hl).sign != (hh - hl).sign;
      expect(bos != choch, isTrue);
      expect(d.answer, bos ? 0 : 1);
    }
  });

  test('order block drills: tapping the OB candle is right, far away is wrong', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.orderBlock, r);
      validCandles(d.chart);
      final obI = d.chart.steps[1].overlays.firstWhere((a) => a.kind == OKind.candleHL).x1.toInt();
      final ob = d.chart.candles[obI], next = d.chart.candles[obI + 1];
      expect(ob.bull != next.bull, isTrue, reason: 'OB is the last opposite candle');
      expect(d.hit((ob.h + ob.l) / 2, obI.toDouble()), isTrue);
      expect(d.hit((ob.h + ob.l) / 2, obI + 6.0), isFalse);
    }
  });

  test('FVG drills: a real gap between candle 1 and candle 3', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.fvg, r);
      validCandles(d.chart);
      final hl = d.chart.steps[1].overlays.where((a) => a.kind == OKind.candleHL).toList();
      final c1 = d.chart.candles[hl[0].x1.toInt()], c3 = d.chart.candles[hl[1].x1.toInt()];
      final up = c1.h < c3.l, down = c1.l > c3.h;
      expect(up || down, isTrue);
      final mid = up ? (c1.h + c3.l) / 2 : (c1.l + c3.h) / 2;
      expect(d.hit(mid, hl[0].x1 + 1), isTrue);
    }
  });

  test('premium drills: answer matches the side of the 50% level', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.premium, r);
      validCandles(d.chart);
      final a = d.chart.steps[1].overlays;
      final eq = a.firstWhere((o) => o.kind == OKind.hline).y1;
      final start = a.firstWhere((o) => o.kind == OKind.zone && o.color == C.green);
      final startSide = ((start.y1 + start.y2) / 2 - eq).sign;
      final p = d.chart.candles[d.chart.steps[0].visible - 1].c;
      expect(d.answer, (p - eq).sign == startSide ? 0 : 1);
    }
  });

  test('price action lessons are in the catalog', () {
    final pa = catalog.firstWhere((c) => c.id == 'pa');
    expect(pa.lessons.map((l) => l.id), [
      'pa-sr', 'pa-sr-liq', 'pa-breakout', 'pa-reversal',
      'pa-qm', 'pa-trap', 'pa-compression', 'pa-range', 'pa-3push',
      'pa-swing-pullback', 'pa-swing-breakout', 'pa-swing-flag',
      'pa-scalp-orb', 'pa-scalp-range', 'pa-scalp-momentum',
    ]);
    for (final id in ['candle', 'trap', 'psych']) {
      final c = catalog.firstWhere((c) => c.id == id);
      expect(c.drills, isTrue);
      expect(c.lessons.length, greaterThanOrEqualTo(4), reason: id);
      expect(courseDrills.containsKey(id), isTrue, reason: id);
    }
  });

  test('candle drills: big bodies and rejections vs doji', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.candle, r);
      validCandles(d.chart);
      final k = d.chart.candles[d.chart.steps[0].visible - 1];
      final body = (k.c - k.o).abs(), range = k.h - k.l;
      if (d.answer == 2) {
        expect(body / range, lessThan(.1));
      } else {
        expect(d.answer == 0, k.c > k.o, reason: 'buyers = green close');
        expect(body / range > .5 || (math.min(k.o, k.c) - k.l) > 2 * body || (k.h - math.max(k.o, k.c)) > 2 * body, isTrue);
      }
    }
  });

  test('trap drills: the candle after the breakout decides', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.trap, r);
      validCandles(d.chart);
      final level = d.chart.steps[0].overlays.first.y1;
      final cs = d.chart.candles, n0 = d.chart.steps[0].visible;
      final brk = cs[n0 - 2], next = cs[n0 - 1];
      final side = (brk.c - level).sign;
      expect(side, isNot(0));
      final back = (next.c - level).sign != side;
      expect(d.answer, back ? 0 : 1);
    }
  });

  test('pullback drills: the flip zone is where price turns', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.pullback, r);
      validCandles(d.chart);
      expect(d.tap, isTrue);
      final after = d.chart.candles.skip(d.chart.steps[0].visible).toList();
      expect(after.any((c) => c.l <= d.bandHi && c.h >= d.bandLo), isTrue);
    }
  });

  test('fomo and plan drills: patience and the planned stop are always right', () {
    for (var i = 0; i < 300; i++) {
      final f = TradingDrills.make(DrillKind.fomo, r);
      validCandles(f.chart);
      expect(f.answer, 1);
      final p = TradingDrills.make(DrillKind.plan, r);
      validCandles(p.chart);
      expect(p.answer, 1);
      final stop = p.chart.steps[0].overlays[1].y1, entry = p.chart.steps[0].overlays[0].y1;
      final long = entry > stop;
      final q = p.chart.candles.take(p.chart.steps[0].visible);
      expect(q.every((c) => long ? c.l > stop : c.h < stop), isTrue, reason: 'not stopped in the question');
    }
  });

  test('S/R or liquidity drills: support holds, liquidity is run through', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.srLiq, r);
      validCandles(d.chart);
      final lvl = d.chart.steps[0].overlays.first.y1;
      final q = d.chart.candles.take(d.chart.steps[0].visible).toList();
      final after = d.chart.candles.skip(d.chart.steps[0].visible).toList();
      // which side of the level price lives on
      final side = (q.last.c - lvl).sign;
      final pierced = after.any((c) => side > 0 ? c.l < lvl - 2 : c.h > lvl + 2);
      final nearMiss = after.every((c) => side > 0 ? c.l > lvl - .3 : c.h < lvl + .3);
      expect(d.answer == 1 ? pierced : nearMiss, isTrue, reason: 'drill $i');
    }
  });

  test('breakout drills: the missing checkpoint is the one that failed', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.breakout, r);
      validCandles(d.chart);
      final lvl = d.chart.steps[0].overlays.first.y1;
      final bI = d.chart.steps[0].overlays[1].x1.toInt();
      final q = d.chart.candles;
      final side = (q[0].c - lvl).sign; // the range side
      bool beyond(double p) => (p - lvl).sign != side;
      final b = q[bI];
      final n0 = d.chart.steps[0].visible;
      final info = 'drill $i ans ${d.answer} lvl $lvl side $side o ${b.o} c ${b.c} last ${q[n0 - 1].c}';
      switch (d.answer) {
        case 0:
          expect(beyond(b.c), isFalse, reason: info);
        case 1:
          expect(beyond(b.c) && (b.c - b.o).abs() < 1.5 && (b.c - lvl).abs() < .5, isTrue, reason: info);
        case 2:
          expect(beyond(b.c) && !beyond(q[n0 - 1].c), isTrue, reason: info);
        default:
          expect(beyond(b.c) && beyond(q[n0 - 1].c) && (b.c - lvl).abs() > 2.5, isTrue, reason: info);
      }
    }
  });

  test('reversal drills: rejection and CHoCH decide the answer', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.reversal, r);
      validCandles(d.chart);
      final q0 = d.chart.steps[0].overlays;
      final zone = q0[0], hl = q0[1].y1;
      final cs = d.chart.candles, n0 = d.chart.steps[0].visible;
      final up = zone.y2 > hl; // zone above the swing = uptrend frame
      final far = up ? zone.y1 : zone.y2; // far edge of the zone
      final hlI = q0[1].x1.toInt();
      final recent = cs.sublist(hlI + 1, n0);
      final closedThrough = recent.any((c) => up ? c.c > far : c.c < far);
      final choch = recent.any((c) => up ? c.c < hl : c.c > hl);
      expect(d.answer, closedThrough ? 0 : (choch ? 2 : 1), reason: 'drill $i');
    }
  });

  test('range deviation drills: the close after the break decides', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.rangeDev, r);
      validCandles(d.chart);
      final q = d.chart.steps[0].overlays;
      final rh = q.firstWhere((a) => a.id == 'rh').y1, rl = q.firstWhere((a) => a.id == 'rl').y1;
      final cs = d.chart.candles, n0 = d.chart.steps[0].visible;
      final lo = math.min(rh, rl), hi = math.max(rh, rl);
      bool inside(double p) => p > lo && p < hi;
      expect(inside(cs[n0 - 2].c), isFalse, reason: 'drill $i: the break closes outside');
      expect(d.answer, inside(cs[n0 - 1].c) ? 0 : 1, reason: 'drill $i');
      final reached = cs.skip(n0).any((c) => c.l <= rh && c.h >= rh);
      if (d.answer == 0) expect(reached, isTrue, reason: 'drill $i reaches the other edge');
    }
  });

  test('OTE drills: the band is the 62-79% retracement and price reaches it', () {
    for (var i = 0; i < 300; i++) {
      final d = TradingDrills.make(DrillKind.ote, r);
      validCandles(d.chart);
      final zone = d.chart.steps[1].overlays.firstWhere((a) => a.kind == OKind.zone);
      expect((zone.y1 - d.bandHi).abs() < 1e-9 && (zone.y2 - d.bandLo).abs() < 1e-9, isTrue);
      final mid = (zone.y1 + zone.y2) / 2, n0 = d.chart.steps[0].visible.toDouble();
      expect(d.hit(mid, n0), isTrue);
      expect(d.hit(zone.y1 + 4, n0), isFalse);
      expect(d.hit(zone.y2 - 4, n0), isFalse);
      final after = d.chart.candles.skip(d.chart.steps[0].visible);
      expect(after.any((c) => c.l <= zone.y1 && c.h >= zone.y2), isTrue, reason: 'drill $i');
    }
  });
}
