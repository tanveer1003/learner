import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio/narrator.dart';
import '../core/progress.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/teaching.dart';
import '../data/code_practice.dart';
import '../data/trading_drills.dart';
import 'code_practice_screen.dart';
import '../widgets/chart_painter.dart';
import '../widgets/conversation_stage.dart';
import '../widgets/lesson_widgets.dart';
import '../widgets/phrase_stage.dart';
import '../widgets/quiz_card.dart';
import '../widgets/scene_painter.dart';
import '../widgets/step_rail.dart';
import 'drill_screen.dart';

class LessonScreen extends StatefulWidget {
  final Course course;
  final int index;
  const LessonScreen({super.key, required this.course, required this.index});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with TickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(vsync: this);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  int step = 0;
  bool started = false; // false = cover screen, nothing plays yet
  bool playing = true; // the step animation is running
  bool stepDone = false; // this step finished and is waiting for "Next"
  bool autoplay = false; // opt-in: continue to the next step by itself
  bool finished = false;
  bool voiceMissing = false;
  double speed = 1;

  Lesson get lesson => widget.course.lessons[widget.index];
  int get _last => lesson.steps.length - 1;

  @override
  void initState() {
    super.initState();
    _ctl.addStatusListener((s) {
      if (s == AnimationStatus.completed && playing && !finished && started) {
        _onStepEnd();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _playIntro());
  }

  /// Phone layout: scroll back to the stage whenever a step starts, so the
  /// learner sees the new picture (and a recall step's "Show answer").
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    _seq++;
    Narrator.I.stop();
    _ctl.dispose();
    _pulse.dispose();
    super.dispose();
  }

  PreparedClip? _arClip; // the native-speaker clip of the current language step

  Future<void> _speakClip(String name) async {
    final c = await Narrator.I.prepare(name);
    if (mounted) Narrator.I.play(c, rate: speed);
  }

  void _listen() => Narrator.I.play(_arClip, rate: speed);

  bool revealed = false; // recall step: answer shown
  bool shadowing = false;

  bool get _hidden {
    final ph = lesson.steps[step].phrase;
    return started && ph != null && ph.recall && !revealed && !finished;
  }

  /// Recall step: show the answer and say it.
  void _reveal() {
    setState(() => revealed = true);
    Narrator.I.sfx('correct', volume: .25);
    Narrator.I.play(_arClip, rate: speed);
  }

  /// Shadowing: the phrase three times at 0.85x, with a pause after each one
  /// long enough to say it yourself.
  Future<void> _shadow() async {
    final clip = _arClip;
    if (clip == null || shadowing) return;
    final my = _seq;
    setState(() => shadowing = true);
    final ms = (clip.duration.inMilliseconds / .85).round();
    for (var i = 0; i < 3; i++) {
      if (!mounted || my != _seq) break;
      Narrator.I.play(clip, rate: .85);
      await Future<void>.delayed(Duration(milliseconds: ms * 2 + 700));
    }
    if (mounted) setState(() => shadowing = false);
  }

  int _seq = 0; // cancels stale async work when the user jumps around
  int _baseMs = 9000; // step length at 1x

  String _sfxFor(LessonStep s) =>
      s.overlays.any((o) => o.glow) ? 'respect' : 'step';

  /// Without a voice clip a step lasts as long as it takes to read it aloud
  /// (about 145 words a minute), never less than the authored length.
  int _readingMs(int i) {
    final s = lesson.steps[i];
    final ex = Teaching.of(lesson.id, i);
    final spoken = ex.say ?? s.caption;
    final extra = ex.points.join(' ');
    final words = '$spoken $extra'.trim().split(RegExp(r'\s+')).length;
    return math.max(math.max(s.ms, 7000), (words / 2.4 * 1000).round() + 2500);
  }

  int get _coverMinutes {
    var ms = 0;
    for (var i = 0; i < lesson.steps.length; i++) {
      ms += _readingMs(i);
    }
    return math.max(1, (ms / 60000).round());
  }

  /// Cover screen: speak the lesson intro (if its clip exists). Nothing else moves.
  Future<void> _playIntro() async {
    final my = ++_seq;
    final clip = await Narrator.I.prepare('${lesson.id}_intro');
    if (!mounted || my != _seq || started) return;
    setState(() => voiceMissing = clip == null && !Narrator.I.muted);
    Narrator.I.play(clip);
  }

  /// Starts step [i]. With a narration clip the step lasts as long as the voice.
  Future<void> _goto(int i, {bool play = true}) async {
    final my = ++_seq;
    final target = i.clamp(0, _last);
    setState(() {
      started = true;
      step = target;
      finished = false;
      playing = play;
      stepDone = !play;
      revealed = false;
      shadowing = false;
    });
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
    _ctl.stop();
    _ctl.value = play ? 0 : 1;
    final s = lesson.steps[target];
    // Language steps: native phrase, then the English explanation, then the phrase again.
    final PreparedClip? clip;
    if (s.convo != null) {
      // them (native voice) -> English tip -> your line again (repeat turns only)
      final k = '${lesson.id}_$target';
      _arClip = await Narrator.I.prepare('${k}_t');
      clip = await Narrator.I.prepareJoined([
        '${k}_t',
        k,
        if (s.convo!.choices.isEmpty) '${k}_y',
      ], gapMs: 650);
    } else if (s.phrase != null && s.phrase!.recall) {
      // Recall: only the prompt is spoken; the answer plays when revealed.
      final k = '${lesson.id}_$target';
      _arClip = await Narrator.I.prepare('${k}_ar');
      clip = await Narrator.I.prepare(k);
    } else if (s.phrase != null) {
      final k = '${lesson.id}_$target';
      _arClip = await Narrator.I.prepare('${k}_ar');
      clip = await Narrator.I.prepareJoined([
        '${k}_ar',
        k,
        '${k}_ar',
      ], gapMs: 650);
    } else {
      _arClip = null;
      clip = await Narrator.I.prepare('${lesson.id}_$target');
    }
    if (!mounted || my != _seq) return;
    setState(() => voiceMissing = clip == null && !Narrator.I.muted);
    _baseMs = clip != null
        ? math.max(clip.duration.inMilliseconds + 900, 6000)
        : _readingMs(target);
    _ctl.duration = Duration(milliseconds: (_baseMs / speed).round());
    if (play) {
      _ctl.forward(from: 0);
      Narrator.I.sfx(_sfxFor(s));
      Narrator.I.play(clip, rate: speed);
    } else {
      Narrator.I.stop();
    }
  }

  /// The step's animation (and voice) is over. Wait for the learner, or continue if autoplay is on.
  void _onStepEnd() {
    final my = _seq;
    setState(() {
      stepDone = true;
      playing = false;
    });
    if (autoplay) {
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted && my == _seq && autoplay && stepDone && !finished) _next();
      });
    }
  }

  void _next() {
    if (!started) {
      _goto(0);
    } else if (step < _last) {
      _goto(step + 1);
    } else {
      _finish();
    }
  }

  void _prev() {
    if (started && step > 0) _goto(step - 1);
  }

  void _finish() {
    _seq++;
    setState(() {
      finished = true;
      playing = false;
      stepDone = true;
    });
    Progress.I.complete(lesson.id);
    Narrator.I.sfx('success');
    _speakOutro();
  }

  Future<void> _speakOutro() async {
    final my = ++_seq;
    await Future<void>.delayed(const Duration(milliseconds: 800));
    // "Lesson complete." + "Quick check." joined into one clip with a 45 ms gap
    final clip = await Narrator.I.prepareJoined(['ui_complete', 'ui_quiz']);
    if (mounted && my == _seq && finished) Narrator.I.play(clip);
  }

  /// Play / pause the running step; replay it when it has finished.
  void _toggle() {
    if (!started) {
      _goto(0);
      return;
    }
    if (finished) {
      _goto(0);
      return;
    }
    if (stepDone) {
      _goto(step);
      return;
    }
    setState(() => playing = !playing);
    if (playing) {
      _ctl.forward();
      Narrator.I.resume();
    } else {
      _ctl.stop();
      Narrator.I.pause();
    }
  }

  void _setSpeed(double s) {
    setState(() => speed = s);
    final v = _ctl.value;
    _ctl.duration = Duration(milliseconds: (_baseMs / speed).round());
    Narrator.I.setRate(speed);
    if (playing && !finished) _ctl.forward(from: v);
  }

  void _setAutoplay(bool on) {
    setState(() => autoplay = on);
    if (on && started && stepDone && !finished) _next();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowRight) {
      _next();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowLeft) {
      _prev();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.space) {
      _toggle();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 920;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 14),
                    child: wide ? _wide() : _narrow(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Everything under the chart: cover (before start) or explanation + controls.
  List<Widget> _teachingColumn() {
    if (!started) {
      return [const SizedBox(height: 12), _cover()];
    }
    return [
      const SizedBox(height: 12),
      _explain(),
      _cta(),
      const SizedBox(height: 12),
      _controls(),
    ];
  }

  Widget _wide() {
    return Column(
      children: [
        _header(),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 290,
                child: SingleChildScrollView(child: _rail()),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _chartCard(aspect: 1.55),
                      _checks(),
                      ..._teachingColumn(),
                      if (finished) ...[const SizedBox(height: 16), _summary()],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _narrow() {
    return ListView(
      controller: _scroll,
      children: [
        _header(),
        const SizedBox(height: 10),
        _chartCard(aspect: 1.2),
        _checks(),
        ..._teachingColumn(),
        const SizedBox(height: 14),
        if (finished) _summary() else _rail(),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _header() {
    final lessonNo = (widget.index + 1).toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: C.text),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LESSON $lessonNo',
                  style: mono(10, color: lesson.accent, w: FontWeight.w800),
                ),
                Text(
                  lesson.title,
                  style: sans(22, w: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (voiceMissing && !Narrator.I.muted)
            Tooltip(
              message: 'No voice clips found. Generate them with tool/gen_voice.py (see README).',
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: C.amber.withOpacity(.6)),
                ),
                child: Text(
                  'NO VOICE FILES',
                  style: mono(9, color: C.amber, w: FontWeight.w800),
                ),
              ),
            ),
          AnimatedBuilder(
            animation: Narrator.I,
            builder: (_, __) => IconButton(
              tooltip: Narrator.I.muted ? 'Unmute narration' : 'Mute narration',
              onPressed: () => Narrator.I.muted = !Narrator.I.muted,
              icon: Icon(
                Narrator.I.muted
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
                color: Narrator.I.muted ? C.dim : lesson.accent,
              ),
            ),
          ),
          // The brand only fits next to the title on wider screens.
          if (MediaQuery.sizeOf(context).width >= 520)
            Text(
              'smc.academy',
              style: mono(11, color: C.cyan, w: FontWeight.w700),
            ),
        ],
      ),
    );
  }

  Widget _chartCard({required double aspect}) {
    if (lesson.isConvo) {
      return Container(
        width: double.infinity,
        decoration: glowCard(glow: lesson.accent, active: playing),
        child: AnimatedBuilder(
          animation: Listenable.merge([_ctl, _pulse]),
          builder: (_, __) => ConversationStage(
            key: ValueKey('${lesson.id}-$step'),
            lesson: lesson,
            step: step,
            t: finished ? 1.0 : _ctl.value,
            pulse: _pulse.value,
            onSpeak: _speakClip,
          ),
        ),
      );
    }
    return Container(
      decoration: glowCard(glow: lesson.accent, active: playing),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            child: Row(
              children: [
                for (final col in const [C.red, C.amber, C.green])
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: col.withOpacity(.8),
                      shape: BoxShape.circle,
                    ),
                  ),
                const Spacer(),
                Flexible(
                  flex: 8,
                  child: Text(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  lesson.scene?.title ??
                      (lesson.isLang
                          ? '${switch (lesson.lang) {
                              'fa' => 'PERSIAN',
                              'en' => 'ENGLISH',
                              _ => 'ARABIC',
                            }}  ·  LISTEN AND REPEAT'
                          : 'EUR/USD  15m  demo'),
                  style: mono(10, color: C.dim),
                  ),
                ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: lesson.isLang ? aspect * .78 : aspect,
            child: AnimatedBuilder(
              animation: Listenable.merge([_ctl, _pulse]),
              builder: (_, __) {
                final tt = finished ? 1.0 : _ctl.value;
                final ph = lesson.steps[step].phrase;
                if (ph != null) {
                  return PhraseStage(
                    phrase: ph,
                    accent: lesson.accent,
                    lang: lesson.lang,
                    t: tt,
                    pulse: _pulse.value,
                    speaking: (playing && !stepDone) || shadowing,
                    onListen: _listen,
                    hidden: _hidden,
                    onReveal: _reveal,
                    onShadow: lesson.urduUi ? _shadow : null,
                    shadowing: shadowing,
                  );
                }
                return CustomPaint(
                  size: Size.infinite,
                  painter: lesson.scene != null
                      ? ScenePainter(lesson, step, tt, _pulse.value)
                      : ChartPainter(lesson, step, tt, _pulse.value),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Per-step chips such as "OB #2 respected" / "OB #1 broken" / "Sweep done".
  Widget _checks() {
    final items = lesson.steps[step].checks;
    if (items.isEmpty) return const SizedBox(height: 0);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        key: ValueKey('checks-$step'),
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < items.length; i++)
            TweenAnimationBuilder<double>(
              key: ValueKey('chk-$step-$i'),
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 380 + i * 160),
              curve: Curves.easeOutBack,
              builder: (_, v, child) => Opacity(
                opacity: v.clamp(0.0, 1.0),
                child: Transform.scale(scale: .85 + .15 * v, child: child),
              ),
              child: _chip(items[i]),
            ),
        ],
      ),
    );
  }

  Widget _chip(CheckItem it) {
    final col = switch (it.state) {
      CheckState.pass => C.green,
      CheckState.fail => C.red,
      CheckState.wait => C.amber,
    };
    final icon = switch (it.state) {
      CheckState.pass => Icons.check_circle_rounded,
      CheckState.fail => Icons.cancel_rounded,
      CheckState.wait => Icons.hourglass_bottom_rounded,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: col.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: col.withOpacity(.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: col),
          const SizedBox(width: 6),
          Text(
            it.label,
            style: mono(11, color: col, w: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _cover() {
    final goals = lesson.keyPoints.take(3).toList();
    return CoverCard(
      accent: lesson.accent,
      hook: lesson.hook,
      goals: goals,
      steps: lesson.steps.length,
      minutes: _coverMinutes,
      onStart: () => _goto(0),
      ur: lesson.urduUi,
    );
  }

  Widget _explain() {
    final s = lesson.steps[step];
    final ex = Teaching.of(lesson.id, step);
    return AnimatedBuilder(
      animation: _ctl,
      builder: (_, __) => ExplainCard(
        accent: lesson.accent,
        index: step,
        total: lesson.steps.length,
        title: s.title,
        caption: s.caption,
        // Recall steps keep the explanation back until the answer is shown.
        points: _hidden ? const [] : ex.points,
        mistake: _hidden ? null : ex.mistake,
        t: (finished || stepDone) ? 1.0 : _ctl.value,
        ur: lesson.urduUi,
      ),
    );
  }

  /// Big "Next" button that appears when a step is done (unless auto-continue is on).
  Widget _cta() {
    final show = started && !finished && stepDone && !autoplay;
    final last = step == _last;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: !show
          ? const SizedBox(key: ValueKey('cta-none'), width: double.infinity)
          : Padding(
              key: ValueKey('cta-$step'),
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _next,
                  icon: Icon(
                    last ? Icons.flag_rounded : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    last
                        ? 'Finish lesson'
                        : 'Next: ${lesson.steps[step + 1].title}',
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: lesson.accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: sans(15, w: FontWeight.w800),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _controls() {
    Widget btn(IconData i, VoidCallback f, {bool primary = false}) =>
        GestureDetector(
          onTap: f,
          child: Container(
            width: primary ? 54 : 42,
            height: primary ? 54 : 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primary ? lesson.accent : C.panel,
              border: Border.all(color: primary ? lesson.accent : C.line),
              boxShadow: primary
                  ? [
                      BoxShadow(
                        color: lesson.accent.withOpacity(.5),
                        blurRadius: 18,
                        spreadRadius: -4,
                      ),
                    ]
                  : const [],
            ),
            child: Icon(
              i,
              color: primary ? Colors.black : C.text,
              size: primary ? 28 : 20,
            ),
          ),
        );

    Widget chip(String label, bool on, VoidCallback f) => GestureDetector(
      onTap: f,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: on ? lesson.accent.withOpacity(.18) : C.panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? lesson.accent : C.line),
        ),
        child: Text(
          label,
          style: mono(
            11,
            color: on ? lesson.accent : C.dim,
            w: FontWeight.w700,
          ),
        ),
      ),
    );

    final primaryIcon = (finished || stepDone)
        ? Icons.replay_rounded
        : (playing ? Icons.pause_rounded : Icons.play_arrow_rounded);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            btn(Icons.skip_previous_rounded, _prev),
            const SizedBox(width: 12),
            btn(primaryIcon, _toggle, primary: true),
            const SizedBox(width: 12),
            btn(Icons.skip_next_rounded, _next),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            chip(
              autoplay ? 'AUTO-CONTINUE: ON' : 'AUTO-CONTINUE: OFF',
              autoplay,
              () => _setAutoplay(!autoplay),
            ),
            for (final s in const [0.75, 1.0, 1.25])
              chip('${s}x', speed == s, () => _setSpeed(s)),
          ],
        ),
      ],
    );
  }

  Widget _rail() => AnimatedBuilder(
    animation: _ctl,
    builder: (_, __) => StepRail(
      lesson: lesson,
      active: finished ? lesson.steps.length : (started ? step : -1),
      progress: _ctl.value,
      onTap: (i) => _goto(i),
    ),
  );

  /// After a programming lesson: its example programs and exercises.
  Widget _codePracticeCard(CodeTopic topic) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CodePracticeScreen(lesson: lesson, accent: lesson.accent),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: glowCard(glow: C.amber, active: true),
        child: Row(
          children: [
            const Icon(Icons.terminal_rounded, color: C.amber, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Practice this topic', style: sans(15.5, w: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(
                    '${topic.examples.length} example programs  ·  ${topic.tasks.length} exercises',
                    style: sans(12.5, color: C.dim, w: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const Icon(Icons.play_circle_fill_rounded, color: C.amber, size: 28),
          ],
        ),
      ),
    );
  }

  /// After a trading lesson: practise the same concept on fresh charts.
  Widget _practiceCard(List<DrillKind> kinds) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DrillScreen(kinds: kinds, title: 'Practice: ${lesson.title}'),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: glowCard(glow: C.amber, active: true),
        child: Row(
          children: [
            const Icon(Icons.fitness_center_rounded, color: C.amber, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Now practise it', style: sans(16, w: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    'Watching is not knowing. Solve fresh charts on your own: ${kinds.map((k) => k.label).join(' · ')}.',
                    style: sans(12.5, color: C.dim, w: FontWeight.w500, h: 1.35),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: C.amber),
          ],
        ),
      ),
    );
  }

  Widget _summary() {
    final hasNext = widget.index < widget.course.lessons.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: glowCard(glow: C.green, active: true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LESSON COMPLETE  +100 XP',
                style: mono(11, color: C.green, w: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < lesson.keyPoints.length; i++)
                TweenAnimationBuilder<double>(
                  key: ValueKey('kp$i'),
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 420 + i * 220),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, child) => Opacity(
                    opacity: v,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - v)),
                      child: child,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 3, right: 8),
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: C.green,
                            size: 16,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            lesson.keyPoints[i],
                            textDirection: dirOf(lesson.keyPoints[i]),
                            style: gloss(
                              lesson.keyPoints[i],
                              sans(14, w: FontWeight.w500, h: 1.4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        QuizCard(
          key: ValueKey('quiz${lesson.id}'),
          quiz: lesson.quiz,
          accent: lesson.accent,
          ur: lesson.urduUi,
          onAnswered: (ok) {
            if (ok) Progress.I.addXp(50);
            Narrator.I.sfx(ok ? 'correct' : 'wrong');
          },
        ),
        if (lessonDrills[lesson.id] case final kinds?) ...[
          const SizedBox(height: 12),
          _practiceCard(kinds),
        ],
        if (CodePractice.byLesson[lesson.id] case final topic?) ...[
          const SizedBox(height: 12),
          _codePracticeCard(topic),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _goto(0),
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text('Replay'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.text,
                  side: const BorderSide(color: C.line),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  if (hasNext) {
                    Navigator.of(context).pushReplacement(
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 420),
                        pageBuilder: (_, __, ___) => LessonScreen(
                          course: widget.course,
                          index: widget.index + 1,
                        ),
                        transitionsBuilder: (_, a, __, child) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position:
                                Tween(
                                  begin: const Offset(.05, 0),
                                  end: Offset.zero,
                                ).animate(
                                  CurvedAnimation(
                                    parent: a,
                                    curve: Curves.easeOutCubic,
                                  ),
                                ),
                            child: child,
                          ),
                        ),
                      ),
                    );
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                icon: Icon(
                  hasNext ? Icons.arrow_forward_rounded : Icons.flag_rounded,
                  size: 18,
                ),
                label: Text(hasNext ? 'Next lesson' : 'Finish track'),
                style: FilledButton.styleFrom(
                  backgroundColor: lesson.accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
