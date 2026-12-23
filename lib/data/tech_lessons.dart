import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/theme.dart';
import 'models.dart';
import 'teaching.dart';

/// Diagram lessons (DSA, System Design, Git, AI Agents) live in assets/lessons/<course>.json.
/// Missing or broken files just mean that course has no lessons yet.
class TechLessons {
  static const files = {
    'python': 'assets/lessons/python.json',
    'dsa': 'assets/lessons/dsa.json',
    'sysdesign': 'assets/lessons/sysdesign.json',
    'git': 'assets/lessons/git.json',
    'ai': 'assets/lessons/ai.json',
    'ml': 'assets/lessons/ml.json',
    'phy11': 'assets/lessons/phy11.json',
    'ar-basics': 'assets/lessons/ar_basics.json',
    'arabic': 'assets/lessons/arabic.json',
    'ar-survival': 'assets/lessons/ar_survival.json',
    'fa-basics': 'assets/lessons/fa_basics.json',
    'persian': 'assets/lessons/persian.json',
    'fa-survival': 'assets/lessons/fa_survival.json',
    'en-basics': 'assets/lessons/en_basics.json',
    'en-words': 'assets/lessons/en_words.json',
    'en-tenses': 'assets/lessons/en_tenses.json',
    'en-grammar': 'assets/lessons/en_grammar.json',
    'en-translate': 'assets/lessons/en_translate.json',
    'english': 'assets/lessons/english.json',
    'en-survival': 'assets/lessons/en_survival.json',
  };
  static final Map<String, List<Lesson>> byCourse = {};

  static Future<void> load() async {
    for (final e in files.entries) {
      try {
        final raw = jsonDecode(
          await rootBundle.loadString(e.value),
        ) as Map<String, dynamic>;
        byCourse[e.key] = [
          for (final l in (raw['lessons'] as List))
            parseLesson(l as Map<String, dynamic>),
        ];
      } catch (_) {
        byCourse[e.key] = const [];
      }
    }
  }

  static Color color(Object? name, [Color fallback = C.cyan]) => switch (name) {
    'cyan' => C.cyan,
    'green' => C.green,
    'red' => C.red,
    'amber' => C.amber,
    'violet' => C.violet,
    'teal' => C.teal,
    'pink' => C.pink,
    'dim' => C.dim,
    'faint' => C.faint,
    _ => fallback,
  };

  static List<String> _strs(Object? v) => [
    for (final x in (v as List? ?? const [])) x as String,
  ];

  static const _icons = <String, IconData>{
    'people': Icons.waving_hand_rounded,
    'airport': Icons.flight_land_rounded,
    'hotel': Icons.hotel_rounded,
    'food': Icons.restaurant_rounded,
    'taxi': Icons.local_taxi_rounded,
    'shop': Icons.storefront_rounded,
    'doctor': Icons.local_hospital_rounded,
    'map': Icons.map_rounded,
    'pharmacy': Icons.medication_rounded,
    'cafe': Icons.local_cafe_rounded,
    'home': Icons.home_rounded,
  };

  static PhrasePart _part(Object? p) => PhrasePart(
    (p as Map)['ar'] as String,
    p['tr'] as String? ?? '',
    p['en'] as String? ?? '',
  );

  static Turn _turn(String who, Object? v) {
    v as Map;
    return Turn(
      who,
      v['ar'] as String,
      v['tr'] as String? ?? '',
      v['en'] as String? ?? '',
      parts: [for (final p in (v['parts'] as List? ?? const [])) _part(p)],
    );
  }

  static Convo? _convo(Object? v) {
    if (v is! Map) return null;
    return Convo(
      _turn('them', v['them']),
      _turn('you', v['you']),
      choices: [
        for (final c in (v['choices'] as List? ?? const []))
          Choice(
            (c as Map)['ar'] as String,
            c['tr'] as String? ?? '',
            c['en'] as String? ?? '',
          ),
      ],
    );
  }

