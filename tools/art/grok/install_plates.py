"""Copy reviewed Grok plate edits into art/plates: build/grok-plates/<id>/f<N>-0.jpg -> art/plates/<id>/frame-N.jpg (720x1080).

Usage: install_plates.py <id>[:N,N] ...   (default: every f<N>-0.jpg of that id). Then run thumbs.py <ids>."""
import glob, os, re, sys
from PIL import Image
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
for arg in sys.argv[1:]:
    ex, _, ns = arg.partition(':')
    files = sorted(glob.glob(os.path.join(REPO, 'build', 'grok-plates', ex, 'f*-0.jpg')))
    for f in files:
        n = re.search(r'f(\d+)-0\.jpg$', f).group(1)
        if ns and n not in ns.split(','): continue
        Image.open(f).convert('RGB').resize((720, 1080), Image.LANCZOS).save(
            os.path.join(REPO, 'art', 'plates', ex, f'frame-{n}.jpg'), quality=92)
        print(ex, 'frame', n)
