import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'models.dart';

/// Endless trading practice: every drill is a freshly generated chart whose
/// answer is correct by construction. Scenarios are built in one direction
/// (liquidity above / bullish) and mirrored half the time, so both sides get
/// practised with the same code.

enum DrillKind { srLiq, breakout, reversal, structure, orderBlock, fvg, premium, spot, sweep, target, stop, rangeDev, ote, candle, trap, pullback, fomo, plan }

/// Drills for one lesson topic (shown as "Practice this" after the lesson).
const lessonDrills = <String, List<DrillKind>>{
  'pa-sr': [DrillKind.srLiq, DrillKind.breakout],
  'pa-sr-liq': [DrillKind.srLiq],
  'pa-breakout': [DrillKind.breakout],
  'pa-reversal': [DrillKind.reversal],
  'pa-qm': [DrillKind.reversal, DrillKind.structure],
  'pa-trap': [DrillKind.breakout, DrillKind.rangeDev],
  'pa-compression': [DrillKind.srLiq, DrillKind.reversal],
  'pa-range': [DrillKind.rangeDev, DrillKind.premium],
  'pa-3push': [DrillKind.reversal, DrillKind.structure],
  'smc-breaker': [DrillKind.orderBlock, DrillKind.sweep, DrillKind.structure],
  'smc-ifvg': [DrillKind.fvg, DrillKind.breakout],
  'smc-ote': [DrillKind.ote, DrillKind.premium],
  'smc-po3': [DrillKind.rangeDev, DrillKind.sweep],
  'smc-mtf': [DrillKind.structure, DrillKind.orderBlock, DrillKind.stop],
  'structure': [DrillKind.structure],
  'liquidity': [DrillKind.spot, DrillKind.sweep],
  'orderblock': [DrillKind.orderBlock],
  'fvg': [DrillKind.fvg],
  'premium': [DrillKind.premium],
  'which-ob': [DrillKind.orderBlock, DrillKind.structure],
  'strat-sweep': [DrillKind.sweep, DrillKind.target, DrillKind.stop],
  'strat-pullback': [DrillKind.orderBlock, DrillKind.fvg, DrillKind.premium],
  'risk': [DrillKind.stop, DrillKind.premium],
  'liq-pools': [DrillKind.spot, DrillKind.target],
  'liq-sweep-break': [DrillKind.sweep],
  'liq-trendline': [DrillKind.sweep, DrillKind.spot],
  'liq-inducement': [DrillKind.orderBlock, DrillKind.stop],
  'liq-int-ext': [DrillKind.target, DrillKind.fvg],
  'liq-sessions': [DrillKind.sweep, DrillKind.target],
  'pa-swing-pullback': [DrillKind.pullback, DrillKind.structure],
  'pa-swing-breakout': [DrillKind.breakout, DrillKind.pullback],
  'pa-swing-flag': [DrillKind.pullback, DrillKind.trap],
  'pa-scalp-orb': [DrillKind.trap, DrillKind.breakout],
  'pa-scalp-range': [DrillKind.rangeDev, DrillKind.candle],
  'pa-scalp-momentum': [DrillKind.candle, DrillKind.fomo],
  'cp-anatomy': [DrillKind.candle],
  'cp-pinbar': [DrillKind.candle, DrillKind.reversal],
  'cp-engulf': [DrillKind.candle, DrillKind.reversal],
  'cp-indecision': [DrillKind.candle, DrillKind.trap],
  'cp-momentum': [DrillKind.candle, DrillKind.fomo],
  'tr-bull': [DrillKind.trap, DrillKind.rangeDev],
  'tr-bear': [DrillKind.trap, DrillKind.rangeDev],
  'tr-stophunt': [DrillKind.sweep, DrillKind.trap],
  'tr-confirm': [DrillKind.trap, DrillKind.breakout],
  'psy-fomo': [DrillKind.fomo],
  'psy-revenge': [DrillKind.plan, DrillKind.fomo],
  'psy-fear-greed': [DrillKind.plan],
  'psy-plan': [DrillKind.plan, DrillKind.stop],
};

/// Drill sets for a course's practice card.
const courseDrills = <String, List<DrillKind>>{
  'pa': [
    DrillKind.srLiq, DrillKind.breakout, DrillKind.reversal, DrillKind.rangeDev, DrillKind.sweep, DrillKind.structure,
    DrillKind.pullback, DrillKind.trap,
  ],
  'candle': [DrillKind.candle, DrillKind.reversal, DrillKind.trap],
  'trap': [DrillKind.trap, DrillKind.sweep, DrillKind.rangeDev, DrillKind.breakout],
  'psych': [DrillKind.fomo, DrillKind.plan, DrillKind.stop],
  'smc': [
    DrillKind.structure, DrillKind.spot, DrillKind.sweep, DrillKind.target, DrillKind.stop,
    DrillKind.orderBlock, DrillKind.fvg, DrillKind.premium, DrillKind.ote,
  ],
  'smc-strat': DrillKind.values,
};

extension DrillKindInfo on DrillKind {
  String get label => switch (this) {
    DrillKind.srLiq => 'S/R or liquidity',
    DrillKind.breakout => 'Breakout checklist',
    DrillKind.reversal => 'Reversal checklist',
    DrillKind.structure => 'BOS or CHoCH',
    DrillKind.orderBlock => 'Find the OB',
    DrillKind.fvg => 'Find the FVG',
    DrillKind.premium => 'Premium / discount',
    DrillKind.spot => 'Spot the pool',
    DrillKind.sweep => 'Sweep or breakout',
    DrillKind.target => 'Next target',
    DrillKind.stop => 'Stop placement',
    DrillKind.rangeDev => 'Deviation or acceptance',
    DrillKind.ote => 'Find the OTE',
    DrillKind.candle => 'Who is in control?',
    DrillKind.trap => 'Trap or real?',
    DrillKind.pullback => 'Swing buy zone',
    DrillKind.fomo => 'FOMO check',
    DrillKind.plan => 'Stick to the plan',
  };
  IconData get icon => switch (this) {
    DrillKind.srLiq => Icons.horizontal_rule_rounded,
    DrillKind.breakout => Icons.open_in_full_rounded,
    DrillKind.reversal => Icons.u_turn_left_rounded,
    DrillKind.structure => Icons.stacked_line_chart_rounded,
    DrillKind.orderBlock => Icons.view_agenda_rounded,
    DrillKind.fvg => Icons.unfold_more_rounded,
    DrillKind.premium => Icons.balance_rounded,
    DrillKind.spot => Icons.ads_click_rounded,
    DrillKind.sweep => Icons.call_split_rounded,
    DrillKind.target => Icons.flag_rounded,
    DrillKind.stop => Icons.shield_rounded,
    DrillKind.rangeDev => Icons.swap_vert_rounded,
    DrillKind.ote => Icons.straighten_rounded,
    DrillKind.candle => Icons.candlestick_chart_rounded,
    DrillKind.trap => Icons.warning_amber_rounded,
    DrillKind.pullback => Icons.south_east_rounded,
    DrillKind.fomo => Icons.self_improvement_rounded,
    DrillKind.plan => Icons.rule_rounded,
  };
}

class Drill {
  final DrillKind kind;
  final String prompt;

  /// Step 0 = the question, step 1 = the answer: more candles and overlays.
  final Lesson chart;

  /// Empty = answer by tapping a price on the chart.
  final List<String> options;
  final int answer;

  /// Tap drills: the price band (and candle index range) that counts as correct.
  final double bandLo, bandHi;
  final double xLo, xHi;
  final String why;
  const Drill({
    required this.kind,
    required this.prompt,
    required this.chart,
    this.options = const [],
    this.answer = 0,
    this.bandLo = 0,
    this.bandHi = 0,
    this.xLo = -1e9,
    this.xHi = 1e9,
    required this.why,
  });

  bool get tap => options.isEmpty;
  bool hit(double price, [double index = 0]) =>
      price >= bandLo && price <= bandHi && index >= xLo && index <= xHi;
}

/// Mirror frame: [flip] turns a "highs / buy-side" scenario into "lows / sell-side".
class _F {
  final bool flip;
  const _F(this.flip);
  double p(double v) => flip ? 100 - v : v;
  String w(String up, String down) => flip ? down : up;
  Color w2(Color up, Color down) => flip ? down : up;
  Candle c(Candle k) => flip ? Candle(100 - k.o, 100 - k.l, 100 - k.h, 100 - k.c) : k;

