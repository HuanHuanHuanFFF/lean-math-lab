#!/usr/bin/env python3
"""Sharp rank gaps for named small colors only. Python 3, no dependencies."""
from itertools import product
from math import gcd
from collections import Counter

def vp_choose(n,k,p):
    # Legendre's factorial formula, independent of the digit-box predicate.
    aa,bb,cc=n,k,n-k
    e=0
    while aa:
        aa,bb,cc=aa//p,bb//p,cc//p
        e+=aa-bb-cc
    return e

def vp(n,p):
    a=0
    while n%p==0:
        a+=1;n//=p
    return a

def crt(a,m,b,n):
    return (a+m*((b-a)*pow(m,-1,n)%n))%(m*n)

def check_witness(p,w,M,r):
    a=r+1
    period=next(i for i in range(1,M+1) if pow(p,i,M)==1)
    es=[period*i for i in range(1,a+2)]
    f=next(i for i in range(es[-1]+1,es[-1]+M+1) if pow(p,i,M)==M-1)
    starts=p**f
    cols=sorted(starts+sum(b*p**e for b,e in zip(bits,es))
                for bits in product((0,1),repeat=len(es)))
    L=p**(f+1);rowLow=2*p**f+sum(p**e for e in es)
    T=M*w
    while T<=cols[-1]:T*=w
    R=T-M+r
    # Small positive odd part; h is chosen before taking its representative so
    # 2^h > 3U^3 automatically. These concrete witnesses need no discrete logs.
    h=4*((3*(2*L*T).bit_length()+8)//4+1)
    U=crt(rowLow*pow(2,-h,L)%L,L,R*pow(2,-h,T)%T,T)
    if not U%2:U+=L*T
    n=U<<h
    assert n%L==rowLow and n%T==R and 3*U**3 < (1<<h) and n>=2*cols[-1]
    assert vp_choose(n,3,w)==1
    assert all(vp_choose(n,j,p)==0 for j in cols)
    # Verify the ENTIRE ordered source-zero packet in its numerical slab by
    # independently listing the low base-p digits allowed by actual n.
    choices=[0]
    for i in range(f):
        choices=[z+k*p**i for z in choices for k in range(n//p**i%p+1)]
    assert cols==sorted(starts+x for x in choices)
    vw=[vp_choose(n,j,w) for j in cols]
    assert vw[0]>0 and vw[-1]>0 and vw[1:-1]==[0]*(2**(a+1)-2)
    print(f"  source={p} target={w} r={r}: h={h}, U={U}, first={cols[0]}, last={cols[-1]}, "
          f"exact missing run={len(vw)-2}, endpoint depths=({vw[0]},{vw[-1]})",
          flush=True)

def longest(bits):
    z=out=0
    for x in bits:
        z=z+1 if x else 0
        out=max(z,out)
    return out

def boxes(m,a,p):
    # All possible low a free rows, mod translation. Their supports exceed a.
    # Longer words cannot fit one of these whole blocks: a crossing only needs
    # one suffix and one prefix, each with arbitrary upper-digit offsets.
    # Fewer than a free digits have at most the internal maximum recorded here;
    # include these prefixes separately in the enumeration.
    widths=range(2,p+1)
    # Restrict to weights that genuinely occur as powers of the source base;
    # all units for (3,5) and (5,9), and each can recur arbitrarily often.
    ws={pow(p,i,m) for i in range(m)}
    assert len(ws)==sum(gcd(i,m)==1 for i in range(m))
    states=[(0,)]
    total=0;best=0
    for dep in range(a+1):
        for s in states:
            pre=suf=0
            for shift in range(m):
                bits=[(z+shift)%m<a for z in s]
                best=max(best,longest(bits))
                if dep==a:
                    assert not all(bits)
                    pre=max(pre,next(i for i,b in enumerate(bits) if not b))
                    suf=max(suf,next(i for i,b in enumerate(reversed(bits)) if not b))
            if dep==a:best=max(best,pre+suf)
        total+=len(states)
        if dep<a:
            states=[tuple((z+j*w)%m for j in range(ell) for z in s)
                    for s in states for ell in widths for w in ws]
    assert best==2**(a+1)-2,(p,m,a,best)
    return total,best

def main():
    for p,w,m in [(3,5,5),(5,3,9)]:
        for r in range(3):
            total,b=boxes(m,r+1,p)
            print(p,w,r,"box shapes",total,"upper-bound maximum",b,flush=True)
            check_witness(p,w,m,r)

if __name__=="__main__":main()
