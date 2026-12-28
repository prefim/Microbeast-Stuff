import sys,re; sys.path.insert(0,"../../tools")
from asm80 import assemble
from comp import C
from defs import *
def build():
    src=open("game.src").read(); c=C(src,G,ARR,B1,B2,B0)
    o=["; VOID80 - SPACE COMBAT IN SOLID 3D FOR THE RC2014, CP/M 2.2 AND PUTTY","LEDPORT\tEQU\t0","BTNPORT\tEQU\t0","VTOP\tEQU\t1","\tORG\t100H","\tLXI\tH,0","\tDAD\tSP","\tSHLD\tOLDSP","\tLXI\tSP,STACK","\tLHLD\t1","\tLXI\tD,3","\tDAD\tD","\tSHLD\tVCONST+1","\tDAD\tD","\tSHLD\tVCONIN+1","\tDAD\tD","\tSHLD\tVCONO+1","\tIN\tBTNPORT","\tSTA\tIDLE",
     "\tCALL\tF_MAIN","\tLXI\tH,SBYE","\tCALL\tPUTS","\tXRA\tA","\tOUT\tLEDPORT","\tLHLD\tOLDSP","\tSPHL","\tRET","SBYE:\tDB\t27,']R',27,'[0m',27,'[2J',27,'[H',27,'[?25h',0"]
    o+=c.o; o.append(open("rt.asm").read())
    def tab(n,t,v):
        o.append("A_%s:"%n); op="DW" if t=="W" else "DB"
        for i in range(0,len(v),12): o.append("\t%s\t"%op+",".join(str(x&(65535 if t=="W" else 255)) for x in v[i:i+12]))
    for n,(t,v) in R.items(): tab(n,t,v)
    o.append("SQT:"); q=[n*n//4 for n in range(300)]
    for i in range(0,300,12): o.append("\tDW\t"+",".join(map(str,q[i:i+12])))
    o.append("ROWA:")
    for r in range(17): o.append("\tDW\tVB+%d"%(80*r))
    for t,l in c.strs.items():
        o.append(l+":"); b=t.encode("latin1")+b"\0"
        for i in range(0,len(b),16): o.append("\tDB\t"+",".join(map(str,b[i:i+16])))
    for n,t in G.items(): o.append("V_%s:\t%s\t0"%(n,"DW" if t=="W" else "DB"))
    for n in c.loc: o.append("X_%s:\tDW\t0"%n)
    o.append("PAIRS:\tDS\t70")
    for n,(t,k) in RAM.items(): 
        if n not in("vb","sb"): o.append("A_%s:\tDS\t%d"%(n,k*(2 if t=="W" else 1)))
    o+=["VB:","A_vb:\tDS\t1360","SB:","A_sb:\tDS\t1360","OLDSP:\tDS\t2","\tDS\t200","STACK:\tDS\t2","\tEND\t100H"]
    a="\n".join(o); b,s=assemble(a); return a,b,s,c
if __name__=="__main__":
    a,b,s,c=build(); open("VOID80.COM","wb").write(b); open("VOID80.ASM","w",newline="").write(a.replace("\n","\r\n"))
    print("COM",len(b),"top",hex(s["STACK"]),"lines",a.count("\n"))
