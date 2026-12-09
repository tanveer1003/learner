import 'dart:math' as math;

import 'package:flutter/material.dart';

class Candle {
  final double o, h, l, c;
  const Candle(this.o, this.h, this.l, this.c);
  bool get bull => c >= o;
}

enum OKind { zone, hline, tag, arrow, ring, candleHL, path }

/// One animated annotation drawn on the chart.
/// Coordinates: x = candle index (fractional ok), y = price (0..100).
class Ann {
  final OKind kind;
  final double x1, y1, x2, y2;
  final List<Offset> pts; // for path
  final Color color;
  final String text;
  final double start, end; // animation window inside the step (0..1)
  final bool temp; // only visible during its own step
  final bool dashed;
  final String
  id; // a later annotation with the same id restyles/replaces this one
  final double dim; // 0..1 opacity factor (fade out zones that price ignores)
  final bool glow; // pulsing halo (the zone price is respecting)
  final bool grow; // zones: animate width from the left (false = fade in place)
  const Ann(
    this.kind, {
    this.x1 = 0,
    this.y1 = 0,
    this.x2 = 0,
    this.y2 = 0,
    this.pts = const [],
    this.color = const Color(0xFF12B7FF),
    this.text = '',
    this.start = 0.2,
    this.end = 0.7,
    this.temp = false,
    this.dashed = false,
    this.id = '',
    this.dim = 1,
    this.glow = false,
    this.grow = true,
  });

  static Ann zone(
    double x1,
    double x2,
    double yTop,
    double yBot,
    Color c, {
    String text = '',
    double start = .2,
    double end = .6,
    bool temp = false,
    String id = '',
    double dim = 1,
    bool glow = false,
    bool grow = true,
  }) => Ann(
    OKind.zone,
    id: id,
    dim: dim,
    glow: glow,
    grow: grow,
    x1: x1,
    x2: x2,
    y1: yTop,
    y2: yBot,
    color: c,
    text: text,
    start: start,
    end: end,
    temp: temp,
  );

  static Ann hline(
    double x1,
    double x2,
    double y,
    Color c, {
    String text = '',
    double start = .2,
    double end = .6,
    bool dashed = true,
    bool temp = false,
    String id = '',
  }) => Ann(
    OKind.hline,
    id: id,
    x1: x1,
    x2: x2,
    y1: y,
    y2: y,
    color: c,
    text: text,
    start: start,
    end: end,
    dashed: dashed,
    temp: temp,
  );

  static Ann tag(
    double x,
    double y,
    String text,
    Color c, {
    double start = .3,
    double end = .5,
    bool temp = false,
    String id = '',
  }) => Ann(
    OKind.tag,
    id: id,
    x1: x,
    y1: y,
    text: text,
    color: c,
    start: start,
    end: end,
    temp: temp,
  );

  static Ann arrow(
    double x1,
    double y1,
    double x2,
    double y2,
    Color c, {
    double start = .3,
    double end = .8,
    bool temp = false,
  }) => Ann(
    OKind.arrow,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: c,
    start: start,
    end: end,
    temp: temp,
  );

  static Ann ring(
    double x,
    double y,
    Color c, {
    double start = .1,
    double end = .4,
    bool temp = false,
  }) => Ann(
    OKind.ring,
    x1: x,
    y1: y,
    color: c,
    start: start,
    end: end,
    temp: temp,
  );

  static Ann candleHL(
    double x,
    Color c, {
    double start = .1,
    double end = .4,
    bool temp = false,
  }) =>
      Ann(OKind.candleHL, x1: x, color: c, start: start, end: end, temp: temp);

  static Ann path(
    List<Offset> pts,
    Color c, {
    double start = .1,
    double end = .8,
    bool temp = false,
  }) => Ann(OKind.path, pts: pts, color: c, start: start, end: end, temp: temp);
}

enum CheckState { pass, fail, wait }

/// A chip shown under the chart, e.g. "OB #2 respected" (pass) or "OB #1 broken" (fail).
class CheckItem {
  final String label;
  final CheckState state;
  const CheckItem(this.label, this.state);
}

class LessonStep {
  final String title; // short, shown on the step rail
  final String sub; // tiny caption on the rail
  final String caption; // narration shown under the chart
  final int visible; // number of candles revealed at the end of this step
  final List<Ann> overlays;
  final List<CheckItem> checks;
  final String? say; // spoken text if different from [caption]
  final int ms;
  // Diagram lessons (Scene): ids are node ids or edge keys like "a>b".
  final List<String> show; // appear in this step
  final List<String> gone; // disappear in this step
  final List<String> hot; // highlighted (glow) during this step
  final List<String> flow; // edge keys with a packet travelling along them
  final Map<String, String> vals; // new text: node label, or edge label
  final Map<String, Offset> moves; // node id -> new position (0..1)
  final Map<String, Color> tints; // node id -> new colour (stays)
  final Phrase? phrase; // language lessons (single phrase)
  final Convo? convo; // language lessons (situation dialogue)
  String get spoken => say ?? caption;
  const LessonStep({
    required this.title,
    required this.sub,
    required this.caption,
    required this.visible,
    this.overlays = const [],
    this.checks = const [],
    this.say,
    this.ms = 4200,
    this.show = const [],
    this.gone = const [],
    this.hot = const [],
    this.flow = const [],
    this.vals = const {},
    this.moves = const {},
    this.tints = const {},
    this.phrase,
    this.convo,
  });
}

/// One word (or letter form) inside a language phrase.
class PhrasePart {
  final String ar, tr, en;
  const PhrasePart(this.ar, this.tr, this.en);
}

