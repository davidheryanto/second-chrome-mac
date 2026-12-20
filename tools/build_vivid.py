# Build a Chrome Beta icon: Apple tile + lighting copied from Claude's native icon, new fill colour, bright Chrome logo.
# Usage: python3 build_vivid.py claude-native-light.png chrome-native-light.png out.png 295edc   (or two colours: 3d8bfd-8b5cf6 for a gradient)
import sys, numpy as np
from PIL import Image
claude, chrome, out, hexc = sys.argv[1:5]
C=np.asarray(Image.open(claude).convert('RGBA')).astype(np.float32)
G=np.asarray(Image.open(chrome).convert('RGBA')).astype(np.float32)
yy,xx=np.mgrid[0:1024,0:1024]; r=np.hypot(xx-511.5,yy-511.5)
base=np.array([218,112,77],np.float32)
p=C[...,:3]
w=np.clip((p[...,2]/base[2]-p[...,0]/base[0])/(255/base[2]-255/base[0]),0,1)
k=(p[...,0]-255*w)/(base[0]*np.maximum(1-w,1e-3))
# even vertical gradient everywhere, Claude's real edge lighting only in a band along the tile edge
from scipy import ndimage as nd
side=((xx>112)&(xx<170))|((xx>854)&(xx<912))
rows=np.arange(200,825); km=np.array([np.median(k[y][side[y]]) for y in rows]); cf=np.polyfit(rows,km,1)
krow=np.polyval(cf,np.arange(1024))[:,None]*np.ones((1,1024))
dist=nd.distance_transform_edt(C[...,3]>128)
bw=np.clip((22-dist)/8,0,1)            # 1 at the edge, fading to 0 by 22 px in
k=krow*(1-bw)+k*bw; w=w*bw
cols=[np.array([int(h[i:i+2],16) for i in (0,2,4)],np.float32) for h in hexc.split('-')]
if len(cols)==1: fill=cols[0][None,None,:]
else:
    tt=np.clip(((xx-100)+(yy-100))/(2*823.0),0,1)[...,None]   # top-left -> bottom-right
    fill=cols[0]*(1-tt)+cols[1]*tt
tile=fill*k[...,None]*(1-w[...,None])+255*w[...,None]
logo=np.clip(330.2-r,0,1)[...,None]
rgb=tile*(1-logo)+G[...,:3]*logo
Image.fromarray(np.concatenate([np.clip(rgb,0,255),C[...,3:]],-1).astype(np.uint8)).save(out)
