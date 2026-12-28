"""our own ships, as convex solids; faces come from the hull so they are always closed"""
import itertools,math,random
def hull(V):
    F={}
    for a,b,c in itertools.combinations(range(len(V)),3):
        A,B,C=V[a],V[b],V[c]; u=[B[i]-A[i] for i in range(3)]; w=[C[i]-A[i] for i in range(3)]
        n=(u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]); l=math.sqrt(sum(k*k for k in n))
        if l<1e-6: continue
        n=[k/l for k in n]; d=sum(n[i]*A[i] for i in range(3)); s=[sum(n[i]*v[i] for i in range(3))-d for v in V]
        if max(s)>.6 and min(s)<-.6: continue
        if max(s)>.6: n=[-k for k in n]; d=-d; s=[-k for k in s]
        on=tuple(i for i,k in enumerate(s) if abs(k)<=.6)
        if len(on)>=3: F.setdefault(on,(n,d))
    out=[]
    for on,(n,d) in F.items():
        if any(set(on)<set(o) for o in F): continue
        c=[sum(V[i][k] for i in on)/len(on) for k in range(3)]; u=[V[on[0]][k]-c[k] for k in range(3)]; w=(n[1]*u[2]-n[2]*u[1],n[2]*u[0]-n[0]*u[2],n[0]*u[1]-n[1]*u[0])
        ang=lambda i:math.atan2(sum((V[i][k]-c[k])*w[k] for k in range(3)),sum((V[i][k]-c[k])*u[k] for k in range(3)))
        out.append((sorted(on,key=ang),n,d))
    return out
kestrel=[(0,4,112),(66,-6,-20),(-66,-6,-20),(84,2,-64),(-84,2,-64),(0,30,-26),(26,22,-72),(-26,22,-72),(30,-20,-72),(-30,-20,-72),(0,-24,10)]
shrike=[(0,0,84),(58,0,-44),(-58,0,-44),(0,26,-40),(0,-26,-40),(0,0,-58)]
r=random.Random(5); rock=[]
for i in range(12):
    z=1-2*(i+.5)/12; a=i*2.39996; q=math.sqrt(1-z*z); k=r.uniform(66,108); rock.append((round(k*q*math.cos(a)),round(k*q*math.sin(a)),round(k*z)))
st=[]
for z,q in((78,52),(30,96),(-30,96),(-78,52)): st+=[(round(q*math.cos(math.pi*k/3)),round(q*math.sin(math.pi*k/3)),z) for k in range(6)]
MODELS=[("station",st),("shrike",shrike),("rock",rock),("kestrel",kestrel)]
if __name__=="__main__":
    for n,V in MODELS:
        H=hull(V); assert max(math.dist(v,(0,0,0)) for v in V)<=127; E=sum(len(f[0]) for f in H)//2
        print(n,"verts",len(V),"faces",len(H),"euler",len({i for f in H for i in f[0]})-E+len(H))
