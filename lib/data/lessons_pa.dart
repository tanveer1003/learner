import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'models.dart';

// Price Action course. Overlay positions are read from the built candles.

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

double _d(int i) => i.toDouble();

// ───────────────────────── P1 · Support & resistance ─────────────────────────
Lesson paSupportResistance() {
  final cs = <Candle>[
    ...buildLegs(45, [
      [62, 5], // 0..4 first rejection
      [53, 4], // 5..8
      [61.6, 4], // 9..12 second rejection
      [54, 3], // 13..15
      [60, 3], // 16..18
    ], amp: 1.0).candles,
  ];
  final aI = _argHi(cs, 0, 6), bI = _argHi(cs, 9, 12);
  final rh = _hi(cs, 0, 18), rb = rh - 2.2;
  final s1 = _argLo(cs, 5, 8), s2 = _argLo(cs, 13, 15);
  final sb = math.min(cs[s1].l, cs[s2].l);
  cs.add(Candle(60, rh + 4.6, 59.6, rh + 4.2)); // 19 close above
  cs.addAll(buildLegs(rh + 4.2, [
    [rh + .6, 3], // 20..22 retest from above
    [rh + 11, 5], // 23..27
  ], amp: .9).candles);
  final tI = _argLo(cs, 20, 23);
  return Lesson(
    id: 'pa-sr',
    title: 'Support & Resistance Zones',
    hook: 'Levels are zones, not lines. And broken resistance becomes support.',
    emoji: 'P1',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Zones, not lines',
        sub: 'Resistance',
        caption: 'Price is rejected twice from the same area. Draw a zone from the wicks to the bodies, not a thin line.',
        visible: 13,
        overlays: [
          Ann.ring(_d(aI), cs[aI].h, C.red, start: .3, end: .5),
          Ann.ring(_d(bI), cs[bI].h, C.red, start: .45, end: .65),
          Ann.zone(_d(aI), 29, rh, rb, C.red, text: 'RESISTANCE', id: 'r', start: .55, end: .85),
        ],
      ),
      LessonStep(
        title: 'Support below',
        sub: 'Where buyers step in',
        caption: 'Below, buyers stepped in at the same area twice. That zone is support.',
        visible: 16,
        overlays: [
          Ann.zone(_d(s1), 20, sb + 2, sb, C.green, text: 'SUPPORT', start: .3, end: .7),
        ],
      ),
      LessonStep(
        title: 'What makes a level strong',
        sub: 'The checkpoints',
        caption: 'A strong level has a clear, fast reaction, few clean touches, and shows on the higher timeframe too.',
        visible: 16,
        overlays: [
          Ann.tag(_d(aI) + 2, rh + 5, 'FAST REACTION', C.red, start: .2, end: .45),
          Ann.arrow(_d(aI) + .5, rh - 1, _d(aI) + 4, rh - 8, C.red, start: .3, end: .7),
        ],
        checks: const [
          CheckItem('Clear, fast reaction', CheckState.pass),
          CheckItem('Few clean touches', CheckState.pass),
          CheckItem('Visible on higher timeframe', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'The break',
        sub: 'Close above the zone',
        caption: 'A strong candle closes with its body above the resistance zone. The sellers there are beaten.',
        visible: 20,
        overlays: [
          Ann.candleHL(19, C.green, start: .45, end: .7),
          Ann.tag(19, rh + 9, 'CLOSE ABOVE', C.green, start: .6, end: .85),
        ],
      ),
      LessonStep(
        title: 'Role reversal',
        sub: 'Resistance becomes support',
        caption: 'Price comes back to the old resistance and holds. Broken resistance has become support: a role reversal, or flip.',
        visible: 23,
        overlays: [
          Ann.zone(_d(aI), 29, rh, rb, C.green, text: 'FLIPPED: NOW SUPPORT', id: 'r', glow: true, grow: false, start: .2, end: .5),
          Ann.ring(_d(tI), cs[tI].l, C.green, start: .55, end: .75),
        ],
      ),
      LessonStep(
        title: 'Continuation',
        sub: 'Trade the flip',
        caption: 'The flip is a classic entry: buy the retest of broken resistance, stop below the zone.',
        visible: 28,
        overlays: [
          Ann.arrow(_d(tI) + 1, rh + 1, 27, rh + 10, C.green, start: .2, end: .7),
        ],
      ),
    ],
    keyPoints: const [
      'Draw zones (wick to body), not single lines.',
      'Strong levels: fast reaction, few clean touches, visible on a higher timeframe.',
      'When a zone breaks with a body close, it often flips: resistance becomes support.',
      'The retest of a flipped zone is a classic entry.',
    ],
    quiz: const QuizQ(
      'Price closes above resistance, then comes back and holds on top of it. What is this?',
      ['A fakeout', 'Role reversal: resistance became support', 'A liquidity sweep', 'A change of character'],
      1,
      'A broken level that holds from the other side has flipped roles. Old resistance is now support.',
    ),
  );
}

