import 'package:flutter/material.dart';

import '../audio/narrator.dart';
import '../core/progress.dart';
import '../core/theme.dart';
import '../data/code_practice.dart';
import '../data/models.dart';
import '../widgets/code_block.dart';

/// Lessons of [course] that have example programs and exercises.
List<Lesson> practiceLessons(Course course) =>
    [for (final l in course.lessons) if (CodePractice.byLesson.containsKey(l.id)) l];

/// Topic list: every lesson with its examples and exercises.
class CodeTopicsScreen extends StatelessWidget {
  final Course course;
  const CodeTopicsScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final lessons = practiceLessons(course);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                Text('Practice & Examples', style: sans(26, w: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'Pick a topic. Read real example programs with their output, then test yourself: predict the output, find the bug, fill the blank, and write your own code.',
                  style: sans(14, color: C.dim, w: FontWeight.w500, h: 1.4),
                ),
                const SizedBox(height: 18),
                AnimatedBuilder(
                  animation: Progress.I,
                  builder: (_, __) => Column(
                    children: [
                      for (final l in lessons) _TopicTile(course: course, lesson: l),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  final Course course;
  final Lesson lesson;
  const _TopicTile({required this.course, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final t = CodePractice.byLesson[lesson.id]!;
    final best = Progress.I.codeBest[lesson.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CodePracticeScreen(lesson: lesson, accent: course.accent),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: glowCard(glow: course.accent),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: course.accent.withOpacity(.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(lesson.emoji, style: mono(14, color: course.accent, w: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lesson.title, style: sans(15, w: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(
                      '${t.examples.length} examples  ·  ${t.tasks.length} exercises'
                      '${best == null ? '' : '  ·  best ${best[0]}/${best[1]}'}',
                      style: mono(10.5, color: best != null && best[0] == best[1] ? C.green : C.dim, w: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: C.dim),
            ],
          ),
        ),
      ),
    );
  }
}

/// One topic: example programs and an exercise round.
class CodePracticeScreen extends StatelessWidget {
  final Lesson lesson;
  final Color accent;
  final int initialTab;
  const CodePracticeScreen({super.key, required this.lesson, required this.accent, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    final topic = CodePractice.byLesson[lesson.id]!;
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: C.bg,
          surfaceTintColor: Colors.transparent,
          title: Text(lesson.title, style: sans(17, w: FontWeight.w700)),
          bottom: TabBar(
            indicatorColor: accent,
            labelColor: accent,
            unselectedLabelColor: C.dim,
            labelStyle: mono(12, w: FontWeight.w800),
            tabs: [
              Tab(text: 'EXAMPLES (${topic.examples.length})'),
              Tab(text: 'PRACTICE (${topic.tasks.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _Examples(topic: topic, accent: accent),
            _PracticeRound(topic: topic, accent: accent),
          ],
        ),
      ),
    );
  }
}

Widget _page(List<Widget> children, {ScrollController? controller}) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: children,
    ),
  ),
);

class _Examples extends StatelessWidget {
  final CodeTopic topic;
  final Color accent;
  const _Examples({required this.topic, required this.accent});

  @override
  Widget build(BuildContext context) => _page([
    for (var i = 0; i < topic.examples.length; i++) ...[
      Text('EXAMPLE ${i + 1}', style: mono(10, color: accent, w: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(topic.examples[i].title, style: sans(17, w: FontWeight.w800)),
      const SizedBox(height: 10),
      CodeBlock(code: topic.examples[i].code, output: topic.examples[i].output, accent: accent),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(topic.examples[i].explain, style: sans(14, color: C.dim, w: FontWeight.w500, h: 1.45)),
          ),
        ],
      ),
      const SizedBox(height: 28),
    ],
    Text(
      'Tip: type each example yourself in IDLE or VS Code, run it, then change something and run it again.',
      style: sans(13, color: C.faint, w: FontWeight.w500, h: 1.4),
    ),
  ]);
}

class _PracticeRound extends StatefulWidget {
  final CodeTopic topic;
  final Color accent;
  const _PracticeRound({required this.topic, required this.accent});

  @override
  State<_PracticeRound> createState() => _PracticeRoundState();
}

class _PracticeRoundState extends State<_PracticeRound> with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController();
  int index = 0, right = 0;
  int? picked; // multiple choice answer
  bool hint = false, revealed = false; // write tasks
  bool? selfOk; // write task self-check

  List<CodeTask> get tasks => widget.topic.tasks;
  bool get finished => index >= tasks.length;
  bool get answered => picked != null || selfOk != null;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _answer(bool ok) {
    if (ok) right++;
    Progress.I.codeAnswer(ok);
    Narrator.I.sfx(ok ? 'correct' : 'wrong');
  }

  void _next() {
    setState(() {
      index++;
      picked = null;
      hint = revealed = false;
      selfOk = null;
      if (finished) Progress.I.codeRound(widget.topic.lessonId, right, tasks.length);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _restart() => setState(() {
    index = right = 0;
    picked = selfOk = null;
    hint = revealed = false;
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (finished) return _summary();
    final t = tasks[index];
    final a = widget.accent;
    return _page(controller: _scroll, [
      Row(
        children: [
          Text('${index + 1} / ${tasks.length}', style: mono(12, color: C.dim, w: FontWeight.w800)),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: index / tasks.length,
                minHeight: 5,
                backgroundColor: C.panel2,
                valueColor: AlwaysStoppedAnimation(a),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text('✓ $right', style: mono(12, color: C.green, w: FontWeight.w800)),
        ],
      ),
      const SizedBox(height: 18),
      Text(t.label, style: mono(10, color: a, w: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(t.q, style: sans(17, w: FontWeight.w700, h: 1.35)),
      const SizedBox(height: 12),
      if (t.isWrite) ..._write(t) else ..._choice(t),
      if (answered) ...[
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _next,
          icon: Icon(index == tasks.length - 1 ? Icons.flag_rounded : Icons.arrow_forward_rounded),
          label: Text(index == tasks.length - 1 ? 'See score' : 'Next'),
          style: FilledButton.styleFrom(
            backgroundColor: a,
            foregroundColor: C.bg,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    ]);
  }

  List<Widget> _choice(CodeTask t) {
    final codeOpts = t.kind == 'output' || t.kind == 'fill';
    return [
      if (t.code.isNotEmpty) ...[CodeBlock(code: t.code, accent: widget.accent), const SizedBox(height: 14)],
      for (var i = 0; i < t.options.length; i++) _option(t, i, codeOpts),
      if (picked != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            (picked == t.answer ? 'Correct. ' : 'Not quite. ') + t.why,
            style: sans(14, color: picked == t.answer ? C.green : C.amber, w: FontWeight.w500, h: 1.4),
          ),
        ),
    ];
  }

  Widget _option(CodeTask t, int i, bool code) {
    final isRight = i == t.answer, isPicked = picked == i, done = picked != null;
    var border = C.line, fill = C.panel2;
    if (done && isRight) {
      border = C.green;
      fill = C.green.withOpacity(.12);
    } else if (done && isPicked) {
      border = C.red;
      fill = C.red.withOpacity(.12);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: done
            ? null
            : () {
                setState(() => picked = i);
                _answer(i == t.answer);
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: done && (isRight || isPicked) ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t.options[i],
                  style: code ? mono(13.5, h: 1.4) : sans(14, w: FontWeight.w500, h: 1.35),
                ),
              ),
              if (done && isRight) const Icon(Icons.check_circle_rounded, color: C.green, size: 18),
              if (done && isPicked && !isRight) const Icon(Icons.cancel_rounded, color: C.red, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _write(CodeTask t) => [
    Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.panel2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.line),
      ),
      child: Text(
        'Write this in IDLE or VS Code and run it. When you are done, compare with the solution and mark yourself honestly.',
        style: sans(13, color: C.dim, w: FontWeight.w500, h: 1.4),
      ),
    ),
    const SizedBox(height: 10),
    if (t.hint.isNotEmpty)
      hint
          ? Text('Hint: ${t.hint}', style: mono(13, color: C.amber, h: 1.4))
          : Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => hint = true),
                icon: const Icon(Icons.tips_and_updates_outlined, size: 18),
                label: const Text('Show hint'),
              ),
            ),
    const SizedBox(height: 10),
    if (!revealed)
      OutlinedButton.icon(
        onPressed: () => setState(() => revealed = true),
        icon: const Icon(Icons.visibility_rounded, size: 18),
        label: const Text('Show solution'),
        style: OutlinedButton.styleFrom(
          foregroundColor: C.text,
          side: const BorderSide(color: C.line),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      )
    else ...[
      CodeBlock(code: t.solution, output: t.output, label: 'ONE POSSIBLE SOLUTION', accent: widget.accent),
      const SizedBox(height: 12),
      if (selfOk == null)
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() => selfOk = false);
                  _answer(false);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.amber,
                  side: const BorderSide(color: C.amber),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Not yet'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() => selfOk = true);
                  _answer(true);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.green,
                  side: const BorderSide(color: C.green),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('I got it'),
              ),
            ),
          ],
        )
      else
        Text(
          selfOk! ? 'Nice work. Different code that gives the same result also counts.' : 'No problem: type the solution yourself, run it, and try again later.',
          style: sans(14, color: selfOk! ? C.green : C.amber, w: FontWeight.w500, h: 1.4),
        ),
    ],
  ];