  Ann zone(double x1, double x2, double a, double b, Color col,
          {String text = '', double start = .2, double end = .6, bool glow = false, double dim = 1}) =>
      Ann.zone(x1, x2, math.max(p(a), p(b)), math.min(p(a), p(b)), col,
          text: text, start: start, end: end, glow: glow, dim: dim);
  Ann hline(double x1, double x2, double y, Color col,
          {String text = '', double start = .2, double end = .6, String id = ''}) =>
      Ann.hline(x1, x2, p(y), col, text: text, start: start, end: end, id: id);
  Ann tag(double x, double y, String text, Color col, {double start = .3, double end = .5}) =>
      Ann.tag(x, p(y), text, col, start: start, end: end);
  Ann ring(double x, double y, Color col, {double start = .1, double end = .4}) =>
      Ann.ring(x, p(y), col, start: start, end: end);
  Ann arrow(double x1, double y1, double x2, double y2, Color col, {double start = .3, double end = .8}) =>
      Ann.arrow(x1, p(y1), x2, p(y2), col, start: start, end: end);

  Lesson chart(List<Candle> cs, int n0, List<Ann> q, List<Ann> a, {List<CheckItem> checks = const []}) => Lesson(
    id: 'drill',
    title: 'Liquidity drill',
    hook: '',
    emoji: '',
    accent: C.amber,
    candles: [for (final k in cs) c(k)],
    steps: [
      LessonStep(title: 'Question', sub: '', caption: '', visible: n0, overlays: q),
      LessonStep(title: 'Answer', sub: '', caption: '', visible: cs.length, overlays: a, checks: checks),
    ],
    keyPoints: const [],
    quiz: const QuizQ('', [], 0, ''),
  );
}

class TradingDrills {
  static Drill make(DrillKind k, math.Random r) {
    final f = _F(r.nextBool());
    return switch (k) {
      DrillKind.spot => _spot(f, r),
      DrillKind.sweep => _sweep(f, r),
      DrillKind.target => _target(f, r),
      DrillKind.stop => _stop(f, r),
      DrillKind.structure => _structure(f, r),
      DrillKind.orderBlock => _orderBlock(f, r),
      DrillKind.fvg => _fvg(f, r),
      DrillKind.premium => _premium(f, r),
      DrillKind.srLiq => _srLiq(f, r),
      DrillKind.breakout => _breakout(f, r),
      DrillKind.reversal => _reversal(f, r),
      DrillKind.rangeDev => _rangeDev(f, r),
      DrillKind.ote => _ote(f, r),
      DrillKind.candle => _candle(f, r),
      DrillKind.trap => _trap(f, r),
      DrillKind.pullback => _pullback(f, r),
      DrillKind.fomo => _fomo(f, r),
      DrillKind.plan => _plan(f, r),
    };
  }

  static double _j(math.Random r, double a, double b) => a + r.nextDouble() * (b - a);
  static double _n(math.Random r, int a, int b) => (a + r.nextInt(b - a + 1)).toDouble();

  static double _hi(List<Candle> cs, int a, int b) =>
      [for (var i = a; i <= b; i++) cs[i].h].reduce(math.max);
  static double _lo(List<Candle> cs, int a, int b) =>
      [for (var i = a; i <= b; i++) cs[i].l].reduce(math.min);
  static int _argLo(List<Candle> cs, int a, int b) {
    var k = a;
    for (var i = a; i <= b; i++) {
      if (cs[i].l < cs[k].l) k = i;
    }
    return k;
  }



  // ── Who is in control? Read one candle: buyers, sellers, or indecision.
  // t: 0 big body, 1 hammer at a low, 2 engulfing after a drop, 3 doji (built bullish, mirrored half the time).
  static Drill _candle(_F f, math.Random r) {
    final t = r.nextInt(4);
    final base = 50 + _j(r, -2, 2);
    final cs = <Candle>[];
    if (t == 1 || t == 2) {
      cs.addAll(buildLegs(base + _j(r, 10, 13), [
        [base + _j(r, 4, 6), _n(r, 3, 4)],
        [base + _j(r, 6, 8), 2],
        [base, _n(r, 3, 4)],
      ], amp: .7).candles);
    } else {
      cs.addAll(buildLegs(base - _j(r, 6, 9), [
        [base + _j(r, 2, 4), _n(r, 4, 5)],
        [base - _j(r, 0, 1.5), 3],
        [base + _j(r, .5, 1.5), 2],
      ], amp: .7).candles);
    }
    final o = cs.last.c;
    switch (t) {
      case 0:
        final c = o + _j(r, 3.8, 5.2);
        cs.add(Candle(o, c + .2, o - .2, c));
      case 1:
        final c = o + _j(r, .3, .7);
        cs.add(Candle(o, c + .25, o - _j(r, 3, 4), c));
      case 2:
        if (cs.last.o <= cs.last.c) cs.add(Candle(o + .9, o + 1.1, o - .2, o));
        final p = cs.last;
        cs.add(Candle(p.c - .1, p.o + .9, p.c - .4, p.o + .7));
      default:
        final c = o + _j(r, -.08, .08);
        cs.add(Candle(o, math.max(o, c) + _j(r, 1, 1.6), math.min(o, c) - _j(r, 1, 1.6), c));
    }
    final x = cs.length - 1;
    final n0 = cs.length;
    final last = cs.last.c;
    if (t < 3) {
      cs.addAll(buildLegs(last, [[last + _j(r, 5, 8), _n(r, 4, 5)]], amp: .6).candles);
    } else {
      cs.addAll(buildLegs(last, [[last + .6, 1], [last - .4, 1], [last + .2, 1]], amp: .5).candles);
    }
    final buyers = f.w('Buyers', 'Sellers'), sellers = f.w('sellers', 'buyers');
    final why = switch (t) {
      0 => 'A big ${f.w('green', 'red')} body with tiny wicks: $buyers pushed price all the way and held it to the close. $buyers are in control.',
      1 => 'A long ${f.w('lower', 'upper')} wick at a ${f.w('low', 'high')}: $sellers pushed price ${f.w('down', 'up')}, but ${buyers.toLowerCase()} rejected those prices and closed it back near the ${f.w('high', 'low')}. ${f.w('Bullish', 'Bearish')} rejection.',
      2 => 'The ${f.w('green', 'red')} body engulfs the previous ${f.w('red', 'green')} body after a ${f.w('drop', 'rally')}. Control flipped: $buyers took over.',
      _ => 'Open and close are almost the same with wicks on both sides: a doji. Neither side won, so wait for the next move.',
    };
    return Drill(
      kind: DrillKind.candle,
      prompt: 'Read the highlighted candle. Who won the battle?',
      chart: f.chart(cs, n0, [
        Ann.candleHL(_d(x), C.amber, start: .1, end: .4),
      ], [
        Ann.candleHL(_d(x), t == 3 ? C.dim : f.w2(C.green, C.red), start: .05, end: .3),
      ]),
      options: const ['Buyers in control', 'Sellers in control', 'Indecision: nobody won'],
      answer: t == 3 ? 2 : (f.flip ? 1 : 0),
      why: why,
    );
  }

