"""Makes ../say_data.inc: the awkward words, the pronouncing trees and the voice. Run make.sh, which does everything"""
import json,pickle,re,sys,numpy as np
from lts import *; import ref; from voice import PH as VPH,LEV
VOWS='pau aa ae ah ao aw ax ay eh er ey ih iy ow oy uh uw'.split(); PHN=VOWS+[p for p in VPH if p not in VOWS]; ID={p:i for i,p in enumerate(PHN)}
def ids(p): return [ID[x.rstrip('1')]|(64 if x[-1]=='1' else 0) for x in p]
def end(b): b=list(b); b[-1]|=128; return b
def wc(w): return end([27 if c=="'" else ord(c)-97 for c in w.lower()])
db=lambda v,n=24:"".join("\tDB\t"+",".join(str(int(x)) for x in v[i:i+n])+"\n" for i in range(0,len(v),n)); dw=lambda v,n=12:"".join("\tDW\t"+",".join(map(str,v[i:i+n]))+"\n" for i in range(0,len(v),n))
CON="""don't d ow1 n t|won't w ow1 n t|can't k ae1 n t|isn't ih1 z ax n t|aren't aa1 r n t|wasn't w aa1 z ax n t|weren't w er1 n t|doesn't d ah1 z ax n t|didn't d ih1 d ax n t|hasn't hh ae1 z ax n t|haven't hh ae1 v ax n t|hadn't hh ae1 d ax n t|wouldn't w uh1 d ax n t|couldn't k uh1 d ax n t|shouldn't sh uh1 d ax n t|mustn't m ah1 s ax n t
i'm ay1 m|i've ay1 v|i'd ay1 d|i'll ay1 l|you're y ao1 r|you've y uw1 v|you'd y uw1 d|you'll y uw1 l|he'd hh iy1 d|he'll hh iy1 l|she'd sh iy1 d|she'll sh iy1 l|we're w ih1 r|we've w iy1 v|we'd w iy1 d|we'll w iy1 l|they're dh eh1 r|they've dh ey1 v|they'd dh ey1 d|they'll dh ey1 l|who'll hh uw1 l|that'll dh ae1 t ax l|it'll ih1 t ax l|there'll dh eh1 r ax l|let's l eh1 t s|o'clock ax k l aa1 k|ain't ey1 n t|y'all y ao1 l
a ax|i ay1|the dh ax|mr m ih1 s t er|mrs m ih1 s ih z|ms m ih1 z|dr d aa1 k t er|vs v er1 s ax s|etc eh t s eh1 t er ax|mhz m eh1 g ax hh er t s|khz k ih1 l ow hh er t s|kb k ih1 l ow b ay t|mb m eh1 g ax b ay t|ok ow k ey1|cpu s iy p iy y uw1|usb y uw eh s b iy1|gpu jh iy p iy y uw1|uk y uw k ey1|usa y uw eh s ey1|eu iy y uw1|ai ey ay1|hmm hh ah1 m|shh sh|psst p s t|io ay ow1|tcp t iy s iy p iy1|ascii ae1 s k iy|ansi ae1 n s iy|bios b ay1 aa s|bdos b iy1 d aa s|asm ey eh s eh1 m|rtc aa r t iy s iy1|eprom iy1 p r aa m|i2c ay1|nasa n ae1 s ax|gui g uw1 iy|retro r eh1 t r ow|cyberman s ay1 b er m ae n|dalek d aa1 l eh k|daleks d aa1 l eh k s|exterminate eh k s t er1 m ax n ey t|zx z eh d eh1 k s|z eh1|prefim p r eh1 f ih m|recardo r ax k aa1 r d ow|mat m ae1 t|readme r iy1 d m iy|rising r ay1 z ih ng|jukebox jh uw1 k b aa k s|copybeast k aa1 p iy b iy s t|spellbeast s p eh1 l b iy s t|roadhog r ow1 d hh aa g|beastie b iy1 s t iy|megademo m eh1 g ax d eh m ow|chiptune ch ih1 p t uw n|beeper b iy1 p er|soldering s aa1 d er ih ng|colour k ah1 l er|colours k ah1 l er z"""
LET="ey1|b iy1|s iy1|d iy1|iy1|eh1 f|jh iy1|ey1 ch|ay1|jh ey1|k ey1|eh1 l|eh1 m|eh1 n|ow1|p iy1|k y uw1|aa1 r|eh1 s|t iy1|y uw1|v iy1|d ah1 b ax l y uw|eh1 k s|w ay1|z eh1 d".split('|')
NW="zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty thirty forty fifty sixty seventy eighty ninety hundred thousand million and".split()
ORD="zeroth first second third fourth fifth sixth seventh eighth ninth tenth eleventh twelfth thirteenth fourteenth fifteenth sixteenth seventeenth eighteenth nineteenth twentieth thirtieth fortieth fiftieth sixtieth seventieth eightieth ninetieth hundredth thousandth millionth and".split()
EXT="point dot minus plus equals percent at star hash dollars oh".split()
FW="the a an and or but of to in on at by for from with as is am are was were be been it its that this he she we they you i me him her us them my your his our their do does did has have had can will would could should if than so not there oh i'm it's".split()
def build():
    P,W,com=load(); A,_=align(P); T,U=train(P,W,A,5500); f=json.load(open('freq.json'))
    ex={}
    for l in CON.replace('\n','|').split('|'):
        w,*p=l.split()
        if w.replace("'",'').isalpha() and len(p) and not(w=='z'): ex[w]=p
    extra={w for w in ORD+NW+EXT if w not in P}; print('no known sound',extra)
    for w in ORD+NW+EXT:
        if w not in P: print('?',w,predict(T,U,w))
    rank=sorted((w for w in P if w not in ex and predict(T,U,w)!=fix(list(P[w]))),key=lambda w:-(W[w]+(60 if w in ORD+NW+EXT else 0)))
    soft=lambda p:[x.rstrip('1').replace('ih','ax') for x in p]
    rank=[w for w in rank if w in com or soft(predict(T,U,w))!=soft(P[w])]
    print('wrong common',sum(w in com for w in rank),rank[:60]); 
    for w in rank[:430]: ex[w]=fix(list(P[w]))
    V=ref.M; o="NVOICE\tEQU\t%d\n"%V['nv']+"".join("P_%s\tEQU\t%d\n"%(p.upper(),i) for p,i in ID.items())
    names=NW+EXT+ORD; assert len(NW)==32
    lay=NW+EXT; o+="".join("N%s\tEQU\t%d\n"%(k,lay.index(w)) for k,w in dict(HUND='hundred',THOU='thousand',MILL='million',AND='and',POIN='point',DOT='dot',MINU='minus',PLUS='plus',EQU='equals',PERC='percent',AT='at',STAR='star',HASH='hash',DOLL='dollars',OH='oh').items())+"NORD\tEQU\t%d\n"%len(lay)
    o+="; NUMBERS AND NAMES OF SYMBOLS, A = 0. EACH ENDS WITH ITS TOP BIT SET\nNWORDS:\n"+db(sum((wc(w) for w in lay+ORD),[]))+"; LITTLE WORDS\nFWORDS:\tDB\t254\n"+db(sum((wc(w) for w in FW),[])+[255])
    o+="; THE NAMES OF THE LETTERS\nLNAMES:\n"+db(sum((end(ids(l.split())) for l in LET),[]))
    o+="; %d WORDS THAT DO NOT FOLLOW THE RULES\nEXCS:\tDB\t0\n"%len(ex)+db(sum((wc(w)+end(ids(p)) for w,p in ex.items()),[])+[255])
    g=[sum(int(IN[27+k,v])<<k for k in range(5)) for v in range(27)]; o+="; WHICH GROUPS EACH LETTER IS IN\nGROUPS:"+db(g+[0])+"; THE SOUNDS A TREE CAN CHOOSE\nUNITS:\n"+db(sum((([*ids(u),255,255])[:2] for u in U),[]))
    c=code(T,U); o+="TREETB:\n"+dw(['TREE'+l.upper() for l in sorted(c)],8)+"".join("TREE%s:"%l.upper()+db(list(c[l])) for l in sorted(c))
    D=[]
    for p in PHN:
        if p=='pau': D+=[60,60]; continue
        D+=[ref.dur(p,False,False),ref.dur(p,True,False)] if p in VOWS else [round((ref.dur(p,False,False)+ref.dur(p,True,False))/2)]*2
    o+="; HOW LONG EACH SOUND LASTS IN THOUSANDTHS OF A SECOND, WEAK AND STRONG\nDURS:\n"+db(D)+"LOUDS:"+db(LEV)
    # the pairs, with ah left out because aa does its job
    K=[p for p in PHN if p!='ah']; R=[]; old={p:i for i,p in enumerate(VPH)}; B=len(VPH)
    for a in K:
        for b in K: n=(old[a]*B+old[b])*4; e=ref.ei[n:n+4]; R+=[int(x) for x in V['i1'][n:n+4]]+[int(x) for x in V['i2'][n:n+4]]+[int(e[0])|int(e[1])<<4,int(e[2])|int(e[3])<<4]
    o+="BOOK1:\n"+db(V['C1'].flatten()%256)+"BOOK2:\n"+db(V['C2'].flatten()%256)+"; EVERY PAIR OF SOUNDS: 4 FRAMES EACH\nPAIRS:\n"+db(R,30)
    open('../say_data.inc','w').write(o); print('bytes',len(R),sum(len(x) for x in c.values()),sum(len(w)+len(p) for w,p in ex.items()))
build()
