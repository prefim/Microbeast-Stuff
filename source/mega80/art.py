import math,random,colorsys
W,H=80,46
R=random.Random(7)
BAY=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
dith=lambda x,y:(BAY[y%4][x%4]+.5)/16-.5
clamp=lambda v:max(0,min(255,int(round(v))))
def hsv(h,s,v): return tuple(clamp(255*c) for c in colorsys.hsv_to_rgb(h%1,s,v))
def mix(a,b,t): return tuple(clamp(p+(q-p)*t) for p,q in zip(a,b))
def grad(stops,t):
    t=max(0,min(1,t))
    for (a,c),(b,d) in zip(stops,stops[1:]):
        if t<=b: return mix(c,d,(t-a)/(b-a))
    return stops[-1][1]
F={"R":["####.","#...#","####.","#..#.","#...#"],"C":[".####","#....","#....","#....",".####"],"2":["####.","....#",".###.","#....","#####"],"0":[".###.","#...#","#...#","#...#",".###."],"1":["..#..",".##..","..#..","..#..",".###."],"4":["#..#.","#..#.","#####","...#.","...#."],
"M":["#...#","##.##","#.#.#","#...#","#...#"],"E":["#####","#....","####.","#....","#####"],"G":[".####","#....","#.###","#...#",".###."],"A":[".###.","#...#","#####","#...#","#...#"],"D":["####.","#...#","#...#","#...#","####."],"O":[".###.","#...#","#...#","#...#",".###."]}
S=[]
def text(p,t,x0,y0,sx,sy,idx,sh):
    for dx,dy,c in((1,1,sh),(0,0,idx)):
        for n,ch in enumerate(t):
            for j in range(5):
                for i in range(5):
                    if F[ch][j][i]=="#":
                        for a in range(sy):
                            for b in range(sx): 
                                X=x0+n*6*sx+i*sx+b+dx;Y=y0+j*sy+a+dy
                                if X<W and Y<H: p[Y][X]=c
