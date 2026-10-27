"""Grok Imagine: plate 1 + one-rep prompt -> build/ai-anim/<id>/full.grok.mp4.

Drives a dedicated Chrome on CDP port 9223 (profile ~/chrome-grok-gymfree, signed in to grok.com)
so other sessions' Chrome (9222) is untouched. Usage: full_clip.py <id> ["<rep text>"] (default: reps.json)."""
import sys,time,json,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE); sys.path.insert(0,os.path.dirname(HERE))
from cdp import C,click,upload,download
import ai_animate as a, motions
ex = sys.argv[1]
rep = sys.argv[2] if len(sys.argv) > 2 else json.load(open(os.path.join(HERE,'reps.json')))[ex]
m=motions.MOTIONS[ex]
line=', a thin red vertical guide line that stays fixed' if ex in a.interp.KEEP_LINE else ''
p=(a.STYLE.replace('{line}',line)+f"The red shading stays on exactly the same muscle groups in every frame: {m['muscles']}. "
   "The attached image is the exact first frame. "+rep+" The clip ends in exactly the same pose and framing as the first frame, so it can loop. "+a.STILL)
plate=a.plate_path(ex,1)
c=C(); c.call('Page.navigate',url='https://grok.com/imagine'); time.sleep(12); c=C()  # fresh session: input from the navigating one is ignored (2026-10-27)
click(c,"[...document.querySelectorAll('button')].find(e=>e.getAttribute('aria-label')=='종횡비')"); time.sleep(1.5)
click(c,"[...document.querySelectorAll('[role=menuitemradio],[role=menuitem],[role=option],[role=radio]')].find(e=>e.innerText.startsWith('2:3'))"); time.sleep(1)
upload(c,[os.path.abspath(plate)]); time.sleep(5)
c.ev("(()=>{const e=[...document.querySelectorAll('[contenteditable=true]')].find(x=>x.offsetParent);e.focus();return 1})()")
c.call('Input.insertText',text=p); time.sleep(1)
for _ in range(20):  # 2026-10-27: Enter no longer submits; clicks are ignored until the upload settles
    time.sleep(3); c.ev("document.querySelector('button[type=submit]').click()"); time.sleep(5)
    if '/post/' in c.ev('location.href'): break
time.sleep(8); post=c.ev('location.href'); print(post)
for i in range(40):
    vs=[x for x in json.loads(c.ev("JSON.stringify([...document.querySelectorAll('video')].map(v=>[v.currentSrc||v.src,v.duration||0]))")) if x[0] and x[1]>0]
    if vs: break
    time.sleep(10)
else: sys.exit('no video')
out=f'build/ai-anim/{ex}/full.grok.mp4'
print(download(c,vs[0][0],out), vs[0][1])
json.dump({'url':vs[0][0],'post':post,'prompt':p,'backend':'grok','model':'grok-imagine 720p 6s, start frame only'},open(out+'.json','w'),indent=1)