  Widget _summary() {
    final pct = tasks.isEmpty ? 0 : (right / tasks.length * 100).round();
    final col = pct >= 80 ? C.green : (pct >= 50 ? C.amber : C.red);
    return _page([
      const SizedBox(height: 20),
      Icon(pct >= 80 ? Icons.emoji_events_rounded : Icons.fitness_center_rounded, size: 56, color: col),
      const SizedBox(height: 12),
      Text('$right / ${tasks.length} correct', textAlign: TextAlign.center, style: sans(26, w: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(
        pct >= 80
            ? 'Excellent! You have this topic. Move on to the next one.'
            : pct >= 50
                ? 'Good progress. Re-read the examples and try again.'
                : 'Go back to the lesson and the examples, then have another go.',
        textAlign: TextAlign.center,
        style: sans(14.5, color: C.dim, w: FontWeight.w500, h: 1.4),
      ),
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed: _restart,
        icon: const Icon(Icons.replay_rounded),
        label: const Text('Try again'),
        style: FilledButton.styleFrom(
          backgroundColor: widget.accent,
          foregroundColor: C.bg,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        onPressed: () => DefaultTabController.of(context).animateTo(0),
        style: OutlinedButton.styleFrom(
          foregroundColor: C.text,
          side: const BorderSide(color: C.line),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: const Text('Back to examples'),
      ),
    ]);
  }
}

/// Entry card on a course page that has code practice.
class CodePracticeTile extends StatelessWidget {
  final Course course;
  const CodePracticeTile({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final lessons = practiceLessons(course);
    final topics = [for (final l in lessons) CodePractice.byLesson[l.id]!];
    final ex = topics.fold<int>(0, (s, t) => s + t.examples.length);
    final tk = topics.fold<int>(0, (s, t) => s + t.tasks.length);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => CodeTopicsScreen(course: course)),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: glowCard(glow: C.amber, active: true),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: C.amber.withOpacity(.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.terminal_rounded, color: C.amber),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Practice & Examples', style: sans(16, w: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Topic-wise example programs with real output, and exercises: predict the output, find the bug, fill the blank, write your own.',
                      style: sans(12.5, color: C.dim, w: FontWeight.w500, h: 1.35),
                    ),
                    const SizedBox(height: 6),
                    AnimatedBuilder(
                      animation: Progress.I,
                      builder: (_, __) {
                        final mastered = lessons.where((l) {
                          final b = Progress.I.codeBest[l.id];
                          return b != null && b[1] > 0 && b[0] / b[1] >= .8;
                        }).length;
                        return Text(
                          '${lessons.length} TOPICS  ·  $ex EXAMPLES  ·  $tk EXERCISES'
                          '${mastered > 0 ? '  ·  $mastered MASTERED' : ''}',
                          style: mono(10, color: C.faint, w: FontWeight.w700),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded, color: C.amber, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
