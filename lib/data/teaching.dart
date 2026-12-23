import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Extra teaching content for one step: bullet points, a common mistake, and the
/// full spoken script (what the narrator says; the screen shows the short caption).
class StepExtra {
  final List<String> points;
  final String? mistake;
  final String? say;
  const StepExtra({this.points = const [], this.mistake, this.say});
  static const empty = StepExtra();
}

/// Loaded once at startup from assets/teaching/*.json so lessons can be edited
/// without touching Dart code. Missing files simply mean "no extras".
///
/// File shape:  { "<lessonId>": { "intro": "...", "steps": [ {points, mistake, say}, ... ] } }
class Teaching {
  static const files = [
    'assets/teaching/smc.json',
    'assets/teaching/strategies.json',
    'assets/teaching/liquidity.json',
    'assets/teaching/price_action.json',
    'assets/teaching/price_action_pro.json',
    'assets/teaching/smc_advanced.json',
    'assets/teaching/pa_strategies.json',
    'assets/teaching/mind.json',
  ];
  static final Map<String, List<StepExtra>> _steps = {};
  static final Map<String, String> _intro = {};

  static Future<void> load() async {
    for (final f in files) {
      try {
        final raw =
            jsonDecode(await rootBundle.loadString(f)) as Map<String, dynamic>;
        raw.forEach((id, v) {
          final m = v as Map<String, dynamic>;
          _intro[id] = (m['intro'] as String?) ?? '';
          _steps[id] = [
            for (final e in (m['steps'] as List? ?? const []))
              StepExtra(
                points: [
                  for (final p in ((e as Map)['points'] as List? ?? const []))
                    p as String,
                ],
                mistake: e['mistake'] as String?,
                say: e['say'] as String?,
              ),
          ];
        });
      } catch (_) {
        // missing or malformed file: lessons still work with their short captions
      }
    }
  }

  /// Used by the diagram-lesson loader, which keeps its teaching text in the same JSON file.
  static void register(String id, String intro, List<StepExtra> steps) {
    _intro[id] = intro;
    _steps[id] = steps;
  }

  static StepExtra of(String lessonId, int i) {
    final l = _steps[lessonId];
    return (l != null && i >= 0 && i < l.length) ? l[i] : StepExtra.empty;
  }

  static String intro(String lessonId) => _intro[lessonId] ?? '';
}
