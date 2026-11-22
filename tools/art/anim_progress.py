#!/usr/bin/env python3
"""Progress of the animation rebuild, one row per exercise, as JSON (2026-11-22).

  anim_progress.py [--out build/anim-progress.json]

Reads: the M4 Grok batch (jobs.json / per-target .json), build/grok-plates/<id>/summary.json
(alignment), build/grok-plates/review.json (key-frame review verdicts, written by hand from
the review agents' reports), build/ltx-anim/<id>/ (renders) and art/anim/<id>/ai.json (installed).
Written as {rows, meta} for the progress dashboard artifact.
"""
import argparse, datetime, json, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import interpolate as interp  # noqa: E402

REPO = interp.REPO
GP = os.path.join(REPO, 'build', 'grok-plates')
EQ_KO = {'none': '맨몸', 'mat': '매트', 'band': '밴드', 'dumbbell': '덤벨', 'kettlebell': '케틀벨', 'bar': '철봉', 'machine': '기구'}
ORDER = list(EQ_KO)


def catalog():
    src = open(os.path.join(REPO, 'lib/data/exercise_catalog.dart')).read() + open(os.path.join(REPO, 'lib/data/gym_catalog.dart')).read()
    out = {}
    for m in re.finditer(r"id:\s*'([a-z0-9_]+)'(.*?)equipment:\s*Equipment\.(\w+)", src, re.S):
        ko = re.search(r"nameKo:\s*'([^']*)'", m.group(2))
        out[m.group(1)] = (ko.group(1) if ko else m.group(1), m.group(3))
    return out


def m4_done():
    """target counts per exercise from the M4 batch: total jobs and finished ones."""
    # M4 ~/gym-free-grok/batch/status.py prints {per, status, done, total}
    r = subprocess.run(['ssh', '-o', 'ConnectTimeout=10', 'macmini4', '/usr/bin/python3 ~/gym-free-grok/batch/status.py'],
                       capture_output=True, text=True)
    return json.loads(r.stdout) if r.returncode == 0 else {'per': {}, 'status': 'M4 unreachable', 'done': 0, 'total': 0}


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--out', default=os.path.join(REPO, 'build', 'anim-progress.json'))
    a = ap.parse_args()
    cat = catalog(); m4 = m4_done()
    review = json.load(open(os.path.join(GP, 'review.json'))) if os.path.exists(os.path.join(GP, 'review.json')) else {}
    rows = []
    for ex, (name, eq) in cat.items():
        total, grok = m4['per'].get(ex, [0, 0])
        s = os.path.join(GP, ex, 'summary.json')
        aligned = None
        if os.path.exists(s):
            t = json.load(open(s))['targets']
            aligned = sum(1 for v in t.values() if v.get('chosen'))
        rv = review.get(ex, {}).get('verdict', '')
        ai = os.path.join(REPO, 'art', 'anim', ex, 'ai.json')
        backend = json.load(open(ai)).get('backend', '') if os.path.exists(ai) else ''
        rendered = os.path.isdir(os.path.join(REPO, 'build', 'ltx-anim', ex))
        if backend.startswith('ltx'):
            stage = '6 앱 반영'
        elif rendered:
            stage = '5 영상 리뷰'
        elif rv == 'PASS':
            stage = '4 영상 대기'
        elif rv == 'FAIL':
            stage = '3 원화 재작업'
        elif total and grok == total and aligned == total:
            stage = '2 원화 리뷰'
        elif total and grok == total:
            stage = '2b 보정 안 됨'
        elif grok:
            stage = '1 Grok 진행'
        else:
            stage = '0 Grok 대기'
        rows.append({'id': ex, 'name': name, 'equipment': EQ_KO.get(eq, eq), 'eq_order': ORDER.index(eq) if eq in ORDER else 9,
                     'targets': total, 'grok_done': grok, 'aligned': aligned if aligned is not None else 0,
                     'keyframe_review': rv or '-', 'review_note': review.get(ex, {}).get('note', ''),
                     'stage': stage, 'old_anim': backend or 'optical-flow'})
    rows.sort(key=lambda r: (r['eq_order'], r['id']))
    now = datetime.datetime.now().strftime('%Y-%m-%d %H:%M')
    meta = [{'label': 'Generated', 'value': now}, {'label': 'Grok batch', 'value': f"{m4['done']}/{m4['total']} ({m4['status']})"},
            {'label': 'Script', 'value': 'tools/art/anim_progress.py'}]
    json.dump({'rows': rows, 'meta': meta}, open(a.out, 'w'), ensure_ascii=False, indent=0)
    from collections import Counter
    print(a.out, len(rows), Counter(r['stage'] for r in rows), m4['done'], m4['total'])


if __name__ == '__main__':
    main()
