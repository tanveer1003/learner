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

  test('liquidity lessons have unique ids and valid candles', () {
    final liq = catalog.firstWhere((c) => c.id == 'smc-liq');
    expect(liq.lessons.length, 6);
    final ids = catalog.expand((c) => c.lessons.map((l) => l.id)).toList();
    expect(ids.toSet().length, ids.length);
    for (final l in liq.lessons) {
      for (final s in l.steps) {
        expect(s.visible, lessThanOrEqualTo(l.candles.length));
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
}
