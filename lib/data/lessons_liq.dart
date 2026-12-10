import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'models.dart';

// Liquidity course. Overlay positions are read from the built candles (not
// hard-coded), so rings and lines always sit on the real wicks.

double _hi(List<Candle> cs, int a, int b) {
  var m = -1e9;
  for (var i = a; i <= b; i++) {
    m = math.max(m, cs[i].h);
  }
  return m;
}

double _lo(List<Candle> cs, int a, int b) {
  var m = 1e9;
  for (var i = a; i <= b; i++) {
    m = math.min(m, cs[i].l);
  }
  return m;
}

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

// ───────────────────────── L1 · Buy-side & sell-side ─────────────────────────
Lesson liqPools() {
  final head = buildLegs(52, [
    [64, 5], // 0..4 swing high
    [50, 5], // 5..9 swing low
    [60, 4], // 10..13
    [54, 3], // 14..16
    [62.5, 4], // 17..20
  ], amp: 1.2);
  final cs = <Candle>[...head.candles];
  final aI = _argHi(cs, 0, 6);
  final a = cs[aI].h;
  final bI = _argLo(cs, 5, 12);
  final b = cs[bI].l;
  cs.add(Candle(62.5, a + 3, 61.8, 63.2)); // 21: runs the highs, closes back below
  cs.addAll(buildLegs(63.2, [
    [b - 3.5, 8], // 22..29 through the lows
    [b + 3, 3], // 30..32
  ], amp: 1.2).candles);
  final dI = _argLo(cs, 22, 29);
  final d = cs[dI].l;
  final ax = aI.toDouble(), bx = bI.toDouble(), dx = dI.toDouble();
  return Lesson(
    id: 'liq-pools',
    title: 'Buy-side & Sell-side Liquidity',
    hook: 'Every swing high and low hides a pool of stop orders.',
    emoji: 'L1',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Swing points',
        sub: 'Obvious highs and lows',
        caption: 'Mark the obvious swing high and swing low. Everyone else sees them too, and that is the point.',
        visible: 21,
        overlays: [
          Ann.ring(ax, a, C.amber, start: .4, end: .6),
          Ann.tag(ax, a + 5, 'SWING HIGH', C.amber, start: .5, end: .7),
          Ann.ring(bx, b, C.cyan, start: .6, end: .75),
          Ann.tag(bx, b - 5, 'SWING LOW', C.cyan, start: .7, end: .85),
        ],
      ),
      LessonStep(
        title: 'Buy-side liquidity',
        sub: 'BSL rests above highs',
        caption: 'Above the high sit the stop losses of sellers and the buy orders of breakout traders. That pool is buy-side liquidity (BSL).',
        visible: 21,
        overlays: [
          Ann.hline(ax, 25, a, C.amber, start: .1, end: .4),
          Ann.zone(ax, 25, a + 5, a + .3, C.amber,
              text: 'BUY-SIDE LIQUIDITY (BSL)', start: .3, end: .7),
          Ann.tag(15, a + 8, 'SELLERS\' STOPS', C.amber,
              start: .65, end: .85, temp: true),
        ],
      ),
      LessonStep(
        title: 'Sell-side liquidity',
        sub: 'SSL rests below lows',
        caption: 'Below the low sit the stop losses of buyers and the sell orders of breakdown traders. That pool is sell-side liquidity (SSL).',
        visible: 21,
        overlays: [
          Ann.hline(bx, 33, b, C.cyan, start: .1, end: .4),
          Ann.zone(bx, 33, b - .3, b - 5, C.cyan,
              text: 'SELL-SIDE LIQUIDITY (SSL)', start: .3, end: .7),
          Ann.tag(20, b - 8, 'BUYERS\' STOPS', C.cyan,
              start: .65, end: .85, temp: true),
        ],
      ),
      LessonStep(
        title: 'BSL taken',
        sub: 'Stops above get filled',
        caption: 'Price spikes above the high, fills those buy stops, and closes back below. Big sellers used those buy orders to fill their sells.',
        visible: 22,
        overlays: [
          Ann.arrow(18, a - 4, 21, a + 2, C.amber, start: .1, end: .45, temp: true),
          Ann.ring(21, a + 3, C.red, start: .45, end: .65),
          Ann.tag(23, a + 8, 'BSL TAKEN', C.red, start: .6, end: .85),
        ],
        checks: const [CheckItem('BSL taken', CheckState.pass)],
      ),
      LessonStep(
        title: 'SSL taken',
        sub: 'Then the other pool',
        caption: 'With the buy-side pool used up, price travels to the next pool: the sell-side liquidity below the old low.',
        visible: 30,
        overlays: [
          Ann.arrow(22, a - 2, dx - 1, d + 3, C.cyan, start: .2, end: .7),
          Ann.ring(dx, d, C.cyan, start: .6, end: .8),
          Ann.tag(dx, d - 5, 'SSL TAKEN', C.cyan, start: .7, end: .9),
        ],
        checks: const [
          CheckItem('BSL taken', CheckState.pass),
          CheckItem('SSL taken', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Draw on liquidity',
        sub: 'Pool to pool',
        caption: 'Price moves from one pool of liquidity to the next. Always ask: which pool is price drawn to now?',
        visible: 33,
        overlays: [
          Ann.path([
            Offset(bx, b),
            Offset(21, a + 3),
            Offset(dx, d),
          ], C.violet, start: .1, end: .8),
        ],
      ),
    ],
    keyPoints: const [
      'Buy-side liquidity (BSL) rests above highs: sellers\' stops and breakout buys.',
      'Sell-side liquidity (SSL) rests below lows: buyers\' stops and breakdown sells.',
      'Big players need these orders to fill large positions, so price is drawn to them.',
      'Price moves from one pool to the next. Ask which pool is the draw right now.',
    ],
    quiz: const QuizQ(
      'A trader is short with a stop just above a swing high. Which pool is that stop part of?',
      [
        'Sell-side liquidity',
        'Buy-side liquidity',
        'An order block',
        'A fair value gap',
      ],
      1,
      'A short trade\'s stop is a buy order. Buy orders resting above a high are buy-side liquidity.',
    ),
  );
}

