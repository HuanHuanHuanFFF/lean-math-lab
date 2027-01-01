#!/usr/bin/env python3
"""Fault tolerance for Boolean normalized matching; complete integer arithmetic.
Human-facing inputs: N, left rank k, right rank ell, witness-size cutoff u.
Selftest uses explicit colex words and explicit small graphs rather than the formula.
"""
from argparse import ArgumentParser
from fractions import Fraction
from functools import lru_cache
from itertools import combinations
from math import comb

def choose(t,k):
    return comb(t,k) if 0<=k<=t else 0

def digits(N,r,s):
    if not 0<=s<=comb(N,r):
        raise ValueError("illegal size")
    lim=N
    for k in range(r,0,-1):
        if not s: return
        lo,hi=k,lim
        while lo<hi:
            mid=(lo+hi+1)//2
            if comb(mid,k)<=s: lo=mid
            else: hi=mid-1
        s-=comb(lo,k);lim=lo-1
        yield k,lo
    assert s==0

def shadow(N,r,p,s):
    if s==0: return 0
    g=r-p
    return sum(choose(t,k-g) for k,t in digits(N,r,s))

def threshold(N,k,ell,u):
    assert 1<=k<ell<N
    r,p=N-k,N-ell
    A,B=comb(N,r),comb(N,p)
    assert 1<=u<A
    sizes={u}; pref=0
    for j,t in digits(N,r,u):
        x=pref+comb(t+1,j)
        if j>r-p and x<A: sizes.add(x)
        pref+=comb(t,j)
    scored=[(Fraction(A*shadow(N,r,p,s)-B*s,A-s),s) for s in sorted(sizes)]
    val=min(row[0] for row in scored)
    return val,[s for x,s in scored if x==val],sorted(sizes)

def bits(n,k):
    return sorted(sum(1<<i for i in a) for a in combinations(range(n),k))

def colex_exact(N,r,p):
    words=bits(N,r); below=bits(N,p)
    union=set(); ans=[0]
    for w in words:
        union.update(a for a in below if a&w==a)
        ans.append(len(union))
    return ans

def central(j):
    N=2*j+1;k=j-1;e=j;A=comb(N,k);B=comb(N,e)
    r=j+2
    v2,_,_=threshold(N,k,e,2)
    v3,_,_=threshold(N,k,e,3)
    assert v2==Fraction(A*(2*r-1)-2*B,A-2)
    assert 2*j<v2<2*j+1
    assert v3==min(Fraction(A*(3*r-3)-3*B,A-3),Fraction(A*comb(r+1,2)-(r+1)*B,A-(r+1)))
    max_weak=(7 if j==3 else 3*j-2 if j in (4,5) else 3*j-1)
    assert max_weak<=v3<max_weak+1
    return v2,v3,max_weak

def explicit_bad(j):
    N=2*j+1;k=j-1;e=j
    core=(1<<(k-1))-1
    L=bits(N,k);R=bits(N,e); A,B=len(L),len(R)
    _,_,max_weak=central(j)
    outside=list(range(k-1,N))
    S=[core | 1<<i for i in (outside if j==3 else outside[:3])]
    U=set(y for y in R if any(y&x==x for x in S))
    if j==3:
        m=len(outside)
        keep={core|1<<v|1<<outside[(i+1)%m] for i,v in enumerate(outside)}
        keep.add(core|1<<outside[0]|1<<outside[2])
    else:
        keep={a|b for a,b in combinations(S,2)}
        if j in (4,5): keep.add(S[0] | 1<<outside[3])
    D=U-keep
    assert len(D)==max_weak+1
    active=[y for y in R if y not in D]
    assert A*len(keep)<len(S)*len(active)
    assert min(A*sum(y&x==x for y in active)-len(active) for x in L)>0
    return len(L),len(R),len(S),len(D),len(keep)

def selftest(maxn):
    checked=0; cut=0
    for N in range(3,maxn+1):
        for k in range(1,N-1):
            for ell in range(k+1,N):
                r,p=N-k,N-ell
                W=colex_exact(N,r,p);A,B=comb(N,k),comb(N,ell)
                want=None
                for u in range(A-1,0,-1):
                    assert shadow(N,r,p,u)==W[u]
                    q=Fraction(A*W[u]-B*u,A-u)
                    want=q if want is None else min(want,q)
                    v,w,c=threshold(N,k,ell,u)
                    assert v==want and len(c)<=p+1
                    cut+=len(c);checked+=1
    # Full small family search for a check independent also of the KK compression step.
    families=0
    for N in range(3,7):
        for k in range(1,N-1):
            L=bits(N,k);A=len(L)
            if A>16: continue
            for ell in range(k+1,N):
                R=bits(N,ell);B=len(R)
                cols=[sum(1<<i for i,y in enumerate(R) if x&y==x) for x in L]
                sh=[0]*(1<<A); minima=[B+1]*(A+1)
                for z in range(1,(1<<A)-1):
                    v=z&-z;sh[z]=sh[z-v]|cols[v.bit_length()-1]
                    s=z.bit_count();minima[s]=min(minima[s],sh[z].bit_count());families+=1
                for s in range(1,A):
                    assert minima[s]==shadow(N,N-k,N-ell,s)
    for j in range(3,64): central(j)
    print("colex cutoff thresholds",checked,"candidate sizes checked",cut,"actual left families",families)
    for j in (3,4,5,6):
        print("j",j,central(j),"explicit nonlocal fault",explicit_bad(j))
if __name__=="__main__":
    p=ArgumentParser()
    p.add_argument("parameters",nargs="*",type=int,metavar="N k ell u")
    p.add_argument("--selftest",action="store_true")
    p.add_argument("--max-n",type=int,default=12)
    a=p.parse_args()
    if a.selftest: selftest(a.max_n)
    else:
        if len(a.parameters)!=4:p.error("pass N k ell u, or --selftest")
        v,w,c=threshold(*a.parameters)
        print("exact threshold",v,"attaining candidates",w,"tested candidates",c)
