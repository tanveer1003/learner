import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import 'progress.dart';

/// One thing to remember: a word or phrase from a finished language lesson.
class ReviewItem {
  final String id; // stable: lesson id + step (+ part)
  final String lang; // language being learned: 'en' | 'ar' | 'fa'
  final String target, tr, meaning; // target text, how to say it, meaning
  final String clip; // voice clip of the target text
  final Color accent;
  const ReviewItem({
    required this.id,
    required this.lang,
    required this.target,
    required this.tr,
    required this.meaning,
    required this.clip,
    required this.accent,
  });
}

/// Spaced review (Leitner boxes). Research: spreading practice over growing gaps
/// beats cramming (Kim & Webb 2022 meta-analysis), and recalling the answer
/// before seeing it beats re-reading. Each "Got it" moves an item to the next box
/// (a longer gap); "Again" sends it back to the first box.
class Review extends ChangeNotifier {
  Review._();
  static final Review I = Review._();

  /// Days until the next review for each box.
  static const intervals = [1, 3, 7, 14, 30, 60];
  static const newPerDay = 12;
  static const maxSession = 25;

  static const _kCards = 'review.cards';
  static const _kNew = 'review.new'; // "<day>:<count>" new items started today

  SharedPreferences? _prefs;
  final Map<String, ({int box, int due})> _cards = {};
  int _newDay = 0, _newCount = 0;

  static int today([DateTime? now]) {
    final d = now ?? DateTime.now();
    return DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString(_kCards);
      if (raw != null) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        for (final e in m.entries) {
          final v = e.value as List;
          _cards[e.key] = (box: v[0] as int, due: v[1] as int);
        }
      }
      final n = (_prefs!.getString(_kNew) ?? '').split(':');
      if (n.length == 2) {
        _newDay = int.tryParse(n[0]) ?? 0;
        _newCount = int.tryParse(n[1]) ?? 0;
      }
    } catch (_) {}
  }

  void _save() {
    try {
      _prefs?.setString(
        _kCards,
        jsonEncode({
          for (final e in _cards.entries) e.key: [e.value.box, e.value.due],
        }),
      );
      _prefs?.setString(_kNew, '$_newDay:$_newCount');
    } catch (_) {}
  }

  int get _newLeft => _newDay == today() ? newPerDay - _newCount : newPerDay;

  /// Everything a learner can review: words and phrases of finished language lessons.
  static List<ReviewItem> pool(List<Course> catalog) {
    final done = Progress.I.done;
    final out = <ReviewItem>[];
    final seen = <String>{};
    for (final c in catalog) {
      for (final l in c.lessons) {
        if (!done.contains(l.id) || !(l.isLang || l.isConvo)) continue;
        final vocab = l.id.startsWith('en-w-');
        for (var n = 0; n < l.steps.length; n++) {
          final s = l.steps[n];
          final k = '${l.id}_$n';
          void add(String id, String target, String tr, String meaning, String clip) {
            if (target.isEmpty || meaning.isEmpty || !seen.add(target)) return;
            out.add(ReviewItem(
              id: id,
              lang: l.lang,
              target: target,
              tr: tr,
              meaning: meaning,
              clip: clip,
              accent: l.accent,
            ));
          }

          final ph = s.phrase;
          if (ph != null && vocab) {
            for (var p = 0; p < ph.parts.length; p++) {
              final w = ph.parts[p];
              add('${k}_p$p', w.ar, w.tr, w.en, '${k}_p$p');
            }
          } else if (ph != null) {
            add(k, ph.ar, ph.tr, ph.en, '${k}_ar');
          }
          final cv = s.convo;
          if (cv != null) {
            add(k, cv.you.ar, cv.you.tr, cv.you.en,
                cv.choices.isEmpty ? '${k}_y' : '${k}_c0');
          }
        }
      }
    }
    return out;
  }

  /// Due items first (oldest first), then new ones up to today's limit.
  List<ReviewItem> session(List<Course> catalog) {
    final all = pool(catalog);
    final now = today();
    final due = all.where((i) {
      final c = _cards[i.id];
      return c != null && c.due <= now;
    }).toList()
      ..sort((a, b) => _cards[a.id]!.due.compareTo(_cards[b.id]!.due));
    final fresh = all.where((i) => !_cards.containsKey(i.id)).take(
      _newLeft.clamp(0, newPerDay),
    );
    return [...due, ...fresh].take(maxSession).toList();
  }

  int dueCount(List<Course> catalog) => session(catalog).length;
  int get learned => _cards.values.where((c) => c.box >= 2).length;

  void grade(ReviewItem item, bool knew) {
    final now = today();
    final prev = _cards[item.id];
    if (prev == null) {
      if (_newDay != now) {
        _newDay = now;
        _newCount = 0;
      }
      _newCount++;
    }
    final box = knew ? ((prev?.box ?? -1) + 1).clamp(0, intervals.length - 1) : 0;
    _cards[item.id] = (box: box, due: now + (knew ? intervals[box] : 1));
    _save();
    notifyListeners();
  }
}
