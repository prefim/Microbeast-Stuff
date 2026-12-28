"""Boots the MicroBeast firmware into CP/M, installs GET the way a person would, and loads programs with it"""
from beast import *
import sys
sys.path.insert(0,H+'/../tools'); from beastpack import pack
import asm80
P=H+'/../paste/'; COM=H+'/../com/'
def boot(fw="flash_v1.8.bin"):
    b=Beast(fw); b.run(3500)
    for k in ('\r','\r','DOWN','\r'): b.key(k); b.run(3000)      # older firmware is slower to reach its menu
    b.out(); return b
def settle(b,ms=1500,mx=300000):
    """waits until everything sent has gone, and then a bit more"""
    t=L.b_ms()
    while L.b_pending() and L.b_ms()-t<mx: b.run(500)
    b.run(ms)
def files(b):
    """what is on drive B, straight from the RAM disk"""
    base=5*16384; r={}
    for i in range(64):
        e=b.mem(base+2*26*128+32*i,32)
        if e[0]<16: n=bytes(c&127 for c in e[1:12]).decode(); r.setdefault(n,{})[e[12]]=(e[15],[x for x in e[16:32] if x])
    o={}
    for n,x in r.items():
        d=b""
        for k in sorted(x): rc,bl=x[k]; t=b"".join(b.mem(base+2*26*128+1024*q,1024) for q in bl); d+=t[:rc*128]
        o[n[:8].strip()+'.'+n[8:].strip()]=d
    return o
def paste(b,name): b.send(open(P+name,newline='').read())
def fresh(fw="flash_v1.8.bin"):
    """a machine with only GET on it, installed from the two paste files"""
    b=boot(fw); b.kbd("stat con:=tty:\r"); b.run(1500); b.send("B:\r"); b.run(1500)
    paste(b,'1-GET-FIRST.txt'); settle(b,3000); paste(b,'2-GET-SECOND.txt'); settle(b,3000); b.out(); return b
def load(names,fast=False,fw="flash_v1.8.bin"):
    b=fresh(fw); b.send("GET\r"); b.run(1000)
    for n in names: paste(b,n+'.txt'); settle(b,2500)
    b.send("\x1b"); b.run(500); b.out()
    if fast: b.send("BAUD\r"); b.run(2500); b.out(); L.b_term(1); b.send("\r"); b.run(800); b.out()
    return b
class Vars:
    """the program's own variables, by name, from its listing in ../asm"""
    def __init__(s,b,prog): s.b=b; s.y=asm80.assemble(open(H+'/../asm/%s.ASM'%prog,encoding='latin1',newline='').read())[1]
    def at(s,n): a=s.y[n] if isinstance(n,str) else n; return (a>>14)*16384+(a&16383)
    def byte(s,n,k=0): return s.b.mem(s.at(n)+k)[0]
    def word(s,n): a,c=s.b.mem(s.at(n),2); return a|c<<8
    def poke(s,n,v,k=0):
        r=L.b_ram(); a=s.at(n)+2*k; r[a]=v&255; r[a+1]=v>>8&255
