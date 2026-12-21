"""Fill the App Store listing from docs/store (safe to run again). Does not submit."""
import glob, hashlib, os, re, urllib.request
from asc import call

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
APP, BUILD = '6832911286', os.environ.get('BUILD', '105')
CONTACT_FROM = '6840123062'  # same developer's app already in review: reuse its contact
md = open(f'{ROOT}/docs/store/APP_STORE_KO.md').read()
line = lambda k: re.search(rf'^- {k}.*?: (.+)$', md, re.M)[1].strip()
sect = lambda h: re.search(rf'^## {h}.*?\n([\s\S]*?)(?=^## |\Z)', md, re.M)[1].strip()


def do(what, method, path, body=None, ok=(200, 201, 204)):
    s, r = call(method, path, body)
    print(('ok  ' if s in ok else 'FAIL'), what, s, '' if s in ok else [(e.get('code'), e.get('detail')) for e in r.get('errors', [])] or r)
    return r


def patch(what, typ, i, attrs=None, rel=None):
    d = {'type': typ, 'id': i}
    if attrs: d['attributes'] = attrs
    if rel: d['relationships'] = rel
    return do(what, 'PATCH', f'/v1/{typ}/{i}', {'data': d})


one = lambda t, i: {'data': {'type': t, 'id': i}}
get = lambda p: call('GET', p)[1].get('data')
ver = get(f'/v1/apps/{APP}/appStoreVersions?limit=1')[0]['id']
info = get(f'/v1/apps/{APP}/appInfos?limit=1')[0]['id']

patch('content rights', 'apps', APP, {'contentRightsDeclaration': 'DOES_NOT_USE_THIRD_PARTY_CONTENT'})
patch('category', 'appInfos', info, rel={'primaryCategory': one('appCategories', 'HEALTH_AND_FITNESS'), 'secondaryCategory': one('appCategories', 'SPORTS')})
patch('name', 'appInfoLocalizations', get(f'/v1/appInfos/{info}/appInfoLocalizations')[0]['id'],
      {'name': line('이름'), 'subtitle': line('부제'), 'privacyPolicyUrl': line('개인정보 처리방침 URL')})
no = {k: 'NONE' for k in ('alcoholTobaccoOrDrugUseOrReferences contests gamblingSimulated gunsOrOtherWeapons medicalOrTreatmentInformation '
      'profanityOrCrudeHumor sexualContentGraphicAndNudity sexualContentOrNudity horrorOrFearThemes matureOrSuggestiveThemes '
      'violenceCartoonOrFantasy violenceRealisticProlongedGraphicOrSadistic violenceRealistic').split()}
no |= {k: False for k in ('advertising gambling lootBox messagingAndChat parentalControls ageAssurance unrestrictedWebAccess '
       'userGeneratedContent socialMedia datingAndRelationships').split()}
patch('age rating', 'ageRatingDeclarations', info, no | {'healthOrWellnessTopics': True})

loc = get(f'/v1/appStoreVersions/{ver}/appStoreVersionLocalizations')[0]['id']
patch('texts', 'appStoreVersionLocalizations', loc, {'description': sect('설명'), 'keywords': sect('키워드'),
      'promotionalText': sect('프로모션 텍스트'), 'supportUrl': line('지원 URL')})
patch('copyright', 'appStoreVersions', ver, {'copyright': line('저작권')})
b = get(f'/v1/builds?filter[app]={APP}&filter[version]={BUILD}')[0]['id']
patch('build ' + BUILD, 'appStoreVersions', ver, rel={'build': one('builds', b)})

src = call('GET', f'/v1/apps/{CONTACT_FROM}/appStoreVersions?limit=1&include=appStoreReviewDetail')[1]['included'][0]['attributes']
det = {k: src[k] for k in ('contactFirstName', 'contactLastName', 'contactPhone', 'contactEmail')} | {
    'demoAccountRequired': False, 'notes': re.sub(r'^- 데모 계정.*$', '', sect('심사 메모'), flags=re.M).strip()}
old = call('GET', f'/v1/appStoreVersions/{ver}/appStoreReviewDetail')[1].get('data')
if old: patch('review notes', 'appStoreReviewDetails', old['id'], det)
else: do('review notes', 'POST', '/v1/appStoreReviewDetails', {'data': {'type': 'appStoreReviewDetails', 'attributes': det, 'relationships': {'appStoreVersion': one('appStoreVersions', ver)}}})

pts = get(f'/v1/apps/{APP}/appPricePoints?filter[territory]=KOR&limit=200')
free = next(p['id'] for p in pts if float(p['attributes']['customerPrice']) == 0)
do('price free', 'POST', '/v1/appPriceSchedules', {'data': {'type': 'appPriceSchedules', 'relationships': {
    'app': one('apps', APP), 'baseTerritory': one('territories', 'KOR'), 'manualPrices': {'data': [{'type': 'appPrices', 'id': '${p}'}]}}},
    'included': [{'type': 'appPrices', 'id': '${p}', 'attributes': {'startDate': None}, 'relationships': {'appPricePoint': one('appPricePoints', free)}}]})
if call('GET', f'/v1/apps/{APP}/appAvailabilityV2')[0] == 404:
    terr = [t['id'] for t in get('/v1/territories?limit=200')]
    do('territories: KOR only', 'POST', '/v2/appAvailabilities', {'data': {'type': 'appAvailabilities', 'attributes': {'availableInNewTerritories': False},
        'relationships': {'app': one('apps', APP), 'territoryAvailabilities': {'data': [{'type': 'territoryAvailabilities', 'id': '${%s}' % t} for t in terr]}}},
        'included': [{'type': 'territoryAvailabilities', 'id': '${%s}' % t, 'attributes': {'available': t == 'KOR'}, 'relationships': {'territory': one('territories', t)}} for t in terr]})

sets = {x['attributes']['screenshotDisplayType']: x['id'] for x in get(f'/v1/appStoreVersionLocalizations/{loc}/appScreenshotSets')}
sid = sets.get('APP_IPHONE_65') or do('screenshot set', 'POST', '/v1/appScreenshotSets', {'data': {'type': 'appScreenshotSets',
    'attributes': {'screenshotDisplayType': 'APP_IPHONE_65'}, 'relationships': {'appStoreVersionLocalization': one('appStoreVersionLocalizations', loc)}}})['data']['id']
have = {x['attributes']['fileName'] for x in get(f'/v1/appScreenshotSets/{sid}/appScreenshots')}
for f in sorted(glob.glob(f'{ROOT}/docs/store/screens_6.5/*.png')):
    n, data = os.path.basename(f), open(f, 'rb').read()
    if n in have: continue
    r = do('reserve ' + n, 'POST', '/v1/appScreenshots', {'data': {'type': 'appScreenshots', 'attributes': {'fileName': n, 'fileSize': len(data)}, 'relationships': {'appScreenshotSet': one('appScreenshotSets', sid)}}})['data']
    for o in r['attributes']['uploadOperations']:
        urllib.request.urlopen(urllib.request.Request(o['url'], method=o['method'], data=data[o['offset']:o['offset'] + o['length']],
                               headers={h['name']: h['value'] for h in o['requestHeaders']}), timeout=120).read()
    patch('upload ' + n, 'appScreenshots', r['id'], {'uploaded': True, 'sourceFileChecksum': hashlib.md5(data).hexdigest()})
