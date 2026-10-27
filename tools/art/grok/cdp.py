import json, sys, time, urllib.request, websocket, base64
PORT=9223
def tab():
    return [x for x in json.load(urllib.request.urlopen(f'http://127.0.0.1:{PORT}/json/list')) if x['type']=='page'][0]
class C:
    def __init__(s): s.ws=websocket.create_connection(tab()['webSocketDebuggerUrl'],suppress_origin=True,timeout=120); s.i=0
    def call(s,m,**p):
        s.i+=1; s.ws.send(json.dumps({'id':s.i,'method':m,'params':p}))
        while True:
            r=json.loads(s.ws.recv())
            if r.get('id')==s.i: return r.get('result',r)
    def ev(s,js): return s.call('Runtime.evaluate',expression=js,returnByValue=True,awaitPromise=True).get('result',{}).get('value')
    def shot(s,path): open(path,'wb').write(base64.b64decode(s.call('Page.captureScreenshot')['data']))
def click(c, js):
    r=c.ev("(()=>{const e=%s;if(!e)return null;e.scrollIntoView({block:'center'});const b=e.getBoundingClientRect();return [b.x+b.width/2,b.y+b.height/2]})()"%js)
    if not r: return False
    for t in ('mouseMoved','mousePressed','mouseReleased'): c.call('Input.dispatchMouseEvent',type=t,x=r[0],y=r[1],button='left',clickCount=1)
    return True
def upload(c, paths):
    doc=c.call('DOM.getDocument',depth=-1)
    nid=c.call('DOM.querySelector',nodeId=doc['root']['nodeId'],selector='input[type=file]')['nodeId']
    c.call('DOM.setFileInputFiles',nodeId=nid,files=paths)
def download(c, url, path):
    b64=c.ev("""(async()=>{const r=await fetch(%s,{credentials:'include'});const b=new Uint8Array(await r.arrayBuffer());let s='';for(let i=0;i<b.length;i+=32768)s+=String.fromCharCode(...b.subarray(i,i+32768));return btoa(s)})()"""%json.dumps(url))
    open(path,'wb').write(base64.b64decode(b64)); return os.path.getsize(path)
import os
