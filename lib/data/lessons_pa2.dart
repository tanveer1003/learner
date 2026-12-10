import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'models.dart';

// Price Action, advanced lessons (pa-qm .. pa-3push). Teaching text: assets/teaching/price_action_pro.json.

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

// ───────────────────────── P5 · Quasimodo (QM) ─────────────────────────
Lesson paQuasimodo() {
  final b = buildLegs(40, [
    [56, 4], // 0..3 left shoulder high (H)
    [48, 3], // 4..6 low (L)
    [64, 4], // 7..10 higher high (HH)
    [44, 4], // 11..14 lower low: breaks L
  ], amp: .9);
  final cs = <Candle>[...b.candles];
  final hI = _argHi(cs, 0, 5), h = cs[hI].h;
  final lI = _argLo(cs, 4, 8), l = cs[lI].l;
  final hhI = _argHi(cs, 7, 12), hh = cs[hhI].h;
  final llI = _argLo(cs, 11, 14);
  final zt = h + .4, zb = h - 2.4;
  cs.addAll(buildLegs(cs.last.c, [[h - 2.6, 4]], amp: .8).candles); // 15..18 rally to the QML
  final o = cs.last.c;
  final rjI = cs.length;
  cs.add(Candle(o, h - .1, o - 2.6, o - 2.2)); // 19 rejection inside the QM zone
  cs.addAll(buildLegs(cs.last.c, [[cs[llI].l - 9, 6]], amp: .9).candles); // 20..25
  return Lesson(
    id: 'pa-qm',
    title: 'The Quasimodo (QM) Reversal',
    hook: 'Higher high, then a lower low. The old high becomes the sniper entry.',
    emoji: 'P5',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'High and low',
        sub: 'The left shoulder',
        caption: 'An uptrend prints a high (H) and a pullback low (L). Remember that high: it becomes the left shoulder.',
        visible: 7,
        overlays: [
          Ann.tag(_d(hI), h + 4, 'H', C.amber, start: .2, end: .4),
          Ann.tag(_d(lI), l - 4, 'L', C.amber, start: .4, end: .6),
        ],
      ),
      LessonStep(
        title: 'Higher high',
        sub: 'The head',
        caption: 'Price makes a higher high (HH) above H. Buyers still look in control.',
        visible: 11,
        overlays: [
          Ann.ring(_d(hhI), hh, C.green, start: .4, end: .6),
          Ann.tag(_d(hhI), hh + 4, 'HH', C.green, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'The break',
        sub: 'Lower low through L',
        caption: 'Then price drops and closes below L, making a lower low. The uptrend has failed: higher high, then lower low.',
        visible: 15,
        overlays: [
          Ann.hline(_d(lI), 30, l, C.red, text: 'L broken', start: .1, end: .4),
          Ann.tag(_d(llI), cs[llI].l - 4, 'LL', C.red, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The QM level',
        sub: 'Left shoulder = entry',
        caption: 'Draw a zone at the old high H. That is the QM level (QML): sellers who sold there before are waiting to defend it.',
        visible: 15,
        overlays: [
          Ann.zone(_d(hI), 30, zt, zb, C.red, text: 'QML', id: 'qm', start: .2, end: .6),
        ],
      ),
      LessonStep(
        title: 'Sell the QML',
        sub: 'Rally fails at H',
        caption: 'Price rallies back into the QM zone and gets rejected. Sell here, stop above the zone, below the higher high.',
        visible: 20,
        overlays: [
          Ann.zone(_d(hI), 30, zt, zb, C.red, text: 'QML', id: 'qm', glow: true, grow: false, start: .1, end: .3),
          Ann.ring(_d(rjI), h - .1, C.red, start: .45, end: .65),
          Ann.hline(_d(rjI) - 2, 30, zt + 1.4, C.amber, text: 'stop', start: .6, end: .85),
        ],
      ),
      LessonStep(
        title: 'The payoff',
        sub: 'New lows',
        caption: 'The trend turns down from the QM level. Small stop, big target: below the lower low.',
        visible: 26,
        overlays: [
          Ann.arrow(_d(rjI) + 1, h - 4, 25, cs[llI].l - 6, C.red, start: .2, end: .7),
        ],
      ),
    ],
    keyPoints: const [
      'QM sell: high (H), low (L), higher high, then a lower low through L.',
      'The QM level is the old high H (the left shoulder), not the higher high.',
      'Sell the rally into the QML; stop above the zone; target below the lower low.',
      'Mirror it for buys: low, high, lower low, then a higher high through the high.',
    ],
    quiz: const QuizQ(
      'In a bearish Quasimodo, where is the entry zone?',
      ['At the higher high', 'At the old high before the higher high (left shoulder)', 'At the lower low', 'Anywhere after the break'],
      1,
      'The QM level is the left shoulder: the high before the higher high. Price usually rallies back to it after the lower low.',
    ),
  );
}

// ───────────────────────── P6 · Failed breakout trap ─────────────────────────
Lesson paTrap() {
  final b = buildLegs(50, [
    [62, 4], // 0..3
    [54, 3], // 4..6
    [62.2, 3], // 7..9
    [55, 3], // 10..12
    [60.5, 2], // 13..14
  ], amp: .9);
  final cs = <Candle>[...b.candles];
  final r = _hi(cs, 0, 14), rl = _lo(cs, 4, 14);
  final bI = cs.length;
  cs.add(Candle(60.5, r + 3.4, 60.2, r + 3)); // 15 breakout candle
  final fI = cs.length;
  cs.add(Candle(r + 3, r + 3.3, r - 2.6, r - 2.2)); // 16 closes back inside
  cs.addAll(buildLegs(r - 2.2, [[r - 1.2, 2]], amp: .7).candles); // 17..18 retest from below
  final tI = _argHi(cs, 17, 18);
  cs.addAll(buildLegs(cs.last.c, [[rl - 7, 6]], amp: .9).candles); // 19..24
  return Lesson(
    id: 'pa-trap',
    title: 'The Failed Breakout Trap',
    hook: 'When breakout buyers get trapped, their stops fuel the move the other way.',
    emoji: 'P6',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The range',
        sub: 'Resistance tested',
        caption: 'Price has rejected resistance twice. Everyone is waiting for the breakout.',
        visible: 15,
        overlays: [
          Ann.hline(0, 27, r, C.red, text: 'resistance', start: .2, end: .5),
          Ann.hline(4, 27, rl, C.green, text: 'range low', start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'The breakout',
        sub: 'Buyers jump in',
        caption: 'A strong candle closes above resistance. Breakout traders buy, with stops below the level.',
        visible: 16,
        overlays: [
          Ann.candleHL(_d(bI), C.green, start: .3, end: .55),
          Ann.tag(_d(bI), r + 7.5, 'BUYERS IN', C.green, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'Back inside',
        sub: 'The trap closes',
        caption: 'The next candle closes back below resistance. The breakout failed and every breakout buyer is now trapped in a loss.',
        visible: 17,
        overlays: [
          Ann.candleHL(_d(fI), C.red, start: .3, end: .55),
          Ann.tag(_d(fI) + 1, r - 6, 'TRAPPED', C.red, start: .5, end: .75),
        ],
        checks: const [
          CheckItem('Close back inside the range', CheckState.fail),
        ],
      ),
      LessonStep(
        title: 'Sell the retest',
        sub: 'From below',
        caption: 'Price retests the level from below and fails. Sell here, stop above the failed breakout high.',
        visible: 19,
        overlays: [
          Ann.ring(_d(tI), cs[tI].h, C.red, start: .3, end: .5),
          Ann.hline(_d(bI), 27, r + 4.4, C.amber, text: 'stop', start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The fuel',
        sub: 'Their stops',
        caption: 'Trapped buyers sell to get out, and their stops below the level trigger. That selling drives price to the range low and beyond.',
        visible: 25,
        overlays: [
          Ann.arrow(_d(tI) + 1, r - 2, 24, rl - 5, C.red, start: .2, end: .7),
          Ann.tag(22, rl - 7, 'RANGE LOW TAKEN', C.red, start: .6, end: .85),
        ],
      ),
      const LessonStep(
        title: 'The rule',
        sub: 'From failed moves come fast moves',
        caption: 'A breakout that closes back inside is a signal for the other side. The target is the opposite end of the range.',
        visible: 25,
        checks: [
          CheckItem('Breakout closed back inside', CheckState.pass),
          CheckItem('Retest failed from below', CheckState.pass),
          CheckItem('Target: other side of range', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A breakout that closes back inside the range traps the breakout traders.',
      'Their stop losses become fuel for the move the other way.',
      'Enter on the failed retest; stop beyond the failed breakout extreme.',
      'Target the other side of the range first.',
    ],
    quiz: const QuizQ(
      'Price closes above resistance, then the next candle closes back inside the range. What is the better trade?',
      ['Buy: it broke out', 'Sell the retest: the breakout failed', 'Wait for a third touch', 'Buy the range low'],
      1,
      'The close back inside traps breakout buyers. Their exits and stops push price the other way.',
    ),
  );
}

// ───────────────────────── P7 · Compression into a zone ─────────────────────────
Lesson paCompression() {
  final cs = <Candle>[
    ...buildLegs(64, [
      [70, 2], // 0..1 base of the supply zone
      [52, 4], // 2..5 strong drop away: supply is born
    ], amp: 1.0).candles,
  ];
  final zI = _argHi(cs, 0, 2);
  final zt = cs[zI].h, zb = zt - 3.2;
  final steps = <List<double>>[
    [56, 2], [54.6, 2], [59, 2], [57.6, 2], [62, 2], [60.6, 2], [65, 2], [63.6, 2], [zb + .6, 2],
  ];
  cs.addAll(buildLegs(cs.last.c, steps, amp: .45).candles); // 6..23 compression
  final lows = [_argLo(cs, 8, 9), _argLo(cs, 12, 13), _argLo(cs, 16, 17), _argLo(cs, 20, 21)];
  final o = cs.last.c;
  final rjI = cs.length;
  cs.add(Candle(o, zt - .6, o - 2.4, o - 2.1)); // 24 rejection inside the zone
  cs.addAll(buildLegs(cs.last.c, [[cs[lows[0]].l - 4, 4]], amp: 1.0).candles); // 25..28 fast drop
  return Lesson(
    id: 'pa-compression',
    title: 'Compression into a Zone',
    hook: 'How price arrives tells you what it will do. Compression builds the fuel for a reversal.',
    emoji: 'P7',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The supply zone',
        sub: 'Born from a strong drop',
        caption: 'Price dropped hard from here. The base of that drop is a supply zone: unfilled sell orders wait inside.',
        visible: 6,
        overlays: [
          Ann.zone(_d(zI), 30, zt, zb, C.red, text: 'SUPPLY', id: 'z', start: .3, end: .7),
        ],
      ),
      LessonStep(
        title: 'The approach',
        sub: 'Compression',
        caption: 'Price climbs back slowly: small overlapping candles, tiny steps. This is compression, not an impulse.',
        visible: 24,
        overlays: [
          Ann.path([for (final i in lows) Offset(_d(i), cs[i].l)], C.cyan, start: .3, end: .8),
          Ann.tag(14, cs[lows[1]].l - 5, 'COMPRESSION', C.cyan, start: .6, end: .85),
        ],
      ),
      LessonStep(
        title: 'Hidden liquidity',
        sub: 'Every step leaves stops',
        caption: 'Every small higher low collects buy stops under it. The slow climb is building a staircase of liquidity.',
        visible: 24,
        overlays: [
          for (final (k, i) in lows.indexed)
            Ann.ring(_d(i), cs[i].l, C.amber, start: .1 + k * .15, end: .3 + k * .15),
        ],
        checks: const [
          CheckItem('Small overlapping candles', CheckState.pass),
          CheckItem('Liquidity under each step', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Rejection',
        sub: 'Inside the zone',
        caption: 'Price reaches the supply zone and a strong bearish candle rejects it.',
        visible: 25,
        overlays: [
          Ann.zone(_d(zI), 30, zt, zb, C.red, text: 'SUPPLY', id: 'z', glow: true, grow: false, start: .1, end: .3),
          Ann.ring(_d(rjI), zt - .6, C.red, start: .4, end: .6),
        ],
      ),
      LessonStep(
        title: 'The domino',
        sub: 'Stops taken one by one',
        caption: 'The drop slices through every step, triggering the stops one after another. That is why the fall is faster than the climb.',
        visible: 29,
        overlays: [
          Ann.arrow(_d(rjI) + 1, zb - 2, 28, cs[lows[0]].l - 3, C.red, start: .2, end: .7),
        ],
      ),
      const LessonStep(
        title: 'Read the approach',
        sub: 'Impulse vs compression',
        caption: 'Big impulsive candles into a zone often break it. Slow compression into a zone often reverses from it.',
        visible: 29,
        checks: [
          CheckItem('Impulse into zone: likely break', CheckState.fail),
          CheckItem('Compression into zone: likely reversal', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Look at HOW price arrives at a zone, not only where.',
      'Compression: small overlapping candles and tiny higher lows (or lower highs).',
      'Each step stores stops; the reversal runs through them fast.',
      'An impulsive approach (big candles, no pullbacks) more often breaks the zone.',
    ],
    quiz: const QuizQ(
      'Price grinds up into a supply zone with small overlapping candles. What is most likely?',
      ['A strong breakout through the zone', 'A reversal that runs through the small lows', 'A sideways range forever', 'Nothing can be said'],
      1,
      'Compression builds liquidity under each small low and shows weak momentum. Zones reached this way tend to reject.',
    ),
  );
}

// ───────────────────────── P8 · Range deviation and reclaim ─────────────────────────
Lesson paRange() {
  final b = buildLegs(55, [
    [64, 4], // 0..3
    [52, 4], // 4..7
    [63.6, 4], // 8..11
    [52.4, 4], // 12..15
    [57, 3], // 16..18
  ], amp: .8);
  final cs = <Candle>[...b.candles];
  final rh = _hi(cs, 0, 18), rl = _lo(cs, 0, 18), eq = (rh + rl) / 2;
  cs.addAll(buildLegs(cs.last.c, [[rl + 1, 2]], amp: .6).candles); // 19..20
  final dI = cs.length;
  cs.add(Candle(rl + 1, rl + 1.3, rl - 3.4, rl - 2.4)); // 21 closes below the range
  final kI = cs.length;
  cs.add(Candle(rl - 2.4, rl + 2.6, rl - 2.8, rl + 2.2)); // 22 reclaim
  cs.addAll(buildLegs(rl + 2.2, [[rl + .9, 2]], amp: .5).candles); // 23..24 retest from above
  final tI = _argLo(cs, 23, 24);
  cs.addAll(buildLegs(cs.last.c, [
    [eq, 3], // 25..27
    [eq - 1.5, 1], // 28
    [rh + .3, 4], // 29..32
  ], amp: .8).candles);
  return Lesson(
    id: 'pa-range',
    title: 'Range Deviation and Reclaim',
    hook: 'Price leaves the range, fails, and comes back in. Now the target is the other side.',
    emoji: 'P8',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The range',
        sub: 'High and low',
        caption: 'Price swings between a range high and a range low. Liquidity rests beyond both edges.',
        visible: 19,
        overlays: [
          Ann.hline(0, 34, rh, C.red, text: 'range high', id: 'rh', start: .1, end: .4),
          Ann.hline(0, 34, rl, C.green, text: 'range low', id: 'rl', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Equilibrium',
        sub: 'The middle',
        caption: 'The middle of the range (EQ) splits it: above is expensive, below is cheap. Buy low in the range, sell high.',
        visible: 19,
        overlays: [
          Ann.hline(0, 34, eq, C.dim, text: 'EQ 50%', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'The deviation',
        sub: 'A close outside',
        caption: 'A candle closes below the range low. Breakdown sellers jump in and the buyers below get stopped out.',
        visible: 22,
        overlays: [
          Ann.candleHL(_d(dI), C.red, start: .3, end: .55),
          Ann.tag(_d(dI), rl - 7, 'DEVIATION', C.red, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The reclaim',
        sub: 'Back inside',
        caption: 'The very next candle closes back above the range low. The breakdown failed: the range low is reclaimed.',
        visible: 23,
        overlays: [
          Ann.candleHL(_d(kI), C.green, start: .3, end: .55),
          Ann.tag(_d(kI) + 1, rl + 6, 'RECLAIM', C.green, start: .5, end: .75),
        ],
        checks: const [
          CheckItem('Close outside the range', CheckState.pass),
          CheckItem('Close back inside', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'The entry',
        sub: 'Retest of the low',
        caption: 'Buy the retest of the range low from above. Stop below the deviation low.',
        visible: 25,
        overlays: [
          Ann.ring(_d(tI), cs[tI].l, C.green, start: .3, end: .5),
          Ann.hline(_d(dI), 34, rl - 4.2, C.amber, text: 'stop', start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The targets',
        sub: 'EQ, then range high',
        caption: 'Take some profit at EQ, then hold for the range high, where the liquidity on the other side rests.',
        visible: 33,
        overlays: [
          Ann.arrow(_d(tI) + 1, rl + 2, 32, rh - 1, C.green, start: .2, end: .7),
          Ann.ring(32, rh, C.green, start: .65, end: .85),
        ],
      ),
    ],
    keyPoints: const [
      'Mark the range high, range low and the middle (EQ).',
      'Deviation: a close outside the range. Reclaim: a close back inside.',
      'A reclaimed range low is a buy (a reclaimed range high is a sell).',
      'Stop beyond the deviation; targets are EQ, then the opposite edge.',
    ],
    quiz: const QuizQ(
      'Price closes below the range low, then the next candle closes back inside. What is the main target?',
      ['Lower lows', 'The range high', 'The deviation low', 'There is no trade'],
      1,
      'A failed breakdown (deviation and reclaim) sends price toward the other side of the range, where the opposite liquidity rests.',
    ),
  );
}

// ───────────────────────── P9 · Three pushes ─────────────────────────
Lesson paThreePush() {
  final b = buildLegs(40, [
    [56, 4], // 0..3 push 1
    [50, 3], // 4..6
    [61, 3], // 7..9 push 2
    [56, 3], // 10..12
    [64, 3], // 13..15 push 3
  ], amp: .8);
  final cs = <Candle>[...b.candles];
  final p1 = _argHi(cs, 0, 5), p2 = _argHi(cs, 7, 11), p3 = _argHi(cs, 13, 15);
  final hlI = _argLo(cs, 10, 13), hl = cs[hlI].l;
  final l2I = _argLo(cs, 4, 7);
  cs.addAll(buildLegs(cs.last.c, [
    [hl + 2, 2], // 16..17
    [cs[p3].h - 1.8, 2], // 18..19 failed fourth push: lower high
  ], amp: .6).candles);
  final lhI = _argHi(cs, 18, 19);
  final kI = cs.length;
  cs.add(Candle(cs.last.c, cs.last.c + .3, hl - 2.8, hl - 2.4)); // 20 CHoCH
  cs.addAll(buildLegs(hl - 2.4, [
    [hl - .5, 2], // 21..22 retest
    [cs[l2I].l - 3, 5], // 23..27
  ], amp: .7).candles);
  final rtI = _argHi(cs, 21, 22);
  return Lesson(
    id: 'pa-3push',
    title: 'Three Pushes: Exhaustion',
    hook: 'Each new high gains less. The third push is often the last.',
    emoji: 'P9',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Push 1 and 2',
        sub: 'The trend extends',
        caption: 'The trend makes a high, pulls back, and pushes to a new high. Normal so far.',
        visible: 10,
        overlays: [
          Ann.tag(_d(p1), cs[p1].h + 4, '1', C.amber, start: .2, end: .4),
          Ann.tag(_d(p2), cs[p2].h + 4, '2', C.amber, start: .4, end: .6),
        ],
      ),
      LessonStep(
        title: 'Push 3',
        sub: 'Less and less',
        caption: 'A third push makes a new high, but by less than before. Each push gains less: momentum is fading.',
        visible: 16,
        overlays: [
          Ann.tag(_d(p3), cs[p3].h + 4, '3', C.amber, start: .2, end: .4),
          Ann.path([Offset(_d(p1), cs[p1].h), Offset(_d(p2), cs[p2].h), Offset(_d(p3), cs[p3].h)], C.amber, start: .4, end: .8),
        ],
        checks: const [
          CheckItem('Three pushes', CheckState.pass),
          CheckItem('Shrinking extensions', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'No fourth push',
        sub: 'Buyers are tired',
        caption: 'The next rally cannot make a new high. Exhaustion is a warning, not yet a signal.',
        visible: 20,
        overlays: [
          Ann.ring(_d(lhI), cs[lhI].h, C.red, start: .2, end: .4),
          Ann.hline(_d(hlI), 30, hl, C.red, text: 'last higher low', start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'The confirmation',
        sub: 'CHoCH',
        caption: 'A candle closes below the last higher low. Structure changes character: now the reversal is confirmed.',
        visible: 21,
        overlays: [
          Ann.candleHL(_d(kI), C.red, start: .3, end: .55),
          Ann.tag(_d(kI) - 2, hl - 6, 'CHoCH', C.red, start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'Sell the retest',
        sub: 'Entry',
        caption: 'Price retests the broken low from below and fails. Sell, stop above the third push.',
        visible: 23,
        overlays: [
          Ann.ring(_d(rtI), cs[rtI].h, C.red, start: .3, end: .5),
          Ann.hline(_d(p3), 30, cs[p3].h + 1, C.amber, text: 'stop', start: .5, end: .75),
        ],
      ),
      LessonStep(
        title: 'The target',
        sub: 'Start of push 2',
        caption: 'Exhaustion moves often return to where the second push began.',
        visible: 28,
        overlays: [
          Ann.hline(_d(l2I), 30, cs[l2I].l, C.green, text: 'push 2 origin', start: .1, end: .4),
          Ann.arrow(_d(rtI) + 1, hl - 2, 27, cs[l2I].l - 1, C.red, start: .3, end: .8),
        ],
      ),
    ],
    keyPoints: const [
      'Three pushes to new highs, each gaining less, warns of exhaustion.',
      'Exhaustion is a warning; the CHoCH is the signal.',
      'Enter on the retest of the broken low; stop above the third push.',
      'Target the start of the second push.',
    ],
    quiz: const QuizQ(
      'You see three pushes up, each smaller. What do you wait for before selling?',
      ['A fourth push', 'A close below the last higher low (CHoCH)', 'Nothing: sell the third push top', 'A bullish candle'],
      1,
      'Shrinking pushes only warn. The CHoCH confirms that sellers have taken control.',
    ),
  );
}
