"""A tiny language in Python syntax. The same source runs here as Python and compiles to 8080.
Every value is a signed 16-bit word. Globals: B byte, W word, S signed byte; arrays of each."""
import ast
FL={"==":("Z","NZ"),"!=":("NZ","Z"),"<":("C","NC"),">=":("NC","C")}
OPS={ast.Eq:"==",ast.NotEq:"!=",ast.Lt:"<",ast.GtE:">=",ast.Gt:">",ast.LtE:"<="}
class C:
    def __init__(s,src,var,arr,b1,b2,b0):
        s.v,s.a,s.b1,s.b2,s.b0=var,arr,b1,b2,b0; s.o=[]; s.n=0; s.strs={}; s.loc={}
        s.t=ast.parse(src); s.fn={f.name:[a.arg for a in f.args.args] for f in s.t.body}
        for f in s.t.body: s.func(f)
    def e(s,*l): s.o+= ["\t"+x for x in l]
    def L(s): s.n+=1; return "L%d"%s.n
    def lab(s,l): s.o.append(l+":")
    def name(s,n):
        if n in s.v: return "V_"+n,s.v[n]
        k=s.f+"_"+n; s.loc[k]=1; return "X_"+k,"W"
    def func(s,f):
        s.f=f.name; s.lp=[]; s.lab("F_"+f.name)
        for x in f.body: s.st(x)
        s.e("RET")
    def st(s,x):
        if isinstance(x,ast.Expr):
            if isinstance(x.value,ast.Constant): return
            s.x(x.value)
        elif isinstance(x,ast.Assign):
            assert len(x.targets)==1; s.store(x.targets[0],x.value)
        elif isinstance(x,ast.AugAssign): 
            t=x.target; s.store(t,ast.BinOp(t,x.op,x.value))
        elif isinstance(x,ast.If):
            a=s.L(); s.j(x.test,a,False)
            for y in x.body: s.st(y)
            if x.orelse:
                b=s.L(); s.e("JMP\t"+b); s.lab(a)
                for y in x.orelse: s.st(y)
                s.lab(b)
            else: s.lab(a)
        elif isinstance(x,ast.While):
            a,b=s.L(),s.L(); s.lab(a); s.j(x.test,b,False); s.lp.append((a,b))
            for y in x.body: s.st(y)
            s.lp.pop(); s.e("JMP\t"+a); s.lab(b)
        elif isinstance(x,ast.For):
            r=x.iter.args; r=[ast.Constant(0)]+r if len(r)==1 else r; k=ast.literal_eval(r[2]) if len(r)>2 else 1
            s.store(x.target,r[0]); a,b,c=s.L(),s.L(),s.L(); s.lab(a)
            s.j(ast.Compare(x.target,[ast.Lt() if k>0 else ast.Gt()],[r[1]]),b,False); s.lp.append((c,b))
            for y in x.body: s.st(y)
            s.lp.pop(); s.lab(c); s.store(x.target,ast.BinOp(x.target,ast.Add(),ast.Constant(k))); s.e("JMP\t"+a); s.lab(b)
        elif isinstance(x,ast.Return):
            if x.value: s.x(x.value)
            s.e("RET")
        elif isinstance(x,ast.Break): s.e("JMP\t"+s.lp[-1][1])
        elif isinstance(x,ast.Continue): s.e("JMP\t"+s.lp[-1][0])
        elif isinstance(x,(ast.Pass,ast.Global)): pass
        else: raise Exception(ast.dump(x))
    def con(s,e):
        if isinstance(e,ast.Constant) and isinstance(e.value,int): return e.value
        if isinstance(e,ast.UnaryOp) and isinstance(e.op,ast.USub):
            k=s.con(e.operand); return None if k is None else -k
    def isname(s,e): return isinstance(e,ast.Name)
    def simple(s,e): return s.con(e) is not None or (s.isname(e) and s.name(e.id)[1] in "BW")
    def de(s,e):
        k=s.con(e)
        if k is not None: s.e("LXI\tD,%d"%(k&65535)); return
        l,t=s.name(e.id)
        if t=="W": s.e("XCHG","LHLD\t"+l,"XCHG")
        else: s.e("LDA\t"+l,"MOV\tE,A","MVI\tD,0")
    def two(s,a,b,com):
        if s.simple(b): s.x(a); s.de(b)
        elif com and s.simple(a): s.x(b); s.de(a)
        else: s.x(a); s.e("PUSH\tH"); s.x(b); s.e("XCHG","POP\tH")
    def isbyte(s,e):
        return (s.isname(e) and s.name(e.id)[1]=="B") or (isinstance(e,ast.Subscript) and s.a[e.value.id]=="B")
    def lda(s,e):
        if s.isname(e): s.e("LDA\t"+s.name(e.id)[0])
        else:
            k=s.con(e.slice)
            if k is not None: s.e("LDA\tA_%s+%d"%(e.value.id,k))
            else: s.x(e.slice); s.e("LXI\tD,A_"+e.value.id,"DAD\tD","MOV\tA,M")
    def x(s,e):
        k=s.con(e)
        if k is not None: s.e("LXI\tH,%d"%(k&65535)); return
        if s.isname(e):
            l,t=s.name(e.id)
            if t=="W": s.e("LHLD\t"+l)
            elif t=="B": s.e("LDA\t"+l,"MOV\tL,A","MVI\tH,0")
            else: raise Exception(t)
        elif isinstance(e,ast.Subscript):
            n=e.value.id; t=s.a[n]; i=s.con(e.slice)
            if t=="W":
                if i is not None: s.e("LHLD\tA_%s+%d"%(n,2*i))
                else: s.x(e.slice); s.e("DAD\tH","LXI\tD,A_"+n,"DAD\tD","MOV\tE,M","INX\tH","MOV\tD,M","XCHG")
            else:
                s.lda(e)
                s.e("MOV\tL,A",*(["MVI\tH,0"] if t=="B" else ["RLC","SBB\tA","MOV\tH,A"]))
        elif isinstance(e,ast.UnaryOp): s.x(e.operand); s.e("CALL\tNEGH")
        elif isinstance(e,ast.BinOp):
            o=type(e.op); k=s.con(e.right)
            if o in(ast.LShift,ast.RShift):
                s.x(e.left)
                if o is ast.LShift:
                    if k==8: s.e("MOV\tH,L","MVI\tL,0")
                    else: s.e(*["DAD\tH"]*k)
                elif k==8: s.e("MOV\tL,H","MOV\tA,H","RLC","SBB\tA","MOV\tH,A")
                elif k==7: s.e("DAD\tH","SBB\tA","MOV\tL,H","MOV\tH,A")
                elif k>8: s.e("MOV\tL,H","MOV\tA,H","RLC","SBB\tA","MOV\tH,A",*["CALL\tASR1"]*(k-8))
                else: s.e(*["CALL\tASR1"]*k)
                return
            if o is ast.Add and k is not None and abs(k)<4: s.x(e.left); s.e(*["INX\tH" if k>0 else "DCX\tH"]*abs(k)); return
            if o is ast.Sub and k is not None: s.x(ast.BinOp(e.left,ast.Add(),ast.Constant(-k))); return
            s.two(e.left,e.right,o is not ast.Sub)
            if o is ast.Add: s.e("DAD\tD")
            elif o is ast.Sub: s.e("MOV\tA,L","SUB\tE","MOV\tL,A","MOV\tA,H","SBB\tD","MOV\tH,A")
            elif o is ast.Mult: s.e("CALL\tMULHD")
            elif o in(ast.BitAnd,ast.BitOr,ast.BitXor):
                m={ast.BitAnd:"ANA",ast.BitOr:"ORA",ast.BitXor:"XRA"}[o]; s.e("MOV\tA,L",m+"\tE","MOV\tL,A","MOV\tA,H",m+"\tD","MOV\tH,A")
            else: raise Exception(o)
        elif isinstance(e,(ast.Compare,ast.BoolOp)):
            f,g=s.L(),s.L(); s.j(e,f,False); s.e("LXI\tH,1","JMP\t"+g); s.lab(f); s.e("LXI\tH,0"); s.lab(g)
        elif isinstance(e,ast.Call):
            n=e.func.id; a=e.args
            if n=="pstr":
                t=a[0].value; s.strs.setdefault(t,"T%d"%len(s.strs)); s.e("LXI\tH,"+s.strs[t],"CALL\tPUTS"); return
            if n in s.b0: s.e("CALL\t"+s.b0[n])
            elif n in s.b1: s.x(a[0]); s.e("CALL\t"+s.b1[n])
            elif n in s.b2: s.two(a[0],a[1],False); s.e("CALL\t"+s.b2[n])
            else:
                p=s.fn[n]; assert len(p)==len(a),n
                if len(a)==1: s.x(a[0]); s.e("SHLD\tX_%s_%s"%(n,p[0]))
                elif all(s.simple(q) for q in a[1:]) and n!=s.f:
                    for q,w in zip(a,p): s.x(q); s.e("SHLD\tX_%s_%s"%(n,w))
                else:
                    for q in a: s.x(q); s.e("PUSH\tH")
                    for w in p[::-1]: s.e("POP\tH","SHLD\tX_%s_%s"%(n,w))
                for w in p: s.loc[n+"_"+w]=1
                s.e("CALL\tF_"+n)
        else: raise Exception(ast.dump(e))
    def store(s,t,v):
        if s.isname(t):
            l,ty=s.name(t.id); k=s.con(v)
            if ty=="W": s.x(v); s.e("SHLD\t"+l)
            elif k is not None: s.e("MVI\tA,%d"%(k&255),"STA\t"+l)
            else: s.x(v); s.e("MOV\tA,L","STA\t"+l)
            return
        n=t.value.id; ty=s.a[n]; i=s.con(t.slice)
        if i is not None:
            s.x(v); s.e(*(["SHLD\tA_%s+%d"%(n,2*i)] if ty=="W" else ["MOV\tA,L","STA\tA_%s+%d"%(n,i)])); return
        s.x(v); s.e("PUSH\tH"); s.x(t.slice)
        if ty=="W": s.e("DAD\tH")
        s.e("LXI\tD,A_"+n,"DAD\tD","POP\tD","MOV\tM,E",*(["INX\tH","MOV\tM,D"] if ty=="W" else []))
    def j(s,e,l,want):
        """jump to l if the truth of e equals want"""
        if isinstance(e,ast.UnaryOp) and isinstance(e.op,ast.Not): return s.j(e.operand,l,not want)
        if isinstance(e,ast.BoolOp):
            if isinstance(e.op,ast.And)!=want:
                for q in e.values: s.j(q,l,want)
            else:
                k=s.L()
                for q in e.values[:-1]: s.j(q,k,not want)
                s.j(e.values[-1],l,want); s.lab(k)
            return
        if isinstance(e,ast.Compare):
            assert len(e.ops)==1; o=OPS[type(e.ops[0])]; a,b=e.left,e.comparators[0]; k=s.con(b)
            g=lambda o:s.e("J%s\t%s"%(FL[o][0 if want else 1],l))
            if s.isbyte(a) and k is not None and 0<=k<255:
                s.lda(a)
                if o in("<=",">"): k+=1; o={"<=":"<",">":">="}[o]
                s.e("CPI\t%d"%k); return g(o)
            if k==0 and o in("==","!="): s.x(a); s.e("MOV\tA,H","ORA\tL"); return g(o)
            if k==0 and o in("<",">="):
                s.x(a); s.e("MOV\tA,H","ORA\tA","J%s\t%s"%("M" if (o=="<")==want else "P",l)); return
            s.two(a,b,False)
            if o in("<=",">"): s.e("XCHG"); o={"<=":">=",">":"<"}[o]
            s.e("CALL\t"+("CMPHD" if o in("==","!=") else "CMPS")); return g(o)
        if s.isbyte(e): s.lda(e); s.e("ORA\tA")
        else: s.x(e); s.e("MOV\tA,H","ORA\tL")
        s.e("J%s\t%s"%("NZ" if want else "Z",l))
