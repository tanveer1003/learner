#!/usr/bin/env python3
"""Records the Arabic and Persian phrases ONCE with a native neural voice (Microsoft Edge voices via edge-tts)
and saves clips into assets/voice/ in the app's MP3 format (tool/voice_fmt.py), like every other clip.

    pip install edge-tts          # needs internet; plus ffmpeg, or `pip install imageio-ffmpeg`
    python3 tool/extract_narration.py
    python3 tool/gen_voice_ar.py              # generate every missing clip
    python3 tool/gen_voice_ar.py --force      # regenerate everything
    python3 tool/gen_voice_ar.py --voice ar-EG-SalmaNeural   # Egyptian accent, for example
    python3 tool/gen_voice_ar.py --rate=-20%  # slower, clearer for learners

In situation dialogues the other person is a man (ar-SA-HamedNeural) and "you" is a woman
(ar-SA-ZariyahNeural) so the two sound different; --voice forces one voice for everything.
Persian uses fa-IR-FaridNeural (man) and fa-IR-DilaraNeural (woman).
English course: phrases use en-US-GuyNeural / en-US-JennyNeural, and the Urdu teacher
narration (intro + every step) uses ur-PK-UzmaNeural.
Voices to try: ar-SA-ZariyahNeural (Saudi, female, default), ar-SA-HamedNeural (Saudi, male),
ar-EG-SalmaNeural / ar-EG-ShakirNeural (Egyptian), ar-AE-FatimaNeural (Gulf).
Why not Kokoro? Kokoro has no Arabic voice, so Arabic needs its own generator.
"""
import argparse, asyncio, json, os, sys, tempfile

sys.path.insert(0, os.path.dirname(__file__))
import voice_fmt

ROOT = os.path.join(os.path.dirname(__file__), '..')
OUT = os.path.join(ROOT, 'assets', 'voice')


async def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--force', action='store_true')
    ap.add_argument('--voice', default=None)
    ap.add_argument('--rate', default=None, help='default -15%%, or ratesByLang from narration.json')
    ap.add_argument('--only', default=None, help='only clips whose name starts with this, e.g. ar-greet')
    a = ap.parse_args()
    try:
        import edge_tts
    except ImportError:
        sys.exit('pip install edge-tts')
    data = json.load(open(os.path.join(ROOT, 'tool', 'narration.json'), encoding='utf-8'))
    voices = data.get('voicesAr', {})
    default_voice = a.voice or data.get('voiceAr', 'ar-SA-ZariyahNeural')
    os.makedirs(OUT, exist_ok=True)
    done = skipped = 0
    failed = []
    for c in data.get('clipsAr', []):
        if a.only and not c['file'].startswith(a.only):
            continue
        dst = os.path.join(OUT, c['file'] + voice_fmt.EXT)
        if os.path.exists(dst) and not a.force:
            skipped += 1
            continue
        by_lang = data.get('voicesByLang', {}).get(c.get('lang', 'ar'), voices)
        voice = a.voice or by_lang.get(c.get('role', ''), default_voice)
        rate = a.rate or data.get('ratesByLang', {}).get(c.get('lang', 'ar'), '-15%')
        for attempt in range(4):  # edge-tts sometimes returns empty audio; retry before giving up
            try:
                with tempfile.TemporaryDirectory() as td:
                    mp3 = os.path.join(td, 'a.mp3')
                    await edge_tts.Communicate(c['text'], voice, rate=rate).save(mp3)
                    voice_fmt.encode(mp3, dst)
                break
            except Exception as e:
                if os.path.exists(dst):
                    os.remove(dst)
                print(f'retry {attempt + 1} {c["file"]}: {e}')
                await asyncio.sleep(2 * (attempt + 1))
        else:
            failed.append(c['file'])
            continue
        done += 1
        print('recorded', c['file'])
    print(f'{done} recorded, {skipped} already there -> {OUT}')
    if failed:
        print('FAILED (rerun to retry):', ' '.join(failed))


asyncio.run(main())
