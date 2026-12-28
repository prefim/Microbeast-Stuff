"""Where each game keeps its music player, and how to follow it. Each recorder returns a list of ticks:
(start of the sound loop, end of it, turns of the loop, (period, width) for each voice, drum clicks), timed in 3.5MHz clocks"""
from z80 import Z80
# A few bytes of the Spectrum ROM, which these players use as random numbers for their drums. (C) Amstrad
ROM={0:"F3AF11FFFFC3CB112A5D5C225F5C1843C3F215FFFFFFFFFF2A5D5C7ECD7D00D0CD740018F7FFFFFF",
 0x3E8:"097AB32809794D1BDDE94D0CDDE9FBC9EF3127C00334EC6C981FF504A10F",0x7D0:"66FBDD5E0BDD560C7CB5280DED5238262807DD7E00FE03201D"}
def blocks(d):
    """the data blocks of a .tap or .tzx file, without flag and checksum"""
    o=[]; w=lambda i,n=2:int.from_bytes(d[i:i+n],'little'); i=0
    if d[:7]!=b'ZXTape!':
        while i+2<len(d): n=w(i); o.append(d[i+3:i+1+n]); i+=2+n
        return o
    i=10; size={0x12:4,0x20:2,0x22:0,0x23:2,0x24:2,0x25:0,0x27:0,0x2A:4,0x2B:5,0x34:8,0x5A:9}
    while i<len(d):
        t=d[i]; i+=1
        if t==0x10: n=w(i+2); o.append(d[i+5:i+3+n]); i+=4+n
        elif t==0x11: n=w(i+15,3); o.append(d[i+19:i+17+n]); i+=18+n
        elif t==0x14: n=w(i+7,3); o.append(d[i+11:i+9+n]); i+=10+n
        elif t in size: i+=size[t]
        elif t==0x13: i+=1+2*d[i]
        elif t==0x15: i+=8+w(i+5,3)
        elif t in(0x18,0x19): i+=4+w(i,4)
        elif t in(0x21,0x30): i+=1+d[i]
        elif t==0x26: i+=2+2*w(i)
        elif t in(0x28,0x32): i+=2+w(i)
        elif t==0x31: i+=2+d[i+1]
        elif t==0x33: i+=1+3*d[i]
        elif t==0x35: i+=20+w(i+16,4)
        else: raise SystemExit("This .tzx file has a kind of block I don't know: %02X"%t)
    return o
def machine(parts):
    z=Z80(); z.m[:16384]=b'\xC9'*16384
    for a,h in ROM.items(): b=bytes.fromhex(h); z.m[a:a+len(b)]=b
    for a,d in parts: d=d[:65536-a]; z.m[a:a+len(d)]=d
    z.m[0x5B00]=0x76; return z
def fired(c,p,n):
    """a counter starting at c, reloaded with p, over n turns: how many times it reached zero, and where it ends up"""
    c=c or 256; p=p or 256
    if c>n: return 0,(c-n)&255
    k=(n-c)//p+1; return k,(c+k*p-n)&255
W=lambda v:v or 256
# ---- Tim Follin's three players. The sound loop is worked out instead of run, which is what makes this quick
def loop_agentx(z):
    m,r=z.m,z.r; t=7+256*90-5+128*14
    for reg,per,on,off in((1,0xF20F,0xF211,0xF21B),(2,0xF228,0xF22A,0xF234),(3,0xF241,0xF243,0xF24D),(4,0xF25A,0xF25C,0xF266)):
        k,r[reg]=fired(r[reg],m[per],256); t+=k*(54+14*(W(m[on])+W(m[off])))
    if m[0xF500]==0x2D: k,r[5]=fired(r[5],m[0xF509],128); t+=k*(67+14*(W(m[0xF50B])+W(m[0xF515])))
    r[0]=0; z.pc=0xF273; return t,256
def loop_agentx2(z):
    m,r=z.m,z.r; first=W(m[0x872E]); m[0x872E]=0; n=first+1024; t=24+5*(5+10)-0
    t=7+4+13+4*17+4+5*10+n*(5*11+8+13)-5*5; r[1]=r[1]     # INC C before the last time round is below
    # voice C: four passes, one added, then the fifth
    p=m[0x879D]; k1,c=fired(r[1],p,n-256); c=(c+1)&255; k2,r[1]=fired(c,p,256); t+=(k1+k2)*(69+14*(W(m[0x87A3])+W(m[0x87AC])))
    for reg,per,on,off in((2,0x8785,0x878B,0x8794),(3,0x876D,0x8773,0x877C),(4,0x8755,0x875B,0x8764)):
        k,r[reg]=fired(r[reg],m[per],n); t+=k*(69+14*(W(m[on])+W(m[off])))
    k,r[5]=fired(r[5],m[0x870B],n); q=m[0x870D]; hit=(q+k)//4-q//4; m[0x870D]=(q+k)&3
    t+=k*(5+7+7+4+7+13+10)+hit*(7+11+7+4+11+7+10+14*(W(m[0x871C])+W(m[0x8725]))); r[0]=0; z.pc=0x84B3; z.sp=(z.sp+2)&65535; return t,n
