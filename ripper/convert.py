"""Turns a recorded tune into a .BT file for JUKEBOX: a list of what changes in each frame, with repeats folded up"""
import os,sys,collections
from statistics import mean,median
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE+'/../tools',HERE+'/../source/jukebox']
from asm80 import assemble; from head import header
CK=3.5e6; PT=330.; OV=1200.      # Spectrum clock. MicroBeast clocks for one turn of the sound loop, and between frames
def loop_speed(fr):
    """turns of the game's sound loop a second, counting the time between ticks, so that the pitch is right"""
    q=[(b[1]-a[1],b[2]) for a,b in zip(fr,fr[1:]) if not b[4]]; return sum(n for t,n in q)/sum(t for t,n in q)*CK
def convert(fr,s,rate=None):
    V=len(fr[0][3])//2; rate=rate or s.get('rate') or loop_speed(fr); G=[]
    for i,f in enumerate(fr):
        if f[4] or not G or len(G[-1])>=s['g'] or i%s['g']==0: G.append([])
        G[-1].append(i)
    steps={}; drums={}; frames=[]; last=[None]*5; ln=None
    avg=(fr[-1][1]-fr[0][0])/CK*8e6/len(G); eff=PT*avg/(avg-OV)
    # one length for each kind of frame: how many ticks, and which drum
    def kind(g): f=fr[g[0]]; return (len(g),len(f[4]),round((f[4][-1]-f[4][0])/1000) if f[4] else 0,sum(fr[i][2] for i in g)//32)
    acc=collections.defaultdict(list); pre=collections.defaultdict(list)
    for g in G:
        k=kind(g); a=fr[g[0]-1][1] if g[0] else fr[0][0]; acc[k].append((fr[g[-1]][1]-a)/CK*8e6)
        if fr[g[0]][4]: pre[k[1:3]].append(fr[g[0]][4][0]-a)
    acc={k:mean(v) for k,v in acc.items()}; pre={k:median(v) for k,v in pre.items()}; loopf=None
    for g in G:
        if s.get('loop')==g[0]: loopf=len(frames); last=[None]*5; ln=None
        by=[0]; fl=0; f0=fr[g[0]]
        for v in range(V):
            per=fr[g[-1] if len(g)<3 else g[len(g)//2]][3][2*v]; on=mean(fr[i][3][2*v+1] for i in g)
            f=rate/per if per else 0; st=min(32767,round(f*s['shift'][v]*65536*eff/8e6))
            duty=0 if on==0 else round(on) if s.get('exact') else s['duty'][v] if 'duty' in s else max(2,min(s.get('cap',64),round(s.get('wide',5.3)*256*(on*s.get('pt',14)+s.get('po',11))/3.5e6*f)))
            k=steps.setdefault(st,len(steps))
            if last[v] is None or last[v][0]!=k: by+=[duty|128,k]; fl|=1<<v; last[v]=[k,duty]
            elif last[v][1]!=duty: by+=[duty]; fl|=1<<v; last[v][1]=duty
        dt=0.; db=[]
        if f0[4]:
            seq=[pre[kind(g)[1:3]]]+[q-p for p,q in zip(f0[4],f0[4][1:])]; o=[len(seq)]
            for x in seq:
                x=x*8/3.5; u=round((x-67)/14)
                if u<=255: u=max(1,u); o.append(u); dt+=67+14*u
                else: w=round((x-110)/24); o+=[0,w&255,w>>8]; dt+=110+24*w
            o=tuple(o)
            for q in drums:                       # drums that differ only a little are the same drum
                if len(q)==len(o) and max(abs(a-b) for a,b in zip(q,o))<=3: o=q; break
            db=[drums.setdefault(o,len(drums))]; fl|=64; dt+=150
        L=max(2,min(255,round((acc[kind(g)]-dt-OV)/PT/8)))
        if L!=ln: by.append(L); fl|=32; ln=L
        by+=db; by[0]=fl; frames.append(bytes(by))
    if 'loop' not in s and not s.get('through'):      # a short rest before it starts again
        for k in range(45): frames.append(bytes([(1<<V)-1]+[0]*V) if k==0 else b'\0')
    out=[]; lit=[]; idx=collections.defaultdict(list); i=0; size=0; N=len(frames); W=3; loopo=0
    while i<N:                                    # point back at frames that have been written already
        if i==loopf: loopo=size
        best=(0,0,0); key=tuple(frames[i:i+W])
        for j in idx.get(key,())[-400:]:
            l=0; b=0
            while i+l<N and not(l and i+l==loopf) and l<254 and j+l<len(lit) and lit[j+l][0]==frames[i+l] and (l==0 or lit[j+l][1]==lit[j+l-1][1]+len(lit[j+l-1][0])): b+=len(frames[i+l]); l+=1
            if b>best[0]: best=(b,l,j)
        if best[0]>5: out.append((lit[best[2]][1],best[1])); size+=4; i+=best[1]; continue
        lit.append((frames[i],size)); out.append(frames[i]); size+=len(frames[i]); i+=1
        if len(lit)>=W: idx[tuple(x[0] for x in lit[-W:])].append(len(lit)-W)
    dbs=lambda v,n=20:"".join("\tDB\t"+",".join(str(int(x)) for x in v[i:i+n])+"\n" for i in range(0,len(v),n))
    src=open(HERE+'/player.src').read().replace('@NAME@',s['title'].upper()).replace('@HEAD@',header(s['led'],s['title'])).replace('@LOOP@','DATA+%d'%loopo).replace('@STEPS@',"".join("\tDW\t%d\n"%k for k in steps))
    src=src.replace('@DRUMS@',"".join("\tDW\tDR%dX\n"%i for i in range(len(drums)))+"".join("DR%dX:"%i+dbs(k) for k,i in drums.items()))
    _,y=assemble(src.replace('@DATA@','')); base=y['DATA']; d=bytearray()
    for x in out: d+=x if isinstance(x,bytes) else bytes([128,(base+x[0])&255,(base+x[0])>>8,x[1]])
    d.append(255); src=src.replace('@DATA@',dbs(d)); b,_=assemble(src); b=b[0xF00:]
    if 'asm' in s: open(s['asm'],'w',newline='').write(src.replace('\n','\r\n'))
    assert len(steps)<=256 and len(drums)<128 and 0x1000+len(b)<0xB000,"too big"
    return b
