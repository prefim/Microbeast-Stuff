"""Makes ../voice.txt: Flite says every word in ../words.py, and it is squeezed into the TMS5100's own format.
Needs Linux with git, gcc and make, and Python with numpy and scipy. First run:  sh setup.sh"""
from encode import *; from words import LETTERS,PHRASES,LEVELS
VOC=" ".join(LEVELS).split()
def bits(fr):
    b=[]
    def put(v,n): b.extend((v>>i)&1 for i in range(n-1,-1,-1))
    for i,f in enumerate(fr):
        put(f[0],4)
        if f[0] in(0,15): continue
        same=i and fr[i-1][0] not in(0,15) and fr[i-1][2:]==f[2:] and (fr[i-1][1]>0)==(f[1]>0); put(int(bool(same)),1); put(f[1],5)
        if same: continue
        for j,n in enumerate((5,5,4,4,4,4,4,3,3,3)[:10 if f[1] else 4]): put(f[2+j],n)
    b+= [0]*(-len(b)%8); return bytes(sum(b[i+k]<<k for k in range(8)) for i in range(0,len(b),8))
def make(items,out):
    """items: name, words (or sounds, if they start with a /), and how much to stretch them. Writes the file that the programs are built from"""
    r=[]
    for n,t,st in items: f=[[0]*12]*int(t[1:])+[[15]+[0]*11] if t[:1]=='~' else encode(say('pau '+t[1:]+' pau',phones=True,stretch=st) if t[0]=='/' else say(t,stretch=st)); r.append((n,min(160,bestgain(f)) if t[:1]!='~' else 16,len(f),bits(f).hex()))
    open(out,'w').write("# name, loudness gain, frames, then the speech in the TMS5100's format\n"+"".join("%s %d %d %s\n"%x for x in r))
    print(out,len(r),"sounds,",sum(len(x[3])//2+2 for x in r),"bytes,",sum(x[2] for x in r)/40,"seconds"); return r
def allsounds():
    o=[]
    for l,p in LETTERS.items():
        want=24 if l=='W' else 16; best=None      # about 0.4 seconds each
        for st in (1.0,1.2,1.4,1.6,1.8,2.0,2.2,2.5,2.8,3.2,3.6):
            f=encode(say('pau '+p+' pau',phones=True,stretch=st)); d=abs(len(f)-want)
            if best is None or d<best[0]: best=(d,f,st)
        o.append((l,best[1]))
    for n,t in PHRASES: o.append((n,encode(say(t,stretch=1.15))))
    for w in VOC: o.append((w,encode(say(w.lower(),stretch=1.25))))
    return o
if __name__=="__main__":
    S=allsounds(); out=[]
    for n,f in S: g=min(160,bestgain(f)); out.append((n,g,len(f),bits(f).hex(),f))
    open(HERE+'/../voice.txt','w').write("# name, loudness gain, frames, then the speech in the TMS5100's format\n"+"".join("%s %d %d %s\n"%x[:4] for x in out))
    print(len(out),"sounds,",sum(len(x[3])//2+2 for x in out),"bytes,",sum(x[2] for x in out)/40,"seconds. The letters may use up to 486 frames, and use",sum(x[2] for x in out[:26]))
