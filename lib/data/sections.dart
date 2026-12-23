import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'catalog.dart';
import 'models.dart';

/// A language on the home screen; it opens a list of its tracks.
class LanguageGroup {
  final String id, title, native, tagline;
  final Color accent;
  final List<Course> tracks;
  const LanguageGroup({
    required this.id,
    required this.title,
    required this.native,
    required this.tagline,
    required this.accent,
    required this.tracks,
  });

  Iterable<String> get lessonIds =>
      tracks.expand((c) => c.lessons.map((l) => l.id));
  int get lessonCount => tracks.fold(0, (n, c) => n + c.lessons.length);
}

/// A school class inside a subject, e.g. Grade 11. Its chapters are courses.
class Grade {
  final String title;
  final List<Course> chapters;
  const Grade(this.title, this.chapters);

  Iterable<String> get lessonIds =>
      chapters.expand((c) => c.lessons.map((l) => l.id));
  int get lessonCount => chapters.fold(0, (n, c) => n + c.lessons.length);
}

/// A school subject (Physics, ...): Subject -> Grade -> Chapter -> lessons.
class Subject {
  final String id, title, tagline;
  final IconData icon;
  final Color accent;
  final List<Grade> grades;
  const Subject({
    required this.id,
    required this.title,
    required this.tagline,
    required this.icon,
    required this.accent,
    required this.grades,
  });

  Iterable<String> get lessonIds => grades.expand((g) => g.lessonIds);
  int get lessonCount => grades.fold(0, (n, g) => n + g.lessonCount);
  int get chapterCount => grades.fold(0, (n, g) => n + g.chapters.length);
}

/// A home-screen section: languages (each opens its tracks), subjects
/// (subject -> grade -> chapter), or plain tracks.
class HomeSection {
  final String title;
  final List<LanguageGroup> languages;
  final List<Subject> subjects;
  final List<Course> courses;
  const HomeSection(
    this.title, {
    this.languages = const [],
    this.subjects = const [],
    this.courses = const [],
  });

  /// Every course placed in this section, at any depth.
  Iterable<Course> get allCourses => [
    ...languages.expand((g) => g.tracks),
    ...subjects.expand((s) => s.grades.expand((g) => g.chapters)),
    ...courses,
  ];
}

List<Course> _pick(List<String> ids) => [
  for (final id in ids)
    if (catalog.any((c) => c.id == id)) catalog.firstWhere((c) => c.id == id),
];

final List<HomeSection> sections = () {
  final out = <HomeSection>[
    HomeSection('LANGUAGES', languages: [
      LanguageGroup(
        id: 'en',
        title: 'English',
        native: 'انگریزی',
        tagline: 'For Urdu speakers. Words, tenses, grammar traps, real conversations, translation practice.',
        accent: C.amber,
        tracks: _pick(['en-basics', 'en-words', 'en-tenses', 'en-grammar', 'english', 'en-translate', 'en-survival']),
      ),
      LanguageGroup(
        id: 'ar',
        title: 'Arabic',
        native: 'العربية',
        tagline: 'Greetings, letters and numbers, then real situations and a survival kit.',
        accent: C.teal,
        tracks: _pick(['ar-basics', 'arabic', 'ar-survival']),
      ),
      LanguageGroup(
        id: 'fa',
        title: 'Persian',
        native: 'فارسی',
        tagline: 'Basics, real situations with taarof, and a survival kit.',
        accent: C.pink,
        tracks: _pick(['fa-basics', 'persian', 'fa-survival']),
      ),
    ]),
    // To add a chapter: add its course to the catalog, then its id to the grade here.
    HomeSection('STUDY', subjects: [
      Subject(
        id: 'physics',
        title: 'Physics',
        tagline: 'Concepts animated step by step, with the formulas and the everyday examples behind them.',
        icon: Icons.science_rounded,
        accent: C.cyan,
        grades: [
          Grade('Grade 11', _pick(['phy11'])),
        ],
      ),
    ]),
    HomeSection('AI', courses: _pick(['ml', 'ai'])),
    HomeSection('DEVELOPMENT', courses: _pick(['python', 'dsa', 'sysdesign', 'git'])),
    HomeSection('TRADING', courses: _pick(['pa', 'candle', 'trap', 'smc', 'smc-strat', 'psych'])),
  ];
  // Anything new in the catalog that is not placed above still shows up.
  final placed = {
    for (final s in out) ...s.allCourses.map((c) => c.id),
  };
  final rest = catalog.where((c) => !placed.contains(c.id)).toList();
  if (rest.isNotEmpty) out.add(HomeSection('MORE', courses: rest));
  return out;
}();
