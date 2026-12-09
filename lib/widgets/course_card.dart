import 'package:flutter/material.dart';

import '../core/progress.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../screens/course_screen.dart';

/// A track card: icon, progress, title, tagline, level. Tapping opens the track.
class CourseCard extends StatefulWidget {
  final Course course;
  /// Inside a language screen the "English: " prefix is dropped.
  final bool shortTitle;
  const CourseCard({super.key, required this.course, this.shortTitle = false});
  @override
  State<CourseCard> createState() => CourseCardState();
}

class CourseCardState extends State<CourseCard> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.course;
    final locked = c.comingSoon;
    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: locked ? null : () => Navigator.of(context).push(courseRoute(c)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, hover && !locked ? -4 : 0, 0),
          padding: const EdgeInsets.all(18),
          decoration: glowCard(glow: c.accent, active: hover && !locked),
          child: Opacity(
            opacity: locked ? .55 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.accent.withOpacity(.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(c.icon, color: c.accent),
                    ),
                    const Spacer(),
                    if (locked)
                      Text(
                        'SOON',
                        style: mono(10, color: C.dim, w: FontWeight.w800),
                      )
                    else
                      AnimatedBuilder(
                        animation: Progress.I,
                        builder: (_, __) => Text(
                          '${Progress.I.doneIn(c.lessons.map((l) => l.id))}/${c.lessons.length}',
                          style: mono(12, color: c.accent, w: FontWeight.w800),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  widget.shortTitle && c.title.contains(': ')
                      ? c.title.substring(c.title.indexOf(': ') + 2)
                      : c.title,
                  style: sans(17, w: FontWeight.w800, h: 1.2),
                ),
                const SizedBox(height: 6),
                Text(
                  c.tagline,
                  style: sans(13, color: C.dim, w: FontWeight.w500, h: 1.4),
                ),
                const SizedBox(height: 12),
                Text(
                  c.level.toUpperCase(),
                  style: mono(10, color: C.faint, w: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
