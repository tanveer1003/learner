import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'models.dart';

// Price Action strategies: swing (pa-swing-*) and scalp (pa-scalp-*).
// Teaching text: assets/teaching/pa_strategies.json.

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

// ── SWING 1: trend pullback to a flip zone ─────────────────────────
Lesson paSwingPullback() {
  final b = buildLegs(40, [
    [50, 5], // 0..4
    [45, 3], // 5..7
    [56, 4], // 8..11 resistance
    [50.5, 3], // 12..14
    [63, 4], // 15..18 breakout
    [57.8, 4], // 19..22 pullback
  ], amp: .8);
  final cs = <Candle>[...b.candles];
  final rI = _argHi(cs, 8, 13), r = cs[rI].h;
  final hhI = _argHi(cs, 15, 20), hh = cs[hhI].h;
  final hl1 = _argLo(cs, 4, 9), hl2 = _argLo(cs, 11, 16);
  final pI = cs.length; // 23 rejection candle
  final o = cs.last.c;
  cs.add(Candle(o, o + 1.1, r - 1.6, o + .9));
  cs.addAll(buildLegs(cs.last.c, [[hh - 1, 2], [hh - 2.6, 2], [hh + 7, 6]], amp: .8).candles);
  final n = cs.length, end = n + 2.0;
  final stop = cs[pI].l - .9, entry = cs[pI].c;
  return Lesson(
    id: 'pa-swing-pullback',
    title: 'Swing: Trend Pullback to a Flip Zone',
    hook: 'Buy the dip in an uptrend, at the level that used to be resistance.',
    emoji: 'S1',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Trend first',
        sub: 'Daily chart',
        caption: 'On the daily chart price makes higher highs and higher lows. Swing trades go WITH this trend.',
        visible: 19,
        overlays: [
          Ann.tag(_d(hl1), cs[hl1].l - 3, 'HL', C.green, start: .1, end: .3),
          Ann.tag(_d(hl2), cs[hl2].l - 3, 'HL', C.green, start: .3, end: .5),
          Ann.tag(_d(hhI), hh + 3, 'HH', C.green, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'Flip zone',
        sub: 'Old resistance',
        caption: 'Price broke above the old resistance. Broken resistance often becomes support: the flip zone.',
        visible: 19,
        overlays: [
          Ann.zone(_d(rI), end, r, r - 1.8, C.teal, text: 'FLIP ZONE', start: .2, end: .6, glow: true),
        ],
      ),
      LessonStep(
        title: 'Wait',
        sub: 'No chasing',
        caption: 'Do not buy the top of the breakout. Wait for price to pull back into the flip zone.',
        visible: 23,
        overlays: [
          Ann.arrow(_d(hhI) + .5, hh - 1, 22, r + 2, C.amber, start: .2, end: .7),
        ],
      ),
      LessonStep(
        title: 'Trigger',
        sub: 'Rejection candle',
        caption: 'A candle wicks into the zone and closes strongly back above it. Buyers defended the level: that is the entry.',
        visible: 24,
        overlays: [
          Ann.candleHL(_d(pI), C.green, start: .2, end: .5),
          Ann.tag(_d(pI), cs[pI].l - 3, 'ENTRY', C.green, start: .5, end: .7),
        ],
        checks: const [
          CheckItem('Daily uptrend', CheckState.pass),
          CheckItem('Pullback into flip zone', CheckState.pass),
          CheckItem('Rejection candle closed', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Stop and targets',
        sub: 'Plan the trade',
        caption: 'Stop below the rejection wick. First target: the previous high. Second: let the trend run.',
        visible: 24,
        overlays: [
          Ann.hline(_d(pI) - 1, end, stop, C.red, text: 'stop', start: .1, end: .4),
          Ann.hline(_d(pI) - 1, end, entry, C.cyan, text: 'entry', start: .2, end: .5),
          Ann.hline(_d(hhI), end, hh, C.green, text: 'TP1 prior high', start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Hold for days',
        sub: 'Trail the stop',
        caption: 'Swing trades last days to weeks. After TP1, move the stop under each new higher low and let the trend pay.',
        visible: n,
        overlays: [
          Ann.arrow(_d(pI) + 1, entry + 1, _d(n - 1), cs[n - 1].c + 1, C.green, start: .1, end: .6),
          Ann.tag(_d(n - 3), cs[n - 1].h + 3, 'TREND PAYS', C.green, start: .6, end: .8),
        ],
      ),
    ],
    keyPoints: const [
      'Trade in the direction of the daily trend.',
      'Broken resistance becomes support: the flip zone.',
      'Wait for the pullback and a rejection candle; never chase the breakout.',
      'Stop below the wick, TP1 at the prior high, trail under higher lows.',
    ],
    quiz: const QuizQ(
      'Price broke resistance in an uptrend and is now pulling back. Where is the swing buy?',
      ['At the top of the breakout candle', 'In the flip zone (old resistance), after a rejection candle', 'Below the last higher low', 'Anywhere, the trend is up'],
      1,
      'Old resistance tends to become support. Waiting for price to return there and reject gives a small stop and a big target.',
    ),
  );
}

// ── SWING 2: base breakout and retest ──────────────────────────────
Lesson paSwingBreakout() {
  final b = buildLegs(42, [
    [55, 6], // 0..5
    [51, 2], // 6..7
    [54.6, 2], // 8..9
    [51.2, 2], // 10..11
    [54.8, 2], // 12..13
    [51.5, 2], // 14..15
    [54, 2], // 16..17
  ], amp: .6);
  final cs = <Candle>[...b.candles];
  final top = _hi(cs, 5, 17), bot = _lo(cs, 6, 17);
  final bI = cs.length; // 18
  cs.add(Candle(54, top + 3.2, 53.7, top + 2.8));
  cs.addAll(buildLegs(cs.last.c, [[top + 3.8, 1], [top + .5, 3]], amp: .5).candles); // 19..22
  final tI = _argLo(cs, 19, 22);
  final rv = cs.length;
  cs.addAll(buildLegs(cs.last.c, [
    [top + 7, 3],
    [top + 4.5, 2],
    [top + 11, 3],
    [top + 8.5, 2],
    [top + 15, 3],
  ], amp: .7).candles);
  final n = cs.length, end = n + 2.0;
  final h1 = _argLo(cs, rv + 3, rv + 5), h2 = _argLo(cs, rv + 8, rv + 10);
  final stop = cs[tI].l - 1.6;
  return Lesson(
    id: 'pa-swing-breakout',
    title: 'Swing: Base Breakout and Retest',
    hook: 'A long, tight base stores energy. Catch the breakout on the retest and ride it.',
    emoji: 'S2',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The base',
        sub: 'Energy builds',
        caption: 'After a rally, price moves sideways in a tight base. Buyers keep absorbing every dip.',
        visible: 18,
        overlays: [
          Ann.zone(5, 18, top, bot, C.amber, text: 'BASE', start: .2, end: .6),
        ],
      ),
      LessonStep(
        title: 'Breakout',
        sub: 'Close above',
        caption: 'A big candle closes clearly above the base. The stored energy is released.',
        visible: 19,
        overlays: [
          Ann.candleHL(_d(bI), C.green, start: .2, end: .5),
          Ann.hline(5, end, top, C.teal, text: 'base top', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Retest',
        sub: 'Holds above',
        caption: 'Price comes back to test the base top from above and holds. The old ceiling is now a floor.',
        visible: 23,
        overlays: [
          Ann.ring(_d(tI), cs[tI].l, C.green, start: .3, end: .6),
          Ann.tag(_d(tI), cs[tI].l - 3, 'RETEST HOLDS', C.green, start: .5, end: .8),
        ],
      ),
      LessonStep(
        title: 'Entry and stop',
        sub: 'Below the retest',
        caption: 'Buy as the retest holds. The stop goes below the retest low, back inside the base.',
        visible: 23,
        overlays: [
          Ann.hline(_d(tI) - 1, end, stop, C.red, text: 'stop', start: .2, end: .5),
        ],
        checks: const [
          CheckItem('Tight base', CheckState.pass),
          CheckItem('Strong close above', CheckState.pass),
          CheckItem('Retest held', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Trail the stop',
        sub: 'Higher lows',
        caption: 'As the trend climbs, move the stop up under each new higher low. You lock in profit without guessing the top.',
        visible: n,
        overlays: [
          Ann.hline(_d(h1) - 1, end, cs[h1].l - .6, C.amber, text: 'stop 2', start: .2, end: .4),
          Ann.hline(_d(h2) - 1, end, cs[h2].l - .6, C.amber, text: 'stop 3', start: .5, end: .7),
          Ann.tag(_d(h1), cs[h1].l - 3, 'HL', C.green, start: .2, end: .4),
          Ann.tag(_d(h2), cs[h2].l - 3, 'HL', C.green, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Patience twice',
        caption: 'Patience to wait for the retest, and patience to hold while the trailing stop does the work.',
        visible: n,
        checks: const [
          CheckItem('Enter on the retest', CheckState.pass),
          CheckItem('Exit only when the trail is hit', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A long, tight base after a rally often breaks upward.',
      'Wait for a strong close above, then the retest of the base top.',
      'Stop below the retest low; trail it under each higher low.',
      'Swing traders hold days to weeks and let the trend do the work.',
    ],
    quiz: const QuizQ(
      'You are in a swing trade and price makes a new higher low. What do you do with the stop?',
      ['Leave it at the original level forever', 'Move it up under the new higher low', 'Remove it', 'Move it above the current price'],
      1,
      'Trailing the stop under each higher low locks in profit while letting the trend continue.',
    ),
  );
}

// ── SWING 3: bull flag continuation ────────────────────────────────
Lesson paSwingFlag() {
  final cs = <Candle>[
    ...buildLegs(44, [[47, 3]], amp: .7).candles, // 0..2
  ];
  final p0 = cs.length;
  cs.addAll(buildLegs(47, [[62, 5]], amp: .35).candles); // 3..7 the pole
  final pe = _argHi(cs, p0, cs.length - 1), ph = cs[pe].h;
  final f0 = cs.length;
  cs.addAll(buildLegs(cs.last.c, [[60, 2], [61, 1], [58.8, 2], [59.8, 1], [57.8, 2]], amp: .45).candles); // 8..15
  final fe = cs.length - 1;
  final lhI = _argHi(cs, f0 + 2, f0 + 5), lh = cs[lhI].h;
  final fl1 = _argLo(cs, f0, f0 + 2), fl2 = _argLo(cs, fe - 1, fe);
  final bI = cs.length; // 16 breakout
  final slope = (lh - ph) / (lhI - pe);
  double topAt(double x) => ph + slope * (x - pe);
  final bo = cs.last.c;
  cs.add(Candle(bo, topAt(_d(bI)) + 2.6, bo - .2, topAt(_d(bI)) + 2.2));
  final pole = ph - cs[p0].o;
  final target = cs[fl2].l + pole;
  cs.addAll(buildLegs(cs.last.c, [[cs.last.c + 2.5, 2], [cs.last.c + 1.2, 1], [target + .5, 5]], amp: .6).candles);
  final n = cs.length, end = n + 2.0;
  final bSlope = (cs[fl2].l - cs[fl1].l) / (fl2 - fl1);
  double botAt(double x) => cs[fl1].l + bSlope * (x - fl1);
  return Lesson(
    id: 'pa-swing-flag',
    title: 'Swing: Bull Flag Continuation',
    hook: 'A sharp rally, a calm drift down, then the next leg up. The flag tells you where.',
    emoji: 'S3',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The pole',
        sub: 'Strong impulse',
        caption: 'Price rallies hard in a few big candles. This sharp move is the flagpole.',
        visible: f0,
        overlays: [
          Ann.arrow(_d(p0), cs[p0].o, _d(pe), ph, C.green, start: .2, end: .6),
          Ann.tag(_d(pe) - 2, ph + 3, 'POLE', C.green, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'The flag',
        sub: 'Calm pullback',
        caption: 'Price drifts down slowly in a small channel with small candles. Sellers are weak; buyers are resting.',
        visible: bI,
        overlays: [
          Ann.path([Offset(_d(pe), ph), Offset(_d(bI) + .5, topAt(_d(bI) + .5))], C.amber, start: .1, end: .5),
          Ann.path([Offset(_d(fl1), cs[fl1].l), Offset(_d(bI) + .5, botAt(_d(bI) + .5))], C.amber, start: .3, end: .7),
          Ann.tag(_d(f0) + 3, topAt(_d(f0) + 3) + 3, 'FLAG', C.amber, start: .6, end: .8),
        ],
      ),
      LessonStep(
        title: 'Breakout',
        sub: 'Out of the flag',
        caption: 'A strong candle closes above the flag top line. The trend is resuming.',
        visible: bI + 1,
        overlays: [
          Ann.candleHL(_d(bI), C.green, start: .2, end: .5),
          Ann.tag(_d(bI), cs[bI].h + 3, 'ENTRY', C.green, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Stop',
        sub: 'Below the flag',
        caption: 'The stop goes below the flag low. If price falls back there, the pattern has failed.',
        visible: bI + 1,
        overlays: [
          Ann.hline(_d(f0), end, cs[fl2].l - .8, C.red, text: 'stop', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'Measured move',
        sub: 'Target = pole',
        caption: 'Project the pole height from the flag low. That is the classic target for the next leg.',
        visible: n,
        overlays: [
          Ann.arrow(_d(fl2), cs[fl2].l, _d(fl2), target, C.teal, start: .1, end: .4),
          Ann.hline(_d(fl2), end, target, C.green, text: 'target = pole', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Good flags are quiet',
        caption: 'Small candles, a shallow drift and a short flag. A deep, long or violent flag is not a bull flag.',
        visible: n,
        checks: const [
          CheckItem('Strong pole', CheckState.pass),
          CheckItem('Shallow, quiet flag', CheckState.pass),
          CheckItem('Close above the flag', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A bull flag is a strong pole followed by a small, quiet drift down.',
      'Enter on the close above the flag top line.',
      'Stop below the flag low.',
      'Target: the pole height projected from the flag low.',
    ],
    quiz: const QuizQ(
      'A pole rallied 15 points and the flag low is 58. What is the measured-move target?',
      ['62', '73', '58', '88'],
      1,
      'Project the pole height from the flag low: 58 + 15 = 73.',
    ),
  );
}

// ── SCALP 1: opening range breakout ────────────────────────────────
Lesson paScalpOrb() {
  final cs = <Candle>[
    ...buildLegs(52, [[54, 2], [50.6, 2], [53.8, 1], [51, 1]], amp: .5).candles, // 0..5 opening range
  ];
  final orH = _hi(cs, 0, 5), orL = _lo(cs, 0, 5);
  cs.addAll(buildLegs(cs.last.c, [[53, 2]], amp: .4).candles); // 6..7
  final bI = cs.length; // 8
  cs.add(Candle(53, orH + 1.6, 52.8, orH + 1.3));
  cs.addAll(buildLegs(cs.last.c, [[orH + .3, 2]], amp: .35).candles); // 9..10 retest
  final tI = _argLo(cs, 9, 10);
  final entry = cs[10].c, stop = cs[tI].l - .7, risk = entry - stop, tp = entry + 2 * risk;
  cs.addAll(buildLegs(cs.last.c, [[entry + 1.2, 1], [entry + .6, 1], [tp + 1, 3]], amp: .4).candles);
  final n = cs.length, end = n + 2.0;
  final hitI = cs.indexWhere((c) => c.h >= tp, 11);
  return Lesson(
    id: 'pa-scalp-orb',
    title: 'Scalp: Opening Range Breakout',
    hook: 'The first minutes of the session set a box. Trade the break, take quick profit, done.',
    emoji: 'C1',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Opening range',
        sub: 'First 30 minutes',
        caption: 'On a 5-minute chart, mark the high and low of the first 30 minutes of the session: the opening range.',
        visible: 6,
        overlays: [
          Ann.zone(0, 6, orH, orL, C.amber, text: 'OPENING RANGE', start: .2, end: .6),
        ],
      ),
      LessonStep(
        title: 'Breakout close',
        sub: 'Not just a wick',
        caption: 'A candle CLOSES above the range high. A wick alone is not enough.',
        visible: 9,
        overlays: [
          Ann.hline(0, end, orH, C.teal, text: 'OR high', start: .1, end: .3),
          Ann.candleHL(_d(bI), C.green, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Retest entry',
        sub: 'Small risk',
        caption: 'Price dips back to the range high and holds. Enter here: the stop can sit just inside the range.',
        visible: 11,
        overlays: [
          Ann.ring(_d(tI), cs[tI].l, C.green, start: .2, end: .5),
          Ann.hline(_d(tI) - 1, end, stop, C.red, text: 'stop', start: .4, end: .6),
          Ann.hline(_d(tI) - 1, end, entry, C.cyan, text: 'entry', start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'Fixed target',
        sub: '2R and out',
        caption: 'Scalps take a fixed target, here 2 times the risk. No hoping for a home run.',
        visible: 11,
        overlays: [
          Ann.hline(_d(tI) - 1, end, tp, C.green, text: 'TP 2R', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'Take it',
        sub: 'Minutes, not days',
        caption: 'Price reaches the target within a few candles. Close the trade and log it.',
        visible: n,
        overlays: [
          Ann.ring(_d(hitI), tp, C.green, start: .3, end: .6),
          Ann.tag(_d(hitI), tp + 3, '+2R', C.green, start: .5, end: .8),
        ],
      ),
      LessonStep(
        title: 'Scalping rules',
        sub: 'Speed needs rules',
        caption: 'Trade only the active hours, cap trades per day, and count fees and spread: on small targets they matter a lot.',
        visible: n,
        checks: const [
          CheckItem('Active session only', CheckState.pass),
          CheckItem('Max 3 trades a day', CheckState.pass),
          CheckItem('Fees and spread counted', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Mark the high and low of the first 30 minutes of the session.',
      'Wait for a candle to close outside the range, then enter on the retest.',
      'Stop just inside the range; fixed target of 1.5 to 2R.',
      'Scalps last minutes. Limit trades per day and count fees and spread.',
    ],
    quiz: const QuizQ(
      'In an opening range breakout, what confirms the breakout?',
      ['A wick above the range high', 'A candle closing above the range high', 'The first candle of the day', 'Price touching the range low'],
      1,
      'A close outside the range shows acceptance. Wicks alone are often stop runs.',
    ),
  );
}

// ── SCALP 2: range edge fade ───────────────────────────────────────
Lesson paScalpRange() {
  final cs = <Candle>[
    ...buildLegs(52, [[56, 3], [50, 3], [55.8, 3], [50.3, 3], [53, 2], [51, 2]], amp: .6).candles, // 0..15
  ];
  final rh = _hi(cs, 0, 15), rl = _lo(cs, 0, 15), mid = (rh + rl) / 2;
  final pI = cs.length; // 16
  final o = cs.last.c;
  cs.add(Candle(o, o + .9, rl + .1, o + .7));
  final entry = cs[pI].c, stop = rl - 1.1;
  cs.addAll(buildLegs(cs.last.c, [[mid + .4, 2], [rh - .3, 3]], amp: .45).candles);
  final n = cs.length, end = n + 2.0;
  final midI = cs.indexWhere((c) => c.h >= mid, pI + 1);
  return Lesson(
    id: 'pa-scalp-range',
    title: 'Scalp: Range Edge Fade',
    hook: 'In a quiet range, sell the top and buy the bottom, with tiny stops.',
    emoji: 'C2',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'A clean range',
        sub: 'Two tests each side',
        caption: 'Price bounces between a clear high and low, at least twice on each side. The market is balanced.',
        visible: 16,
        overlays: [
          Ann.hline(0, end, rh, C.red, text: 'range high', start: .1, end: .4),
          Ann.hline(0, end, rl, C.green, text: 'range low', start: .2, end: .5),
          Ann.hline(0, end, mid, C.dim, text: 'mid', start: .4, end: .6),
        ],
      ),
      LessonStep(
        title: 'Only at the edge',
        sub: 'Never the middle',
        caption: 'The middle of a range is random. Only act when price reaches an edge.',
        visible: 16,
        overlays: [
          Ann.zone(0, end, rl + 1.2, rl - .3, C.green, text: 'BUY ZONE', start: .2, end: .5),
          Ann.zone(0, end, rh + .3, rh - 1.2, C.red, text: 'SELL ZONE', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Rejection',
        sub: 'The trigger',
        caption: 'At the range low a candle rejects and closes up. Buy, with the stop just outside the range.',
        visible: 17,
        overlays: [
          Ann.candleHL(_d(pI), C.green, start: .2, end: .5),
          Ann.hline(_d(pI) - 1, end, stop, C.amber, text: 'stop', start: .4, end: .6),
        ],
      ),
      LessonStep(
        title: 'Two targets',
        sub: 'Mid, then the edge',
        caption: 'Take half at the middle, move the stop to entry, and hold the rest to the other edge.',
        visible: n,
        overlays: [
          Ann.ring(_d(midI), mid, C.green, start: .1, end: .4),
          Ann.tag(_d(midI), mid - 3, 'TP1', C.green, start: .3, end: .5),
          Ann.tag(_d(n - 1), rh + 2.5, 'TP2', C.green, start: .6, end: .8),
          Ann.hline(_d(pI) - 1, end, entry, C.cyan, text: 'entry', start: .1, end: .3),
        ],
      ),
      LessonStep(
        title: 'When to stop',
        sub: 'Ranges end',
        caption: 'If a candle closes outside the range and the next one stays out, the range is over. Stop fading it.',
        visible: n,
        checks: const [
          CheckItem('Close outside + acceptance', CheckState.fail),
          CheckItem('Switch to breakout mode', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Edges only',
        caption: 'Edge, rejection, tight stop, mid then edge. Small, repeatable trades.',
        visible: n,
        checks: const [
          CheckItem('At the edge', CheckState.pass),
          CheckItem('Rejection candle', CheckState.pass),
          CheckItem('Stop outside range', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A clean range has at least two touches on each side.',
      'Trade only the edges: buy the low, sell the high, never the middle.',
      'Stop just outside the range; TP1 at the middle, TP2 at the other edge.',
      'Stop fading once price closes outside and is accepted there.',
    ],
    quiz: const QuizQ(
      'Price is in the middle of a range. What does a range scalper do?',
      ['Buy, it might go up', 'Sell, it might go down', 'Nothing: wait for an edge', 'Double the position'],
      2,
      'The middle of a range has no edge. Only the boundaries give a small stop and a clear target.',
    ),
  );
}

// ── SCALP 3: momentum micro-pullback ───────────────────────────────
Lesson paScalpMomentum() {
  final cs = <Candle>[
    ...buildLegs(50, [[51, 3], [49.8, 2], [50.6, 2]], amp: .4).candles, // 0..6 quiet
  ];
  final i0 = cs.length; // 7
  cs.addAll(const [
    Candle(50.6, 53.4, 50.4, 53.2),
    Candle(53.2, 56.2, 53.0, 55.9),
    Candle(55.9, 58.6, 55.6, 58.3),
  ]);
  final p0 = cs.length; // 10
  cs.addAll(const [
    Candle(58.3, 58.5, 57.3, 57.6),
    Candle(57.6, 57.9, 56.9, 57.2),
  ]);
  final pbH = _hi(cs, p0, p0 + 1), pbL = _lo(cs, p0, p0 + 1);
  final tI = cs.length; // 12
  cs.add(const Candle(57.2, 60.2, 57.1, 59.9));
  final stop = pbL - .4, risk = pbH - stop, tp = pbH + 1.5 * risk;
  cs.addAll(buildLegs(59.9, [[tp + .3, 2], [tp - 1, 1], [tp - .4, 1]], amp: .3).candles);
  final n = cs.length, end = n + 2.0;
  return Lesson(
    id: 'pa-scalp-momentum',
    title: 'Scalp: Momentum Micro-Pullback',
    hook: 'Never chase the big candle. Buy the first small pause, as it breaks.',
    emoji: 'C3',
    accent: C.teal,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Impulse',
        sub: 'Big bodies',
        caption: 'Out of a quiet market, three big green candles appear. Momentum has arrived.',
        visible: p0,
        overlays: [
          Ann.arrow(_d(i0), 50.5, _d(i0 + 2), 58.6, C.green, start: .2, end: .6),
          Ann.tag(_d(i0) - 1, 61, 'MOMENTUM', C.green, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'Do not chase',
        sub: 'Wait one breath',
        caption: 'Buying the top of the third candle means a wide stop and buying where others take profit. Wait.',
        visible: p0,
        overlays: [
          Ann.ring(_d(i0 + 2), 58.6, C.red, start: .2, end: .5),
          Ann.tag(_d(i0 + 2), 61.5, 'NOT HERE', C.red, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Micro-pullback',
        sub: 'Small and shallow',
        caption: 'One or two small red candles pause the move. Small bodies mean sellers are weak.',
        visible: tI,
        overlays: [
          Ann.zone(_d(p0) - .4, _d(p0) + 1.4, pbH, pbL, C.amber, text: 'PAUSE', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'Trigger',
        sub: 'Break of the pause',
        caption: 'Enter when price breaks above the high of the pause. Stop under the pause low.',
        visible: tI + 1,
        overlays: [
          Ann.hline(_d(p0), end, pbH, C.cyan, text: 'entry', start: .1, end: .3),
          Ann.hline(_d(p0), end, stop, C.red, text: 'stop', start: .2, end: .4),
          Ann.candleHL(_d(tI), C.green, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Quick exit',
        sub: '1.5R',
        caption: 'Take profit at 1.5 times the risk. Momentum scalps are fast: in, paid, out.',
        visible: n,
        overlays: [
          Ann.hline(_d(p0), end, tp, C.green, text: 'TP 1.5R', start: .1, end: .4),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'One shot',
        caption: 'Take the first pullback only. The second and third pullbacks fail more often as momentum fades.',
        visible: n,
        checks: const [
          CheckItem('Fresh impulse', CheckState.pass),
          CheckItem('Small first pullback', CheckState.pass),
          CheckItem('Third pullback', CheckState.fail),
        ],
      ),
    ],
    keyPoints: const [
      'Momentum = several big-bodied candles in one direction.',
      'Never buy the impulse candle itself; wait for the first small pause.',
      'Enter on the break of the pause high; stop under the pause low.',
      'Take 1.5 to 2R quickly. Only trade the first pullback.',
    ],
    quiz: const QuizQ(
      'After three big green candles, price pauses with two small red candles. Where is the entry?',
      ['Now, at market', 'When price breaks above the high of the small pause', 'Below the low of the impulse', 'At the top of the first big candle'],
      1,
      'The break of the pause high shows buyers are back, and the pause low gives a tight stop.',
    ),
  );
}
