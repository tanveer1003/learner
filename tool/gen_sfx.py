#!/usr/bin/env python3
"""Generates the soft UI sounds (pure Python, no deps). 24 kHz, mono, 16-bit WAV.
Run from the project root:  python3 tool/gen_sfx.py
"""
import math, struct, wave, os

SR = 24000
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sounds')


def tone(freq, dur, amp=1.0, decay=6.0, attack=0.008, harmonics=((1, 1.0), (2, 0.28), (3, 0.08)), glide=None):
    n = int(SR * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = freq if glide is None else freq + (glide - freq) * (t / dur)
        phase += 2 * math.pi * f / SR
        s = sum(a * math.sin(phase * h) for h, a in harmonics)
        env = min(1.0, t / attack) * math.exp(-decay * t)
        out.append(s * env * amp)
    return out


def mix(parts, total):
    buf = [0.0] * int(SR * total)
    for start, samples in parts:
        o = int(SR * start)
        for i, v in enumerate(samples):
            if o + i < len(buf):
                buf[o + i] += v
    return buf


def save(name, samples, peak=0.55):
    m = max(abs(v) for v in samples) or 1.0
    k = peak / m
    # 6 ms fade-out so the file always ends at zero (no click)
    fade = int(SR * 0.006)
    for i in range(fade):
        samples[-1 - i] *= i / fade
    with wave.open(os.path.join(OUT, name), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, v * k)) * 32767)) for v in samples))
    print(f'{name}: {len(samples)/SR:.2f}s')


os.makedirs(OUT, exist_ok=True)
# soft tick when a step starts
save('step.wav', tone(740, 0.16, decay=22, harmonics=((1, 1.0), (2, 0.15))), peak=0.35)
# glowing shimmer when an order block is respected (rising arpeggio)
save('respect.wav', mix([(0.00, tone(523.25, 0.9, decay=5)), (0.09, tone(659.25, 0.9, decay=5)),
                         (0.18, tone(783.99, 1.0, decay=4.5)), (0.27, tone(1046.5, 1.0, decay=4.5, amp=0.7))], 1.3), peak=0.5)
# lesson complete: bright three-note chime
save('success.wav', mix([(0.00, tone(659.25, 0.7, decay=6)), (0.14, tone(783.99, 0.7, decay=6)),
                         (0.28, tone(1046.5, 1.2, decay=4))], 1.5), peak=0.55)
save('correct.wav', mix([(0.0, tone(880, 0.45, decay=8)), (0.08, tone(1318.5, 0.6, decay=7))], 0.7), peak=0.5)
save('wrong.wav', tone(196, 0.32, decay=9, glide=146.8, harmonics=((1, 1.0), (2, 0.2))), peak=0.45)
