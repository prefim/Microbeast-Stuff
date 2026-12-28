"""A small Z80, enough to run a game's music player and time it exactly. No sound, screen or tape: just the
processor, memory and a note of when the speaker clicked. Plain Python, so it takes short cuts through
delay loops while interrupts are off."""
P=[bin(i).count('1')%2==0 for i in range(256)]
SZP=[(i&0xA8)|(64 if i==0 else 0)|(4 if P[i] else 0) for i in range(256)]
class Z80:
    def __init__(s):
        s.m=bytearray(65536); s.r=[0]*8; s.alt=[0]*8; s.ix=s.iy=0x5C3A; s.sp=0; s.pc=0; s.t=0; s.i=0; s.rr=0; s.im=1; s.iff=False; s.halt=False
        s.last=0; s.clicks=[]; s.nextint=1<<60; s.ei=False       # r: B C D E H L F A
        s.ops=[s.make(o,None) for o in range(256)]; s.xops=dict((k,[s.make(o,k) for o in range(256)]) for k in('ix','iy'))
    # ---- helpers
    def n(s): v=s.m[s.pc]; s.pc=(s.pc+1)&65535; return v
    def nn(s): return s.n()|s.n()<<8
    def rw(s,a): return s.m[a&65535]|s.m[(a+1)&65535]<<8
    def wb(s,a,v):
        a&=65535
        if a>=16384: s.m[a]=v&255
    def ww(s,a,v): s.wb(a,v); s.wb(a+1,v>>8)
    def push(s,v): s.sp=(s.sp-2)&65535; s.ww(s.sp,v)
    def pop(s): v=s.rw(s.sp); s.sp=(s.sp+2)&65535; return v
    def pair(s,p,x=None):
        if p==3: return s.sp
        if p==2 and x: return getattr(s,x)
        return s.r[p*2]<<8|s.r[p*2+1]
    def setp(s,p,v,x=None):
        v&=65535
        if p==3: s.sp=v
        elif p==2 and x: setattr(s,x,v)
        else: s.r[p*2]=v>>8; s.r[p*2+1]=v&255
    def out(s,port,v):
        if not port&1:
            if (v^s.last)&16: s.clicks.append(s.t+8)
            s.last=v
    def inp(s,port): return 0xBF if not port&1 else 0xFF       # no keys pressed
    def cond(s,y): f=s.r[6]; return ((f&64)==0,(f&64)!=0,(f&1)==0,(f&1)!=0,(f&4)==0,(f&4)!=0,(f&128)==0,(f&128)!=0)[y]
    def alu(s,y,v):
        a=s.r[7]
        if y in(0,1): c=s.r[6]&1 if y else 0; q=a+v+c; e=q&255; s.r[6]=(e&0xA8)|(64 if e==0 else 0)|((a^v^e)&16)|(4 if (~(a^v)&(a^e))&128 else 0)|(q>>8); s.r[7]=e
        elif y in(2,3,7):
            c=s.r[6]&1 if y==3 else 0; q=a-v-c; e=q&255; s.r[6]=((v if y==7 else e)&0x28)|(e&128)|(64 if e==0 else 0)|((a^v^e)&16)|(4 if ((a^v)&(a^e))&128 else 0)|2|(q>>8&1)
            if y!=7: s.r[7]=e
        elif y==4: s.r[7]=a&v; s.r[6]=SZP[a&v]|16
        elif y==5: s.r[7]=a^v; s.r[6]=SZP[a^v]
        else: s.r[7]=a|v; s.r[6]=SZP[a|v]
    def inc(s,v): e=(v+1)&255; s.r[6]=(s.r[6]&1)|(e&0xA8)|(64 if e==0 else 0)|(16 if e&15==0 else 0)|(4 if e==128 else 0); return e
    def dec(s,v): e=(v-1)&255; s.r[6]=(s.r[6]&1)|(e&0xA8)|(64 if e==0 else 0)|(16 if e&15==15 else 0)|(4 if e==127 else 0)|2; return e
    def rot(s,y,v):
        c=s.r[6]&1
        if y==0: c=v>>7; v=(v<<1|c)&255
        elif y==1: c=v&1; v=v>>1|c<<7
        elif y==2: q=v>>7; v=(v<<1|c)&255; c=q
        elif y==3: q=v&1; v=v>>1|c<<7; c=q
        elif y==4: c=v>>7; v=v<<1&255
        elif y==5: c=v&1; v=v>>1|v&128
        elif y==6: c=v>>7; v=(v<<1|1)&255
        else: c=v&1; v>>=1
        s.r[6]=SZP[v]|c; return v
    def addhl(s,a,v): q=a+v; s.r[6]=(s.r[6]&0xC4)|(q>>8&0x28)|((a^v^q)>>8&16)|(q>>16); return q&65535
    # ---- one function for each instruction
    def make(s,o,x):
        X,y,z=o>>6,o>>3&7,o&7; p,q=y>>1,y&1; r=s.r; m=s.m; e=4 if x else 0     # e: the extra time of an IX or IY prefix
        def ea():
            if not x: return r[4]<<8|r[5]
            d=s.n(); return (getattr(s,x)+(d-256 if d>127 else d))&65535
        R=lambda i:7 if i==7 else i
        # H and L turn into halves of IX or IY, unless the instruction also uses (IX+d)
        def get(i,plain=False):
            if x and i in(4,5) and not plain: v=getattr(s,x); return v>>8 if i==4 else v&255
            return r[7] if i==7 else r[i]
        def put(i,v,plain=False):
            if x and i in(4,5) and not plain: w=getattr(s,x); setattr(s,x,(v<<8|w&255) if i==4 else (w&0xFF00|v))
            elif i==7: r[7]=v
            else: r[i]=v
        if X==1:
            if o==0x76:
                def f(): s.halt=True; s.t+=4
            elif y==6:
                def f(): a=ea(); s.wb(a,get(z,True)); s.t+=19 if x else 7
            elif z==6:
                def f(): put(y,m[ea()],True); s.t+=19 if x else 7
            elif x is None and 1:
                def f(): r[y]=r[z]; s.t+=4
            else:
                def f(): put(y,get(z)); s.t+=8
            return f
        if X==2:
            if z==6:
                def f(): s.alu(y,m[ea()]); s.t+=19 if x else 7
            else:
                def f(): s.alu(y,get(z)); s.t+=4+e
            return f
        if X==0:
            if z==0:
                if y==0:
                    def f(): s.t+=4
                elif y==1:
                    def f(): r[6],r[7],s.alt[6],s.alt[7]=s.alt[6],s.alt[7],r[6],r[7]; s.t+=4
                elif y==2:
                    def f():
                        d=s.n(); b=(r[0]-1)&255
                        if d==254 and not s.iff: s.t+=13*b+8; r[0]=0; return                     # a delay loop
                        r[0]=b
                        if b: s.pc=(s.pc+(d-256 if d>127 else d))&65535; s.t+=13
                        else: s.t+=8
                elif y==3:
                    def f(): d=s.n(); s.pc=(s.pc+(d-256 if d>127 else d))&65535; s.t+=12
                else:
                    def f():
                        d=s.n()
                        if s.cond(y-4): s.pc=(s.pc+(d-256 if d>127 else d))&65535; s.t+=12
                        else: s.t+=7
            elif z==1:
                if q==0:
                    def f(): s.setp(p,s.nn(),x); s.t+=10+e
                else:
                    def f(): s.setp(2,s.addhl(s.pair(2,x),s.pair(p,x)),x); s.t+=11+e
            elif z==2:
                if o==0x22:
                    def f(): s.ww(s.nn(),s.pair(2,x)); s.t+=16+e
                elif o==0x2A:
                    def f(): s.setp(2,s.rw(s.nn()),x); s.t+=16+e
                elif o==0x32:
                    def f(): s.wb(s.nn(),r[7]); s.t+=13
                elif o==0x3A:
                    def f(): r[7]=m[s.nn()]; s.t+=13
                elif q==0:
                    def f(): s.wb(s.pair(p),r[7]); s.t+=7
                else:
                    def f(): r[7]=m[s.pair(p)]; s.t+=7
            elif z==3:
                k=-1 if q else 1
                if o==0x0B:
                    def f():
                        a=s.pc
                        # DEC BC / LD A,B / OR C / JP NZ or JR NZ back: a delay loop
                        if not s.iff and m[a]==0x78 and m[a+1]==0xB1 and (m[a+2]==0xC2 and m[a+3]|m[a+4]<<8==a-1 or m[a+2]==0x20 and m[a+3]==0xFB):
                            w=r[0]<<8|r[1]
                            if w>2: s.t+=(w-2)*(24 if m[a+2]==0xC2 else 26); r[0]=0; r[1]=2
                        s.setp(0,s.pair(0)-1); s.t+=6
                else:
                    def f(): s.setp(p,s.pair(p,x)+k,x); s.t+=6+e
            elif z in(4,5):
                g=s.inc if z==4 else s.dec
                if y==6:
                    def f(): a=ea(); s.wb(a,g(m[a])); s.t+=23 if x else 11
                elif o==0x3D:
                    def f():
                        a=s.pc
                        # DEC A / JP NZ or JR NZ back: a delay loop
                        if s.iff: pass
                        elif m[a]==0xC2 and m[a+1]|m[a+2]<<8==a-1:
                            w=r[7] or 256; s.t+=14*(w-1); r[7]=1
                        elif m[a]==0x20 and m[a+1]==0xFD:
                            w=r[7] or 256; s.t+=16*(w-1); r[7]=1
                        r[7]=s.dec(r[7]); s.t+=4
                elif x:
                    def f(): put(y,g(get(y))); s.t+=8
                else:
                    def f(): r[y]=g(r[y]); s.t+=4
            elif z==6:
                if y==6:
                    def f(): a=ea(); s.wb(a,s.n()); s.t+=19 if x else 10
                else:
                    def f(): put(y,s.n()); s.t+=7+e
            else:
                if y<4:
                    def f(): fl=r[6]&0xC4; v=s.rot(y,r[7]); r[7]=v; r[6]=fl|(v&0x28)|(r[6]&1); s.t+=4
                elif y==4:
                    def f():
                        a=r[7]; c=r[6]&1; h=r[6]&16; n=r[6]&2; d=(6 if h or a&15>9 else 0)|(0x60 if c or a>0x99 else 0); w=(a-d if n else a+d)&255
                        r[6]=SZP[w]|n|(1 if d&0x60 else 0)|((a^w)&16); r[7]=w; s.t+=4
                elif y==5:
                    def f(): r[7]^=255; r[6]=(r[6]&0xC5)|(r[7]&0x28)|0x12; s.t+=4
                elif y==6:
                    def f(): r[6]=(r[6]&0xC4)|(r[7]&0x28)|1; s.t+=4
                else:
                    def f(): c=r[6]&1; r[6]=(r[6]&0xC4)|(r[7]&0x28)|(c<<4)|(c^1); s.t+=4
            return f
        # X==3
        if z==0:
            def f():
                if s.cond(y): s.pc=s.pop(); s.t+=11
                else: s.t+=5
        elif z==1:
            if q==0:
                if p==3:
                    def f(): v=s.pop(); r[7]=v>>8; r[6]=v&255; s.t+=10
                else:
                    def f(): s.setp(p,s.pop(),x); s.t+=10+e
            elif p==0:
                def f(): s.pc=s.pop(); s.t+=10
            elif p==1:
                def f():
                    a=s.alt
                    for i in range(6): r[i],a[i]=a[i],r[i]
                    s.t+=4
            elif p==2:
                def f(): s.pc=s.pair(2,x); s.t+=4+e
            else:
                def f(): s.sp=s.pair(2,x); s.t+=6+e
        elif z==2:
            def f():
                a=s.nn()
                if s.cond(y): s.pc=a
                s.t+=10
        elif z==3:
            if y==0:
                def f(): s.pc=s.nn(); s.t+=10
            elif y==1:
                def f():
                    if x: a=ea()
                    c=s.n(); cy,cz=c>>3&7,c&7; w=c>>6
                    if not x: a=r[4]<<8|r[5]
                    v=m[a] if x or cz==6 else (r[7] if cz==7 else r[cz]); mem=x or cz==6
                    if w==1: b=v&1<<cy; r[6]=(r[6]&1)|16|(b&128)|(0 if b else 68); s.t+=20 if x else 12 if mem else 8; return
                    v=s.rot(cy,v) if w==0 else v&~(1<<cy) if w==2 else v|1<<cy
                    if mem: s.wb(a,v)
                    if not mem or x and cz!=6: r[7 if cz==7 else cz]=v
                    s.t+=23 if x else 15 if mem else 8
            elif y==2:
                def f(): v=s.n(); s.out(v|r[7]<<8,r[7]); s.t+=11
            elif y==3:
                def f(): v=s.n(); r[7]=s.inp(v|r[7]<<8); s.t+=11
            elif y==4:
                def f(): v=s.rw(s.sp); s.ww(s.sp,s.pair(2,x)); s.setp(2,v,x); s.t+=19+e
            elif y==5:
                def f(): r[2],r[3],r[4],r[5]=r[4],r[5],r[2],r[3]; s.t+=4
            elif y==6:
                def f(): s.iff=False; s.t+=4
            else:
                def f(): s.iff=True; s.ei=True; s.t+=4
        elif z==4:
            def f():
                a=s.nn()
                if s.cond(y): s.push(s.pc); s.pc=a; s.t+=17
                else: s.t+=10
        elif z==5:
            if q==0:
                def f(): s.push(r[7]<<8|r[6] if p==3 else s.pair(p,x)); s.t+=11+e
            elif p==0:
                def f(): a=s.nn(); s.push(s.pc); s.pc=a; s.t+=17
            elif p==2: f=s.ed
            else:
                k='ix' if p==1 else 'iy'
                def f(): s.xops[k][s.n()]()
        elif z==6:
            def f(): s.alu(y,s.n()); s.t+=7
        else:
            def f(): s.push(s.pc); s.pc=y*8; s.t+=11
        return f
    def ed(s):
        o=s.n(); r=s.r; y,z=o>>3&7,o&7; p,q=y>>1,y&1
        if o>>6==1:
            if z==0: v=s.inp(s.pair(0)); r[6]=(r[6]&1)|SZP[v]; s.t+=12; r[7 if y==7 else y]=v if y!=6 else r[6]
            elif z==1: s.out(s.pair(0),0 if y==6 else r[7 if y==7 else y]); s.t+=12
            elif z==2:
                a=s.pair(2); v=s.pair(p); c=r[6]&1; w=a+v+c if q else a-v-c; e=w&65535
                ov=(~(a^v)&(a^e) if q else (a^v)&(a^e))&0x8000
                r[6]=(e>>8&0xA8)|(64 if e==0 else 0)|((a^v^e)>>8&16)|(4 if ov else 0)|(0 if q else 2)|(w>>16&1); s.setp(2,e); s.t+=15
            elif z==3:
                a=s.nn(); s.t+=20
                if q: s.setp(p,s.rw(a))
                else: s.ww(a,s.pair(p))
            elif z==4: a=r[7]; r[7]=0; s.alu(2,a); s.t+=8
            elif z==5: s.pc=s.pop(); s.t+=14
            elif z==6: s.im=(0,0,1,2)[y&3]; s.t+=8
            elif y==0: s.i=r[7]; s.t+=9
            elif y==1: s.t+=9
            elif y in(2,3): r[7]=s.i if y==2 else (s.t//5)&127; r[6]=(r[6]&1)|(r[7]&0xA8)|(64 if r[7]==0 else 0)|(4 if s.iff else 0); s.t+=9
            elif y in(4,5):
                a=s.pair(2); v=s.m[a]; h=r[7]
                if y==4: s.wb(a,v>>4|(h&15)<<4); r[7]=h&0xF0|v&15
                else: s.wb(a,(v<<4|h&15)&255); r[7]=h&0xF0|v>>4
                r[6]=(r[6]&1)|SZP[r[7]]; s.t+=18
            else: s.t+=8
        elif o in(0xA0,0xA8,0xB0,0xB8):
            d=-1 if o&8 else 1; h,k,c=s.pair(2),s.pair(1),s.pair(0)
            while 1:
                s.wb(k,s.m[h]); h=(h+d)&65535; k=(k+d)&65535; c=(c-1)&65535; s.t+=16
                if o<0xB0 or c==0: break
                s.t+=5
            s.setp(2,h); s.setp(1,k); s.setp(0,c); r[6]=(r[6]&0xC1)|(4 if c else 0)
        elif o in(0xA1,0xA9,0xB1,0xB9):
            d=-1 if o&8 else 1
            while 1:
                h=s.pair(2); c=(s.pair(0)-1)&65535; v=s.m[h]; e=(r[7]-v)&255; r[6]=(r[6]&1)|2|(e&128)|(64 if e==0 else 0)|((r[7]^v^e)&16)|(4 if c else 0); s.setp(2,h+d); s.setp(0,c); s.t+=16
                if o<0xB0 or c==0 or e==0: break
                s.t+=5
        else: s.t+=8
    # ---- running
    def step(s):
        if s.t>=s.nextint:
            if s.iff and not s.ei and s.t<s.nextint+32:
                s.halt=False; s.iff=False; s.push(s.pc); s.pc=s.rw(s.i<<8|255) if s.im==2 else 0x38; s.t+=19 if s.im==2 else 13; s.nextint+=69888; return
            if s.t>=s.nextint+32: s.nextint+=69888
        s.ei=False
        if s.halt: s.t+=4; return
        o=s.m[s.pc]; s.pc=(s.pc+1)&65535; s.ops[o]()
    def until(s,*stops,limit=1<<62):
        """runs up to one of these addresses, and says which"""
        end=s.t+limit; m=s.m; ops=s.ops
        while 1:
            if s.pc in stops: return s.pc
            if s.t>=end: return None
            if s.nextint>1<<59 and not s.halt: o=m[s.pc]; s.pc=(s.pc+1)&65535; ops[o]()
            else: s.step()
    def go(s,pc,sp):
        """as if called: it comes back to 5B00H"""
        s.m[sp-2]=0; s.m[sp-1]=0x5B; s.sp=sp-2; s.pc=pc; s.iff=False; s.last=0; s.clicks=[]
