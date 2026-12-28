"""Makes the classical tunes for JUKEBOX from the public domain scores in scores/. Run from this folder: python3 classics.py"""
import sys,math,bisect
from fractions import Fraction as F
sys.path.insert(0,'../../ripper'); from convert import convert
import lily
HZ=lambda p:440*2**((p-69)/12)
def flat(q):                                   # the same speed all the way: q = seconds for a quarter note
    return lambda p:float(p)*4*q
def plan(points):                              # points: (bar, beat, seconds a quarter note from here on)
    P=[(bar-1+beat/4.,q) for bar,beat,q in points]; T=[0.]
    for (a,q),(b,_) in zip(P,P[1:]): T.append(T[-1]+(b-a)*4*q)
    def f(p):
        k=max(0,bisect.bisect_right([x for x,_ in P],float(p)+1e-9)-1); return T[k]+(float(p)-P[k][0])*4*P[k][1]
    return f
def five(notes,V=5):
    """share the notes out between the voices. notes: [start,end,pitch] in seconds. If there are too many,
    the first to go are notes doubled an octave away, then the ones in the middle"""
    voice=[None]*V; out=[]; q=sorted(notes,key=lambda n:(round(n[0],3),-n[2]))
    i=0
    while i<len(q):
        t=q[i][0]; new=[]
        while i<len(q) and q[i][0]-t<.004: new.append(q[i]); i+=1
        held=[n for n in voice if n and n[1]>t+.004]; seen={}
        for n in new: seen.setdefault(n[2],n); seen[n[2]][1]=max(seen[n[2]][1],n[1])
        new=list(seen.values()); al=[n for n in held if n[2] not in seen]+new
        while len(al)>V:
            al.sort(key=lambda n:n[2]); mid=al[1:-1]
            dup=[n for n in mid if any(m is not n and (m[2]-n[2])%12==0 for m in al)]
            pick=min(dup or mid,key=lambda n:(n in new,abs(n[2]-(al[0][2]+al[-1][2])/2))); al.remove(pick); pick[1]=min(pick[1],t) if pick in held else pick[1]
        for k,n in enumerate(voice):
            if n and (n[1]<=t+.004 or n[2] in seen or not any(n is m for m in al)): n[1]=min(n[1],t); 
        for n in new:
            if not any(n is m for m in al): continue
            free=[k for k in range(V) if voice[k] is None or voice[k][1]<=t+.004]
            same=[k for k in free if voice[k] and voice[k][2]==n[2]]
            k=same[0] if same else min(free,key=lambda k:voice[k][1]+voice[k][3] if voice[k] else -1)
            voice[k]=n; n.append(0) if len(n)<4 else None; out.append((k,n))
    return out
LEV=(118,100,84,70,58,48,40,33,27,22,17,13)
def level(style,t,held,pitch):
    """how wide the pulses are, t seconds into a note, held = its length. 0 is silent"""
    if style=='organ': return 0 if t>=held-.022 else 80
    tau=1.5 if pitch<72 else 1.1               # a plucked string, dying away
    v=LEV[0]*math.exp(-t/tau) if t<held else LEV[0]*math.exp(-held/tau)*math.exp(-(t-held)/.16)
    if t>=held and v<LEV[-1]*.8: return 0
    return min(LEV,key=lambda q:abs(q-v))
def tune(score,out,led,title,speed,style='string',up=12,cut=None,ring=0,extra=None,step=.05):
    ns,l,_=lily.read('scores/'+score); N=[]
    for a,d,p,grace in ns:
        if cut and a>=cut: continue
        e=min(a+d,cut) if cut else a+d; s,f=speed(a),speed(e)
        if grace: f=s+.09
        N.append([s,max(f,s+.05)+(ring if not grace else 0),p+up])
    if extra: N=extra(N)
    N=[n for n in N if n[1]>n[0]]; V=five(N); end=max(n[1] for _,n in V)+.4
    # frames start where a note starts or stops, and often enough in between for notes to die away smoothly
    on=sorted({round(n[0],3) for _,n in V}); mark=set(on); 
    if style=='organ': mark|={round(n[1]-.022,3) for _,n in V}
    else: mark|={round(n[1],3) for _,n in V}
    m=[]; ons=set(on)
    for t in sorted(mark):
        if m and t-m[-1]<.014:
            if t in ons and m[-1] not in ons: m[-1]=t
            continue
        m.append(t)
    m.append(end); T=[]
    for a,b in zip(m,m[1:]): k=max(1,math.ceil((b-a)/step-.05)); T+=[a+(b-a)*j/k for j in range(k)]
    T.append(end); by=[sorted((n for k,n in V if k==v),key=lambda n:n[0]) for v in range(5)]; at=[-1]*5; fr=[]; last=[1.]*5
    for a,b in zip(T,T[1:]):
        w=[]
        for v in range(5):
            while at[v]+1<len(by[v]) and by[v][at[v]+1][0]<=a+.007: at[v]+=1
            n=by[v][at[v]] if at[v]>=0 else None; q=level(style,max(0,a-n[0]),n[1]-n[0],n[2]) if n else 0
            if q: last[v]=24000/HZ(n[2])
            w+=[last[v],q]
        fr.append((a*3.5e6,b*3.5e6,32*round((b-a)*1000),tuple(w),()))
    b=convert(fr,dict(led=led,title=title,g=1,shift=(1,)*5,exact=True,asm='../out/%s-BT.ASM'%out),24000.); open('../out/%s.BT'%out,'wb').write(b)
    print(f"{out:9}{len(b):6} bytes {end:6.1f} s  {len(ns)} notes, {len(V)} played"); return V
