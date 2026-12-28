#!/usr/bin/env python3
"""rip.py - makes JUKEBOX tunes from your own ZX Spectrum tape files

  python rip.py AGENTX.TAP                 one tape
  python rip.py *.tap *.tzx                several
  python rip.py -o myfolder TRANTOR.TAP    choose where the results go

For each tune it knows, it writes NAME.BT, and NAME-BT.txt to paste into GET. Jet Set Willy makes an LED piano program instead. The file name of the tape doesn't matter:
it is recognised by what is inside. On Windows you can also drag tape files onto this script."""
import os,sys,glob,time
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[HERE,HERE+'/../tools']
import games as g,convert,chronos; from beastpack import pack
# name of the file, how to spot it: some bytes of the player and the address they load at, and how it should sound.
#   g: ticks in a frame. shift: how far up each voice moves, 2 is an octave. wide, cap, pt, po: loudness
TUNES=[
 dict(file='AGENTX',see=(0xF03C,"F3DD21F6F6DD22A3F6FD2124F8"),run=g.agentx,led='AGENT X - TIM FOLLIN',title='AGENT X by Tim Follin',g=2,shift=(2,2,2,2,2)),
 dict(file='AGENTX2',see=(0x680E,"F3218F88061036552336012336"),run=g.agentx2,led='AGENT X II - TIM FOLLIN',title='AGENT X II by Tim Follin',g=1,shift=(2,2,2,2,4)),
 dict(file='FUTURE',see=(0xAA50,"F3AF3287AE3285AE32BBAC32D5"),run=g.future,led='FUTURE GAMES - T FOLLIN',title='FUTURE GAMES by Tim Follin',g=4,through=True,shift=(2,2,2,1)),
 dict(file='TRANTOR',see=(0xA92E,"AF328CC6F3CD83C67E3216C532"),run=g.trantor,led='TRANTOR - D WHITTAKER',title='TRANTOR by David Whittaker',g=1,loop=3130,shift=(2,2),rate=18570.,wide=9.,cap=80,pt=16,po=25),
 dict(file='SSTEEL',see=(0xE79E,"67DD6B6A0E10AF08AF47B7A708"),run=g.steel,led='STAINLESS STEEL',title='STAINLESS STEEL - Mikro-Gen 1986',g=1,shift=(2,1),rate=3.5e6/96,duty=(56,56)),
 dict(file='JSWPIANO',see=(0x96A6,"016400AF5E53D3FE15200353EE18"),title='JET SET WILLY, for the LED piano'),
]
def find(bl):
    for b in bl:
        for t in TUNES:
            i=b.find(bytes.fromhex(t['see'][1]))
            if i>=0: return t,[(t['see'][0]-i,b)]
    for a,b in zip(bl,bl[1:]+[b'']):
        if len(a)==2506 and any(len(x)==27567 for x in bl): return dict(file='CHRONOS',title='CHRONOS by Tim Follin'),(next(x for x in bl if len(x)==27567),a)
    return None,None
def rip(path,out):
    bl=g.blocks(open(path,'rb').read()); t,parts=find(bl); n=os.path.basename(path)
    if not t: print("%s: no tune here that I know. See ripper/README.md for the list"%n); return False
    print("%s: found %s"%(n,t['title'])); t0=time.time()
    if t['file']=='JSWPIANO':                    # a program, not a tune for JUKEBOX
        sys.path.append(HERE+'/../source/piano'); from build_piano import willy; at,code=parts[0]; b,_=willy(code[0x8000-at:])
        os.makedirs(out,exist_ok=True); p=os.path.join(out,t['file']); open(p+'.COM','wb').write(b); open(p+'.txt','w',newline='').write(pack(t['file']+'.COM',b))
        print("  wrote %s.txt (paste this into GET) and %s.COM, %d bytes. Then type %s"%(p,t['file'],len(b),t['file'])); return True
    if t['file']=='CHRONOS': b=chronos.rip(*parts)
    else:
        def tell(s): print("\r  listening... %d:%02d"%(s//60,s%60),end='',flush=True)
        fr=t['run'](parts,tell); tell(fr[-1][1]/3.5e6); print("  converting...",end='',flush=True); b=convert.convert(fr,t); print()
    os.makedirs(out,exist_ok=True); p=os.path.join(out,t['file'])
    open(p+'.BT','wb').write(b); open(p+'-BT.txt','w',newline='').write(pack(t['file']+'.BT',b))
    print("  wrote %s-BT.txt (paste this into GET) and %s.BT, %d bytes, in %.0f seconds"%(p,t['file'],len(b),time.time()-t0)); return True
def main():
    a=sys.argv[1:]; out='tunes'
    if '-o' in a: i=a.index('-o'); out=a[i+1]; del a[i:i+2]
    if not a or a[0] in('-h','--help'): print(__doc__); return 0
    files=[f for x in a for f in (sorted(glob.glob(x)) if '*' in x else [x])]
    return 0 if all([rip(f,out) for f in files]) and files else 1
if __name__=="__main__":
    e=main()
    if os.name=='nt' and 'PROMPT' not in os.environ: input("Press Enter to close")      # started by dragging files onto it
    sys.exit(e)
