"""Reads the notes out of a LilyPond score: enough of the language for the scores in this folder.
read(file, bars=None) gives [(start, length, pitch, grace)] in whole notes, pitch 60 = middle C"""
import re
from fractions import Fraction as F
NAMES=dict(c=0,d=2,e=4,f=5,g=7,a=9,b=11)
TOK=re.compile(r'''\s+|%\{.*?%\}|%[^\n]*|(?P<t>\#?"(?:\\.|[^"])*"|\\\\|<<|>>|\\[A-Za-z]+|\\[()<>!\[\]]|\#'?\([^()]*(?:\([^()]*\)[^()]*)*\)|\#'?[^\s{}()]+|[a-z]+(?![A-Za-z])[',]*[!?]*|[A-Za-z][A-Za-z.]*|\d+(?:/\d+)?|[-^_](?:[.>^+|_-](?![\d"])|\d)|.)''',re.S)
def semis(n):
    if n in('es','as'): n=n[0]+'es'
    b=NAMES.get(n[0]); r=n[1:]
    if b is None: return None
    if r not in('','is','es','isis','eses'): return None
    return b,'cdefgab'.index(n[0]),r.count('is')-r.count('es')
class Reader:
    def __init__(s,text): s.t=[m['t'] for m in TOK.finditer(text) if m['t']]; s.i=0; s.vars={}; s.warn=[]; s.scale=F(1); s.rel=None; s.dur=F(1,4); s.tr=0
    def peek(s,k=0): return s.t[s.i+k] if s.i+k<len(s.t) else None
    def next(s): s.i+=1; return s.t[s.i-1]
    def skipblock(s):
        d=0
        while 1:
            x=s.next(); d+=x=='{'; d-=x=='}'
            if d==0 and x=='}': return
    def duration(s):
        x=s.peek()
        if x and x.isdigit():
            s.next(); d=F(1,int(x)); a=d
            while s.peek()=='.': s.next(); a/=2; d+=a
            while s.peek()=='*': s.next(); q=s.next(); d*=F(q)
            s.dur=d
        return s.dur*s.scale
    def pitch(s,x):
        m=re.match(r"([a-z]+)([',]*)",x); q=semis(m[1])
        if q is None: return None
        o=m[2].count("'")-m[2].count(','); b,st,acc=q
        if s.rel is None: return 48+12*o+b+acc+s.tr
        p=s.rel; d=(st-p%7+3)%7-3; n=p+d+7*o; s.rel=n
        return 12*(n//7)+[0,2,4,5,7,9,11][n%7]+acc+s.tr
    # every reader below returns (notes, length). A note is [start,length,pitch,tied,grace]
    def music(s):
        x=s.peek()
        if x=='{': s.next(); return s.seq('}')
        if x=='<<': s.next(); return s.sim()
        return s.item()
    def seq(s,end):
        out=[]; t=F(0); ties={}; start=None
        while s.peek()!=end:
            if s.peek() is None: raise SystemExit('unexpected end')
            if s.peek()=='|': s.next(); s.bar.append(t); continue
            if s.peek()=='~':
                s.next(); 
                for n in last: n[3]=True
                continue
            r=s.item()
            if r is None: continue
            ns,l=r
            for n in ns: n[0]+=t
            if ns: last=[n for n in ns if n[0]+n[1]==t+l]
            out+=ns; t+=l
        s.next(); return out,t
    def sim(s):
        out=[]; L=F(0); 
        while s.peek()!='>>':
            if s.peek()=='\\\\': s.next(); continue
            r=s.item()
            if r is None: continue
            out+=r[0]; L=max(L,r[1])
        s.next(); return out,L
    def item(s):
        x=s.peek()
        if x in('{','<<'): return s.music()
        s.next()
        if x=='<':
            ps=[]; first=None
            while s.peek()!='>':
                y=s.next()
                if y[0]=='\\': continue
                p=s.pitch(y)
                if p is None: raise SystemExit('chord? '+y)
                ps.append(p)
                if len(ps)==1: first=s.rel
            s.next(); s.rel=first; d=s.duration(); return [[F(0),d,p,False,False] for p in ps],d
        if x[0]=='\\': return s.command(x)
        if x in('r','s','R'): return [],s.duration()
        if re.fullmatch(r"[a-g][a-z]{0,4}[',]*[!?]*",x) and semis(re.match('[a-z]+',x)[0]):
            p=s.pitch(x); d=s.duration()
            if s.peek()=='\\rest': s.next(); return [],d
            return [[F(0),d,p,False,False]],d
        return None
    def command(s,x):
        c=x[1:]
        if c in s.vars: return s.sub(s.vars[c])
        if c=='relative':
            sv=s.rel; s.rel=21; 
            if s.peek()!='{': s.pitch(s.next()) if 0 else s.absrel(s.next())
            r=s.music(); s.rel=sv; return r
        if c=='transpose':
            a,b=s.next(),s.next(); sv,s.tr,s.rel=s.tr,0,None; q=s.pitch(b)-s.pitch(a); s.tr=sv+q; r=s.music(); s.tr=sv; return r
        if c in('new','context'):
            s.next()
            if s.peek()=='=': s.next(); s.next()
            if s.peek()=='\\with': s.next(); s.skipblock()
            return s.music()
        if c in('scaleDurations','tuplet','times'):
            q=s.next(); 
            if c=='scaleDurations': a,b=re.findall(r'\d+',q); f=F(int(a),int(b))
            else: f=F(q); f=1/f if c=='tuplet' else f
            if s.peek().isdigit(): s.next()
            sv=s.scale; s.scale*=f; r=s.music(); s.scale=sv; return r
        if c in('grace','appoggiatura','acciaccatura'):
            ns,l=s.music(); return [[n[0]-l,n[1],n[2],False,True] for n in ns],F(0)
        if c=='repeat':
            s.next(); n=int(s.next()); body,l=s.music(); alts=[]
            if s.peek()=='\\alternative':
                s.next(); s.next()
                while s.peek()!='}':
                    if s.peek()=='|': s.next(); continue
                    alts.append(s.music())
                s.next()
            out=[]; t=F(0)
            for k in range(n):
                for ns,q in [(body,l)]+([alts[max(0,k-(n-len(alts)))]] if alts else []): out+=[[z[0]+t]+z[1:] for z in ns]; t+=q
            return out,t
        if c=='partial': s.duration(); return None
        if c in('clef','bar','mark','language','time','change'):
            if c=='change': s.next(); s.next()
            s.next(); return None
        if c=='key': s.next(); s.next(); return None
        if c=='tempo':
            if s.peek()[0]=='"' or s.peek().isalpha(): s.next()
            if s.peek().isdigit() and s.peek(1)=='=': s.next(); s.next(); s.next()
            return None
        if c in('override','set'):
            while s.next()!='=': pass
            s.next()
            if s.t[s.i-1]=='\\markup': s.skipblock()
            return None
        if c in('unset','tupletSpan'): s.next(); return None
        if c=='ottava': s.next(); return None
        if c=='markup': s.skipblock() if s.peek()=='{' else s.next(); return None
        if c in('italic',): s.next(); return None
        return None                     # anything else only changes how it is printed
    def absrel(s,x): m=re.match(r"([a-z]+)([',]*)",x); s.rel='cdefgab'.index(m[1][0])+7*(4+m[2].count("'")-m[2].count(','))
    def sub(s,span): sv=s.i; s.i=span; r=s.music(); s.i=sv; return r
def read(path,text=None):
    s=Reader(text or open(path,encoding='utf-8').read()); s.bar=[]; score=None; i=0; depth=0
    # find the variables, and where the music starts
    while i<len(s.t):
        x=s.t[i]
        if depth==0 and re.fullmatch('[A-Za-z]+',x) and s.t[i+1]=='=':
            j=i+2; s.vars[x]=j; 
        if depth==0 and x=='\\score' and score is None: score=i+2
        depth+=(x in('{','<<'))-(x in('}','>>')); i+=1
    s.vars={k:v for k,v in s.vars.items() if s.t[v] in('{','<<','\\relative','\\new')}
    s.i=score; ns,l=s.music(); bars=s.bar
    # join tied notes
    ns=sorted(ns); out=[]
    for k,n in enumerate(ns):
        if n is None: continue
        while n[3]:
            m=next((q for q in range(k+1,len(ns)) if ns[q] and ns[q][2]==n[2] and ns[q][0]==n[0]+n[1]),None)
            if m is None: break
            n[1]+=ns[m][1]; n[3]=ns[m][3]; ns[m]=None
        out.append((n[0],n[1],n[2],n[4]))
    return out,l,bars