  // ── Trap or real? A close beyond the level, then the next candle decides.
  static Drill _trap(_F f, math.Random r) {
    final top = 60 + _j(r, -1, 1);
    final b = buildLegs(50 + _j(r, -1, 1), [
      [top, _n(r, 3, 4)],
      [top - _j(r, 5, 7), 3],
      [top + _j(r, -.3, .3), 3],
      [top - _j(r, 4, 6), 3],
      [top - _j(r, 1.5, 2.5), 2],
    ], amp: .8);
    final cs = <Candle>[...b.candles];
    final rh = _hi(cs, 0, cs.length - 1), rl = _lo(cs, b.ends[0], cs.length - 1);
    final o = cs.last.c, bc = rh + _j(r, 1.5, 2.5);
    final bI = cs.length;
    cs.add(Candle(o, bc + _j(r, .3, .8), o - .2, bc));
    final trap = r.nextBool();
    if (trap) {
      final k = rh - _j(r, 1.5, 2.5);
      cs.add(Candle(bc, bc + .3, k - .3, k));
    } else {
      final k = bc + _j(r, 1.2, 2);
      cs.add(Candle(bc, k + .3, bc - .4, k));
    }
    final n0 = cs.length;
    if (trap) {
      cs.addAll(buildLegs(cs.last.c, [[rh - .8, 2], [rl - _j(r, 1, 3), 6]], amp: .7).candles);
    } else {
      cs.addAll(buildLegs(cs.last.c, [[rh + .8, 3], [rh + _j(r, 8, 11), 5]], amp: .6).candles);
    }
    final end = cs.length + 1.0, x = n0 - 1.0;
    return Drill(
      kind: DrillKind.trap,
      prompt: 'Price closed ${f.w('above resistance', 'below support')}. Read the next candle: trap or real breakout?',
      chart: f.chart(cs, n0, [
        f.hline(0, end, rh, C.red, text: f.w('resistance', 'support'), start: .1, end: .4),
        Ann.candleHL(_d(bI), C.amber, start: .2, end: .5),
      ], [
        trap
            ? f.tag(x + 1, rh - 6, f.w('BULL TRAP', 'BEAR TRAP'), C.red, start: .1, end: .3)
            : f.tag(x + 1, rh + 9, 'REAL', C.green, start: .1, end: .3),
        trap
            ? f.arrow(x + 2, rh - 2, end - 2, rl - 1, C.red, start: .3, end: .8)
            : f.arrow(x + 3, rh + 2, end - 2, rh + 8, C.green, start: .3, end: .8),
      ]),
      options: [
        'Trap: it failed. ${f.w('Sell', 'Buy')} toward the range ${f.w('low', 'high')}',
        'Real: it held. ${f.w('Buy', 'Sell')} the continuation',
      ],
      answer: trap ? 0 : 1,
      why: trap
          ? 'The next candle closed straight back ${f.w('below resistance', 'above support')}: no follow-through. ${f.w('Breakout buyers', 'Breakdown sellers')} are trapped and their exits push price the other way.'
          : 'The next candle closed even further ${f.w('above', 'below')} the level: follow-through. The breakout was accepted, and the retest held.',
    );
  }

  // ── Swing buy zone: tap the flip zone (old resistance) in a pullback.
  static Drill _pullback(_F f, math.Random r) {
    final s0 = 42 + _j(r, -2, 2);
    final b = buildLegs(s0, [
      [s0 + _j(r, 9, 11), _n(r, 4, 5)],
      [s0 + _j(r, 4, 6), 3],
      [s0 + _j(r, 14, 16), _n(r, 4, 5)],
      [s0 + _j(r, 9, 11), 3],
      [s0 + _j(r, 22, 25), _n(r, 4, 5)],
    ], amp: .8);
    final cs = <Candle>[...b.candles];
    final rI = _argHiI(cs, b.ends[1] + 1, b.ends[3]), res = cs[rI].h;
    final hh = _hi(cs, b.ends[3], cs.length - 1);
    cs.addAll(buildLegs(cs.last.c, [[res + _j(r, 4, 5), 2]], amp: .6).candles);
    final n0 = cs.length;
    cs.addAll(buildLegs(cs.last.c, [[res + .3, 2]], amp: .5).candles);
    final eI = cs.length - 1;
    cs.addAll(buildLegs(cs.last.c, [[hh + _j(r, 4, 7), 6]], amp: .7).candles);
    final end = cs.length + 1.0;
    final a = f.p(res - 2), c = f.p(res + 1.2);
    return Drill(
      kind: DrillKind.pullback,
      prompt:
          '${f.w('Uptrend', 'Downtrend')}: price broke ${f.w('above an old high', 'below an old low')} and is pulling back. Tap where you would plan the swing ${f.w('buy', 'sell')}.',
      chart: f.chart(cs, n0, [], [
        f.zone(_d(rI), end, res + 1.2, res - 2, C.teal, text: 'FLIP ZONE', glow: true, start: .05, end: .3),
        f.ring(_d(eI), cs[eI].l, C.green, start: .4, end: .6),
      ]),
      bandLo: math.min(a, c),
      bandHi: math.max(a, c),
      xLo: _d(rI),
      why:
          'The old ${f.w('high (resistance)', 'low (support)')} was broken, so it tends to flip into ${f.w('support', 'resistance')}. Planning the entry there gives a small stop beyond the zone and the trend as your target.',
    );
  }

  // ── FOMO check: a hard move just happened. Chase, wait, or fade?
  static Drill _fomo(_F f, math.Random r) {
    final base = 52 + _j(r, -1, 1);
    final cs = <Candle>[
      ...buildLegs(base, [[base + 4, 3], [base - 1, 3], [base + 3.8, 3], [base, 2]], amp: .6).candles,
    ];
    final lv = _hi(cs, 0, cs.length - 1);
    cs.addAll(buildLegs(cs.last.c, [[lv + 2, 2], [lv + 5, 2], [lv + _j(r, 7, 9), 2]], amp: .6).candles);
    final o = cs.last.c;
    final bI = cs.length;
    cs.add(Candle(o, o + _j(r, 3.6, 4.4), o - .2, o + _j(r, 3.2, 3.5)));
    final n0 = cs.length, top = cs[bI].h;
    final pull = r.nextBool();
    if (pull) {
      cs.addAll(buildLegs(cs.last.c, [[lv + 3, 2], [lv + .5, 3], [lv + 5, 2], [top + 3, 4]], amp: .6).candles);
    } else {
      cs.addAll(buildLegs(cs.last.c, [[top + 1, 2], [top - .5, 1], [top + 6, 4]], amp: .5).candles);
    }
    final end = cs.length + 1.0;
    return Drill(
      kind: DrillKind.fomo,
      prompt:
          'You missed the ${f.w('breakout', 'breakdown')}. A huge ${f.w('green', 'red')} candle just printed and you feel the urge to jump in. What do you do?',
      chart: f.chart(cs, n0, [
        f.hline(0, end, lv, C.teal, text: f.w('breakout level', 'breakdown level'), start: .1, end: .4),
        Ann.candleHL(_d(bI), C.amber, start: .2, end: .5),
      ], [
        pull
            ? f.tag(_d(n0 + 4), lv - 3, 'PLANNED ENTRY', C.green, start: .2, end: .5)
            : f.tag(_d(n0 + 2), top + 9, 'NO PULLBACK: NO TRADE', C.dim, start: .2, end: .5),
      ]),
      options: [
        '${f.w('Buy', 'Sell')} now before it runs away',
        'Wait for a pullback to the level, or skip it',
        '${f.w('Sell', 'Buy')} it: it has moved too far',
      ],
      answer: 1,
      why: pull
          ? 'Price pulled back to the ${f.w('breakout', 'breakdown')} level, where a planned entry had a small stop. Chasing the top of the big candle would likely have been stopped out first.'
          : 'This time price kept running without a pullback, and that is fine: a missed trade costs nothing. Chasing a huge candle means a bad price and a wide stop, and fading a strong move has no setup.',
    );
  }

  // ── Stick to the plan: price is near your stop. Move it, keep it, or add?
  static Drill _plan(_F f, math.Random r) {
    final s = 50 + _j(r, -2, 2);
    final cs = <Candle>[
      ...buildLegs(s + _j(r, 8, 10), [[s, _n(r, 4, 5)]], amp: .7).candles,
    ];
    final o = cs.last.c;
    final eI = cs.length;
    cs.add(Candle(o, o + 1.6, o - .4, o + 1.4));
    final entry = cs[eI].c, stop = _lo(cs, 0, eI) - 1.2, tp = entry + 2 * (entry - stop);
    cs.addAll(buildLegs(entry, [[entry + 1.2, 2], [stop + 1.2, 3]], amp: .4).candles);
    final n0 = cs.length;
    final stopped = r.nextBool();
    if (stopped) {
      cs.addAll(buildLegs(cs.last.c, [[stop - 1.5, 2], [stop - 4, 4]], amp: .6).candles);
    } else {
      cs.addAll(buildLegs(cs.last.c, [[stop + .9, 1], [tp + .5, 7]], amp: .4).candles);
    }
    final end = cs.length + 1.0;
    return Drill(
      kind: DrillKind.plan,
      prompt:
          'Your ${f.w('long', 'short')} is going against you and price is close to your stop. The setup was valid. What do you do?',
      chart: f.chart(cs, n0, [
        f.hline(_d(eI) - 1, end, entry, C.cyan, text: 'entry', start: .1, end: .3),
        f.hline(_d(eI) - 1, end, stop, C.red, text: 'stop', start: .2, end: .4),
        f.hline(_d(eI) - 1, end, tp, C.green, text: 'target', start: .3, end: .5),
      ], [
        stopped
            ? f.tag(end - 4, stop - 6, 'PLANNED -1R', C.amber, start: .3, end: .6)
            : f.tag(end - 4, tp + 3, '+2R', C.green, start: .3, end: .6),
      ]),
      options: const [
        'Move the stop further away to give it room',
        'Keep the stop where the plan put it',
        'Add more to improve the average price',
      ],
      answer: 1,
      why: stopped
          ? 'Price hit the stop for a planned -1R loss. Moving the stop or adding size would have turned it into -2R or worse. Small, planned losses keep you in the game.'
          : 'Price held and reached the target for +2R. The stop sat where the idea is wrong, not where it hurts. Keep it, either way.',
    );
  }