def toccata(N):
    """the ornaments on the first notes, and the two spread chords"""
    o=[]
    for n in N:
        s,e,p=n; first=[t for t in (speedT(0),speedT(F(1,2)),speedT(1)) if abs(t-s)<.01]
        if first and e-s>.4: o+=[[s,s+.09,p],[s+.09,s+.18,p-2],[s+.18,e,p]]; continue
        o.append(n)
    for bar,beat in((2,3),(10,3)):
        t=speedT(bar-1+beat/4.); c=sorted((n for n in o if abs(n[0]-t)<.01),key=lambda n:n[2]); 
        for k,n in enumerate(c): n[0]+=k*.17
    return o
speedT=plan([(1,0,2.6),(1,.5,2.),(1,.625,1.7),(1,1,1.8),(1,1.25,1.),(1,2,2.4),(1,2.5,2.),(1,2.625,1.9),(1,3,1.8),(1,3.25,1.2),
 (2,0,2.6),(2,.5,2.),(2,.625,1.7),(2,1,1.8),(2,1.25,.6),(2,2,1.),(2,3,1.5),(3,1,1.9),(3,2,.5),(4,0,.56),(5,1.5,3.),(5,1.75,.4),(6,0,.56),(7,1.5,3.),(7,1.75,.4),(8,0,.56),
 (10,2,1.),(10,3,1.5),(11,1,1.1),(11,2,1.),(11,3,1.5),(12,0,1.6),(12,1,.7),(12,1.75,.8),(16,0,.85),(18,0,1.),(18,1,.9),(21,0,1.1),(22,0,1.1),(22,2,.56),(27,2,1.7),(28,0,1.3),(29,2,1.6),(30,0,1.9),(31,0,1.)])
def waltz(points):                             # the same for the Blue Danube: (bar, beat, seconds a quarter note), three beats to a bar after one to start
    return plan([(1,0 if b==0 else 1+(b-1)*3+q,t) for b,q,t in points])
B=33                                           # bars in the theme, with the start of the next one
danube=waltz([(0,0,.62),(1,0,.56),(1,1,.5),(1,2,.44),(2,0,.4),(4,2,.44),(5,0,.4),(5,2,.37),(6,0,.34),(26,2,.36),(27,1,.42),(28,0,.4),(29,0,.34),(B,0,.38),(B+1,0,.42),
 (B+1,2,.4),(B+2,0,.36),(B+3,0,.32),(B+27,2,.36),(B+28,1,.46),(B+29,0,.4),(B+30,0,.31),(B+34,0,.31),(B+36,0,.34),(B+37,0,.4),(B+40,0,.4)])
elise=plan([(1,0,.78),(46.4,0,.78),(46.7,0,1.1),(47,0,1.3),(99,0,1.)])
PIECES=[
 lambda:tune('fur_Elise.ly','ELISE','FUR ELISE - BEETHOVEN','FUR ELISE by Ludwig van Beethoven, 1810',elise,ring=.12),
 lambda:tune('ToccataFugue.ly','TOCCATA','TOCCATA - J S BACH','TOCCATA IN D MINOR by J S Bach',speedT,style='organ',cut=F(59,2),extra=toccata),
 lambda:tune('entertainer.ly','RAGTIME','THE ENTERTAINER - JOPLIN','THE ENTERTAINER by Scott Joplin, 1902',flat(.72)),
 lambda:tune('prelude1.ly','PRELUDE','PRELUDE IN C - J S BACH','PRELUDE IN C by J S Bach, 1722',plan([(1,0,.84),(33,0,.92),(34,0,1.05),(35,0,1.1)]),ring=.2),
 lambda:tune('blue_danube.ly','DANUBE','BLUE DANUBE - J STRAUSS','THE BLUE DANUBE by Johann Strauss, 1867',danube,ring=.06)]
if __name__=='__main__':
    for p in PIECES: p()
