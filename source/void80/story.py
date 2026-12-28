from sim import *
from PIL import Image
m=M(9); g=m.g; t=Term(); shots=[]; S=[0]
def snap(name):
    o=b"".join(m.out); m.out.clear(); t.feed(o); shots.append((name,t.img()))
def tick(m,g):
    S[0]+=1; o=m.frames[-1][0]; m.frames[:]=[1]; t.feed(o)
m.onframe=tick
g["blank"](); g["newgame"](); g["market"]()
path=[3,5,4,6,8,7,11]; tr=[]
g["arrived"](); 
for i,c in enumerate(path):
    if c==7:
        # the boss fight, with a decent ship
        g["cur"]=g["dest"]=7; g["laser"]=2; g["cooler"]=g["boost"]=1; g["missiles"]=2; g["cockpit"](); g["space"](1); assert g["boss"]==1
        n=0; g["shield"]=g["energy"]=64; g["heat"]=0; leds=set(); g["dead"][1]=1; seen=0
        real=g["key"]; st={"done":0}
        def pilot():
            if m.keys: return m.keys.pop(0)
            return 0
        g["key"]=pilot; fr=[0]
        def tk(m,g):
            fr[0]+=1; tick(m,g); leds.add(g.get("_led"))
            if g["told"]==16 and not any(a=="boss" for a,_ in shots): shots.append(("boss",t.img()))
            if g["boss"]==0 and fr[0]>20 or fr[0]>1500: st["done"]=1; raise Stop
            g["energy"]=max(g["energy"],40)
            if g["dists"](0)<3000: g["oz"][0]=9000
            if g["dead"][1]: return
            x,y,z=g["ox"][1],g["oy"][1],g["oz"][1]; q=150+(z>>4)
            if z>0 and abs(x)<q and abs(y)<q and g["heat"]<50: m.keys.append(32)
            if fr[0]%40==0 and g["missiles"]: m.keys.append(77)
            if fr[0]%2: return
            if z<0 or abs(y)>max(z,1)//14: m.keys.append(2 if y>=0 else 1)
            if abs(x)>max(z,1)//14: m.keys.append(3 if (x>0)==(y>=0) else 4)
        m.onframe=tk
        sp=g["space"]; g["space"]=lambda k:None; tn=g["tunnel"]; g["tunnel"]=lambda n:None
        try: g["fly"]()
        except Stop: pass
        g["space"]=sp; g["tunnel"]=tn; g["key"]=real; m.onframe=tick; m.keys=[]
        tr.append(("boss beaten after",fr[0],"tale",g["tale"],"red alert seen",255 in leds and 0 in leds)); continue
    g["cur"]=c; a=g["cash"]; g["arrived"](); tr.append((c,"tale",g["tale"],"+",g["cash"]-a))
    m.keys=[65,32] if i==1 else [32]; g["jobs"]()
    if i in(0,1,6): snap("jobs%d"%i)
# jobs pay
g["job"]=1; g["jobat"]=4; g["cur"]=4; a=g["cash"]; g["arrived"](); tr.append(("delivery paid",g["cash"]-a,"job",g["job"]))
g["job"]=2; g["jobat"]=7; g["cur"]=7; g["level"]=6; g["bagged"](2); assert g["job"]==3; g["cur"]=2; a=g["cash"]; g["arrived"](); tr.append(("bounty paid",g["cash"]-a))
m.keys=[65]; g["save"](); snap("save")
m.keys=[ord("K"),ord("7"),ord("Q"),13]; g["load"](); snap("load"); g["lobby"](); snap("lobby")
print(*tr,sep="\n")
o=Image.new("RGB",(1290,394*4),(60,60,60))
for i,(n,s) in enumerate(shots[:8]): o.paste(s,((i%2)*650,(i//2)*394))
o.save("t9.png"); print([n for n,_ in shots])
