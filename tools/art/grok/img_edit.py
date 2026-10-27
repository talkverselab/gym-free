"""Grok Imagine image edit: upload one plate + an edit prompt -> candidate images.

Usage: img_edit.py <id> <base plate N | image path> <target N> "<prompt>"
Saves build/grok-plates/<id>/f<target>-<k>.jpg (every image Grok returns) + .json."""
import sys, time, json, os
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.path.insert(0, os.path.dirname(HERE))
from cdp import C, click, upload, download
import ai_animate as a
ex, base, tgt, prompt = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
src = base if os.path.exists(base) else a.plate_path(ex, int(base))
out = os.path.join('build', 'grok-plates', ex); os.makedirs(out, exist_ok=True)
c = C(); c.call('Page.navigate', url='https://grok.com/imagine'); time.sleep(10); c = C()  # fresh session: input from the navigating one is ignored (2026-10-27)
click(c, "[...document.querySelectorAll('button')].find(e=>e.getAttribute('aria-label')=='이미지')"); time.sleep(1.5)
click(c, "[...document.querySelectorAll('button')].find(e=>e.getAttribute('aria-label')=='종횡비')"); time.sleep(1.5)
click(c, "[...document.querySelectorAll('[role=menuitemradio],[role=menuitem],[role=option],[role=radio]')].find(e=>e.innerText.startsWith('2:3'))"); time.sleep(1)
time.sleep(3); c = C(); upload(c, [os.path.abspath(src)]); time.sleep(5)
c.ev("(()=>{const e=[...document.querySelectorAll('[contenteditable=true]')].find(x=>x.offsetParent);e.focus();return 1})()")
c.call('Input.insertText', text=prompt); time.sleep(1)
for _ in range(20):  # 2026-10-27: Enter no longer submits; clicks are ignored until the upload settles
    time.sleep(5); c.ev("document.querySelector('button[type=submit]').click()"); time.sleep(5)
    if '/post/' in c.ev('location.href'): break
time.sleep(10); post = c.ev('location.href'); print(post)
JS = ("JSON.stringify([...document.querySelectorAll('img')].filter(i=>(i.currentSrc||i.src).includes('/generated/')&&i.naturalWidth>=500)"
      ".map(i=>[i.currentSrc||i.src,i.naturalWidth,i.naturalHeight]))")
prev = None
for i in range(30):
    imgs = json.loads(c.ev(JS))
    if imgs and imgs == prev: break
    prev = imgs; time.sleep(8)
print(len(imgs or []), 'images')
for k, (u, w, h) in enumerate(imgs or []):
    p = os.path.join(out, f'f{tgt}-{k}.jpg'); print(p, w, h, download(c, u, p))
json.dump({'post': post, 'base': base, 'prompt': prompt, 'images': imgs}, open(os.path.join(out, f'f{tgt}.json'), 'w'), indent=1)
