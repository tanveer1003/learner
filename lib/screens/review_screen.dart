import 'package:flutter/material.dart';

import '../audio/narrator.dart';
import '../core/review.dart';
import '../core/theme.dart';
import '../data/catalog.dart';

/// Daily Review: words and phrases from finished language lessons come back on a
/// growing schedule. The learner sees the meaning, says the phrase, then checks.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final List<ReviewItem> queue = Review.I.session(catalog);
  late final int total = queue.length;
  final Set<String> _again = {}; // missed once this session: shown again at the end
  int i = 0, knew = 0;
  bool revealed = false;

  ReviewItem? get item => i < queue.length ? queue[i] : null;
  bool get _ur => item?.lang == 'en';

  @override
  void dispose() {
    Narrator.I.stop();
    super.dispose();
  }

  Future<void> _play() async {
    final it = item;
    if (it == null) return;
    Narrator.I.play(await Narrator.I.prepare(it.clip));
  }

  void _reveal() {
    setState(() => revealed = true);
    _play();
  }

  void _grade(bool ok) {
    final it = item!;
    if (!_again.contains(it.id)) {
      Review.I.grade(it, ok);
      if (ok) knew++;
    }
    if (!ok && _again.add(it.id)) queue.add(it); // one more try this session
    Narrator.I.sfx(ok ? 'correct' : 'wrong', volume: .3);
    setState(() {
      i++;
      revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _header(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: total == 0
                        ? _empty()
                        : item == null
                            ? _done()
                            : _card(item!),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final shown = (i + 1).clamp(1, queue.length.clamp(1, 1 << 30));
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: C.text),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY REVIEW',
                  style: mono(10, color: C.amber, w: FontWeight.w800),
                ),
                Text(
                  item == null ? 'Review' : 'Card $shown of ${queue.length}',
                  style: sans(20, w: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(ReviewItem it) {
    final ur = _ur;
    final progress = queue.isEmpty ? 0.0 : i / queue.length;
    return ListView(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: C.line,
            color: it.accent,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: glowCard(glow: it.accent, active: true, r: 20),
          child: Column(
            children: [
              Text(
                ur
                    ? 'انگریزی میں کیسے کہیں گے؟'
                    : 'HOW DO YOU SAY IT IN ${it.lang == 'fa' ? 'PERSIAN' : 'ARABIC'}?',
                textDirection: ur ? TextDirection.rtl : TextDirection.ltr,
                style: ur
                    ? urdu(14, color: it.accent, w: FontWeight.w700, h: 1.6)
                    : mono(10.5, color: it.accent, w: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(
                it.meaning,
                textAlign: TextAlign.center,
                textDirection: dirOf(it.meaning),
                style: gloss(it.meaning, sans(24, w: FontWeight.w700, h: 1.3))
                    .copyWith(fontSize: 26),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: revealed ? _answer(it) : _revealButton(it),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (revealed) _gradeButtons(it),
        const SizedBox(height: 12),
        Text(
          ur
              ? 'جواب دیکھنے سے پہلے اونچی آواز میں بولیں۔ یاد کرنے کی یہ کوشش ہی سب سے زیادہ یاد رکھواتی ہے۔'
              : 'Say it out loud before you check. The effort of recalling is what makes it stick.',
          textAlign: TextAlign.center,
          textDirection: ur ? TextDirection.rtl : TextDirection.ltr,
          style: ur ? urdu(12, color: C.faint, h: 1.8) : mono(10, color: C.faint),
        ),
      ],
    );
  }

  Widget _revealButton(ReviewItem it) => SizedBox(
    key: const ValueKey('reveal'),
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: _reveal,
      icon: const Icon(Icons.visibility_rounded),
      label: Text(_ur ? 'جواب دیکھیں' : 'Show answer'),
      style: FilledButton.styleFrom(
        backgroundColor: it.accent,
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: _ur ? urdu(16, w: FontWeight.w700, h: 1.4) : sans(15, w: FontWeight.w800),
      ),
    ),
  );

  Widget _answer(ReviewItem it) => GestureDetector(
    key: const ValueKey('answer'),
    onTap: _play,
    child: Column(
      children: [
        Text(
          it.target,
          textAlign: TextAlign.center,
          textDirection: langDir(it.lang),
          style: target(40, lang: it.lang),
        ),
        if (it.tr.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            it.tr,
            textAlign: TextAlign.center,
            textDirection: dirOf(it.tr),
            style: gloss(it.tr, mono(14, color: it.accent, w: FontWeight.w800)),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.volume_up_rounded, size: 18, color: it.accent),
            const SizedBox(width: 6),
            Text('TAP TO LISTEN', style: mono(9.5, color: C.dim, w: FontWeight.w700)),
          ],
        ),
      ],
    ),
  );

  Widget _gradeButtons(ReviewItem it) {
    Widget b(String label, IconData icon, Color col, bool ok) => Expanded(
      child: FilledButton.icon(
        onPressed: () => _grade(ok),
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: col.withOpacity(.15),
          foregroundColor: col,
          side: BorderSide(color: col),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: _ur ? urdu(15, w: FontWeight.w700, h: 1.4) : sans(15, w: FontWeight.w800),
        ),
      ),
    );
    return Row(
      children: [
        b(_ur ? 'دوبارہ' : 'Again', Icons.replay_rounded, C.red, false),
        const SizedBox(width: 12),
        b(_ur ? 'آ گیا' : 'Got it', Icons.check_rounded, C.green, true),
      ],
    );
  }

  Widget _message(IconData icon, Color col, String title, String body) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: col),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: sans(20, w: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: sans(14, color: C.dim, w: FontWeight.w500, h: 1.5),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: C.text,
              side: const BorderSide(color: C.line),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
            child: const Text('Back to tracks'),
          ),
        ],
      ),
    ),
  );

  Widget _empty() => _message(
    Icons.event_available_rounded,
    C.amber,
    'Nothing to review right now',
    'Finish a lesson in any language track (English, Arabic or Persian) and its '
        'words come back here on a growing schedule: after 1, 3, 7, 14, 30 and 60 days.\n\n'
        'کسی بھی زبان کا سبق مکمل کریں، اس کے الفاظ یہاں دہرائی کے لیے آئیں گے۔',
  );

  Widget _done() => _message(
    Icons.celebration_rounded,
    C.green,
    'Review done: $knew of $total remembered',
    'Come back tomorrow for the next ones. ${Review.I.learned} items are now well learned.\n\n'
        'شاباش! کل پھر آئیں، روز تھوڑی دہرائی سب سے زیادہ فائدہ دیتی ہے۔',
  );
}
