#!/usr/bin/env python3
"""Checks the no-direction theorem's filtered dimensions and exponents.
Requires only Python 3.8+. All ranks are of six fixed geometric points;
no factoring, witness search, number-theory datasets, or arbitrary bad-pair test.
"""
from math import comb
from fractions import Fraction as Q
P=[(0,0),(1,0),(0,1),(2,0),(1,1),(0,2)]
def C2(k): return k*(k+1)//2
def dim(s):return (19*s*s+9*s+2)//2
def parallel(s,t):
    R=7*s-t
    if R<5*s:return 0
    if R<6*s:return 3*(R-5*s)*(R-5*s+1)+1
    return comb(R+2,2)-2*C2(3*s)-3*C2(2*s)
def origin_lower(s,k):
    b=max(0,k-2*s)//2; f=max(0,k-5*s)
    R=7*s-2*b-f
    m=[k-2*b-f,3*s-b,3*s-b,2*s-b,2*s-f,2*s-b]
    assert min(m)>=0
    h=comb(R+2,2)-sum(C2(q) for q in m)
    ff=(dim(s)-C2(k)+max(0,k-2*s)**2//2+C2(max(0,f-1)))
    assert h==ff
    return h
def direct(deg,m,p):
    # Row-reduce the original point/Taylor requirements; does NOT use any
    # line-factor removal, residual dimension or Hilbert-polynomial shortcut.
    ex=[(i,t-i) for t in range(deg+1) for i in range(t+1)]
    b={}
    for (x,y),q in zip(P,m):
      for t in range(q):
       for a in range(t+1):
        c=t-a
        row=[(comb(i,a)*comb(j,c)*pow(x,i-a,p)*pow(y,j-c,p))%p
             if i>=a and j>=c else 0 for i,j in ex]
        for ix in sorted(b):
            z=row[ix]
            if z:
                ri=b[ix];row=[(v-z*w)%p for v,w in zip(row,ri)]
        pivot=next((i for i,v in enumerate(row) if v),None)
        if pivot is not None:
            z=pow(row[pivot],-1,p);b[pivot]=[v*z%p for v in row]
    return len(ex)-len(b)
def run():
    cases=0
    for s in range(1,3):
      for p in (101,1009):
       for k in range(6*s+1):
        h=direct(7*s,[k,3*s,3*s,2*s,2*s,2*s],p)
        assert h>=origin_lower(s,k),(s,p,k,h)
        cases+=1
       for t in range(2*s+2):
        h=direct(7*s-t,[0,3*s,3*s,2*s,2*s,2*s],p)
        assert h==parallel(s,t),(s,p,t,h)
        cases+=1
    for s in range(1,150):
        H=sum(parallel(s,t) for t in range(1,2*s+1))
        M=sum(origin_lower(s,k) for k in range(1,6*s+1))
        assert 6*H==s*(43*s*s+3*s+2)
        assert 6*M==s*(191*s*s+78*s+19)
        assert Q(2*s*dim(s)-2*H,M-H)==Q(4*(7*s*s+12*s+2),148*s*s+75*s+17)
    assert Q(7,37)<Q(1,5)<Q(1,4)
    assert 3**60>2**91 and 3**8<2**13
    t,b=Q(49,200),Q(1,25)
    assert 7<Q(37)*t and 191*(t-b)>28+43*t
    print('direct modular six-point/line-flag dimensions:',cases)
    print('149 exact integer levels and finite-parameter threshold identities passed')
    print('named row lies strictly between 7/37 and 1/5; mixed family beta=1/25 passed')
if __name__=='__main__':run()