  static double _d(int i) => i.toDouble();

  // ── Deviation or acceptance: a close outside the range, then the next candle decides.
  static Drill _rangeDev(_F f, math.Random r) {
    final top = 64 + _j(r, -1, 1), bot = 52 + _j(r, -1, 1);
    final b = buildLegs(56 + _j(r, -1, 1), [
      [top, _n(r, 3, 4)],
      [bot, _n(r, 3, 4)],
      [top + _j(r, -.4, .4), _n(r, 3, 4)],
      [bot + _j(r, -.4, .4), _n(r, 3, 4)],
      [(top + bot) / 2 + _j(r, -1, 1), 3],
    ], amp: .8);
    final cs = <Candle>[...b.candles];
    final rh = _hi(cs, 0, cs.length - 1), rl = _lo(cs, 0, cs.length - 1), eq = (rh + rl) / 2;
    cs.addAll(buildLegs(cs.last.c, [[rl + 1, 2]], amp: .6).candles);
    final o = cs.last.c, c = rl - _j(r, 2, 2.8);
    cs.add(Candle(o, o + .3, rl - _j(r, 3, 4), c)); // closes below the range
    final dev = r.nextBool();
    if (dev) {
      final k = rl + _j(r, 2, 3);
      cs.add(Candle(c, k + .4, c - .4, k)); // back inside
    } else {
      final k = c - _j(r, 1.5, 2.5);
      cs.add(Candle(c, rl - .8, k - .4, k)); // keeps going
    }
    final n0 = cs.length;
    if (dev) {
      cs.addAll(buildLegs(cs.last.c, [[rl + .9, 2], [eq, 3], [rh + .3, 4]], amp: .8).candles);
    } else {
      cs.addAll(buildLegs(cs.last.c, [[rl - .9, 2], [rl - _j(r, 9, 12), 5]], amp: .6).candles);
    }
    final end = cs.length + 1.0, x = n0 - 1.0;
    return Drill(
      kind: DrillKind.rangeDev,
      prompt:
          'Price closed ${f.w('below the range low', 'above the range high')}. Read the next candle. Deviation, or acceptance outside the range?',
      chart: f.chart(cs, n0, [
        f.hline(0, end, rh, C.red, text: f.w('range high', 'range low'), id: 'rh', start: .1, end: .4),
        f.hline(0, end, rl, C.green, text: f.w('range low', 'range high'), id: 'rl', start: .2, end: .5),
      ], [
        dev
            ? f.tag(x + 1, rl + 6, 'RECLAIM', C.green, start: .1, end: .3)
            : f.tag(x + 1, rl - 7, 'ACCEPTED', C.red, start: .1, end: .3),
        dev
            ? f.arrow(x + 3, rl + 2, end - 2, rh - 1, C.green, start: .3, end: .8)
            : f.arrow(x + 3, rl - 2, end - 2, rl - 9, C.red, start: .3, end: .8),
      ]),
      options: [
        'Deviation: back inside, target the ${f.w('range high', 'range low')}',
        'Acceptance: the ${f.w('breakdown', 'breakout')} continues',
      ],
      answer: dev ? 0 : 1,
      why: dev
          ? 'The next candle closed back inside the range: the move outside failed (a deviation). Trapped traders fuel the run to the other side of the range.'
          : 'Price stayed outside and the next candle closed even further away. That is acceptance: the range is broken and the move continues.',
    );
  }

  // ── Find the OTE: tap the 62-79% retracement of the impulse leg.
  static Drill _ote(_F f, math.Random r) {
    final s0 = 48 + _j(r, -2, 2);
    final b = buildLegs(s0, [
      [s0 + _j(r, 3, 5), 3],
      [s0 - _j(r, 3, 5), 3],
      [s0 + _j(r, 20, 24), _n(r, 4, 6)],
    ], amp: .8);
    final cs = <Candle>[...b.candles];
    final lI = _argLo(cs, b.ends[0], b.ends[1] + 1), l = cs[lI].l;
    final h0 = _hi(cs, 0, cs.length - 1);
    cs.addAll(buildLegs(cs.last.c, [[h0 - .3 * (h0 - l), 2]], amp: .6).candles);
    final n0 = cs.length;
    final hI = _argHiI(cs, b.ends[1], n0 - 1), h = cs[hI].h, rg = h - l;
    double fib(double x) => h - x * rg;
    cs.addAll(buildLegs(cs.last.c, [[fib(.705) + .45, 2]], amp: .6).candles);
    final eI = cs.length - 1;
    cs.addAll(buildLegs(cs.last.c, [[h + .2 * rg, 6]], amp: .9).candles);
    final end = cs.length + 1.0, hx = hI.toDouble();
    final lo = f.p(fib(.79)), hi = f.p(fib(.62));
    return Drill(
      kind: DrillKind.ote,
      prompt:
          'A strong ${f.w('bullish', 'bearish')} leg broke structure and price is pulling back. Tap the OTE ${f.w('buy', 'sell')} zone.',
      chart: f.chart(cs, n0, [
        f.hline(lI.toDouble(), end, l, C.dim, text: f.w('swing low', 'swing high'), start: .1, end: .4),
        f.hline(hx, end, h, C.dim, text: f.w('swing high', 'swing low'), start: .2, end: .5),
      ], [
        f.zone(hx, end, fib(.62), fib(.79), C.green, text: 'OTE 62-79%', glow: true, start: .05, end: .3),
        f.hline(hx, end, fib(.5), C.amber, text: '50%', start: .2, end: .4),
        f.ring(eI.toDouble(), cs[eI].l, C.green, start: .5, end: .7),
      ]),
      bandLo: math.min(lo, hi),
      bandHi: math.max(lo, hi),
      xLo: hx,
      why:
          'The OTE is the 62 to 79 percent retracement of the impulse leg, measured from the swing ${f.w('low to the swing high', 'high to the swing low')}. It sits deep in ${f.w('discount', 'premium')}, and price ${f.w('rallied', 'dropped')} from it.',
    );
  }

  // ── S/R or liquidity: a fresh level with a strong reaction, or equal lows with weakening bounces.
  static Drill _srLiq(_F f, math.Random r) {
    final l = 50 + _j(r, -2, 2);
    final strong = r.nextBool();
    final cs = <Candle>[];
    if (strong) {
      cs.addAll(buildLegs(l + _j(r, 14, 18), [
        [l, _n(r, 5, 6)],
        [l + _j(r, 11, 14), _n(r, 4, 5)],
        [l + _j(r, 4, 6), _n(r, 4, 5)],
      ], amp: 1.0).candles);
    } else {
      cs.addAll(buildLegs(l + _j(r, 12, 15), [
        [l, _n(r, 4, 5)],
        [l + _j(r, 7, 8.5), 3],
        [l + _j(r, -.2, .2), 3],
        [l + _j(r, 4.5, 5.5), 2],
        [l + _j(r, -.2, .2), 2],
        [l + _j(r, 2.5, 3.2), 2],
        [l + _j(r, 1.2, 1.6), 1],
      ], amp: .8).candles);
    }
    final lvl = _lo(cs, 0, cs.length - 1);
    final firstI = _argLo(cs, 0, 7);
    final n0 = cs.length;
    if (strong) {
      cs.addAll(buildLegs(cs.last.c, [[lvl + 1.4, 2]], amp: .7).candles);
      final o = cs.last.c;
      cs.add(Candle(o, o + 2.6, lvl + .2, o + 2.3)); // rejection right on the level
      cs.addAll(buildLegs(cs.last.c, [[lvl + _j(r, 11, 14), _n(r, 4, 5)]], amp: .9).candles);
    } else {
      final o = cs.last.c;
      cs.add(Candle(o, o + .4, lvl - _j(r, 3, 4), lvl + .8)); // run through the stops
      cs.addAll(buildLegs(lvl + .8, [[lvl + _j(r, 8, 11), _n(r, 4, 5)]], amp: .9).candles);
    }
    final end = cs.length + 1.0, x = n0 + (strong ? 2.0 : 0.0);
    final side = f.w('support', 'resistance');
    return Drill(
      kind: DrillKind.srLiq,
      prompt:
          'Price is heading back to this level. Will it act as real $side, or is it liquidity that gets run through?',
      chart: f.chart(cs, n0, [
        f.hline(firstI.toDouble(), end, lvl, C.cyan, text: 'level', start: .1, end: .4),
      ], [
        strong
            ? f.tag(x, lvl - 5, 'HELD', C.green, start: .4, end: .6)
            : f.tag(x, lvl - 6, 'SWEPT', C.red, start: .3, end: .5),
        if (strong) f.ring(x, lvl + .2, C.green, start: .3, end: .5) else f.ring(x, cs[n0].l, C.red, start: .2, end: .4),
      ], checks: strong
          ? const [CheckItem('Fresh: one touch', CheckState.pass), CheckItem('Fast, big reaction', CheckState.pass)]
          : const [CheckItem('Many equal touches', CheckState.fail), CheckItem('Bounces getting weaker', CheckState.fail)]),
      options: ['Real $side: likely to hold', 'Liquidity: likely to be run through'],
      answer: strong ? 0 : 1,
      why: strong
          ? 'The level was touched once and price left fast and far. A fresh level with a strong reaction usually holds on the first retest.'
          : 'Equal touches again and again, each bounce smaller: orders were used up and stops piled up beyond the level. Obvious levels like this get swept.',
    );
  }

