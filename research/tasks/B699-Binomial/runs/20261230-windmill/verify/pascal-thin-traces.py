#!/usr/bin/env python3
"""Integer checks for thin ternary borrow fibers; no third-party packages.
The optional --exponents checks a finite interval of rows 4*2^h.
Independent direct fibers are made from literal subtraction residues, not
from the rectangular model or the minimum transition."""
from argparse import ArgumentParser
from collections import Counter

def widths(n,j):
    m=1; x=j; y=n-j
    while x or y:
        x,u=divmod(x,3); y,v=divmod(y,3); s=u+v
        m*=1+min(s,4-s)
    return m
def trace(n,j):
    q=3; mask=bit=0
    while q<=n:
        if j%q>n%q: mask|=1<<bit
        bit+=1; q*=3
    return mask
def nxt(v,d,K):
    a,b=v
    if d==0: return min(a,K+1),min(2*a,3*b,K+1)
    if d==1: return min(2*a,b,K+1),min(a,2*b,K+1)
    return min(3*a,2*b,K+1),min(b,K+1)
def small(n,K):
    v=(1,K+1)
    while n and min(v)<=K:
        n,d=divmod(n,3);v=nxt(v,d,K)
    return v[0]
def graph(K):
    S=[(1,K+1,0)]; rows=[]; nodes={S[0]:0}
    for a,b,r in S:
        go=[]
        for d in range(3):
            q=(*nxt((a,b),d,K),(d-r)%4)
            if min(q[:2])>K: go.append(-1);continue
            if q not in nodes: nodes[q]=len(S);S.append(q)
            go.append(nodes[q])
        rows.append(go)
    return S,rows
def step(vec,rows):
    out=[0]*len(vec)
    for v,dests in zip(vec,rows):
        for q in dests:
            if q>=0:out[q]+=v
    return out
def exact_quad():
    S,rows=graph(4); D=len(S);assert D==15
    vec=[1]+[0]*(D-1)
    good=[int(a<=4 and r==0) for a,b,r in S]
    def scalar(v):return sum(i*j for i,j in zip(v,good))
    vals=[];vecs=[]
    for l in range(101):
        vals.append(scalar(vec));vecs.append(vec);vec=step(vec,rows)
    # e*T^2 (T-2I)^3 is fixed by T and annihilates the acceptance column.
    u=[a-6*b+12*c-8*d for a,b,c,d in zip(vecs[5],vecs[4],vecs[3],vecs[2])]
    assert step(u,rows)==u and scalar(u)==0
    assert vals[:5]==[1,1,2,5,13]
    assert all(32*vals[l]==2**l*(l*l-l+14) for l in range(2,101))
    print("15-state exact certificate:",u,"; counts",vals[:10])
def direct(N):
    ncols=fibs=0
    for n in range(N+1):
        tr=[trace(n,j) for j in range(n+1)]
        c=Counter(tr)
        for j,t in enumerate(tr):
            assert widths(n,j)==c[t]
        m=min(c.values())
        for K in (1,4,9,12,27,1000):assert small(n,K)==min(m,K+1)
        if n%4==0:
            assert all((v==1 or v>=4) for v in c.values())
            assert all(v==1 or v%4==0 or good9(v) for v in c.values())
        ncols+=len(tr);fibs+=len(c)
    for l in range(2,8):
        a=sum(small(n,4)<=4 for n in range(0,3**l,4))
        assert 32*a==(1<<l)*(l*l-l+14)
    print("literal columns and trace classes:",ncols,fibs)
def exponent_scan(H):
    K=4;mod=3**30;u=4
    # Only a short, exact low-word rejection is needed for most rows.
    S,rows=graph(4)
    ns={(a,b) for a,b,r in S}; ns.add((5,5))
    states=sorted(ns); ix={v:i for i,v in enumerate(states)}
    blk=3**6
    trans=[]
    for v in states:
        line=[]
        for b in range(blk):
            t=v; w=b
            for i in range(6): w,d=divmod(w,3);t=nxt(t,d,K)
            line.append(ix[t])
        trans.append(line)
    dead=ix[(5,5)];ok={};extended=0
    for h in range(H):
        w=u;state=ix[(1,5)]
        for _ in range(5):
            w,d=divmod(w,blk);state=trans[state][d]
            if state==dead:break
        if state!=dead:
            # Check 240 low trits (or all significant trits if fewer).
            extended+=1
            z=4*pow(2,h,3**240)%(3**240);v=(1,5)
            for _ in range(240):
                z,d=divmod(z,3);v=nxt(v,d,K)
                if min(v)>K:break
            if min(v)<=K:
                m=small(4<<h,4)  # whole integer, not a residue surrogate
                if m<=4:ok[h]=m
        u=(u+u)%mod
    assert ok=={h:v for h,v in ((0,1),(2,1),(4,4),(6,4),(8,1)) if h<H}
    print("exponents [0,H), extended low-word checks, exact accepted:",H,extended,ok)
def good9(v):
    while v>1 and v%9==0:v//=9
    return v==1
if __name__=="__main__":
    ap=ArgumentParser();ap.add_argument("--exponents",type=int,default=1_000_000)
    ap.add_argument("--max-row",type=int,default=2000); a=ap.parse_args()
    exact_quad();direct(a.max_row);exponent_scan(a.exponents)
