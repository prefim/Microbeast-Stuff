"""Installs everything from the paste files on a fresh machine, and checks each file against ../com"""
from cpm import *
bad=0
for fw in ("flash_v1.6.bin","flash_v1.7.bin","flash_v1.8.bin"):
    all_=sorted(f[:-4] for f in os.listdir(P) if not f[0].isdigit() and f!='GET.txt'); b=load(all_,fw=fw); f=files(b)
    for n in ['GET']+all_:
        c=n[:-3]+'.BT' if n.endswith('-BT') else n+'.COM'; d=open(COM+c,'rb').read(); good=f.get(c)==d+b'\x1a'*(-len(d)%128); bad+=not good; print(fw,'%-13s'%c,'good' if good else 'BAD')
print('ALL GOOD' if not bad else '%d BAD'%bad); sys.exit(bad>0)
