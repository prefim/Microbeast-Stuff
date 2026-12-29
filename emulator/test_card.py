"""Checks CFDRIVE on an emulated CompactFlash card that answers too early and reports errors.
Each program is sent to the card with GET, then read back from the card and compared"""
from cpm import *
import ctypes as C
def card_files(img,d):
    """what is on the card's drive d (0 is the RC2014's A:)"""
    base=d*8*2**20+(16384 if d==0 else 0); o={}
    for i in range(512):
        e=img[base+32*i:base+32*i+32]
        if e[0]<16:
            n=bytes(c&127 for c in e[1:12]).decode('latin1'); x=(e[12]&31)|e[14]<<5
            o.setdefault(n[:8].strip()+'.'+n[8:].strip(),{})[x>>1]=b''.join(bytes(img[base+4096*k:base+4096*k+4096]) for k in (e[j]|e[j+1]<<8 for j in range(16,32,2)) if k)[:((x&1)*128+e[15])*128]
    return {n:b''.join(p[k] for k in sorted(p)) for n,p in o.items()}
bad=0; names=('CLOCK','CHESS','ROADHOG','COPY')
for fw,early,errors in (("flash_v1.6.bin",0,0),("flash_v1.7.bin",53,0),("flash_v1.8.bin",61,37)):
    img=bytearray(b'\xe5')*(4*8*2**20); mem=(C.c_uint8*len(img)).from_buffer(img); b=load(['CFTEST','CFDRIVE'],fw=fw)
    L.b_cf(mem,len(img),0x30,250880,0); L.b_cflate(early); b.send('CFTEST\r'); b.run(15000); o=b.out().decode('latin1'); ok='wiring is good' in o and 'all the same' in o and L.b_cfwrites()==0
    L.b_cfrw(1,errors); b.send('CFDRIVE\r'); b.run(2500); ok&=b'Ready. Drives C: to P:' in b.out()
    b.send('D:\r'); b.run(1500); b.send('B:GET\r'); b.run(1500)
    for n in names: paste(b,n+'.txt'); settle(b,3000)
    b.send('\x1b'); b.run(800); b.send('DIR\r'); b.run(2500); f=card_files(img,1)
    for n in names: d=open(COM+n+'.COM','rb').read(); ok&=f.get(n+'.COM')==d+b'\x1a'*(-len(d)%128)
    bad+=not ok; print(fw,'card' if not early else 'awkward card','good' if ok else 'BAD'); L.b_cf(None,0,-1,0,0); L.b_cflate(0)
print('ALL GOOD' if not bad else '%d BAD'%bad); sys.exit(bad>0)