/// What a language-lesson step shows: the phrase in script, how to say it, what it means.
class Phrase {
  final String ar, tr, en;
  final List<PhrasePart> parts;
  final String? arSay; // what the native voice says if different from [ar]
  /// Recall step: the meaning is shown first and the learner says the phrase
  /// before tapping "Show answer" (retrieval practice).
  final bool recall;
  const Phrase(
    this.ar,
    this.tr,
    this.en, {
    this.parts = const [],
    this.arSay,
    this.recall = false,
  });
}

/// One spoken line in a situation. [who] is 'them' (the other person) or 'you'.
class Turn {
  final String who, ar, tr, en;
  final List<PhrasePart> parts;
  const Turn(this.who, this.ar, this.tr, this.en, {this.parts = const []});
}

/// A wrong-or-right reply the learner can tap on their turn.
class Choice {
  final String ar, tr, en;
  const Choice(this.ar, this.tr, this.en);
}

/// One exchange: the other person speaks, then it is your turn.
/// With [choices] the learner picks the reply (choices[0] is the right one);
/// without, the learner repeats the line out loud.
class Convo {
  final Turn them, you;
  final List<Choice> choices;
  const Convo(this.them, this.you, {this.choices = const []});
}

enum NShape { box, round, db }

/// A box, pill or database in a diagram lesson. x/y are 0..1 of the canvas.
class SNode {
  final String id, label, sub;
  final double x, y, w, h;
  final Color color;
  final NShape shape;
  const SNode(
    this.id,
    this.label, {
    this.sub = '',
    required this.x,
    required this.y,
    this.w = .18,
    this.h = 0,
    this.color = const Color(0xFF12B7FF),
    this.shape = NShape.box,
  });
}

class SEdge {
  final String from, to, label;
  final Color color;
  const SEdge(
    this.from,
    this.to, {
    this.label = '',
    this.color = const Color(0xFF8A97AB),
  });
  String get key => '$from>$to';
}

/// The picture of a diagram lesson (used instead of candles).
class Scene {
  final String title;
  final List<SNode> nodes;
  final List<SEdge> edges;
  const Scene(this.title, this.nodes, this.edges);
}

class QuizQ {
  final String q;
  final List<String> options;
  final int answer;
  final String why;
  const QuizQ(this.q, this.options, this.answer, this.why);
}

class Lesson {
  final String id, title, hook, emoji;
  final Color accent;
  final List<Candle> candles;
  final Scene? scene;
  final List<LessonStep> steps;
  final List<String> keyPoints;
  final QuizQ quiz;
  final String lang; // 'ar' | 'fa' | 'en' (target language of a language lesson)
  final String arTitle,
      role; // situation lessons: Arabic place name, other person's role
  final IconData? icon;
  const Lesson({
    required this.id,
    required this.title,
    required this.hook,
    required this.emoji,
    required this.accent,
    this.candles = const [],
    this.scene,
    required this.steps,
    required this.keyPoints,
    required this.quiz,
    this.lang = 'ar',
    this.arTitle = '',
    this.role = '',
    this.icon,
  });

  bool get isConvo => steps.isNotEmpty && steps.first.convo != null;

  bool get isLang => steps.isNotEmpty && steps.first.phrase != null;

  /// English course: explanations and meanings are in Urdu (right to left).
  bool get urduUi => lang == 'en';

  double get minP =>
      candles.isEmpty ? 0 : candles.map((c) => c.l).reduce(math.min);
  double get maxP =>
      candles.isEmpty ? 100 : candles.map((c) => c.h).reduce(math.max);
}

class Course {
  final String id, title, tagline, level;
  final IconData icon;
  final Color accent;
  final List<Lesson> lessons;
  final bool comingSoon;

  /// Shows the Liquidity Drills practice card on the course page.
  final bool drills;
  const Course({
    required this.id,
    required this.title,
    required this.tagline,
    required this.level,
    required this.icon,
    required this.accent,
    this.lessons = const [],
    this.comingSoon = false,
    this.drills = false,
  });
}

/// Builds candles from swing "legs" so lesson authors only think in swings.
/// Each leg is (targetPrice, candleCount). Returns candles plus the index of each leg's last candle.
class LegBuild {
  final List<Candle> candles;
  final List<int> ends;
  LegBuild(this.candles, this.ends);
}

LegBuild buildLegs(double start, List<List<double>> legs, {double amp = 1.6}) {
  final out = <Candle>[];
  final ends = <int>[];
  var prev = start;
  var k = 0;
  for (final leg in legs) {
    final target = leg[0];
    final n = leg[1].toInt();
    for (var j = 0; j < n; j++) {
      final last = j == n - 1;
      final base = prev + (target - prev) / (n - j);
      final noise = last ? 0.0 : math.sin((k + 1) * 2.3) * amp;
      final cl = base + noise;
      final o = prev;
      final up = target >= o;
      final wickA = (1 + (math.sin((k + 2) * 1.7).abs())) * amp * .55;
      final wickB = (1 + (math.cos((k + 3) * 1.3).abs())) * amp * .55;
      var hi = math.max(o, cl) + (up ? wickB : wickA);
      var lo = math.min(o, cl) - (up ? wickA : wickB);
      if (last) {
        if (up) hi = math.max(hi, target + amp * .5);
        if (!up) lo = math.min(lo, target - amp * .5);
      }
      out.add(Candle(o, hi, lo, cl));
      prev = cl;
      k++;
    }
    ends.add(out.length - 1);
  }
  return LegBuild(out, ends);
}