// ───────────────────────── L2 · Sweep or breakout ─────────────────────────
Lesson liqSweepBreak() {
  final head = buildLegs(58, [
    [65, 4],
    [56, 4],
    [65.2, 4],
    [56.3, 4],
  ], amp: 1.1); // 0..15 a range
  final cs = <Candle>[...head.candles];
  final rh = _hi(cs, 0, 15);
  final rl = _lo(cs, 0, 15);
  cs.add(Candle(56.3, 58.6, rl - 3.5, 58.3)); // 16: wick below, close back inside
  cs.addAll(buildLegs(58.3, [
    [rh - 1.5, 4], // 17..20
    [rh - 4, 2], // 21..22
  ], amp: 1.0).candles);
  cs.add(Candle(rh - 4, rh + 4.6, rh - 4.4, rh + 4)); // 23: body closes above
  cs.addAll(buildLegs(rh + 4, [
    [rh + 1.4, 3], // 24..26 retest holds
    [rh + 11, 5], // 27..31
  ], amp: .9).candles);
  final tI = _argLo(cs, 24, 26);
  final t = cs[tI].l;
  return Lesson(
    id: 'liq-sweep-break',
    title: 'Sweep or Breakout?',
    hook: 'Same level, two outcomes. The candle close tells you which.',
    emoji: 'L2',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The range',
        sub: 'Liquidity on both sides',
        caption: 'Price is in a range. Stops sit above the range high and below the range low.',
        visible: 16,
        overlays: [
          Ann.hline(0, 33, rh, C.amber, text: 'range high', start: .2, end: .55),
          Ann.hline(0, 33, rl, C.cyan, text: 'range low', start: .35, end: .7),
        ],
      ),
      LessonStep(
        title: 'Wick below',
        sub: 'Stops get hit',
        caption: 'A candle drops below the range low and triggers the sell stops resting there.',
        visible: 17,
        overlays: [
          Ann.ring(16, rl - 3.5, C.red, start: .4, end: .65),
          Ann.tag(16, rl - 8, 'STOPS HIT', C.red, start: .55, end: .8, temp: true),
        ],
      ),
      LessonStep(
        title: 'Sweep confirmed',
        sub: 'Close back inside',
        caption: 'The candle closes back inside the range. Only the wick got through. That is a sweep, and price reverses.',
        visible: 21,
        overlays: [
          Ann.candleHL(16, C.amber, start: .05, end: .3),
          Ann.tag(16, rl - 8, 'SWEEP', C.amber, start: .25, end: .5),
          Ann.arrow(17, rl + 1, 20, rh - 2, C.green, start: .45, end: .85),
        ],
        checks: const [
          CheckItem('Wick beyond', CheckState.pass),
          CheckItem('Close back inside', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Breakout candle',
        sub: 'Body closes beyond',
        caption: 'Now a candle closes with its whole body above the range high. That is not a sweep: price was accepted above the level.',
        visible: 24,
        overlays: [
          Ann.candleHL(23, C.green, start: .45, end: .7),
          Ann.tag(23, rh + 9, 'BREAKOUT', C.green, start: .6, end: .85),
        ],
        checks: const [
          CheckItem('Body closes beyond', CheckState.pass),
          CheckItem('Retest holds', CheckState.wait),
        ],
      ),
      LessonStep(
        title: 'Retest holds',
        sub: 'Old high becomes support',
        caption: 'Price pulls back to the old high and holds above it. The level flipped from resistance to support.',
        visible: 27,
        overlays: [
          Ann.ring(tI.toDouble(), t, C.green, start: .45, end: .7),
          Ann.tag(tI + 2.0, t - 5, 'RETEST HOLDS', C.green, start: .6, end: .85),
        ],
        checks: const [
          CheckItem('Body closes beyond', CheckState.pass),
          CheckItem('Retest holds', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Continuation',
        sub: 'Breakouts run',
        caption: 'After a real breakout price continues. Sweep = wick through and back inside. Breakout = body closes beyond and holds.',
        visible: 32,
        overlays: [
          Ann.arrow(27, rh + 2, 31, rh + 10, C.green, start: .2, end: .7),
        ],
      ),
    ],
    keyPoints: const [
      'Sweep: a wick goes beyond the level, but the candle closes back inside.',
      'Breakout: the candle body closes beyond the level, and the retest holds.',
      'Judge the close, never the wick, and wait for the candle to finish.',
      'A sweep hints at a reversal. A breakout hints at continuation.',
    ],
    quiz: const QuizQ(
      'A candle wicks 5 points above equal highs, then closes 2 points below them. What happened?',
      [
        'A breakout: buy the close',
        'A liquidity sweep',
        'A change of character',
        'Nothing: wicks do not matter',
      ],
      1,
      'Only the wick got through and the close came back inside: the stops were taken. That is a sweep.',
    ),
  );
}

// ───────────────────────── L3 · Trendline liquidity ─────────────────────────
Lesson liqTrendline() {
  final head = buildLegs(40, [
    [52, 4],
    [46, 3], // touch 1 near 6
    [58, 4],
    [52, 3], // touch 2 near 13
    [64, 4],
    [58, 3], // touch 3 near 20
    [68, 3], // 21..23
  ], amp: 1.0);
  final cs = <Candle>[...head.candles];
  final t1 = _argLo(cs, 4, 7), t2 = _argLo(cs, 11, 14), t3 = _argLo(cs, 18, 21);
  final l1 = cs[t1].l, l2 = cs[t2].l, l3 = cs[t3].l;
  final slope = (l3 - l1) / (t3 - t1);
  double tl(double x) => l1 + slope * (x - t1);
  final zTop = l2 - 2, zBot = zTop - 5.5;
  cs.addAll(buildLegs(cs.last.c, [
    [zTop - 2, 6], // 24..29 breaks the line, runs the stops
    [74, 7], // 30..36
  ], amp: 1.0).candles);
  final dI = _argLo(cs, 24, 30);
  final d = cs[dI].l;
  return Lesson(
    id: 'liq-trendline',
    title: 'Trendline Liquidity',
    hook: 'Three clean touches is not support. It is a line of stops.',
    emoji: 'L3',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'A clean trendline',
        sub: 'Three touches',
        caption: 'Price respects a rising trendline three times. Retail traders love this: buy every touch.',
        visible: 24,
        overlays: [
          Ann.path([
            Offset(t1 - 2.0, tl(t1 - 2.0)),
            Offset(30, tl(30)),
          ], C.cyan, start: .1, end: .5),
          Ann.ring(t1.toDouble(), l1, C.cyan, start: .45, end: .6),
          Ann.ring(t2.toDouble(), l2, C.cyan, start: .55, end: .7),
          Ann.ring(t3.toDouble(), l3, C.cyan, start: .65, end: .8),
        ],
      ),
      LessonStep(
        title: 'Stops under each touch',
        sub: 'Liquidity builds up',
        caption: 'Every trader who bought a touch put a stop just under it. The cleaner the line, the more stops pile up below.',
        visible: 24,
        overlays: [
          for (final (i, l) in [(t1, l1), (t2, l2), (t3, l3)])
            Ann.zone(i - 1.0, i + 1.0, l - .4, l - 2.8, C.amber,
                start: .2, end: .6),
          Ann.tag(t3.toDouble(), l3 - 6, 'STOPS', C.amber, start: .6, end: .85),
        ],
      ),
      LessonStep(
        title: 'Demand below',
        sub: 'Where smart money buys',
        caption: 'The real buying interest is lower, at a demand zone under the trendline. Smart money wants those stops to fill there.',
        visible: 24,
        overlays: [
          Ann.zone(t2.toDouble(), 37, zTop, zBot, C.green,
              text: 'DEMAND', start: .2, end: .7),
        ],
      ),
      LessonStep(
        title: 'The trap',
        sub: 'Line breaks, stops run',
        caption: 'Price breaks the trendline. The stops under the touches trigger, and breakdown sellers jump in late.',
        visible: 30,
        overlays: [
          Ann.arrow(24, 66, dI - 1.0, d + 2, C.red, start: .2, end: .65),
          Ann.ring(dI.toDouble(), d, C.red, start: .6, end: .8),
          Ann.tag(dI.toDouble() + 2, d - 5, 'STOPS RUN', C.red, start: .7, end: .9),
        ],
        checks: const [CheckItem('Trendline liquidity taken', CheckState.pass)],
      ),
      LessonStep(
        title: 'The real move',
        sub: 'Reversal from demand',
        caption: 'With the stops filled inside demand, price reverses higher. Trade the sweep into the zone, not the touch of the line.',
        visible: 37,
        overlays: [
          Ann.arrow(dI + 1.0, d + 2, 35, 72, C.green, start: .2, end: .7),
          Ann.tag(33, 77, 'REAL MOVE', C.green, start: .6, end: .85),
        ],
        checks: const [
          CheckItem('Trendline liquidity taken', CheckState.pass),
          CheckItem('Demand respected', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A trendline with many touches builds a line of stop losses just beyond it.',
      'The obvious trendline is often broken on purpose to run those stops.',
      'Look for a real zone (demand / OB) beyond the line as the reversal point.',
      'Do not buy the third touch blindly. Wait for the sweep into the zone.',
    ],
    quiz: const QuizQ(
      'Where does liquidity build on a rising trendline?',
      [
        'Above each touch',
        'Just below each touch',
        'At the top of the trend only',
        'Trendlines have no liquidity',
      ],
      1,
      'Traders buying each touch place stops just below it. That row of sell stops is trendline liquidity.',
    ),
  );
}

// ───────────────────────── L4 · Inducement ─────────────────────────
Lesson liqInducement() {
  final head = buildLegs(40, [
    [58, 6], // 0..5
    [49, 4], // 6..9 (9 = last down candle = bullish OB)
    [66, 5], // 10..14 BOS
    [60, 3], // 15..17 minor pullback = inducement
    [63, 2], // 18..19 early buyers
  ], amp: 1.0);
  final cs = <Candle>[...head.candles];
  final obTop = cs[9].h, obBot = cs[9].l;
  final pI = _argHi(cs, 0, 8);
  final ph = cs[pI].h;
  final iI = _argLo(cs, 15, 18);
  final idm = cs[iI].l;
  cs.addAll(buildLegs(cs.last.c, [
    [(obTop + obBot) / 2, 5], // 20..24 sweeps IDM into the OB
    [76, 6], // 25..30
  ], amp: 1.0).candles);
  final eI = _argLo(cs, 20, 25);
  final e = cs[eI].l;
  return Lesson(
    id: 'liq-inducement',
    title: 'Inducement: The Bait',
    hook: 'The first pullback is often a trap set before the real entry.',
    emoji: 'L4',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Break of structure',
        sub: 'Trend is up',
        caption: 'Price breaks above the previous high. Structure is bullish, so we look to buy a pullback.',
        visible: 15,
        overlays: [
          Ann.hline(pI.toDouble(), 16, ph, C.green, text: 'prior high', start: .2, end: .5),
          Ann.tag(12, ph + 6, 'BOS', C.green, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The order block',
        sub: 'Where we want to buy',
        caption: 'The last down candle before the rally is the bullish order block. That is our planned entry.',
        visible: 15,
        overlays: [
          Ann.candleHL(9, C.green, start: .1, end: .35, temp: true),
          Ann.zone(9, 31, obTop, obBot, C.green,
              text: 'BULLISH OB', id: 'ob', start: .3, end: .7),
        ],
      ),
      LessonStep(
        title: 'Inducement',
        sub: 'A tempting minor low',
        caption: 'Before reaching the OB, price makes a small pullback and bounces. This minor low is the inducement (IDM).',
        visible: 20,
        overlays: [
          Ann.ring(iI.toDouble(), idm, C.amber, start: .45, end: .65),
          Ann.tag(iI.toDouble(), idm - 5, 'IDM', C.amber, start: .6, end: .8),
        ],
      ),
      LessonStep(
        title: 'The bait',
        sub: 'Early buyers\' stops',
        caption: 'Impatient traders buy that bounce with stops just under the minor low. Those stops are the liquidity price needs.',
        visible: 20,
        overlays: [
          Ann.zone(iI.toDouble(), 24, idm - .3, idm - 3, C.amber,
              text: 'STOPS', start: .2, end: .6),
          Ann.tag(18, 69, 'EARLY BUYERS', C.amber, start: .5, end: .75, temp: true),
        ],
      ),
      LessonStep(
        title: 'IDM swept into the OB',
        sub: 'Bait taken',
        caption: 'Price drops through the minor low, takes the early buyers\' stops, and taps the order block.',
        visible: 25,
        overlays: [
          Ann.arrow(20, 62, eI - .5, e + 2, C.red, start: .1, end: .5),
          Ann.ring(iI.toDouble(), idm, C.red, start: .35, end: .55),
          Ann.zone(9, 31, obTop, obBot, C.green,
              text: 'BULLISH OB', id: 'ob', glow: true, grow: false,
              start: .5, end: .8),
        ],
        checks: const [
          CheckItem('IDM swept', CheckState.pass),
          CheckItem('OB tapped', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Entry after IDM',
        sub: 'The real move',
        caption: 'Now the OB is valid and the trap is behind us. Buy in the OB, stop below it, target the highs above.',
        visible: 31,
        overlays: [
          Ann.tag(eI.toDouble(), e - 5, 'ENTRY', C.green, start: .1, end: .3),
          Ann.arrow(eI + 1.0, e + 3, 29, 74, C.green, start: .25, end: .75),
        ],
      ),
    ],
    keyPoints: const [
      'Inducement (IDM) is the first minor pullback after a break of structure.',
      'Early traders enter at the IDM. Their stops become the liquidity.',
      'An OB is stronger once the IDM in front of it has been swept.',
      'No IDM swept yet? Be patient: price often comes deeper.',
    ],
    quiz: const QuizQ(
      'Why wait for the inducement to be swept before buying the order block?',
      [
        'Because the OB is invalid after a sweep',
        'Because the minor low\'s stops are fuel price usually takes first',
        'Because inducement is always the final low',
        'It does not matter',
      ],
      1,
      'The stops under the minor low are liquidity. Price often takes them on the way into the OB, so buying early gets you stopped.',
    ),
  );
}

// ───────────────────────── L5 · Internal vs external ─────────────────────────
Lesson liqIntExt() {
  final cs = <Candle>[
    ...buildLegs(60, [
      [78, 6], // 0..5 external high
      [70, 2], // 6..7
    ], amp: 1.0).candles,
  ];
  cs.add(const Candle(70, 70.6, 60, 60.5)); // 8 displacement
  cs.add(const Candle(60.5, 62, 57, 58)); // 9 leaves the FVG
  final fvgTop = cs[7].l, fvgBot = cs[9].h;
  cs.addAll(buildLegs(58, [
    [54, 3], // 10..12 external low
    [61, 3], // 13..15
    [57.5, 3], // 16..18
  ], amp: 1.0).candles);
  final hI = _argHi(cs, 0, 7);
  final sh = cs[hI].h;
  final lI = _argLo(cs, 10, 18);
  final sl = cs[lI].l;
  cs.add(Candle(57.5, 59.8, sl - 3, 59.4)); // 19 sweep of the external low
  cs.addAll(buildLegs(59.4, [
    [(fvgTop + fvgBot) / 2, 4], // 20..23 into the FVG
    [61.5, 3], // 24..26
    [sh + 3, 7], // 27..33 external high taken
  ], amp: 1.0).candles);
  final xI = _argHi(cs, 27, 33);
  final x = cs[xI].h;
  return Lesson(
    id: 'liq-int-ext',
    title: 'Internal vs External Liquidity',
    hook: 'Price swings between the edges of the range and the gaps inside it.',
    emoji: 'L5',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'External liquidity',
        sub: 'The range edges',
        caption: 'The swing high and swing low that frame the range hold external liquidity: BSL above, SSL below.',
        visible: 19,
        overlays: [
          Ann.hline(hI.toDouble(), 35, sh, C.amber, text: 'external BSL', start: .15, end: .5),
          Ann.hline(lI.toDouble(), 35, sl, C.cyan, text: 'external SSL', start: .3, end: .65),
        ],
      ),
      LessonStep(
        title: 'Internal liquidity',
        sub: 'Gaps inside the range',
        caption: 'Inside the range, the fair value gap left by the drop is internal liquidity: an imbalance price likes to rebalance.',
        visible: 19,
        overlays: [
          Ann.zone(7, 35, fvgTop, fvgBot, C.violet,
              text: 'INTERNAL: FVG', start: .2, end: .65),
        ],
      ),
      LessonStep(
        title: 'External taken',
        sub: 'SSL swept',
        caption: 'Price sweeps the external low. Sell-side liquidity is collected, so the draw flips to the other side.',
        visible: 20,
        overlays: [
          Ann.ring(19, sl - 3, C.red, start: .4, end: .6),
          Ann.tag(19, sl - 8, 'SSL SWEPT', C.red, start: .55, end: .8),
        ],
        checks: const [CheckItem('External SSL', CheckState.pass)],
      ),
      LessonStep(
        title: 'Then internal',
        sub: 'FVG gets filled',
        caption: 'From external liquidity, price usually travels to internal liquidity first: the FVG fills.',
        visible: 24,
        overlays: [
          Ann.arrow(20, sl, 23, fvgBot + 1, C.violet, start: .2, end: .65),
          Ann.tag(23, fvgTop + 4, 'FVG FILLED', C.violet, start: .6, end: .85),
        ],
        checks: const [
          CheckItem('External SSL', CheckState.pass),
          CheckItem('Internal FVG', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Then external again',
        sub: 'BSL taken',
        caption: 'Then on to the opposite external pool. External to internal to external: that is the rhythm of the draw on liquidity.',
        visible: 34,
        overlays: [
          Ann.arrow(26, 62, xI - 1.0, x - 1, C.amber, start: .2, end: .65),
          Ann.ring(xI.toDouble(), x, C.amber, start: .6, end: .8),
          Ann.tag(xI.toDouble(), x + 5, 'BSL TAKEN', C.amber, start: .7, end: .9),
        ],
        checks: const [
          CheckItem('External SSL', CheckState.pass),
          CheckItem('Internal FVG', CheckState.pass),
          CheckItem('External BSL', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'External liquidity: beyond the swing high and swing low of the range.',
      'Internal liquidity: inside the range, such as FVGs and minor highs and lows.',
      'After external liquidity is taken, price tends to seek internal liquidity, and the reverse.',
      'Use the opposite external pool as your final target.',
    ],
    quiz: const QuizQ(
      'Price has just swept the external low of a range. What is it most likely to seek next?',
      [
        'An even lower low right away',
        'Internal liquidity such as an FVG, then the external high',
        'Nothing: liquidity is used up',
        'Only the external low again',
      ],
      1,
      'After external liquidity is taken, the draw flips: internal liquidity (FVG) first, then the opposite external pool.',
    ),
  );
}

// ───────────────────────── L6 · Session liquidity ─────────────────────────
Lesson liqSessions() {
  final cs = <Candle>[
    ...buildLegs(50, [
      [53, 3],
      [48.5, 3],
      [53.3, 3],
      [48.8, 3],
    ], amp: .6).candles, // 0..11 Asia range
  ];
  final aH = _hi(cs, 0, 11), aL = _lo(cs, 0, 11);
  final pdh = aH + 8;
  cs.add(Candle(48.8, 49.2, aL - 1.4, aL - 1.1)); // 12 London drops below
  cs.add(Candle(aL - 1.1, aL + 1.5, aL - 3.6, aL + 1.2)); // 13 hammer back inside
  cs.addAll(buildLegs(aL + 1.2, [
    [aH + 1.5, 5], // 14..18
    [aH - 1.5, 3], // 19..21
    [pdh + 1.5, 5], // 22..26
  ], amp: .8).candles);
  final xI = _argHi(cs, 22, 26);
  return Lesson(
    id: 'liq-sessions',
    title: 'Session Liquidity: The Asia Range',
    hook: 'London hunts the Asia range. New York delivers to the daily level.',
    emoji: 'L6',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Asia range',
        sub: 'Quiet session',
        caption: 'During the Asian session price moves in a tight range. Its high and low become obvious levels.',
        visible: 12,
        overlays: [
          Ann.zone(0, 11, aH, aL, C.violet, text: 'ASIA RANGE', start: .3, end: .75),
        ],
      ),
      LessonStep(
        title: 'Liquidity map',
        sub: 'Both sides + daily level',
        caption: 'Stops rest above the Asia high and below the Asia low. Higher up sits the previous day high, a bigger pool.',
        visible: 12,
        overlays: [
          Ann.hline(0, 29, aH, C.amber, text: 'Asia high', start: .1, end: .4),
          Ann.hline(0, 29, aL, C.cyan, text: 'Asia low', start: .25, end: .55),
          Ann.hline(0, 29, pdh, C.amber, text: 'previous day high', start: .45, end: .8),
        ],
      ),
      LessonStep(
        title: 'London sweep',
        sub: 'The Judas swing',
        caption: 'London opens and pushes below the Asia low, taking the sell stops. Traders sell the "breakdown".',
        visible: 14,
        overlays: [
          Ann.ring(13, aL - 3.6, C.red, start: .5, end: .7),
          Ann.tag(13, aL - 7, 'ASIA LOW SWEPT', C.red, start: .6, end: .85),
        ],
        checks: const [CheckItem('Asia SSL', CheckState.pass)],
      ),
      LessonStep(
        title: 'Back inside',
        sub: 'The fake move fails',
        caption: 'Price closes back inside the range and rallies. The breakdown sellers are trapped.',
        visible: 19,
        overlays: [
          Ann.arrow(14, aL, 18, aH + 1, C.green, start: .2, end: .7),
          Ann.tag(16, aL - 4, 'TRAPPED SELLERS', C.red, start: .55, end: .8, temp: true),
        ],
      ),
      LessonStep(
        title: 'Delivery',
        sub: 'Previous day high taken',
        caption: 'New York carries price to the bigger pool: the previous day high. Session sweep, then the daily target.',
        visible: 27,
        overlays: [
          Ann.arrow(20, aH, xI - 1.0, pdh, C.green, start: .2, end: .65),
          Ann.ring(xI.toDouble(), cs[xI].h, C.amber, start: .6, end: .8),
          Ann.tag(xI.toDouble() - 2, pdh + 5, 'PDH TAKEN', C.amber, start: .7, end: .9),
        ],
        checks: const [
          CheckItem('Asia SSL', CheckState.pass),
          CheckItem('PDH BSL', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Session highs and lows (Asia, London) are liquidity pools that every trader sees.',
      'A common pattern: London sweeps one side of the Asia range first (the Judas swing).',
      'Bigger pools like the previous day high or low are the usual final targets.',
      'The fake move against the day\'s direction often comes early in the session.',
    ],
    quiz: const QuizQ(
      'London pushes below the Asia low, then closes back inside. What is the likely target?',
      [
        'Further below the Asia low',
        'The Asia high and the previous day high',
        'The middle of the Asia range only',
        'There is no target',
      ],
      1,
      'The sell-side was swept and rejected. The draw is now the buy-side above: the Asia high, then the previous day high.',
    ),
  );
}
