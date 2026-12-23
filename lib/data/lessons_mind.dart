import 'dart:math' as math;

import '../core/theme.dart';
import 'models.dart';

// Trading Psychology (psy-*), Candle Psychology (cp-*) and Trap Trading (tr-*).
// Teaching text: assets/teaching/mind.json.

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

// ════════════════════ TRADING PSYCHOLOGY ════════════════════

Lesson psyFomo() {
  final cs = <Candle>[
    ...buildLegs(52, [[56, 3], [51, 3], [55.8, 3], [52, 2]], amp: .6).candles, // 0..10
  ];
  final r = _hi(cs, 0, 10);
  cs.addAll(buildLegs(52, [[r + 2, 2], [r + 5, 2], [r + 8, 2]], amp: .6).candles); // 11..16
  final fI = cs.length; // 17 the FOMO candle
  final fo = cs.last.c;
  cs.add(Candle(fo, fo + 3.8, fo - .2, fo + 3.5));
  final fomoStop = fo - .8, top = cs[fI].h;
  cs.addAll(buildLegs(cs.last.c, [[r + 3, 2], [r + .5, 3]], amp: .6).candles); // 18..22
  final rtI = _argLo(cs, 18, 22);
  cs.addAll(buildLegs(cs.last.c, [[r + 6, 2], [r + 5, 1], [top + 3, 5]], amp: .7).candles);
  final n = cs.length, end = n + 2.0;
  final hitI = cs.indexWhere((c) => c.l <= fomoStop, fI + 1);
  return Lesson(
    id: 'psy-fomo',
    title: 'FOMO: Chasing the Move',
    hook: 'The fear of missing out makes you buy the top. Patience buys the same move cheaper.',
    emoji: '01',
    accent: C.pink,
    candles: cs,
    steps: [
      LessonStep(
        title: 'You missed it',
        sub: 'The itch',
        caption: 'Price breaks out and runs without you. Every green candle makes the urge to jump in stronger.',
        visible: fI,
        overlays: [
          Ann.hline(0, end, r, C.teal, text: 'breakout level', start: .1, end: .4),
          Ann.tag(14, r + 10, 'MISSED IT', C.amber, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'The FOMO buy',
        sub: 'At the top',
        caption: 'A huge green candle appears and the trader buys at its top, far from any level, with a nervous stop.',
        visible: fI + 1,
        overlays: [
          Ann.candleHL(_d(fI), C.red, start: .1, end: .3),
          Ann.tag(_d(fI), top + 3, 'FOMO BUY', C.red, start: .3, end: .5),
          Ann.hline(_d(fI) - 1, end, fomoStop, C.red, text: 'FOMO stop', start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'Shaken out',
        sub: 'Normal pullback',
        caption: 'A normal pullback hits the FOMO stop. The trader loses, right before the move continues.',
        visible: rtI + 1,
        overlays: [
          Ann.ring(_d(hitI), fomoStop, C.red, start: .2, end: .5),
          Ann.tag(_d(hitI) + 1, fomoStop - 3, 'STOPPED', C.red, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'The planned buy',
        sub: 'At the level',
        caption: 'The patient trader waited for the pullback to the breakout level and bought there, with a small stop below it.',
        visible: rtI + 2,
        overlays: [
          Ann.ring(_d(rtI), cs[rtI].l, C.green, start: .2, end: .5),
          Ann.tag(_d(rtI), cs[rtI].l - 3, 'PLANNED BUY', C.green, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Same move',
        sub: 'Two results',
        caption: 'Same market, same move. One trader lost to impatience; the other got a better price and a smaller risk.',
        visible: n,
        overlays: [
          Ann.arrow(_d(rtI) + 1, cs[rtI].l + 2, _d(n - 1), cs[n - 1].c + 1, C.green, start: .1, end: .6),
        ],
        checks: const [
          CheckItem('FOMO buyer: -1R', CheckState.fail),
          CheckItem('Patient buyer: +3R', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'No setup, no trade',
        caption: 'A missed move costs nothing. A chased move costs money. There is always another setup.',
        visible: n,
        checks: const [
          CheckItem('Entry at a level', CheckState.pass),
          CheckItem('Entry because of a feeling', CheckState.fail),
        ],
      ),
    ],
    keyPoints: const [
      'FOMO makes you enter late, far from any level, with a bad stop.',
      'Big green candles feel urgent; they are usually where others take profit.',
      'Wait for the pullback to the level; enter with a plan.',
      'A missed trade costs nothing. Another setup always comes.',
    ],
    quiz: const QuizQ(
      'Price has rallied hard and you missed the entry. What is the professional response?',
      ['Buy now before it goes higher', 'Wait for a pullback to a level, or skip it', 'Short it because it went up too much', 'Buy double size to catch up'],
      1,
      'Chasing means a bad price and a bad stop. Wait for a planned entry, or let it go.',
    ),
  );
}

Lesson psyRevenge() {
  final b = buildLegs(55, [
    [58, 2], // 0..1
    [53, 3], // 2..4
    [57.5, 2], // 5..6
    [52.5, 2], // 7..8
    [57, 2], // 9..10
    [53.5, 2], // 11..12
    [56.5, 2], // 13..14
    [54, 2], // 15..16
  ], amp: .7);
  final cs = <Candle>[...b.candles];
  final e = b.ends; // swing points
  final chopEnd = cs.length;
  cs.addAll(buildLegs(cs.last.c, [[51.5, 3], [53, 1], [64, 6]], amp: .7).candles);
  final n = cs.length;
  final sl = _argLo(cs, chopEnd, chopEnd + 3);
  return Lesson(
    id: 'psy-revenge',
    title: 'Revenge Trading and Tilt',
    hook: 'One loss is normal. Trying to win it back right now is how accounts blow up.',
    emoji: '02',
    accent: C.pink,
    candles: cs,
    steps: [
      LessonStep(
        title: 'A normal loss',
        sub: 'Part of the game',
        caption: 'The trader buys a push up, and price drops to the stop. A planned 1R loss: completely normal.',
        visible: e[3] + 1,
        overlays: [
          Ann.ring(_d(e[2]), cs[e[2]].h, C.cyan, start: .1, end: .3),
          Ann.tag(_d(e[3]), cs[e[3]].l - 3, 'LOSS -1R', C.amber, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'The urge',
        sub: 'Win it back',
        caption: 'Angry, the trader instantly sells the bottom with double size to win it back. No setup, just emotion.',
        visible: e[4] + 1,
        overlays: [
          Ann.ring(_d(e[3]), cs[e[3]].l, C.red, start: .1, end: .3),
          Ann.tag(_d(e[4]), cs[e[4]].h + 3, 'REVENGE 2x: -2R', C.red, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Tilt',
        sub: 'Bigger and faster',
        caption: 'Now down 3R, the trader buys the top with triple size. Choppy market, no plan, bigger risk.',
        visible: e[5] + 1,
        overlays: [
          Ann.ring(_d(e[4]), cs[e[4]].h, C.red, start: .1, end: .3),
          Ann.tag(_d(e[5]), cs[e[5]].l - 3, 'TILT 3x: -3R', C.red, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'The damage',
        sub: 'One bad hour',
        caption: 'One normal loss became a minus 6R day. Weeks of good trading erased by one emotional hour.',
        visible: chopEnd,
        overlays: [
          Ann.zone(_d(e[2]) - .5, _d(chopEnd) - .5, _hi(cs, 0, chopEnd - 1) + .5, _lo(cs, 0, chopEnd - 1) - .5, C.red,
              text: 'DAY: -6R', start: .2, end: .6, dim: .6),
        ],
        checks: const [
          CheckItem('Trade 1: planned', CheckState.pass),
          CheckItem('Trades 2-3: revenge', CheckState.fail),
        ],
      ),
      LessonStep(
        title: 'Circuit breaker',
        sub: 'Daily loss limit',
        caption: 'Set a hard rule before the day: after 2 losses or -2R, close the platform. The rule decides, not the mood.',
        visible: chopEnd,
        checks: const [
          CheckItem('Max loss a day: -2R', CheckState.pass),
          CheckItem('2 losses in a row: stop', CheckState.pass),
          CheckItem('Size never grows after a loss', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Come back fresh',
        sub: 'Next session',
        caption: 'With a calm mind, the next clean setup appears. A rested trader can see it and take it at normal size.',
        visible: n,
        overlays: [
          Ann.ring(_d(sl), cs[sl].l, C.green, start: .1, end: .4),
          Ann.tag(_d(sl), cs[sl].l - 3, 'CLEAN SETUP', C.green, start: .3, end: .6),
          Ann.arrow(_d(sl) + 1, cs[sl].l + 2, _d(n - 1), cs[n - 1].c, C.green, start: .4, end: .9),
        ],
      ),
    ],
    keyPoints: const [
      'Losses are normal; reacting to them emotionally is the danger.',
      'Revenge trades have no setup, bigger size and worse timing.',
      'Use a daily loss limit, such as 2 losses or -2R, then stop.',
      'Never increase size after a loss.',
    ],
    quiz: const QuizQ(
      'You just took two losses in a row. According to a good trading plan, what now?',
      ['Double size to win it back', 'Stop trading for the day', 'Switch to a faster timeframe', 'Remove your stop loss'],
      1,
      'A daily loss limit protects you from tilt. Come back fresh tomorrow.',
    ),
  );
}

Lesson psyFearGreed() {
  final cs = <Candle>[
    ...buildLegs(60, [[50.8, 6]], amp: .7).candles, // 0..5
  ];
  final eI = cs.length; // 6 entry candle
  final o = cs.last.c;
  cs.add(Candle(o, o + 1.2, 49.2, o + 1.0));
  final entry = cs[eI].c, stop = cs[eI].l - .8, risk = entry - stop, tp = entry + 2 * risk;
  cs.addAll(buildLegs(entry, [[entry + .55 * (tp - entry) + .8, 3], [entry + .9, 2]], amp: .5).candles); // dip
  final dI = _argLo(cs, eI + 3, cs.length - 1);
  cs.addAll(buildLegs(cs.last.c, [[tp + .6, 4]], amp: .5).candles);
  final tI = cs.indexWhere((c) => c.h >= tp, dI);
  final gI = cs.length - 1;
  cs.addAll(buildLegs(cs.last.c, [[tp + .2, 1], [entry - 1.0, 6]], amp: .6).candles);
  final n = cs.length, end = n + 2.0;
  return Lesson(
    id: 'psy-fear-greed',
    title: 'Fear and Greed: Managing Winners',
    hook: 'Fear cuts your winners short. Greed turns them into losers. The plan beats both.',
    emoji: '03',
    accent: C.pink,
    candles: cs,
    steps: [
      LessonStep(
        title: 'A good trade',
        sub: 'Plan first',
        caption: 'A clean buy at support. Before entering, the stop and the 2R target are set.',
        visible: eI + 1,
        overlays: [
          Ann.candleHL(_d(eI), C.green, start: .1, end: .3),
          Ann.hline(_d(eI) - 1, end, stop, C.red, text: 'stop', start: .3, end: .5),
          Ann.hline(_d(eI) - 1, end, entry, C.cyan, text: 'entry', start: .4, end: .6),
          Ann.hline(_d(eI) - 1, end, tp, C.green, text: 'target 2R', start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'The dip',
        sub: 'Fear arrives',
        caption: 'Price rallies, then dips back toward entry. The profit shrinks and fear says: get out before it is gone.',
        visible: dI + 1,
        overlays: [
          Ann.ring(_d(dI), cs[dI].l, C.amber, start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'Fear exit',
        sub: 'Winner cut short',
        caption: 'The fearful trader closes for a tiny profit. Nothing in the plan said to exit: the stop was never touched.',
        visible: dI + 1,
        overlays: [
          Ann.tag(_d(dI), cs[dI].l - 3, 'FEAR EXIT +0.2R', C.amber, start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'Target hit',
        sub: 'The plan works',
        caption: 'Price reaches the target. The trader who followed the plan banks +2R.',
        visible: gI + 1,
        overlays: [
          Ann.ring(_d(tI), tp, C.green, start: .2, end: .5),
          Ann.tag(_d(tI), tp + 3, 'PLAN: +2R', C.green, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Greed',
        sub: 'Gave it back',
        caption: 'The greedy trader ignored the target, hoping for more. Price turned, and the winner became a loss.',
        visible: n,
        overlays: [
          Ann.arrow(_d(gI) + 1, tp, _d(n - 1), cs[n - 1].c, C.red, start: .1, end: .6),
          Ann.tag(_d(n - 2), entry - 4, 'GREED: -0.3R', C.red, start: .5, end: .8),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Let the plan decide',
        caption: 'Set stop and target before entry, then let price hit one of them. Your feelings are not part of the plan.',
        visible: n,
        checks: const [
          CheckItem('Fear exit: +0.2R', CheckState.fail),
          CheckItem('Plan: +2R', CheckState.pass),
          CheckItem('Greed: -0.3R', CheckState.fail),
        ],
      ),
    ],
    keyPoints: const [
      'Fear makes you close winners early; greed makes you hold past the target.',
      'Decide stop and target before you enter.',
      'If the stop is not hit, the trade idea is still valid.',
      'Taking partial profit at 1R and moving the stop to entry calms both emotions.',
    ],
    quiz: const QuizQ(
      'Your trade is in profit but dips back toward entry. The stop was not hit. What does the plan say?',
      ['Close now to lock in something', 'Hold: the stop and target decide', 'Add more size', 'Move the target further away'],
      1,
      'A dip inside your plan is normal noise. Exiting out of fear cuts winners short.',
    ),
  );
}

Lesson psyPlan() {
  final b = buildLegs(42, [[55, 5], [50, 3], [60, 4], [55.2, 4]], amp: .7); // 0..15
  final cs = <Candle>[...b.candles];
  final rI = _argHi(cs, 3, 6), r = cs[rI].h;
  final eI = cs.length; // 16
  final o = cs.last.c;
  cs.add(Candle(o, o + 2.2, o - .5, o + 2.0));
  final entry = cs[eI].c, stop = _lo(cs, 12, eI) - .7, risk = entry - stop, tp = entry + 2 * risk;
  cs.addAll(buildLegs(entry, [[entry + 2.4, 2], [entry + 1.2, 1], [tp + 1, 4]], amp: .6).candles);
  final n = cs.length, end = n + 2.0;
  final tI = cs.indexWhere((c) => c.h >= tp, eI + 1);
  return Lesson(
    id: 'psy-plan',
    title: 'Discipline: Plan, Risk and Journal',
    hook: 'Pros decide everything before price arrives. Then they just execute.',
    emoji: '04',
    accent: C.pink,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Plan in advance',
        sub: 'Before price arrives',
        caption: 'The plan is written while price is still far away: the zone, the trigger, the stop and the target.',
        visible: 13,
        overlays: [
          Ann.zone(_d(rI), end, r, r - 1.8, C.teal, text: 'PLANNED ZONE', start: .2, end: .6),
        ],
      ),
      LessonStep(
        title: 'Entry rules',
        sub: 'A checklist',
        caption: 'Price is in the zone. The checklist says wait for the trigger candle. Not there yet.',
        visible: eI,
        checks: const [
          CheckItem('Trend up', CheckState.pass),
          CheckItem('Price in the zone', CheckState.pass),
          CheckItem('Trigger candle', CheckState.wait),
        ],
      ),
      LessonStep(
        title: 'Trigger',
        sub: 'Execute',
        caption: 'The bullish candle closes. Every rule is met, so the trade is taken without hesitation.',
        visible: eI + 1,
        overlays: [
          Ann.candleHL(_d(eI), C.green, start: .2, end: .5),
        ],
        checks: const [
          CheckItem('Trend up', CheckState.pass),
          CheckItem('Price in the zone', CheckState.pass),
          CheckItem('Trigger candle', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Risk 1%',
        sub: 'Size from the stop',
        caption: 'Risk is fixed at 1% of the account. Position size = risk amount divided by the stop distance.',
        visible: eI + 1,
        overlays: [
          Ann.hline(_d(eI) - 1, end, stop, C.red, text: 'stop = -1%', start: .1, end: .3),
          Ann.hline(_d(eI) - 1, end, entry, C.cyan, text: 'entry', start: .2, end: .4),
          Ann.hline(_d(eI) - 1, end, tp, C.green, text: 'target +2%', start: .3, end: .5),
        ],
      ),
      LessonStep(
        title: 'Outcome',
        sub: 'Process over result',
        caption: 'This one hits the target for +2R. Even if it had lost, following the plan made it a good trade.',
        visible: n,
        overlays: [
          Ann.ring(_d(tI), tp, C.green, start: .2, end: .5),
          Ann.tag(_d(tI), tp + 3, '+2R', C.green, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Journal',
        sub: 'Learn from every trade',
        caption: 'Record the screenshot, the reason, your emotion and a grade. The journal shows which mistakes cost you most.',
        visible: n,
        checks: const [
          CheckItem('Screenshot saved', CheckState.pass),
          CheckItem('Followed plan: yes', CheckState.pass),
          CheckItem('Emotion: calm', CheckState.pass),
          CheckItem('Grade: A', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Write the plan before price arrives: zone, trigger, stop, target.',
      'Risk a fixed 1% per trade; size = risk ÷ stop distance.',
      'With 2R targets you can be wrong 60% of the time and still grow.',
      'Journal every trade: reason, emotion, whether you followed the plan.',
    ],
    quiz: const QuizQ(
      'Account: \$10,000. Risk 1%. Stop distance: \$2 per share. How many shares?',
      ['10', '50', '100', '500'],
      1,
      '1% of 10,000 is \$100 of risk. \$100 ÷ \$2 per share = 50 shares.',
    ),
  );
}

// ════════════════════ CANDLE PSYCHOLOGY ════════════════════

Lesson cpAnatomy() {
  final cs = <Candle>[
    ...buildLegs(50, [[53, 3], [51.5, 2]], amp: .6).candles, // 0..4
    const Candle(51.5, 56.3, 51.3, 56.0), // 5 big bull
    const Candle(56.0, 59.5, 55.6, 56.4), // 6 long upper wick
    const Candle(56.4, 57.4, 55.4, 56.45), // 7 doji
    const Candle(56.45, 56.7, 52.2, 52.5), // 8 big bear
  ];
  cs.addAll(buildLegs(52.5, [[53.3, 1], [50, 3]], amp: .5).candles);
  final n = cs.length;
  return Lesson(
    id: 'cp-anatomy',
    title: 'What a Candle Really Says',
    hook: 'Every candle is a battle between buyers and sellers. The body and wicks tell you who won.',
    emoji: '01',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Four prices',
        sub: 'Open, high, low, close',
        caption: 'Each candle records four prices: where it opened, the highest and lowest prices, and where it closed.',
        visible: 6,
        overlays: [
          Ann.candleHL(5, C.green, start: .1, end: .3),
          Ann.tag(7.2, 51.5, 'open', C.dim, start: .2, end: .4),
          Ann.tag(7.2, 56.0, 'close', C.dim, start: .3, end: .5),
          Ann.tag(5, 58.6, 'high', C.dim, start: .4, end: .6),
          Ann.tag(5, 49.2, 'low', C.dim, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'The body',
        sub: 'Who won',
        caption: 'A big green body: buyers pushed price up and held it there until the close. Buyers won this battle clearly.',
        visible: 6,
        overlays: [
          Ann.zone(4.6, 5.4, 56.0, 51.5, C.green, start: .2, end: .5),
          Ann.tag(3, 57.5, 'BUYERS WON', C.green, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'The wick',
        sub: 'Rejected prices',
        caption: 'A long upper wick: buyers pushed high, but sellers drove price back down before the close. Those prices were rejected.',
        visible: 7,
        overlays: [
          Ann.candleHL(6, C.amber, start: .1, end: .3),
          Ann.arrow(6.8, 59.3, 6.8, 56.8, C.red, start: .3, end: .6),
          Ann.tag(6, 61.5, 'SELLERS PUSHED BACK', C.red, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'The doji',
        sub: 'A tie',
        caption: 'Open and close almost equal: neither side won. Indecision, often a pause after a move.',
        visible: 8,
        overlays: [
          Ann.candleHL(7, C.dim, start: .1, end: .3),
          Ann.tag(7, 59.3, 'TIE', C.dim, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Control flips',
        sub: 'Sellers take over',
        caption: 'Then a big red body erases the green candle. Rejection, indecision, then sellers in control: the story of a top.',
        visible: 9,
        overlays: [
          Ann.candleHL(8, C.red, start: .1, end: .3),
          Ann.tag(9.5, 52.5, 'SELLERS WON', C.red, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Read the story',
        sub: 'Context matters',
        caption: 'Read candles as a sequence and compare their size to recent candles. Where they form, at a level or in the middle, matters most.',
        visible: n,
        checks: const [
          CheckItem('Big body = control', CheckState.pass),
          CheckItem('Long wick = rejection', CheckState.pass),
          CheckItem('Small body = indecision', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Every candle has an open, high, low and close.',
      'The body shows who won: big green = buyers, big red = sellers.',
      'A long wick shows prices that were tried and rejected.',
      'A doji (tiny body) is indecision. Always read candles in context.',
    ],
    quiz: const QuizQ(
      'A candle has a long upper wick and a small body near its low. What happened?',
      ['Buyers were in full control', 'Buyers pushed up but sellers rejected the higher prices', 'Nothing traded', 'It is always a buy signal'],
      1,
      'The wick shows price went up but could not stay there: sellers pushed it back down.',
    ),
  );
}

Lesson cpPinBar() {
  final cs = <Candle>[
    ...buildLegs(55, [[51.5, 2], [62, 5], [58, 2], [60, 2], [53.2, 4]], amp: .7).candles, // 0..14
  ];
  final sI = _argLo(cs, 0, 2), s = cs[sI].l;
  final pI = cs.length; // 15
  final o = cs.last.c;
  cs.add(Candle(o, o + .5, s - 1.6, o + .3));
  final cI = cs.length; // 16 confirmation
  cs.add(Candle(cs[pI].c, cs[pI].h + 2.2, cs[pI].c - .2, cs[pI].h + 2.0));
  cs.addAll(buildLegs(cs.last.c, [[58.5, 3], [57.4, 1], [61, 3]], amp: .6).candles);
  final n = cs.length, end = n + 2.0;
  final p = cs[pI];
  return Lesson(
    id: 'cp-pinbar',
    title: 'Pin Bars: Rejection Candles',
    hook: 'A long wick at a key level shows one side tried, failed, and got trapped.',
    emoji: '02',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Into support',
        sub: 'A known level',
        caption: 'Price falls back to a support level that held before. Watch how the next candle behaves here.',
        visible: pI,
        overlays: [
          Ann.zone(_d(sI), end, s + 1.2, s - .2, C.teal, text: 'SUPPORT', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'The pin bar',
        sub: 'Long lower wick',
        caption: 'A candle with a long lower wick, at least twice its body, and a close near the high. That is a bullish pin bar.',
        visible: pI + 1,
        overlays: [
          Ann.candleHL(_d(pI), C.green, start: .1, end: .3),
          Ann.tag(_d(pI) + 2, p.l - 1, 'PIN BAR', C.green, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The story inside',
        sub: 'Push and reject',
        caption: 'Sellers pushed price below support, then buyers slammed it back up. The sellers who sold the low are now trapped.',
        visible: pI + 1,
        overlays: [
          Ann.arrow(_d(pI) - .8, p.o, _d(pI) - .8, p.l + .3, C.red, start: .1, end: .4),
          Ann.arrow(_d(pI) + .8, p.l + .3, _d(pI) + .8, p.c, C.green, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Confirmation',
        sub: 'Next candle',
        caption: 'The next candle closes above the pin bar high. Buyers followed through: the rejection is confirmed.',
        visible: cI + 1,
        overlays: [
          Ann.hline(_d(pI), end, p.h, C.cyan, text: 'pin high', start: .1, end: .3),
          Ann.candleHL(_d(cI), C.green, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Entry and stop',
        sub: 'Below the wick',
        caption: 'Buy on the confirmation, stop below the wick. The wick low is the price the market already rejected.',
        visible: n,
        overlays: [
          Ann.hline(_d(pI), end, p.l - .6, C.red, text: 'stop', start: .1, end: .3),
          Ann.arrow(_d(cI) + 1, cs[cI].c, _d(n - 1), cs[n - 1].c, C.green, start: .3, end: .8),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Location first',
        caption: 'A pin bar at a key level, with the trend, and confirmed, is strong. A pin bar in the middle of nowhere means little.',
        visible: n,
        checks: const [
          CheckItem('At a key level', CheckState.pass),
          CheckItem('Wick ≥ 2x body', CheckState.pass),
          CheckItem('Confirmed next candle', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A bullish pin bar has a long lower wick (2x the body or more) and closes near its high.',
      'It shows sellers pushed down and buyers rejected those prices.',
      'Only trade pin bars at key levels; wait for confirmation.',
      'Stop below the wick; the mirror image at resistance is a bearish pin (shooting star).',
    ],
    quiz: const QuizQ(
      'Where is a bullish pin bar most meaningful?',
      ['In the middle of a range', 'At a support level in an uptrend', 'After a huge rally at resistance', 'Anywhere, the shape is enough'],
      1,
      'Location gives the pin bar its meaning: rejection at a level that matters, in the trend direction.',
    ),
  );
}

Lesson cpEngulfing() {
  final cs = <Candle>[
    ...buildLegs(48, [[58, 4], [53, 3], [57.4, 3]], amp: .7).candles, // 0..9
  ];
  final rI = _argHi(cs, 0, 4), r = cs[rI].h;
  final sI = cs.length; // 10 small green
  final o = cs.last.c;
  cs.add(Candle(o, o + .9, o - .3, o + .6));
  final eI = cs.length; // 11 bearish engulfing
  cs.add(Candle(cs[sI].c + .1, cs[sI].h + .6, o - 2.4, o - 2.1));
  final e = cs[eI];
  cs.addAll(buildLegs(e.c, [[e.c + 1, 1], [e.c - .2, 1], [49, 4]], amp: .6).candles);
  final n = cs.length, end = n + 2.0;
  return Lesson(
    id: 'cp-engulf',
    title: 'Engulfing: Control Flips',
    hook: 'When one candle swallows the last one, the other side just took control.',
    emoji: '03',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'At resistance',
        sub: 'A known level',
        caption: 'Price rallies back to a resistance level where it turned before.',
        visible: sI,
        overlays: [
          Ann.zone(_d(rI), end, r + .3, r - 1.4, C.red, text: 'RESISTANCE', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'Buyers tire',
        sub: 'Small green',
        caption: 'A small green candle: buyers are still pushing, but with little strength.',
        visible: eI,
        overlays: [
          Ann.candleHL(_d(sI), C.dim, start: .1, end: .3),
          Ann.tag(_d(sI), cs[sI].h + 3, 'WEAK BUYERS', C.dim, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The engulfing',
        sub: 'Swallowed',
        caption: 'A big red candle opens near the top and closes below the green body. Its body engulfs the previous one completely.',
        visible: eI + 1,
        overlays: [
          Ann.candleHL(_d(eI), C.red, start: .1, end: .3),
          Ann.tag(_d(eI) + 2, e.c - 1.5, 'BEARISH ENGULFING', C.red, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Who is trapped',
        sub: 'Late buyers',
        caption: 'Everyone who bought during the green candle is now losing. Their exits add to the selling.',
        visible: eI + 1,
        overlays: [
          Ann.zone(_d(sI) - .4, _d(sI) + .4, cs[sI].c, cs[sI].o, C.amber, text: 'TRAPPED', start: .2, end: .5),
        ],
      ),
      LessonStep(
        title: 'The trade',
        sub: 'Stop above',
        caption: 'Sell after the engulfing closes, stop above its high. Price drops away from resistance.',
        visible: n,
        overlays: [
          Ann.hline(_d(eI) - 1, end, e.h + .6, C.red, text: 'stop', start: .1, end: .3),
          Ann.arrow(_d(eI) + 1, e.c, _d(n - 1), cs[n - 1].c, C.red, start: .3, end: .8),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Size and place',
        caption: 'The bigger the engulfing compared to recent candles, and the more important the level, the stronger the signal.',
        visible: n,
        checks: const [
          CheckItem('At a key level', CheckState.pass),
          CheckItem('Body engulfs previous body', CheckState.pass),
          CheckItem('Bigger than recent candles', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A bearish engulfing body completely covers the previous green body.',
      'It shows control flipping from buyers to sellers in one candle.',
      'Buyers of the previous candle are trapped and their exits fuel the move.',
      'Strongest at key levels and when larger than recent candles. Bullish engulfing is the mirror.',
    ],
    quiz: const QuizQ(
      'What makes a bearish engulfing candle?',
      ['A red candle with a long lower wick', 'A red body that completely covers the previous green body', 'Two small candles side by side', 'A doji after a rally'],
      1,
      'The red body opens above or at the previous close and closes below the previous open: it engulfs it.',
    ),
  );
}

Lesson cpIndecision() {
  final cs = <Candle>[
    ...buildLegs(45, [[52, 3], [50, 2], [58, 4]], amp: .7).candles, // 0..8
  ];
  final dI = cs.length; // 9 doji
  final o = cs.last.c;
  cs.add(Candle(o, o + 1.4, o - 1.3, o + .05));
  final mI = cs.length; // 10 mother bar
  cs.add(Candle(o + .05, o + 1.1, o - 2.6, o - 1.8));
  final m = cs[mI];
  cs.addAll([
    Candle(m.c, m.c + 1.2, m.c - .3, m.c + .9), // 11 inside
    Candle(m.c + .9, m.c + 1.5, m.c + .1, m.c + .3), // 12 inside
  ]);
  final bI = cs.length; // 13 break down
  cs.add(Candle(m.c + .3, m.c + .5, m.l - 2.3, m.l - 2.0));
  cs.addAll(buildLegs(cs.last.c, [[m.l - 1, 1], [m.l - 6, 4]], amp: .6).candles);
  final n = cs.length, end = n + 2.0;
  return Lesson(
    id: 'cp-indecision',
    title: 'Doji and Inside Bars: Indecision',
    hook: 'Small candles mean the battle is balanced. Wait for one side to break it.',
    emoji: '04',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Strong trend',
        sub: 'Buyers in control',
        caption: 'Price climbs with healthy green candles. Buyers are clearly in control.',
        visible: dI,
        overlays: [
          Ann.arrow(0, 45, _d(dI - 1), cs[dI - 1].h, C.green, start: .2, end: .6),
        ],
      ),
      LessonStep(
        title: 'Doji',
        sub: 'Balance',
        caption: 'A doji: open and close almost the same. After a strong run, it says buyers and sellers are now balanced.',
        visible: dI + 1,
        overlays: [
          Ann.candleHL(_d(dI), C.dim, start: .1, end: .3),
          Ann.tag(_d(dI), cs[dI].h + 3, 'DOJI', C.dim, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Inside bars',
        sub: 'Coiling',
        caption: 'A wide candle (the mother bar) is followed by candles that stay inside its range. The market is coiling.',
        visible: bI,
        overlays: [
          Ann.zone(_d(mI) - .4, _d(bI) - .6, m.h, m.l, C.amber, text: 'MOTHER BAR', start: .2, end: .5),
          Ann.tag(_d(mI) + 1.5, m.h + 2.5, 'INSIDE BARS', C.amber, start: .4, end: .7),
        ],
      ),
      LessonStep(
        title: 'Mark the break',
        sub: 'Both sides',
        caption: 'Do not guess. Mark the mother bar high and low. A close beyond either side shows who won.',
        visible: bI,
        overlays: [
          Ann.hline(_d(mI), end, m.h, C.green, text: 'buy above', start: .1, end: .3),
          Ann.hline(_d(mI), end, m.l, C.red, text: 'sell below', start: .2, end: .4),
        ],
      ),
      LessonStep(
        title: 'Decision',
        sub: 'Sellers win',
        caption: 'A strong red candle closes below the mother bar low. The indecision is resolved: sellers won.',
        visible: n,
        overlays: [
          Ann.candleHL(_d(bI), C.red, start: .1, end: .3),
          Ann.arrow(_d(bI) + 1, cs[bI].c, _d(n - 1), cs[n - 1].c, C.red, start: .3, end: .8),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'A pause, not a signal',
        caption: 'Indecision is a pause. It becomes a signal only when price breaks out of it, ideally at a key level.',
        visible: n,
        checks: const [
          CheckItem('Doji alone = signal', CheckState.fail),
          CheckItem('Trade the break of the range', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A doji or small-bodied candle shows balance between buyers and sellers.',
      'Inside bars stay within the mother bar range: the market is coiling.',
      'Trade the close beyond the mother bar high or low, not the doji itself.',
      'Indecision after a long trend can lead to a reversal; in mid-trend it is often just a pause.',
    ],
    quiz: const QuizQ(
      'After a doji and two inside bars, how do you trade it?',
      ['Sell the doji', 'Buy the doji', 'Wait for a close beyond the mother bar high or low', 'Ignore it completely'],
      2,
      'Indecision has no direction yet. The break of the mother bar shows which side won.',
    ),
  );
}

Lesson cpMomentum() {
  final cs = <Candle>[
    ...buildLegs(48, [[49, 2]], amp: .4).candles, // 0..1
    const Candle(49, 50.6, 48.8, 50.4), // 2
    const Candle(50.4, 52.6, 50.2, 52.4), // 3
    const Candle(52.4, 55.4, 52.2, 55.2), // 4
    const Candle(55.2, 55.5, 54.0, 54.3), // 5 shallow pause
    const Candle(54.3, 57.3, 54.1, 57.0), // 6
    const Candle(57.0, 59.2, 56.8, 57.8), // 7 shrinking
    const Candle(57.8, 59.6, 57.4, 58.1), // 8 wick grows
    const Candle(58.1, 59.8, 57.6, 57.9), // 9 red with long upper wick
  ];
  cs.addAll(buildLegs(57.9, [[54, 3], [55, 1], [51, 3]], amp: .6).candles);
  final n = cs.length;
  return Lesson(
    id: 'cp-momentum',
    title: 'Momentum vs Exhaustion',
    hook: 'Growing bodies mean a move is strong. Shrinking bodies and growing wicks mean it is tired.',
    emoji: '05',
    accent: C.amber,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Momentum',
        sub: 'Bodies grow',
        caption: 'Each green candle is bigger than the last, with tiny wicks. Buyers are getting stronger.',
        visible: 5,
        overlays: [
          Ann.candleHL(2, C.green, start: .1, end: .3),
          Ann.candleHL(3, C.green, start: .2, end: .4),
          Ann.candleHL(4, C.green, start: .3, end: .5),
          Ann.tag(3, 58, 'MOMENTUM', C.green, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'Shallow pause',
        sub: 'Still strong',
        caption: 'A small red candle barely dents the move, and the next green candle is big again. Momentum is intact.',
        visible: 7,
        overlays: [
          Ann.candleHL(5, C.dim, start: .1, end: .3),
          Ann.candleHL(6, C.green, start: .3, end: .5),
        ],
      ),
      LessonStep(
        title: 'Bodies shrink',
        sub: 'Less push',
        caption: 'The next candles have smaller bodies. Buyers are still winning, but by less each time.',
        visible: 9,
        overlays: [
          Ann.candleHL(7, C.amber, start: .1, end: .3),
          Ann.candleHL(8, C.amber, start: .3, end: .5),
          Ann.tag(7.5, 62.5, 'BODIES SHRINK', C.amber, start: .5, end: .7),
        ],
      ),
      LessonStep(
        title: 'Wicks grow',
        sub: 'Sellers show up',
        caption: 'Upper wicks get longer and a red candle closes below its open. Sellers are rejecting the highs: exhaustion.',
        visible: 10,
        overlays: [
          Ann.candleHL(9, C.red, start: .1, end: .3),
          Ann.tag(9, 62.5, 'EXHAUSTION', C.red, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The turn',
        sub: 'Momentum gone',
        caption: 'Price rolls over. Traders who bought the tired candles at the top are now trapped.',
        visible: n,
        overlays: [
          Ann.arrow(10, 58, _d(n - 1), cs[n - 1].c, C.red, start: .2, end: .7),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Ride, then protect',
        caption: 'Hold while bodies grow. When bodies shrink and wicks grow, take profit or tighten your stop. Do not buy exhaustion.',
        visible: n,
        checks: const [
          CheckItem('Growing bodies: hold', CheckState.pass),
          CheckItem('Shrinking + wicks: protect', CheckState.pass),
          CheckItem('Buy the exhaustion', CheckState.fail),
        ],
      ),
    ],
    keyPoints: const [
      'Momentum: bodies get bigger, wicks stay small.',
      'Exhaustion: bodies shrink and wicks against the trend grow.',
      'Exhaustion is a warning to protect profit, not to enter.',
      'Combine with levels: exhaustion into resistance is a strong reversal warning.',
    ],
    quiz: const QuizQ(
      'In an uptrend, candles get smaller and upper wicks get longer. What does it suggest?',
      ['The trend is getting stronger', 'Buyers are tiring and sellers are rejecting highs', 'Nothing, candles are random', 'A sure reversal: sell everything'],
      1,
      'Shrinking bodies and growing upper wicks show exhaustion. Protect profits and watch for a turn.',
    ),
  );
}

// ════════════════════ TRAP TRADING ════════════════════

Lesson trBullTrap() {
  final b = buildLegs(50, [[60, 4], [54, 3], [60.2, 3], [55, 3], [59, 2]], amp: .8);
  final cs = <Candle>[...b.candles]; // 0..14
  final r = _hi(cs, 0, 14), rl = _lo(cs, 4, 14);
  final bI = cs.length; // 15
  cs.add(Candle(59, r + 2.6, 58.7, r + 2.2));
  final fI = cs.length; // 16
  cs.add(Candle(r + 2.2, r + 2.5, r - 2.3, r - 1.9));
  cs.addAll(buildLegs(cs.last.c, [[r - .7, 2]], amp: .5).candles); // 17..18
  final tI = _argHi(cs, 17, 18);
  cs.addAll(buildLegs(cs.last.c, [[rl - 5, 7]], amp: .8).candles);
  final n = cs.length, end = n + 2.0;
  return Lesson(
    id: 'tr-bull',
    title: 'The Bull Trap',
    hook: 'A breakout that pulls buyers in, then slams shut. Their exits push price down.',
    emoji: '01',
    accent: C.red,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Obvious resistance',
        sub: 'Everyone sees it',
        caption: 'Resistance has held twice. Breakout buyers are waiting with buy orders just above it.',
        visible: bI,
        overlays: [
          Ann.hline(0, end, r, C.red, text: 'resistance', start: .1, end: .4),
          Ann.hline(4, end, rl, C.green, text: 'range low', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The bait',
        sub: 'Breakout candle',
        caption: 'Price pops above resistance. Breakout buyers rush in and place stops below the level.',
        visible: bI + 1,
        overlays: [
          Ann.candleHL(_d(bI), C.green, start: .1, end: .3),
          Ann.tag(_d(bI), r + 5.5, 'BUYERS IN', C.green, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The trap shuts',
        sub: 'No follow-through',
        caption: 'The very next candle closes back below resistance. No follow-through: it was a bull trap.',
        visible: fI + 1,
        overlays: [
          Ann.candleHL(_d(fI), C.red, start: .1, end: .3),
          Ann.tag(_d(fI) + 1.5, r - 5, 'BULL TRAP', C.red, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Their stops',
        sub: 'The fuel',
        caption: 'The trapped buyers have stops below the level. When price drops, those stops become market sell orders.',
        visible: fI + 1,
        overlays: [
          Ann.zone(_d(bI) - .5, end, r - 2.5, rl + 1, C.amber, text: 'TRAPPED STOPS', start: .2, end: .6, dim: .7),
        ],
      ),
      LessonStep(
        title: 'The short',
        sub: 'Retest from below',
        caption: 'Sell the failed retest from below, stop above the trap high. Target the range low.',
        visible: n,
        overlays: [
          Ann.ring(_d(tI), cs[tI].h, C.red, start: .1, end: .3),
          Ann.hline(_d(bI), end, cs[bI].h + .8, C.amber, text: 'stop', start: .2, end: .4),
          Ann.arrow(_d(tI) + 1, r - 2, _d(n - 2), rl - 3, C.red, start: .4, end: .9),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Failed breakout = signal',
        caption: 'A breakout that closes back inside quickly is a signal for the other side. The trapped traders are your fuel.',
        visible: n,
        checks: const [
          CheckItem('Close back inside', CheckState.pass),
          CheckItem('No follow-through', CheckState.pass),
          CheckItem('Target: range low', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A bull trap is a breakout above resistance that quickly closes back below.',
      'Breakout buyers are trapped; their stops below the level fuel the drop.',
      'Short the failed retest from below; stop above the trap high.',
      'Target the opposite side of the range.',
    ],
    quiz: const QuizQ(
      'What turns a breakout into a bull trap?',
      ['A big volume candle', 'The next candle closes back below resistance', 'Price touching resistance three times', 'A gap up at the open'],
      1,
      'A quick close back inside shows the breakout was not accepted. Buyers above are trapped.',
    ),
  );
}

Lesson trBearTrap() {
  final b = buildLegs(62, [[52, 4], [58, 3], [51.8, 3], [57, 3], [53, 2]], amp: .8);
  final cs = <Candle>[...b.candles]; // 0..14
  final s = _lo(cs, 0, 14), rh = _hi(cs, 4, 14);
  final bI = cs.length; // 15
  cs.add(Candle(53, 53.3, s - 2.6, s - 2.2));
  final fI = cs.length; // 16
  cs.add(Candle(s - 2.2, s + 2.3, s - 2.5, s + 1.9));
  cs.addAll(buildLegs(cs.last.c, [[s + .7, 2]], amp: .5).candles); // 17..18
  final tI = _argLo(cs, 17, 18);
  cs.addAll(buildLegs(cs.last.c, [[rh + 4, 7]], amp: .8).candles);
  final n = cs.length, end = n + 2.0;
  return Lesson(
    id: 'tr-bear',
    title: 'The Bear Trap',
    hook: 'A breakdown that lures sellers in, then reverses. Their stops push price up.',
    emoji: '02',
    accent: C.red,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Obvious support',
        sub: 'Everyone sees it',
        caption: 'Support has held twice. Breakdown sellers wait with sell orders just below it.',
        visible: bI,
        overlays: [
          Ann.hline(0, end, s, C.green, text: 'support', start: .1, end: .4),
          Ann.hline(4, end, rh, C.red, text: 'range high', start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The bait',
        sub: 'Breakdown candle',
        caption: 'Price closes below support. Sellers jump in, with stops just above the level.',
        visible: bI + 1,
        overlays: [
          Ann.candleHL(_d(bI), C.red, start: .1, end: .3),
          Ann.tag(_d(bI), s - 5.5, 'SELLERS IN', C.red, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'The trap shuts',
        sub: 'Straight back',
        caption: 'The next candle closes back above support. The breakdown failed: a bear trap.',
        visible: fI + 1,
        overlays: [
          Ann.candleHL(_d(fI), C.green, start: .1, end: .3),
          Ann.tag(_d(fI) + 1.5, s + 5, 'BEAR TRAP', C.green, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Their stops',
        sub: 'The fuel',
        caption: 'Trapped sellers have stops above the level. As price rises, their buy-to-close orders push it higher.',
        visible: fI + 1,
        overlays: [
          Ann.zone(_d(bI) - .5, end, rh - 1, s + 2.5, C.amber, text: 'TRAPPED STOPS', start: .2, end: .6, dim: .7),
        ],
      ),
      LessonStep(
        title: 'The long',
        sub: 'Retest from above',
        caption: 'Buy the retest from above, stop below the trap low. Target the range high.',
        visible: n,
        overlays: [
          Ann.ring(_d(tI), cs[tI].l, C.green, start: .1, end: .3),
          Ann.hline(_d(bI), end, cs[bI].l - .8, C.amber, text: 'stop', start: .2, end: .4),
          Ann.arrow(_d(tI) + 1, s + 2, _d(n - 2), rh + 3, C.green, start: .4, end: .9),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Mirror of the bull trap',
        caption: 'Same logic, opposite side: a breakdown that closes back inside is a buy signal, fuelled by trapped sellers.',
        visible: n,
        checks: const [
          CheckItem('Close back above support', CheckState.pass),
          CheckItem('Retest holds', CheckState.pass),
          CheckItem('Target: range high', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'A bear trap is a breakdown below support that quickly closes back above.',
      'Breakdown sellers are trapped; their stops above the level fuel the rally.',
      'Buy the retest from above; stop below the trap low.',
      'Target the top of the range.',
    ],
    quiz: const QuizQ(
      'Price closed below support, then the next candle closed back above it. What is the better idea?',
      ['Sell: support broke', 'Buy the retest: the sellers are trapped', 'Do nothing ever again', 'Sell double size'],
      1,
      'The failed breakdown traps sellers. Their exits push price up.',
    ),
  );
}

Lesson trStopHunt() {
  final b = buildLegs(58, [[50.2, 4], [55, 3], [50.1, 3], [54.5, 3], [50.25, 3], [53, 2]], amp: .6);
  final cs = <Candle>[...b.candles]; // 0..17
  final eq = _lo(cs, 0, 17), eqh = _hi(cs, 3, 17);
  final hI = cs.length; // 18 the hunt
  cs.add(Candle(53, 53.2, eq - 2.4, eq + 1.4));
  final cI = cs.length; // 19
  cs.add(Candle(eq + 1.4, eq + 4.2, eq + 1.2, eq + 3.9));
  cs.addAll(buildLegs(cs.last.c, [[eqh + .5, 3], [eqh - 1, 1], [eqh + 3, 3]], amp: .6).candles);
  final n = cs.length, end = n + 2.0;
  final h = cs[hI];
  return Lesson(
    id: 'tr-stophunt',
    title: 'Stop Hunts: The Wick Through the Level',
    hook: 'Equal lows are a pile of stop losses. Big players dip in, grab them, and reverse.',
    emoji: '03',
    accent: C.red,
    candles: cs,
    steps: [
      LessonStep(
        title: 'Equal lows',
        sub: 'Obvious stops',
        caption: 'Price bounced from the same low three times. Every buyer put a stop just below it.',
        visible: hI,
        overlays: [
          Ann.hline(0, end, eq, C.green, text: 'equal lows', start: .1, end: .4),
          Ann.zone(0, end, eq - .2, eq - 2, C.amber, text: 'STOPS HERE', start: .3, end: .6, dim: .7),
        ],
      ),
      LessonStep(
        title: 'The hunt',
        sub: 'One sharp wick',
        caption: 'One candle spikes below the lows, triggers all those stops, and big players buy them.',
        visible: hI + 1,
        overlays: [
          Ann.candleHL(_d(hI), C.amber, start: .1, end: .3),
          Ann.tag(_d(hI) + 1.5, h.l - 1, 'STOPS TAKEN', C.amber, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Back above',
        sub: 'The close matters',
        caption: 'The candle closes back above the equal lows. That close says: hunt, not a real breakdown.',
        visible: hI + 1,
        overlays: [
          Ann.ring(_d(hI), h.c, C.green, start: .2, end: .5),
        ],
        checks: const [
          CheckItem('Wick below the lows', CheckState.pass),
          CheckItem('Close back above', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Entry',
        sub: 'Stop below the wick',
        caption: 'Buy as the next candle confirms, stop below the hunt wick. The wick low is the extreme the market rejected.',
        visible: cI + 1,
        overlays: [
          Ann.candleHL(_d(cI), C.green, start: .1, end: .3),
          Ann.hline(_d(hI) - 1, end, h.l - .6, C.red, text: 'stop', start: .3, end: .5),
        ],
      ),
      LessonStep(
        title: 'Other side',
        sub: 'Next pool',
        caption: 'Price runs to the other side of the range, where the next pile of stops sits above the highs.',
        visible: n,
        overlays: [
          Ann.hline(3, end, eqh, C.red, text: 'range high', start: .1, end: .3),
          Ann.arrow(_d(cI) + 1, cs[cI].c, _d(n - 2), eqh + 1, C.green, start: .3, end: .8),
        ],
      ),
      LessonStep(
        title: 'The rule',
        sub: 'Never place stops there',
        caption: 'Trade the hunt, do not be the hunted: put your own stops beyond the wick, not exactly at obvious lows.',
        visible: n,
        checks: const [
          CheckItem('Stops at obvious lows', CheckState.fail),
          CheckItem('Wait for the close back inside', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Equal highs and lows collect stop losses: they are targets.',
      'A stop hunt wicks beyond the level and closes back inside.',
      'Enter on confirmation; stop beyond the wick.',
      'Do not put your own stops exactly at obvious levels.',
    ],
    quiz: const QuizQ(
      'Price wicks below equal lows but closes back above them. What is it most likely?',
      ['A real breakdown', 'A stop hunt (liquidity grab)', 'A gap', 'A doji'],
      1,
      'The close back above shows the move below was only to grab stops, not acceptance.',
    ),
  );
}

Lesson trConfirm() {
  final cs = <Candle>[
    ...buildLegs(48, [[56, 3], [51, 3], [56.2, 3], [51.5, 3], [55.5, 2]], amp: .7).candles, // 0..13
  ];
  final r = _hi(cs, 0, 13);
  final f1 = cs.length; // 14 weak breakout
  cs.add(Candle(55.5, r + 1.8, 55.3, r + .6));
  final f2 = cs.length; // 15 fails
  cs.add(Candle(r + .6, r + .9, r - 2.2, r - 1.8));
  cs.addAll(buildLegs(cs.last.c, [[52, 3], [55.6, 3]], amp: .6).candles); // 16..21
  final g1 = cs.length; // 22 strong breakout
  cs.add(Candle(55.6, r + 3.4, 55.4, r + 3.1));
  final g2 = cs.length; // 23 follow-through
  cs.add(Candle(r + 3.1, r + 5.2, r + 2.9, r + 4.9));
  cs.addAll(buildLegs(cs.last.c, [[r + .8, 3]], amp: .5).candles); // 24..26 retest
  final rt = _argLo(cs, 24, 26);
  cs.addAll(buildLegs(cs.last.c, [[r + 9, 5]], amp: .7).candles);
  final n = cs.length, end = n + 2.0;
  return Lesson(
    id: 'tr-confirm',
    title: 'Trap or Real? The Confirmation Checklist',
    hook: 'Two breakouts of the same level. One is a trap, one is real. Learn the difference.',
    emoji: '04',
    accent: C.red,
    candles: cs,
    steps: [
      LessonStep(
        title: 'The level',
        sub: 'Resistance',
        caption: 'Resistance has capped price twice. Two breakout attempts are coming.',
        visible: f1,
        overlays: [
          Ann.hline(0, end, r, C.red, text: 'resistance', start: .1, end: .4),
        ],
      ),
      LessonStep(
        title: 'Breakout 1',
        sub: 'Weak close',
        caption: 'The first breakout has a long upper wick and closes barely above the level. A weak close.',
        visible: f1 + 1,
        overlays: [
          Ann.candleHL(_d(f1), C.amber, start: .1, end: .3),
          Ann.tag(_d(f1), cs[f1].h + 3, 'WEAK', C.amber, start: .3, end: .6),
        ],
      ),
      LessonStep(
        title: 'Trap',
        sub: 'No follow-through',
        caption: 'The next candle closes back inside. No follow-through, so it was a trap.',
        visible: f2 + 1,
        overlays: [
          Ann.candleHL(_d(f2), C.red, start: .1, end: .3),
          Ann.tag(_d(f2) + 1, r - 5, 'TRAP', C.red, start: .3, end: .6),
        ],
        checks: const [
          CheckItem('Strong close beyond', CheckState.fail),
          CheckItem('Follow-through', CheckState.fail),
        ],
      ),
      LessonStep(
        title: 'Breakout 2',
        sub: 'Strong close',
        caption: 'The second breakout is a big body closing far above the level, and the next candle keeps going.',
        visible: g2 + 1,
        overlays: [
          Ann.candleHL(_d(g1), C.green, start: .1, end: .3),
          Ann.candleHL(_d(g2), C.green, start: .3, end: .5),
          Ann.tag(_d(g1), cs[g2].h + 3, 'STRONG', C.green, start: .5, end: .7),
        ],
        checks: const [
          CheckItem('Strong close beyond', CheckState.pass),
          CheckItem('Follow-through', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'Retest holds',
        sub: 'Real',
        caption: 'Price retests the level from above and holds. Every check passes: this breakout is real.',
        visible: n,
        overlays: [
          Ann.ring(_d(rt), cs[rt].l, C.green, start: .1, end: .3),
          Ann.tag(_d(rt), cs[rt].l - 3, 'REAL', C.green, start: .3, end: .5),
          Ann.arrow(_d(rt) + 1, cs[rt].l + 2, _d(n - 1), cs[n - 1].c, C.green, start: .5, end: .9),
        ],
        checks: const [
          CheckItem('Strong close beyond', CheckState.pass),
          CheckItem('Follow-through', CheckState.pass),
          CheckItem('Retest holds', CheckState.pass),
        ],
      ),
      LessonStep(
        title: 'The checklist',
        sub: 'Before trusting a breakout',
        caption: 'Check the close, the follow-through, the retest, the higher timeframe trend, and room to the next level.',
        visible: n,
        checks: const [
          CheckItem('Big body, close far beyond', CheckState.pass),
          CheckItem('Next candle follows through', CheckState.pass),
          CheckItem('Retest holds', CheckState.pass),
          CheckItem('With the HTF trend', CheckState.pass),
          CheckItem('Room to next level', CheckState.pass),
        ],
      ),
    ],
    keyPoints: const [
      'Traps: long wicks, weak closes barely beyond the level, no follow-through.',
      'Real breakouts: big body closing far beyond, follow-through, retest that holds.',
      'Check the higher-timeframe trend and room to the next level.',
      'When in doubt, wait for the retest: traps rarely retest cleanly.',
    ],
    quiz: const QuizQ(
      'Which breakout is most likely to be real?',
      ['A long wick above, close barely above', 'A big body closing far above, next candle continues, retest holds', 'A close above, next candle back inside', 'Any breakout on high volume'],
      1,
      'Strong close, follow-through and a clean retest are the marks of acceptance above the level.',
    ),
  );
}
