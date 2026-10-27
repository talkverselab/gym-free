"""Regenerate plates 2..N from plate 1 with Grok image edit (plates_<round>.json), then a sheet per id.

Usage: plates_batch.py <spec.json> [ids...]   -> build/grok-plates/<id>/f<N>-0.jpg, build/grok-plates/sheets/<id>.jpg"""
import json, os, subprocess, sys, cv2, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.dirname(HERE))
import interpolate as interp
PRE = ("Edit this exact image. Keep everything else identical: the same woman, cap, outfit, black-and-white muscle line art, "
       "plain light grey paper background, the same camera, the same figure size and position on the canvas, the same equipment, "
       "and the red shading on exactly the same muscles with the same strength. Change only the pose: ")
POST = " No text, no extra objects, no zoom."
LINE = " The thin red vertical guide line stays exactly where it is."
spec = json.load(open(sys.argv[1])); ids = sys.argv[2:] or list(spec)
os.makedirs('build/grok-plates/sheets', exist_ok=True)
for ex in ids:
    for n, txt in spec[ex].items():
        base = '1'
        if isinstance(txt, dict):  # {"base": "f2" (= build/grok-plates/<id>/f2-0.jpg) or "1", "text": ...}
            base, txt = txt['base'], txt['text']
            if base.startswith('f'): base = f'build/grok-plates/{ex}/{base}-0.jpg'
        if os.path.exists(f'build/grok-plates/{ex}/f{n}-0.jpg'): continue
        p = PRE + txt + (LINE if ex in interp.KEEP_LINE else '') + POST
        print('===', ex, n, flush=True)
        subprocess.run([sys.executable, os.path.join(HERE, 'img_edit.py'), ex, base, n, p])
    tiles = [cv2.resize(interp.load_plate(ex, 1), (360, 540))]
    for n in ('2', '3'):
        f = f'build/grok-plates/{ex}/f{n}-0.jpg'
        tiles.append(cv2.resize(cv2.imread(f), (360, 540)) if os.path.exists(f) else np.full((540, 360, 3), 255, np.uint8))
    for k, t in enumerate(tiles): cv2.putText(t, str(k + 1), (8, 30), 0, 1, (0, 0, 200), 2)
    cv2.imwrite(f'build/grok-plates/sheets/{ex}.jpg', np.hstack(tiles))
print('ALLDONE')