  // ── Breakout checklist: which checkpoint is missing?
  static Drill _breakout(_F f, math.Random r) {
    final b = buildLegs(50 + _j(r, -2, 2), [
      [64 + _j(r, -.5, .5), _n(r, 4, 5)],
      [56 + _j(r, -1, 1), 3],
      [64 + _j(r, -.3, .3), 3],
      [59 + _j(r, -1, 0), 3],
      [62.6, 2],
    ], amp: .9);
    final cs = <Candle>[...b.candles];
    final lvl = _hi(cs, 0, cs.length - 1);
    final v = r.nextInt(4); // 0 wick only, 1 weak candle, 2 retest fails, 3 valid
    final o0 = cs.last.c;
    cs.add(Candle(o0, lvl - .5, o0 - .3, lvl - .9)); // creep up to the level
    final bI = cs.length;
    final o = cs.last.c;
    int n0;
    switch (v) {
      case 0:
        final c = lvl - _j(r, .8, 1.6);
        cs.add(Candle(o, lvl + _j(r, 2.5, 4), math.min(o, c) - .4, c));
        n0 = cs.length;
        cs.addAll(buildLegs(cs.last.c, [[lvl - _j(r, 9, 12), _n(r, 5, 6)]], amp: .9).candles);
      case 1:
        cs.add(Candle(o, lvl + .7, o - .2, lvl + .3)); // closes just above, small body
        n0 = cs.length;
        cs.addAll(buildLegs(cs.last.c, [[lvl - _j(r, 9, 12), _n(r, 5, 6)]], amp: .9).candles);
      case 2:
        final c = lvl + _j(r, 3, 4);
        cs.add(Candle(o, c + .4, o - .3, c));
        cs.add(Candle(c, c + .3, lvl - 2.2, lvl - 1.8)); // retest closes back inside
        n0 = cs.length;
        cs.addAll(buildLegs(cs.last.c, [[lvl - _j(r, 8, 11), _n(r, 4, 6)]], amp: .9).candles);
      default:
        final c = lvl + _j(r, 3, 4);
        cs.add(Candle(o, c + .4, o - .3, c));
        cs.add(Candle(c, c + .3, lvl + .5, lvl + 1.1)); // retest holds above
        n0 = cs.length;
        cs.addAll(buildLegs(cs.last.c, [[lvl + _j(r, 9, 12), _n(r, 4, 6)]], amp: .9).candles);
    }
    final end = cs.length + 1.0, bx = bI.toDouble();
    final up = f.w('above', 'below');
    const miss = [
      'The body closed back inside: only the wick broke the level. That is a sweep, not a breakout.',
      'The candle barely closed beyond the level with a small body. No momentum, no conviction: it fell back.',
      'The breakout candle was strong, but the retest closed back inside the level. A real breakout holds its retest.',
      'Body close beyond, strong candle, and the retest held. Every checkpoint passed: a real breakout.',
    ];
    return Drill(
      kind: DrillKind.breakout,
      prompt:
          'Price pushed $up ${f.w('resistance', 'support')}. Check it against the breakout checklist. What is missing?',
      chart: f.chart(cs, n0, [
        f.hline(0, end, lvl, C.amber, text: f.w('resistance', 'support'), start: .1, end: .4),
        Ann.candleHL(bx, C.cyan, start: .7, end: .9),
      ], [
        v == 3
            ? f.tag(bx + 1, lvl + 9, 'REAL BREAKOUT', C.green, start: .2, end: .4)
            : f.tag(bx + 1, lvl + 7, 'FAKEOUT', C.red, start: .2, end: .4),
      ]),
      options: [
        'A body close beyond the level',
        'Momentum: a strong candle',
        'A retest that holds',
        'Nothing: it is a valid breakout',
      ],
      answer: v,
      why: miss[v],
    );
  }

  // ── Reversal checklist: rejection and CHoCH at a key level.
  static Drill _reversal(_F f, math.Random r) {
    final b = buildLegs(40 + _j(r, -2, 2), [
      [54 + _j(r, -1, 1), 4],
      [48 + _j(r, -1, 1), 3],
      [60 + _j(r, -.5, .5), _n(r, 3, 4)],
      [54 + _j(r, -.5, .5), 3],
      [58.6, 2],
    ], amp: .9);
    final cs = <Candle>[...b.candles];
    final ph = _hi(cs, 0, cs.length - 1);
    final hlI = _argLo(cs, b.ends[2], cs.length - 1);
    final hl = cs[hlI].l;
    final zt = ph + 5, zb = ph + .4;
    final v = r.nextInt(3); // 0 no rejection, 1 no CHoCH, 2 valid
    final o = cs.last.c;
    if (v == 0) {
      cs.add(Candle(o, zt + 1.4, o - .3, zt + 1)); // closes through the zone
      final n0 = cs.length;
      cs.addAll(buildLegs(cs.last.c, [[zt - .5, 2], [zt + _j(r, 7, 10), _n(r, 4, 5)]], amp: .8).candles);
      return _rev(f, cs, n0, v, zt, zb, hl, hlI);
    }
    cs.add(Candle(o, ph + _j(r, 2.5, 3.8), o - 1, o - .8)); // rejection wick into the zone
    if (v == 1) {
      cs.addAll(buildLegs(cs.last.c, [[hl + _j(r, 1.5, 2.5), 2], [ph - 1, 2]], amp: .7).candles);
      final n0 = cs.length;
      cs.addAll(buildLegs(cs.last.c, [[zt + _j(r, 6, 9), _n(r, 5, 6)]], amp: .8).candles);
      return _rev(f, cs, n0, v, zt, zb, hl, hlI);
    }
    cs.addAll(buildLegs(cs.last.c, [[ph - 2.5, 2]], amp: .7).candles);
    cs.add(Candle(cs.last.c, cs.last.c + .3, hl - 2.8, hl - 2.4)); // CHoCH
    final n0 = cs.length;
    cs.addAll(buildLegs(cs.last.c, [[hl - .4, 2], [hl - _j(r, 9, 12), _n(r, 4, 5)]], amp: .8).candles);
    return _rev(f, cs, n0, v, zt, zb, hl, hlI);
  }

  static Drill _rev(_F f, List<Candle> cs, int n0, int v, double zt, double zb, double hl, int hlI) {
    final end = cs.length + 1.0;
    final tops = f.w('top', 'bottom');
    const why = [
      'There was no rejection: the candle closed straight through the zone. Strong closes through a level are breakouts, not reversals.',
      'The rejection wick was there, but price never closed beyond the last swing. No CHoCH, so it was only a pullback and the trend continued.',
      'Key level, rejection wick, then a close beyond the last swing (CHoCH). All checkpoints passed: the reversal was real.',
    ];
    return Drill(
      kind: DrillKind.reversal,
      prompt:
          'The trend ran into a higher-timeframe zone. Is this a confirmed $tops, or is a reversal checkpoint missing?',
      chart: f.chart(cs, n0, [
        f.zone(2, end, zt, zb, C.red, text: 'HTF ZONE', start: .1, end: .4),
        f.hline(hlI.toDouble(), end, hl, C.amber, text: f.w('last higher low', 'last lower high'), start: .2, end: .5),
      ], [
        v == 2
            ? f.tag(n0 - 1.0, hl - 7, 'REVERSAL', C.red, start: .2, end: .4)
            : f.tag(n0 - 1.0, zt + 4, 'NO REVERSAL', C.green, start: .2, end: .4),
      ]),
      options: const [
        'A rejection candle at the level',
        'A structure break (CHoCH)',
        'Nothing: the reversal is confirmed',
      ],
      answer: v,
      why: why[v],
    );
  }

