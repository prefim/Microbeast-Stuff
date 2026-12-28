"""Makes the tables for BEASTIE and joins them to the code. Run by build.py"""
import re,colorsys
F={'M':"X.....X XX...XX X.X.X.X X..X..X X.....X X.....X X.....X",'I':"XXXXXXX ...X... ...X... ...X... ...X... ...X... XXXXXXX",
'C':".XXXXX. X.....X X...... X...... X...... X.....X .XXXXX.",'R':"XXXXXX. X.....X X.....X XXXXXX. X..X... X...X.. X....XX",
'O':".XXXXX. X.....X X.....X X.....X X.....X X.....X .XXXXX.",'B':"XXXXXX. X.....X X.....X XXXXXX. X.....X X.....X XXXXXX.",
'E':"XXXXXXX X...... X...... XXXXX.. X...... X...... XXXXXXX",'A':"..XXX.. .X...X. X.....X X.....X XXXXXXX X.....X X.....X",
'S':".XXXXXX X...... X...... .XXXXX. ......X ......X XXXXXX.",'T':"XXXXXXX ...X... ...X... ...X... ...X... ...X... ...X..."}
SL=[1,2,3,4,5,6,8,9,10,11,12,13,14]; N=len(SL)
db=lambda v,n=16:"".join("\tDB\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
dw=lambda v,n=8:"".join("\tDW\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
def word(w):
    o=[]
    for r in range(7):
        row="".join("".join(ch*2 for ch in F[c].split()[r])+"." for c in w)[:74]; k=0
        cell=[SL[((x//3)+r+(9 if w=="BEAST" else 0))%N] if row[x]=='X' else 0 for x in range(len(row))]
        while cell and cell[-1]==0: cell.pop()
        while k<len(cell):
            j=k
            while j<len(cell) and cell[j]==cell[k]: j+=1
            o+=[cell[k],j-k]; k=j
        o.append(255)
    return o
RN=52; ramp=[int(255*c) for i in range(RN) for c in colorsys.hsv_to_rgb(i/RN,.85,1)]
no={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
tune="A3 C4 E4 A4 C5 B4 A4 E4 A3 C4 E4 A4 B4 C5 B4 E4 F3 A3 C4 F4 A4 G4 F4 C4 F3 A3 C4 F4 G4 A4 G4 C4 C4 E4 G4 C5 E5 D5 C5 G4 C4 E4 G4 C5 D5 E5 D5 G4 G3 B3 D4 G4 B4 A4 G4 D4 G3 B3 D4 G4 A4 B4 D5 B4".split()
assert len(tune)==64
fw=open('../font/font.asm').read(); font=[int(x,16) for x in re.findall(r"\.dw\s+([0-9a-f]+)h",fw)][:64]
MSG=" "*24+"HELLO MAT...  THIS MICROBEAST WAS BUILT ON 28 DECEMBER 2026...  ONE Z80, ONE BEEPER, 24 CHARACTERS AND A LOT OF SOLDER...  "+" "*24
code=open('BEASTIE.SRC').read()
t="LOGO:\n"+db(word("MICRO"))+db(word("BEAST"))+"SLOTS:\n"+db(SL)+"RAMP:\n"+db(ramp,15)+"RAMPE:\nTUNE:\n"+db([int(n[1])*16+no[n[0]] for n in tune])
t+="FONT:\n"+dw(font)+"BARS:\n"+dw([0,8,0x1c,0xdc,0xff])+"SPOKE:\n"+dw([0x200,0x400,0x80,0x800,0x1000,0x2000,0x40,0x100])
t+="MSG:\n"+"".join("\tDB\t'%s'\n"%MSG[i:i+50] for i in range(0,len(MSG),50))+"\tDB\t0\nNSLOT\tEQU\t%d\n"%N
open('../out/BEASTIE.gen','w').write(code.replace("@IO@",open('../common/BEASTIO.INC').read()).replace("@TABLES@",t))