# 1 title: spinning rays, 0-11 rays, 12/13 letters, 14 shadow
def title():
    p=[[0]*W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            dx,dy=x-39.5,y-23; a=math.atan2(dy,dx)/(2*math.pi)+.0035*math.hypot(dx,dy)
            p[y][x]=int((a*7%1)*12)%12
    text(p,"RC2014",5,6,2,3,12,14); text(p,"MEGADEMO",16,30,1,2,13,14)
    N=48; pal=[]
    for f in range(N):
        q=[]
        for i in range(12):
            v=.5+.5*math.sin(2*math.pi*(i/12-f/24)); q.append(mix((10,0,40),hsv(.72+.18*math.sin(2*math.pi*f/N),.85,.95),v**1.4))
        q+=[hsv(f/N,.25+.2*math.sin(4*math.pi*f/N),1),mix((255,200,40),(255,255,255),.5+.5*math.sin(4*math.pi*f/N)),(0,0,0),(0,0,0)]; pal.append(q)
    return p,pal
def tunnel():
    p=[[0]*W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            dx,dy=x-39.5+3*math.sin(y/9),y-22.5; r=math.hypot(dx,dy)+.8; a=math.atan2(dy,dx)/(2*math.pi)
            d=13/math.log(2)*math.log(60/r)*.75
            sec=int((a*12)%12+d/16*1.5)%2
            p[y][x]=int(d+16*a*2+sec*8+dith(x,y)*.9)%16
    N=64; pal=[]
    for f in range(N):
        q=[]
        for i in range(16):
            u=(i+f/4)%16/16
            v=(.5+.5*math.cos(2*math.pi*u))
            q.append(mix((4,0,18),hsv(.52+.22*u+.0*f,1-.75*max(0,v-.8)*5*.5,1),v**1.6))
        pal.append(q)
    return p,pal
def plasma():
    p=[[0]*W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            v=math.sin(x*.11)+math.sin(y*.17+1)+math.sin((x+y*1.4)*.085+2)+math.sin(math.hypot(x-26,(y-14)*1.2)*.19)+.8*math.sin(math.hypot(x-60,y-36)*.23+1)
            p[y][x]=int(math.floor(v*6.2+dith(x,y)*1.0+40))%16
    N=96; pal=[]
    for f in range(N):
        q=[]
        for i in range(16):
            u=i/16+f/48; a=2*math.pi*u; h=2*math.pi*f/N
            q.append(tuple(clamp(127.5+127.5*math.sin(a+k+.9*math.sin(h+k))) for k in(0,2.1,4.2)))
        pal.append(q)
    return p,pal
def fire():
    # 0 black, zones 0-4 of heat with 3 phases each
    grid=[[R.random() for _ in range(41)] for _ in range(60)]
    def noise(x,y):
        i,j=int(x)%40,int(y)%59; a,b=x%1,y%1; a=a*a*(3-2*a);b=b*b*(3-2*b)
        g=lambda i,j:grid[j%60][i%41]
        return (g(i,j)*(1-a)+g(i+1,j)*a)*(1-b)+(g(i,j+1)*(1-a)+g(i+1,j+1)*a)*b
    p=[[0]*W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            t=(H-1-y)/(H-1); tongue=.55*noise(x/7,3.3)+.3*noise(x/3.1,9.1)+.25*noise(x/6+y/11,y/9)
            heat=1.12-t/(.28+.95*tongue)+.22*(noise(x/4,y/5+20)-.5)
            z=heat*5+dith(x,y)*.8
            if z<0: continue
            z=min(4,int(z)); ph=(y/3.1+2.6*noise(x/4.5,y/7+30)+.9*noise(x/2.2,40+y/4))
            p[y][x]=1+z*3+int(ph*1.0)%3
    st=[(0,(0,0,0)),(.18,(70,0,0)),(.42,(215,35,0)),(.66,(255,140,0)),(.85,(255,225,60)),(1,(255,255,225))]
    N=36; pal=[]
    for f in range(N):
        q=[(0,0,0)]
        for z in range(5):
            for k in range(3): q.append(grad(st,.14+z*.185+.13*math.sin(2*math.pi*(f/12+k/3))+.03*math.sin(2*math.pi*f/N+z)))
        pal.append(q)
    return p,pal
def land():
    # 0-2 sky, 3 far hills, 4 near hills, 5 grass, 6-11 water, 12 cloud, 13 sun, 14 star, 15 rock
    p=[[0]*W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            p[y][x]=max(0,min(2,int(y/24*3+dith(x,y)*1.6)))
    for _ in range(34):
        x,y=R.randrange(W),R.randrange(13)
        if p[y][x]==0: p[y][x]=14
    for y in range(H):
        for x in range(W):
            if (x-60)**2+(y-10)**2<=22: p[y][x]=13
    for cx,cy,w in((14,7,8),(20,5,6),(26,7,8),(42,13,7),(49,12,7),(71,17,6)):
        for y in range(H):
            for x in range(W):
                if ((x-cx)/w)**2+((y-cy)/2.1)**2<=1: p[y][x]=12
    far=lambda x:19-5*math.sin(x/9+1)-3*math.sin(x/4.3); near=lambda x:27-4*math.sin(x/13+3.6)-1.5*math.sin(x/5)
    for x in range(W):
        for y in range(H):
            if y>=far(x): p[y][x]=3
            if y>=near(x): p[y][x]=4
            if y>=34+2*math.sin(x/8): p[y][x]=5
    # cliff and fall
    for y in range(17,38):
        for x in range(W):
            if 24-.25*(y-17)<=x<=44+.3*(y-17)+math.sin(y)*.8: p[y][x]=15 if (x*3+y*5)%11 else 4
            if 30<=x<=38: p[y][x]=6+int((-y*.5+[0,1.4,.6,2,1,2.6,1.5,.4,1.2][x-30])%6)
    for y in range(38,H):
        w=6+(y-36)*4.2; c=34
        for x in range(W):
            if abs(x-c)<=w+1.5*math.sin(y*1.3): p[y][x]=6+int((-math.hypot((x-c)/4.5,(y-36))*1.2+dith(x,y)*.8)%6)
    for x in range(27,42):
        if p[37][x]!=5: p[37][x]=6+(x*5)%6
    for tx in(6,12,58,66,75):
        b=36+2*math.sin(tx/8)
        for y in range(H):
            for x in range(W):
                k=b-y
                if 1<=k<=9 and abs(x-tx)<=(9-k)*.42+.4: p[y][x]=15 if (x+y)%3 else 4
                if 0<=k<1 and x==tx: p[y][x]=15
    keys=[(0,dict(s=[(40,110,220),(90,160,240),(170,215,250)],h=[(95,120,165),(60,130,80),(70,165,55)],w=1,c=(250,250,255),u=(255,240,120),r=(105,88,75))),
     (.30,dict(s=[(40,110,220),(90,160,240),(170,215,250)],h=[(95,120,165),(60,130,80),(70,165,55)],w=1,c=(250,250,255),u=(255,240,120),r=(105,88,75))),
     (.45,dict(s=[(55,35,110),(205,75,95),(255,165,60)],h=[(95,45,95),(60,55,60),(75,85,40)],w=.7,c=(255,150,130),u=(255,110,30),r=(85,50,50))),
     (.60,dict(s=[(3,4,26),(9,12,48),(22,28,78)],h=[(16,20,48),(9,20,30),(10,30,24)],w=.32,c=(34,38,72),u=(225,230,245),r=(22,22,36))),
     (.82,dict(s=[(3,4,26),(9,12,48),(22,28,78)],h=[(16,20,48),(9,20,30),(10,30,24)],w=.32,c=(34,38,72),u=(225,230,245),r=(22,22,36))),
     (.92,dict(s=[(50,70,150),(180,130,170),(255,205,165)],h=[(110,95,135),(55,85,75),(65,120,55)],w=.75,c=(255,205,205),u=(255,215,150),r=(90,72,72)))]
    keys.append((1,keys[0][1]))
    N=168; pal=[]
    for f in range(N):
        t=f/N
        for (a,A),(b,B) in zip(keys,keys[1:]):
            if a<=t<b: break
        u=(t-a)/(b-a); u=u*u*(3-2*u); m=lambda k,i=None:mix(A[k],B[k],u) if i is None else mix(A[k][i],B[k][i],u)
        q=[m("s",i) for i in range(3)]+[m("h",i) for i in range(3)]; lw=A["w"]+(B["w"]-A["w"])*u
        for i in range(6):
            u6=(i/6+f/8)%1; v=(1-u6/.88)**1.5 if u6<.88 else (u6-.88)/.12*.6; c=mix((25,80,180),(240,252,255),v); q.append(tuple(clamp(z*lw+s*.12) for z,s in zip(c,q[2])))
        q+=[m("c"),m("u")]
        nt=max(0,1-abs(t-.71)/.14) ; nt=min(1,nt*2.2); tw=.75+.25*math.sin(2*math.pi*f/14)
        q+=[mix(q[0],(255,255,255),nt*tw),m("r")]; pal.append(q)
    return p,pal
def gem():
    g=(1+5**.5)/2
    # icosahedron with a five-fold axis up
    V=[(0,0,1)]+[(2/5**.5*math.cos(2*math.pi*k/5),2/5**.5*math.sin(2*math.pi*k/5),1/5**.5) for k in range(5)]+[(2/5**.5*math.cos(2*math.pi*(k+.5)/5),2/5**.5*math.sin(2*math.pi*(k+.5)/5),-1/5**.5) for k in range(5)]+[(0,0,-1)]
    faces=[(0,1+k,1+(k+1)%5) for k in range(5)]+[(1+k,1+(k+1)%5,6+k) for k in range(5)]+[(6+k,6+(k+1)%5,1+(k+1)%5) for k in range(5)]
    N=20; th=math.radians(48); hue=[.55,.86,.12]
    def frame(n):
        a=2*math.pi/5*n/N
        def tr(v):
            x=v[0]*math.cos(a)-v[1]*math.sin(a); y=v[0]*math.sin(a)+v[1]*math.cos(a); z=v[2]
            # view direction leans th from the axis
            return (x, y*math.cos(th)-z*math.sin(th), y*math.sin(th)+z*math.cos(th))
        P=[tr(v) for v in V]; pic=[[0]*W for _ in range(H)]; pal=[(0,0,0)]
        for fi,fc in enumerate(faces):
            A,B,C=[P[i] for i in fc]; nx=[(A[i]+B[i]+C[i])/3 for i in range(3)]; l=math.sqrt(sum(c*c for c in nx)); nx=[c/l for c in nx]
            L=(-.45,-.6,.66); d=max(0,sum(p*q for p,q in zip(nx,L))); 
            pal.append(mix(hsv(hue[fi//5],1,.26+.74*d),(255,255,255),max(0,d-.86)*5))
            if nx[2]<=0: continue
            Q=[(39.5+19.5*v[0],22.5+19.5*v[1]) for v in(A,B,C)]
            for y in range(H):
                for x in range(W):
                    s=[(Q[(i+1)%3][0]-Q[i][0])*(y-Q[i][1])-(Q[(i+1)%3][1]-Q[i][1])*(x-Q[i][0]) for i in range(3)]
                    if all(k>=0 for k in s) or all(k<=0 for k in s): pic[y][x]=fi+1
        return pic,pal
    fr=[frame(n) for n in range(N+1)]
    # one fifth of a turn later every face has taken the place of its neighbour
    old=fr[N][0]; new=fr[0][0]; mp={}
    for y in range(H):
        for x in range(W): mp.setdefault(new[y][x],{}).setdefault(old[y][x],0); mp[new[y][x]][old[y][x]]+=1
    mp={k:max(v,key=v.get) for k,v in mp.items()}
    return [f[0] for f in fr],[f[1] for f in fr[:N]],mp
if __name__=="__main__":
    from PIL import Image
    sh=Image.new("RGB",(80*8*3+20,46*8*2+10),(60,60,60)); T=[title(),tunnel(),plasma(),fire(),land()]
    fs,ps,mp=gem(); print(mp)
    for n,(p,pal,f) in enumerate([(a,b,8) for a,b in T]+[(fs[7],ps,7)]):
        im=Image.new("RGB",(80,46)); 
        for y in range(H):
            for x in range(W): im.putpixel((x,y),pal[f][p[y][x]])
        sh.paste(im.resize((640,368),0),((n%3)*650,(n//3)*378))
    sh.save("art.png")