  // ── BOS or CHoCH: an uptrend (mirrored: downtrend), then a close beyond a level.
  static Drill _structure(_F f, math.Random r) {
    final b = buildLegs(40 + _j(r, -2, 2), [
      [52 + _j(r, -1, 1), _n(r, 4, 5)],
      [46 + _j(r, -1, 1), 3],
      [60 + _j(r, -1, 1), _n(r, 3, 4)],
      [54 + _j(r, -1, 1), 3],
      [68 + _j(r, -1, 1), _n(r, 3, 4)],
      [61 + _j(r, -1, 1), 3],
    ], amp: 1.0);
    final cs = <Candle>[...b.candles];
    final hhI = b.ends[4];
    final hh = _hi(cs, 0, cs.length - 1);
    final hlI = _argLo(cs, hhI, cs.length - 1);
    final hl = cs[hlI].l;
    final bos = r.nextBool();
    int kI;
    if (bos) {
      cs.addAll(buildLegs(cs.last.c, [[hh - _j(r, 1.5, 2.5), _n(r, 2, 3)]], amp: .9).candles);
      kI = cs.length;
      final o = cs.last.c, c = hh + _j(r, 2.2, 3.5);
      cs.add(Candle(o, c + .4, o - .4, c));
      cs.addAll(buildLegs(c, [
        [hh + _j(r, .8, 1.4), 2],
        [hh + _j(r, 8, 11), _n(r, 4, 5)],
      ], amp: .9).candles);
    } else {
      cs.addAll(buildLegs(cs.last.c, [[hl + _j(r, 2.5, 4), _n(r, 2, 3)]], amp: .9).candles);
      kI = cs.length;
      final o = cs.last.c, c = hl - _j(r, 2.2, 3.5);
      cs.add(Candle(o, o + .4, c - .4, c));
      cs.addAll(buildLegs(c, [
        [hl - _j(r, .8, 1.4), 2],
        [hl - _j(r, 8, 11), _n(r, 4, 5)],
      ], amp: .9).candles);
    }
    final n0 = kI + 1, end = cs.length + 1.0, kx = kI.toDouble();
    return Drill(
      kind: DrillKind.structure,
      prompt:
          'The trend was ${f.w('up (higher highs, higher lows)', 'down (lower lows, lower highs)')}. The last candle closed beyond a level. Is it a BOS or a CHoCH?',
      chart: f.chart(cs, n0, [
        f.hline(hhI.toDouble(), end, hh, C.green, text: f.w('last high', 'last low'), id: 'hh', start: .1, end: .4),
        f.hline(hlI.toDouble(), end, hl, C.amber, text: f.w('last higher low', 'last lower high'), id: 'hl', start: .2, end: .5),
        Ann.candleHL(kx, C.cyan, start: .7, end: .9),
      ], [
        bos
            ? f.tag(kx, hh + 6, 'BOS', C.green, start: .05, end: .25)
            : f.tag(kx, hl - 6, 'CHoCH', C.red, start: .05, end: .25),
        bos
            ? f.arrow(kx + 2, hh + 2, end - 3, hh + 9, C.green, start: .4, end: .85)
            : f.arrow(kx + 2, hl - 2, end - 3, hl - 9, C.red, start: .4, end: .85),
      ]),
      options: const ['BOS: the trend continues', 'CHoCH: the trend may be turning'],
      answer: bos ? 0 : 1,
      why: bos
          ? 'The candle closed beyond the last ${f.w('high', 'low')}, in the direction of the trend. That is a break of structure: the trend continues.'
          : 'The candle closed beyond the last ${f.w('higher low', 'lower high')}, against the trend. That is a change of character: the first sign of a reversal.',
    );
  }

  // ── Find the order block: tap the last opposite candle before the displacement.
  static Drill _orderBlock(_F f, math.Random r) {
    final top = 70 + _j(r, -2, 2);
    final b = buildLegs(60 + _j(r, -2, 2), [
      [top, _n(r, 3, 4)],
      [top - _j(r, 7, 9), 3],
      [top - _j(r, 3, 5), 2],
      [top - _j(r, 13, 16), _n(r, 3, 4)],
    ], amp: 1.0);
    final cs = <Candle>[...b.candles];
    final obI = cs.length - 1; // last down candle of the drop
    final ob = cs[obI];
    final prevHi = _hi(cs, 0, obI);
    final m = ob.c + _j(r, 5, 7);
    cs.add(Candle(ob.c, m + .5, ob.c - .3, m));
    final c2 = prevHi + _j(r, 2, 4);
    cs.add(Candle(m, c2 + .5, m - .4, c2));
    cs.addAll(buildLegs(c2, [[c2 - _j(r, 2, 3), 2]], amp: .8).candles);
    final n0 = cs.length;
    cs.addAll(buildLegs(cs.last.c, [
      [(ob.h + ob.o) / 2, _n(r, 4, 5)],
      [prevHi + _j(r, 9, 12), _n(r, 5, 6)],
    ], amp: .9).candles);
    final ox = obI.toDouble(), end = cs.length + 1.0;
    final lo = f.p(ob.l - 1), hi = f.p(ob.h + 1);
    return Drill(
      kind: DrillKind.orderBlock,
      prompt:
          'Price displaced ${f.w('up', 'down')} and broke structure. Tap the ${f.w('bullish', 'bearish')} order block that started the move.',
      chart: f.chart(cs, n0, [
        f.hline(_argHiI(cs, 0, obI).toDouble(), n0 + 1.0, prevHi, C.faint, start: .1, end: .4),
      ], [
        Ann.candleHL(ox, C.green, start: .02, end: .2),
        f.zone(ox, end, ob.h, ob.l, C.green,
            text: f.w('BULLISH OB', 'BEARISH OB'), glow: true, start: .1, end: .4),
        f.tag(ox + 1, ob.l - 4, f.w('LAST DOWN CANDLE', 'LAST UP CANDLE'), C.green, start: .3, end: .5),
      ]),
      bandLo: math.min(lo, hi),
      bandHi: math.max(lo, hi),
      xLo: ox - 1.5,
      xHi: ox + 1.5,
      why:
          'The order block is the last ${f.w('down', 'up')} candle before the strong move that broke structure. Price came back to it and ${f.w('rallied', 'dropped')} again.',
    );
  }

  // ── Find the FVG: tap the gap between candle 1's wick and candle 3's wick.
  static Drill _fvg(_F f, math.Random r) {
    final base = 52 + _j(r, -2, 2);
    final b = buildLegs(base - 4, [
      [base + _j(r, 4, 6), _n(r, 3, 4)],
      [base, _n(r, 3, 4)],
    ], amp: 1.0);
    final cs = <Candle>[...b.candles];
    final o = cs.last.c;
    final a = Candle(o, o + 1.2, o - .5, o + 1); // candle 1
    final big = _j(r, 7, 10);
    final mI = cs.length + 1;
    final bm = Candle(a.c, a.c + big + .4, a.c - .2, a.c + big); // candle 2
    final gapTop = a.h + _j(r, 3, 5);
    final c3 = Candle(bm.c, bm.c + 2, gapTop, bm.c + 1.6); // candle 3
    cs.addAll([a, bm, c3]);
    cs.addAll(buildLegs(c3.c, [[c3.c + _j(r, 2, 4), 3]], amp: .8).candles);
    final n0 = cs.length;
    cs.addAll(buildLegs(cs.last.c, [
      [(a.h + gapTop) / 2, _n(r, 3, 4)],
      [c3.h + _j(r, 6, 9), _n(r, 4, 6)],
    ], amp: .8).candles);
    final mx = mI.toDouble(), end = cs.length + 1.0;
    final lo = f.p(a.h - .8), hi = f.p(gapTop + .8);
    return Drill(
      kind: DrillKind.fvg,
      prompt: 'Price shot ${f.w('up', 'down')} fast. Tap the fair value gap it left behind.',
      chart: f.chart(cs, n0, const [], [
        Ann.candleHL(mx - 1, C.dim, start: .02, end: .15),
        Ann.candleHL(mx + 1, C.dim, start: .08, end: .2),
        f.zone(mx - 1, end, gapTop, a.h, C.violet, text: 'FVG', glow: true, start: .15, end: .4),
      ]),
      bandLo: math.min(lo, hi),
      bandHi: math.max(lo, hi),
      xLo: mx - 2.5,
      xHi: mx + 2.5,
      why:
          'A fair value gap is the space between the ${f.w('high', 'low')} of candle 1 and the ${f.w('low', 'high')} of candle 3 around a big candle. Price traded through it too fast, then came back to fill it.',
    );
  }

