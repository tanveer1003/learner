import 'package:flutter/material.dart';

import '../core/progress.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/fade_slide.dart';
import 'code_practice_screen.dart';
import 'drill_screen.dart';
import 'lesson_screen.dart';

Route<void> courseRoute(Course c) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 380),
  pageBuilder: (_, __, ___) => CourseScreen(course: c),
  transitionsBuilder: (_, a, __, child) =>
      FadeTransition(opacity: a, child: child),
);

class CourseScreen extends StatelessWidget {
  final Course course;
  const CourseScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                FadeSlide(
                  index: 0,
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: course.accent.withOpacity(.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          course.icon,
                          color: course.accent,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          course.title,
                          style: sans(24, w: FontWeight.w900, h: 1.15),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlide(
                  index: 1,
                  child: Text(
                    course.tagline,
                    style: sans(14, color: C.dim, w: FontWeight.w500, h: 1.4),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedBuilder(
                  animation: Progress.I,
                  builder: (_, __) {
                    final done = Progress.I.doneIn(
                      course.lessons.map((l) => l.id),
                    );
                    final v = course.lessons.isEmpty
                        ? 0.0
                        : done / course.lessons.length;
                    return FadeSlide(
                      index: 2,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: v),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (_, val, __) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$done of ${course.lessons.length} lessons complete',
                              style: mono(11, color: C.dim, w: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: val,
                                minHeight: 6,
                                backgroundColor: C.panel2,
                                valueColor: AlwaysStoppedAnimation(
                                  course.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),
                if (course.drills)
                  FadeSlide(index: 3, child: DrillTile(course: course)),
                if (practiceLessons(course).isNotEmpty)
                  FadeSlide(index: 3, child: CodePracticeTile(course: course)),
                for (var i = 0; i < course.lessons.length; i++)
                  FadeSlide(
                    index: i + 3,
                    child: _LessonTile(course: course, index: i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonTile extends StatefulWidget {
  final Course course;
  final int index;
  const _LessonTile({required this.course, required this.index});
  @override
  State<_LessonTile> createState() => _LessonTileState();
}

class _LessonTileState extends State<_LessonTile> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final l = widget.course.lessons[widget.index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MouseRegion(
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  LessonScreen(course: widget.course, index: widget.index),
            ),
          ),
          child: AnimatedBuilder(
            animation: Progress.I,
            builder: (_, __) {
              final done = Progress.I.isDone(l.id);
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(16),
                transform: Matrix4.translationValues(hover ? 4 : 0, 0, 0),
                decoration: glowCard(glow: l.accent, active: hover),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? C.green : l.accent.withOpacity(.14),
                      ),
                      child: done
                          ? const Icon(Icons.check_rounded, color: Colors.black)
                          : Text(
                              l.emoji,
                              style: mono(
                                14,
                                color: l.accent,
                                w: FontWeight.w900,
                              ),
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.title, style: sans(16, w: FontWeight.w800)),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              l.hook,
                              textDirection: dirOf(l.hook),
                              style: gloss(
                                l.hook,
                                sans(
                                  12.5,
                                  color: C.dim,
                                  w: FontWeight.w500,
                                  h: 1.35,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${l.steps.length} STEPS  ·  QUIZ',
                            style: mono(10, color: C.faint, w: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.play_circle_fill_rounded,
                      color: l.accent,
                      size: 30,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
