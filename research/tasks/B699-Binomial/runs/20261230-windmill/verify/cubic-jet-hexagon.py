#!/usr/bin/env python3
"""Independent finite controls for cubic-jet-hexagon.md, Python 3 stdlib.
Ranks use two finite fields; these checks are not the characteristic-zero proof."""
from math import comb
from itertools import product
from functools import reduce
from operator import mul

S=[(1,0),(0,1),(2,0),(1,1),(0,2)]
def rank(rows,p):
    basis={}
    for r in rows:
        r=[v%p for v in r]
        for j in sorted(basis):
            if r[j]:
                c=r[j]; b=basis[j]
                r[j:]=[(x-c*y)%p for x,y in zip(r[j:],b[j:])]
        if any(r):
            j=next(i for i,v in enumerate(r) if v); c=pow(r[j],-1,p)
            basis[j]=[v*c%p for v in r]
    return len(basis)
def jetdim(d,m,p):
    mon=[(a,k-a) for k in range(d+1) for a in range(k+1)]
    rows=([comb(a,e)*comb(b,f)*x**(a-e)*y**(b-f) if a>=e and b>=f else 0
          for a,b in mon] for (x,y),mult in zip(S,m) for w in range(mult)
          for e in range(w+1) for f in [w-e])
    return len(mon)-rank(rows,p)
def triples(s):
    return [(a,b,3*s-a-b) for a in range(2*s+1) for b in range(2*s+1)
            if 0<=3*s-a-b<=2*s]
def form(s,t,x,y):
    a,b,c=t
    return (1-y)**a*x**b*(x+2*y-2)**c*(1-x)**(2*s-a)*(2*x+y-2)**(2*s-b)*y**(2*s-c)
def multilin(roots):
    co=[1]
    for a in roots:
        nc=[0]*(len(co)+1)
        for i,b in enumerate(co):nc[i]-=a*b;nc[i+1]+=b
        co=nc
    return co
def roots(s,t,n):
    a,b,c=t
    return [n-1]*a+[0]*b+[2*n-2]*c+[1]*(2*s-a)+[2-n]*(2*s-b)+[n]*(2*s-c)
def main():
    jet=point=row=coeff=sem=0
    for p in (101,1009):
        for s in range(4):
            T=triples(s); dim=3*s*(s+1)+1
            assert len(T)==dim
            for m in range(3*s,3*s+3):
                assert jetdim(2*m+s,[m]*5,p)==dim;jet+=1
            assert jetdim(6*s,[3*s]*2+[2*s]*3,p)==dim;jet+=1
            # Evaluation on a triangular unisolvent grid verifies independence.
            assert rank(([form(s,t,x,z-x) for t in T] for z in range(6*s+1)
                         for x in range(z+1)),p)==dim;point+=1
            for n in [-7,0,3,11,36]:
                A=[multilin(roots(s,t,n)) for t in T]
                assert rank(A,p)==(6*s if s else 1);row+=1
                for co,t in zip(A,T):
                    if s: assert co[-2]==-3*s*n*co[-1]
                    coeff+=1
                    # The connector forms and monic restrictions differ only by sign.
                    for x in (-5,7):
                        val=sum(b*x**j for j,b in enumerate(co))
                        sign=(-1)**(t[2]+(2*s-t[0])+(2*s-t[2]))
                        assert sign*val==form(s,t,x,n-x)
    atom=triples(1); now={(0,0,0)}
    for s in range(1,18):
        now={tuple(i+j for i,j in zip(q,r)) for q in now for r in atom}
        assert now==set(triples(s));sem+=len(now)
    print(f"jet ranks {jet}, connector independence {point}, row ranks {row}, "
          f"exact coefficient/control pairs {coeff}, graded lattice points {sem}")
if __name__=='__main__': main()