class Py(ast.NodeTransformer):
    """the same source as ordinary Python, wrapping to 16 bits exactly as the 8080 would"""
    def __init__(s,var,arr): s.v,s.a=var,arr
    def w(s,e,f="w_"): return ast.Call(ast.Name(f,ast.Load()),[e],[])
    def visit_BinOp(s,n):
        s.generic_visit(n); return n if isinstance(n.op,(ast.RShift,ast.BitAnd,ast.BitOr,ast.BitXor)) else s.w(n)
    def visit_UnaryOp(s,n):
        s.generic_visit(n); return s.w(n) if isinstance(n.op,ast.USub) and not isinstance(n.operand,ast.Constant) else n
    def kind(s,t): return s.v.get(t.id,"W") if isinstance(t,ast.Name) else s.a[t.value.id]
    def fix(s,t,v): return s.w(v,{"B":"b_","W":"w_","S":"s_"}[s.kind(t)])
    def visit_Assign(s,n): n.value=s.visit(n.value); n.targets=[s.visit(n.targets[0])]; n.value=s.fix(n.targets[0],n.value); return n
    def visit_AugAssign(s,n):
        import copy
        t=copy.deepcopy(n.target); r=copy.deepcopy(t)
        for q in ast.walk(r):
            if hasattr(q,"ctx"): q.ctx=ast.Load()
        return s.visit(ast.Assign([t],ast.BinOp(r,n.op,n.value)))
    def visit_FunctionDef(s,n):
        s.generic_visit(n); n.body.insert(0,ast.Global(list(s.v))); return n
def topy(src,var,arr):
    t=Py(var,arr).visit(ast.parse(src)); return ast.unparse(ast.fix_missing_locations(t))
