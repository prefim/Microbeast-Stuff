"""Builds every program in this repository. Needs Python 3 and nothing else.

  python build.py            build everything and compare it with ../com
  python build.py --install  also copy the results to ../com, ../paste and ../asm
"""
import sys,re,os,subprocess
HERE=os.path.dirname(os.path.abspath(__file__)); os.chdir(HERE); sys.path.insert(0,'../tools')
import asm80,beastpack
IO=open('common/BEASTIO.INC').read()
R=lambda p:open(p,encoding='latin1',newline='').read()
def beastify(s,title):
    """turns an RC2014 source into a MicroBeast one: its own console routines, no digital I/O board, a name on the LEDs"""
    s=s.replace('\r','').replace('\x1a','')
    for a,b in (("VCONST","VRST"),("VCONIN","VRIN"),("VCONO","VROT")):
        s,n=re.subn(r"SHLD\t%s\+1"%a,"SHLD\t%s+1"%b,s); assert n==1,(title,a,n)
    s=s.replace("\tSHLD\tVROT+1\n","\tSHLD\tVROT+1\n\tLXI\tH,VLMSG\n\tCALL\tVLED\n",1)
    s,n=re.subn(r"VCONST:\tJMP\t0\nVCONIN:\tJMP\t0\nVCONO:\tJMP\t0\n",lambda m:IO+"VLMSG:\tDB\t13,'%s',0\n"%title.center(23).rstrip().ljust(23),s); assert n==1,n
    s=re.sub(r"\tIN\tBTNPORT","\tMVI\tA,0FFH",s); return re.sub(r"\tOUT\tLEDPORT","\tDB\t0,0",s)
def save(name,s):
    b,_=asm80.assemble(s); open('out/%s.COM'%name,'wb').write(b); open('out/%s.ASM'%name,'w',encoding='latin1',newline='').write(s.replace('\r','').replace('\n','\r\n'))
def run(d,f): print('...',d+'/'+f,flush=True); subprocess.check_call([sys.executable,f],cwd=d,stdout=subprocess.DEVNULL)
os.makedirs('out',exist_ok=True)
save('GET',R('common/GET.ASM')); save('BAUD',R('common/BAUD.ASM'))
run('beastie','beastie_gen.py'); save('BEASTIE',R('out/BEASTIE.gen'))
save('DROP80',beastify(R('drop80/DROP80.ASM'),'DROP80')); save('DEEP80',beastify(R('deep80/DEEP80.ASM'),'DEEP80'))
run('mega80','build.py'); save('MEGA80',beastify(R('mega80/MEGA80.ASM'),'MEGA80'))
run('void80','build_mb.py'); save('VOID80',beastify(R('void80/VOID80MB.ASM'),'VOID80'))
run('bigbeast','build_big.py'); run('roadhog','build_hog.py'); run('jukebox','build_juke.py'); run('spell','build_spell.py')
run('clock','build_clock.py'); run('copybeast','build_copy.py'); run('say','build_say.py'); run('chess','build_chess.py'); run('classics','classics.py'); run('piano','build_piano.py'); run('cftest','build_cf.py'); run('cfdrive','build_drive.py')
bad=0
for f in sorted(os.listdir('out')):
    n,e=os.path.splitext(f)
    if e not in('.COM','.BT'): continue
    d=open('out/'+f,'rb').read(); p='../com/'+f; same=os.path.exists(p) and open(p,'rb').read()==d; bad+=not same
    print('%-13s %6d bytes  %s'%(f,len(d),'same as com/' if same else 'DIFFERENT from com/'))
    if '--install' in sys.argv:
        open(p,'wb').write(d); open('../paste/%s.txt'%(n if e=='.COM' else n+'-BT'),'w',newline='').write(beastpack.pack(f,d))
        a=n if e=='.COM' else n+'-BT'; open('../asm/%s.ASM'%a,'wb').write(open('out/%s.ASM'%a,'rb').read())
sys.exit(1 if bad and '--install' not in sys.argv else 0)
