#!/usr/bin/env python3
"""Rigorous (upward integer rounding) Fourier envelopes for *every* source borrow trace.
Only p=3,5. NumPy is used purely for vectorized uint64 arithmetic. --full is optional."""
from collections import Counter,defaultdict
from functools import lru_cache
from math import comb,isqrt
from fractions import Fraction
import argparse
import numpy as np
S=1<<31
def digits(n,p):
    v=[]
    while n:v.append(n%p);n//=p
    return v or [0]
def subtrace(n,j,p):
    out=[];b=0
    for d in digits(n,p):
        b=int(j%p+b>d);out.append(b);j//=p
    assert not b and not j
    return tuple(out)
@lru_cache(None)
def table(p,M):
    assert p in (3,5) and M%p!=0 and M<=2_000_000
    t=[[0]*M,[S]*M]
    for l in range(2,p+1):
        den=l*l*M*M;row=[]
        for a in range(M):
            v=0
            for u in range(1,l):
                b=(a*u)%M;v+=(l-u)*min(b,M-b)**2
            num=(den-16*v)*S*S
            assert 0<=num<=den*S*S
            f=isqrt(num//den)
            row.append(f+(f*f*den<num))
        t.append(row)
    return np.array(t,dtype=np.uint64)
def envelope(n,p,M):
    """Returns D numerator over S: each actual full-trace residue atom <= D/(M*S)."""
    limb=table(p,M);phase=np.arange(M,dtype=np.int64)
    cur=[np.full(M,S,dtype=np.uint64),np.zeros(M,dtype=np.uint64)]
    for d in digits(n,p):
        nxt=[np.zeros(M,dtype=np.uint64),np.zeros(M,dtype=np.uint64)]
        for b in (0,1):
            for c in (0,1):
                l=d+1-b if not c else p-1-d+b
                if l<=0:continue
                # <= (2^31)^2 + 2^31-1 < 2^63
                z=(cur[b]*limb[l,phase]+(S-1))//S
                nxt[c]=np.maximum(nxt[c],z)
        cur=nxt;phase=(p*phase)%M
    assert int(cur[0][0])==S
    return int(np.sum(cur[0],dtype=np.uint64))
def target(n,w,k):
    """Upper mask of residues for genuine positive loss, including depth beyond k."""
    M=w**k
    if n<3:return []
    r=n%w
    if r>2:return []
    v=n-r;t=0
    while v%w==0:v//=w;t+=1
    x=t-int(w==3)
    if x<=0:return []
    if t>=k:
        small=w**min(1+int(w==3),k)
        return [j for j in range(M) if j%small<=r]
    # Only k low borrows are used. All later borrows can only help.
    q=1;z=np.zeros(M,dtype=np.uint32);index=np.arange(M,dtype=np.int64)
    for _ in range(k):
        q*=w;z+=(index%q>n%q)
    return np.flatnonzero(z<x)
def bound(n,p,w,k):
    M=w**k;bad=len(target(n,w,k))
    D=envelope(n,p,M)
    return Fraction(D,S),bad,min(Fraction(1),Fraction(D*bad,M*S))
def controls():
    num=0;cells=0;claims=0
    for n in range(8,160):
      for p,w,k in ((3,5,1),(5,3,2),(3,5,2),(5,3,3)):
        M=w**k
        tr=defaultdict(Counter);actual=defaultdict(list)
        for j in range(n+1):
            path=subtrace(n,j,p);tr[path][j%M]+=1
            actual[path].append(sum(subtrace(n,j,w))<sum(subtrace(n,3,w)))
        D,bad,P=bound(n,p,w,k);num+=1
        for pat,row in tr.items():
            tot=sum(row.values())
            assert M*max(row.values())<=tot*D
            assert sum(actual[pat])<=len(actual[pat])*P
            cells+=len(row);claims+=1
    return num,cells,claims
def run(h,wide=False):
    n=2**h
    for p,w,ks in ((3,5,range(2,8 if not wide else 9)),(5,3,range(2,10 if not wide else 12))):
        best=(Fraction(1),0,None)
        for k in ks:
            D,b,P=bound(n,p,w,k)
            if P<best[0]:best=P,k,(D,b)
        v,k,db=best
        if not k: print(h,p,w,"no nontrivial certificate");continue
        D,b=db
        atom=D/(w**k); half=min(Fraction(1),(v+atom)/(1-8*atom)) if 8*atom<1 else Fraction(1)
        print("h,p,w,depth,modulus,bad-residues,Fourier-envelope/scale,upper-loss =",
              h,p,w,k,w**k,b,D,v,"rounded",format(float(v),".8g"),"legal-half cap",half,format(float(half),".8g"),flush=True)
if __name__=="__main__":
    a=argparse.ArgumentParser();a.add_argument("--full",action="store_true");a.add_argument("--h",nargs="*",type=int,default=[60,600,1200]);q=a.parse_args()
    print("row/parameter tuples, trace-residue cells, complete-trace claims:",controls(),flush=True)
    for h in q.h:run(h,q.full)
