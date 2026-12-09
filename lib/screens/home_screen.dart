import 'package:flutter/material.dart';

import '../core/progress.dart';
import '../core/review.dart';
import '../core/theme.dart';
import '../data/catalog.dart';
import '../data/sections.dart';
import '../widgets/course_card.dart';
import '../widgets/group_card.dart';
import '../widgets/fade_slide.dart';
import '../widgets/hero_chart.dart';
import 'course_screen.dart';
import 'language_screen.dart';
import 'study_screen.dart';
import 'review_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              children: [
                _topBar(),
                const SizedBox(height: 14),
                FadeSlide(index: 0, child: _hero(context)),
                const SizedBox(height: 14),
                FadeSlide(index: 1, child: _reviewCard(context)),
                const SizedBox(height: 26),
                for (final sec in sections) ...[
                  Text(
                    sec.title,
                    style: mono(11, color: C.dim, w: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  CardGrid([
                    for (final g in sec.languages)
                      GroupCard(
                        icon: Icons.translate_rounded,
                        accent: g.accent,
                        title: g.title,
                        badge: g.native,
                        tagline: g.tagline,
                        counts: '${g.tracks.length} TRACKS  ·  ${g.lessonCount} LESSONS',
                        lessonIds: g.lessonIds,
                        lessonCount: g.lessonCount,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => LanguageScreen(group: g)),
                        ),
                      ),
                    for (final sub in sec.subjects)
                      GroupCard(
                        icon: sub.icon,
                        accent: sub.accent,
                        title: sub.title,
                        tagline: sub.tagline,
                        counts:
                            '${sub.grades.map((g) => g.title).join(', ').toUpperCase()}  ·  ${sub.chapterCount} CHAPTER${sub.chapterCount == 1 ? '' : 'S'}',
                        lessonIds: sub.lessonIds,
                        lessonCount: sub.lessonCount,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => SubjectScreen(subject: sub)),
                        ),
                      ),
                    for (final c in sec.courses) CourseCard(course: c),
                  ]),
                  const SizedBox(height: 26),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Daily Review entry: due cards from finished language lessons.
  Widget _reviewCard(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([Progress.I, Review.I]),
      builder: (_, __) {
        final due = Review.I.dueCount(catalog);
        return GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ReviewScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: glowCard(glow: C.amber, active: due > 0),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: C.amber.withOpacity(.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.style_rounded, color: C.amber),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily Review', style: sans(17, w: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        due > 0
                            ? '$due cards waiting  ·  a few minutes a day beats cramming'
                            : 'Finish a language lesson to fill your review deck',
                        style: sans(12.5, color: C.dim, w: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                if (due > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: C.amber,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$due',
                      style: mono(12, color: Colors.black, w: FontWeight.w900),
                    ),
                  ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded, color: C.dim),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(colors: [C.cyan, C.green]),
          ),
          child: const Icon(
            Icons.auto_graph_rounded,
            color: Colors.black,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'smc.academy',
          style: mono(14, color: C.text, w: FontWeight.w800),
        ),
        const Spacer(),
        AnimatedBuilder(
          animation: Progress.I,
          builder: (_, __) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: C.line),
              color: C.panel,
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, size: 16, color: C.amber),
                const SizedBox(width: 4),
                Text(
                  '${Progress.I.xp} XP',
                  style: mono(12, color: C.amber, w: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context) {
    final smc = catalog.first;
    return Container(
      // At least 300 tall; grows on narrow phones where the text wraps more.
      constraints: const BoxConstraints(minHeight: 300),
      clipBehavior: Clip.antiAlias,
      decoration: glowCard(glow: C.cyan, active: true, r: 24),
      child: Stack(
        alignment: AlignmentDirectional.bottomStart,
        children: [
          const Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(0, 60, 0, 10),
              child: HeroChart(),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    C.bg.withOpacity(.96),
                    C.bg.withOpacity(.55),
                    C.bg.withOpacity(.1),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'LEARN BY WATCHING',
                  style: mono(11, color: C.green, w: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: sans(34, w: FontWeight.w900, h: 1.08),
                    children: const [
                      TextSpan(text: 'Trade like\n'),
                      TextSpan(
                        text: 'smart money',
                        style: TextStyle(color: C.cyan),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Animated, step-by-step lessons on market structure, liquidity, order blocks and more.',
                  style: sans(14, color: C.dim, w: FontWeight.w500, h: 1.4),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(courseRoute(smc)),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start learning'),
                  style: FilledButton.styleFrom(
                    backgroundColor: C.cyan,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: sans(15, w: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
