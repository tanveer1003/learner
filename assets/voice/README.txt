Voice clips live here as MP3 (24 kHz mono, 48 kbit/s CBR, no tags, no bit reservoir; see tool/voice_fmt.py):
<lessonId>_intro.mp3, <lessonId>_<stepIndex>.mp3, plus _ar/_t/_y/_c0.._c2/_p<k> for language steps.
_silence.mp3 is sliced by the app to make the pauses between joined clips; keep it.
Generate with tool/gen_voice.py (Kokoro) and tool/gen_voice_ar.py (edge-tts); both write MP3 directly.
Old WAV clips: python3 tool/compress_voice.py converts them and deletes the WAVs.
The app runs fine without clips: lessons then play silently on their normal timing.
