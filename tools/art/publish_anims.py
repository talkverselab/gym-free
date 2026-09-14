#!/usr/bin/env python3
"""Upload the baked exercise animations to the public releases repo.

The app no longer bundles ``anim.webp``; it downloads each exercise's loop the
first time the big illustration is shown (``lib/services/anim_pack.dart``) and
caches it. This tool pushes every ``art/anim/<id>/anim.webp`` to the ``latest``
release of ``talkverselab/gym-free-releases`` as ``anim-<id>.webp`` plus an
``anim-manifest.json``::

    {"rev": 3, "files": {"squat": {"size": 641012, "sha1": "..."}, ...}}

``rev`` goes up by one on every publish; the app clears its cache when the
manifest's rev is newer than the one it downloaded with. Files whose sha1
already matches the previous manifest are skipped (``--force`` re-uploads).

Usage
-----
    python tools/art/publish_anims.py            # upload what changed
    python tools/art/publish_anims.py --force    # upload everything
    python tools/art/publish_anims.py --dry-run  # list what would change
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
import tempfile

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
ANIM = os.path.join(REPO, 'art', 'anim')
RELEASES = 'talkverselab/gym-free-releases'
MANIFEST = 'anim-manifest.json'


def sha1(path: str) -> str:
    h = hashlib.sha1()
    with open(path, 'rb') as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def gh(*args: str, check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(['gh', *args], capture_output=True, text=True, check=check)


def previous_manifest() -> dict:
    r = gh('release', 'download', 'latest', '-R', RELEASES, '-p', MANIFEST, '-O', '-', check=False)
    if r.returncode != 0 or not r.stdout.strip():
        return {'rev': 0, 'files': {}}
    try:
        return json.loads(r.stdout)
    except json.JSONDecodeError:
        return {'rev': 0, 'files': {}}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--force', action='store_true')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    local = {}
    for ex in sorted(os.listdir(ANIM)):
        p = os.path.join(ANIM, ex, 'anim.webp')
        if os.path.isfile(p):
            local[ex] = {'size': os.path.getsize(p), 'sha1': sha1(p)}
    prev = previous_manifest()
    changed = [ex for ex, meta in local.items()
               if args.force or prev['files'].get(ex, {}).get('sha1') != meta['sha1']]
    total = sum(local[ex]['size'] for ex in changed)
    print(f'{len(local)} animations, {len(changed)} to upload ({total / 1024 / 1024:.1f} MB), '
          f'previous rev {prev["rev"]}')
    if args.dry_run:
        for ex in changed:
            print('  ' + ex)
        return 0
    if not changed and prev['files'].keys() == local.keys():
        print('nothing changed')
        return 0

    with tempfile.TemporaryDirectory() as tmp:
        files = []
        for ex in changed:
            dst = os.path.join(tmp, f'anim-{ex}.webp')
            with open(os.path.join(ANIM, ex, 'anim.webp'), 'rb') as src, open(dst, 'wb') as out:
                out.write(src.read())
            files.append(dst)
        manifest = {'rev': prev['rev'] + 1, 'files': local}
        mpath = os.path.join(tmp, MANIFEST)
        with open(mpath, 'w', encoding='utf-8') as fh:
            json.dump(manifest, fh, indent=1)
        files.append(mpath)
        # gh handles many assets in one call; upload in slices to keep each call short
        for k in range(0, len(files), 20):
            r = gh('release', 'upload', 'latest', *files[k:k + 20], '--clobber', '-R', RELEASES, check=False)
            if r.returncode != 0:
                print(r.stderr, file=sys.stderr)
                return 1
            print(f'  uploaded {min(k + 20, len(files))}/{len(files)}', flush=True)
    print(f'published rev {manifest["rev"]}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
