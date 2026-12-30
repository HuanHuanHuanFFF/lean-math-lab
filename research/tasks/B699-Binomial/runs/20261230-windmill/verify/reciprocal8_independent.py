"""Independent reciprocal-eight audit: no prime factorization calls, sieves, or shared modules.
Rebuild the finite cover by actual multiplier residues; enumerate divisors of individual
small fixed linear forms by paired trial divisors, then test other rows by sequential gcd.
"""
from math import gcd,isqrt,prod
from functools import lru_cache
from itertools import combinations,product
P=88200
def tame(x):return gcd(x,88200)==gcd(x,420)
def supp(n):
    while True:
        d=gcd(n,210)
        if d==1:return n
        n//=d
@lru_cache(maxsize=35000)
def divisors_of_small(d):
    assert 1<=d<=78145200
    lo=[];hi=[]
    for x in range(1,isqrt(d)+1):
        if d%x==0:
            lo.append(x)
            if x*x!=d:hi.append(d//x)
    return tuple(lo+hi[::-1])
def ds(b,t):
    return [supp(abs(t-b*r)) for r in range(1,t+1)]
def rowcons(n,t,bt):
    x=(n-t)//gcd(n-t,420)
    for v in bt:
        x//=gcd(x,v)
    return x==1
def bounds():
    # Independently enumerate the CRT parameter as 8 x 9 x 25 x 49 residues.
    # Bijectivity of broadcast is verified explicitly to catch a faulty indexing rule.
    blocks=(8,9,25,49)
    coeff=[(P//u)*pow(P//u,-1,u) for u in blocks];seen=bytearray(P)
    worst=0
    for V in product(*(range(d) for d in blocks)):
        n=sum(v*c for v,c in zip(V,coeff))%P
        assert not seen[n];seen[n]=1
        if all(V):continue
        U=[t for t in range(1,8) if all((v-t)%d for v,d in zip(V,blocks))]
        assert len(U)>=4
        least=min(prod(gcd(n-t,420) for t in T) for T in combinations(U,4))
        worst=max(worst,least)
    assert all(seen) and worst==5040
    return 2215*worst
def check():
    B=bounds()
    # Explicit exponent box; no shared recursive smooth-number generator.
    values=sorted({2**a*3**c*5**d*7**e for a in range(24) for c in range(15)
        for d in range(11) for e in range(9) if 2<=2**a*3**c*5**d*7**e<=B})
    assert 2**24>B and 3**15>B and 5**11>B and 7**9>B
    assignments=0; survivors=0; initial=0
    for b in values:
        fixed=(420%b==0)
        available=[t for t in range(1,8) if t%b]
        selections=set()
        for j in range(P//gcd(P,b)):
            n=b*j
            if not fixed and tame(n):continue
            t=next(t for t in available if tame(n-t))
            selections.add((t,gcd(n-t,420)))
        assignments+=len(selections)
        rows={t:ds(b,t) for t in available}
        candidates=set()
        for t,g in selections:
            vals=rows[t]
            assert all(gcd(y,z)==1 for y,z in combinations(vals,2))
            for terms in product(*(divisors_of_small(v) for v in vals)):
                n=g*prod(terms)+t
                if n%b==0 and n//b>8:candidates.add(n)
        initial+=len(candidates)
        for n in candidates:
            if not fixed and tame(n):continue
            if all(rowcons(n,t,rows[t]) for t in available if tame(n-t)):survivors+=1
    assert survivors==0
    print(f'{len(values)} denominators, {assignments} selected (shift,small-part) branches, '
          f'{initial} coarse (b,n) pairs before removing tame initial rows, zero survivors.')
if __name__=='__main__':check()
