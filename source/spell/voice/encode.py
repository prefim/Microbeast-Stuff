"""Turns ordinary speech into the TMS5100's format, by linear prediction"""
import numpy as np,ctypes as C,wave,subprocess,re,os,sys
from scipy import signal
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE+'/..')
FLITE=os.environ.get('FLITE',HERE+'/flite/bin/flite')
L=C.CDLL(HERE+'/chip.so'); L.synth.argtypes=[C.c_void_p,C.c_int,C.c_int,C.c_double,C.c_int,C.c_void_p,C.c_void_p,C.c_void_p]
from chiptables import EN,PT,KT
def synth(fr,mode=0,scale=32,kstep=1):
    a=np.array(fr,dtype=np.int32); o=np.zeros(200*len(fr)+10,np.int16); p=np.zeros(1,np.int32); w=np.zeros(1,np.int32)
    n=L.synth(a.ctypes.data,len(fr),mode,scale,kstep,o.ctypes.data,p.ctypes.data,w.ctypes.data); return o[:n].astype(float),int(p[0]),int(w[0])
L.z80syn.argtypes=[C.c_void_p,C.c_int,C.c_int,C.c_int,C.c_void_p,C.c_void_p]
def z80(fr,gain,seed=1):
    a=np.array(fr,dtype=np.int32); o=np.zeros(200*len(fr)+10,np.int8); p=np.zeros(1,np.int32); n=L.z80syn(a.ctypes.data,len(fr),gain,seed,o.ctypes.data,p.ctypes.data); return o[:n].astype(float),int(p[0])
def bestgain(fr,top=118):
    g=[g for g in range(16,257,4) if max(z80(fr,g,s)[1] for s in range(1,9))<=top]; return max(g) if g else 16
def say(t,voice='kal',stretch=1.15,phones=False,f0=None):
    f='/tmp/say_%d.wav'%os.getpid(); subprocess.check_call([FLITE,'-voice',voice,'--setf','duration_stretch=%g'%stretch]+(['--setf','int_f0_target_mean=%g'%f0] if f0 else [])+['-p' if phones else '-t',t,'-o',f],stdout=subprocess.DEVNULL)
    w=wave.open(f); y=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float); r=w.getframerate()
    if r!=8000: y=signal.resample_poly(y,8000,r)
    return y
def levinson(r,n):
    e=r[0]; a=np.zeros(n+1); a[0]=1; k=np.zeros(n)
    for i in range(1,n+1):
        g=-(r[i]+np.dot(a[1:i],r[i-1:0:-1]))/e; k[i-1]=g; b=a.copy(); a[1:i]=b[1:i]+g*b[i-1:0:-1]; a[i]=g; e*=1-g*g
    return k,e
def encode(y,floor=.02,pre=.9375,loud=1.0,pmin=41,pmax=153):
    y=y-y.mean(); pk=np.percentile(np.abs(y),99.8); y=y/pk
    s=np.flatnonzero(np.abs(y)>floor); y=y[max(0,s[0]-120):s[-1]+240]; n=len(y)//200+1; y=np.concatenate([np.zeros(200),y,np.zeros(600)])
    z=signal.lfilter([1,-pre],[1],y); lo=signal.sosfiltfilt(signal.butter(4,900,fs=8000,output='sos'),y); W=np.hamming(300); fr=[]; rms=[]
    for i in range(n):
        c=200+i*200+100; seg=z[c-150:c+150]*W; r=np.correlate(seg,seg,'full')[299:299+11]; r=r*np.exp(-.5*(2*np.pi*40/8000*np.arange(11))**2); r[0]=r[0]*1.0005+1e-9
        k,_=levinson(r,10)
        b=lo[max(0,c-160):c+160]; b=b-b.mean(); ac=np.correlate(b,b,'full')[len(b)-1:]; e0=ac[0]+1e-9; lag=np.arange(pmin-4,pmax+1); q=ac[lag]/e0*(len(b)/(len(b)-lag)); j=int(q.argmax()); 
        # the shortest lag that is nearly as good
        for t in range(len(q)):
            if q[t]>.87*q[j] and (t==0 or q[t]>=q[t-1]) and (t+1==len(q) or q[t]>=q[t+1]): j=t; break
        e=np.sqrt((y[c-100:c+100]**2).mean()); hf=np.sqrt((np.diff(y[c-100:c+100])**2).mean())/(e+1e-9)
        v=q[j]>.42 and hf<1.05; fr.append([e,int(lag[j]) if v else 0,k]); rms.append(e)
    # tidy the voicing and pitch: no single odd frames
    for i in range(1,n-1):
        a,b,c=fr[i-1][1],fr[i][1],fr[i+1][1]
        if (a>0)==(c>0)!=(b>0): fr[i][1]=(a+c)//2
        elif a and b and c: fr[i][1]=sorted((a,b,c))[1]
    P=[p for _,p,_ in fr if p]; md=np.median(P) if P else 0
    for i in range(n):
        if fr[i][1] and not .68<fr[i][1]/md<1.5: near=[fr[j][1] for j in (i-1,i+1,i-2,i+2) if 0<=j<n and fr[j][1] and .68<fr[j][1]/md<1.5]; fr[i][1]=near[0] if near else int(md)
    o=[]
    # the energy that makes each frame as loud as the original, found by trying it
    for e,p,k in fr:
        pi=0 if not p else 1+int(np.abs(np.array(PT[1:])-p).argmin()); ki=[int(np.abs(np.array(KT[j][:(32,32,16,16,16,16,16,8,8,8)[j]])/512.-k[j]).argmin()) for j in range(10)]
        if pi==0: ki=ki[:4]+[7,6,6,2,3,3]
        t,_,_=synth([[12,pi]+ki]*3); g=np.sqrt((t[200:]**2).mean())/EN[12]; tgt=e*loud*2600; want=tgt/g; ei=int(np.abs(np.log((np.array(EN[2:15])+.01)/(want+1e-9))).argmin())+2
        if tgt<22: ei=0
        o.append([ei,pi]+ki)
    while o and o[-1][0]==0: o.pop()
    while o and o[0][0]==0: o.pop(0)
    return o+[[15,0]+[0]*10]
def save(n,y,r=8000): y=np.clip(y*8,-32767,32767).astype(np.int16); w=wave.open(n,'w'); w.setparams((1,2,r,0,'','')); w.writeframes(y.tobytes()); w.close()
