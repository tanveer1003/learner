# SMC Academy (Flutter, frontend only)

Animated learning platform. Tracks so far: **Trading: Smart Money Concepts** (5 lessons) and
**Trading: SMC Strategies** (4 lessons: which OB is respected, sweep + CHoCH + OB, pullback to OB + FVG,
risk and the trade checklist). Educational content, not financial advice.

## Run
```bash
cd smc_academy
flutter create . --platforms=web,android,ios   # generates platform folders, keeps lib/
flutter pub get
flutter run -d chrome
flutter test                                    # WAV joiner tests
```

## "Which OB is price respecting?"
Zones are restyled step by step (`Ann.zone(..., id: 'ob2', glow: true, ...)`): a later annotation with the same
`id` crossfades over the earlier one. Green glowing = respected, red + dim = broken, dim violet = not needed.
Every step can also show checklist chips (`LessonStep.checks`) such as "OB2 respected", "OB3 broken".

## How a lesson plays now (teacher pace)
- A **cover screen** comes first: what you will learn, number of steps, rough time. Nothing plays until you press **Start lesson**.
- Each step plays its animation and voice **once, then waits**. Press **Next** (or Space / right arrow). Left arrow goes back.
- Under the chart: a short typed caption, key points that appear one by one, then a **Common mistake** note.
- **Auto-continue** is OFF by default. Turn it on for a video-like run-through.
- Step length = voice clip length (+0.9 s). With no voice files it follows reading speed (about 145 words/min), at least 7 s.
- Content lives in `assets/teaching/*.json` (spoken script, points, mistake per step, plus an intro per lesson). Edit text there, no Dart changes.

## Narration (recorded neural voice, not live TTS)
Clips are recorded once with Kokoro (voice `af_heart`, 24 kHz, mono, 16-bit) and just played back, so it sounds smooth,
identical everywhere and works offline. **Without the clips the app is silent** (apart from small UI sounds) and shows a
`NO VOICE FILES` badge in the lesson header.

Easiest (no installs): open `tool/voice_colab.ipynb` in Google Colab, upload `tool/narration.json` and `tool/gen_voice.py`,
run the cells, unzip the download into `assets/voice/`.

Or locally:
1. `pip install kokoro soundfile numpy` (+ `espeak-ng` installed on the system)
2. `python3 tool/extract_narration.py`  rebuilds `tool/narration.json` from the lessons and `assets/teaching/*.json`
3. `python3 tool/gen_voice.py`          records `assets/voice/<lessonId>_intro.wav` and `<lessonId>_<step>.wav`
   (`--only which-ob` one lesson, `--force` redo all, `--fake` silent placeholders to test pacing)

- Jargon is spoken in full ("CHoCH" -> "change of character", "OB2" -> "order block two") via the lexicon in `gen_voice.py`.
- `lib/audio/wav_join.dart` joins clips with 45 ms of silence ("Lesson complete." + "Quick check."). All clips must share one format.
- Soft UI sounds (`assets/sounds`, from `tool/gen_sfx.py`): step tick, "respect" shimmer, success chime, correct, wrong.
- Mute button in the lesson header. 0.75x / 1x / 1.25x also changes the voice rate.
- Download managers (e.g. IDM) can grab the .wav files in the browser and block playback. Turn the extension off for localhost or use an incognito window.

## Structure
- `lib/data/`      models, chart lessons (`lessons_a/b/c.dart`), diagram-lesson loader (`tech_lessons.dart`), catalog
- `assets/lessons/` DSA, System Design, Git and AI Agents lessons as JSON (nodes, arrows, steps, teaching text, quiz)
- `lib/widgets/`   chart painter, diagram painter (`scene_painter.dart`), step rail, quiz, hero animation
- `lib/screens/`   home, course, lesson player
- `lib/audio/`     `wav_join.dart` (pure Dart), `narrator.dart` (playback)
- `tool/`          narration extraction, voice + sfx generators

## Add a lesson
Write a function returning `Lesson` (see `lessons_c.dart`): describe swings with `buildLegs`, add explicit
`Candle`s where you need exact shapes (sweeps, FVGs), then steps with annotations. Add it in `catalog.dart`,
then re-run steps 2-3 above to record its voice.

## Add a diagram lesson (any non-chart topic)
Add an entry to `assets/lessons/<course>.json`: a `scene` (nodes with x/y 0..1, edges) and `steps`. Each step can
`show`/`gone` nodes and edges (`"a>b"`), `hot` (glow), `flow` (a packet travelling along an edge), `vals` (new text),
`moves` (node to a new x,y) and `tints` (new colour). Everything is cumulative, so jumping to any step draws the right
picture. Then run `python3 tool/extract_narration.py` to refresh the voice script (134 clips in total now).

## Languages (Arabic first): three tracks
- **Basics** (`ar_basics.json`): greetings, alphabet I, numbers, essential words, days & time, family. Phrase cards.
- **Real Situations** (`arabic.json`): 10 place-based conversations.
- **Survival Kit** (`ar_survival.json`): don't understand, help & emergencies, money & numbers.
The situation format:
`assets/lessons/arabic.json`: each lesson is a place (meeting someone, airport, hotel, restaurant, taxi, market). Each step
is one exchange: the other person speaks (Arabic written in right to left, transliteration, meaning, word breakdown), then
it is your turn: tap any of 3 replies to hear it, then choose the right one (or, on repeat turns, say the line out loud).
Audio per step = their line (male voice), an English tip, and your line (repeat turns). Tapping any bubble replays it.
- English tip clips: `<lesson>_<n>.wav` (Kokoro, `tool/gen_voice.py`).
- Arabic clips: `<lesson>_<n>_t.wav` (them), `_c0.._c2` (answer options) or `_y` (repeat line) from
  `python3 tool/gen_voice_ar.py` (`pip install edge-tts`; Kokoro has no Arabic). 458 clips in total (229 Arabic + 229 Persian); male voice for them, female for you.
- Both are in `tool/voice_colab.ipynb`. A new language or situation = a new JSON file/entry (+ a voice name via `--voice`).
- The Arabic is simple standard Arabic understood everywhere; have a native speaker review before release.

### Persian
Same three tracks (`fa_basics.json`, `persian.json`, `fa_survival.json`, lessons marked `"lang": "fa"`). Persian text uses the bundled
Vazirmatn font; voices are `fa-IR-FaridNeural` (them) and `fa-IR-DilaraNeural` (you) via `tool/gen_voice_ar.py`, which picks the
voice per clip from the lesson language. Spoken (Tehrani) Persian, polite register, written without vowel marks as in real life.
New language = add `"lang": "xx"`, a font in `theme.dart`, and a voice pair in `tool/extract_narration.py`.
