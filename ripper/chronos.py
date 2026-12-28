"""Chronos is handled differently: Tim Follin's own player is translated for the MicroBeast. Every instruction is given
the same time in seconds as on a Spectrum, and only the innermost sound loop is replaced, by a louder one an octave up"""
import re,os,sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE+'/../tools']
from zdis import dis; from asm80 import assemble; from z80 import Z80
ROMB={0:"F3AF11FFFFC3CB112A5D",0x0A:"5C225F5C1843C3F215FF",0x3E8:"097AB32809794D1BDDE94D0CDDE9FBC9EF3127C00334EC6C981FF504A10F"}      # random numbers for the drums, (C) Amstrad
ROMB={k:bytes.fromhex(v) for k,v in ROMB.items()}
B0=0xEBE4; M=bytearray(65536); IMG=b''
LO,HI=0xEFC0,0xF6C2; RUN=0x4000; RATIO=8/3.5
def T(a):
    o=M[a]; ix=o in(0xDD,0xFD)
    if ix:
        p=M[a+1]
        if p==0xCB: return 20 if M[a+3]>>6==1 else 23
        if p in(0x34,0x35): return 23
        if p==0x36: return 19
        if p==0x21: return 14
        if p in(0x22,0x2A): return 20
        if p==0xE1: return 14
        if p==0xE5: return 15
        if p in(0x23,0x2B): return 10
        if p&0xCF==9: return 15
        if p==0xE9: return 8
        if p==0xE3: return 23
        return 19 if (0x40<=p<0xC0 and (p&7==6 or 0x70<=p<0x78)) else 8
    if o==0xCB: z=M[a+1]; return 8 if z&7!=6 else 12 if z>>6==1 else 15
    if o==0xED:
        p=M[a+1]
        return 20 if p&7==3 and p<0x80 else 15 if p&7==2 and p<0x80 else 12 if p&7 in(0,1) and p<0x80 else 21 if p>=0xB0 else 16 if p>=0xA0 else 14 if p in(0x4D,0x45) else 9 if p in(0x47,0x57,0x4F,0x5F) else 8
    x,y,z=o>>6,o>>3&7,o&7
    if x==1: return 4 if o==0x76 or 6 not in(y,z) else 7
    if x==2: return 7 if z==6 else 4
    if x==0: return [[4,4,13,12,7,7,7,7][y],11 if y&1 else 10,[7,7,7,7,16,16,13,13][y],6,11 if y==6 else 4,11 if y==6 else 4,10 if y==6 else 7,4][z]
    return [5,10,10,[10,0,11,11,19,4,4,4][y],10,[11,17][y&1],7,11][z] if not(z==1 and y&1) else [10,4,4,6][y>>1]
