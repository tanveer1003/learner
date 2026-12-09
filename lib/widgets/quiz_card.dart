import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';
import 'lesson_widgets.dart' show bodyText;

class QuizCard extends StatefulWidget {
  final QuizQ quiz;
  final Color accent;
  final ValueChanged<bool> onAnswered;
  final bool ur; // question and explanation in Urdu, right to left
  const QuizCard({
    super.key,
    required this.quiz,
    required this.accent,
    required this.onAnswered,
    this.ur = false,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> {
  int? picked;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.ur ? TextDirection.rtl : TextDirection.ltr,
      child: _card(),
    );
  }

  Widget _card() {
    final q = widget.quiz;
    final ur = widget.ur;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: glowCard(glow: widget.accent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ur ? 'فوری جانچ' : 'QUICK CHECK',
            style: ur
                ? urdu(12.5, color: widget.accent, w: FontWeight.w700, h: 1.6)
                : mono(10, color: widget.accent, w: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            q.q,
            style: ur ? urdu(17, h: 1.9) : sans(16, h: 1.3),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < q.options.length; i++) _option(i),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: picked == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      (picked == q.answer
                              ? (ur ? 'درست!  ' : 'Correct. ')
                              : (ur ? 'صحیح نہیں۔  ' : 'Not quite. ')) +
                          q.why,
                      style: bodyText(
                        ur,
                        13,
                        color: picked == q.answer ? C.green : C.amber,
                        h: 1.4,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _option(int i) {
    final q = widget.quiz;
    final answered = picked != null;
    final isRight = i == q.answer;
    final isPicked = picked == i;
    Color border = C.line;
    Color fill = C.panel2;
    if (answered && isRight) {
      border = C.green;
      fill = C.green.withOpacity(.12);
    } else if (answered && isPicked) {
      border = C.red;
      fill = C.red.withOpacity(.12);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: answered
            ? null
            : () {
                setState(() => picked = i);
                widget.onAnswered(i == q.answer);
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: border,
              width: answered && (isRight || isPicked) ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  q.options[i],
                  textDirection: dirOf(q.options[i]),
                  textAlign: TextAlign.start,
                  style: gloss(q.options[i], sans(14, w: FontWeight.w500)),
                ),
              ),
              if (answered && isRight)
                const Icon(
                  Icons.check_circle_rounded,
                  color: C.green,
                  size: 18,
                ),
              if (answered && isPicked && !isRight)
                const Icon(Icons.cancel_rounded, color: C.red, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
