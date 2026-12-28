#define CHIPS_IMPL
#include <assert.h>
#include <string.h>
#include <deque>
#include <vector>
#include "z80.h"
#include "z80pio.h"
#include "i2c.hpp"
#include "display.hpp"
#include "rtc.hpp"
static uint8_t rom[1<<19],ram[1<<19]; static uint8_t pg[4]; static bool pen;
static z80_t cpu; static z80pio_t pio; static uint64_t pins,t_ps,cyc=125000; static uint8_t portB=0xff;
static I2c*i2c; static I2cDisplay*d1,*d2; static I2cRTC*rtc; static Digit dig[24];
static uint8_t kb[8]; // pressed bits per row
// simple 16550
static uint8_t lcr,mcr,scr; static int divisor=6; static std::deque<uint8_t> rxf,host; static std::vector<uint8_t> out;
static uint64_t txdone=0,rxnext=0; static long overrun=0; static int maxq=0; static int termdiv=6; static long badbaud=0;
static bool wrl,lastrd; static uint8_t rv; static int sq; static bool rop; static uint8_t rmask=0x80; static uint64_t rdone; static long fw_n;
static uint8_t rrd(uint32_t m){ if(rop){ if(t_ps>=rdone){sq=0;rop=false;return rom[m];} uint8_t d=rom[m]^rmask; rmask^=0x40; return d;} return rom[m]; }
static void flash(uint32_t m,uint8_t d){ if(sq==3&&t_ps>=rdone){sq=0;rop=false;}
 switch(sq){case 0:sq=(m==0x5555&&d==0xaa)?1:0;break;case 1:sq=(m==0x2AAA&&d==0x55)?2:0;break;case 2:sq=(m==0x5555&&(d&0xf0))?d:0;break;case 3:break;
 case 0xA0:rom[m]=d;fw_n++;rop=true;rdone=t_ps+20000000ULL;sq=3;break;case 0x80:sq=(m==0x5555&&d==0xaa)?0x81:0;break;case 0x81:sq=(m==0x2AAA&&d==0x55)?0x82:0;break;
 case 0x82:if(d==0x30){memset(rom+(m&~0xfffu),0xff,4096);rop=true;rdone=t_ps+25000000000ULL;sq=3;}else sq=0;break;default:sq=0;} }
