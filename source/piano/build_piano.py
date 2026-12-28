"""builds PIANO, which plays the Blue Danube. Run from this folder.
ripper/rip.py uses this too, to make a version with the tunes from Jet Set Willy out of your own tape"""
import sys,os,math
H=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[H+'/../classics',H+'/../../tools',H+'/../../ripper']
from asm80 import assemble; HZ=lambda p:440*2**((p-69)/12)
CHUNK=(96*289+217)/8e6; CLK=96/CHUNK           # seconds between LED messages, and turns of the sound loop a second
BLACK={1,3,6,8,10}; W=[p for p in range(128) if p%12 not in BLACK]
class Board:
    """24 white keys, chosen to hold as many of the notes as possible. Notes outside it are shown an octave in"""
    def __init__(s,pitches):
        best=max(range(len(W)-24),key=lambda i:(sum(W[i]<=p<=W[i+23]+1 for p in pitches),-abs(W[i]+W[i+23]-min(pitches)-max(pitches)))); s.w=W[best:best+24]; s.out=sum(s.key(p)[1] for p in pitches)
    def key(s,p):
        q=p
        while q<s.w[0]: q+=12
        while q>s.w[-1]+(1 if (s.w[-1]+1)%12 in BLACK else 0): q-=12
        c=s.w.index(q) if q in s.w else s.w.index(q-1); return (4*c+(0 if q in s.w else 2)),q!=p
    def shape(s): return [int((p+1)%12 in BLACK) for p in s.w]
def emit(frames,board):
    """frames: (seconds, ((frequency, loudness) for each voice), key messages)"""
    out=[]; last=[None]*2; queue=[]; owed=0.
    for t,v,k in frames:
        queue+=k; owed+=t/CHUNK; n=max(1,round(owed)); owed-=n
        while n>0:
            m=min(n,250); n-=m; b=[]; fl=0
            for i,(f,l) in enumerate(v):
                s=round(f*65536/CLK); assert 0<=l<128 and s<32768
                if last[i] is None or last[i][0]!=s: b+=[l|128,s&255,s>>8]; fl|=1<<i
                elif last[i][1]!=l: b+=[l]; fl|=1<<i
                last[i]=(s,l)
            q=min(len(queue),m,15); b+=queue[:q]; queue=queue[q:]; out+=[m,fl|q<<4]+b
    assert not queue; return board.shape(),out+[255]
def lights(notes,end):
    """when each key goes down and up. notes: start, end, pitch. A key played again lets go for a moment first"""
    ev=[]; by={}
    for s,e,p in sorted(notes):
        l=by.setdefault(p,[])
        if l and s-l[-1][0]<.02: l[-1][1]=max(e,l[-1][1])          # two notes sharing a key
        else: l.append([s,e])
    for p,l in by.items():
        for i,(s,e) in enumerate(l):
            if i+1<len(l): e=min(e,l[i+1][0]-.045)
            ev+=[(s,1,p),(max(e,s+.05),0,p)]
    return sorted(ev,key=lambda x:(x[0],x[1]))
def staff(score,keep,speed,up=12):
    """the notes of one hand"""
    import re,lily; t=open(H+'/../classics/scores/'+score,encoding='utf-8').read(); n=re.sub(r'\\new Staff = "(?!%s)\w+" \{[^}]*\}'%keep,'',t); assert n!=t
    return [(speed(a),speed(a+d),p+up) for a,d,p,g in lily.read(None,n)[0]]
def loud(score,speed,arp=.028):
    """two notes at once: the melody, and the rest taking turns so quickly that they sound together"""
    R_=staff(score,'up',speed); L_=[(s,s+(e-s)*.8,p) for s,e,p in staff(score,'down',speed)]; N=[(s,e-.014,p) for s,e,p in R_]+L_; end=max(e for _,e,_ in N)+.9
    cut=sorted({round(x,3) for n in N for x in n[:2]}|{end}); T=[]
    for x in cut:
        if not T or x-T[-1]>=.0035*1.5: T.append(x)
    B=Board([p for _,_,p in N]); Lt=lights([(s,e-.02,B.key(p)[0]) for s,e,p in N],end); i=0; fr=[]; last=[440.,440.]
    for a,b_ in zip(T,T[1:]):
        act=[n for n in N if n[0]<=a+.004 and n[1]>a+.004]; mel=[n for n in act if n in R_ or any(abs(n[0]-q[0])<1e-9 and n[2]==q[2] for q in R_)]
        top=max(mel or act,key=lambda n:n[2]) if act else None; rest=sorted((n for n in act if n is not top),key=lambda n:n[2]); k=max(1,round((b_-a)/arp)) if len(rest)>1 or b_-a>.08 else 1; d=(b_-a)/k
        for q in range(k):
            t=a+d*q; w=[]
            if rest: n=rest[(int(round(a/arp))+q)%len(rest)]; last[0]=HZ(n[2]); w.append((last[0],int(max(60,110*math.exp(-(t-n[0])/1.2)))))
            else: w.append((last[0],0))
            if top: last[1]=HZ(top[2]); w.append((last[1],int(max(76,127*math.exp(-(t-top[0])/2.)))))
            else: w.append((last[1],0))
            ks=[]
            while i<len(Lt) and Lt[i][0]<=t+.007: ks.append(Lt[i][2]+Lt[i][1]); i+=1
            fr.append((d,tuple(w),ks))
    return fr,B
