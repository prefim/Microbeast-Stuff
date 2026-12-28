import re,codecs
from PIL import Image,ImageDraw,ImageFont
BASE=[(0,0,0),(187,0,0),(0,187,0),(187,187,0),(0,0,187),(187,0,187),(0,187,187),(187,187,187),(85,85,85),(255,85,85),(85,255,85),(255,255,85),(85,85,255),(255,85,255),(85,255,255),(255,255,255)]
LV=[0,95,135,175,215,255]; X=BASE+[(LV[r],LV[g],LV[b]) for r in range(6) for g in range(6) for b in range(6)]+[(8+10*i,)*3 for i in range(24)]
F=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",15)
class Term:
    def __init__(s): s.pal=list(X); s.g=[[(' ',7,0)]*80 for _ in range(24)]; s.x=s.y=0; s.fg,s.bg,s.bo,s.rv=7,0,0,0; s.d=codecs.getincrementaldecoder('utf8')('replace'); s.b=''; s.last=' '; s.unk={}; s.mx=[1,24]
    def put(s,c):
        if s.x>79: s.x=0; s.lf()
        f,b=(s.fg+8 if s.bo and s.fg<8 else s.fg),s.bg
        if s.rv:f,b=b,f
        s.g[s.y][s.x]=(c,f,b); s.x+=1; s.last=c
    def lf(s):
        if s.y==23: s.g.pop(0); s.g.append([(' ',7,s.bg)]*80)
        else: s.y+=1
    def feed(s,by):
        s.b+=s.d.decode(by); i=0; b=s.b; n=len(b)
        while i<n:
            c=b[i]
            if c=='\x1b':
                m=re.compile(r'\x1b(?:\[([?0-9;]*)([@-~])|\]P([0-9a-fA-F]{7})|\](R)|([()].)|([=>78cDEM]))').match(b,i)
                if not m:
                    if n-i<30: break
                    s.unk[b[i:i+6]]=1; i+=1; continue
                i=m.end()
                if m[3]: s.pal[int(m[3][0],16)]=tuple(int(m[3][k:k+2],16) for k in(1,3,5))
                elif m[4]: s.pal[:16]=BASE
                elif m[2]: s.csi(m[1],m[2])
                continue
            i+=1
            if c=='\r': s.x=0
            elif c=='\n': s.lf()
            elif c=='\b': s.x=max(0,s.x-1)
            elif c>=' ': s.put(c)
        s.b=b[i:]
    def csi(s,p,f):
        if p.startswith('?'): return
        a=[int(v) if v else 0 for v in p.split(';')]; n=max(1,a[0]); e=(' ',7,s.bg); r=s.g[s.y]
        if f in'Hf': s.y=min(23,max(1,a[0])-1); s.x=min(79,max(1,(a+[1])[1])-1)
        elif f=='A': s.y=max(0,s.y-n)
        elif f=='B': s.y=min(23,s.y+n)
        elif f=='C': s.x=min(79,s.x+n)
        elif f=='D': s.x=max(0,s.x-n)
        elif f=='G': s.x=n-1
        elif f=='d': s.y=n-1
        elif f=='K':
            q=range(s.x,80) if a[0]==0 else range(0,s.x+1) if a[0]==1 else range(80)
            for k in q: r[k]=e
        elif f=='J':
            if a[0]==2: s.g=[[e]*80 for _ in range(24)]
            else:
                for k in range(s.x,80): r[k]=e
                for q in range(s.y+1,24): s.g[q]=[e]*80
        elif f=='b':
            for _ in range(n): s.put(s.last)
        elif f=='P': s.g[s.y]=(r[:s.x]+r[s.x+n:]+[e]*n)[:80]
        elif f=='@': s.g[s.y]=(r[:s.x]+[e]*n+r[s.x:])[:80]
        elif f=='X':
            for k in range(s.x,min(80,s.x+n)): r[k]=e
        elif f=='m':
            k=0
            while k<len(a):
                v=a[k]
                if v==0:s.fg,s.bg,s.bo,s.rv=7,0,0,0
                elif v==1:s.bo=1
                elif v==22:s.bo=0
                elif v==7:s.rv=1
                elif v==27:s.rv=0
                elif v==39:s.fg=7
                elif v==49:s.bg=0
                elif 30<=v<38:s.fg=v-30
                elif 40<=v<48:s.bg=v-40
                elif 90<=v<98:s.fg=v-82
                elif 100<=v<108:s.bg=v-92
                elif v in(38,48) and a[k+1:k+2]==[5]:
                    if v==38:s.fg=a[k+2]
                    else:s.bg=a[k+2]
                    k+=2
                k+=1
        else: s.unk[f]=1
    def img(s):
        W,H=9,18; im=Image.new('RGB',(80*W,24*H)); d=ImageDraw.Draw(im)
        for y,r in enumerate(s.g):
            for x,(c,f,b) in enumerate(r):
                X0,Y0=x*W,y*H; F1,B=s.pal[f],s.pal[b]; d.rectangle((X0,Y0,X0+W-1,Y0+H-1),fill=B)
                if c=='▀': d.rectangle((X0,Y0,X0+W-1,Y0+H//2-1),fill=F1)
                elif c=='▄': d.rectangle((X0,Y0+H//2,X0+W-1,Y0+H-1),fill=F1)
                elif c=='█': d.rectangle((X0,Y0,X0+W-1,Y0+H-1),fill=F1)
                elif c!=' ': d.text((X0,Y0),c,font=F,fill=F1)
        return im
# segment drawing: a1 b2 c4 d8 e10 f20 g1-40 g2-80 h100 j200 k400 l800 m1000 n2000 dp4000
SEG=[((1,1),(9,1)),((9,1),(9,8)),((9,8),(9,15)),((1,15),(9,15)),((1,8),(1,15)),((1,1),(1,8)),((1,8),(5,8)),((5,8),(9,8)),((1,1),(5,8)),((5,1),(5,8)),((9,1),(5,8)),((5,8),(9,15)),((5,8),(5,15)),((5,8),(1,15))]
def leds(g,b,z=2.5):
    im=Image.new('RGB',(720,60),(25,8,8)); d=ImageDraw.Draw(im)
    for i in range(24):
        o=4+i*30
        for k,(p,q) in enumerate(SEG):
            on=g[i]>>k&1; v=max(60,b[i]) if on else 0; d.line((o+p[0]*z,10+p[1]*z,o+q[0]*z,10+q[1]*z),fill=(v,v//5,v//8) if on else (45,14,14),width=3)
        if g[i]>>14&1: d.ellipse((o+25,48,o+28,51),fill=(255,50,30))
    return im
def shot(b,t,fn):
    a=t.img(); l=leds(*b.segs()); o=Image.new('RGB',(720,a.height+64)); o.paste(a,(0,0)); o.paste(l,(0,a.height+4)); o.save(fn); return o
