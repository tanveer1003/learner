import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/progress.dart';
import '../core/theme.dart';
import '../data/trading_drills.dart';
import '../data/models.dart';
import '../widgets/chart_painter.dart';

/// Trading practice: a new generated chart every round. Answer by tapping the
/// chart or picking an option, then watch the chart play out the answer.
/// [kinds] limits the drill types (a course's set, or one lesson's topic).
class DrillScreen extends StatefulWidget {
  final List<DrillKind> kinds;
  final String title;
  const DrillScreen({
    super.key,
    this.kinds = DrillKind.values,
    this.title = 'Trading Drills',
  });

  @override
  State<DrillScreen> createState() => _DrillScreenState();
}

class _DrillScreenState extends State<DrillScreen> with TickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(vsync: this);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);
  final _rng = math.Random();
  final _focus = FocusNode();

  DrillKind? mode; // null = mixed
  late Drill d;
  int step = 0; // 0 = question, 1 = answer shown
  int? picked;
  Offset? tapAt;
  bool? right;
  int streak = 0, score = 0, total = 0;

  @override
  void initState() {
    super.initState();
    if (widget.kinds.length == 1) mode = widget.kinds.first;
    _next();
  }

  @override
  void dispose() {
    _ctl.dispose();
    _pulse.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Mixed mode favours weak and unpractised drill types.
  DrillKind _pickKind() {
    final ks = widget.kinds;
    final w = [
      for (final k in ks)
        (Progress.I.drillKinds[k.name]?[1] ?? 0) == 0 ? 2.5 : 1 + 3 * (1 - Progress.I.mastery(k.name)),
    ];
    var x = _rng.nextDouble() * w.reduce((a, b) => a + b);
    for (var i = 0; i < ks.length; i++) {
      x -= w[i];
      if (x <= 0 && ks[i] != _last) return ks[i];
    }
    return ks[_rng.nextInt(ks.length)];
  }

  DrillKind? _last;

  void _next() {
    final k = mode ?? _pickKind();
    _last = k;
    setState(() {
      d = TradingDrills.make(k, _rng);
      step = 0;
      picked = null;
      tapAt = null;
      right = null;
    });
    _ctl.duration = const Duration(milliseconds: 1500);
    _ctl.forward(from: 0);
  }

  void _answer(bool ok) {
    setState(() {
      right = ok;
      step = 1;
      total++;
      if (ok) {
        score++;
        streak++;
      } else {
        streak = 0;
      }
    });
    Progress.I.drill(ok, streak, kind: d.kind.name);
    HapticFeedback.lightImpact();
    _ctl.duration = const Duration(milliseconds: 2200);
    _ctl.forward(from: 0);
  }

  void _pick(int i) {
    if (right != null) return;
    picked = i;
    _answer(i == d.answer);
  }

  void _tap(Offset pos, Size size) {
    if (right != null || !d.tap || _ctl.value < .5) return;
    tapAt = pos;
    _answer(d.hit(
      ChartPainter.priceAt(d.chart, size, pos.dy),
      ChartPainter.indexAt(d.chart, size, pos.dx),
    ));
  }

  void _setMode(DrillKind? k) {
    if (mode == k) return;
    mode = k;
    _next();
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (right != null &&
        (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.arrowRight)) {
      _next();
      return KeyEventResult.handled;
    }
    if (right == null && !d.tap) {
      const digits = [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3];
      final i = digits.indexOf(k);
      if (i >= 0 && i < d.options.length) {
        _pick(i);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Focus(
          autofocus: true,
          focusNode: _focus,
          onKeyEvent: _key,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 40),
                children: [
                  _top(),
                  const SizedBox(height: 10),
                  _modes(),
                  const SizedBox(height: 14),
                  _prompt(),
                  const SizedBox(height: 12),
                  _chart(),
                  _checks(),
                  const SizedBox(height: 12),
                  if (d.tap) _tapHint() else ..._options(),
                  _feedback(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _top() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: sans(20, w: FontWeight.w900)),
              AnimatedBuilder(
                animation: Progress.I,
                builder: (_, __) => Text(
                  'BEST STREAK ${Progress.I.drillBest}  ·  ALL TIME ${Progress.I.drillRight}/${Progress.I.drillTotal}',
                  style: mono(10, color: C.dim, w: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        _stat(Icons.local_fire_department_rounded, '$streak', streak > 0 ? C.amber : C.faint),
        const SizedBox(width: 8),
        _stat(Icons.check_rounded, '$score/$total', C.green),
      ],
    );
  }

  Widget _stat(IconData icon, String v, Color col) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: col.withOpacity(.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: col.withOpacity(.5)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: col),
        const SizedBox(width: 4),
        Text(v, style: mono(12, color: col, w: FontWeight.w800)),
      ],
    ),
  );

  Widget _modes() {
    Widget chip(DrillKind? k, String label, IconData icon) {
      final on = mode == k;
      final seen = k != null && (Progress.I.drillKinds[k.name]?[1] ?? 0) > 0;
      final m = k == null ? 0.0 : Progress.I.mastery(k.name);
      final mc = m >= .8 ? C.green : (m >= .5 ? C.amber : C.red);
      return GestureDetector(
        onTap: () => _setMode(k),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: on ? C.amber.withOpacity(.16) : C.panel2,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: on ? C.amber : C.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: on ? C.amber : C.dim),
              const SizedBox(width: 6),
              Text(label, style: sans(12.5, color: on ? C.text : C.dim, w: FontWeight.w700)),
              if (seen) ...[
                const SizedBox(width: 6),
                Text('${(m * 100).round()}%', style: mono(10.5, color: mc, w: FontWeight.w800)),
              ],
            ],
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: Progress.I,
      builder: (_, __) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (widget.kinds.length > 1) chip(null, 'Mixed (weakest first)', Icons.shuffle_rounded),
          for (final k in widget.kinds) chip(k, k.label, k.icon),
        ],
      ),
    );
  }

  Widget _prompt() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: C.amber.withOpacity(.14),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(d.kind.label.toUpperCase(), style: mono(10, color: C.amber, w: FontWeight.w800)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(d.prompt, style: sans(16.5, w: FontWeight.w700, h: 1.35))),
      ],
    );
  }

  Widget _chart() {
    final col = right == null ? C.amber : (right! ? C.green : C.red);
    return Container(
      decoration: glowCard(glow: col, active: right != null || d.tap),
      padding: const EdgeInsets.only(top: 6),
      child: LayoutBuilder(
        builder: (_, box) {
          final aspect = box.maxWidth < 560 ? 1.15 : 16 / 9;
          return AspectRatio(
            aspectRatio: aspect,
            child: LayoutBuilder(
              builder: (_, c) {
                final size = Size(c.maxWidth, c.maxHeight);
                return MouseRegion(
                  cursor: d.tap && right == null ? SystemMouseCursors.precise : MouseCursor.defer,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (e) => _tap(e.localPosition, size),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_ctl, _pulse]),
                      builder: (_, __) => ClipRect(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: ChartPainter(d.chart, step, _ctl.value, _pulse.value),
                          foregroundPainter: tapAt == null ? null : _TapMark(tapAt!, right! ? C.green : C.red),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _checks() {
    if (step == 0) return const SizedBox.shrink();
    final items = d.chart.steps[1].checks;
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final c in items)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: C.green.withOpacity(.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: C.green.withOpacity(.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_rounded, size: 14, color: C.green),
                  const SizedBox(width: 4),
                  Text(c.label, style: mono(11, color: C.green, w: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _tapHint() {
    if (right != null) return const SizedBox.shrink();
    return Row(
      children: [
        const Icon(Icons.touch_app_rounded, size: 18, color: C.dim),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            d.xHi < 1e8 ? 'Tap it on the chart: the right candles at the right price.' : 'Tap the price level on the chart.',
            style: sans(13, color: C.dim, w: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  List<Widget> _options() {
    final answered = right != null;
    return [
      for (var i = 0; i < d.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: answered ? null : () => _pick(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: answered && i == d.answer
                    ? C.green.withOpacity(.12)
                    : answered && i == picked
                    ? C.red.withOpacity(.12)
                    : C.panel2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: answered && i == d.answer
                      ? C.green
                      : answered && i == picked
                      ? C.red
                      : C.line,
                ),
              ),
              child: Row(
                children: [
                  Text('${i + 1}', style: mono(12, color: C.faint, w: FontWeight.w800)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(d.options[i], style: sans(14.5, w: FontWeight.w600))),
                  if (answered && i == d.answer)
                    const Icon(Icons.check_circle_rounded, color: C.green, size: 18),
                  if (answered && i == picked && i != d.answer)
                    const Icon(Icons.cancel_rounded, color: C.red, size: 18),
                ],
              ),
            ),
          ),
        ),
    ];
  }

  Widget _feedback() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: right == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(14),
              decoration: glowCard(glow: right! ? C.green : C.red, active: true),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    right! ? (streak > 1 ? 'Correct  ·  $streak in a row  ·  +10 XP' : 'Correct  ·  +10 XP') : 'Not quite',
                    style: sans(15, color: right! ? C.green : C.red, w: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(d.why, style: sans(13.5, color: C.text, w: FontWeight.w500, h: 1.45)),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: C.amber,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: _next,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text('Next drill', style: sans(14, color: Colors.black, w: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Where the learner tapped: a dot and a dashed price line.
class _TapMark extends CustomPainter {
  final Offset at;
  final Color color;
  _TapMark(this.at, this.color);

  @override
  void paint(Canvas c, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    for (var x = 10.0; x < size.width - 10; x += 10) {
      c.drawLine(Offset(x, at.dy), Offset(math.min(x + 5, size.width - 10), at.dy), p);
    }
    c.drawCircle(at, 9, Paint()..color = color.withOpacity(.25));
    c.drawCircle(at, 4.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TapMark o) => o.at != at || o.color != color;
}

/// Entry card on a course page.
class DrillTile extends StatelessWidget {
  final Course course;
  const DrillTile({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final kinds = courseDrills[course.id] ?? DrillKind.values;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DrillScreen(kinds: kinds, title: '${course.title.replaceFirst('Trading: ', '')} Drills'),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: glowCard(glow: C.amber, active: true),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: C.amber.withOpacity(.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.fitness_center_rounded, color: C.amber),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Practice: test yourself', style: sans(16, w: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Endless new charts, checked answers, explanations. ${kinds.map((k) => k.label).join(' · ')}',
                      style: sans(12.5, color: C.dim, w: FontWeight.w500, h: 1.35),
                    ),
                    const SizedBox(height: 6),
                    AnimatedBuilder(
                      animation: Progress.I,
                      builder: (_, __) => Text(
                        Progress.I.drillTotal == 0
                            ? '${kinds.length} DRILL TYPES  ·  +10 XP EACH'
                            : 'MASTERY ${(kinds.map((k) => Progress.I.mastery(k.name)).reduce((a, b) => a + b) / kinds.length * 100).round()}%  ·  BEST STREAK ${Progress.I.drillBest}',
                        style: mono(10, color: C.faint, w: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded, color: C.amber, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
