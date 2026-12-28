"""builds SAY. Run from this folder. say_data.inc is made by voice/gen.py"""
import sys; sys.path.insert(0,'../speech'); from speech import buildsay
import re
data=open('say_data.inc').read(); ID={k.lower():int(v) for k,v in re.findall(r'^P_(\w+)\tEQU\t(\d+)',data,re.M)}; mine=''
for l in open('mywords.txt'):
    w,*p=l.split('#')[0].split() or ['']
    if not w: continue
    assert re.fullmatch("[a-z']+",w) and p,"not a word I can add: "+l
    b=[27 if c=="'" else ord(c)-97 for c in w]; b[-1]|=128; s=[ID[x.rstrip('1')]|(64 if x[-1]=='1' else 0) for x in p]; s[-1]|=128; mine+='\tDB\t'+','.join(map(str,b+s))+'\t; '+w+'\n'
assert data.count('EXCS:\tDB\t0\n')==1; buildsay(open('say.src').read(),data.replace('EXCS:\tDB\t0\n','EXCS:\tDB\t0\n'+mine),'SAY')
