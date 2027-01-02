#!/usr/bin/env python3
"""Window minima on genuine binary-rich rows, for the prescribed colors 3 and 5.
No prime search. Exact arithmetic; optional pressure constants use sibling script."""
from functools import lru_cache
from math import comb,log
from fractions import Fraction
from pathlib import Path
from importlib import util
import sys

def digits(n,p):
    digs=[]
    while n:digs.append(n%p);n//=p
    return digs or [0]

def vcomb(n,j,p):
    z=0;power=p
    while power<=n:z+=j%power>n%power;power*=p
    return z

def vsmall(x,p):
    if not x:raise ValueError
    w=0
    while x%p==0:x//=p;w+=1
    return w

def window(n,lo,hi,p):
    """MSD-first minimization over [lo,hi] tracks high/low endpoint tightness
    and the required outgoing borrow; final incoming borrow must be zero."""
    if not 0<=lo<=hi<=n:raise ValueError((n,lo,hi))
    a=digits(n,p);b=digits(lo,p);c=digits(hi,p)
    b+=(len(a)-len(b))*[0];c+=(len(a)-len(c))*[0]
    state={(True,True,0):0}
    for N,B,C in reversed(list(zip(a,b,c))):
        nxt={}
        for (lb,ub,out),v in state.items():
            for j in range(B if lb else 0, (C if ub else p-1)+1):
                for incoming in (0,1):
                    if int(j+incoming>N)!=out:continue
                    key=(lb and j==B,ub and j==C,incoming)
                    nxt[key]=min(nxt.get(key,len(a)+1),v+out)
        state=nxt
    return min(v for (_,_,e),v in state.items() if not e)

def rootfloor(n,k):
    lo=0;hi=1<<((n.bit_length()+k-1)//k)
    while hi-lo>1:
        m=(hi+lo)//2
        if m**k<=n:lo=m
        else:hi=m
    return hi if hi**k<=n else lo

def shell(X):
    out=set();M=1
    while M<=2*X:
        a=max(1,(X+M-1)//M);b=min((2*X-1)//M,rootfloor((M-1)//3,3))
        for u in range(a+(a%2==0),b+1,2):
            n=M*u
            assert 3*u**3<M and n not in out
            out.add(n)
        M*=2
    return sorted(out)

def finite():
    checked=0
    for p in (3,5):
        for n in range(1,39):
            coeff=[vsmall(comb(n,j),p) for j in range(n+1)]
            for a in range(n+1):
                for b in range(a,n+1):
                    assert window(n,a,b,p)==min(coeff[a:b+1]);checked+=1
    print("all-interval independent exact-binomial minima:",checked)
    for X in (10**5,10**8,10**12):
        rows=shell(X)
        if X==10**5:
            assert rows==[n for n in range(X,2*X) if 3*(n//(n&-n))**3<(n&-n)]
        for p,A,B in ((3,13,40),(5,31,156)):
            ans=[0]*3
            for n in rows:
                # Width n^(4/5) rounded down, centered exactly at A*n/B.
                w=rootfloor(n**4,5)
                lo=max(4,(A*n-B*w+B-1)//B);hi=min(n//2,(A*n+B*w)//B)
                if lo>hi:continue
                s=vsmall(comb(n,3),p);v=window(n,lo,hi,p)
                for d in range(1,4):ans[d-1]+=s-v>=d
            print("X,p,A,B,rows,loss>=1,2,3:",X,p,A,B,len(rows),ans)

def constants():
    spec=util.spec_from_file_location("pressure",Path(__file__).with_name("pascal-ray-pressure.py"))
    pr=util.module_from_spec(spec);spec.loader.exec_module(pr)
    for p,A,B in ((3,13,40),(5,31,156),(3,1,3),(5,1,5),(3,1,5),(5,1,3)):
        r=pr.UniformRay(p,A,B);lo=Fraction(1,p);hi=Fraction(1)
        for _ in range(26):
            mid=(lo+hi)/2;a,b=r.bounds(mid,25)
            if mid*a<=1<=mid*b:a,b=r.bounds(mid,110)
            if mid*a>1:hi=mid
            elif mid*b<1:lo=mid
            else:break
        aa,bb=r.bounds(Fraction(1,p),100)
        gamma=1-log(float((aa+bb)/2),p);s=-log(float((lo+hi)/2),p)
        assert hi-lo<Fraction(1,10**6)
        print("p,A,B, t* bracket, indicative gamma,s*,delta*:",p,A,B,(str(lo),str(hi)),*(round(v,8) for v in (gamma,s,(1-s)/(4*gamma))))
if __name__=="__main__":
    finite()
    if "--constants" in sys.argv:constants()
