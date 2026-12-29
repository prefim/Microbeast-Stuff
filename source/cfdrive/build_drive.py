"""builds CFDRIVE. Run from this folder"""
import sys,re; sys.path.insert(0,'../../tools'); from asm80 import assemble
r=open('RESIDENT.ASM').read(); a,y=assemble(r.replace('@ORG@','100H')); b,_=assemble(r.replace('@ORG@','1211H')); y={k:v-0x100 for k,v in y.items()}
n=y['RESEND']; g=lambda q:bytearray((bytes(q)+bytes(600))[:n]); a,b=g(a),g(b[-len(a):] if len(b)>len(a) else b); rel=[];i=0
while i<n:
    if a[i]!=b[i]: v=(a[i]|a[i+1]<<8)-0x100; assert ((b[i]|b[i+1]<<8)-(v+0x100))&0xffff==0x1111,i; rel.append(i); a[i]=v&255; a[i+1]=v>>8; i+=2
    else: i+=1
d,z=assemble(open('DRIVER.ASM').read()); assert z['DEND']<=z['SBUF']; d=bytes(d)[0x7F00:]; assert d[0]==0xC3 and len(d)==z['DEND']-0x8000; D=lambda k,o=1:z[k]-0x8000+o
E=dict(RESLEN=n,DLEN=len(d),OPG1=y['PG1']+1,OPG2=y['PG2']+1,ODBUF=y['DBUF'],OOWB=y['OWB']+1,OOSEL=y['OSEL']+1,OOTRK=y['OTRK']+1,OORD=y['ORD']+1,OOWR=y['OWR']+1,ODPH=y['DPH'],ODSM=y['DSM'],OOFF=y['OFF'],OTRKV=y['TRK'],
 OXWB=y['XWB'],OXHOME=y['XHOME'],OXSEL=y['XSEL'],OXTRKR=y['XTRK'],OXRD=y['XRD'],OXWR=y['XWR'],OSEC1=D('VSEC1'),OSEC2=D('VSEC2'),OSEC3=D('VSEC3'),ODMA1=D('VDMA1'),ODMA2=D('VDMA2'),OXDPH1=D('VDPH1'),OXDPH2=D('VDPH2'),OXDPH3=D('VDPH3'),OXDSM=D('VDSM1'),OXOFF=D('VOFF1'),OXTRK=D('VTRK1'),OSIZ=D('SIZES',0))
db=lambda l,w='DB':('\n\t%s\t'%w).join(','.join(map(str,l[k:k+16])) for k in range(0,len(l),16))
P=dict(PPAGE="3a .. .. d3 71 3a .. .. d3 72"); pats='\n'.join(k+':\tDB\t'+db([q for x in v.split() for q in ((2,0) if x=='..' else (1,int(x,16)))]+[0]) for k,v in P.items())
s=open('CFDRIVE.SRC').read(); eq=''.join('%s\tEQU\t%d\n'%k for k in E.items()); s=s.replace('MARGIN\tEQU\tRESLEN\n',eq)
for k,v in dict(LIB=open('LIB.INC').read().rstrip('\n'),PATS=pats,RELS=db(rel,'DW'),RES=db(list(a)),DRV=db(list(d))).items(): s=s.replace('@%s@'%k,v)
c,w=assemble(s); c=c[:w['OLDSP']-0x100]
open('../out/CFDRIVE.COM','wb').write(c); open('../out/CFDRIVE.ASM','w',newline='').write(s.replace('\n','\r\n')); print('CFDRIVE',len(c),'resident',n,'driver',len(d))
