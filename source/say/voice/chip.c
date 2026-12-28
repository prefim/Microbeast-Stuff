/* Two models of the TMS5100. synth() mode 0 is the chip itself, after MAME's. z80syn() is what SPELLBEAST does, bit for bit */
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <stdlib.h>
static const int EN[16]={0,0,1,1,2,3,5,7,10,15,21,30,43,61,86,0};
static const int PT[32]={0,41,43,45,47,49,51,53,55,58,60,63,66,70,73,76,79,83,87,90,94,99,103,107,112,118,123,129,134,140,147,153};
static const int KT[10][32]={{-501,-497,-493,-488,-480,-471,-460,-446,-427,-405,-378,-344,-305,-259,-206,-148,-86,-21,45,110,171,227,277,320,357,388,413,434,451,464,474,498},
{-349,-328,-305,-280,-252,-223,-192,-158,-124,-88,-51,-14,23,60,97,133,167,199,230,259,286,310,333,354,372,389,404,417,429,439,449,506},
{-397,-365,-327,-282,-229,-170,-104,-36,35,104,169,228,281,326,364,396},{-369,-334,-293,-245,-191,-131,-67,-1,64,128,188,243,291,332,367,397},
{-319,-286,-250,-211,-168,-122,-74,-25,24,73,121,167,210,249,285,318},{-290,-252,-209,-163,-114,-62,-9,44,97,147,194,238,278,313,344,371},
{-291,-256,-216,-174,-128,-80,-31,19,69,117,163,206,246,283,316,345},{-218,-133,-38,59,152,235,305,361},{-226,-157,-82,-3,76,151,220,280},{-179,-122,-61,1,62,123,179,231}};
static const uint8_t CH[52]={0,0x2a,0xd4,0x32,0xb2,0x12,0x25,0x14,2,0xe1,0xc5,2,0x5f,0x5a,5,0xf,0x26,0xfc,0xa5,0xa5,0xd6,0xdd,0xdc,0xfc,0x25,0x2b,0x22,0x21,0xf,0xff,0xf8,0xee,0xed,0xef,0xf7,0xf6,0xfa,0,3,2,1};
static const int IS[8]={0,3,3,3,2,2,1,1};
/* frames: rows of 12 ints: energy index, pitch index, k1..k10 indexes. energy 15 = stop.
   mode 0: the chip, 14 bit sums. mode 1: 8 bit sums by table, with states = chip/scale and |k| in steps of 1/128
   returns samples, output scaled as the chip's 14 bit value */
static int wrap(int a,int m){ while(a>=m)a-=2*m; while(a<-m)a+=2*m; return a; }
int synth(const int*f,int n,int mode,double scale,int kstep,int16_t*out,int*peak,int*wraps){
  int e=0,p=0,k[10]={0},x[11]={0},pc=0,rng=0x1fff,o=0; int ounv=0,osil=1; *peak=0; *wraps=0; static int8_t T[129][256]; 
  if(mode) for(int a=0;a<=128;a++)for(int b=0;b<256;b++){double v=a*(double)(int8_t)b/128; T[a][b]=(int8_t)(int)floor(v+0.5);}
  for(int i=0;i<n;i++,f+=12){
    int stop=f[0]==15,sil=f[0]==0||stop,unv=f[1]==0; int inh=(!ounv&&unv&&!sil)||(ounv&&!unv)||(osil&&!sil);
    int te=stop?0:EN[f[0]],tp=PT[f[1]],tk[10]; for(int j=0;j<10;j++)tk[j]=(j>=4&&unv)?0:KT[j][f[2+j]];
    if(sil){tp=p;for(int j=0;j<10;j++)tk[j]=k[j];}
    /* IP 1..7 then 0 */
    for(int s=1;s<=8;s++){ int ip=s&7;
      if(!(inh&&ip)){ e+=(te-e)>>IS[ip]; p+=(tp-p)>>IS[ip]; for(int j=0;j<10;j++)k[j]+=(tk[j]-k[j])>>IS[ip]; }
      int unow= ip? ounv: (sil?ounv:unv);
      if(!ip&&inh)pc=0;
      for(int q=0;q<25;q++){
        int ex; if(unow)ex=(rng&1)?-64:64; else ex=(int8_t)CH[pc>51?51:pc];
        for(int r=0;r<20;r++){int b=((rng>>12)^(rng>>3)^(rng>>2)^rng)&1; rng=((rng<<1)|b)&0xffff;}
        int y;
        if(mode==0){ int u=(e*(ex<<6))>>9; for(int j=9;j>=0;j--){ u-=(k[j]*wrap(x[j],16384))>>9; if(j<9)x[j+1]=x[j]+((k[j]*wrap(u,16384))>>9);} x[0]=u; y=wrap(u,16384); }
        else { double ee=e*(ex*64.0)/512/scale; int u=(int)floor(ee+0.5); 
          for(int j=9;j>=0;j--){ int a=k[j]<0?-k[j]:k[j]; a=(a+2)>>2; a=(a+kstep/2)/kstep*kstep; if(a>127)a=127; int t=T[a][(uint8_t)x[j]]; u=k[j]<0?u+t:u-t; if(u!=(int8_t)u){(*wraps)++; u=u>0?127:-128;}
            if(j<9){ t=T[a][(uint8_t)u]; int w=k[j]<0?x[j]-t:x[j]+t; if(w!=(int8_t)w){(*wraps)++; w=w>0?127:-128;} x[j+1]=w; } }
          x[0]=u; y=(int)(u*scale); }
        if(y>*peak)*peak=y; if(-y>*peak)*peak=-y; out[o++]=y; if(++pc>=p)pc=0; } }
    if(!sil)ounv=unv; osil=sil; if(stop)break; }
  return o; }

