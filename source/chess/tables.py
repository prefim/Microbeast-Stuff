"""How good each square is for each piece, in hundredths of a pawn, row 1 first, for White. Black's are upside down"""
def tables():
    c=lambda i:min(i,7-i)                       # 0 at the edge, 3 in the middle
    P=[[0]*8]+[[0]*8 for _ in range(6)]+[[0]*8]
    for r in range(1,7):
        for f in range(8):
            adv=[0,0,4,10,18,40,70][r]; mid=[0,0,6,18][c(f)]*(1 if r in(3,4) else .5 if r in(2,5) else 0); P[r][f]=round(adv+mid-(12 if r==1 and f in(3,4) else 0)+(6 if r==1 and f in(5,6,7,0,1,2) else 0)-(6 if r in(2,3) and f in(5,6) else 0))
    N=[[round(-46+13*(c(r)+c(f))+(6 if c(r)+c(f)>=4 else 0)-(4 if r==0 else 0)) for f in range(8)] for r in range(8)]
    B=[[round(-12+5*(c(r)+c(f))-(8 if r==0 else 0)+(8 if (r,f) in((1,1),(1,6)) else 0)) for f in range(8)] for r in range(8)]
    R=[[(18 if r==6 else 0)+(4 if f in(3,4) else 0)-(4 if f in(0,7) and r else 0)+(4 if r==0 and f in(3,4,5) else 0) for f in range(8)] for r in range(8)]
    Q=[[round(-8+3*(c(r)+c(f))-(2 if r==0 and f!=3 else 0)) for f in range(8)] for r in range(8)]
    K=[[(28 if (r,f)==(0,6) else 26 if (r,f)==(0,2) else 14 if (r,f) in((0,1),(0,7),(0,0)) else 0 if r==0 else -22-14*min(r-1,3)) for f in range(8)] for r in range(8)]
    E=[[-34+11*(c(r)+c(f)) for f in range(8)] for r in range(8)]
    return P,N,B,R,Q,K,E
def text():
    P,N,B,R,Q,K,E=tables(); db=lambda v:"\tDB\t"+",".join(map(str,v))+"\n"; o="PST0:\n"
    for t in(P,N,B,R,Q,K): o+="".join(db(r+[0]*8) for r in t)
    o+="PSTK2:\n"+"".join(db(r+[0]*8) for r in E)
    back=[4,2,3,5,6,3,2,4]; rows=[back,[1]*8]+[[0]*8]*4+[[9]*8,[x+8 for x in back]]
    return o+"START0:\n"+"".join(db(r+[0]*8) for r in rows)
