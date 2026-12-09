#!/usr/bin/env python3
"""Builds tool/narration.json: what the narrator says for every lesson.
Spoken text = "say" from assets/teaching/*.json (falls back to the step caption in lib/data/lessons_*.dart).
Clip file names: <lessonId>_intro.mp3 and <lessonId>_<stepIndex>.mp3 (the app looks for exactly these).
Run from the project root:  python3 tool/extract_narration.py
"""
import glob, json, os, re

root = os.path.join(os.path.dirname(__file__), '..')
STR = r"""(?:'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)")"""
teaching = {}
for tp in sorted(glob.glob(os.path.join(root, 'assets', 'teaching', '*.json'))):
    teaching.update(json.load(open(tp, encoding='utf-8')))

clips = []
clips_ar = []
for path in sorted(glob.glob(os.path.join(root, 'lib', 'data', 'lessons_*.dart'))):
    src = open(path, encoding='utf-8').read()
    heads = list(re.finditer(r"return Lesson\(\s*id:\s*'([^']+)'", src))
    for i, h in enumerate(heads):
        seg = src[h.end(): heads[i + 1].start() if i + 1 < len(heads) else len(src)]
        lid = h.group(1)
        t = teaching.get(lid, {})
        if t.get('intro'):
            clips.append({'file': f'{lid}_intro', 'text': t['intro']})
        n = 0
        for m in re.finditer(r'LessonStep\(', seg):
            step = seg[m.end():]
            nxt = re.search(r'LessonStep\(|keyPoints:', step)
            step = step[: nxt.start()] if nxt else step
            say = re.search(r'\bsay:\s*' + STR, step)
            cap = re.search(r'\bcaption:\s*' + STR, step)
            raw = say or cap
            if not raw:
                raise SystemExit(f'no caption in {h.group(1)} step {n}')
            text = (raw.group(1) or raw.group(2)).replace("\\'", "'").replace('\\"', '"')
            tsteps = t.get('steps', [])
            if n < len(tsteps) and tsteps[n].get('say'):
                text = tsteps[n]['say']
            clips.append({'file': f'{h.group(1)}_{n}', 'text': text})
            n += 1
        if t and len(t.get('steps', [])) != n:
            raise SystemExit(f'{lid}: teaching.json has {len(t["steps"])} steps but the lesson has {n}')
# Diagram lessons (DSA, System Design, Git, AI Agents) keep everything in assets/lessons/*.json
for lp in sorted(glob.glob(os.path.join(root, 'assets', 'lessons', '*.json'))):
    for L in json.load(open(lp, encoding='utf-8'))['lessons']:
        lang = L.get('lang', 'ar')
        # English course: the teacher speaks Urdu (edge-tts), not Kokoro English.
        narr = (lambda c: clips_ar.append({**c, 'role': 'narrator', 'lang': 'ur'})) if lang == 'en' else clips.append
        if L.get('intro'):
            narr({'file': L['id'] + '_intro', 'text': L['intro']})
        for n, st in enumerate(L['steps']):
            narr({'file': f"{L['id']}_{n}", 'text': st.get('say') or st['caption']})
            cv = st.get('convo')
            if cv:  # situation dialogue: other person's line, your line / your answer options
                clips_ar.append({'file': f"{L['id']}_{n}_t", 'text': cv['them']['ar'], 'role': 'them', 'lang': lang})
                if cv.get('choices'):
                    for k, ch in enumerate(cv['choices']):
                        clips_ar.append({'file': f"{L['id']}_{n}_c{k}", 'text': ch['ar'], 'role': 'you', 'lang': lang})
                else:
                    clips_ar.append({'file': f"{L['id']}_{n}_y", 'text': cv['you']['ar'], 'role': 'you', 'lang': lang})
            ph = st.get('phrase')
            if ph:  # native-speaker Arabic clip (edge-tts), played before and after the explanation
                clips_ar.append({'file': f"{L['id']}_{n}_ar", 'text': ph.get('arSay') or ph['ar'], 'role': 'you', 'lang': lang})
                if L['id'].startswith('en-w-'):  # vocabulary: one clip per word for Daily Review
                    for k, pt in enumerate(ph.get('parts', [])):
                        clips_ar.append({'file': f"{L['id']}_{n}_p{k}", 'text': pt['ar'].replace(' / ', ', '), 'role': 'you', 'lang': lang})
data = {
    'voice': 'af_heart',
    'sampleRate': 24000,
    'clips': clips,
    'clipsAr': clips_ar,
    'voiceAr': 'ar-SA-ZariyahNeural',
    'voicesAr': {'them': 'ar-SA-HamedNeural', 'you': 'ar-SA-ZariyahNeural'},
    'voicesByLang': {
        'ar': {'them': 'ar-SA-HamedNeural', 'you': 'ar-SA-ZariyahNeural'},
        'fa': {'them': 'fa-IR-FaridNeural', 'you': 'fa-IR-DilaraNeural'},
        'en': {'them': 'en-US-GuyNeural', 'you': 'en-US-JennyNeural'},
        'ur': {'narrator': 'ur-PK-UzmaNeural'},
    },
    # Speaking rate per language; target phrases are slowed for learners, the Urdu teacher barely.
    'ratesByLang': {'ur': '-5%'},
    'ui': [
        {'file': 'ui_complete', 'text': 'Lesson complete.'},
        {'file': 'ui_quiz', 'text': 'Quick check.'},
        {'file': 'ui_next', 'text': 'Ready for the next lesson?'},
    ],
}
out = os.path.join(root, 'tool', 'narration.json')
json.dump(data, open(out, 'w', encoding='utf-8'), indent=2, ensure_ascii=False)
print(f'{len(clips_ar)} edge-tts clips: Arabic, Persian, English phrases, Urdu narration (tool/gen_voice_ar.py), {len(clips)} narration clips + {len(data["ui"])} ui clips -> {out}')
