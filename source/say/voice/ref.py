# The reference SAY: what the Z80 program must do, number for number
import numpy as np,ctypes as C,json,pickle
from voice import PH,N,VOWELS,LEV,L
from lts import load,align,train,predict,fix
L.saysyn.argtypes=[C.c_void_p,C.c_int,C.c_int,C.c_void_p,C.c_void_p,C.c_void_p]
M=pickle.load(open('voice.pkl','rb')); DU=json.load(open('dur.json')); IX={p:i for i,p in enumerate(PH)}; SCALE=[.82,1.]; MAPAH=['ah']
ei=None
def setup(scale=.6,power=1.):
    global ei,ST; q=M['E']/np.percentile(M['E'],99)
    e=q**power*np.percentile(M['E'],99)*scale; e=np.minimum(e,120*128/M['lim']); ei=np.abs(np.log(LEV[1:])[None]-np.log(e+1e-3)[:,None]).argmin(1)+1; ei[(e<1.3)|~M['act']]=0
    ST=1.1
setup()
def dur(p,s,fin):
    a,b,c,d=DU.get('ax' if p=='ah' and 'ah' not in DU else p,[70]*4); x=(c or a) if s else (a or c)
    if p=='ah': x=95 if s else 70
    if fin and p in VOWELS: x=x*1.3
    return int(round(x*ST))
def frames(ph,f0):
    """ph: [(sound,ms)], starting and ending with pau. f0(i,u) = pitch period"""
    o=[]; r=12; I=[IX[MAPAH[0] if p=='ah' else p] for p,_ in ph]
    for i in range(len(ph)):
        for h in(0,1):
            if (i==0 and h==0) or (i==len(ph)-1 and h==1): continue
            a,b=(I[i-1],I[i]) if h==0 else (I[i],I[i+1]); hd=ph[i][1]//2
            while r<hd:
                n=(a*N+b)*4+(2 if h==0 else 0)+(1 if r>=hd//2 else 0); e=int(LEV[ei[n]]); v=M['i1'][n]<M['nv']
                o.append([e,f0(i,h) if v else 0]+([int(x) for x in M['C1'][M['i1'][n]]]+[int(x) for x in M['C2'][M['i2'][n]]] if e else [0]*10)); r+=25
            r-=hd
    return o
def syn(fr,seed=1):
    a=np.array(fr,np.int32); o=np.zeros(200*len(fr)+10,np.int8); p=C.c_int(); w=C.c_int(); n=L.saysyn(a.ctypes.data,len(fr),seed,o.ctypes.data,C.byref(p),C.byref(w)); return o[:n].astype(float),p.value,w.value
def word(ph,pause=100):
    P=[('pau',pause)]+[(p.rstrip('1'),dur(p.rstrip('1'),p[-1]=='1',False)) for p in ph]+[('pau',pause)]
    return P
def sayword(ph): return syn(frames(word(ph),lambda i,h:82))
