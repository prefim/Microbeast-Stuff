"""Checks CHESS's moves, by counting every position that can be reached from some awkward ones. The right answers are well known"""
from cpm import *
S=H+'/../source/chess/'; sys.path.insert(0,S); import tables
HARNESS="""	ORG	100H
	LXI	SP,7000H
	CALL	SETUP
TT0:	XRA	A
	STA	CMD
TT1:	LDA	CMD
	ORA	A
	JZ	TT1
	LXI	H,0
	SHLD	CNT
	SHLD	CNT+2
	LXI	H,MOVES
	SHLD	MEND
	MVI	A,1
	STA	UNDERP
	CALL	COUNT
	LDA	PDEP
	CALL	PERFT
	JMP	TT0
PERFT:	ORA	A
	JNZ	PF1
	LHLD	CNT
	INX	H
	SHLD	CNT
	MOV	A,H
	ORA	L
	RNZ
	LHLD	CNT+2
	INX	H
	SHLD	CNT+2
	RET
PF1:	MOV	B,A
	LHLD	MEND
	PUSH	H
	PUSH	B
	XRA	A
	STA	MODE
	CALL	GEN
	POP	B
	POP	H
PF2:	XCHG
	LHLD	MEND
	XCHG
	MOV	A,H
	CMP	D
	JNZ	PF3
	MOV	A,L
	CMP	E
	RZ
PF3:	PUSH	H
	PUSH	B
	PUSH	D
	CALL	MAKE
	LDA	SIDE
	XRI	8
	CALL	INCHK
	POP	D
	POP	B
	PUSH	B
	PUSH	D
	JC	PF4
	MOV	A,B
	DCR	A
	CALL	PERFT
PF4:	CALL	UNMAKE
	POP	H
	SHLD	MEND
	POP	B
	POP	H
	LXI	D,4
	DAD	D
	JMP	PF2
SHOWTH:	RET
ANYKEY:	RET
VCONST:	XRA	A
VCONIN:	RET
CMD:	DB	0
PDEP:	DB	0
CNT:	DS	4
"""
src=HARNESS+open(S+'engine.inc').read()+open(S+'vars.inc').read()+tables.text()+"\tEND\t100H\n"; code,Y=asm80.assemble(src)
T=[("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -",(20,400,8902)),("r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq -",(48,2039)),("8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - -",(14,191,2812)),
 ("r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq -",(6,264,9467)),("rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ -",(44,1486)),("r3k2r/8/8/8/8/8/8/R3K2R b KQkq -",(26,568,13744)),("n1n5/PPPk4/8/8/8/8/4Kppp/5N1N b - -",(24,496,9483))]
b=fresh(); b.send("GET\r"); b.run(1000); b.send(pack('CHTEST.COM',code)); settle(b,2500); b.send("\x1b"); b.run(500); b.send("CHTEST\r"); b.run(2500); r=L.b_ram()
at=lambda n,k=0:((Y[n]+k)>>14)*16384+((Y[n]+k)&16383); bad=0
for fen,want in T:
    rows,side,cr,ep=fen.split()
    for d,w in enumerate(want,1):
        for q in range(128): r[at('BOARD',q)]=0
        for y,row in enumerate(rows.split('/')):
            x=0
            for c in row:
                if c.isdigit(): x+=int(c); continue
                r[at('BOARD',(7-y)*16+x)]='.PNBRQK'.index(c.upper())+(0 if c.isupper() else 8); x+=1
        r[at('SIDE')]=0 if side=='w' else 8; r[at('CR')]=sum(1<<i for i,c in enumerate('KQkq') if c in cr); r[at('EPSQ')]=255; r[at('PDEP')]=d; r[at('CMD')]=1
        while r[at('CMD')]: b.run(50)
        n=sum(r[at('CNT',k)]<<(8*k) for k in range(4)); bad+=n!=w; print('%-68s depth %d: %6d %s'%(fen,d,n,'right' if n==w else 'WRONG, should be %d'%w),flush=True)
print('ALL GOOD' if not bad else 'BAD'); sys.exit(bad>0)
