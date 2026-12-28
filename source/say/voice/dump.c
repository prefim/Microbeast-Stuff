/* pulls what SAY needs out of Flite: dump lex | dump phones <file of phone strings> outdir | dump text <file> */
#include "flite.h"
#include "cst_lexicon.h"
#include "cst_synth.h"
#include <stdio.h>
#include <string.h>
cst_voice *register_cmu_us_kal(const char*); extern cst_lexicon cmu_lex; cst_lexicon *cmu_lex_init(void);
int main(int c,char**v){ flite_init(); cst_voice*vo=register_cmu_us_kal(NULL); cst_lexicon*l=cmu_lex_init();
 if(!strcmp(v[1],"lex")){ const unsigned char*d=l->data; int n=l->num_bytes; 
   for(int p=0;p<n;p++) if(d[p]==255){ char w[200]="",ph[400]=""; 
     for(int q=p+1;q<n&&d[q];q++) if(l->entry_hufftable) strcat(w,l->entry_hufftable[d[q]]); else {int z=strlen(w);w[z]=d[q];w[z+1]=0;}
     for(int q=p-1;q>=0&&d[q];q--) for(const char*r=l->phone_hufftable[d[q]];*r;r++){ strcat(ph," "); strcat(ph,l->phone_table[(unsigned char)*r]); }
     printf("%s%s\n",w,ph);} return 0; }
 char line[4000]; FILE*f=fopen(v[2],"r"); int k=0;
 if(!strcmp(v[1],"words")){ while(fgets(line,4000,f)){ line[strcspn(line,"\n")]=0; cst_val*p=lex_lookup(l,line,NULL,NULL); printf("%s",line); for(const cst_val*q=p;q;q=val_cdr(q))printf(" %s",val_string(val_car(q))); printf("\n"); delete_val(p);} return 0; }
 while(fgets(line,4000,f)){ line[strcspn(line,"\n")]=0; if(!*line)continue; cst_utterance*u= !strcmp(v[1],"phones")?flite_synth_phones(line,vo):flite_synth_text(line,vo);
   printf("U %s\n",line); 
   for(const cst_item*s=relation_head(utt_relation(u,"Segment"));s;s=item_next(s)){ const char*st=ffeature_string(s,"R:SylStructure.parent.stress"),*acc=ffeature_string(s,"R:SylStructure.parent.accented");
     printf("S %s %.4f %s %s %s %s\n",item_feat_string(s,"name"),item_feat_float(s,"end"),st,acc,ffeature_string(s,"R:SylStructure.parent.syl_break"),ffeature_string(s,"R:SylStructure.parent.parent.name")); }
   const cst_relation*t=utt_relation(u,"Target"); if(t&&!strcmp(v[1],"text")) for(const cst_item*s=relation_head(t);s;s=item_next(s)) printf("F %.3f %.1f\n",item_feat_float(s,"pos"),item_feat_float(s,"f0"));
   if(c>3){ char o[300]; sprintf(o,"%s/%05d.wav",v[3],k); cst_wave_save_riff(utt_wave(u),o);} k++; delete_utterance(u); }
 return 0; }
