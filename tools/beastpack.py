#!/usr/bin/env python3
"""beastpack.py - turn a file into text to paste into GET on the MicroBeast.
   python beastpack.py PROG.COM [more files]      makes PROG.txt beside each"""
import sys,os,re
def pack(name,d):
    d+=b"\x1a"*(-len(d)%128); s=0
    for b in d: s=((s<<1|s>>15)&65535)+b&65535
    e=d+b"\0"*(-len(d)%3); t="".join(chr(48+(v>>k&63)) for i in range(0,len(e),3) for v in [e[i]<<16|e[i+1]<<8|e[i+2]] for k in (18,12,6,0))
    t=t[:(len(d)*4+2)//3]
    return "[%s]\r\n%s\r\n!%04X%04X\r\n"%(name,"\r\n".join(t[i:i+76] for i in range(0,len(t),76)),len(d),s)
if __name__=="__main__":
    for f in sys.argv[1:]:
        n=os.path.basename(f).upper()
        if not re.fullmatch(r"[A-Z0-9$#@_-]{1,8}(\.[A-Z0-9$#@_-]{1,3})?",n): print("Skipped, needs an 8.3 name:",f); continue
        o=os.path.splitext(f)[0]+".txt"; open(o,"w",newline="").write(pack(n,open(f,"rb").read())); print("Made",o)
