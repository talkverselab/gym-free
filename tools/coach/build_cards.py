"""Merge the researched coach cards into the app asset and check them against docs/coach/SCHEMA.md.

  docs/coach/research/cards_*.json + sources_*.json  ->  assets/coach/cards.json, sources.json
Usage: python tools/coach/build_cards.py   (run `flutter test tools/coach/dump_catalog.dart` first for build/coach/catalog.json)
"""
import glob, json, os, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CHECKS = {'depth', 'lockout', 'tempo_fast', 'range_fade', 'asymmetry', 'knee_valgus', 'torso_lean', 'torso_swing',
          'hip_sag', 'hip_pike', 'shrug', 'elbow_drift', 'head_drop', 'hold_drift'}
# Faults the camera check cannot judge fairly for that move (upside down, face up, arms overhead, twisting on
# purpose). Left out so the voice coach never corrects something that was not wrong.
DROP = {'superman': {'shrug'}, 'pilates_hundred': {'shrug'}, 'handstand_hold': {'hip_sag'}, 'crab_walk': {'hip_sag'},
        'flutter_kick': {'asymmetry'}, 'bicycle_hold': {'asymmetry'}, 'nordic_curl': {'hip_pike'},
        'db_russian_twist': {'elbow_drift'}, 'kb_russian_twist': {'elbow_drift'}, 'm_ab_crunch': {'elbow_drift'},
        'm_cable_crunch': {'elbow_drift'}, 'kb_turkish_getup': {'elbow_drift'}, 'kb_windmill': {'elbow_drift'},
        'plank_shoulder_tap': {'torso_swing'}, 'bird_dog': {'torso_swing'}}
cat = {x['id']: x for x in json.load(open(f'{R}/build/coach/catalog.json'))}
cards, sources, bad = {}, {}, []
for f in sorted(glob.glob(f'{R}/docs/coach/research/sources_*.json')):
    for k, v in json.load(open(f)).items():
        sources.setdefault(k, v)
for f in sorted(glob.glob(f'{R}/docs/coach/research/cards_*.json')):
    for c in json.load(open(f)):
        i = c.get('id')
        if i not in cat: bad.append(f'{i}: not in catalog'); continue
        if i in cards: bad.append(f'{i}: twice'); continue
        e = cat[i]
        if not c.get('muscles', {}).get('primary'): bad.append(f'{i}: no primary muscle')
        for k in ('posture', 'force', 'breath', 'muscle'):
            if not c.get('check', {}).get(k, {}).get('ko'): bad.append(f'{i}: check.{k} missing')
        if not c.get('summary', {}).get('ko'): bad.append(f'{i}: summary missing')
        keep = []
        for x in c.get('faults', []):
            ch = x.get('check')
            if ch not in CHECKS: bad.append(f'{i}: unknown check {ch}'); continue
            if ch in ('depth', 'lockout') and not e['joint']: bad.append(f'{i}: {ch} without a tracked joint (dropped)'); continue
            if ch == 'hold_drift' and e['mode'] != 'time': bad.append(f'{i}: hold_drift on a rep move (dropped)'); continue
            if ch in DROP.get(i, ()): continue
            keep.append(x)
        c['faults'] = keep
        c['sources'] = [s for s in c.get('sources', []) if s in sources or bad.append(f'{i}: source {s} not in sources (dropped)')]
        cards[i] = c
missing = [i for i in cat if i not in cards]
out = [cards[i] for i in cat if i in cards]
used = {s for c in out for s in c['sources']}
os.makedirs(f'{R}/assets/coach', exist_ok=True)
json.dump(out, open(f'{R}/assets/coach/cards.json', 'w'), ensure_ascii=False, separators=(',', ':'))
json.dump({k: v for k, v in sorted(sources.items()) if k in used}, open(f'{R}/assets/coach/sources.json', 'w'), ensure_ascii=False, indent=1)
print(f'{len(out)} cards, {len(used)} sources, {len(missing)} missing, {len(bad)} notes')
for b in bad: print('  ', b)
if missing: print('missing:', ' '.join(missing))
