"""Makes the moving pictures in ../images by running each program on the emulated machine.
  python film.py            all of them
  python film.py ROADHOG    just one
Needs Pillow and ffmpeg"""
from cpm import *; from term import *
import random,subprocess
from functools import lru_cache
class Film:
    def __init__(s,b,t,ms=100,ledonly=False): s.b,s.t,s.ms,s.lo,s.f=b,t,ms,ledonly,[]
    def take(s):
        s.t.feed(s.b.out()); l=leds(*s.b.segs())
        if s.lo: s.f.append(l); return
        a=s.t.img(); o=Image.new('RGB',(720,a.height+64)); o.paste(a,(0,0)); o.paste(l,(0,a.height+4)); s.f.append(o)
    def roll(s,secs,every=None):
        for i in range(int(secs*1000/s.ms)):
            if every: every(i)
            s.b.run(s.ms); s.take()
    def save(s,n):
        p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','%dx%d'%s.f[0].size,'-r',str(1000/s.ms),'-i','-','-vf','split[a][b];[a]palettegen=max_colors=128:stats_mode=full[p];[b][p]paletteuse=dither=none:diff_mode=rectangle',H+'/../images/%s.gif'%n],stdin=subprocess.PIPE)
        for f in s.f: p.stdin.write(f.tobytes())
        p.stdin.close(); assert p.wait()==0; print(n,len(s.f),'frames',os.path.getsize(H+'/../images/%s.gif'%n)//1024,'K',flush=True)
def go(names,cmd,fast=True,ms=100,ledonly=False,wait=0):
    b=load(names,fast); t=Term(); b.send(cmd+"\r")
    if wait: b.run(wait)
    return b,Film(b,t,ms,ledonly)
def bigbeast():
    b,f=go(['BAUD','BIGBEAST'],'BIGBEAST',ms=100,wait=2500); f.take(); f.f=[]
    for sc in range(6):
        f.roll(2.6)
        if sc==5: break
        b.send(' ')
        for k in range(26): b.run(100); f.t.feed(b.out())      # leave out the drawing
    f.save('bigbeast')
def void80():
    b,f=go(['BAUD','VOID80'],'VOID80',ms=125,wait=2500); v=Vars(b,'VOID80'); f.roll(3.5); b.send(' '); b.run(3000); f.take(); f.roll(1.2); b.send(' '); b.run(5500); f.take()
    f.roll(1.5)
    # bring a pirate in ahead and give the demo pilot a steady aim
    v.poke('A_DEAD',0,1); v.poke('A_ENE',14,1)
    def fight(i):
        if i<34:
            z=1900-i*30
            for n,x in (('OX',int(150-i*4)&65535 if i<30 else 0),('OY',int(60-i*2)&65535 if i<30 else 0),('OZ',z)): v.poke('A_'+n,x,1)
            v.poke('A_DEAD',200,2); v.poke('A_OZ',9000,0)
        if i>14 and i%3==0: b.send(' ')
    f.roll(7,fight); f.save('void80')
def deep80():
    b,f=go(['BAUD','DEEP80'],'DEEP80',ms=130,wait=2500); f.t.feed(b.out()); b.send(' '); b.run(1500); f.take()
    MV={(-1,0):'h',(1,0):'l',(0,-1):'k',(0,1):'j',(-1,-1):'y',(1,-1):'u',(-1,1):'b',(1,1):'n'}; seen={}
    def step(i):
        # walk to the nearest thing worth having, or else the nearest edge of the unknown
        g=f.t.g; me=[(x,y) for y in range(1,23) for x in range(80) if g[y][x][0]=='@']
        if not me: b.send(' '); return
        me=me[0]; seen[me]=seen.get(me,0)+1; way={me:None}; q=[me]; goal=None; far=None
        ok=lambda x,y:0<=x<80 and 1<=y<23 and g[y][x][0] not in ' █▀▄' and g[y][x][2] in (0,16)
        while q:
            c=q.pop(0); ch=g[c[1]][c[0]][0]
            if c!=me and (ch in '!?$/)[>*' or ch.isalpha()) and not seen.get(c): goal=c; break
            if far is None and c!=me and not seen.get(c) and any(0<=c[0]+dx<80 and 1<=c[1]+dy<23 and g[c[1]+dy][c[0]+dx][0]==' ' and g[c[1]+dy][c[0]+dx][2] in (0,16) for dx,dy in MV): far=c
            for d in MV:
                n=(c[0]+d[0],c[1]+d[1])
                if d[0] and d[1] and '+' in (ch,g[n[1]][n[0]][0] if 0<=n[0]<80 and n[1]<24 else ' '): continue
                if n not in way and ok(*n): way[n]=c; q.append(n)
        goal=goal or far
        if g[me[1]][me[0]][0]=='@' and step.stairs==me: b.send('>'); step.stairs=None; return
        if not goal: b.send(random.choice('hjkl')); return
        if g[goal[1]][goal[0]][0]=='>': step.stairs=goal
        while way[goal]!=me: goal=way[goal]
        b.send(MV[(goal[0]-me[0],goal[1]-me[1])])
    step.stairs=None; f.roll(24,step); f.save('deep80')
def drop80():
    b,f=go(['BAUD','DROP80'],'DROP80',ms=100,wait=3000); f.roll(1.5); b.send(' '); b.run(900); f.take()
    L0,T0=30,2       # the well's first column and row on the screen
    W,D=10,19
    cells=lambda:{(x,y) for y in range(D) for x in range(W) if f.t.g[T0+y][L0+2*x][0]=='['}
    settled=set()
    def shape(): return cells()-settled
    def drop(board,p):
        k=0
        while all(y+k+1<D and (x,y+k+1) not in board for x,y in p): k+=1
        return {(x,y+k) for x,y in p}
    def cost(bd):
        full=[y for y in range(D) if all((x,y) in bd for x in range(W))]; bd={(x,y+sum(r>y for r in full)) for x,y in bd if y not in full}
        h=[max([D-y for xx,y in bd if xx==x] or [0]) for x in range(W)]; holes=sum((x,y) not in bd for x in range(W) for y in range(D-h[x],D))
        return .51*sum(h)-7.6*len(full)*.1+3.6*holes*.4+.18*sum(abs(p-q) for p,q in zip(h,h[1:])),bd
    for piece in range(26):
        for k in range(12):
            if len(shape())==4: break
            f.roll(.1)
        best=None
        for r in range(4):
            p=shape()
            if len(p)!=4: break
            for dx in range(-9,10):
                q={(x+dx,y) for x,y in p}
                if all(0<=x<W for x,_ in q) and not q&settled:
                    c,bd=cost(settled|drop(settled,q))
                    if best is None or c<best[0]-1e-9: best=(c,r,dx,bd)
            if r<3: b.send('W'); f.roll(.1)
        if not best: break
        for k in range((best[1]+1)%4): b.send('W'); f.roll(.1)
        b.send(('A' if best[2]<0 else 'D')*abs(best[2])); f.roll(.1); b.send(' '); f.roll(.3)
        for k in range(8):
            settled=best[3]
            if len(shape())==4: break
            f.roll(.1)
    f.save('drop80')
def beastie():
    b,f=go(['BEASTIE'],'BEASTIE',fast=False,ms=100,wait=1500)
    for k in range(4): f.roll(2.5); b.send(' ')
    f.save('beastie')
def spellbeast():
    b,f=go(['SPELL'],'SPELL',fast=False,ms=100,wait=2500); v=Vars(b,'SPELL'); f.t.feed(b.out())
    def ready():
        """until it is waiting for a key, which it shows by counting very fast"""
        for i in range(200):
            f.roll(.1); a=set()
            for k in range(7): b.run(.4); a.add(v.byte('RSEED'))
            if len(a)>5 and v.byte('WARM')==26: return
    while v.byte('WARM')<26: b.run(500); f.t.feed(b.out())
    f.roll(1); b.send('1'); ready(); b.send('C'); ready(); f.roll(.4)
    def word():
        o='';k=0
        while v.byte('WTXT',k): o+=chr(v.byte('WTXT',k)); k+=1
        return o
    for c in word(): b.send(c); f.roll(.5)
    b.send('\r'); ready(); f.roll(.3)
    b.send('\x1b'); f.roll(.6); b.send('3'); ready(); b.send('A'); ready()
    w=word()
    for c in (w[0],'X',w[2],w[1],w[3:] or w[0]):
        b.send(c[0]); f.roll(.8)
    f.roll(2.5); f.save('spellbeast')
def jukebox():
    b,f=go(['JUKEBOX','BIGBEAST-BT','DANUBE-BT','ELISE-BT','PRELUDE-BT','RAGTIME-BT','TOCCATA-BT'],'JUKEBOX',fast=False,ms=100,wait=3500); f.t.feed(b.out()); b.send('\x1b[B'); f.roll(1); f.f[-1].save(H+'/../images/jukebox.png')
def clock():
    b,f=go(['CLOCK'],'CLOCK',fast=False,wait=9000); f.t.feed(b.out()); b.send('s1742'); b.run(9000); b.send('a0730'); b.run(9000); f.roll(2.5); f.f[-1].save(H+'/../images/clock.png')
def say():
    b,f=go(['SAY'],'SAY',fast=False,wait=9000); f.t.feed(b.out())
    for l in("Hello, I am your MicroBeast.\r","/r\r","Resistance is useless!\r","/n\r","It is 2026 and I can talk"):
        for c in l: b.send(c); b.run(60)
        b.run(12000 if l[-1]=='\r' else 1500)
    f.take(); f.f[-1].save(H+'/../images/say.png')
def copybeast():
    b,f=go(['COPY'],'COPY',fast=False,ms=80,wait=2500); v=Vars(b,'COPY'); f.roll(1); b.send(' ')
    for n in range(1,6):
        for i in range(400):
            f.roll(.08)
            if 'Your turn' in ''.join(c[0] for c in f.t.g[16]): break
        f.roll(.3)
        f.t.g[16]=[(' ',7,0)]*80
        for i in range(n): b.send('1234'[v.byte('SEQ',i)]); f.roll(.45)
    f.save('copybeast')
def piano():
    b,f=go(['PIANO'],'PIANO',fast=False,wait=3000); b.send('1'); b.run(32600)
    for n in range(12*15):
        b.run(1000/15); g,_=b.segs(); B=b.bright(); im=Image.new('RGB',(720,60),(16,5,5)); d=ImageDraw.Draw(im)
        for i in range(24):
            for k,(p,q) in enumerate(SEG):
                on=g[i]>>k&1; v=int(40+215*(B[i][k]/255)**.5) if on else 0; o=4+i*30
                d.line((o+p[0]*2.5,10+p[1]*2.5,o+q[0]*2.5,10+q[1]*2.5),fill=(v,v//5,v//8) if on else (30,9,9),width=3)
        f.f.append(im)
    f.ms=1000/15; f.save('piano')
def chess():
    b,f=go(['CHESS'],'CHESS',fast=False,ms=250,wait=9000); v=Vars(b,'CHESS'); f.t.feed(b.out())
    for i in range(4): b.send('l'); b.run(2200); f.t.feed(b.out())
    f.take(); b.send('0')
    while v.byte('HN')<24:
        n=v.byte('HN')
        while v.byte('HN')==n: b.run(50)
        b.run(700); f.t.feed(b.out()); f.roll(.75)
    f.save('chess')
def roadhog():
    b,f=go(['ROADHOG'],'ROADHOG',fast=False,ms=60,ledonly=True,wait=1500); v=Vars(b,'ROADHOG')
    st=lambda:{v.y[s]:s for s in('SPLAY','SBANG','SOVER','SGRID','STITLE')}.get(v.word('STATE'))
    def press(k): L.b_key(*K[k],1); b.run(55); f.take(); L.b_key(*K[k],0); b.run(45)
    f.roll(4); press('UP'); f.roll(3)
    def plan(rd,lane):
        @lru_cache(None)
        def g(c,l,cool):
            if rd[c]&(1<<l): return (-99,0)
            if c>=22: return (0,0)
            best=(-999,0)
            for d in ((0,-1,1) if cool==0 else (0,)):
                m=l+d
                if 0<=m<3 and not rd[c]&(1<<m):
                    x=g(c+1,m,1 if d else 0)[0]+(3 if rd[c+1]>>3&(1<<m) else 0)-abs(d)*.1+1
                    if x>best[0]: best=(x,d)
            return best
        return g(1,lane,0)
    t0=L.b_ms(); over=0
    while L.b_ms()-t0<60000 and over<45:
        s=st()
        if s=='SPLAY' and L.b_ms()-t0<13000:
            rd=tuple(v.byte('RD',i) for i in range(25))+(0,)*3; _,d=plan(rd,v.byte('LANE'))
            if d: press('UP' if d<0 else 'DOWN'); continue
        if s=='SOVER': over+=1
        b.run(60); f.take()
    f.save('roadhog')
A=dict(PIANO=piano,CHESS=chess,SAY=say,CLOCK=clock,COPY=copybeast,ROADHOG=roadhog,SPELL=spellbeast,BEASTIE=beastie,JUKEBOX=jukebox,DROP80=drop80,DEEP80=deep80,BIGBEAST=bigbeast,VOID80=void80)
if __name__=="__main__":
    for n in (sys.argv[1:] or A): A[n]()
