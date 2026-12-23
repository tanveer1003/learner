import 'package:flutter/material.dart';

import 'core/progress.dart';
import 'core/review.dart';
import 'core/theme.dart';
import 'data/code_practice.dart';
import 'data/teaching.dart';
import 'data/tech_lessons.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Teaching.load();
  await TechLessons.load();
  await CodePractice.load();
  await Progress.I.load();
  await Review.I.load();
  runApp(const SmcAcademyApp());
}

class SmcAcademyApp extends StatelessWidget {
  const SmcAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMC Academy',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomeScreen(),
    );
  }
}