/* the Z80 version, whole numbers only. gain: energies are EN*gain/64. returns samples, 8 bit */
static int hi7(int v){ return (2*v+128)>>8; }
int z80syn(const int*f,int n,int gain,int seed,int8_t*out,int*peak){
  int v[12]={0},t[12]={0}; int x[11]={0},pc=0,ounv=0,osil=1,o=0; unsigned rnd=seed; *peak=0;
  for(int i=0;i<n;i++,f+=12){ int stop=f[0]==15,sil=f[0]==0||stop,unv=f[1]==0; int inh=(!ounv&&unv&&!sil)||(ounv&&!unv)||(osil&&!sil);
    int g=(EN[f[0]]*gain+32)>>6; if(g>127)g=127; t[0]=stop?0:g*128;
    if(!sil){ if(!unv)t[1]=PT[f[1]]*128; for(int j=0;j<10;j++)t[2+j]=(j>=4&&unv)?0:KT[j][f[2+j]]*32; }
    for(int s=1;s<=8;s++){ int ip=s&7; if(!(inh&&ip)) for(int j=0;j<12;j++) v[j]+=(t[j]-v[j])>>IS[ip];
      int un=ip?ounv:(sil?ounv:unv); if(!ip&&inh)pc=0; int e=hi7(v[0]),p=hi7(v[1]),neg[10],a[10]; for(int j=0;j<10;j++){int k=hi7(v[2+j]);neg[j]=k<0;a[j]=k<0?-k:k;if(a[j]>127)a[j]=127;}
      for(int q=0;q<25;q++){ int ex; if(un){rnd=rnd*1103515245+12345;ex=(rnd>>16&1)?64:-64;}else{ if(pc>=p)pc=0; ex=pc<52?(int8_t)CH[pc]:0; pc++; }
        #define TT(A,B) (((A)*(B)+64)>>7)
        #define PK(Z) if(abs(Z)>*peak)*peak=abs(Z)
        int u=TT(e,ex); for(int j=9;j>=0;j--){ int m=TT(a[j],(int8_t)x[j]); u=neg[j]?u+m:u-m; PK(u); u=(int8_t)u; if(j<9){ m=TT(a[j],u); int w=neg[j]?x[j]-m:x[j]+m; PK(w); x[j+1]=(int8_t)w; } }
        x[0]=u; out[o++]=u; } }
    if(!sil)ounv=unv; osil=sil; if(stop)break; }
  return o; }
/* SAY: frames given as the filter wants them: loudness 0-127, pitch period (0 = hiss), k1..k10 in 1/128s */
int saysyn(const int*f,int n,int seed,int8_t*out,int*peak,int*wraps){
  int v[12]={0},t[12]={0}; int x[11]={0},pc=0,ounv=0,osil=1,o=0; unsigned rnd=seed; *peak=0; *wraps=0;
  for(int i=0;i<n;i++,f+=12){ int sil=f[0]==0,unv=f[1]==0; int inh=(!ounv&&unv&&!sil)||(ounv&&!unv)||(osil&&!sil);
    t[0]=f[0]*128; if(!sil){ if(!unv)t[1]=f[1]*128; for(int j=0;j<10;j++)t[2+j]=f[2+j]*128; }
    for(int s=1;s<=8;s++){ int ip=s&7; if(!(inh&&ip)) for(int j=0;j<12;j++) v[j]+=(t[j]-v[j])>>IS[ip];
      int un=ip?ounv:(sil?ounv:unv); if(!ip&&inh)pc=0; int e=hi7(v[0]),p=hi7(v[1]),neg[10],a[10]; for(int j=0;j<10;j++){int k=hi7(v[2+j]);neg[j]=k<0;a[j]=k<0?-k:k;if(a[j]>127)a[j]=127;}
      for(int q=0;q<25;q++){ int ex; if(un){rnd=rnd*1103515245+12345;ex=(rnd>>16&1)?64:-64;}else{ if(pc>=p)pc=0; ex=pc<52?(int8_t)CH[pc]:0; pc++; }
        #undef PK
        #define PK(Z) if(abs(Z)>*peak)*peak=abs(Z); if((Z)>127||(Z)<-128)++*wraps
        int u=TT(e,ex); for(int j=9;j>=0;j--){ int m=TT(a[j],(int8_t)x[j]); u=neg[j]?u+m:u-m; PK(u); u=(int8_t)u; if(j<9){ m=TT(a[j],u); int w=neg[j]?x[j]-m:x[j]+m; PK(w); x[j+1]=(int8_t)w; } }
        x[0]=u; out[o++]=u; } }
    if(!sil)ounv=unv; osil=sil; }
  return o; }
/* rms gain of one steady frame, in floating point, and the biggest value inside the filter */
void gain(const double*k,int per,double*rms,double*pk){ double x[11]={0},s=0,m=0; int pc=0,n=0; unsigned rnd=1;
  for(int i=0;i<900;i++){ double ex; if(per){ if(pc>=per)pc=0; ex=pc<52?(int8_t)CH[pc]:0; pc++; } else { rnd=rnd*1103515245+12345; ex=(rnd>>16&1)?64:-64; }
    double u=ex; for(int j=9;j>=0;j--){ u-=k[j]*x[j]; if(fabs(u)>m)m=fabs(u); if(j<9){x[j+1]=x[j]+k[j]*u; if(fabs(x[j+1])>m)m=fabs(x[j+1]);} } x[0]=u; if(i>=300){s+=u*u;n++;} }
  *rms=sqrt(s/n); *pk=m; }
