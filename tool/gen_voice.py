#!/usr/bin/env python3
"""Records the lesson narration ONCE with a neural voice (Kokoro, voice "af_heart", Apache-2.0)
and saves clips into assets/voice/ in the app's MP3 format (tool/voice_fmt.py; needs ffmpeg
or `pip install imageio-ffmpeg`).

    pip install kokoro soundfile numpy        # also needs espeak-ng installed on the system
    python3 tool/extract_narration.py         # (re)build tool/narration.json from the lessons
    python3 tool/gen_voice.py                 # generate every missing clip
    python3 tool/gen_voice.py --force         # regenerate everything
    python3 tool/gen_voice.py --only which-ob # one lesson
    python3 tool/gen_voice.py --only pa-qm,smc-ote  # several lessons (comma-separated)
    python3 tool/gen_voice.py --fake          # silent placeholder clips, to test pacing without Kokoro

Every clip MUST go through voice_fmt.encode so clips can be joined without glitches.
"""
import argparse, json, os, re, sys, tempfile, wave

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import voice_fmt

ROOT = os.path.join(os.path.dirname(__file__), '..')
OUT = os.path.join(ROOT, 'assets', 'voice')
SR = 24000

# Spoken form of trading jargon (the screen keeps the short form).
LEXICON = [
    (r'\s*\((?:HL|LH|HH|LL|SH|SL|OB|BOS|CHoCH|FVG|SMC)\)', ''),
    (r'\bCHoCH\b', 'change of character'),
    (r'\bBOS\b', 'break of structure'),
    (r'\bOBs\b', 'order blocks'),
    (r'\bOB([123])\b', lambda m: 'order block ' + ['one', 'two', 'three'][int(m.group(1)) - 1]),
    (r'\bOB\b', 'order block'),
    (r'\bFVG\b', 'fair value gap'),
    (r'\bSMC\b', 'smart money concepts'),
    (r'\bBELOW\b', 'below'),
    (r'\bRR\b', 'risk to reward'),
]


def spoken(text: str) -> str:
    for pat, rep in LEXICON:
        text = re.sub(pat, rep, text)
    return re.sub(r'\s+', ' ', text).strip()


def trim_and_pad(a: np.ndarray, lead=0.06, tail=0.18, thr=0.008) -> np.ndarray:
    idx = np.where(np.abs(a) > thr)[0]
    if len(idx):
        a = a[idx[0]: idx[-1] + 1]
    fade = int(SR * 0.008)
    if len(a) > 2 * fade:
        a[:fade] *= np.linspace(0, 1, fade)
        a[-fade:] *= np.linspace(1, 0, fade)
    return np.concatenate([np.zeros(int(SR * lead)), a, np.zeros(int(SR * tail))]).astype(np.float32)


def write_clip(path: str, a: np.ndarray):
    pcm = (np.clip(a, -1, 1) * 32767).astype('<i2')
    with tempfile.TemporaryDirectory() as td:
        wav = os.path.join(td, 'a.wav')
        with wave.open(wav, 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        voice_fmt.encode(wav, path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--force', action='store_true')
    ap.add_argument('--only', help='lesson id(s), comma-separated, e.g. which-ob,pa-qm')
    ap.add_argument('--fake', action='store_true', help='silent placeholders (no Kokoro needed)')
    ap.add_argument('--speed', type=float, default=0.97, help='voice speed (1.0 = default)')
    args = ap.parse_args()

    data = json.load(open(os.path.join(ROOT, 'tool', 'narration.json'), encoding='utf-8'))
    items = data['clips'] + data['ui']
    if args.only:
        ids = [x.strip() for x in args.only.split(',') if x.strip()]
        items = [i for i in items if any(i['file'].startswith(x + '_') for x in ids)]
    os.makedirs(OUT, exist_ok=True)

    pipe = None
    if not args.fake:
        from kokoro import KPipeline  # downloads the model from Hugging Face on first run
        pipe = KPipeline(lang_code='a')

    total = 0.0
    for it in items:
        path = os.path.join(OUT, it['file'] + voice_fmt.EXT)
        if os.path.exists(path) and not args.force:
            continue
        text = spoken(it['text'])
        if args.fake:
            audio = np.zeros(int(SR * (0.35 * len(text.split()) + 0.3)), dtype=np.float32)
        else:
            parts = []
            for _, _, chunk in pipe(text, voice=data['voice'], speed=args.speed):
                parts.append(np.asarray(chunk, dtype=np.float32))
                parts.append(np.zeros(int(SR * 0.10), dtype=np.float32))
            audio = trim_and_pad(np.concatenate(parts))
        write_clip(path, audio)
        total += len(audio) / SR
        print(f'{it["file"]:<22} {len(audio)/SR:5.1f}s  {text[:70]}')
    print(f'done: {total:.0f}s of audio written to assets/voice/')


if __name__ == '__main__':
    main()
