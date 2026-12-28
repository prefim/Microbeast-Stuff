"""builds the MicroBeast VOID80. Run from this folder"""
import sys; sys.path.insert(0,"../../tools")
import defs,build,mb_patch as P,os,builtins
FONT="../font/font.asm"
for n in P.GL: defs.G[n]="W"
build.B1.update(P.B1X); build.B2.update(P.B2X); build.B0.update(P.B0X)
def go():
    g=P.patch(open("game.src").read()); open("game_mb.src","w").write(g); rt=open("rt.asm").read()
    assert rt.count("CALL\tVCONO")==1; rt=rt.replace("CALL\tVCONO","CALL\tVCOV")+"\n"+open("mb_sound.asm").read()+P.tables(FONT)
    real=builtins.open; rd={"game.src":g,"rt.asm":rt}
    import io
    build.open=lambda f,*a,**k: io.StringIO(rd[f]) if f in rd else real(f,*a,**k)
    build.assemble=lambda a:(b"",{})   # assembled later, once the console code is in
    a,_,_,_=build.build()
    a=a.replace("OLDSP:\tDS\t2","LNEW:\tDS\t48\nLOLD:\tDS\t48\nOLDSP:\tDS\t2",1)
    # force the first LED update, and hand the display back at the end
    a=a.replace("\tCALL\tF_MAIN","\tLXI\tH,LNEW\n\tMVI\tC,0\n\tCALL\tMBF\n\tLXI\tH,LOLD\n\tMVI\tC,0FFH\n\tCALL\tMBF\n\tCALL\tF_MAIN\n\tLXI\tH,SLED\n\tCALL\tVLED",1)
    a=a.replace("VCOV:\tJMP","MBF:\tMVI\tB,48\nMB1:\tMOV\tM,C\n\tINX\tH\n\tDCR\tB\n\tJNZ\tMB1\n\tRET\nVCOV:\tJMP",1)
    return a
if __name__=="__main__":
    open("VOID80MB.ASM","w").write(go())
