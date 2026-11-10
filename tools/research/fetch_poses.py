#!/usr/bin/env python3
"""Pull the joint recordings a user sent from Profile (R2 poses/<user_id>/) and the
sessions the app saved (reps per set = the count to compare against) into build/poses/.

  python3 tools/research/fetch_poses.py            # development account (credentials from auth_service.dart)
  python3 tools/research/cycle_count.py --sessions build/poses/sessions.json build/poses
"""
import json, os, re, subprocess, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
API = 'https://gymfree-api.talkverse-lab.workers.dev'
OUT = os.path.join(ROOT, 'build', 'poses')


def call(method, path, token=None, body=None):
    req = urllib.request.Request(API + path, method=method,
                                 data=json.dumps(body).encode() if body else None,
                                 headers={'content-type': 'application/json', 'user-agent': 'gymfree-research',
                                          **({'authorization': f'Bearer {token}'} if token else {})})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)


def main():
    src = open(os.path.join(ROOT, 'lib', 'services', 'auth_service.dart')).read()
    login = call('POST', '/auth/login', body={
        'login': re.search(r"_devEmail = '([^']*)'", src).group(1),
        'password': re.search(r"_devPassword = '([^']*)'", src).group(1)})
    token, uid = login['token'], login['user_id']
    try:
        names = call('GET', '/me/poses', token)['names']
        sessions = call('GET', '/me/all', token)['sessions']
    finally:
        call('POST', '/me/logout', token)
    os.makedirs(OUT, exist_ok=True)
    json.dump(sessions, open(os.path.join(OUT, 'sessions.json'), 'w'), ensure_ascii=False)
    got = 0
    for n in names:
        dst = os.path.join(OUT, n)
        if os.path.exists(dst):
            continue
        r = subprocess.run(['npx', 'wrangler', 'r2', 'object', 'get', f'gymfree-files/poses/{uid}/{n}',
                            '--remote', '--file', dst], cwd=os.path.join(ROOT, 'cloudflare'),
                           capture_output=True, text=True)
        got += r.returncode == 0
    print(f'recordings on server {len(names)}, newly fetched {got}, sessions {len(sessions)} -> {OUT}')


if __name__ == '__main__':
    main()
