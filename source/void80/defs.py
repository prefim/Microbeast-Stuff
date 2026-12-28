import math
from models import MODELS,hull
G={}
for n in "qx qy tx ty tz m0 m1 m2 m3 m4 m5 m6 m7 m8 roll pitch yaw speed shield energy heat kills cash level note told foe zap bt bx by hitat flash tick plz want missiles fuel cur dest docked jump mt mb laser cooler boost autodock tale job jobat offer offat news paid boss lock ci cw chk lastb hold used hk hn hr hf hc hl".split(): G[n]="W"
for n in "ha hb1 hy polc".split(): G[n]="B"
RAM={"ox":("W",4),"oy":("W",4),"oz":("W",4),"nx":("W",5),"ny":("W",5),"nz":("W",5),"rx":("W",5),"ry":("W",5),"rz":("W",5),"typ":("B",4),"ene":("W",4),"ovel":("W",4),"flee":("W",4),"dead":("W",4),"done":("W",4),
 "sx":("W",10),"sy":("W",10),"sz":("W",10),"vz":("W",24),"wx":("W",24),"wy":("W",24),"ex":("W",28),"ey":("W",28),"cd":("W",12),"pr":("W",8),"stk":("W",8),"own":("W",8),"pxa":("W",10),"pya":("W",10),"hb":("B",8),"bp":("W",4),"bk":("B",4),"vb":("B",1360),"sb":("B",1360)}
R={k:("S" if k[0]=="M" and k!="M" else "B",[]) for k in("MX","MY","MZ")}
R.update(FX=("S",[]),FY=("S",[]),FZ=("S",[]),FD=("B",[]),FI=("W",[]),FK=("B",[]),FC=("B",[]),FL=("B",[]),VS=("W",[]),VN=("W",[]),FS=("W",[]),FN=("W",[]))
for n,V in MODELS:
    R["VS"][1].append(len(R["MX"][1])); R["VN"][1].append(len(V))
    for v in V:
        for k,a in zip(("MX","MY","MZ"),v): R[k][1].append(a)
    H=hull(V); R["FS"][1].append(len(R["FX"][1])); R["FN"][1].append(len(H))
    for on,nm,d in H:
        for k,a in zip(("FX","FY","FZ"),nm): R[k][1].append(round(a*127))
        R["FD"][1].append(round(d)); R["FI"][1].append(len(R["FL"][1])); R["FK"][1].append(len(on)); R["FL"][1].extend(on)
        eng=n in("kestrel","shrike") and nm[2]<-.9
        dock=n=="station" and nm[2]>.99
        R["FC"][1].append(187 if eng else 255 if dock else 0)
assert max(R["FK"][1])<=9
R["LV"]=("B",[0x11,0x11,0x11,0x11,0x11,0x12,0x22,0x22,0x23,0x33,0x33,0x34,0x44,0x45,0x55,0x55])
R["SCL"]=("W",[2,1,1,0]); R["RAMP"]=("W",[85,0,85,0]); R["FAR"]=("W",[14000,5200,5200,9000]); R["BC"]=("B",[51,196,250,51])
R["RECZ"]=("B",[0]*128+[63*256//z for z in range(128,256)])
hw=[round(math.sqrt(9.4**2-i*i)) for i in range(-9,10)]; R["HW"]=("W",hw); R["HT"]=("W",[round(h*2*.62) for h in hw])
R["BURN"]=("B",[6,6,6,1,1,1,1,2,2,2,3,2,4,3,4,5,4,7,7,7]); R["SCANL"]=("B",[128,192,96,48,24,12,6,3,1,3,6,12,24,48,96,192])
R["ROK"]=("B",[0x11,0x11,0x11,0x11,0x16,0x16,0x66,0x62,0x62,0x22,0x22,0x27,0x27,0x77,0x73,0x83]); R["TALE"]=("W",[3,5,4,6,8,99,11,99]); R["CHASE"]=("B",[24,36,66,129]); R["ABC"]=("B",[ord(c) for c in "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"]); R["GUN"]=("W",[3,5,9])
R["SPX"]=("W",[8,20,16,32,38,30,50,52,46,64,62,68]); R["SPY"]=("W",[9,5,15,10,4,17,12,6,18,9,16,3])
R["ECO"]=("W",[0,0,1,3,2,1,3,2,0,2,1,0]); R["DNG"]=("W",[1,2,3,2,3,4,3,6,5,5,8,7])
R["BASEP"]=("W",[14,28,20,44,70,90,130,180])
R["ADJ"]=("W",[-7,5,4,7, -12,14,4,8, 8,-9,8,3, 6,-14,-4,10, 20,16,-22,-6, 18,24,4,-26, 36,26,10,-40, 30,-46,10,28])
ARR={k:v[0] for k,v in {**RAM,**R}.items()}
B1=dict(rnd="RND",putch="PUTCH",ink="INK",pap="PAP",num="NUM",num2="NUM2",outp="OUTP"); B2=dict(fmul="FMUL",mulsh="MULSH",poly="POLY",at="AT")
B0=dict(clr="CLR",span="SPAN",flush="FLUSH",key="KEY",inp="INP",stir="STIR")