def loop_future(z):
    m,r=z.m,z.r; t=7+256*69-5
    k,r[1]=fired(r[1],m[0xACE7],256); t+=k*(57+14*(W(m[0xACED])+W(m[0xACF7])))
    for reg,per in((2,0xAD01),(3,0xAD0A)): k,r[reg]=fired(r[reg],m[per],256); t+=k*(84+14*(W(m[0xAD27])+W(m[0xAD31])))
    k,r[5]=fired(r[5],m[0xAD13],256); q=m[0xAD15]; hit=k-((q+k)//4-q//4); m[0xAD15]=(q+k)&3
    t+=k*(7+7+4+7+13+10)+hit*(7+60+14*(W(m[0xAD3C])+W(m[0xAD46]))); r[0]=0; z.pc=0xAD21; return t,256
def follin(z,go,enter,loop,voices,mute=None,done=None,tell=None):
    z.go(go,0x5000); z.r[2]=z.r[3]=0; z.t=0; o=[]; m=z.m
    while z.until(enter,0x5B00)==enter:
        ck,z.clicks=z.clicks if o else [],[]; a=z.t; f=[]
        for per,on,k in voices: f+=[m[per]*k,m[on]]
        if mute and m[mute]: f[1::2]=[0]*len(voices)
        t,n=loop(z); z.t+=t; z.last=16 if loop is loop_future or loop is loop_agentx else 0
        o.append((a,z.t,n,tuple(f),ck))
        if tell and len(o)%500==0: tell(z.t/3.5e6)
        if done and done(o): break
    return o
def drumsolo_over(o): return len(o)>1 and all(w==0 for w in o[-2][3][1::2]) and any(o[-1][3][1::2])
def agentx(p,tell): return follin(machine(p),0xF03C,0xF205,loop_agentx,[(0xF20F,0xF211,1),(0xF228,0xF22A,1),(0xF241,0xF243,1),(0xF25A,0xF25C,1),(0xF509,0xF50B,2)],tell=tell)
def agentx2(p,tell):
    z=machine(p); z.m[0x8000:0x91A8]=z.m[0x680E:0x680E+0x11A8]       # the game moves its player before using it
    return follin(z,0x8000,0x872D,loop_agentx2,[(0x879D,0x87A3,1),(0x8785,0x878B,1),(0x876D,0x8773,1),(0x8755,0x875B,1),(0x870B,0x871C,4)],tell=tell)
def future(p,tell): return follin(machine(p),0xAA50,0xACE0,loop_future,[(0xACE7,0xACED,1),(0xAD01,0xAD27,1),(0xAD0A,0xAD27,1),(0xAD13,0xAD3C,1)],mute=0xAE87,done=drumsolo_over,tell=tell)[:-1]
# ---- David Whittaker's: the notes change under a 50Hz interrupt while the loop runs
def trantor(p,tell):
    z=machine(p); m=z.m; d=m[0xA92E:0xB030]; m[0xC3A0:0xC3A0+len(d)]=d          # where the game puts it before playing
    m[0xFD00:0xFE01]=b'\xFE'*257; m[0xC4AC:0xC4AF]=b'\0\0\0'
    z.go(0xC3A0,0x75FE+2); z.i=0xFD; z.im=2; z.nextint=69888; o=[]; b=None
    while 1:
        if z.until(0xC49E,limit=400000) is None: raise SystemExit("Trantor's player stopped answering")
        now=z.t
        if o: o[-1]=(o[-1][0],now,0,o[-1][1],o[-1][2]); 
        if len(o)==9298: return o
        z.clicks=[]; z.until(z.rw(z.sp)); f=(m[0xC439],m[0xC444] if m[0xC440]&16 else 0,m[0xC488],m[0xC493] if m[0xC48F]&16 else 0)
        o.append((z.t,f,z.clicks)); z.clicks=[]
        # each time round takes 180 clocks unless a voice clicks, so the quiet ones can be skipped. Where the interrupt
        # lands in the loop matters: it decides whether the notes fade on that tick
        r=z.r
        while z.t<z.nextint-900:
            z.until(0xC3FA)
            if z.t>=z.nextint-900: break
            if r[0] and r[1] and not r[6]&1:
                k=min((r[2] or 256)-1,(r[3] or 256)-1,(z.nextint-900-z.t)//180)
                if k>0: z.t+=180*k; r[2]=(r[2]-k)&255; r[3]=(r[3]-k)&255
            z.step()
        z.clicks=[]
        if len(o)%200==0: tell(z.t/3.5e6)
# ---- Stainless Steel: a plain list of length, note, note
def steel(p,tell):
    m=machine(p).m; a=0xE3C4; t=0; o=[]; T=lambda n:256-m[0xE7C3+n]
    while m[a]:
        h=m[a]; e=t+h*256*96+57+h; parts=max(1,round(h/5)); w=(e-t)/parts
        for i in range(parts): o.append((t+w*i,t+w*(i+1),h*256/parts,(2*T(m[a+1]),1,2*T(m[a+2]),1),[]))
        t=e+255; a+=3
    return o
