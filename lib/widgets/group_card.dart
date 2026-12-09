import 'package:flutter/material.dart';

import '../core/progress.dart';
import '../core/theme.dart';

/// A card that opens a group of tracks: a language, a subject or a grade.
/// Shows an icon, an optional badge (e.g. the language's own name), the title,
/// a tagline, a count line and lesson progress.
class GroupCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title, tagline, counts;
  final String? badge;
  final Iterable<String> lessonIds;
  final int lessonCount;
  final VoidCallback onTap;
  const GroupCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.title,
    required this.tagline,
    required this.counts,
    required this.lessonIds,
    required this.lessonCount,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: glowCard(glow: accent),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accent),
                ),
                const Spacer(),
                if (badge != null)
                  Text(
                    badge!,
                    textDirection: dirOf(badge!),
                    style: gloss(badge!, sans(20, color: accent, w: FontWeight.w700))
                        .copyWith(color: accent, fontSize: 22),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(title, style: sans(19, w: FontWeight.w800, h: 1.2)),
            const SizedBox(height: 6),
            Text(tagline, style: sans(13, color: C.dim, w: FontWeight.w500, h: 1.4)),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: Progress.I,
              builder: (_, __) => Row(
                children: [
                  Expanded(
                    child: Text(
                      counts,
                      style: mono(10, color: C.faint, w: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${Progress.I.doneIn(lessonIds)}/$lessonCount',
                    style: mono(12, color: accent, w: FontWeight.w800),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, color: accent, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cards in 1, 2 or 3 columns depending on the width.
class CardGrid extends StatelessWidget {
  final List<Widget> cards;
  const CardGrid(this.cards, {super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = c.maxWidth >= 860 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
      const gap = 14.0;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final card in cards) SizedBox(width: w, child: card)],
      );
    },
  );
}

/// Top of a group screen: back button, small label, big title, optional badge,
/// tagline and progress bar.
class GroupHeader extends StatelessWidget {
  final String label, title, tagline, counts;
  final String? badge;
  final Color accent;
  final Iterable<String> lessonIds;
  final int lessonCount;
  const GroupHeader({
    super.key,
    required this.label,
    required this.title,
    required this.tagline,
    required this.counts,
    required this.accent,
    required this.lessonIds,
    required this.lessonCount,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: C.text),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: mono(10, color: accent, w: FontWeight.w800)),
                  Text(title, style: sans(26, w: FontWeight.w800)),
                ],
              ),
            ),
            if (badge != null)
              Text(
                badge!,
                textDirection: dirOf(badge!),
                style: gloss(badge!, sans(24, color: accent, w: FontWeight.w700))
                    .copyWith(fontSize: 26, color: accent),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(tagline, style: sans(14, color: C.dim, w: FontWeight.w500, h: 1.4)),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: Progress.I,
          builder: (_, __) {
            final done = Progress.I.doneIn(lessonIds);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$counts  ·  $done / $lessonCount LESSONS DONE',
                  style: mono(10.5, color: C.faint, w: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: lessonCount == 0 ? 0 : done / lessonCount,
                    minHeight: 5,
                    backgroundColor: C.line,
                    color: accent,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The scrolling frame every group screen shares.
class GroupPage extends StatelessWidget {
  final List<Widget> children;
  const GroupPage({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            children: [...children, const SizedBox(height: 40)],
          ),
        ),
      ),
    ),
  );
}