def ingame(code,frame=.077,tone=.045):
    """the tune in the game: 64 notes, each played on two game frames. The Spectrum had time for only 9 thousandths of a second
    of sound in each; here they last longer. The pitch is the one with all your lives: it goes out of tune as you lose them"""
    o=list(code[0x65F:0x65F+64]); hz=lambda e:3.5e6/(2*(40*e+6)); P=[12*math.log2(hz(e)/440)+69 for e in o]
    best=min((sum(abs((p-t/100)-round(p-t/100)) for p in P),t) for t in range(-50,51))[1]/100; pit=[round(p-best) for p in P]; B=Board(pit); fr=[]
    for e,p in zip(o,pit):
        for _ in(0,1): k=B.key(p)[0]; fr+=[(tone,((hz(e),127),)*2,[k+1]),(frame-tone,((hz(e),0),)*2,[k])]
    return fr,B
def jetset(code):
    """the title tune as the Spectrum plays it: one voice, each note for 25600 turns of a 40 clock loop, dropping an octave half way"""
    a=0x5FB; o=[]
    while code[a]!=255: o.append(code[a]); a+=1
    # 40 clocks a turn, and 6 more each time the speaker moves
    hz=lambda e:3.5e6/(2*(40*e+6)); half=12800*40/3.5e6
    P=[12*math.log2(hz(e)/440)+69 for e in o]; best=min((sum(abs((p-t/100)-round(p-t/100)) for p in P),t) for t in range(-50,51))[1]/100
    pit=[round(p-best) for p in P]
    B=Board(pit+[p-12 for p in pit]); fr=[]
    for e,p in zip(o,pit):
        a,b=B.key(p)[0],B.key(p-12)[0]; prev=fr[-1][3] if fr else None
        for f,k in((hz(e),a),(hz(e)/2,b)): fr.append((half,((f,127),)*2,([prev] if prev is not None and prev!=k else [])+[k+1],k)); prev=k
    fr.append((1.2,((440.,0),)*2,[prev],prev)); return [x[:3] for x in fr],B
def build(tunes,led):
    """tunes: (name in the listing, title on the screen, frames, keyboard). led: up to 24 characters"""
    db=lambda v,n=24:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n)); D=T=""
    for i,(n,t,fr,B) in enumerate(tunes): k,d=emit(fr,B); D+="K%s:"%n+db(k)+"%s:\tDW\tK%s\n"%(n,n)+db(d); T+="\tDB\t27,'[%d;9H%d  %s'\n"%(6+2*i,i+1,t)
    s=open(H+'/piano.src').read()
    for k,v in dict(IO=open(H+'/../common/BEASTIO.INC').read(),TUNES=",".join(t[0] for t in tunes),COUNT=str(len(tunes)),LED=led.center(24),NAMES=T,DATA=D).items(): assert s.count('@%s@'%k)==1,k; s=s.replace('@%s@'%k,v)
    b,y=assemble(s); assert 0x100+len(b)<0x7000,"too long"; return b,s
def willy(code):
    """the program with both Jet Set Willy tunes. code: the game, which loads at 8000H"""
    return build([('JETSET','Jet Set Willy title tune - from Beethoven\'\'s Moonlight Sonata',*jetset(code)),('INGAME','Jet Set Willy in-game tune - If I Were a Rich Man',*ingame(code))],'1 JSW TITLE  2 RICHMAN')
if __name__=='__main__':
    os.chdir(H+'/../classics'); import classics; os.chdir(H)
    b,s=build([('DANUBE','The Blue Danube - Johann Strauss, 1867',*loud('blue_danube.ly',classics.danube))],'1 BLUE DANUBE   Q QUIT')
    open('../out/PIANO.COM','wb').write(b); open('../out/PIANO.ASM','w',newline='').write(s.replace('\n','\r\n')); print('PIANO',len(b))
