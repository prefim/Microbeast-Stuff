"""Cuts Flite's kal voice into every pair of sounds, four frames each: two before the join and two after"""
import numpy as np,subprocess,wave,ctypes as C,os,json
from scipy import signal
L=C.CDLL(os.path.dirname(os.path.abspath(__file__))+'/chip.so')
PH='pau aa ae ah ao aw ax ay eh er ey ih iy ow oy uh uw b ch d dh f g hh jh k l m n ng p r s sh t th v w y z zh'.split(); N=len(PH)
VOWELS=set(PH[1:17]); UNV=set('ch f hh k p s sh t th pau'.split()); SON=VOWELS|set('l m n ng r w y'.split())
have={l.split('"')[1] for l in open('../../spell/voice/flite/lang/cmu_us_kal/cmu_us_kal_diphone.c') if '"' in l}
def wav(f): w=wave.open(f); return np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)
def gain(k,per):
    a=np.array(k,float); r=C.c_double(); p=C.c_double(); L.gain(a.ctypes.data_as(C.c_void_p),int(per),C.byref(r),C.byref(p)); return r.value,p.value
def levinson(r,n):
    e=r[0]; a=np.zeros(n+1); a[0]=1; k=np.zeros(n)
    for i in range(1,n+1):
        g=-(r[i]+np.dot(a[1:i],r[i-1:0:-1]))/e; k[i-1]=g; b=a.copy(); a[1:i]=b[1:i]+g*b[i-1:0:-1]; a[i]=g; e*=1-g*g
    return k
WIN=240
def analyse(y,z,lo,c,ph,win=WIN):
    c=int(c); h=win//2; seg=z[c-h:c+h]*np.hamming(win); r=np.correlate(seg,seg,'full')[win-1:win+10]; r=r*np.exp(-.5*(2*np.pi*40/8000*np.arange(11))**2); r[0]=r[0]*1.0005+1e-3
    k=levinson(r,10); rms=np.sqrt((y[c-90:c+90]**2).mean())
    b=lo[c-160:c+160]; b=b-b.mean(); ac=np.correlate(b,b,'full')[319:]; lag=np.arange(50,140); q=ac[lag]/(ac[0]+1e-9)*(320/(320-lag)); hf=np.sqrt((np.diff(y[c-100:c+100])**2).mean())/(rms+1e-9)
    v=True if ph in SON else False if ph in UNV else q.max()>.45 and hf<.95
    return v,k,rms
def dump(strings,name):
    os.makedirs('w_'+name,exist_ok=True); open(name+'.lst','w').write("\n".join(strings)); o=subprocess.run(['./dump','phones',name+'.lst','w_'+name],stdout=subprocess.PIPE).stdout.decode(); R=[]
    for i,u in enumerate(o.split('U ')[1:]): R.append((wav('w_%s/%05d.wav'%(name,i)),[(l.split()[1],float(l.split()[2])) for l in u.split('\n') if l[:2]=='S ']))
    return R
def cut():
    pairs=[(a,b) for a in PH for b in PH]; S=[]; 
    for a,b in pairs:
        # sounds that are never followed by this one: borrow a neighbour that is
        if a+'-'+b in have: S.append(f'pau {a} {b} pau' if a!='pau' and b!='pau' else 'pau pau' if a==b else f'pau {b} aa pau' if a=='pau' else f'pau aa {a} pau')
        elif b=='ng' and f'{a}-n' in have: S.append(f'pau {a} n pau' if a!='pau' else 'pau n aa pau')
        else: S.append(f'pau {a} ax {b} pau' if b!='pau' else f'pau {a} ax pau')
    R=dump(S,'dip'); lp=signal.butter(4,900,fs=8000,output='sos'); out={}
    for (a,b),s,(y,g) in zip(pairs,S,R):
        y=np.concatenate([np.zeros(400),y-y.mean(),np.zeros(400)]); z=signal.lfilter([1,-.9375],[1],y); lo=signal.sosfiltfilt(lp,y); e=[0]+[x[1]*8000+400 for x in g]; n=[x[0] for x in g]
        if a==b=='pau': out[a,b]=[(False,np.zeros(10),0.)]*4; continue
        if a!='pau' and b!='pau': i,j=1,(3 if 'ax' in s.split()[2:3] and a+'-'+b not in have and b!='ng' else 2)
        elif a=='pau': i,j=0,1
        else: i=len(g)-2; j=i+1
        o=[]
        ca,cb=e[i+1],(e[j] if j!=i+1 else e[i+1]); ma=max((e[i]+e[i+1])/2,ca-700); mb=min((e[j]+e[j+1])/2,cb+700)
        for fr,ph,t0,t1 in((.25,a,ma,ca),(.75,a,ma,ca),(.25,b,cb,mb),(.75,b,cb,mb)): o.append(analyse(y,z,lo,t0+(t1-t0)*fr,ph,160 if ph in('b','d','g','p','t','k') else WIN))
        out[a,b]=o
    return pairs,out
