"""Lists the words to learn from, words.txt, and how common they are, freq.json, from a spelling dictionary and any folders of English text"""
import re,os,sys,json,gzip,collections
C=collections.Counter()
for r in sys.argv[2:]:
    for d,_,fs in os.walk(r):
        for f in fs:
            if not re.search(r'\.(txt|pod|md|rst|html|gz|TXT)$|README|copyright',f): continue
            try: b=(gzip.open if f.endswith('gz') else open)(d+'/'+f,'rb').read(2000000).decode('utf8','ignore')
            except Exception: continue
            for w in set(re.findall(r"(?<![\w<&/.\\-])[a-z]{1,18}(?![\w/>;=(_-])",b)): C[w]+=1      # in how many files, not how many times
com=set(open('common.txt').read().split()); dic={l.split('/')[0].strip() for l in open(sys.argv[1],encoding='latin1')}
W={w.lower() for w in dic if re.fullmatch('[A-Za-z]{1,18}',w) and (w[1:].islower() or len(w)==1)}|{w for w in com if w.isalpha()}
open('words.txt','w').write("\n".join(sorted(W))); json.dump({w:C[w] for w in W},open('freq.json','w')); json.dump(sorted(com),open('common.json','w')); print(len(W),'words')
