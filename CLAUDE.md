# SMC Academy (Flutter learning platform, frontend only)

Run: `flutter pub get && flutter run -d chrome`. Windows path with a space: `set PUB_CACHE=C:\pub_cache` (objective_c hook error is harmless on web).

## What it is
Teacher-paced animated lessons (cover -> step -> Next, no autoplay), with pre-recorded voice clips. Courses: SMC trading (Dart lessons), Python / DSA / System Design / Git / AI Agents / AI & Machine Learning (diagram JSON), Arabic, Persian and English x3 tracks each (Basics, Real Situations, Survival Kit). English is for Urdu speakers: explanations, narration and meanings are in Urdu.

## Layout
- `lib/data/models.dart` Lesson, LessonStep, Ann (chart annotations), Scene/SNode/SEdge (diagrams), Phrase, Convo (dialogues)
- `lib/data/lessons_a/b/c.dart` SMC chart lessons; `lessons_pa.dart` + `lessons_pa2.dart` Price Action course (`pa-*`, teaching in `price_action.json` / `price_action_pro.json`); `lessons_liq.dart` liquidity lessons (`liq-*`, `liquidity.json`) and `lessons_smc2.dart` advanced SMC (`smc-*`, `smc_advanced.json`), both inside the `smc` course; every chart lesson needs an entry in `lessonDrills` (a test checks); `trading_drills.dart` generates random practice charts for `screens/drill_screen.dart` (shown on courses with `drills: true`; mirrored highs/lows, tested in `test/trading_drills_test.dart`); `catalog.dart` course list; `tech_lessons.dart` loads `assets/lessons/*.json`
- `lib/data/sections.dart` home layout: LANGUAGES (language -> tracks), STUDY (subject -> grade -> chapter; a chapter is a catalog course), DEVELOPMENT, TRADING. New courses must be placed here or they land in MORE.
- `assets/teaching/*.json` extra text for SMC lessons; `assets/lessons/*.json` all other lessons (content + teaching text + quiz)
- `lib/screens/lesson_screen.dart` the player (voice sequencing, Next, speed, keyboard)
- `lib/widgets/` chart_painter, scene_painter (diagrams), phrase_stage, conversation_stage (language), quiz, step rail
- `lib/audio/` mp3_join.dart (pure Dart MP3 frame joiner + duration), narrator.dart (audioplayers)
- `tool/` extract_narration.py -> narration.json; gen_voice.py (Kokoro, English); gen_voice_ar.py (edge-tts: Arabic, Persian, English phrases, Urdu narration); voice_fmt.py (the clip format, used by both); compress_voice.py (WAV -> MP3); gen_sfx.py; voice_colab.ipynb

## Voice clips (not in repo until generated)
All clips: MP3 in `assets/voice/`, 24 kHz mono 48k CBR with no tags, no Xing header and no bit reservoir (`tool/voice_fmt.py`), so the app joins them byte-wise and counts frames for durations. Always encode through `voice_fmt.encode`. `_silence.mp3` supplies the pauses between joined clips. The generators need ffmpeg (or `pip install imageio-ffmpeg`). Names: `<lessonId>_intro`, `<lessonId>_<step>`; language steps add `_ar` (phrase) or `_t` / `_y` / `_c0.._c2` (dialogue). Run `python3 tool/extract_narration.py` after changing lessons, then the generators.

## Gotchas
- Lesson ids must be unique (they name audio files). Dialogue `choices[0]` must equal `you.ar`.
- Language lessons set `"lang": "ar" | "fa" | "en"` (fonts Amiri / Vazirmatn in `theme.dart: arabic()`). Every language uses the field names `ar/tr/en`: `ar` = text being learned, `tr` = how to say it, `en` = meaning. In `"en"` lessons, `tr`/`en` and all teaching text are Urdu (Noto Nastaliq Urdu, `urdu()`), and narration clips come from gen_voice_ar.py (ur-PK voice), not Kokoro.
- English tracks: Basics, Vocabulary (`en-w-*`, each word also gets a `_p<k>` clip for review), Tenses (`en-t-*`), Grammar Traps (`en-g-*`), Real Situations, Translate (`en-x-*`), Survival Kit.
- `"recall": true` on a phrase = retrieval step: Urdu meaning first, "Show answer" reveals the English and plays `_ar`; its narration must not say the answer.
- Progress and Daily Review (`lib/core/review.dart`, Leitner boxes 1/3/7/14/30/60 days) are saved with shared_preferences. Review pulls items from finished language lessons.
- Not yet compiled by the author on every change; run `flutter analyze` first. `flutter test` also needs the short path (see Android build below).
- Arabic/Persian/Urdu content needs a native-speaker review before release.
- Release signing: `android/key.properties` (git-ignored) points at the keystore in `C:\Users\Pakistan Zindabad\keys\`; without it release builds use the debug key. Gradle needs `JAVA_HOME=C:\Program Files\Android\Android Studio\jbr`. Lessons map to drills in `lessonDrills` / `courseDrills` (`trading_drills.dart`).
- Android build: the space in the user folder breaks the objective_c hook. Build with `C:\Users\PAKIST~1\Development\flutter\bin\flutter.bat build apk --release`.
