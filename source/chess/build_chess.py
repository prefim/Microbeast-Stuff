"""builds CHESS. Run from this folder"""
import sys; sys.path.insert(0,'../../tools'); from asm80 import assemble; import tables,pieces
LINES="""e2e4 e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6 e1g1 f8e7|e2e4 e7e5 g1f3 b8c6 f1c4 f8c5 c2c3 g8f6 d2d3 d7d6|e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6|e2e4 c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 c8f5 e4g3 f5g6|e2e4 e7e6 d2d4 d7d5 b1c3 g8f6 c1g5 f8e7
d2d4 d7d5 c2c4 e7e6 b1c3 g8f6 c1g5 f8e7|d2d4 g8f6 c2c4 e7e6 b1c3 f8b4 e2e3 e8g8|d2d4 g8f6 c2c4 g7g6 b1c3 f8g7 e2e4 d7d6 g1f3 e8g8|d2d4 d7d5 c2c4 c7c6 g1f3 g8f6 b1c3 d5c4|c2c4 e7e5 b1c3 g8f6 g1f3 b8c6|g1f3 d7d5 g2g3 g8f6 f1g2 e7e6|e2e4 e7e5 b1c3 g8f6|e2e4 e7e5 g1f3 g8f6|d2d4 d7d5 g1f3 g8f6 c2c4 e7e6""".replace('\n','|').split('|')
sq=lambda s:ord(s[0])-97+16*(int(s[1])-1)
book="; OPENINGS: PAIRS OF SQUARES. 255 ENDS A LINE, 254 THE BOOK\nBOOKS:\n"+"".join("\tDB\t"+",".join("%d,%d"%(sq(m[:2]),sq(m[2:])) for m in l.split())+",255\n" for l in LINES)+"\tDB\t254\n"
if __name__=="__main__":
    o=open('chess.src').read()
    for k,v in dict(ENGINE=open('engine.inc').read(),IO=open('../common/BEASTIO.INC').read(),VARS=open('vars.inc').read(),TABLES=tables.text(),BOOK=book,PICS=pieces.text()).items(): assert o.count('@%s@'%k)==1,k; o=o.replace('@%s@'%k,v)
    b,y=assemble(o); open('../out/CHESS.COM','wb').write(b); open('../out/CHESS.ASM','w',newline='').write(o.replace('\n','\r\n')); print('CHESS',len(b))
