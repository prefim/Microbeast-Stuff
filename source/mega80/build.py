import sys,re; sys.path.insert(0,"../../tools")
from asm80 import assemble
import art,pickle,os
if not os.path.exists("pictures.pkl"): pickle.dump(([art.title(),art.tunnel(),art.plasma(),art.fire(),art.land()],art.gem()),open("pictures.pkl","wb"))
S,(gf,gp,mp)=pickle.load(open("pictures.pkl","rb"))
H,W=art.H,art.W
cells=lambda p:[p[y][x]*16+p[y+1][x] for y in range(0,H,2) for x in range(W)]
db=lambda v,n=20:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
prv=lambda g:g if g==0 else (g-1)//5*5+((g-1)%5-1)%5+1
assert all(prv(k)==v for k,v in mp.items()),mp
o=open("full.asm").read()
msg=("          *** THE FIRST RC2014 MEGADEMO ***      ONE Z80... ONE SERIAL CABLE... NO VIDEO CHIP AT ALL      "
"THE WHOLE SCREEN IS MOVING BUT NOT ONE PIXEL IS BEING REDRAWN      ALL WE SEND IS SIXTEEN NEW COLOURS, OVER AND OVER      "
"BUILT BY HAND IN DECEMBER 2026 BY MAT RECARDO, WITH CODE BY CLAUDE      "
"BUTTONS: 1 SLOWER  2 FASTER  3 REVERSE  8 NEXT      KEYS: + - R  SPACE FOR NEXT  Q TO QUIT      "
"GREETINGS TO EVERYONE WITH A SOLDERING IRON, EVERYONE WHO EVER CYCLED A PALETTE ON AN AMIGA, AND EVERYONE STILL TYPING DIR      ")
o+="MSG:\n"+"".join("\tDB\t'%s'\n"%msg[i:i+60] for i in range(0,len(msg),60))+"\tDB\t0\n"
o+="RBOW:\n"+db([196,202,208,214,220,226,190,154,118,82,46,47,48,49,50,51,45,39,33,63,99,135,171,207,206,205,204,203,197,196])
n=["TI","TU","PL","FI","LA"]; dur=[330,420,420,400,380]
pal=lambda ps:[c for f in ps for rgb in (list(f)+[(0,0,0)]*16)[:16] for c in rgb]
sc="SCENES:\n"; dat=""
for i,(p,ps) in enumerate(S):
    assert all(0<=c<16 for r in p for c in r); sc+=f"\tDW\t{n[i]}PIC,{n[i]}PAL,{n[i]}END,{dur[i]}\n\tDB\t{i},{2 if i==4 else 0}\n"
    dat+=f"{n[i]}PIC:\n"+db(cells(p))+f"{n[i]}PAL:\n"+db(pal(ps),24)+f"{n[i]}END:\n"
sc+="\tDW\tGEPIC,GEPAL,GEEND,170\n\tDB\t5,1\n"
fr=[cells(f) for f in gf[:20]]; c0=[prv(c>>4)*16+prv(c&15) for c in fr[0]]; seq=fr+[c0]; D=[]; est=[]
for a,b in zip(seq,seq[1:]):
    e=0
    for r in range(23):
        x=0
        while x<80:
            if a[r*80+x]==b[r*80+x]: x+=1; continue
            end=x; k=x
            while k<80 and k-end<=2:
                if a[r*80+k]!=b[r*80+k]: end=k
                k+=1
            run=b[r*80+x:r*80+end+1]; D+=[r+1,x+1,len(run)]+run; e+=8
            for u,v in zip([None]+run,run): e+=3+(0 if u==v else 9)
            x=end+1
    D.append(0); est.append(e)
dat+="GEPIC:\n"+db(fr[0])+"GEPAL:\n"+db(pal(gp),24)+"GEEND:\nDELTAS:\n"+db(D)
o+=sc+dat+"OLDSP:\tDS\t2\n\tDS\t200\nSTACK:\tDS\t1\n\tEND\t100H\n"
b,s=assemble(o); open("MEGA80.COM","wb").write(b); open("MEGA80.ASM","w",newline="").write(o.replace("\n","\r\n"))
print("COM",len(b),"top",hex(s["STACK"]),"deltas",len(D),"gem bytes/frame",sum(est)//20,"code",s["MSG"]-256)
for i,(p,_) in enumerate(S):
    t=0;last=None
    for c in cells(p): t+=3+(0 if c==last else 9); last=c
    print(n[i],"picture",t,"bytes %.1fs"%(t/11520))
