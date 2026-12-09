import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// The picture for a language-lesson step: the phrase is written in (right to
/// left for Arabic script, left to right for English), then how to say it, what it means, and the word-by-word breakdown.
/// [t] is step progress 0..1; [pulse] drives the speaking bars while [speaking].
class PhraseStage extends StatelessWidget {
  final Phrase phrase;
  final Color accent;
  final double t, pulse;
  final bool speaking;
  final String lang;
  final VoidCallback onListen;

  /// Recall step not answered yet: show only the meaning and a "Show answer" button.
  final bool hidden;
  final VoidCallback? onReveal;

  /// Shadowing: play the phrase a few times, slowly, so the learner speaks along.
  final VoidCallback? onShadow;
  final bool shadowing;
  const PhraseStage({
    super.key,
    required this.phrase,
    required this.accent,
    required this.t,
    required this.pulse,
    required this.speaking,
    this.lang = 'ar',
    required this.onListen,
    this.hidden = false,
    this.onReveal,
    this.onShadow,
    this.shadowing = false,
  });

  bool get _ur => lang == 'en';

  double _in(double from, double len) => ((t - from) / len).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    if (hidden) return _prompt();
    final write = Curves.easeInOut.transform(_in(0.02, .16));
    final trA = Curves.easeOutCubic.transform(_in(.2, .08));
    final enA = Curves.easeOutCubic.transform(_in(.28, .08));
    final long = phrase.ar.length > (lang == 'en' ? 18 : 14);
    final dir = langDir(lang);
    final from = dir == TextDirection.rtl
        ? Alignment.centerRight
        : Alignment.centerLeft;
    return LayoutBuilder(
      builder: (context, c) {
        final base = (c.maxWidth / 360).clamp(.8, 1.5);
        return Padding(
          padding: const EdgeInsets.all(14),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: c.maxWidth - 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The phrase, revealed in its own writing direction like handwriting.
                    GestureDetector(
                      onTap: onListen,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: accent.withOpacity(
                                .06 + (speaking ? .06 * pulse : 0),
                              ),
                              border: Border.all(
                                color: accent.withOpacity(speaking ? .6 : .25),
                              ),
                            ),
                            child: ClipRect(
                              child: Align(
                                alignment: from,
                                widthFactor: write.clamp(0.02, 1.0),
                                child: Text(
                                  phrase.ar,
                                  textDirection: dir,
                                  softWrap: false,
                                  style: target(
                                    (long ? 44 : 64) * base,
                                    w: FontWeight.w700,
                                    color: C.text,
                                    lang: lang,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 14,
                      runSpacing: 6,
                      children: [_listen(), if (onShadow != null) _shadow()],
                    ),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: trA,
                      child: Text(
                        phrase.tr,
                        textAlign: TextAlign.center,
                        textDirection: dirOf(phrase.tr),
                        style: gloss(
                          phrase.tr,
                          mono(15 * base, color: accent, w: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Opacity(
                      opacity: enA,
                      child: Text(
                        phrase.en,
                        textAlign: TextAlign.center,
                        textDirection: dirOf(phrase.en),
                        style: gloss(
                          phrase.en,
                          sans(
                            15 * base,
                            color: C.text.withOpacity(.9),
                            w: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    if (phrase.parts.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        alignment: WrapAlignment.center,
                        textDirection: dir,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < phrase.parts.length; i++)
                            _part(i, base),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Recall prompt: the meaning, a nudge to say it first, and the reveal button.
  Widget _prompt() {
    return LayoutBuilder(
      builder: (context, c) {
        final base = (c.maxWidth / 360).clamp(.8, 1.4);
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _ur ? 'انگریزی میں کیسے کہیں گے؟' : 'HOW DO YOU SAY IT?',
                    textDirection: _ur ? TextDirection.rtl : TextDirection.ltr,
                    style: _ur
                        ? urdu(14 * base, color: accent, w: FontWeight.w700, h: 1.6)
                        : mono(11, color: accent, w: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    phrase.en,
                    textAlign: TextAlign.center,
                    textDirection: dirOf(phrase.en),
                    style: gloss(
                      phrase.en,
                      sans(22 * base, w: FontWeight.w700, h: 1.3),
                    ).copyWith(fontSize: 26 * base),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _ur
                        ? 'پہلے خود اونچی آواز میں بولیں، پھر جواب دیکھیں۔'
                        : 'Say it out loud first, then check.',
                    textAlign: TextAlign.center,
                    textDirection: _ur ? TextDirection.rtl : TextDirection.ltr,
                    style: _ur
                        ? urdu(12.5 * base, color: C.dim, h: 1.7)
                        : sans(12.5, color: C.dim, w: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onReveal,
                    icon: const Icon(Icons.visibility_rounded),
                    label: Text(_ur ? 'جواب دیکھیں' : 'Show answer'),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: _ur
                          ? urdu(16, w: FontWeight.w700, h: 1.4)
                          : sans(15, w: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _shadow() {
    return GestureDetector(
      onTap: onShadow,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: accent.withOpacity(shadowing ? .2 : .06),
          border: Border.all(color: accent.withOpacity(shadowing ? .8 : .35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.record_voice_over_rounded, size: 15, color: accent),
            const SizedBox(width: 5),
            Text(
              _ur ? 'ساتھ بولیں ×3' : 'SHADOW ×3',
              textDirection: _ur ? TextDirection.rtl : TextDirection.ltr,
              style: _ur
                  ? urdu(11.5, color: accent, w: FontWeight.w700, h: 1.5)
                  : mono(9.5, color: accent, w: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listen() {
    final bars = [.5, .9, .65, 1.0, .55];
    return GestureDetector(
      onTap: onListen,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.volume_up_rounded, size: 18, color: accent),
          const SizedBox(width: 6),
          for (var i = 0; i < bars.length; i++)
            Container(
              width: 3,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              height:
                  4 +
                  12 *
                      bars[i] *
                      (speaking ? (0.4 + 0.6 * ((pulse + i * .23) % 1)) : .25),
              decoration: BoxDecoration(
                color: accent.withOpacity(speaking ? .9 : .4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          const SizedBox(width: 8),
          Text(
            'TAP TO LISTEN',
            style: mono(9.5, color: C.dim, w: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _part(int i, double base) {
    final p = phrase.parts[i];
    final v = Curves.easeOutBack.transform(_in(.36 + i * .07, .1));
    return Opacity(
      opacity: v.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, 12 * (1 - v.clamp(0.0, 1.0))),
        child: Container(
          constraints: BoxConstraints(minWidth: 70 * base),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: C.panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withOpacity(.45)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                p.ar,
                textDirection: langDir(lang),
                style: target(26 * base, w: FontWeight.w700, lang: lang),
              ),
              if (p.tr.isNotEmpty)
                Text(
                  p.tr,
                  textDirection: dirOf(p.tr),
                  style: gloss(
                    p.tr,
                    mono(11 * base, color: accent, w: FontWeight.w700),
                  ),
                ),
              if (p.en.isNotEmpty)
                Text(
                  p.en,
                  textAlign: TextAlign.center,
                  textDirection: dirOf(p.en),
                  style: gloss(
                    p.en,
                    sans(11.5 * base, color: C.dim, w: FontWeight.w500),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
