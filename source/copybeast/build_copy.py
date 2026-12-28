"""builds COPYBEAST. Run from this folder"""
import sys; sys.path.insert(0,'../../tools'); from asm80 import assemble
o=open('COPY.SRC').read().replace('@IO@',open('../common/BEASTIO.INC').read()); b,y=assemble(o); b=b[:y['DTMP']-0x100]
open('../out/COPY.COM','wb').write(b); open('../out/COPY.ASM','w',newline='').write(o.replace('\n','\r\n')); print('COPYBEAST',len(b))