LEV=np.array([0,2,3,4,5,7,9,12,16,21,28,37,49,65,87,118])
def kmeans(X,w,k,it=40,seed=1):
    rng=np.random.default_rng(seed); C_=X[rng.choice(len(X),k,replace=False,p=w/w.sum())].copy()
    for _ in range(it):
        d=((X[:,None]-C_[None])**2).sum(2) if len(X)*k<4e6 else np.stack([((X-c)**2).sum(1) for c in C_],1); a=d.argmin(1); m=d.min(1)*w
        for j in range(k):
            s=a==j
            if s.any(): C_[j]=np.average(X[s],axis=0,weights=w[s])
            else: q=m.argmax(); C_[j]=X[q]; m[q]=0
    return C_,a
def make(loud=1.,nv=176):
    pairs,D=cut(); F=[(p,i,*x) for p in pairs for i,x in enumerate(D[p])]; per=84
    V=np.array([f[2] for f in F]); K=np.array([f[3] for f in F]); R=np.array([f[4] for f in F]); K=np.clip(K,-.99,.99); A=np.arcsin(K); w=(R/np.percentile(R,95)).clip(.02,1)**.6*np.array([1. if '-'.join(f[0]) in have else .05 for f in F])
    act=R>30; print('frames',len(F),'silent',(~act).sum(),'voiced',V.sum())
    C1=np.zeros((256,4)); i1=np.zeros(len(F),int); C2=np.zeros((256,6)); i2=np.zeros(len(F),int); m2=160
    for v,a,b,c,d in((True,0,nv,0,m2),(False,nv,256,m2,256)):
        s=act&(V==v); q,ix=kmeans(A[s][:,:4]*[1,1,.8,.8],w[s],b-a); C1[a:b]=q/[1,1,.8,.8]; i1[s]=ix+a; q,ix=kmeans(A[s][:,4:],w[s],d-c); C2[c:d]=q; i2[s]=ix+c
    k8=lambda x:np.clip(np.round(np.sin(x)*128),-126,126).astype(int); C1,C2=k8(C1),k8(C2); E=np.zeros(len(F)); G={}
    for n in np.flatnonzero(act):
        key=(i1[n],i2[n]); 
        if key not in G: G[key]=gain(np.concatenate([C1[key[0]],C2[key[1]]])/128,per if V[n] else 0)
        r,pk=G[key]; E[n]=R[n]/r; E[n]=min(E[n]*loud,.9*127/pk/ (1) if 0 else 1e9)
    lim=np.array([G[i1[n],i2[n]][1] if act[n] else 1. for n in range(len(F))])   # biggest value in the filter with loudness 1
    return dict(F=F,V=V,i1=i1,i2=i2,C1=C1,C2=C2,E=E,lim=lim,act=act,nv=nv,R=R)
if __name__=="__main__":
    import pickle; m=make(); pickle.dump(m,open('voice.pkl','wb')); q=m['E']*m['lim']; print(np.percentile(q[m['act']],[5,50,90,95,99,100]),np.percentile(m['E'][m['act']],[5,50,90,99,100]))
