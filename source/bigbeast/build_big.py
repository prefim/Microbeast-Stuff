"""builds BIGBEAST, the MicroBeast megademo. Run from this folder, with the mega80 folder beside it"""
import sys,re,os,math,pickle; sys.path[:0]=["../../tools","../mega80"]
from asm80 import assemble
import art
FONT="../font/font.asm"
S,(gf,gp,mp)=pickle.load(open("../mega80/pictures.pkl","rb"))
# a new title over the same spinning rays
art.F.update(I=["#####","..#..","..#..","..#..","#####"],B=["####.","#...#","####.","#...#","####."],S=[".####","#....",".###.","....#","####."],T=["#####","..#..","..#..","..#..","..#.."])
old=art.text
def text(p,t,*a):
    if t=="RC2014": old(p,"MICRO",10,1,2,3,12,14); old(p,"BEAST",10,18,2,3,12,14)
    else: old(p,t,16,35,1,2,13,14)
art.text=text; S=[art.title()]+S[1:]
H,W=art.H,art.W
cells=lambda p:[p[y][x]*16+p[y+1][x] for y in range(0,H,2) for x in range(W)]
db=lambda v,n=20:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
dw=lambda v,n=8:"".join("\tDW\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
prv=lambda g:g if g==0 else (g-1)//5*5+((g-1)%5-1)%5+1
o=open("../mega80/full.asm").read()
def r(a,b,n=1):
    global o
    assert o.count(a)==n,(o.count(a),a); o=o.replace(a,b)
def cut(a,b,new=""):
    global o
    i=o.index(a); j=o.index(b,i); o=o[:i]+new+o[j:]
r("; MEGA80 - THE RC2014 MEGADEMO. CP/M 2.2, PUTTY, DIGITAL I/O BOARD ON PORT 0\n","; BIGBEAST - THE MICROBEAST MEGADEMO. CP/M 2.2, BIOS 1.6 OR LATER, PUTTY AT 115200\n")
r("LEDPORT\tEQU\t0\nBTNPORT\tEQU\t0\n","")
cut("\tLHLD\t1\n","\tLXI\tH,SINIT",'''	LDA	2
	CPI	0EAH
	LXI	D,MOLD
	JNZ	SORRY
; THE MUSIC NEEDS 115200 BAUD
	DI
	MVI	A,83H
	OUT	23H
	IN	20H
	MOV	B,A
	MVI	A,3
	OUT	23H
	EI
	MOV	A,B
	CPI	1
	LXI	D,MSLOW
	JNZ	SORRY
	LHLD	1
	LXI	D,9
	DAD	D
	SHLD	VROT+1
	CALL	GRAB
''')
r("SCENE:\tLXI\tH,SCENES\n","SCENE:\tCALL\tSHOWN\n\tLXI\tH,SCENES\n")
cut("; ALLOW FOR THE TIME SPENT CALCULATING","\tLXI\tH,TICK\n")
cut("INPUT:\tLDA","\tCPI\t' '\n\tJZ\tSETSKP","INPUT:\tCALL\tKEYIN\n\tORA\tA\n\tRZ\n")
r("\tCPI\t'D'\n\tJZ\tCHUNKY\n","\tCPI\t'V'\n\tJZ\tMUTE\n\tCPI\t'D'\n\tJZ\tCHUNKY\n")
cut("\tXRA\tA\n\tOUT\tLEDPORT\n","\tLHLD\tOLDSP","\tCALL\tGIVE\n\tLXI\tH,SLED\n\tCALL\tVLED\nBYE:")
cut("; ---------------- LED BOARD","; HL = WORD NUMBER A OF",'''; ---------------- KEEPING TIME ----------------
; PUTTY IGNORES ZEROS, SO WE CAN WAIT WITHOUT STOPPING THE CLOCK
WAITT:	MVI	B,100
WT1:	XRA	A
	CALL	PUTC
	CALL	TSCRL
	DCR	B
	JNZ	WT1
	RET
SORRY:	MVI	C,9
	CALL	5
	JMP	BYE
''')
cut("; HL = WORD NUMBER A OF","VCONST:")
cut("VCONST:","; PRINT ZERO ENDED STRING",open("engine.asm").read()+'''; TEXT TO THE LED DISPLAY THROUGH THE BIOS, TO PUT IT BACK IN STEP AT THE END
VROT:	JMP	0
VLED:	LDA	3
	PUSH	PSW
	MVI	A,42H
	STA	3
VL1:	MOV	A,M
	ORA	A
	JZ	VL2
	INX	H
	PUSH	H
	MOV	C,A
	CALL	VROT
	POP	H
	JMP	VL1
VL2:	POP	PSW
	STA	3
	RET
SLED:	DB	13,'************************',13,'                        ',13,0
MOLD:	DB	'BIGBEAST needs BIOS 1.6 or later$'
MSLOW:	DB	'BIGBEAST plays its music at 115200. Type BAUD 115200 first$'
''')
cut("PATT:\tDW","SINIT:")
r("STEP:\tDB\t0\n",""); cut("BNOW:\tDB","SEED:") if "SEED:" in o else None
o=re.sub(r"SEED:\tDW.*\n","",o)
r("; THIS SCENE'S TEN BYTES\n","; THIS SCENE'S TEN BYTES, THE LAST TWO BEING NUMBER AND KIND\n")
# ---- music
nm={"C":0,"D":2,"E":4,"F":5,"G":7,"A":9,"B":11}
idx=lambda n:(int(n[1])-2)*12+nm[n[0]]+1           # C2 = 1
RATE=1843200/16/10
NOTES=[0]+[round(65.406*2**(i/12)*65536/RATE) for i in range(48)]
CH=["A4 C5 E5","A4 C5 F5","G4 C5 E5","G4 B4 D5"]; roots=["A","F","C","G"]
def bass(k):
    lo,hi=idx(roots[k]+"2"),idx(roots[k]+"3")
    return [lo,0,hi,0,lo,lo,hi,0,lo,0,hi,0,lo,lo,hi,lo]
DR=[1,0,3,0,2,0,3,0,1,0,3,1,2,0,3,3]; FILL=[1,0,3,0,2,0,3,0,1,0,2,0,2,2,2,2]
def pat(lead,drums=1,b=1):
    out=[]
    for i in range(64):
        k=i//16; d=(FILL if k==3 else DR)[i%16] if drums else 0
        out+=[lead[i],bass(k)[i%16] if b else 0,d]
    return out+[254]
tune="A3 C4 E4 A4 C5 B4 A4 E4 A3 C4 E4 A4 B4 C5 B4 E4 F3 A3 C4 F4 A4 G4 F4 C4 F3 A3 C4 F4 G4 A4 G4 C4 C4 E4 G4 C5 E5 D5 C5 G4 C4 E4 G4 C5 D5 E5 D5 G4 G3 B3 D4 G4 B4 A4 G4 D4 G3 B3 D4 G4 A4 B4 D5 B4".split()
A=[idx(n) for n in tune]
ld=lambda s:[0 if n=="." else idx(n) for n in s.split()]
B1=ld("E5 . . . D5 . C5 . B4 . C5 . A4 . . . A4 . . . C5 . F5 . E5 . D5 . C5 . . . G4 . . . C5 . E5 . G5 . . . E5 . D5 . D5 . . . B4 . G4 . B4 . D5 . G5 . . .")
B2=ld("A5 . . . G5 . E5 . D5 . E5 . C5 . . . F5 . . . E5 . C5 . A4 . C5 . F5 . . . E5 . . . G5 . E5 . C5 . D5 . E5 . . . D5 . . . G5 . F5 . E5 . D5 . B4 . . .")
C=[128+3*(i//16) if i%8 in(0,3,6) else 0 for i in range(64)]
P=dict(PA0=pat(A,0,0),PA=pat(A),PB=pat(B1),PB2=pat(B2),PC=pat(C))
mus="".join(k+":\n"+db(v,24) for k,v in P.items())+"ORDER:\tDW\tPA0,PA,PA,PB,PB2,PC,PC,PB,PB2,PA,0\nNOTES:\n"+dw(NOTES)+"CHORD:\n"+db([idx(n) for c in CH for n in c.split()])
mus+="ENV1:\n"+db([128,120,108,96,84,74,66,58,52,46,42,38,34,31,28,26])+"ENV2:\n"+db([128,112,96,80,66,54,44,36,30,26,22,20,18,16,14,12])
f=[int(x,16) for x in re.findall(r"\.dw\s+([0-9a-f]+)h",open(FONT).read())][:64]; mus+="LFONT:\n"+dw(f)
names=["M I C R O B E A S T","T U N N E L","P L A S M A","F I R E","W A T E R F A L L","C R Y S T A L"]
mus+="NAMES:\n"+"".join("\tDB\t'%s'\n"%n.center(24) for n in names)
lt="MICROBEAST MEGADEMO  *  24 CHARACTERS, ONE BIT OF SOUND, ONE Z80  *  "
mus+="LTEXT:\n"+"".join("\tDB\t'%s'\n"%(lt)[i:i+40] for i in range(0,len(lt),40))+"LTEND:\tDB\t'%s'\n"%lt[:24]
msg=("          *** THE MICROBEAST MEGADEMO ***      ONE Z80... ONE SERIAL CABLE... 24 LED CHARACTERS... AND ONE BIT OF SOUND      "
"NOTHING HERE EVER STOPS: EVERY CHARACTER SENT DOWN THE WIRE IS ONE TICK OF THE MUSIC, AND WHILE IT TRAVELS THE LEDS GET THEIR NEXT BIT      "
"SO THE LETTERS YOU ARE READING ARE PLAYING THE DRUMS      THE PICTURES ARE DRAWN ONCE, THEN ONLY SIXTEEN COLOURS CHANGE      "
"MICROBEAST BUILT BY HAND ON 28 DECEMBER 2026 BY MAT RECARDO, WITH CODE BY CLAUDE      "
"KEYS: + - R  SPACE FOR NEXT  V SOUND  Q TO QUIT      "
"GREETINGS TO FEERSUM TECHNOLOGY, TO THE RC2014 ON THE NEXT DESK, AND TO EVERYONE WITH A SOLDERING IRON      ")
o+="MSG:\n"+"".join("\tDB\t'%s'\n"%msg[i:i+60] for i in range(0,len(msg),60))+"\tDB\t0\n"
o+="RBOW:\n"+db([196,202,208,214,220,226,190,154,118,82,46,47,48,49,50,51,45,39,33,63,99,135,171,207,206,205,204,203,197,196])
n=["TI","TU","PL","FI","LA"]; dur=[330,420,420,400,380]
pal=lambda ps:[c for f in ps for rgb in (list(f)+[(0,0,0)]*16)[:16] for c in rgb]
sc="SCENES:\n"; dat=""
for i,(p,ps) in enumerate(S):
    sc+=f"\tDW\t{n[i]}PIC,{n[i]}PAL,{n[i]}END,{dur[i]}\n\tDB\t{i},{2 if i==4 else 0}\n"
    dat+=f"{n[i]}PIC:\n"+db(cells(p))+f"{n[i]}PAL:\n"+db(pal(ps),24)+f"{n[i]}END:\n"
sc+="\tDW\tGEPIC,GEPAL,GEEND,170\n\tDB\t5,1\n"
fr=[cells(f) for f in gf[:20]]; c0=[prv(c>>4)*16+prv(c&15) for c in fr[0]]; seq=fr+[c0]; D=[]
for a,b in zip(seq,seq[1:]):
    for rr in range(23):
        x=0
        while x<80:
            if a[rr*80+x]==b[rr*80+x]: x+=1; continue
            end=x; k=x
            while k<80 and k-end<=2:
                if a[rr*80+k]!=b[rr*80+k]: end=k
                k+=1
            run=b[rr*80+x:rr*80+end+1]; D+=[rr+1,x+1,len(run)]+run; x=end+1
    D.append(0)
dat+="GEPIC:\n"+db(fr[0])+"GEPAL:\n"+db(pal(gp),24)+"GEEND:\nDELTAS:\n"+db(D)
o+=mus+sc+dat+"OLDSP:\tDS\t2\n\tDS\t200\nSTACK:\tDS\t1\n\tEND\t100H\n"
b,s=assemble(o); open("../out/BIGBEAST.COM","wb").write(b); open("../out/BIGBEAST.ASM","w",newline="").write(o.replace("\n","\r\n"))
print("BIGBEAST",len(b),"top %04X"%s["STACK"])
