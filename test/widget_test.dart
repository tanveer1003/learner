import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smc_academy/core/progress.dart';
import 'package:smc_academy/core/review.dart';
import 'package:smc_academy/core/theme.dart';
import 'package:smc_academy/data/catalog.dart';
import 'package:smc_academy/data/models.dart';
import 'package:smc_academy/data/teaching.dart';
import 'package:smc_academy/data/tech_lessons.dart';
import 'package:smc_academy/data/sections.dart';
import 'package:smc_academy/screens/home_screen.dart';
import 'package:smc_academy/screens/lesson_screen.dart';
import 'package:smc_academy/screens/review_screen.dart';

Course course(String id) => catalog.firstWhere((c) => c.id == id);

Future<void> phone(WidgetTester t) async {
  t.view.physicalSize = const Size(1080, 2340); // a typical Android phone
  t.view.devicePixelRatio = 2.75;
  addTearDown(t.view.reset);
}

/// Taps "Start lesson" (it sits below the stage on a phone, so scroll to it first).
Future<void> start(WidgetTester t) async {
  final b = find.text('سبق شروع کریں');
  await t.ensureVisible(b);
  await t.pump();
  await t.tap(b);
}

Widget app(Widget home) => MaterialApp(theme: buildTheme(), home: home);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Teaching.load();
    await TechLessons.load();
    await Progress.I.load();
    await Review.I.load();
  });

  test('every English track loads with lessons', () {
    for (final id in ['en-basics', 'en-words', 'en-tenses', 'en-grammar', 'english', 'en-translate', 'en-survival']) {
      expect(course(id).lessons, isNotEmpty, reason: id);
      for (final l in course(id).lessons) {
        expect(l.lang, 'en', reason: l.id);
      }
    }
    final t = course('en-translate').lessons.first.steps.first.phrase!;
    expect(t.recall, isTrue);
  });

  testWidgets('recall step hides the answer until "Show answer"', (t) async {
    await phone(t);
    final c = course('en-translate');
    await t.pumpWidget(app(LessonScreen(course: c, index: 0)));
    await t.pump(const Duration(milliseconds: 500));
    await start(t); // Start lesson
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 150)); // scroll back to the stage
    }
    final answer = c.lessons.first.steps.first.phrase!.ar;
    final show = find.text('جواب دیکھیں'); // Show answer
    expect(show, findsOneWidget);
    expect(find.text(answer), findsNothing);
    await t.ensureVisible(show);
    await t.pump();
    await t.tap(show);
    await t.pump(const Duration(seconds: 3));
    expect(find.text(answer), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('vocabulary and tense lessons render on a phone', (t) async {
    await phone(t);
    for (final id in ['en-words', 'en-tenses', 'en-grammar', 'english']) {
      await t.pumpWidget(app(LessonScreen(key: ValueKey(id), course: course(id), index: 0)));
      await t.pump(const Duration(milliseconds: 500));
      await start(t);
      await t.pump(const Duration(seconds: 12)); // run through the first step
      expect(t.takeException(), isNull, reason: id);
    }
  });

  testWidgets('Daily Review shows finished-lesson cards and grades them', (t) async {
    await phone(t);
    Progress.I.complete('en-w-verbs1');
    final first = Review.I.session(catalog);
    expect(first, isNotEmpty);
    await t.pumpWidget(app(const ReviewScreen()));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text(first.first.meaning), findsOneWidget);
    await t.tap(find.text('جواب دیکھیں'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(first.first.target), findsOneWidget);
    await t.tap(find.text('آ گیا')); // Got it
    await t.pump(const Duration(milliseconds: 400));
    expect(t.takeException(), isNull);
    // A remembered card is not due again today.
    expect(Review.I.session(catalog).map((i) => i.id), isNot(contains(first.first.id)));
  });

  test('every track appears exactly once on the home screen', () {
    final ids = [for (final sec in sections) ...sec.allCourses.map((c) => c.id)];
    expect(ids.toSet().length, ids.length);
    expect(ids.toSet(), catalog.map((c) => c.id).toSet());
    expect(sections.map((s) => s.title), ['LANGUAGES', 'STUDY', 'AI', 'DEVELOPMENT', 'TRADING']);
  });

  testWidgets('home shows sections; English opens its 7 tracks', (t) async {
    await phone(t);
    await t.pumpWidget(app(const HomeScreen()));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('LANGUAGES'), findsOneWidget);
    final en = find.text('English');
    await t.ensureVisible(en);
    await t.pump();
    await t.tap(en);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('7 TRACKS  ·  0 / ${sections.first.languages.first.lessonCount} LESSONS DONE'), findsNothing); // a lesson was completed earlier
    expect(find.text('Basics'), findsOneWidget); // "English: " prefix dropped
    await t.scrollUntilVisible(find.text('Survival Kit'), 300);
    expect(find.text('Survival Kit'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
  });

  testWidgets('Study: Physics -> Grade 11 -> Unit 6 chapter', (t) async {
    await phone(t);
    await t.pumpWidget(app(const HomeScreen()));
    await t.pump(const Duration(seconds: 1));
    Future<void> open(String text) async {
      final f = find.text(text);
      await t.scrollUntilVisible(f, 300);
      await t.pump();
      await t.tap(f);
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    await open('Physics');
    await open('Grade 11');
    expect(find.text('Unit 6: Fluid Mechanics'), findsOneWidget);
    await open('Unit 6: Fluid Mechanics');
    expect(find.textContaining('Upthrust'), findsWidgets); // first lesson of the chapter
    expect(t.takeException(), isNull);
  });
}
