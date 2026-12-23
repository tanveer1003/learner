import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smc_academy/core/theme.dart';
import 'package:smc_academy/data/code_practice.dart';
import 'package:smc_academy/data/tech_lessons.dart';
import 'package:smc_academy/screens/code_practice_screen.dart';

void main() {
  CodePractice.parse(File('assets/practice/python.json').readAsStringSync());
  final lessons = [
    for (final l in (jsonDecode(File('assets/lessons/python.json').readAsStringSync())['lessons'] as List))
      TechLessons.parseLesson(l as Map<String, dynamic>),
  ];

  test('every Python lesson has examples and valid exercises', () {
    for (final l in lessons) {
      final t = CodePractice.byLesson[l.id];
      expect(t, isNotNull, reason: l.id);
      expect(t!.examples.length, greaterThanOrEqualTo(3), reason: l.id);
      expect(t.tasks.length, greaterThanOrEqualTo(5), reason: l.id);
      for (final e in t.examples) {
        expect(e.code.trim(), isNotEmpty);
        expect(e.output.trim(), isNotEmpty, reason: '${l.id}: ${e.title}');
      }
      for (final k in t.tasks) {
        if (k.isWrite) {
          expect(k.solution.trim(), isNotEmpty, reason: k.q);
        } else {
          expect(k.options.length, greaterThanOrEqualTo(2), reason: k.q);
          expect(k.answer, inInclusiveRange(0, k.options.length - 1), reason: k.q);
        }
      }
    }
  });

  testWidgets('practice screen shows examples and checks an answer', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lesson = lessons.first;
    final topic = CodePractice.byLesson[lesson.id]!;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: CodePracticeScreen(lesson: lesson, accent: C.teal),
    ));
    expect(find.text(topic.examples.first.title), findsOneWidget);

    await tester.tap(find.textContaining('PRACTICE'));
    await tester.pumpAndSettle();
    final first = topic.tasks.first;
    expect(find.text(first.q), findsOneWidget);
    await tester.tap(find.text(first.options[first.answer]));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Correct.'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