// ───────────────────────── P2 · S/R or liquidity ─────────────────────────
Lesson paSrOrLiquidity() {
  final cs = <Candle>[
    ...buildLegs(58, [
      [70, 4], // 0..3 level A: one strong high
      [56, 3], // 4..6 fast drop away
      [61, 3], // 7..9
      [55.6, 3], // 10..12 equal low
      [59.5, 3], // 13..15 weaker bounce
      [55.8, 2], // 16..17 equal low
      [58, 2], // 18..19 weaker still
      [56.1, 2], // 20..21 equal low
    ], amp: .9).candles,
  ];
  final aI = _argHi(cs, 0, 4), rh = cs[aI].h;
  final lows = [_argLo(cs, 4, 8), _argLo(cs, 10, 13), _argLo(cs, 16, 18), _argLo(cs, 20, 21)];
  final el = _lo(cs, 4, 21);
  cs.add(Candle(56.1, 56.8, el - 3, el + .8)); // 22 sweep of the equal lows
  cs.addAll(buildLegs(el + .8, [[rh - 1.6, 6]], amp: .9).candles); // 23..28
  final rjI = cs.length;
  cs.add(Candle(cs.last.c, rh - .4, cs.last.c - 3, cs.last.c - 2.6)); // 29 rejection at A
  cs.addAll(buildLegs(cs.last.c, [[el + 4, 4]], amp: .9).candles); // 30..33
  return Lesson(
    id: 'pa-sr-liq',
    title: 'Support/Resistance or Liquidity?',
    hook: 'The same-looking level can hold or get swept. Here is how to tell.',
    emoji: 'P2',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Two levels',
        sub: 'Which one holds?',
        caption: 'Two levels on one chart. Level A above, level B below. One will hold, one will be run through.',
        visible: 22,
        overlays: [
          Ann.hline(_d(aI), 35, rh, C.red, text: 'level A', start: .1, end: .4),
          Ann.hline(_d(lows[0]), 35, el, C.cyan, text: 'level B', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Level A: real resistance',
        sub: 'One touch, big reaction',
        caption: 'Level A was touched once and price left fast and far. Fresh, untested, strong reaction: that is support/resistance.',
        visible: 22,
        overlays: [
          Ann.ring(_d(aI), rh, C.red, start: .2, end: .4),
          Ann.arrow(_d(aI) + .5, rh - 1, _d(aI) + 3, el + 2, C.red, start: .3, end: .7),
          Ann.tag(_d(aI) + 5, rh - 4, 'FRESH + STRONG', C.red, start: .6, end: .85),
        ],
        checks: const [
          CheckItem('Few touches (fresh)', CheckState.pass),
          CheckItem('Fast, big reaction', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Level B: liquidity',
        sub: 'Many equal touches',
        caption: 'Level B was hit four times at the same price, and each bounce was smaller. Stops piled up under it. That is liquidity, not support.',
        visible: 22,
        overlays: [
          for (final (k, i) in lows.indexed)
            Ann.ring(_d(i), cs[i].l, C.cyan, start: .1 + k * .12, end: .3 + k * .12),
          Ann.tag(14, el - 5, 'EQUAL LOWS', C.cyan, start: .6, end: .85),
        ],
        checks: const [
          CheckItem('Many equal touches', CheckState.fail),
          CheckItem('Bounces getting weaker', CheckState.fail),
          CheckItem('Price keeps returning', CheckState.fail),
        ],
      ),
      LessonStep(
        title: 'B gets swept',
        sub: 'Stops taken',
        caption: 'Price wicks through level B, takes the stops below it, and closes back above. The obvious support was the target.',
        visible: 23,
        overlays: [
          Ann.ring(22, el - 3, C.red, start: .4, end: .6),
          Ann.tag(25, el - 5, 'B SWEPT', C.red, start: .55, end: .8),
        ],
      ),
      LessonStep(
        title: 'A holds',
        sub: 'Real resistance',
        caption: 'Price rallies back to level A and gets rejected again. The fresh level with the strong first reaction held.',
        visible: 30,
        overlays: [
          Ann.zone(_d(aI), 35, rh, rh - 2.2, C.red, text: 'A HELD', glow: true, start: .4, end: .7),
          Ann.ring(_d(rjI), rh - .4, C.red, start: .65, end: .85),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Checkpoints',
        caption: 'Fresh level with a strong reaction: expect it to hold. Obvious, many equal touches, weaker bounces: expect it to be swept.',
        visible: 34,
        overlays: [
          Ann.arrow(_d(rjI) + 1, rh - 3, 33, el + 5, C.red, start: .2, end: .7),
        ],
      ),
    ],
    keyPoints: const [
      'Support/resistance: fresh, few touches, a fast and big reaction away from it.',
      'Liquidity: obvious, many equal touches, bounces getting weaker each time.',
      'Every touch uses up orders at a level and adds stops behind it.',
      'Do not buy equal lows or sell equal highs blindly: expect a sweep first.',
    ],
    quiz: const QuizQ(
      'A level has been touched 4 times at the same price, and each bounce is smaller. What is most likely?',
      ['It is very strong support', 'It is liquidity and likely to be swept', 'It is a fair value gap', 'Nothing can be said'],
      1,
      'Many equal touches with weaker bounces means orders are being used up and stops are piling up behind it.',
    ),
  );
}

// ───────────────────────── P3 · Breakout checklist ─────────────────────────
Lesson paBreakout() {
  final cs = <Candle>[
    ...buildLegs(50, [
      [64, 5], // 0..4
      [55, 3], // 5..7 HL1
      [64.2, 3], // 8..10
      [58, 3], // 11..13 HL2
      [64, 2], // 14..15
      [60.5, 2], // 16..17 HL3
    ], amp: .9).candles,
  ];
  final r = _hi(cs, 0, 17);
  final hls = [_argLo(cs, 5, 7), _argLo(cs, 11, 13), _argLo(cs, 16, 17)];
  cs.add(Candle(60.5, r + 4.6, 60.2, r + 4.3)); // 18 breakout candle
  cs.addAll(buildLegs(r + 4.3, [
    [r + .9, 3], // 19..21 retest
    [r + 12, 5], // 22..26
  ], amp: .8).candles);
  final tI = _argLo(cs, 19, 22);
  const c1 = CheckItem('Pressure into the level', CheckState.pass);
  const c2 = CheckItem('Body closes beyond', CheckState.pass);
  const c3 = CheckItem('Strong candle, close near its high', CheckState.pass);
  const c4 = CheckItem('Retest holds', CheckState.pass);
  const c5 = CheckItem('Follow-through', CheckState.pass);
  return Lesson(
    id: 'pa-breakout',
    title: 'Breakout Checklist',
    hook: 'Five checkpoints that separate a real breakout from a fakeout.',
    emoji: 'P3',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The level',
        sub: 'Resistance tested',
        caption: 'Resistance has been tested twice. Will it break or hold? Do not guess: check the list.',
        visible: 11,
        overlays: [Ann.hline(0, 28, r, C.red, text: 'resistance', start: .2, end: .6)],
      ),
      LessonStep(
        title: '1. Pressure',
        sub: 'Higher lows into it',
        caption: 'Checkpoint 1: pressure. Each pullback is shallower, making higher lows into the level. Buyers are pushing; sellers are tiring.',
        visible: 18,
        overlays: [
          Ann.path([for (final i in hls) Offset(_d(i), cs[i].l)], C.green, start: .3, end: .7),
          Ann.tag(_d(hls[1]), cs[hls[1]].l - 5, 'HIGHER LOWS', C.green, start: .6, end: .85),
        ],
        checks: const [c1],
      ),
      LessonStep(
        title: '2 + 3. The candle',
        sub: 'Body close, strong',
        caption: 'Checkpoints 2 and 3: the body closes beyond the level, and it is a big candle closing near its high. No long wick back.',
        visible: 19,
        overlays: [
          Ann.candleHL(18, C.green, start: .45, end: .7),
          Ann.tag(18, r + 9, 'STRONG CLOSE', C.green, start: .6, end: .85),
        ],
        checks: const [c1, c2, c3],
      ),
      LessonStep(
        title: '4. Retest holds',
        sub: 'Level flips',
        caption: 'Checkpoint 4: price retests the broken level and holds above it. Closing back below here would make it a fakeout.',
        visible: 22,
        overlays: [
          Ann.ring(_d(tI), cs[tI].l, C.green, start: .5, end: .7),
          Ann.tag(_d(tI) + 2, cs[tI].l - 5, 'RETEST HOLDS', C.green, start: .6, end: .85),
        ],
        checks: const [c1, c2, c3, c4],
      ),
      LessonStep(
        title: '5. Follow-through',
        sub: 'Breakout confirmed',
        caption: 'Checkpoint 5: follow-through. New highs after the retest. All five checks passed: a real breakout.',
        visible: 27,
        overlays: [Ann.arrow(_d(tI) + 1, r + 2, 26, r + 11, C.green, start: .2, end: .7)],
        checks: const [c1, c2, c3, c4, c5],
      ),
      LessonStep(
        title: 'Fakeout signs',
        sub: 'When to stay out',
        caption: 'Fakeout signs: only a wick beyond, a small weak candle, a close back inside on the retest, or a break straight into equal highs liquidity.',
        visible: 27,
        checks: const [
          CheckItem('Wick only', CheckState.fail),
          CheckItem('Weak small candle', CheckState.fail),
          CheckItem('Retest closes back inside', CheckState.fail),
        ],
      ),
    ],
    keyPoints: const [
      '1. Pressure: higher lows (or lower highs) squeezing into the level.',
      '2. The candle body closes beyond the level, not just a wick.',
      '3. A strong candle closing near its extreme, no big wick back.',
      '4. The retest holds from the other side. 5. Follow-through to new highs or lows.',
    ],
    quiz: const QuizQ(
      'Price closes above resistance, but the next candle closes back below it. Which checkpoint failed?',
      ['Pressure', 'Body close beyond', 'Retest holds', 'None: it is valid'],
      2,
      'The retest closed back inside the range. A breakout must hold the broken level, so this is likely a fakeout.',
    ),
  );
}

// ───────────────────────── P4 · Reversal checklist ─────────────────────────
Lesson paReversal() {
  final cs = <Candle>[
    ...buildLegs(40, [
      [54, 4], // 0..3
      [48, 3], // 4..6
      [60, 4], // 7..10 prior high
      [54, 3], // 11..13 last higher low
      [59, 2], // 14..15
    ], amp: .9).candles,
  ];
  final ph = _hi(cs, 0, 15);
  final hlI = _argLo(cs, 11, 15), hl = cs[hlI].l;
  final zt = ph + 5, zb = ph + .4;
  cs.add(Candle(59, ph + 3.4, 57.8, 58.2)); // 16 sweep + rejection wick
  cs.addAll(buildLegs(58.2, [
    [hl + 2, 2], // 17..18
    [ph - 2.5, 2], // 19..20 lower high
  ], amp: .8).candles);
  final lhI = _argHi(cs, 17, 20);
  cs.add(Candle(cs.last.c, cs.last.c + .3, hl - 2.8, hl - 2.4)); // 21 CHoCH
  cs.addAll(buildLegs(hl - 2.4, [
    [hl - .3, 2], // 22..23 retest from below
    [hl - 11, 5], // 24..28
  ], amp: .8).candles);
  final rtI = _argHi(cs, 22, 23);
  const k1 = CheckItem('At a key level', CheckState.pass);
  const k2 = CheckItem('Liquidity swept', CheckState.pass);
  const k3 = CheckItem('Rejection candle', CheckState.pass);
  const k4 = CheckItem('Failed new high', CheckState.pass);
  const k5 = CheckItem('Structure break (CHoCH)', CheckState.pass);
  const k6 = CheckItem('Retest holds', CheckState.pass);
  return Lesson(
    id: 'pa-reversal',
    title: 'Reversal Checklist',
    hook: 'Never call a top on a feeling. Six checkpoints confirm a reversal.',
    emoji: 'P4',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: '1. Key level',
        sub: 'Higher-timeframe zone',
        caption: 'Checkpoint 1: location. The uptrend is running into a higher-timeframe resistance zone. Reversals happen at levels, not in the middle.',
        visible: 16,
        overlays: [Ann.zone(4, 30, zt, zb, C.red, text: 'HTF RESISTANCE', start: .2, end: .6)],
        checks: const [k1],
      ),
      LessonStep(
        title: '2 + 3. Sweep and rejection',
        sub: 'Wick into the zone',
        caption: 'Checkpoints 2 and 3: price takes the prior high (liquidity) and leaves a long upper wick, closing back below. Sellers rejected it.',
        visible: 17,
        overlays: [
          Ann.hline(7, 18, ph, C.amber, text: 'prior high', start: .1, end: .3),
          Ann.ring(16, ph + 3.4, C.red, start: .45, end: .65),
          Ann.tag(16, zt + 3, 'REJECTION WICK', C.red, start: .6, end: .85),
        ],
        checks: const [k1, k2, k3],
      ),
      LessonStep(
        title: '4. Failed new high',
        sub: 'Lower high',
        caption: 'Checkpoint 4: the next rally fails below the high. A lower high means buyers are losing strength.',
        visible: 21,
        overlays: [
          Ann.ring(_d(lhI), cs[lhI].h, C.amber, start: .5, end: .7),
          Ann.tag(_d(lhI), cs[lhI].h + 5, 'LOWER HIGH', C.amber, start: .6, end: .85),
        ],
        checks: const [k1, k2, k3, k4],
      ),
      LessonStep(
        title: '5. CHoCH',
        sub: 'Structure breaks',
        caption: 'Checkpoint 5: a candle closes below the last higher low. Structure has changed character. This is the confirmation.',
        visible: 22,
        overlays: [
          Ann.hline(_d(hlI), 30, hl, C.red, text: 'last higher low', start: .1, end: .35),
          Ann.candleHL(21, C.red, start: .45, end: .7),
          Ann.tag(21, hl - 7, 'CHoCH', C.red, start: .6, end: .85),
        ],
        checks: const [k1, k2, k3, k4, k5],
      ),
      LessonStep(
        title: '6. Retest',
        sub: 'Entry',
        caption: 'Checkpoint 6: price retests the broken low from below and fails. Sell here, stop above the lower high.',
        visible: 24,
        overlays: [
          Ann.ring(_d(rtI), cs[rtI].h, C.red, start: .45, end: .65),
          Ann.tag(_d(rtI) + 2, cs[rtI].h + 5, 'SELL THE RETEST', C.red, start: .55, end: .8),
        ],
        checks: const [k1, k2, k3, k4, k5, k6],
      ),
      LessonStep(
        title: 'Reversal confirmed',
        sub: 'All checks',
        caption: 'All six checks lined up and the trend reversed. Missing the rejection or the CHoCH? Then it is only a pullback.',
        visible: 29,
        overlays: [Ann.arrow(_d(rtI) + 1, hl - 2, 28, hl - 10, C.red, start: .2, end: .7)],
        checks: const [k1, k2, k3, k4, k5, k6],
      ),
    ],
    keyPoints: const [
      '1. Location: a key level or higher-timeframe zone.',
      '2. Liquidity taken (a sweep of the prior high or low). 3. A rejection candle.',
      '4. Failure to make a new extreme. 5. A CHoCH: close beyond the last swing.',
      '6. Enter on the retest. No CHoCH = still just a pullback.',
    ],
    quiz: const QuizQ(
      'Price wicks into resistance and leaves a rejection candle, but then makes a higher low and never breaks the last low. Reversal?',
      ['Yes: the rejection is enough', 'Not confirmed: the CHoCH is missing', 'Yes: any wick means reversal', 'It is a breakout'],
      1,
      'Without a structure break (CHoCH) the rejection is only a pullback inside the uptrend.',
    ),
  );
}