  // ── Premium or discount: is the pullback in the right half of the leg?
  static Drill _premium(_F f, math.Random r) {
    final low = 42 + _j(r, -2, 2), high = 72 + _j(r, -2, 2);
    final b = buildLegs(52 + _j(r, -2, 2), [
      [low, _n(r, 3, 4)],
      [high, _n(r, 6, 7)],
    ], amp: 1.0);
    final cs = <Candle>[...b.candles];
    final lI = _argLo(cs, 0, b.ends[0] + 1), hI = _argHiI(cs, 0, cs.length - 1);
    final l = cs[lI].l, h = cs[hI].h, eq = (l + h) / 2;
    final disc = r.nextBool();
    final p = disc ? l + (h - l) * _j(r, .2, .36) : l + (h - l) * _j(r, .64, .8);
    cs.addAll(buildLegs(cs.last.c, [[p, _n(r, 3, 5)]], amp: .9).candles);
    final n0 = cs.length;
    final px = n0 - 1.0;
    if (disc) {
      cs.addAll(buildLegs(p, [[h + _j(r, 3, 5), _n(r, 6, 7)]], amp: .9).candles);
    } else {
      cs.addAll(buildLegs(p, [
        [l + (h - l) * .3, _n(r, 4, 5)],
        [h + _j(r, 3, 5), _n(r, 6, 7)],
      ], amp: .9).candles);
    }
    final end = cs.length + 1.0, x0 = lI.toDouble();
    return Drill(
      kind: DrillKind.premium,
      prompt:
          'This is a ${f.w('bullish', 'bearish')} leg from swing ${f.w('low', 'high')} to swing ${f.w('high', 'low')}. Price has pulled back to the marked candle. What do you do?',
      chart: f.chart(cs, n0, [
        f.ring(px, cs[n0 - 1].c, C.cyan, start: .7, end: .9),
        f.tag(px, cs[n0 - 1].c - 5, 'PRICE', C.cyan, start: .75, end: .95),
      ], [
        f.zone(x0, end, h, eq, C.red, text: f.w('PREMIUM', 'DISCOUNT'), dim: .7, start: .02, end: .25),
        f.zone(x0, end, eq, l, C.green, text: f.w('DISCOUNT', 'PREMIUM'), dim: .7, start: .08, end: .3),
        f.hline(x0, end, eq, C.text, text: 'EQ 50%', start: .1, end: .35),
      ]),
      options: [
        f.w('Discount: a good area to buy', 'Premium: a good area to sell'),
        f.w('Premium: too expensive, wait for a deeper pullback', 'Discount: too cheap to sell, wait for a higher pullback'),
      ],
      answer: disc ? 0 : 1,
      why: disc
          ? 'Price is ${f.w('below', 'above')} the 50% level of the leg, in ${f.w('discount', 'premium')}. In a ${f.w('bullish', 'bearish')} leg that is where you look to ${f.w('buy', 'sell')}.'
          : 'Price has not reached the 50% level yet, so it is still in ${f.w('premium', 'discount')}. ${f.w('Buying', 'Selling')} here gives a poor price; it went deeper first.',
    );
  }

  static int _argHiI(List<Candle> cs, int a, int b) {
    var k = a;
    for (var i = a; i <= b; i++) {
      if (cs[i].h > cs[k].h) k = i;
    }
    return k;
  }

  // ── Spot the pool: a range with equal highs and lows; tap where the asked pool rests.
  static Drill _spot(_F f, math.Random r) {
    final top = _j(r, 66, 72), bot = top - _j(r, 10, 14), mid = (top + bot) / 2;
    final b = buildLegs(mid - _j(r, 2, 4), [
      [top, _n(r, 4, 5)],
      [bot, _n(r, 3, 4)],
      [top + _j(r, -.3, .3), _n(r, 3, 4)],
      [bot + _j(r, -.3, .3), _n(r, 3, 4)],
      [top + _j(r, -.3, .3), _n(r, 3, 4)],
      [mid, 3],
    ], amp: 1.1);
    final cs = <Candle>[...b.candles];
    final first = b.ends.first;
    final n0 = cs.length;
    final level = _hi(cs, 0, n0 - 1), floor = _lo(cs, first, n0 - 1);
    cs.addAll(buildLegs(mid, [[level - 1.2, 3]], amp: 1.0).candles);
    final sI = cs.length;
    cs.add(Candle(cs.last.c, level + _j(r, 3, 4.5), cs.last.c - .6, level - 1.8));
    cs.addAll(buildLegs(level - 1.8, [[mid - 2, 3]], amp: 1.0).candles);
    final end = cs.length + 1.0;
    final lo = f.p(level - 1.2), hi = f.p(level + 9);
    return Drill(
      kind: DrillKind.spot,
      prompt: 'Tap the chart where the ${f.w('BUY-SIDE', 'SELL-SIDE')} liquidity rests.',
      chart: f.chart(cs, n0, const [], [
        f.zone(first.toDouble(), end, level + 3.2, level + .2, C.amber,
            text: f.w('BUY-SIDE LIQUIDITY', 'SELL-SIDE LIQUIDITY'), glow: true, start: .05, end: .35),
        f.zone(first.toDouble(), end, floor - .2, floor - 3.2, C.cyan,
            text: f.w('SELL-SIDE LIQUIDITY', 'BUY-SIDE LIQUIDITY'), dim: .45, start: .1, end: .4),
        f.ring(sI.toDouble(), cs[sI].h, C.red, start: .6, end: .8),
        f.tag(sI.toDouble(), cs[sI].h + 4, 'SWEPT', C.red, start: .7, end: .9),
      ]),
      bandLo: math.min(lo, hi),
      bandHi: math.max(lo, hi),
      why: f.w(
        'Buy-side liquidity rests just ABOVE the equal highs: sellers\' stop losses and breakout buy orders. Price ran up to collect it, then turned.',
        'Sell-side liquidity rests just BELOW the equal lows: buyers\' stop losses and breakdown sell orders. Price ran down to collect it, then turned.',
      ),
    );
  }

  /// Equal highs (2 or 3 touches) followed by a pullback. Returns candles,
  /// the index of the first touch and the highest high.
  static (List<Candle>, int, double) _equalHighs(math.Random r) {
    final top = _j(r, 66, 72);
    final touches = 2 + r.nextInt(2);
    final legs = <List<double>>[[top, _n(r, 4, 6)]];
    for (var t = 1; t < touches; t++) {
      legs.add([top - _j(r, 7, 10), _n(r, 3, 4)]);
      legs.add([top + _j(r, -.3, .3), _n(r, 3, 4)]);
    }
    legs.add([top - _j(r, 6, 8), _n(r, 3, 4)]);
    final b = buildLegs(top - _j(r, 16, 20), legs, amp: 1.1);
    return (b.candles, b.ends.first, _hi(b.candles, 0, b.candles.length - 1));
  }

