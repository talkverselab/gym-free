"""Write build/grok-plates/sheets/motions.txt for the gate reviewer: muscles, KEEP_LINE, pairs, and the
request behind each plate on the sheet (latest spec that asked for it wins).

Usage: gate_notes.py <spec.json> [older_spec.json ...] -- <ids...>"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.dirname(HERE))
import interpolate as interp
from motions import MOTIONS
k = sys.argv.index('--'); specs = [json.load(open(p)) for p in sys.argv[1:k]]; ids = sys.argv[k + 1:]
out = []
for ex in ids:
    m = MOTIONS[ex]
    out.append(f'{ex}  keep_red_vertical_line={ex in interp.KEEP_LINE}')
    out.append(f'  muscles: {m["muscles"]}')
    for i, p in enumerate(m['pairs']): out.append(f'  pair {i + 1}->{i + 2}: {p}')
    for n in ('2', '3'):
        req = next((s[ex][n] for s in specs if n in s.get(ex, {})), None)
        if isinstance(req, dict): req = f'(edited from plate {req["base"][1:] if req["base"].startswith("f") else req["base"]}) {req["text"]}'
        out.append(f'  requested plate {n}: {req or "(original plate)"}')
open('build/grok-plates/sheets/motions.txt', 'w').write('\n'.join(out) + '\n')
print(len(ids), 'ids')
