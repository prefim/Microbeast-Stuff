"""Installs everything from the paste files on fresh machines, and checks each file against ../com.
It takes two machines for each firmware version, because it doesn't all fit on one drive"""
from cpm import *
bad=0; names=sorted(f[:-4] for f in os.listdir(P) if not f[0].isdigit() and f!='GET.txt')
for fw in ("flash_v1.6.bin","flash_v1.7.bin","flash_v1.8.bin"):
    for part in (names[::2],names[1::2]):
        b=load(part,fw=fw); f=files(b)
        for n in ['GET']+part:
            c=n[:-3]+'.BT' if n.endswith('-BT') else n+'.COM'; d=open(COM+c,'rb').read(); good=f.get(c)==d+b'\x1a'*(-len(d)%128); bad+=not good; print(fw,'%-13s'%c,'good' if good else 'BAD')
print('ALL GOOD' if not bad else '%d BAD'%bad); sys.exit(bad>0)