  // ── Sweep or breakout: the last candle pierces the equal highs. Read its close.
  static Drill _sweep(_F f, math.Random r) {
    final (base, first, level) = _equalHighs(r);
    final cs = <Candle>[...base];
    cs.addAll(buildLegs(cs.last.c, [[level - _j(r, 1.6, 2.4), 2]], amp: .9).candles);
    final pI = cs.length;
    final o = cs.last.c;
    final isSweep = r.nextBool();
    if (isSweep) {
      final c = level - _j(r, 1, 2.2);
      cs.add(Candle(o, level + _j(r, 2.5, 4.5), math.min(o, c) - _j(r, .3, .8), c));
      cs.addAll(buildLegs(c, [[level - _j(r, 11, 14), _n(r, 5, 6)]], amp: 1.0).candles);
    } else {
      final c = level + _j(r, 2.5, 3.8);
      cs.add(Candle(o, c + _j(r, .3, .7), o - .4, c));
      cs.addAll(buildLegs(c, [
        [level + _j(r, 1.1, 1.6), _n(r, 2, 3)],
        [level + _j(r, 9, 13), _n(r, 4, 5)],
      ], amp: .8).candles);
    }
    final n0 = pI + 1, end = cs.length + 1.0, px = pI.toDouble();
    final line = f.hline(first.toDouble(), end, level, C.amber,
        text: f.w('equal highs', 'equal lows'), start: .1, end: .4);
    return Drill(
      kind: DrillKind.sweep,
      prompt: 'The last candle pushed through the equal ${f.w('highs', 'lows')}. Sweep or breakout?',
      chart: f.chart(
        cs,
        n0,
        [line, Ann.candleHL(px, C.cyan, start: .7, end: .9)],
        isSweep
            ? [
                f.tag(px, cs[pI].h + 4, 'SWEEP', C.red, start: .05, end: .25),
                f.arrow(px + 1, level - 2, px + 5, level - 10, C.red, start: .3, end: .8),
              ]
            : [
                f.tag(px, cs[pI].h + 4, 'BREAKOUT', C.green, start: .05, end: .25),
                f.arrow(px + 3, level + 2, end - 3, level + 9, C.green, start: .4, end: .85),
              ],
        checks: isSweep
            ? [
                const CheckItem('Wick beyond', CheckState.pass),
                const CheckItem('Closed back inside', CheckState.pass),
              ]
            : [
                const CheckItem('Body closed beyond', CheckState.pass),
                const CheckItem('Retest held', CheckState.pass),
              ],
      ),
      options: const ['Sweep: expect a reversal', 'Breakout: expect continuation'],
      answer: isSweep ? 0 : 1,
      why: isSweep
          ? 'Only the wick got through. The candle closed back ${f.w('below', 'above')} the level: the stops were taken and price reversed.'
          : 'The body closed ${f.w('above', 'below')} the level and the retest held. That is acceptance, not a sweep, so price continued.',
    );
  }

  /// Old swing low, equal highs, a sweep of them and a displacement candle
  /// through the last pullback (CHoCH). Shared by the target and stop drills.
  static ({List<Candle> cs, int first, double level, int sI, int slI, double sl, double pl})
      _sweepSetup(math.Random r) {
    final top = _j(r, 66, 72);
    final legs = <List<double>>[
      [top - _j(r, 20, 24), _n(r, 4, 5)], // old swing low
      [top, _n(r, 5, 6)],
      [top - _j(r, 7, 9), 3],
      [top + _j(r, -.3, .3), _n(r, 3, 4)],
      [top - _j(r, 6, 7.5), 3],
      [top - 1.5, 2],
    ];
    final b = buildLegs(top - _j(r, 10, 14), legs, amp: 1.0);
    final cs = <Candle>[...b.candles];
    final first = b.ends[1];
    final level = _hi(cs, 0, cs.length - 1);
    final slI = _argLo(cs, 0, first);
    final sl = cs[slI].l;
    final pl = _lo(cs, first, cs.length - 1);
    final sI = cs.length;
    final sc = level - 1.5;
    cs.add(Candle(cs.last.c, level + _j(r, 3, 4.5), cs.last.c - .5, sc));
    cs.add(Candle(sc, sc + .4, pl - 3, pl - 2.4)); // displacement through the pullback
    return (cs: cs, first: first, level: level, sI: sI, slI: slI, sl: sl, pl: pl);
  }

  // ── Next target: after the sweep and displacement, where is price drawn?
  static Drill _target(_F f, math.Random r) {
    final s = _sweepSetup(r);
    final cs = s.cs;
    final n0 = cs.length;
    cs.addAll(buildLegs(cs.last.c, [
      [s.pl, 2],
      [s.sl - _j(r, 2, 3.5), _n(r, 5, 7)],
    ], amp: 1.0).candles);
    final tI = _argLo(cs, n0, cs.length - 1);
    final end = cs.length + 1.0;
    final right = '${f.w('Sell', 'Buy')}-side liquidity ${f.w('below', 'above')} the old swing ${f.w('low', 'high')}';
    final opts = [
      right,
      f.w('Back above the swept highs', 'Back below the swept lows'),
      'Into a range: liquidity no longer matters',
    ]..shuffle(r);
    return Drill(
      kind: DrillKind.target,
      prompt:
          'The equal ${f.w('highs', 'lows')} were swept and price displaced ${f.w('down', 'up')}. Where is price drawn next?',
      chart: f.chart(cs, n0, [
        f.hline(s.first.toDouble(), n0 + 2.0, s.level, C.amber,
            text: f.w('swept highs', 'swept lows'), start: .1, end: .4),
        f.tag(s.sI.toDouble(), cs[s.sI].h + 4, 'SWEEP', C.red, start: .6, end: .85),
      ], [
        f.hline(s.slI.toDouble(), end, s.sl, C.cyan,
            text: f.w('sell-side liquidity', 'buy-side liquidity'), start: .05, end: .35),
        f.ring(tI.toDouble(), cs[tI].l, C.cyan, start: .7, end: .9),
        f.tag(tI.toDouble(), cs[tI].l - 5, 'TARGET', C.cyan, start: .8, end: .95),
      ]),
      options: opts,
      answer: opts.indexOf(right),
      why: f.w(
        'Buy-side liquidity was just used up. The draw flips to the opposite pool: the sell stops below the old swing low.',
        'Sell-side liquidity was just used up. The draw flips to the opposite pool: the buy stops above the old swing high.',
      ),
    );
  }

  // ── Stop placement: which stop survives the retest after a sweep entry?
  static Drill _stop(_F f, math.Random r) {
    final s = _sweepSetup(r);
    final cs = s.cs;
    final n0 = cs.length;
    final e = cs.last.c; // entry at the displacement close
    final w = cs[s.sI].h; // sweep wick
    final crowd = s.level + .5, safe = w + 1.2, tight = e + 2;
    final hit = (crowd + w) / 2; // retest wick: beyond crowd + tight, short of safe
    cs.add(Candle(e, e + 4.4, e - .3, e + 4));
    cs.add(Candle(e + 4, hit, e + 3.6, s.level - 2.4));
    cs.addAll(buildLegs(s.level - 2.4, [[s.sl - _j(r, 1, 3), _n(r, 6, 8)]], amp: 1.0).candles);
    final labels = ['A', 'B', 'C']..shuffle(r);
    final levels = [tight, crowd, safe]; // labels[i] names levels[i]
    final x0 = s.sI - 3.0;
    Ann line(int i, Color col, {double st = .2, double en = .5}) => f.hline(
      x0, n0 + 3.0 + 2 * i, levels[i], col, text: labels[i], id: 'stop$i', start: st, end: en);
    final hx = n0 + 1.0;
    final dir = f.w('sell', 'buy');
    return Drill(
      kind: DrillKind.stop,
      prompt:
          'The equal ${f.w('highs', 'lows')} were swept and price broke ${f.w('down', 'up')}. You $dir at the last close. Where is the safest stop?',
      chart: f.chart(cs, n0, [
        f.hline(s.first.toDouble(), n0 - 1.0, s.level, C.faint, start: .1, end: .3),
        f.tag(n0 - 1.0, e - 4, 'ENTRY', C.violet, start: .55, end: .7),
        line(0, C.dim, st: .6, en: .8),
        line(1, C.dim, st: .65, en: .85),
        line(2, C.dim, st: .7, en: .9),
      ], [
        line(0, C.red, st: .05, en: .25),
        line(1, C.red, st: .05, en: .25),
        line(2, C.green, st: .05, en: .25),
        f.ring(hx, hit, C.red, start: .35, end: .55),
        f.tag(hx + 3, hit + 5, 'RETEST', C.red, start: .45, end: .65),
      ]),
      options: [for (final l in const ['A', 'B', 'C']) 'Stop at $l'],
      answer: const ['A', 'B', 'C'].indexOf(labels[2]),
      why:
          'Stop ${labels[2]} sits beyond the sweep wick: the only place where the $dir idea is truly wrong. '
          'Stop ${labels[0]} (tight) and stop ${labels[1]} (just beyond the old ${f.w('highs', 'lows')}, with the crowd) both got hit when price came back to retest.',
    );
  }
}
