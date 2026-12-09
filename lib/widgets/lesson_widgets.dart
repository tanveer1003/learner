import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Body text: Urdu in Nastaliq when [ur], the usual sans otherwise.
TextStyle bodyText(
  bool ur,
  double size, {
  Color color = C.text,
  FontWeight w = FontWeight.w500,
  double h = 1.45,
}) => ur
    ? urdu(size * 1.08, color: color, h: 1.95)
    : sans(size, color: color, w: w, h: h);

/// The "teacher" card under the chart: short caption typed out, then the key
/// points appearing one by one, then the common mistake. [t] is step progress 0..1.
class ExplainCard extends StatelessWidget {
  final Color accent;
  final int index, total;
  final String title, caption;
  final List<String> points;
  final String? mistake;
  final double t;
  final bool ur; // explanations in Urdu, laid out right to left
  const ExplainCard({
    super.key,
    required this.accent,
    required this.index,
    required this.total,
    required this.title,
    required this.caption,
    required this.points,
    required this.mistake,
    required this.t,
    this.ur = false,
  });

  double _in(double from, double len) => ((t - from) / len).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final typed = _in(0, .22);
    final n = (caption.length * typed).floor();
    return Directionality(
      textDirection: ur ? TextDirection.rtl : TextDirection.ltr,
      child: _card(n),
    );
  }

  Widget _card(int n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: C.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ur
                ? 'مرحلہ ${index + 1} از $total  ·  $title'
                : 'STEP ${index + 1} OF $total  ·  ${title.toUpperCase()}',
            style: ur
                ? urdu(12, color: accent, w: FontWeight.w700, h: 1.6)
                : mono(10, color: accent, w: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          // Reserve the full height so the card does not jump while typing.
          Stack(
            children: [
              Opacity(
                opacity: 0,
                child: Text(caption, style: bodyText(ur, 16, h: 1.5)),
              ),
              Text(
                caption.substring(0, n) + (n < caption.length ? '|' : ''),
                style: bodyText(ur, 16, h: 1.5),
              ),
            ],
          ),
          for (var i = 0; i < points.length; i++) _point(i),
          if (mistake != null) _mistake(),
        ],
      ),
    );
  }

  Widget _point(int i) {
    final v = Curves.easeOutCubic.transform(_in(.26 + i * .16, .12));
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - v)),
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsetsDirectional.only(top: ur ? 14 : 7, end: 10),
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Text(
                  points[i],
                  style: bodyText(ur, 14, color: C.text.withOpacity(.88)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mistake() {
    final v = Curves.easeOutCubic.transform(_in(.74, .14));
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(0, 10 * (1 - v)),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: C.amber.withOpacity(.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: C.amber.withOpacity(.5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 18, color: C.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: ur ? 'عام غلطی:  ' : 'Common mistake  ',
                        style: ur
                            ? urdu(14, color: C.amber, w: FontWeight.w700)
                            : mono(11, color: C.amber, w: FontWeight.w800),
                      ),
                      TextSpan(
                        text: mistake,
                        style: bodyText(
                          ur,
                          13.5,
                          color: C.text.withOpacity(.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown before a lesson starts. Nothing plays until the learner taps Start.
class CoverCard extends StatelessWidget {
  final Color accent;
  final String hook;
  final List<String> goals;
  final int steps, minutes;
  final VoidCallback onStart;
  final bool ur;
  const CoverCard({
    super.key,
    required this.accent,
    required this.hook,
    required this.goals,
    required this.steps,
    required this.minutes,
    required this.onStart,
    this.ur = false,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ur ? TextDirection.rtl : TextDirection.ltr,
      child: _card(),
    );
  }

  Widget _label(String en, String urText, Color color) => Text(
    ur ? urText : en,
    style: ur
        ? urdu(12.5, color: color, w: FontWeight.w700, h: 1.6)
        : mono(10, color: color, w: FontWeight.w800),
  );

  Widget _card() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: glowCard(glow: accent, active: true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('BEFORE YOU START', 'شروع کرنے سے پہلے', accent),
          const SizedBox(height: 8),
          Text(
            hook,
            style: ur
                ? urdu(19, w: FontWeight.w700, h: 1.9)
                : sans(18, w: FontWeight.w700, h: 1.35),
          ),
          const SizedBox(height: 14),
          _label("YOU'LL LEARN", 'آپ سیکھیں گے', C.dim),
          const SizedBox(height: 6),
          for (final g in goals)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: ur ? 8 : 0),
                    child: Icon(Icons.check_rounded, size: 18, color: accent),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(g, style: bodyText(ur, 14, h: 1.4))),
                ],
              ),
            ),
          const SizedBox(height: 14),
          _label(
            '$steps STEPS  ·  ABOUT $minutes MIN  ·  QUIZ AT THE END',
            '$steps مراحل  ·  تقریباً $minutes منٹ  ·  آخر میں کوئز',
            C.faint,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(ur ? 'سبق شروع کریں' : 'Start lesson'),
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: ur
                    ? urdu(16, w: FontWeight.w700, h: 1.4)
                    : sans(15, w: FontWeight.w800),
              ),
            ),
          ),
          if (!ur) ...[
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Tip: press Space or the right arrow to move on',
                style: mono(10, color: C.faint),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
