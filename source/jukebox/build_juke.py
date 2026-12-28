import sys; sys.path[:0]=["../../tools","."]; from asm80 import assemble; from head import header
io=open("../common/BEASTIO.INC").read(); o=open("JUKEBOX.SRC").read().replace("@IO@",io); b,y=assemble(o); i=y['RECS']-0x100
assert y['ENDJ']<0x1000,hex(y['ENDJ']); b=b[:y['OLDSP']-0x100]; open("../out/JUKEBOX.COM","wb").write(b); open("../out/JUKEBOX.ASM","w",newline="").write(o.replace("\n","\r\n")); print("JUKEBOX",len(b),"top %04X"%y['ENDJ'])
# our own tune: the BIGBEAST music, timed by the processor instead of the serial port
E=open("../bigbeast/engine.asm").read(); B=open("../bigbeast/build_big.py").read()
g={}; i=B.index("# ---- music"); j=B.index('f=[int(x,16)'); pre="import math\n"
ns=dict(db=lambda v,n=20:"".join("\tDB\t"+",".join(map(str,v[k:k+n]))+"\n" for k in range(0,len(v),n)),dw=lambda v,n=8:"".join("\tDW\t"+",".join(map(str,v[k:k+n]))+"\n" for k in range(0,len(v),n)))
exec(B[i:j],ns); mus=ns['mus']
def part(a,b): x=E.index(a); return E[x:E.index(b,x)]
t=part("TICKER:\tDB","; THE NOTE KICKS A BAR"); 
def r(a,b):
    global t
    assert t.count(a)==1,(t.count(a),a); t=t.replace(a,b)
r("	LHLD	CLK\n	LXI	D,64\n	DAD	D\n	SHLD	CLK\n","	CALL	103H\n	JZ	STOPT\n"); r("	CALL	HITLED\n","")
m="	ORG	1000H\n"+header("BIGBEAST","BIGBEAST - the MicroBeast megademo tune")+"""TENTRY:	DI
	LXI	H,0
	DAD	SP
	SHLD	SAVSP
	IN	24H
	STA	SOLD
	ANI	0F7H
	STA	SBAS
	ORI	8
	STA	SONV
	DB	0D9H
	LXI	H,0
	LXI	D,0
	LXI	B,0
	DB	0FDH,2EH,64
; ONE SAMPLE EVERY 694 CLOCKS, 11520 A SECOND, AS IN THE DEMO
ML:	MVI	A,DLY
ML1:	DCR	A
	JNZ	ML1
MLT:
SYNJ:	JMP	SYT
"""+part("SYT:\tDAD","; ---------------- THE TUNE").replace("	DB	0D9H\n	RET\n","	JMP	ML\n")+t+"""STOPT:	LHLD	SAVSP
	SPHL
	LDA	SOLD
	OUT	24H
	RET
SAVSP:	DW	0
SOLD:	DB	0
"""+"INC1:	DW	0\nINC2:	DW	0\nTHALF:	DB	0\nTKC:	DB	1\nSNP:	DW	SNEND\nSNEND:	DB	254\nORD:	DW	ORDER\nNOW1:	DB	1\nEN1:	DB	15\nEN2:	DB	15\nBINC:	DW	0\nDRUM:	DB	0\nDRT:	DB	0\nARPC:	DB	0\nDLY	EQU	@DLY@\n"+mus+"\tEND\n"
m=m.replace("@DLY@",sys.argv[1] if len(sys.argv)>1 else "40"); b,y=assemble(m); 
b=b[0xF00:]; open("../out/BIGBEAST.BT","wb").write(b); open("../out/BIGBEAST-BT.ASM","w").write(m); print("BIGBEAST.BT",len(b))
