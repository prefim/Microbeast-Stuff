"""Puts the speech library into a program. The source uses @PAGES@ near its start (at 200H), @SPEECH@ in its code,
@SPEECHVAR@ in its variables, all below 4000H, and @SOUNDS@ after them"""
import os,sys,math
H=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[H,H+'/../../tools',H+'/../spell']
from asm80 import assemble; from chiptables import EN,PT,KT
db=lambda v,n=24:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n)); dw=lambda v,n=12:"".join("\tDW\t"+",".join(str(x&65535) for x in v[i:i+n])+"\n" for i in range(0,len(v),n))
def tab(gain,dead):
    o=[]
    for i in range(256):
        x=i-256 if i>127 else i; a=max(0,abs(x)-dead)*gain; v=round(127*math.tanh(a/127)) if gain>1 else min(127,a); o.append(128+(v if x>=0 else -v))
    return o
def engine():
    st=""
    for j in range(9,-1,-1): st+="SG%d:\tLXI\tH,4000H\n\tSUB\tM\n\tMOV\tC,L\n\tMOV\tL,A\n\tMOV\tB,A\n\tMOV\tA,C\n\tADD\tM\n\tSTA\t%s+1\n\tMOV\tA,B\n"%(j,"SG%d"%(j+1) if j<9 else "DUMMY")
    R={"STAGES":st,"ZERO":"".join("\tSTA\tSG%d+1\n"%j for j in range(10)),"PATCH":"".join("\tLXI\tD,SG%d\n\tCALL\tSETK\n"%j for j in range(10)),"SDA":"\tMOV\tA,E\n\tADD\tC\n\tMOV\tE,A\n\tSBB\tA\n\tANI\t8\n\tORA\tD\n\tOUT\t24H\n"*12,"SDB":"\tMOV\tA,E\n\tADD\tC\n\tMOV\tE,A\n\tSBB\tA\n\tANI\t8\n\tORA\tD\n\tOUT\t24H\n"*11,"SD1":"\tMOV\tA,E\n\tADD\tC\n\tMOV\tE,A\n\tSBB\tA\n\tANI\t8\n\tORA\tD\n\tOUT\t24H\n"*1}
    t=open(H+'/speech.inc').read()
    for k,v in R.items(): t=t.replace("@%s@"%k,v)
    return t+"DUMMY:\tDS\t2\nENT:"+db(EN)+"PITT:"+db(PT)+"KBITS:\tDB\t5,5,4,4,4,4,4,3,3,3,0\nKTAB:\n"+"".join(dw([k*32 for k in KT[j]]) for j in range(10))
def voice(f):
    V=[l.split() for l in open(f) if l[0]!='#']; return [(n,int(g),int(k),h) for n,g,k,h in V]
def sounds(V): return "SOUNDS:\n"+"".join("\tDW\tVS%d\n"%i for i in range(len(V)))+"".join("; %s\nVS%d:\tDB\t%d,%d\n"%(n,i,g,k)+db(list(bytes.fromhex(h))) for i,(n,g,k,h) in enumerate(V))
def buildsay(src,data,out):
    """SAY has its own way of choosing the frames, NEXTF, and may be bigger, as its data is only looked at with normal memory in place"""
    o="TPAGE\tEQU\t36H\nBPAGE\tEQU\t38H\nWIN\tEQU\t4000H\nFULL\tEQU\t7F48H\n"+src; e=engine(); a=e.index("; SAY A LIST OF SOUNDS WITH NO GAPS"); b=e.index("PLAYQ:"); c=e.index("; SAY ONE SOUND, A"); d=e.index("FRAME:"); p=e.index("; READ ONE FRAME OF THE CHIP'S FORMAT"); q=e.index("; PLAY THE PIECE AT DE")
    e=e[:a]+e[b:c]+e[d:p].replace("CALL\tPARSE","CALL\tNEXTF")+e[q:e.index("ENT:")]; z="".join("\tSTA\tSG%d+1\n"%j for j in range(10))
    e=e.replace('CPI\tLTB/256+3','CPI\tLTB/256+2').replace('MVI\tA,4\n; CHOOSE','MVI\tA,3\n; CHOOSE'); R=dict(PAGES=PAGES(((1,0),(6,0),(12,1),(32,1))),ZERO=z,SPEECH=e,SPEECHVAR=open(H+'/speechvar.inc').read(),IO=open(H+'/../common/BEASTIO.INC').read(),DATA=data)
    for k,v in R.items(): assert "@%s@"%k in o,k; o=o.replace("@%s@"%k,v)
    b,y=assemble(o); assert all(y[k]&255==0 for k in('SCR','CHP','NOI','LTB')) and y['ENDS0']<0x4000 and 0x100+len(b)<0xD000,(hex(y['ENDS0']),len(b))
    open(H+'/../out/%s.COM'%out,'wb').write(b); open(H+'/../out/%s.ASM'%out,'w',newline='').write(o.replace('\n','\r\n')); print(out,len(b),"code to %04X, ends at %04X"%(y['ENDS0'],0x100+len(b))); return y
def PAGES(loud=((1,0),(3,0),(6,0),(32,1))): return open(H+'/pages.inc').read().replace("@LOUD@","LTB:"+"".join(db(tab(g,d)) for g,d in loud))
def build(src,voicefile,out,extra={}):
    """voicefile: lines of name, gain, frames, data. Each name becomes a number called V_NAME"""
    V=voice(voicefile); o="".join("V_%s\tEQU\t%d\n"%(n,i) for i,(n,*_) in enumerate(V))+"TPAGE\tEQU\t36H\nBPAGE\tEQU\t38H\nWIN\tEQU\t4000H\nFULL\tEQU\t7F48H\n"+src
    R=dict(PAGES=PAGES(),SPEECH=engine(),SPEECHVAR=open(H+'/speechvar.inc').read(),SOUNDS="ENDS0:\tDB\t0\n"+sounds(V),IO=open(H+'/../common/BEASTIO.INC').read(),**extra)
    for k,v in R.items(): assert o.count("@%s@"%k)==1,(k,o.count("@%s@"%k)); o=o.replace("@%s@"%k,v)
    b,y=assemble(o); assert all(y[k]&255==0 for k in('SCR','CHP','NOI','LTB')) and y['ENDS0']<0x4000 and 0x100+len(b)<0x8000,(hex(y['ENDS0']),len(b))
    open(H+'/../out/%s.COM'%out,'wb').write(b); open(H+'/../out/%s.ASM'%out,'w',newline='').write(o.replace('\n','\r\n')); print(out,len(b),"code to %04X, speech to %04X"%(y['ENDS0'],0x100+len(b))); return y
