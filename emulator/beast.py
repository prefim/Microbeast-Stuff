import ctypes as C,re,os
H=os.path.dirname(os.path.abspath(__file__)); L=C.CDLL(H+"/libbeast.so")
L.b_ram.restype=C.POINTER(C.c_uint8); L.b_ms.restype=C.c_double; L.b_run.argtypes=[C.c_double]; L.b_over.restype=L.b_bad.restype=C.c_long
FW=H+"/third_party/MicroBeast/firmware/"
KEYS=["vcxz","gfdsa","trewq","54321","67890","yuiop:","hjkl.\r","bnm "]
K={c:(r,i) for r,s in enumerate(KEYS) for i,c in enumerate(s)}
K.update(CTRL=(0,4),SHIFT=(1,5),DOWN=(2,5),UP=(3,5),DEL=(4,5),LEFT=(7,4),RIGHT=(7,5))
SH={':':';'}; CT={'=':'o','-':'p','+':'i','/':'m','\\':'b','<':'j','>':'l','@':'k'}
FONT={}
for m,c in re.findall(r"\.dw\s+([0-9a-f]+)h\s*;\s?(.)",open(FW+"beastos/font.asm").read()): FONT.setdefault(int(m,16),c)
FONT[0]=' '
class Beast:
    def __init__(s,fw="flash_v1.8.bin"):
        L.b_init(); L.b_reset(); L.b_term(6); d=open(FW+"build/"+fw,"rb").read(); L.b_rom(d,len(d),0); s.log=b""
    def run(s,ms): L.b_run(ms); return s
    def out(s):
        b=(C.c_uint8*400000)(); n=L.b_recv(b,400000); r=bytes(b[:n]); s.log+=r; return r
    def key(s,*k):
        for x in k: L.b_key(*K[x],1)
        s.run(60)
        for x in k: L.b_key(*K[x],0)
        s.run(60)
    def kbd(s,t):
        for c in t:
            if c in CT: s.key('CTRL',CT[c])
            elif c.isupper(): s.key(c.lower())
            else: s.key(c)
    def send(s,b): b=b.encode('latin1') if isinstance(b,str) else b; L.b_send(b,len(b))
    def led(s):
        g=(C.c_uint16*24)(); b=(C.c_uint8*24)(); L.b_led(g,b); return "".join(FONT.get(x,'?') for x in g)
    def segs(s):
        g=(C.c_uint16*24)(); b=(C.c_uint8*24)(); L.b_led(g,b); return list(g),list(b)
    def bright(s):
        """the brightness of every stroke: 24 characters of 16"""
        b=(C.c_uint8*384)(); L.b_bri(b); return [list(b[16*i:16*i+16]) for i in range(24)]
    def mem(s,a,n=1): r=L.b_ram(); return bytes(r[a+i] for i in range(n))
    def spk(s):
        o=(C.c_double*20000)(); n=L.b_spk(o,20000); return list(o[:n])
