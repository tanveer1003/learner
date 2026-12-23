import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// A worked example program: code, its real output, and how it works.
class CodeExample {
  final String title, code, output, explain;
  const CodeExample(this.title, this.code, this.output, this.explain);
}

/// One exercise. kind: output (what does this print), bug, fill, choose
/// (all multiple choice), or write (challenge with a model solution).
class CodeTask {
  final String kind, q, code, why, hint, solution, output;
  final List<String> options;
  final int answer;
  const CodeTask({
    required this.kind,
    required this.q,
    this.code = '',
    this.options = const [],
    this.answer = 0,
    this.why = '',
    this.hint = '',
    this.solution = '',
    this.output = '',
  });

  bool get isWrite => kind == 'write';

  String get label => switch (kind) {
    'output' => 'PREDICT THE OUTPUT',
    'bug' => 'FIND THE BUG',
    'fill' => 'FILL THE BLANK',
    'choose' => 'CHOOSE',
    _ => 'WRITE IT YOURSELF',
  };
}

/// Practice and examples for one lesson (topic).
class CodeTopic {
  final String lessonId;
  final List<CodeExample> examples;
  final List<CodeTask> tasks;
  const CodeTopic(this.lessonId, this.examples, this.tasks);
}

/// Loads assets/practice/*.json. Topics are keyed by lesson id.
class CodePractice {
  static const files = ['assets/practice/python.json'];
  static final Map<String, CodeTopic> byLesson = {};

  static Future<void> load() async {
    for (final f in files) {
      try {
        parse(await rootBundle.loadString(f));
      } catch (_) {}
    }
  }

  static void parse(String source) {
    final raw = jsonDecode(source) as Map<String, dynamic>;
    for (final t in (raw['topics'] as List).cast<Map<String, dynamic>>()) {
      final id = t['lesson'] as String;
      byLesson[id] = CodeTopic(
        id,
        [
          for (final e in (t['examples'] as List).cast<Map<String, dynamic>>())
            CodeExample(
              e['title'] as String,
              e['code'] as String,
              e['output'] as String? ?? '',
              e['explain'] as String? ?? '',
            ),
        ],
        [
          for (final k in (t['tasks'] as List).cast<Map<String, dynamic>>())
            CodeTask(
              kind: k['kind'] as String,
              q: k['q'] as String,
              code: k['code'] as String? ?? '',
              options: [for (final o in (k['options'] as List? ?? const [])) o as String],
              answer: k['answer'] as int? ?? 0,
              why: k['why'] as String? ?? '',
              hint: k['hint'] as String? ?? '',
              solution: k['solution'] as String? ?? '',
              output: k['output'] as String? ?? '',
            ),
        ],
      );
    }
  }
}