struct Note{uint64_t t;}; static std::vector<uint64_t> spk;
static inline uint64_t chr(int d){return (uint64_t)(10.0*d*16*1e12/1843200.0);}
extern "C" {
void b_init(){ memset(ram,0x55,sizeof ram); memset(pg,0,4); pen=false; pins=z80_init(&cpu); z80pio_init(&pio);
 i2c=new I2c(Z80PIO_PB6,Z80PIO_PB7); d1=new I2cDisplay(0x50); d2=new I2cDisplay(0x53); rtc=new I2cRTC(0x6f,Z80PIO_PB5);
 for(int i=0;i<12;i++){d1->addDigit(&dig[i]);d2->addDigit(&dig[i+12]);} i2c->addDevice(d1);i2c->addDevice(d2);i2c->addDevice(rtc);}
void b_rom(const uint8_t*d,int n,int off){ if(!off)memset(rom,0xff,sizeof rom); memcpy(rom+off,d,n);}
uint8_t* b_ram(){return ram;} uint16_t b_pc(){return cpu.pc;} double b_ms(){return t_ps/1e9;}
int b_maxq(){int m=maxq;maxq=0;return m;}
void b_reset(){pins=z80_reset(&cpu);z80pio_reset(&pio);pen=false;memset(pg,0,4);rxf.clear();host.clear();divisor=6;lcr=mcr=0;}
long b_fw(){return fw_n;}
void b_key(int row,int bit,int down){ if(down)kb[row]|=1<<bit; else kb[row]&=~(1<<bit);}
void b_send(const uint8_t*d,int n){ if(host.empty()&&rxnext<t_ps)rxnext=t_ps+chr(termdiv); host.insert(host.end(),d,d+n);}
int b_pending(){return host.size();} long b_over(){return overrun;} long b_bad(){return badbaud;} void b_term(int d){termdiv=d;} int b_div(){return divisor;}
int b_recv(uint8_t*d,int n){ int k=out.size()<(size_t)n?out.size():n; memcpy(d,out.data(),k); out.erase(out.begin(),out.begin()+k); return k;}
void b_led(uint16_t*s,uint8_t*b){for(int i=0;i<24;i++){s[i]=dig[i].seg;int m=0;for(int j=0;j<15;j++)m=dig[i].bri[j]>m?dig[i].bri[j]:m;b[i]=m;}}
void b_bri(uint8_t*b){for(int i=0;i<24;i++)memcpy(b+16*i,dig[i].bri,16);}
int b_spk(double*o,int n){int k=spk.size()<(size_t)n?spk.size():n;for(int i=0;i<k;i++)o[i]=spk[i]/1e9;spk.clear();return k;}
void b_map(uint8_t*o){memcpy(o,pg,4);}
void b_run(double ms){ uint64_t end=t_ps+(uint64_t)(ms*1e9);
 while(t_ps<end){ t_ps+=cyc; pins=z80_tick(&cpu,pins)&Z80_PIN_MASK; pins|=Z80_IEIO;
  if((pins&(Z80_M1|Z80_IORQ|Z80_A7|Z80_A6|Z80_A5|Z80_A4))==(Z80_IORQ|Z80_A4))pins|=Z80PIO_CE;
  if(pins&Z80_A0)pins|=Z80PIO_BASEL; if(pins&Z80_A1)pins|=Z80PIO_CDSEL;
  Z80PIO_SET_PAB(pins,0xFF,portB); pins=z80pio_tick(&pio,pins); i2c->tick(&pins,t_ps); rtc->tick(&pins,t_ps);
  pins=(pins&~Z80_INT)|((pins&Z80PIO_INT)?Z80_INT:0); portB=Z80PIO_GET_PB(pins)&~0x10;
  if(!host.empty()&&t_ps>=rxnext){ uint8_t c=host.front();host.pop_front(); if(termdiv!=divisor){badbaud++;c^=0x55;} if(rxf.size()>=16)overrun++; else rxf.push_back(c); if((int)rxf.size()>maxq)maxq=rxf.size(); rxnext+=chr(termdiv);} 
  bool rdnow=(pins&Z80_MREQ)&&(pins&Z80_RD); bool wrnow=(pins&Z80_MREQ)&&(pins&Z80_WR); if(pins&Z80_MREQ){ uint16_t a=Z80_GET_ADDR(pins); int p=pen?pg[a>>14]:0; uint32_t m=pen?((a&0x3fff)|((p&0x1f)<<14)):a; bool r=pen&&(p&0xe0)==0x20; bool ro=!pen||(p&0xe0)==0;
   if(pins&Z80_RD){if(!(lastrd)){rv=r?ram[m]:ro?rrd(m):0xff;} Z80_SET_DATA(pins,rv);} else if((pins&Z80_WR)&&r)ram[m]=Z80_GET_DATA(pins); else if((pins&Z80_WR)&&ro&&!wrl)flash(m,Z80_GET_DATA(pins));
  } else if((pins&Z80_IORQ)&&!(pins&Z80_M1)){ uint16_t p=Z80_GET_ADDR(pins);
   if(pins&Z80_RD){ static uint64_t last=0; 
    if((p&0xf0)==0){uint8_t v=0;for(int i=0;i<8;i++)if(!((p>>(8+i))&1))v|=kb[i];Z80_SET_DATA(pins,0x3f&~v);} 
    else if((p&0xf0)==0x20){uint8_t v=0; switch(p&7){case 0:if(lcr&0x80)v=divisor;else if(!rxf.empty()){v=rxf.front();rxf.pop_front();}break;
      case 3:v=lcr;break;case 4:v=mcr;break;case 5:v=(rxf.empty()?0:1)|(t_ps>=txdone?0x40:0)|(t_ps+chr(divisor)>=txdone?0x20:0);break;case 6:v=0;break;case 7:v=scr;} Z80_SET_DATA(pins,v);} (void)last;
   } else if(pins&Z80_WR){ uint8_t v=Z80_GET_DATA(pins); if((p&0xf0)==0x70){if(p&4)pen=v&1;else pg[p&3]=v;}
    else if((p&0xf0)==0x20)switch(p&7){case 0:if(lcr&0x80)divisor=v;else{ if(divisor!=termdiv)v='~',badbaud++; out.push_back(v);
        /* one byte in shifter: THRE again as soon as it moves across */ txdone=(txdone>t_ps?txdone:t_ps)+chr(divisor);}break;
      case 2:if(v&2)rxf.clear();break;case 3:lcr=v;break;case 4:if((v^mcr)&8)spk.push_back(t_ps);mcr=v;break;case 7:scr=v;}
   }}
  lastrd=rdnow; wrl=wrnow;
 }}
}
