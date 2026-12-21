"""App Store Connect API client. The key is read from Doppler (keys/prd) at run
time and never written anywhere.   python tools/asc/asc.py GET /v1/apps"""
import base64, json, subprocess, sys, time, urllib.error, urllib.request

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.asymmetric.utils import decode_dss_signature

HOST = 'https://api.appstoreconnect.apple.com'
BUNDLE = 'com.gymfree.gymfree'
_tok = (0, '')


def _secret(name):
    return subprocess.run(
        ['doppler', 'secrets', 'get', name, '-p', 'keys', '-c', 'prd', '--plain', '--no-check-version'],
        capture_output=True, text=True, check=True).stdout.strip()


def _token():
    global _tok
    if _tok[0] > time.time() + 60:
        return _tok[1]
    b = lambda x: base64.urlsafe_b64encode(x).rstrip(b'=')
    exp = int(time.time()) + 1000
    head = {'alg': 'ES256', 'kid': _secret('ASC_API_KEY_ID'), 'typ': 'JWT'}
    body = {'iss': _secret('ASC_API_ISSUER_ID'), 'iat': int(time.time()), 'exp': exp, 'aud': 'appstoreconnect-v1'}
    msg = b(json.dumps(head).encode()) + b'.' + b(json.dumps(body).encode())
    key = serialization.load_pem_private_key(base64.b64decode(_secret('ASC_API_P8_B64')), None)
    r, s = decode_dss_signature(key.sign(msg, ec.ECDSA(hashes.SHA256())))
    _tok = (exp, (msg + b'.' + b(r.to_bytes(32, 'big') + s.to_bytes(32, 'big'))).decode())
    return _tok[1]


def call(method, path, body=None):
    req = urllib.request.Request(
        path if path.startswith('http') else HOST + path, method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={'Authorization': 'Bearer ' + _token(), 'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            t = r.read()
            return r.status, json.loads(t) if t else {}
    except urllib.error.HTTPError as e:
        t = e.read()
        try:
            return e.code, json.loads(t)
        except ValueError:
            return e.code, {'raw': t[:300].decode(errors='replace')}


if __name__ == '__main__':
    st, d = call(sys.argv[1], sys.argv[2], json.loads(sys.argv[3]) if len(sys.argv) > 3 else None)
    print(st)
    print(json.dumps(d, ensure_ascii=False, indent=1)[:6000])
