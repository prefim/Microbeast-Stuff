"""How long each sound lasts, measured from Flite saying ordinary sentences: any plain English text will do"""
import re,subprocess,collections,random,numpy as np,json
import sys; t=open(sys.argv[1],errors='ignore').read()
S=[s for s in re.findall(r"[A-Z][a-z]+(?: [a-z]+,?){4,14}\.",re.sub(r'\s+',' ',t))]; random.seed(1); S=random.sample(S,min(500,len(S))); open('sent.txt','w').write("\n".join(S)); print(len(S),S[:3])
o=subprocess.run(['./dump','text','sent.txt'],stdout=subprocess.PIPE).stdout.decode(); D=collections.defaultdict(list); F=[]
for u in o.split('U ')[1:]:
    seg=[l.split() for l in u.split('\n') if l[:2]=='S ']; t=0
    for i,s in enumerate(seg):
        d=float(s[2])-t; t=float(s[2]); fin=s[5]>='3' and s[1]!='pau'; D[s[1],s[3]!='0' ,fin].append(d)
    f0=[tuple(map(float,l.split()[1:])) for l in u.split('\n') if l[:2]=='F ']; F.append((t,f0))
P=sorted({k[0] for k in D}); 
R={}
for p in P:
    r=[(np.mean(D[p,s,f])*1000 if len(D[p,s,f])>3 else 0,len(D[p,s,f])) for s in(0,1) for f in(0,1)]; R[p]=[round(x[0]) for x in r]; print(p,[f"{a:.0f}({n})" for a,n in r])
json.dump(R,open('dur.json','w'))
