"""builds ROADHOG. Run from this folder"""
import sys,re,os; sys.path.insert(0,"../../tools"); from asm80 import assemble
FONT="../font/font.asm"
FS=float(os.environ.get("HOGFS","23600"))   # speaker samples a second, measured
dw=lambda v,n=8:"".join("\tDW\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
f=[int(x,16) for x in re.findall(r"\.dw\s+([0-9a-f]+)h",open(FONT).read())][:64]
s=lambda hz,w,fr:(round(hz*65536/FS),w,fr); N=255
FXS=dict(FXNONE=[],FXRDY=[s(523,90,6)],FXGO=[s(1047,110,14)],
 FXTURN=[s(700,60,1),s(900,50,1)],FXPASS=[(0,N,1)],
 FXBON=[s(1319,110,2),s(1760,110,2),s(2093,110,3)],
 FXLEV=[s(523,100,3),s(659,100,3),s(784,100,3),s(1047,110,6)],
 FXBANG=[(0,N,26),s(180,120,5),s(140,120,5),s(100,120,8)],
 FXOVER=[s(392,110,8),s(370,110,8),s(349,110,8),s(330,110,20)],
 FXBEST=[s(784,110,5),s(784,110,3),s(784,110,3),s(1047,110,8),s(988,110,5),s(1047,110,5),s(1319,110,16)])
t="".join(k+":\n"+"".join("\tDW\t%d\n\tDB\t%d,%d\n"%x for x in v)+"\tDW\t0\n\tDB\t0,0\n" for k,v in FXS.items())
t+="LFONT:\n"+dw(f)
txt="R O A D H O G    TURN ME ON MY SIDE, RIGHT HAND END UP...  UP KEY STEERS LEFT, DOWN KEY STEERS RIGHT...  DODGE THE TRAFFIC, CATCH THE FLASHING ONES...  PRESS UP OR DOWN TO START...  Q QUITS        "
q=lambda x:"".join("\tDB\t'%s'\n"%x[i:i+40] for i in range(0,len(x),40))
t+="TEXT1:\n"+q(txt)+"TEXTE:\n"+q(txt[:24])
t+="TEXTO:\tDB\t'SCORE '\nTSCO:\tDB\t'00000  BEST '\nTBES:\tDB\t'00000 '\n"
o=open("roadhog.src").read().replace("@TABLES@",t); b,y=assemble(o)
open("../out/ROADHOG.COM","wb").write(b); open("../out/ROADHOG.ASM","w",newline="").write(o.replace("\n","\r\n")); print("ROADHOG",len(b))
