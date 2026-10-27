"""Contact sheet: plate <pair>, 8 frames of the clip, plate <pair+1>. Usage: clip_sheet.py <id> <pair> <mp4> <out.jpg>"""
import sys, os, cv2, numpy as np
sys.path.insert(0,os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); import interpolate as interp
ex, pair, mp4, out = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
W=240
def fitw(f): h=round(f.shape[0]*W/f.shape[1]); return cv2.resize(f,(W,h))
a=fitw(interp.load_plate(ex,pair)); b=fitw(interp.load_plate(ex,pair+1))
cap=cv2.VideoCapture(mp4); fr=[]
while True:
    ok,f=cap.read()
    if not ok: break
    fr.append(f)
idx=np.linspace(0,len(fr)-1,8).round().astype(int)
H=a.shape[0]
def fit(f):
    f=fitw(f)
    return cv2.resize(f,(W,H)) if abs(f.shape[0]-H)>2 else f[:H] if f.shape[0]>=H else cv2.copyMakeBorder(f,0,H-f.shape[0],0,0,cv2.BORDER_REPLICATE)
tiles=[a]+[fit(fr[i]) for i in idx]+[b]
labels=['plate %d'%pair]+['%.1fs'%(i/24) for i in idx]+['plate %d'%(pair+1)]
for t,l in zip(tiles,labels): cv2.putText(t,l,(6,22),cv2.FONT_HERSHEY_SIMPLEX,0.6,(0,0,200),2)
row1=np.hstack(tiles[:5]); row2=np.hstack(tiles[5:])
cv2.imwrite(out,np.vstack([row1,row2]))
print(len(fr),'frames')
