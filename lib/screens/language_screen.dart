import 'package:flutter/material.dart';

import '../data/sections.dart';
import '../widgets/course_card.dart';
import '../widgets/fade_slide.dart';
import '../widgets/group_card.dart';

/// One language (English, Arabic, Persian): its tracks in learning order.
class LanguageScreen extends StatelessWidget {
  final LanguageGroup group;
  const LanguageScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final g = group;
    return GroupPage(
      children: [
        GroupHeader(
          label: 'LANGUAGE',
          title: g.title,
          badge: g.native,
          tagline: g.tagline,
          counts: '${g.tracks.length} TRACKS',
          accent: g.accent,
          lessonIds: g.lessonIds,
          lessonCount: g.lessonCount,
        ),
        const SizedBox(height: 20),
        CardGrid([
          for (var i = 0; i < g.tracks.length; i++)
            FadeSlide(
              index: i,
              child: CourseCard(course: g.tracks[i], shortTitle: true),
            ),
        ]),
      ],
    );
  }
}
