"""Learns to pronounce English from Flite's lexicon: decision trees for each letter, small enough for the MicroBeast"""
import numpy as np,json,re,collections,heapq,math,sys
FIX=dict(read='r iy1 d',live='l ih1 v',microbeast='m ay1 k r ow0 b iy1 s t',feersum='f ih1 r s ax0 m',the='dh ax0',a='ax0',use='y uw1 z',lead='l iy1 d',wind='w ih1 n d',tear='t ih1 r',bow='b ow1',row='r ow1',close='k l ow1 z',amiga='ax0 m iy1 g ax0',speccy='s p eh1 k iy0',sinclair='s ih0 n k l eh1 r',tomato='t ax0 m aa1 t ow0',mum='m ah1 m',zed='z eh1 d',record='r eh1 k er0 d',object='aa1 b jh eh0 k t',present='p r eh1 z ax0 n t',minute='m ih1 n ax0 t')
VOW=set('aa ae ah ao aw ax ay eh er ey ih iy ow oy uh uw'.split())
def load():
    f=json.load(open('freq.json')); com=set(json.load(open('common.json'))); P={}
    for l in open('pron.txt'):
        w,*p=l.split(); p=FIX[w].split() if w in FIX else p
        q=[]
        for x in p:
            b=x.rstrip('012'); s=x[len(b):]; q.append(b if b not in VOW or b=='ax' or s!='1' else b+'1')
        if q: P[w]=q
    for w in FIX:
        if w not in P: P[w]=[x[:-1] if x[-1]=='0' else x for x in FIX[w].split()]
        com.add(w)
    return P,{w:1+2*math.log2(1+f.get(w,0))+(40 if w in com else 0) for w in P},com
def align(P,rounds=6):
    """which sounds come from which letter: none, one or two each"""
    cnt=collections.defaultdict(lambda:1e-3); tot=collections.defaultdict(lambda:1.); A={}
    for l in 'abcdefghijklmnopqrstuvwxyz':
        tot[l]=1.
    same=dict(b='b',c='k s ch sh',d='d',f='f',g='g jh',h='hh',j='jh',k='k',l='l',m='m',n='n ng',p='p',q='k',r='r er er1',s='s z sh zh',t='t ch sh th dh',v='v',w='w',x='k-s g-z z',y='y iy ay1 ih',z='z s')
    pr={}
    def score(l,u,first):
        if first:
            if not u: return -3.
            if len(u)==2: return -1. if (l=='x' and '-'.join(u) in('k-s','g-z')) else -4. if (l=='u' and u[0]=='y') or u[1].rstrip('1') in('l','m','n','r') or l in 'o' and u[0]=='w' else -9.
            a=u[0]; v=a.rstrip('1') in VOW
            if l in 'aeiou': return -1. if v else -6.
            return -.3 if a in same.get(l,'').split() else -5.
        return pr.get((l,u),-14.)
    for r in range(rounds):
        cnt=collections.Counter(); tot=collections.Counter(); 
        for w,p in P.items():
            n,m=len(w),len(p); 
            if m>2*n: A[w]=None; continue
            B=[{0:(0.,None)}]
            for i,l in enumerate(w):
                d={}
                for j,(s,_) in B[-1].items():
                    for k in(0,1,2):
                        if j+k>m or (m-j-k)>2*(n-i-1): continue
                        c=s+score(l,tuple(p[j:j+k]),r==0)
                        if j+k not in d or c>d[j+k][0]: d[j+k]=(c,k)
                B.append(d)
            if m not in B[-1]: A[w]=None; continue
            j=m; o=[]
            for i in range(n,0,-1): k=B[i][j][1]; o.append(tuple(p[j-k:j])); j-=k
            o.reverse(); A[w]=o
            for l,u in zip(w,o): cnt[l,u]+=1; tot[l]+=1
        pr={k:math.log(v/tot[k[0]]) for k,v in cnt.items()}
    return A,cnt
# what a tree can ask: is the letter at this place equal to X? or one of these groups?
GROUPS=['aeiouy','eiy','bdgvzmnlrwj','dlnrstzj','ptkcfsqx']      # values 27 to 31. 26 = off the end of the word
POS=[-1,1,-2,2,-3,3]
def feats(w,i): return [ord(w[i+k])-97 if 0<=i+k<len(w) else 26 for k in POS]
IN=np.zeros((32,27),bool)
for v in range(27): IN[v,v]=1
for g,s in enumerate(GROUPS):
    for c in s: IN[27+g,ord(c)-97]=1
