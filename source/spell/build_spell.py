"""builds SPELLBEAST. Run from this folder. voice.txt holds the speech, which voice/voice.py makes"""
import sys,math; sys.path.insert(0,'../../tools'); from asm80 import assemble; from chiptables import EN,PT,KT
from words import PHRASES as PH,LEVELS; VOC=" ".join(LEVELS).split()
V=[l.split() for l in open('voice.txt') if l[0]!='#']; V=[(n,int(g),int(k),h) for n,g,k,h in V]; db=lambda v,n=24:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n)); dw=lambda v,n=12:"".join("\tDW\t"+",".join(str(x&65535) for x in v[i:i+n])+"\n" for i in range(0,len(v),n))
st=""
for j in range(9,-1,-1): st+="SG%d:\tLXI\tH,4000H\n\tSUB\tM\n\tMOV\tC,L\n\tMOV\tL,A\n\tMOV\tB,A\n\tMOV\tA,C\n\tADD\tM\n\tSTA\t%s+1\n\tMOV\tA,B\n"%(j,"SG%d"%(j+1) if j<9 else "DUMMY")
R={"STAGES":st,"ZERO":"".join("\tSTA\tSG%d+1\n"%j for j in range(10)),"PATCH":"".join("\tLXI\tD,SG%d\n\tCALL\tSETK\n"%j for j in range(10)),"SDA":"\tMOV\tA,E\n\tADD\tC\n\tMOV\tE,A\n\tSBB\tA\n\tANI\t8\n\tORA\tD\n\tOUT\t24H\n"*12,"SDB":"\tMOV\tA,E\n\tADD\tC\n\tMOV\tE,A\n\tSBB\tA\n\tANI\t8\n\tORA\tD\n\tOUT\t24H\n"*11,"SD1":"\tMOV\tA,E\n\tADD\tC\n\tMOV\tE,A\n\tSBB\tA\n\tANI\t8\n\tORA\tD\n\tOUT\t24H\n"*1,"IO":open('../common/BEASTIO.INC').read()}
def tab(gain,dead):
    o=[]
    for i in range(256):
        x=i-256 if i>127 else i; a=max(0,abs(x)-dead)*gain; v=round(127*math.tanh(a/127)) if gain>1 else min(127,a); o.append(128+(v if x>=0 else -v))
    return o
R["LOUD"]="LTB:"+"".join(db(tab(g,d)) for g,d in ((1,0),(3,0),(6,0),(32,1)))
nk=(32,32,16,16,16,16,16,8,8,8)
R["TABLES"]="DUMMY:\tDS\t2\nENT:"+db(EN)+"PITT:"+db(PT)+"KBITS:\tDB\t5,5,4,4,4,4,4,3,3,3,0\nKTAB:\n"+"".join(dw([k*32 for k in KT[j][:nk[j]]]) for j in range(10))
E=chr(27)
def q(t): return "".join("\tDB\t'%s'\n"%t[i:i+40] for i in range(0,len(t),40))
s="SCRN:\tDB\t27,'[0m',27,'[2J',27,'[?25l'\n"
at=lambda r,c,a,t:"\tDB\t27,'[%d;%dH',27,'[%sm'\n"%(r,c,a)+"".join("\tDB\t%s\n"%(("'%s'"%t[i:i+40])) for i in range(0,len(t),40))
s+=at(3,10,"1;97;48;5;160"," "*60)+at(4,10,"1;97;48;5;160","   S P E L L B E A S T"+" "*38)+at(5,10,"0;48;5;160"," "*60)
for r in (6,7,8): s+=at(r,10,"0;48;5;160","  ")+at(r,12,"0;48;5;22"," "*56)+at(r,68,"0;48;5;160","  ")
s+=at(9,10,"0;48;5;160"," "*60)
rows=["ABCDEFGHIJ","KLMNOPQRST","UVWXYZ"]
for i,rw in enumerate(rows):
    s+=at(10+2*i,10,"0;48;5;160"," "*60)+at(11+2*i,10,"0;48;5;160"," "*60)+"\tDB\t27,'[%d;14H'\n"%(10+2*i)
    for ch in rw: s+="\tDB\t27,'[1;30;48;5;%dm %s ',27,'[48;5;160m  '\n"%((220,214,215)[i],ch)
s+=at(16,10,"0;48;5;160"," "*60)
s+=at(18,10,"0;37","Enter: check it    Backspace: rub out    Up arrow: say it again")+at(19,10,"0;37","Down arrow or Esc: menu    At the menu, V: loudness, Q: quit")+"\tDB\t27,'[0m',0\n"
s+="SDISP:\tDB\t27,'[7;16H',27,'[1;38;5;84;48;5;22m',0\nSREST:\tDB\t27,'[0m',0\nSEND:\tDB\t27,'[0m',27,'[2J',27,'[H',27,'[?25h',0\n"
R["SCREEN"]=s
names=[n for n,_ in PH]; eq="".join("%s\tEQU\t%d\n"%(n,26+i) for i,(n,_) in enumerate(PH))+"PVOC\tEQU\t%d\n"%(26+len(PH))
d="SOUNDS:\n"+"".join("\tDW\tS%d\n"%i for i in range(len(V)))+"VOCAB:\n"+"".join("\tDB\t'%s',0\n"%w for w in VOC)
for i,(n,g,k,h) in enumerate(V): d+="; %s\nS%d:\tDB\t%d,%d\n"%(n,i,g,k)+db(list(bytes.fromhex(h)))
R["DATA"]=d
o=eq+open('spell.src').read()
for k,v in R.items(): assert "@%s@"%k in o,k; o=o.replace("@%s@"%k,v)
b,y=assemble(o); assert y['LTB']&255==0 and y['SCR']&255==0 and y['CHP']&255==0 and y['NOI']&255==0,(hex(y['SCR']),hex(y['CHP']))
assert y['ENDS0']<0x4000,hex(y['ENDS0']); assert 0x100+len(b)<0x8000; assert sum(x[2] for x in V[:26])<=486
assert [v[0] for v in V]==list('ABCDEFGHIJKLMNOPQRSTUVWXYZ')+names+VOC,'voice.txt does not match words.py: run voice/voice.py'
open('../out/SPELL.COM','wb').write(b); open('../out/SPELL.ASM','w',newline='').write(o.replace('\n','\r\n')); print("SPELL",len(b),"code to %04X data to %04X"%(y['ENDS0'],0x100+len(b)))