PADS=[(b'\x00',4),(b'JP',10),(b'\x18\x00',12)]
def pad(n):
    """bytes taking about n clocks, touching nothing. Combinations of 4, 10 and 12"""
    best=None
    for j in range(0,2):
        for r in range(0,n//12+1):
            k=max(0,round((n-10*j-12*r)/4)); t=10*j+12*r+4*k
            s=(abs(n-t),3*j+2*r+k)
            if best is None or s<best[0]: best=(s,j,r,k,t)
    return best[1:]
class Out:
    def __init__(s): s.b=bytearray(); s.fix=[]
    def pc(s): return RUN+len(s.b)
    def raw(s,x): s.b+=bytes(x)
    def padd(s,n):
        if n<2: return 0
        j,r,k,t=pad(n)
        for _ in range(j): p=s.pc()+3; s.raw((0xC3,p&255,p>>8))
        for _ in range(r): s.raw((0x18,0))
        s.raw([0]*k); return t
CELLS=[0xF641,0xF643,0xF64D,0xF65A,0xF65C,0xF666,0xF673,0xF675,0xF67F,0xF68C,0xF68E,0xF698,0xF6AE,0xF6B0,0xF6BA]
ROMADR={}
def translate():
    # where the instructions start, and which are jumped to
    ins=[]; a=LO
    while a<HI: t,n=dis(M,a); ins.append((a,t,n)); a+=n
    starts={a for a,_,_ in ins}; tg=set()
    for a,t,n in ins:
        m=re.search(r"^(?:JP|JR|CALL|DJNZ).*\$([0-9A-F]{4})$",t)
        if m: tg.add(int(m[1],16))
    for v in sorted(tg):
        if LO<=v<HI: assert v in starts,("jump into the middle",hex(v))
    o=Out(); mp={}; err=0.0; i=0; lab={}
    KCHK,SBAS=lab.setdefault,None
    while i<len(ins):
        a,t,n=ins[i]; by=bytes(M[a:a+n]); c=T(a)
        if a in tg: err=0.0
        nxt=ins[i+1][1] if i+1<len(ins) else ""
        lead=0
        mp[a]=o.pc()
        want=c*RATIO+err
        if a==0xF480:                               # the keyboard test
            o.raw((0xCD,)); o.fix.append((len(o.b),'KCHK')); o.raw((0,0)); i+=3; err=0; continue
        if a==0xF177:                               # and the other one, which stops on a key instead of carrying on
            assert ins[i+4][1]=="JP NZ,$F489"
            o.raw((0xCD,)); o.fix.append((len(o.b),'KCHK')); o.raw((0,0,0xCA)); o.fix.append((len(o.b),0xF489)); o.raw((0,0)); i+=5; err=0; continue
        if t=="XOR A" and nxt.startswith("OUT ($FE)"): new=bytes((0x3E,0)); cost=7; o_fix='LOW'
        elif t=="LD A,$10" and nxt.startswith("OUT ($FE)"): new=bytes((0x3E,0)); cost=7; o_fix='HIGH'
        elif t.startswith("OUT ($FE)"): new=bytes((0xD3,0x24)); cost=11; o_fix=None
        elif t.startswith("DJNZ"): new=None; cost=14; o_fix='DJ'
        elif by[0]==0x18: new=None; cost=10; o_fix='JR'
        elif by[0] in(0x20,0x28,0x30,0x38): new=None; cost=10; o_fix='JRC'
        elif t=='EI': new=bytes([0]); cost=4; o_fix='OP'      # the BIOS is swapped out, so interrupts must stay off
        else: new=by; cost=c; o_fix='OP'
        need=want-cost; before=by[0]==0x10 or by[0]>>6==3 and by[0]&7 in(0,2,4,5) or by[0] in(0xC3,0xC9,0xCD,0x18,0x20,0x28,0x30,0x38,0xD3)
        got=0
        if before: got=o.padd(round(need))
        # LD A,n operands get patched by the player, so the map must point at the real bytes
        here=o.pc(); mp[a]=mp[a] if before else here
        for k in range(1,n): mp[(a,k)]=here+k
        if o_fix in('LOW','HIGH'): o.raw((0x3E,)); o.fix.append((len(o.b),o_fix)); o.raw((0,))
        elif o_fix in('DJ','JR','JRC'):
            v=int(t[-4:],16)
            if o_fix=='DJ': o.raw((0x05,0xC2))
            else: o.raw((0xC3 if o_fix=='JR' else 0xC2|(by[0]-0x20),))
            o.fix.append((len(o.b),v)); o.raw((0,0))
        else:
            off=len(o.b); o.raw(new)
            m=re.search(r"\$([0-9A-F]{4})",t)
            if m and o_fix=='OP':
                v=int(m[1],16); p=off+n-2
                if v in CELLS and a<0xF59C: pass
                elif t=='CALL $F62E': o.fix.append((p,'HOOK'))
                elif LO<=v<HI: o.fix.append((p,v))
                elif t.startswith("LD HL") and v in(0,0x0A,0x3E8,0x7D0): o.fix.append((p,('ROM',v)))
        if not before: got=o.padd(round(need))
        err=want-cost-got
        if by[0] in(0xC3,0xC9,0x18): err=0.0
        i+=1
    # operand addresses: an address inside an instruction maps to the same byte of the new one
    inside={}
    for a,t,n in ins:
        for k in range(1,n):
            if (a,k) in mp: inside[a+k]=mp[(a,k)]
    return o,mp,inside
PASS=23735.; TICKS=NT=None
def tables(inside):
    # what each of the player's settings is for the copied loop, and pitch and loudness for the new mix
    f=lambda n:3.5e6/(97*n*1.18)
    inc=[0]+[min(65535,round(f(n)*65536/PASS)) for n in range(1,256)]; vol=[0]+[min(255,round(341*16/n)) for n in range(1,256)]
    dw=lambda v,n=10:"".join("\tDW\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n)); db=lambda v,n=20:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
    global TABS; TABS="INCT:\n"+dw(inc)+"VOLT:\n"+db(vol)
    return "".join("LA%d\tEQU\t%d\n"%(i,inside[c]) for i,c in enumerate(CELLS))
def build():
    o,mp,inside=translate(); end=o.pc()
    def adr(v):
        r=mp[v] if v in mp else inside[v]; return r
    rom={}
    for k,b in ROMB.items():
        if k==0x0A: rom[k]=rom[0]+10; o.raw(b)
        else: rom[k]=o.pc(); o.raw(b)
    rom[0x7D0]=rom[0]
    sym={}
    def fin(low,high,kchk,hook):
        c=bytearray(o.b)
        for p,v in o.fix:
            if v=='LOW': c[p]=low
            elif v=='HIGH': c[p]=high
            else:
                w=kchk if v=='KCHK' else hook if v=='HOOK' else rom[v[1]] if isinstance(v,tuple) else adr(v); c[p]=w&255; c[p+1]=w>>8
        return bytes(c)
    lows=[p for p,v in o.fix if v in('LOW',)]; highs=[p for p,v in o.fix if v=='HIGH']
    db=lambda v,n=20:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n)); dw=lambda v,n=10:"".join("\tDW\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
    src=open(HERE+'/chronos.src').read().replace('@NP@','798')
    def asm(k,h):
        c=fin(0,8,k,h); s=src.replace("@CODE@",db(c)).replace("@TUNE@",db(IMG)).replace("@LOWS@",dw([RUN+p for p in lows])).replace("@HIGHS@",dw([RUN+p for p in highs]))
        s=s.replace("@N@","RUN\tEQU\t%d\nCLEN\tEQU\t%d\nTLEN\tEQU\t%d\nTADR\tEQU\t%d\nENTRY\tEQU\t%d\nNLOW\tEQU\t%d\nNHIGH\tEQU\t%d\nLOOPA\tEQU\t%d\n"%(RUN,len(c),len(IMG),B0,mp[LO],len(lows),len(highs),mp[0xF62E])+tables(inside))
        s=s.replace('@TABS@',TABS); return assemble(s)+(s,)
    _,y,_=asm(0,0); b,y,s=asm(y['KCHK'],y['HOOK']); return b
def rip(unpacker,data):
    """runs the game's own unpacker, and picks the player and its music out of the result"""
    global IMG
    z=Z80(); z.m[:16384]=b'\xC9'*16384; z.m[30000:30000+len(data)]=data; z.m[24983:24983+len(unpacker)]=unpacker; z.m[0x5B00]=0x76
    z.go(24983,24980)
    if z.until(0x5B00,limit=60e6) is None: raise SystemExit("Chronos would not unpack")
    IMG=bytes(z.m[0x70E4:0x70E4+0x9AD]+z.m[0xFBE4:0xFBE4+0x1CD]); M[B0:B0+len(IMG)]=IMG
    b=build(); assert 0x100+len(b)<RUN; return b[0xF00:]
