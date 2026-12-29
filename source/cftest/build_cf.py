"""builds CFTEST. Run from this folder"""
import sys; sys.path.insert(0,'../../tools'); from asm80 import assemble
o=open('CFTEST.ASM').read(); b,y=assemble(o); assert y['STACK']<y['BUF']; b=b[:y['BASE']-0x100]
open('../out/CFTEST.COM','wb').write(b); open('../out/CFTEST.ASM','w',newline='').write(o.replace('\n','\r\n')); print('CFTEST',len(b))
