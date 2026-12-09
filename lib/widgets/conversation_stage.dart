import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// A situation dialogue: the other person speaks, then it is your turn to reply.
/// On a choice turn the learner taps the right reply (every option can be heard
/// first); on a repeat turn they say the line out loud after the voice.
/// Give it `key: ValueKey(step)` so the picks reset when the step changes.
class ConversationStage extends StatefulWidget {
  final Lesson lesson;
  final int step;
  final double t, pulse;
  final void Function(String clip) onSpeak;
  const ConversationStage({
    super.key,
    required this.lesson,
    required this.step,
    required this.t,
    required this.pulse,
    required this.onSpeak,
  });

  @override
  State<ConversationStage> createState() => _ConversationStageState();
}

class _ConversationStageState extends State<ConversationStage> {
  bool solved = false;
  int? wrong; // authoring index of the last wrong pick

  Lesson get lesson => widget.lesson;
  Color get accent => lesson.accent;
  Convo get convo => lesson.steps[widget.step].convo!;
  String get prefix => '${lesson.id}_${widget.step}';
  TextDirection get dir => langDir(lesson.lang);
  bool get rtl => dir == TextDirection.rtl;
  bool get ur => lesson.urduUi;

  double _in(double from, double len) =>
      ((widget.t - from) / len).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final prev = widget.step > 0 ? lesson.steps[widget.step - 1].convo : null;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final base = (w / 420).clamp(.85, 1.35);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(),
              const SizedBox(height: 12),
              if (prev != null) ...[
                _bubble(
                  prev.them,
                  w,
                  base,
                  reveal: 1,
                  compact: true,
                  clip: '${lesson.id}_${widget.step - 1}_t',
                ),
                _bubble(
                  prev.you,
                  w,
                  base,
                  reveal: 1,
                  compact: true,
                  clip: prev.choices.isEmpty
                      ? '${lesson.id}_${widget.step - 1}_y'
                      : '${lesson.id}_${widget.step - 1}_c0',
                ),
                const SizedBox(height: 6),
              ],
              _bubble(
                convo.them,
                w,
                base,
                reveal: Curves.easeInOut.transform(_in(.02, .2)),
                textIn: _in(.2, .1),
                partsT: widget.t,
                clip: '${prefix}_t',
              ),
              const SizedBox(height: 10),
              _yourTurn(w, base),
            ],
          );
        },
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: accent.withOpacity(.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            lesson.icon ?? Icons.forum_rounded,
            size: 19,
            color: accent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            lesson.title.toUpperCase(),
            overflow: TextOverflow.ellipsis,
            style: mono(11, color: accent, w: FontWeight.w800),
          ),
        ),
        if (lesson.arTitle.isNotEmpty)
          Text(
            lesson.arTitle,
            textDirection: dirOf(lesson.arTitle),
            style: ur
                ? urdu(19, w: FontWeight.w700, h: 1.6)
                : arabic(
                    22,
                    w: FontWeight.w700,
                    color: C.text,
                    lang: lesson.lang,
                  ),
          ),
      ],
    );
  }

  Widget _bubble(
    Turn turn,
    double maxW,
    double base, {
    required double reveal,
    double textIn = 1,
    double partsT = -1,
    bool compact = false,
    String? clip,
    String? label,
    Color? tone,
  }) {
    final isYou = turn.who == 'you';
    final col = tone ?? (isYou ? C.green : accent);
    final name = label ?? (isYou ? 'YOU' : lesson.role.toUpperCase());
    final arSize = (compact ? 20.0 : 34.0) * base;
    return Align(
      alignment: isYou ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: compact ? 6 : 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW * .92),
          child: Opacity(
            opacity: compact ? .5 : 1,
            child: GestureDetector(
              onTap: clip == null ? null : () => widget.onSpeak(clip),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: compact ? 6 : 10,
                ),
                decoration: BoxDecoration(
                  color: col.withOpacity(.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: col.withOpacity(.4)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: rtl
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (!compact)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.volume_up_rounded, size: 14, color: col),
                          const SizedBox(width: 5),
                          Text(
                            name,
                            style: mono(9.5, color: col, w: FontWeight.w800),
                          ),
                        ],
                      ),
                    ClipRect(
                      child: Align(
                        alignment: rtl
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        widthFactor: reveal.clamp(0.02, 1.0),
                        child: Text(
                          turn.ar,
                          textDirection: dir,
                          softWrap: false,
                          style: target(
                            arSize,
                            w: FontWeight.w700,
                            lang: lesson.lang,
                          ),
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: textIn,
                      child: Column(
                        crossAxisAlignment: rtl
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          if (turn.tr.isNotEmpty)
                            Text(
                              turn.tr,
                              textAlign: rtl ? TextAlign.right : TextAlign.left,
                              textDirection: dirOf(turn.tr),
                              style: gloss(
                                turn.tr,
                                mono(
                                  (compact ? 10 : 12.5) * base,
                                  color: col,
                                  w: FontWeight.w700,
                                ),
                              ),
                            ),
                          if (turn.en.isNotEmpty)
                            Text(
                              turn.en,
                              textAlign: rtl ? TextAlign.right : TextAlign.left,
                              textDirection: dirOf(turn.en),
                              style: gloss(
                                turn.en,
                                sans(
                                  (compact ? 11 : 13.5) * base,
                                  color: C.text.withOpacity(.85),
                                  w: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (partsT >= 0 && turn.parts.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        textDirection: dir,
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < turn.parts.length; i++)
                            _part(turn.parts[i], i, base, col),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _part(PhrasePart p, int i, double base, Color col) {
    final v = Curves.easeOutBack.transform(_in(.34 + i * .06, .1));
    return Opacity(
      opacity: v.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, 8 * (1 - v.clamp(0.0, 1.0))),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: C.panel,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: col.withOpacity(.35)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                p.ar,
                textDirection: dir,
                style: target(18 * base, w: FontWeight.w700, lang: lesson.lang),
              ),
              if (p.tr.isNotEmpty)
                Text(
                  p.tr,
                  textDirection: dirOf(p.tr),
                  style: gloss(
                    p.tr,
                    mono(9.5 * base, color: col, w: FontWeight.w700),
                  ),
                ),
              if (p.en.isNotEmpty)
                Text(
                  p.en,
                  textDirection: dirOf(p.en),
                  style: gloss(
                    p.en,
                    sans(10.5 * base, color: C.dim, w: FontWeight.w500),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _yourTurn(double w, double base) {
    final appear = Curves.easeOutCubic.transform(_in(.5, .12));
    final cv = convo;
    if (cv.choices.isEmpty) {
      // repeat turn
      return Opacity(
        opacity: appear,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _label(
              ur
                  ? 'آپ کی باری  ·  سنیں، پھر اونچی آواز میں بولیں'
                  : 'YOUR TURN  ·  LISTEN, THEN SAY IT OUT LOUD',
              Icons.mic_rounded,
            ),
            const SizedBox(height: 6),
            _bubble(
              cv.you,
              w,
              base,
              reveal: Curves.easeInOut.transform(_in(.56, .2)),
              partsT: widget.t,
              clip: '${prefix}_y',
            ),
          ],
        ),
      );
    }
    final n = cv.choices.length;
    final order = [for (var k = 0; k < n; k++) (k + 1 + widget.step) % n];
    return Opacity(
      opacity: appear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!solved) ...[
            _label(
              ur
                  ? 'آپ کی باری  ·  سن کر صحیح جواب چنیں'
                  : 'YOUR TURN  ·  TAP TO HEAR, THEN CHOOSE THE BEST REPLY',
              Icons.touch_app_rounded,
            ),
            const SizedBox(height: 8),
            for (final k in order) _option(k, base),
            if (wrong != null) _hint(base),
          ] else ...[
            _label(
              ur ? 'شاباش! یہی صحیح جواب ہے' : 'NICE. THAT IS THE RIGHT REPLY',
              Icons.check_circle_rounded,
              color: C.green,
            ),
            const SizedBox(height: 6),
            _bubble(
              cv.you,
              w,
              base,
              reveal: 1,
              partsT: widget.t,
              clip: '${prefix}_c0',
            ),
          ],
        ],
      ),
    );
  }

  Widget _label(String text, IconData icon, {Color? color}) {
    final col = color ?? C.dim;
    return Row(
      children: [
        Icon(icon, size: 15, color: col),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            textDirection: dirOf(text),
            style: gloss(text, mono(9.5, color: col, w: FontWeight.w800)),
          ),
        ),
      ],
    );
  }

  Widget _option(int k, double base) {
    final ch = convo.choices[k];
    final bad = wrong == k;
    final col = bad ? C.red : accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () {
          widget.onSpeak('${prefix}_c$k');
          setState(() {
            if (k == 0) {
              solved = true;
              wrong = null;
            } else {
              wrong = k;
            }
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: col.withOpacity(bad ? .1 : .05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: col.withOpacity(bad ? .8 : .35)),
          ),
          child: Row(
            children: [
              Icon(
                bad ? Icons.close_rounded : Icons.volume_up_rounded,
                size: 18,
                color: col,
              ),
              const SizedBox(width: 10),
              if (rtl) ...[
                Expanded(
                  child: Text(
                    ch.tr,
                    style: mono(11.5 * base, color: C.dim, w: FontWeight.w700),
                  ),
                ),
                Text(
                  ch.ar,
                  textDirection: dir,
                  style: target(24 * base, w: FontWeight.w700, lang: lesson.lang),
                ),
              ] else ...[
                Expanded(
                  child: Text(
                    ch.ar,
                    textDirection: dir,
                    style: target(24 * base, w: FontWeight.w700, lang: lesson.lang),
                  ),
                ),
                if (ch.tr.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    ch.tr,
                    textDirection: dirOf(ch.tr),
                    style: gloss(
                      ch.tr,
                      mono(11.5 * base, color: C.dim, w: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _hint(double base) {
    final ch = convo.choices[wrong!];
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: ur
          ? Text(
              ch.en.isEmpty
                  ? 'ابھی نہیں۔ سوال دوبارہ سنیں اور کوئی اور جواب آزمائیں۔'
                  : 'ابھی نہیں: اس کا مطلب ہے "${ch.en}"۔ سوال دوبارہ سنیں اور کوئی اور جواب آزمائیں۔',
              textDirection: TextDirection.rtl,
              style: urdu(13.5 * base, color: C.amber, h: 1.8),
            )
          : Text(
              ch.en.isEmpty
                  ? 'Not quite. Listen to the question again and try another reply.'
                  : 'Not quite: that means "${ch.en}". Listen to the question again and try another.',
              style: sans(12.5 * base, color: C.amber, w: FontWeight.w500, h: 1.4),
            ),
    );
  }
}
