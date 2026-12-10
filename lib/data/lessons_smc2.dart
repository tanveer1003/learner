import 'dart:math' as math;

import '../core/theme.dart';
import 'models.dart';

// SMC, advanced lessons (smc-breaker .. smc-mtf). Teaching text: assets/teaching/smc_advanced.json.

double _hi(List<Candle> cs, int a, int b) =>
    [for (var i = a; i <= b; i++) cs[i].h].reduce(math.max);
double _lo(List<Candle> cs, int a, int b) =>
    [for (var i = a; i <= b; i++) cs[i].l].reduce(math.min);
int _argHi(List<Candle> cs, int a, int b) {
  var k = a;
  for (var i = a; i <= b; i++) {
    if (cs[i].h > cs[k].h) k = i;
  }
  return k;
}

int _argLo(List<Candle> cs, int a, int b) {
  var k = a;
  for (var i = a; i <= b; i++) {
    if (cs[i].l < cs[k].l) k = i;
  }
  return k;
}

int _firstClose(List<Candle> cs, int a, int b, bool Function(double) ok) {
  for (var i = a; i <= b; i++) {
    if (ok(cs[i].c)) return i;
  }
  return b;
}

double _d(int i) => i.toDouble();

// ───────────────────────── A1 · Breaker block ─────────────────────────
Lesson smcBreaker() {
  final b = buildLegs(60, [
    [50, 4], // 0..3 low (L)
    [58, 3], // 4..6 rally: candle 6 = last up candle = bearish OB
    [46, 4], // 7..10 lower low sweeps L
  ], amp: .9);
  final cs = <Candle>[...b.candles];
  final obI = b.ends[1];
  final top = cs[obI].h, bot = cs[obI].o;
  final lI = _argLo(cs, 0, 5), l = cs[lI].l;
  final llI = _argLo(cs, 7, 10), ll = cs[llI].l;
  cs.addAll(buildLegs(cs.last.c, [[top + 6, 3]], amp: .9).candles); // 11..13 displacement
  final kI = _firstClose(cs, 11, 13, (c) => c > top);
  cs.addAll(buildLegs(cs.last.c, [
    [(top + bot) / 2, 3], // 14..16 back into the breaker
    [top + 14, 5], // 17..21
  ], amp: .8).candles);
  final rI = _argLo(cs, 14, 17);
  return Lesson(
    id: 'smc-breaker',
    title: 'Breaker Blocks',
    hook: 'An order block that fails does not disappear. It flips sides and becomes a breaker.',
    emoji: 'A1',
    accent: C.cyan,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The bearish OB',
        sub: 'Last up candle',
        caption: 'Price makes a low, rallies, and drops. The last up candle before the drop is a bearish order block.',
        visible: 11,
        overlays: [
          Ann.tag(_d(lI), l - 4, 'L', C.amber, start: .1, end: .3),
          Ann.zone(_d(obI), 23, top, bot, C.red, text: 'BEARISH OB', id: 'bk', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Sell-side swept',
        sub: 'Lower low',
        caption: 'The drop makes a lower low under L and takes the sell-side liquidity there.',
        visible: 11,
        overlays: [
          Ann.hline(_d(lI), 12, l, C.amber, text: 'sell-side', start: .1, end: .4),
          Ann.ring(_d(llI), ll, C.red, start: .4, end: .6),
          Ann.tag(_d(llI), ll - 4, 'SWEPT', C.red, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The OB fails',
        sub: 'Displacement through it',
        caption: 'A strong rally closes above the bearish OB. The sellers inside it are beaten: the order block has failed.',
        visible: 14,
        overlays: [
          Ann.candleHL(_d(kI), C.green, start: .3, end: .55),
          Ann.tag(_d(kI), top + 8, 'OB FAILED', C.green, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The breaker',
        sub: 'Bearish becomes bullish',
        caption: 'The failed bearish OB flips into a bullish breaker block. Trapped sellers want out there, buyers defend it.',
        visible: 14,
        overlays: [
          Ann.zone(_d(obI), 23, top, bot, C.green, text: 'BULLISH BREAKER', id: 'bk', glow: true, grow: false, start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'The entry',
        sub: 'Retest of the breaker',
        caption: 'Price returns into the breaker and holds. Buy here, stop below the lower low.',
        visible: 17,
        overlays: [
          Ann.ring(_d(rI), cs[rI].l, C.green, start: .3, end: .5),
          Ann.hline(_d(llI), 23, ll - 1, C.amber, text: 'stop', start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'Continuation',
        sub: 'New highs',
        caption: 'The breaker holds and price expands. A sweep, then a failed OB, then the retest: one of the cleanest SMC setups.',
        visible: 22,
        overlays: [Ann.arrow(_d(rI) + 1, top + 1, 21, top + 12, C.green, start: .2, end: .7)],
        checks: const [
          CheckItem('Liquidity swept first', CheckState.pass),
          CheckItem('OB closed through', CheckState.pass),
          CheckItem('Retest holds', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A breaker is an order block that price closed through with displacement.',
      'Best breakers come after a sweep of liquidity (a lower low or higher high).',
      'A failed bearish OB becomes bullish support; a failed bullish OB becomes resistance.',
      'Enter on the retest; stop beyond the swept extreme.',
    ],
    quiz: const QuizQ(
      'A bearish order block gets closed through by a strong bullish move. What is it now?',
      ['Still a bearish OB', 'A bullish breaker block', 'A fair value gap', 'Nothing: ignore it'],
      1,
      'A failed order block flips its role. The old bearish OB becomes a bullish breaker that price often retests.',
    ),
  );
}

// ───────────────────────── A2 · Inverse FVG ─────────────────────────
Lesson smcInverseFvg() {
  final cs = <Candle>[...buildLegs(45, [[50, 3]], amp: .8).candles]; // 0..2
  cs.add(const Candle(50, 51, 49.4, 50.8)); // 3 candle 1
  cs.add(const Candle(50.8, 58.6, 50.6, 58.2)); // 4 candle 2
  cs.add(const Candle(58.2, 60, 57, 59.4)); // 5 candle 3
  const gb = 51.0, gt = 57.0;
  cs.addAll(buildLegs(59.4, [
    [62, 3], // 6..8
    [46, 4], // 9..12 closes through the gap
    [54, 3], // 13..15 retest from below
  ], amp: .8).candles);
  final kI = _firstClose(cs, 9, 12, (c) => c < gb - 1.5);
  final rjI = cs.length;
  cs.add(const Candle(54, 55.6, 51.6, 52)); // 16 rejection inside the iFVG
  cs.addAll(buildLegs(52, [[38, 5]], amp: .9).candles); // 17..21
  return Lesson(
    id: 'smc-ifvg',
    title: 'Inverse Fair Value Gaps',
    hook: 'A gap that gets closed through flips sides: support becomes resistance.',
    emoji: 'A2',
    accent: C.cyan,
    candles: cs,
    steps: [
      LessonStep(
        title: 'A bullish FVG',
        sub: 'Should be support',
        caption: 'A strong up candle leaves a bullish fair value gap between candle 1 and candle 3. Normally it is support.',
        visible: 6,
        overlays: [
          Ann.zone(3, 24, gt, gb, C.green, text: 'BULLISH FVG', id: 'g', start: .3, end: .7),
        ],
      ),
      const LessonStep(
        title: 'Back to the gap',
        sub: 'Will it hold?',
        caption: 'Price runs higher, then falls back to the gap. A healthy FVG should hold and push price up.',
        visible: 10,
      ),
      LessonStep(
        title: 'Closed through',
        sub: 'Body below the gap',
        caption: 'Instead, a candle body closes below the whole gap. The buyers in it failed.',
        visible: 13,
        overlays: [
          Ann.candleHL(_d(kI), C.red, start: .3, end: .55),
          Ann.tag(_d(kI) + 1, gb - 6, 'CLOSED THROUGH', C.red, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'Inverse FVG',
        sub: 'Support flips to resistance',
        caption: 'The failed bullish gap is now an inverse FVG (iFVG): resistance from below.',
        visible: 13,
        overlays: [
          Ann.zone(3, 24, gt, gb, C.red, text: 'INVERSE FVG', id: 'g', glow: true, grow: false, start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'Sell the retest',
        sub: 'Rejected from below',
        caption: 'Price rallies into the iFVG and gets rejected. Sell, stop above the gap.',
        visible: 17,
        overlays: [
          Ann.ring(_d(rjI), 55.6, C.red, start: .3, end: .5),
          Ann.hline(_d(rjI) - 3, 24, gt + 1.2, C.amber, text: 'stop', start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'Continuation',
        sub: 'Lower lows',
        caption: 'The inverse FVG holds as resistance and price drops to new lows.',
        visible: 22,
        overlays: [Ann.arrow(_d(rjI) + 1, 50, 21, 40, C.red, start: .2, end: .7)],
      ),
    ],
    keyPoints: const [
      'An FVG that holds is support (bullish) or resistance (bearish).',
      'An FVG that a candle BODY closes through has failed.',
      'A failed FVG flips: an inverse FVG, retested from the other side.',
      'Wicks through a gap do not invert it; body closes do.',
    ],
    quiz: const QuizQ(
      'A candle body closes below a bullish FVG. Then price rallies back into the gap. What do you expect?',
      ['Strong support: buy', 'Resistance: the gap is now an inverse FVG', 'The gap no longer matters', 'A new bullish FVG'],
      1,
      'Once a body closes through, the gap has failed and flips role. It now acts as resistance from below.',
    ),
  );
}

// ───────────────────────── A3 · OTE ─────────────────────────
Lesson smcOte() {
  final b = buildLegs(50, [
    [54, 3], // 0..2 old high
    [46, 3], // 3..5 swing low
    [70, 5], // 6..10 impulse breaks the old high
  ], amp: .8);
  final cs = <Candle>[...b.candles];
  final phI = _argHi(cs, 0, 3), ph = cs[phI].h;
  final lI = _argLo(cs, 3, 6), l = cs[lI].l;
  final hI = _argHi(cs, 6, 10), h = cs[hI].h;
  final rg = h - l;
  double fib(double r) => h - r * rg;
  final bosI = _firstClose(cs, 6, 10, (c) => c > ph);
  cs.addAll(buildLegs(cs.last.c, [[fib(.705) + .45, 4]], amp: .8).candles); // 11..14
  final eI = _argLo(cs, 11, 14);
  cs.addAll(buildLegs(cs.last.c, [[h + .3 * rg, 7]], amp: .9).candles); // 15..21
  return Lesson(
    id: 'smc-ote',
    title: 'Optimal Trade Entry (OTE)',
    hook: 'Do not chase. Let price pull back into the 62 to 79 percent zone, then strike.',
    emoji: 'A3',
    accent: C.cyan,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The impulse',
        sub: 'BOS',
        caption: 'A strong impulse leg breaks the old high: a break of structure. Now we want to buy, but not at the top.',
        visible: 11,
        overlays: [
          Ann.hline(_d(phI), 13, ph, C.faint, text: 'old high', start: .1, end: .35),
          Ann.tag(_d(bosI) - 2.5, ph + 3, 'BOS', C.green, start: .4, end: .6),
        ],
      ),
      LessonStep(
        title: 'Anchor the fib',
        sub: 'Low to high',
        caption: 'Draw a Fibonacci from the swing low (1) to the swing high (0) of the impulse leg.',
        visible: 11,
        overlays: [
          Ann.hline(_d(lI), 23, l, C.dim, text: '1  (low)', start: .1, end: .4),
          Ann.hline(_d(hI), 23, h, C.dim, text: '0  (high)', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Discount',
        sub: 'Below 50%',
        caption: 'The 50 percent line splits the leg. Buy only below it, in discount, never in premium.',
        visible: 11,
        overlays: [
          Ann.hline(_d(lI), 23, fib(.5), C.amber, text: '50%', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'The OTE zone',
        sub: '62% to 79%',
        caption: 'The optimal trade entry is the 62 to 79 percent retracement, with 70.5 percent as the sweet spot.',
        visible: 11,
        overlays: [
          Ann.zone(_d(hI), 23, fib(.62), fib(.79), C.green, text: 'OTE 62-79%', id: 'ote', start: .2, end: .6),
          Ann.hline(_d(hI), 23, fib(.705), C.green, text: '70.5%', start: .5, end: .8),
        ],
      ),
      LessonStep(
        title: 'The entry',
        sub: 'Into the zone',
        caption: 'Price pulls back into the OTE zone and holds. Buy, stop below the swing low.',
        visible: 15,
        overlays: [
          Ann.zone(_d(hI), 23, fib(.62), fib(.79), C.green, text: 'OTE 62-79%', id: 'ote', glow: true, grow: false, start: .1, end: .3),
          Ann.ring(_d(eI), cs[eI].l, C.green, start: .35, end: .55),
          Ann.hline(_d(lI), 23, l - 1, C.red, text: 'stop', start: .55, end: .8),
        ],
      ),
      LessonStep(
        title: 'The targets',
        sub: 'High, then extension',
        caption: 'Target 1 is the old high (0). Target 2 is the minus 27 percent extension above it.',
        visible: 22,
        overlays: [
          Ann.hline(_d(hI), 23, h + .27 * rg, C.green, text: '-27% target', start: .1, end: .4),
          Ann.arrow(_d(eI) + 1, fib(.6), 21, h + .25 * rg, C.green, start: .3, end: .8),
        ],
      ),
    ],
    keyPoints: const [
      'Only after a displacement leg with a BOS.',
      'Fib from swing low to swing high (buys); high to low for sells.',
      'OTE = 62% to 79% retracement; 70.5% is the sweet spot. Always in discount.',
      'Best when the OTE overlaps an OB or FVG. Stop beyond the swing; targets: 0, then -27%.',
    ],
    quiz: const QuizQ(
      'After a bullish BOS, where is the OTE buy zone?',
      ['0% to 38% retracement', '50% exactly', '62% to 79% retracement', 'Above the high'],
      2,
      'The optimal trade entry is a deep pullback into discount: 62 to 79 percent of the impulse leg.',
    ),
  );
}

// ───────────────────────── A4 · Power of 3 (AMD) ─────────────────────────
Lesson smcPo3() {
  final cs = <Candle>[
    ...buildLegs(50, [
      [53, 2], [48.5, 2], [52.8, 2], [48.8, 2], [52.5, 2], [49.6, 2], // 0..11 accumulation
    ], amp: .5).candles,
  ];
  final rh = _hi(cs, 0, 11), rl = _lo(cs, 0, 11);
  final mI = cs.length;
  cs.add(Candle(49.6, 49.9, rl - 3.6, rl - 1.6)); // 12 Judas swing
  cs.add(Candle(rl - 1.6, rl + 3.4, rl - 2, rl + 3)); // 13
  final dI = cs.length;
  cs.add(Candle(rl + 3, rh + 1.6, rl + 2.7, rh + 1.2)); // 14 displacement above the range
  cs.addAll(buildLegs(rh + 1.2, [
    [rh + .4, 2], // 15..16
    [rh + 16, 6], // 17..22
  ], amp: .8).candles);
  return Lesson(
    id: 'smc-po3',
    title: 'Power of 3: AMD',
    hook: 'Accumulation, manipulation, distribution. The fake move comes before the real one.',
    emoji: 'A4',
    accent: C.cyan,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Accumulation',
        sub: 'The quiet range',
        caption: 'The session opens and price goes sideways in a tight range. Orders are being built up.',
        visible: 12,
        overlays: [
          Ann.hline(0, 24, 50, C.dim, text: 'open', start: .1, end: .3),
          Ann.zone(0, 12, rh, rl, C.cyan, text: 'ACCUMULATION', start: .3, end: .7),
        ],
      ),
      LessonStep(
        title: 'Liquidity both sides',
        sub: 'Stops above and below',
        caption: 'Stops collect above the range (buy-side) and below it (sell-side). One side will be raided first.',
        visible: 12,
        overlays: [
          Ann.tag(6, rh + 4, 'BSL', C.amber, start: .2, end: .4),
          Ann.tag(6, rl - 4, 'SSL', C.amber, start: .4, end: .6),
        ],
      ),
      LessonStep(
        title: 'Manipulation',
        sub: 'The Judas swing',
        caption: 'Price breaks below the range: the Judas swing. It takes the sell-side stops and traps breakout sellers.',
        visible: 13,
        overlays: [
          Ann.ring(_d(mI), rl - 3.6, C.red, start: .3, end: .5),
          Ann.tag(_d(mI), rl - 8, 'JUDAS SWING', C.red, start: .45, end: .7),
        ],
      ),
      LessonStep(
        title: 'The shift',
        sub: 'Displacement',
        caption: 'Price snaps back and a strong candle closes above the range. The fake move is over.',
        visible: 15,
        overlays: [
          Ann.candleHL(_d(dI), C.green, start: .3, end: .55),
          Ann.tag(_d(dI), rh + 6, 'DISPLACEMENT', C.green, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'Distribution',
        sub: 'The real move',
        caption: 'Now the real move: price expands far above the range. This is distribution, the trend of the day.',
        visible: 23,
        overlays: [Ann.arrow(16, rh + 2, 22, rh + 14, C.green, start: .2, end: .7)],
      ),
      const LessonStep(
        title: 'The daily candle',
        sub: 'Open, low, high, close',
        caption: 'On a bullish day: open, drop below the open (manipulation), then close near the high. Buy below the open, not above it.',
        visible: 23,
        checks: [
          CheckItem('A: range after the open', CheckState.pass),
          CheckItem('M: fake move against the trend', CheckState.pass),
          CheckItem('D: expansion with the trend', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Power of 3: Accumulation, Manipulation, Distribution.',
      'The manipulation (Judas swing) runs liquidity against the real direction.',
      'On a bullish day, the low usually forms below the open; buy under the open.',
      'Confirmation: displacement back through the range after the sweep.',
    ],
    quiz: const QuizQ(
      'On a bullish Power of 3 day, where do you want to buy?',
      ['Above the opening price, on the breakout', 'Below the opening price, after the manipulation', 'At the high of the day', 'Never on the same day'],
      1,
      'The manipulation leg drops below the open to take sell-side liquidity. Buying there puts you in before distribution.',
    ),
  );
}

// ───────────────────────── A5 · Top-down entry ─────────────────────────
Lesson smcMtf() {
  final b = buildLegs(72, [
    [64, 3], // 0..2
    [68, 2], // 3..4
    [60, 3], // 5..7
    [63.5, 2], // 8..9
    [54, 3], // 10..12 into the HTF zone
    [56.5, 2], // 13..14 last lower high
    [49, 2], // 15..16 sweep
  ], amp: .7);
  final cs = <Candle>[...b.candles];
  const zt = 56.0, zb = 47.0;
  final lhI = _argHi(cs, 13, 14), lh = cs[lhI].h;
  final obI = b.ends[6];
  final obT = cs[obI].o, obB = cs[obI].l;
  cs.addAll(buildLegs(cs.last.c, [[lh + 3, 3]], amp: .7).candles); // 17..19
  final kI = _firstClose(cs, 17, 19, (c) => c > lh);
  cs.addAll(buildLegs(cs.last.c, [
    [(obT + obB) / 2 + .6, 3], // 20..22 back into the LTF OB
    [72, 6], // 23..28
  ], amp: .7).candles);
  final eI = _argLo(cs, 20, 23);
  return Lesson(
    id: 'smc-mtf',
    title: 'Top-Down Entry: HTF POI, LTF CHoCH',
    hook: 'The higher timeframe says where. The lower timeframe says when.',
    emoji: 'A5',
    accent: C.cyan,
    candles: cs,
    steps: [
      LessonStep(
        title: 'HTF point of interest',
        sub: '4-hour demand',
        caption: 'On the 4-hour chart there is a demand zone (an OB). We zoom into the 15-minute chart as price falls toward it.',
        visible: 10,
        overlays: [
          Ann.zone(0, 30, zt, zb, C.green, text: 'HTF DEMAND (4H)', start: .2, end: .6),
        ],
      ),
      LessonStep(
        title: 'LTF still bearish',
        sub: 'Do not buy yet',
        caption: 'On the 15-minute chart, price is still making lower highs and lower lows. Touching the zone is not a reason to buy.',
        visible: 15,
        overlays: [
          Ann.tag(_d(lhI), lh + 4, 'LH', C.red, start: .3, end: .5),
          Ann.tag(9, 50, 'STILL BEARISH', C.red, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The sweep',
        sub: 'Inside the zone',
        caption: 'Inside the zone, price takes the last low. Sell-side liquidity is grabbed right where the big buyers are.',
        visible: 17,
        overlays: [
          Ann.ring(_d(obI), obB, C.amber, start: .3, end: .5),
          Ann.tag(_d(obI), obB - 4, 'SWEPT', C.amber, start: .45, end: .7),
        ],
      ),
      LessonStep(
        title: 'LTF CHoCH',
        sub: 'Permission to buy',
        caption: 'A candle closes above the last lower high. The 15-minute trend has changed character, inside the 4-hour zone.',
        visible: 20,
        overlays: [
          Ann.hline(_d(lhI), 30, lh, C.amber, text: 'last lower high', start: .1, end: .35),
          Ann.candleHL(_d(kI), C.green, start: .4, end: .6),
          Ann.tag(_d(kI), lh + 6, 'CHoCH', C.green, start: .55, end: .8),
        ],
      ),
      LessonStep(
        title: 'The entry',
        sub: 'LTF order block',
        caption: 'Buy the pullback into the 15-minute order block that caused the CHoCH. Stop below the sweep low: tiny.',
        visible: 23,
        overlays: [
          Ann.zone(_d(obI), 30, obT, obB, C.cyan, text: 'LTF OB', start: .1, end: .4),
          Ann.ring(_d(eI), cs[eI].l, C.green, start: .4, end: .6),
          Ann.hline(_d(obI), 30, obB - 1, C.red, text: 'stop', start: .6, end: .85),
        ],
      ),
      LessonStep(
        title: 'The reward',
        sub: 'Small risk, big target',
        caption: 'The target is the next higher-timeframe high. A 15-minute stop with a 4-hour target gives a large reward to risk.',
        visible: 29,
        overlays: [Ann.arrow(_d(eI) + 1, obT + 2, 28, 70, C.green, start: .2, end: .7)],
        checks: const [
          CheckItem('HTF POI reached', CheckState.pass),
          CheckItem('Liquidity swept', CheckState.pass),
          CheckItem('LTF CHoCH', CheckState.pass),
          CheckItem('Entry on LTF OB', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'HTF (4H or daily): bias and the point of interest (OB, FVG, breaker).',
      'LTF (15m or 5m): wait for a sweep and a CHoCH inside the HTF POI.',
      'Enter on the LTF OB or FVG that created the CHoCH; stop below the LTF sweep.',
      'LTF stop + HTF target = big reward to risk.',
    ],
    quiz: const QuizQ(
      'Price reaches a 4-hour demand zone, but the 15-minute chart is still making lower lows. What do you do?',
      ['Buy now: the zone is there', 'Wait for a 15-minute CHoCH inside the zone', 'Sell: the trend is down', 'Move to the daily chart'],
      1,
      'The zone says where; the lower-timeframe CHoCH says when. Without it, the zone can simply break.',
    ),
  );
}
