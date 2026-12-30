#!/usr/bin/env python3
"""Finite i=5 certificate attached to the two unbounded reductions in reciprocal5.md.
Only the already recorded original triple (28,5,7) needs direct arithmetic.
Two separate enumerations of the finite trace branches must agree exactly.
"""
from math import comb,gcd,isqrt,prod

def P(b,t):
    return prod(abs(t-b*r) for r in range(t+1))

def no_row_conflict(b,j):
    n=b*j
    return all((5*P(b,t))%(n-t)==0 for t in range(1,5) if gcd(n-t,6)==1)

def denominators():
    rows=set(); limits={}
    for b in range(2,61):
        if 60%b: continue
        cap=0
        for m in range(6):
            n=b*m
            t=(1,2,1,2,3,4)[n%6]
            assert gcd(n-t,6)==1
            F=5*P(b,t); assert F>0
            cap=max(cap,(F+t)//b)
        limits[b]=cap
        for j in range(6,cap+1):
            if no_row_conflict(b,j): rows.add((b,j))
    return limits,rows

def coordinate_pairs(t):
    out=set()
    for k in range(1,61):
        for x in range(3,121):
            q=k*x-60
            v=60*(x-t-1)+k*t
            if q<=0 or v%q:continue
            y=v//q
            if x>y:continue
            assert k*(x*y-t)==60*(x+y-(t+1))
            for b,j in ((x,y),(y,x)):
                if b>2 and j>5:out.add((b,j))
    return out

def divisor_pairs(t):
    out=set()
    for k in range(1,(60-1)//t+1):
        z=(60-k)*(60-t*k)
        for d in range(1,isqrt(z)+1):
            if z%d: continue
            for h in {d,z//d}:
                if (60+h)%k or (60+z//h)%k:continue
                b,j=(60+h)//k,(60+z//h)//k
                if b>2 and j>5: out.add((b,j))
    return out

if __name__=='__main__':
    limits,zrow=denominators(); trace=set()
    for t in (1,2):
        left,right=coordinate_pairs(t),divisor_pairs(t)
        assert left==right
        print('shift:',t,'admissible pairs:',len(left))
        trace|=left
    ztrace={q for q in trace if no_row_conflict(*q)}
    assert zrow==ztrace=={(4,7)}
    assert comb(28,5)%5==comb(28,7)%5==0
    print('reduced denominator caps:',limits)
    print('union of trace pairs:',len(trace))
    print('both branches, remaining (n,i,j): (28,5,7); common prime: 5')
