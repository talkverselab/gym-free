"""Submit version 1.0 of Gym Free for App Review."""
from asc import call
APP = '6832911286'
ver = call('GET', f'/v1/apps/{APP}/appStoreVersions?limit=1')[1]['data'][0]['id']
rs = [x for x in call('GET', f'/v1/reviewSubmissions?filter[app]={APP}&filter[platform]=IOS')[1]['data'] if x['attributes']['state'] == 'READY_FOR_REVIEW']
rid = rs[0]['id'] if rs else call('POST', '/v1/reviewSubmissions', {'data': {'type': 'reviewSubmissions', 'attributes': {'platform': 'IOS'},
      'relationships': {'app': {'data': {'type': 'apps', 'id': APP}}}}})[1]['data']['id']
def err(r):
    for e in r.get('errors', []):
        print(' -', e.get('code'), e.get('detail'))
        for p, l in (e.get('meta', {}).get('associatedErrors') or {}).items():
            for x in l: print('    ', p, x.get('code'), x.get('detail'))
if not call('GET', f'/v1/reviewSubmissions/{rid}/items')[1]['data']:
    s, r = call('POST', '/v1/reviewSubmissionItems', {'data': {'type': 'reviewSubmissionItems', 'relationships': {
        'reviewSubmission': {'data': {'type': 'reviewSubmissions', 'id': rid}}, 'appStoreVersion': {'data': {'type': 'appStoreVersions', 'id': ver}}}}})
    print('add version', s); err(r)
    if s != 201: raise SystemExit(1)
s, r = call('PATCH', f'/v1/reviewSubmissions/{rid}', {'data': {'type': 'reviewSubmissions', 'id': rid, 'attributes': {'submitted': True}}})
print('submit', s, r.get('data', {}).get('attributes')); err(r)
