"""Z80 disassembler, used to translate the Chronos player"""
R="B C D E H L (HL) A".split(); RP="BC DE HL SP".split(); RP2="BC DE HL AF".split(); CC="NZ Z NC C PO PE P M".split(); AL="ADD A,|ADC A,|SUB |SBC A,|AND |XOR |OR |CP ".split("|"); RO="RLC RRC RL RR SLA SRA SLL SRL".split()
def dis(M,a):
    s=a; g=lambda:None
    def b():
        nonlocal a; v=M[a&65535]; a+=1; return v
    def w(): l=b(); return "$%04X"%(l|b()<<8)
    def rel(): d=b(); return "$%04X"%((a+(d-256 if d>127 else d))&65535)
    ix=None; o=b()
    while o in(0xDD,0xFD): ix="IX" if o==0xDD else "IY"; o=b()
    dsp=None
    def r(i):
        nonlocal dsp
        if ix and i==6:
            if dsp is None: d=b(); dsp=d-256 if d>127 else d
            return "(%s%+d)"%(ix,dsp)
        if ix and i in(4,5) and not memop: return ix+"HL"[i-4]
        return R[i]
    HL=ix or "HL"; memop=False; x,y,z=o>>6,o>>3&7,o&7
    if o==0xCB:
        if ix: d=b(); dsp=d-256 if d>127 else d
        o=b(); x,y,z=o>>6,o>>3&7,o&7; t="(%s%+d)"%(ix,dsp) if ix else R[z]
        t=RO[y]+" "+t if x==0 else "%s %d,%s"%(["","BIT","RES","SET"][x],y,t)
    elif o==0xED:
        o=b(); x,y,z=o>>6,o>>3&7,o&7; p,q=y>>1,y&1
        t="DB $ED,$%02X"%o
        if x==1:
            t=["IN %s,(C)"%R[y],"OUT (C),%s"%R[y],("ADC" if q else "SBC")+" HL,"+RP[p],None,"NEG","RETI" if y==1 else "RETN","IM "+"0 0 1 2 0 0 1 2".split()[y],["LD I,A","LD R,A","LD A,I","LD A,R","RRD","RLD","NOP","NOP"][y]][z]
            if z==3: v=w(); t="LD %s,(%s)"%(RP[p],v) if q else "LD (%s),%s"%(v,RP[p])
        elif x==2 and y>=4 and z<4: t=["LD","CP","IN","OT" if y>5 else "OUT"][z]+["I","D","IR","DR"][y-4]
    elif x==1: 
        memop=6 in(y,z); t="HALT" if o==0x76 else "LD %s,%s"%(r(y),r(z))
    elif x==2: t=AL[y]+r(z)
    elif x==0:
        p,q=y>>1,y&1; rp=lambda p:HL if p==2 else RP[p]
        if z==0: t="NOP" if y==0 else "EX AF,AF'" if y==1 else ("DJNZ " if y==2 else "JR " if y==3 else "JR %s,"%CC[y-4])+rel()
        elif z==1: t="ADD %s,%s"%(HL,rp(p)) if q else "LD %s,%s"%(rp(p),w())
        elif z==2: t=["LD (BC),A","LD A,(BC)","LD (DE),A","LD A,(DE)"][y] if y<4 else [lambda:"LD (%s),%s"%(w(),HL),lambda:"LD %s,(%s)"%(HL,w()),lambda:"LD (%s),A"%w(),lambda:"LD A,(%s)"%w()][y-4]()
        elif z==3: t=("DEC " if q else "INC ")+rp(p)
        elif z in(4,5): t=("INC ","DEC ")[z-4]+r(y)
        elif z==6: q=r(y); t="LD %s,$%02X"%(q,b())
        else: t="RLCA RRCA RLA RRA DAA CPL SCF CCF".split()[y]
    else:
        p,q=y>>1,y&1
        if z==0: t="RET "+CC[y]
        elif z==1: t=["RET","EXX","JP (%s)"%HL,"LD SP,"+HL][p] if q else "POP "+(HL if p==2 else RP2[p])
        elif z==2: t="JP %s,%s"%(CC[y],w())
        elif z==3: t=[lambda:"JP "+w(),None,lambda:"OUT ($%02X),A"%b(),lambda:"IN A,($%02X)"%b(),lambda:"EX (SP),"+HL,lambda:"EX DE,HL",lambda:"DI",lambda:"EI"][y]()
        elif z==4: t="CALL %s,%s"%(CC[y],w())
        elif z==5: t="CALL "+w() if q else "PUSH "+(HL if p==2 else RP2[p])
        elif z==6: t=AL[y]+"$%02X"%b()
        else: t="RST $%02X"%(y*8)
    return t,a-s
