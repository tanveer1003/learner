import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lesson progress and XP, saved on the device so it survives restarts.
/// Storage failures are ignored: progress then simply lives in memory.
class Progress extends ChangeNotifier {
  Progress._();
  static final Progress I = Progress._();

  static const _kDone = 'progress.done';
  static const _kXp = 'progress.xp';
  static const _kDrill = 'progress.drill'; // [best streak, right, total]
  static const _kDrillKinds = 'progress.drillKinds'; // "kind:right:total"
  static const _kCode = 'progress.code'; // "lessonId:best:total" (code practice)

  final Set<String> _done = {};
  int xp = 0;
  int drillBest = 0, drillRight = 0, drillTotal = 0;

  /// Per drill type: [right, total]. Keys are DrillKind names.
  final Map<String, List<int>> drillKinds = {};

  /// Code practice: best score per topic (lesson id) -> [best, total].
  final Map<String, List<int>> codeBest = {};
  SharedPreferences? _prefs;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _done.addAll(_prefs!.getStringList(_kDone) ?? const []);
      xp = _prefs!.getInt(_kXp) ?? 0;
      final d = _prefs!.getStringList(_kDrill) ?? const [];
      if (d.length == 3) {
        drillBest = int.tryParse(d[0]) ?? 0;
        drillRight = int.tryParse(d[1]) ?? 0;
        drillTotal = int.tryParse(d[2]) ?? 0;
      }
      for (final e in _prefs!.getStringList(_kDrillKinds) ?? const <String>[]) {
        final p = e.split(':');
        if (p.length == 3) {
          drillKinds[p[0]] = [int.tryParse(p[1]) ?? 0, int.tryParse(p[2]) ?? 0];
        }
      }
      for (final e in _prefs!.getStringList(_kCode) ?? const <String>[]) {
        final p = e.split(':');
        if (p.length == 3) {
          codeBest[p[0]] = [int.tryParse(p[1]) ?? 0, int.tryParse(p[2]) ?? 0];
        }
      }
    } catch (_) {}
  }

  void _save() {
    try {
      _prefs?.setStringList(_kDone, _done.toList());
      _prefs?.setInt(_kXp, xp);
      _prefs?.setStringList(_kDrill, ['$drillBest', '$drillRight', '$drillTotal']);
      _prefs?.setStringList(_kDrillKinds, [
        for (final e in drillKinds.entries) '${e.key}:${e.value[0]}:${e.value[1]}',
      ]);
      _prefs?.setStringList(_kCode, [
        for (final e in codeBest.entries) '${e.key}:${e.value[0]}:${e.value[1]}',
      ]);
    } catch (_) {}
  }

  bool isDone(String lessonId) => _done.contains(lessonId);
  int doneIn(Iterable<String> ids) => ids.where(_done.contains).length;
  Set<String> get done => Set.unmodifiable(_done);

  void addXp(int n) {
    xp += n;
    _save();
    notifyListeners();
  }

  /// One answered practice drill. [streak] is the current run of right answers.
  void drill(bool right, int streak, {String kind = ''}) {
    drillTotal++;
    if (kind.isNotEmpty) {
      final k = drillKinds.putIfAbsent(kind, () => [0, 0]);
      k[1]++;
      if (right) k[0]++;
    }
    if (right) {
      drillRight++;
      xp += 10;
    }
    if (streak > drillBest) drillBest = streak;
    _save();
    notifyListeners();
  }

  /// Mastery of one drill type, 0..1, counting only the last answers loosely:
  /// a smoothed accuracy so a few early mistakes do not stick forever.
  double mastery(String kind) {
    final k = drillKinds[kind];
    if (k == null || k[1] == 0) return 0;
    return (k[0] + 1) / (k[1] + 2);
  }

  /// One answered code exercise (+10 XP when right).
  void codeAnswer(bool right) {
    if (right) {
      xp += 10;
      _save();
      notifyListeners();
    }
  }

  /// A finished code practice round; keeps the best score per topic.
  void codeRound(String lessonId, int right, int total) {
    final b = codeBest[lessonId];
    if (b == null || right > b[0] || total != b[1]) {
      codeBest[lessonId] = [right, total];
      _save();
      notifyListeners();
    }
  }

  void complete(String lessonId, {bool quizCorrect = false}) {
    if (_done.add(lessonId)) {
      xp += 100 + (quizCorrect ? 50 : 0);
      _save();
      notifyListeners();
    }
  }
}
