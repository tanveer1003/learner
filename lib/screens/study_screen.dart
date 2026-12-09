import 'package:flutter/material.dart';

import '../data/sections.dart';
import '../widgets/course_card.dart';
import '../widgets/fade_slide.dart';
import '../widgets/group_card.dart';

String _count(int n, String one) => '$n ${n == 1 ? one : '${one}S'}';

/// A subject (e.g. Physics): its grades.
class SubjectScreen extends StatelessWidget {
  final Subject subject;
  const SubjectScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final s = subject;
    return GroupPage(
      children: [
        GroupHeader(
          label: 'STUDY',
          title: s.title,
          tagline: s.tagline,
          counts: '${_count(s.grades.length, 'GRADE')}  ·  ${_count(s.chapterCount, 'CHAPTER')}',
          accent: s.accent,
          lessonIds: s.lessonIds,
          lessonCount: s.lessonCount,
        ),
        const SizedBox(height: 20),
        CardGrid([
          for (var i = 0; i < s.grades.length; i++)
            FadeSlide(
              index: i,
              child: GroupCard(
                icon: Icons.school_rounded,
                accent: s.accent,
                title: s.grades[i].title,
                tagline: s.grades[i].chapters.map((c) => c.title).join('  ·  '),
                counts:
                    '${_count(s.grades[i].chapters.length, 'CHAPTER')}  ·  ${_count(s.grades[i].lessonCount, 'LESSON')}',
                lessonIds: s.grades[i].lessonIds,
                lessonCount: s.grades[i].lessonCount,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GradeScreen(subject: s, grade: s.grades[i]),
                  ),
                ),
              ),
            ),
        ]),
      ],
    );
  }
}

/// One grade of a subject (e.g. Physics, Grade 11): its chapters in order.
class GradeScreen extends StatelessWidget {
  final Subject subject;
  final Grade grade;
  const GradeScreen({super.key, required this.subject, required this.grade});

  @override
  Widget build(BuildContext context) {
    final g = grade;
    return GroupPage(
      children: [
        GroupHeader(
          label: subject.title.toUpperCase(),
          title: g.title,
          tagline: 'Pick a chapter. Each one is a set of animated lessons with a quiz at the end.',
          counts: _count(g.chapters.length, 'CHAPTER'),
          accent: subject.accent,
          lessonIds: g.lessonIds,
          lessonCount: g.lessonCount,
        ),
        const SizedBox(height: 20),
        CardGrid([
          for (var i = 0; i < g.chapters.length; i++)
            FadeSlide(index: i, child: CourseCard(course: g.chapters[i])),
        ]),
      ],
    );
  }
}
