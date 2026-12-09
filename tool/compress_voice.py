#!/usr/bin/env python3
"""Converts every assets/voice/*.wav into the app's MP3 clip format (see voice_fmt.py),
then deletes the WAV. Also writes assets/voice/_silence.mp3, which the app slices to make
the pauses between joined clips. Safe to rerun: a WAV is deleted only after its MP3 is written.

    pip install imageio-ffmpeg      # only if ffmpeg is not installed
    python3 tool/compress_voice.py
    python3 tool/compress_voice.py --keep   # keep the WAV files
"""
import argparse, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(__file__))
import voice_fmt

OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'voice')


def silence():
    dst = os.path.join(OUT, '_silence' + voice_fmt.EXT)
    tmp = dst + '.wav'
    subprocess.run([voice_fmt.ffmpeg(), '-y', '-loglevel', 'error', '-f', 'lavfi',
                    '-i', 'anullsrc=r=24000:cl=mono', '-t', '2', tmp], check=True)
    voice_fmt.encode(tmp, dst)
    os.remove(tmp)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--keep', action='store_true', help='keep the WAV files')
    a = ap.parse_args()
    silence()
    wavs = sorted(f for f in os.listdir(OUT) if f.endswith('.wav'))
    before = sum(os.path.getsize(os.path.join(OUT, f)) for f in wavs)

    def one(f):
        src = os.path.join(OUT, f)
        voice_fmt.encode(src, src[:-4] + voice_fmt.EXT)
        if not a.keep:
            os.remove(src)

    failed = []
    with ThreadPoolExecutor(max_workers=os.cpu_count() or 4) as ex:
        for f, err in zip(wavs, ex.map(lambda f: _safe(one, f), wavs)):
            if err:
                failed.append(f)
                print('FAILED', f, err)
    after = sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT)
                if f.endswith(voice_fmt.EXT))
    print(f'{len(wavs) - len(failed)} clips: {before / 1e6:.0f} MB WAV -> '
          f'{after / 1e6:.0f} MB MP3 (all mp3 in folder)')
    if failed:
        sys.exit(1)


def _safe(fn, x):
    try:
        fn(x)
        return None
    except Exception as e:  # noqa: BLE001
        return e


if __name__ == '__main__':
    main()