  static Phrase? _phrase(Object? v) {
    if (v is! Map) return null;
    return Phrase(
      v['ar'] as String,
      v['tr'] as String? ?? '',
      v['en'] as String? ?? '',
      arSay: v['arSay'] as String?,
      recall: v['recall'] == true,
      parts: [
        for (final p in (v['parts'] as List? ?? const []))
          PhrasePart(
            (p as Map)['ar'] as String,
            p['tr'] as String? ?? '',
            p['en'] as String? ?? '',
          ),
      ],
    );
  }

  static double _d(Object? v, double d) => v is num ? v.toDouble() : d;

  static Lesson parseLesson(Map<String, dynamic> m) {
    final id = m['id'] as String;
    final accent = color(m['accent']);
    final sc = m['scene'] as Map<String, dynamic>?;
    final scene = sc == null
        ? null
        : Scene(
            sc['title'] as String? ?? '',
            [
              for (final n in (sc['nodes'] as List))
                SNode(
                  (n as Map)['id'] as String,
                  n['label'] as String? ?? '',
                  sub: n['sub'] as String? ?? '',
                  x: _d(n['x'], .5),
                  y: _d(n['y'], .5),
                  w: _d(n['w'], .18),
                  h: _d(n['h'], 0),
                  color: color(n['color'], accent),
                  shape: switch (n['shape']) {
                    'round' => NShape.round,
                    'db' => NShape.db,
                    _ => NShape.box,
                  },
                ),
            ],
            [
              for (final e in (sc['edges'] as List? ?? const []))
                SEdge(
                  (e as Map)['from'] as String,
                  e['to'] as String,
                  label: e['label'] as String? ?? '',
                  color: color(e['color'], C.dim),
                ),
            ],
          );
    final steps = <LessonStep>[];
    final extras = <StepExtra>[];
    for (final s in (m['steps'] as List)) {
      s as Map<String, dynamic>;
      steps.add(
        LessonStep(
          title: s['title'] as String,
          sub: s['sub'] as String? ?? '',
          caption: s['caption'] as String,
          say: s['say'] as String?,
          visible: 0,
          ms: (s['ms'] as num?)?.toInt() ?? 7000,
          show: _strs(s['show']),
          gone: _strs(s['gone']),
          hot: _strs(s['hot']),
          flow: _strs(s['flow']),
          vals: {
            for (final e in ((s['vals'] as Map?) ?? const {}).entries)
              e.key as String: e.value as String,
          },
          moves: {
            for (final e in ((s['moves'] as Map?) ?? const {}).entries)
              e.key as String: Offset(
                (e.value as List)[0].toDouble(),
                (e.value as List)[1].toDouble(),
              ),
          },
          tints: {
            for (final e in ((s['tints'] as Map?) ?? const {}).entries)
              e.key as String: color(e.value, accent),
          },
          phrase: _phrase(s['phrase']),
          convo: _convo(s['convo']),
          checks: [
            for (final c in (s['checks'] as List? ?? const []))
              CheckItem((c as Map)['label'] as String, switch (c['state']) {
                'fail' => CheckState.fail,
                'wait' => CheckState.wait,
                _ => CheckState.pass,
              }),
          ],
        ),
      );
      extras.add(
        StepExtra(
          points: _strs(s['points']),
          mistake: s['mistake'] as String?,
          say: s['say'] as String?,
        ),
      );
    }
    Teaching.register(id, m['intro'] as String? ?? '', extras);
    final q = m['quiz'] as Map<String, dynamic>;
    return Lesson(
      id: id,
      title: m['title'] as String,
      hook: m['hook'] as String,
      emoji: m['emoji'] as String? ?? '',
      accent: accent,
      scene: scene,
      lang: m['lang'] as String? ?? 'ar',
      arTitle: m['arTitle'] as String? ?? '',
      role: m['role'] as String? ?? '',
      icon: _icons[m['icon']],
      steps: steps,
      keyPoints: _strs(m['keyPoints']),
      quiz: QuizQ(
        q['q'] as String,
        _strs(q['options']),
        (q['answer'] as num).toInt(),
        q['why'] as String,
      ),
    );
  }
}