def train(P,W,A,leaves,minw=3.):
    data={l:[[],[],[]] for l in 'abcdefghijklmnopqrstuvwxyz'}
    U=collections.Counter(u for a in A.values() if a for u in a); units=[u for u,c in U.most_common(64)]; uid={u:i for i,u in enumerate(units)}
    for w,a in A.items():
        if not a or any(u not in uid for u in a): continue
        for i,(l,u) in enumerate(zip(w,a)): d=data[l]; d[0].append(feats(w,i)); d[1].append(uid[u]); d[2].append(W[w])
    heap=[]; T={}; n=0
    def ent(c): s=c.sum(-1,keepdims=True); q=np.where(c>0,c*np.log(np.maximum(c,1e-12)/np.maximum(s,1e-12)),0); return -q.sum(-1)
    def best(X,Y,w):
        cl,y=np.unique(Y,return_inverse=True); K=len(cl); tot=np.bincount(y,w,K); node=dict(out=int(cl[tot.argmax()])); 
        if K==1: return node,None
        base=ent(tot); err=tot.sum()-tot.max(); g=(1e-9,None)
        for f in range(6):
            C=np.bincount(X[:,f]*K+y,w,27*K).reshape(27,K); C=IN@C; R=tot-C; ok=(C.sum(1)>=minw)&(R.sum(1)>=minw); gain=np.where(ok,base-ent(C)-ent(R),-1); v=int(gain.argmax())
            if gain[v]>g[0]: g=(float(gain[v]),(f,v))
        return node,g if g[1] else None
    for l,(X,Y,w) in data.items():
        X,Y,w=np.array(X,int),np.array(Y,int),np.array(w,float); node,g=best(X,Y,w); T[l]=node; n+=1
        if g: heapq.heappush(heap,(-g[0],id(node),node,g[1],X,Y,w))
    while heap and n<leaves:
        _,_,node,(f,v),X,Y,w=heapq.heappop(heap); m=IN[v][X[:,f]]; node['q']=(f,v)
        for k,s in(('yes',m),('no',~m)):
            c,g=best(X[s],Y[s],w[s]); node[k]=c
            if g: heapq.heappush(heap,(-g[0],id(c),c,g[1],X[s],Y[s],w[s]))
        n+=1
    def prune(t):
        if 'q' in t:
            prune(t['yes']); prune(t['no'])
            if 'q' not in t['yes'] and 'q' not in t['no'] and t['yes']['out']==t['no']['out']: t['out']=t['yes']['out']; del t['q'],t['yes'],t['no']
    for t in T.values(): prune(t)
    return T,units
def predict(T,units,w):
    o=[]
    for i,l in enumerate(w):
        t=T[l]; x=feats(w,i)
        while 'q' in t: t=t['yes'] if IN[t['q'][1],x[t['q'][0]]] else t['no']
        o+=units[t['out']]
    return fix(o)
def fix(o):
    """one main stress in every word"""
    v=[i for i,p in enumerate(o) if p.rstrip('1') in VOW]; s=[i for i in v if o[i][-1]=='1']
    for i in s[1:]: o[i]=o[i][:-1]
    if not s:
        c=[i for i in v if o[i]!='ax'] or v
        if c: o[c[0]]={'ax':'ah'}.get(o[c[0]],o[c[0]])+'1'
    return o
def code(T,units):
    """a leaf is 192 + its unit. A question is 32*place + what, then how far to skip if the answer is no (255 = a long way: two more bytes)"""
    def c(t):
        if 'q' not in t: return bytes([192+t['out']])
        y,n=c(t['yes']),c(t['no']); f,v=t['q']; return bytes([32*f+v])+(bytes([len(y)]) if len(y)<255 else bytes([255,len(y)&255,len(y)>>8]))+y+n
    return {l:c(t) for l,t in T.items()}
def size(T,units): return sum(map(len,code(T,units).values()))+2*len(units)+52
def test(T,units,P,W,com):
    ok=wk=wt=c=0; bad=[]
    for w,p in P.items():
        q=predict(T,units,w); r=[x.rstrip('1') for x in q]==[x.rstrip('1') for x in fix(list(p))]; ok+=r; wk+=W[w]*r; wt+=W[w]
        if w in com and w.isalpha(): c+=r; 
        if w in com and not r: bad.append(w)
    return ok/len(P),wk/wt,bad
