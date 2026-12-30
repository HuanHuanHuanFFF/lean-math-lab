"""Fixed E699 i=8 reciprocal certificate; all arithmetic is exact.
Only the explicit small forms 1 <= |t-br| <= 7*11163600 are decomposed.
"""
from functools import lru_cache
from math import gcd,lcm,prod,isqrt
from itertools import combinations
from collections import Counter
P,L=88200,420
SM=(2,3,5,7); FIRST=(8,9,25,49)
def safe(n):return all(n%x for x in FIRST)
@lru_cache(None)
def max_small():
    best=0;non=0
    for n in range(P):
        if safe(n):continue
        S=[gcd(n-t,L) for t in range(1,8) if safe(n-t)]
        assert len(S)>=4
        best=max(best,prod(sorted(S)[:4]));non+=1
    return non,best
def denominators(B):
    known=[1]
    for p in SM:
        for x in known[:]:
            while x<=B//p:
                x*=p;known.append(x)
    return sorted(v for v in known if v>1)
def prime_list():
    bound=isqrt(7*11163600)+1
    sieve=bytearray([1])*(bound+1);sieve[:2]=b'\0\0'
    for d in range(2,isqrt(bound)+1):
        if sieve[d]:sieve[d*d::d]=bytearray((bound-d*d)//d+1)
    return [p for p in range(11,bound+1) if sieve[p]]
PR=prime_list()
@lru_cache(None)
def rough_factors(v):
    assert 0<v<=7*11163600
    for p in SM:
        while v%p==0:v//=p
    z={}
    for p in PR:
        if p*p>v:break
        while v%p==0:z[p]=z.get(p,0)+1;v//=p
    if v>1:z[v]=1
    return tuple(z.items())
def divs(f):
    vals=[1]
    for p,e in f.items():vals=[d*p**k for d in vals for k in range(e+1)]
    return vals
SMALL_DIV=[g for g in range(1,421) if 420%g==0]
@lru_cache(None)
def patterns(g,small):
    # Only b dividing 420 can be bad at an unexceptional (tame) original row.
    masks=set()
    for n in range(0,P,g):
        if not small and safe(n):continue
        masks.add(sum(1<<t for t in range(1,8) if safe(n-t)))
    return masks
def checkb(b):
    small=L%b==0
    T=[t for t in range(1,8) if t%b]
    allow=sum(1<<t for t in T)
    pats=patterns(gcd(b,P),small)
    mask=next((z for z in range(1,256) if z&allow==z and all(z&v for v in pats)),None)
    assert mask is not None,b
    cover=[t for t in T if mask & (1<<t)]
    fs={};ks={}
    def coeff(t):
        if t not in ks:
            d={}
            for r in range(t+1):
                for p,e in rough_factors(abs(t-b*r)):d[p]=max(e,d.get(p,0))
            fs[t]=d;ks[t]=prod(p**e for p,e in d.items())
        return ks[t]
    cand=set()
    for t in cover:
        coeff(t)
        gs=[h for h in SMALL_DIV if gcd(h,b)==gcd(t,b)]
        for y in divs(fs[t]):
            for g in gs:
                n=t+g*y
                if n%b or n//b<=8:continue
                if not small and safe(n):continue
                cand.add(n)
    for n in cand:
        assert any(safe(n-t) and (gcd(n-t,L)*coeff(t))%(n-t) for t in T),(b,n)
    return len(cand),max(cand,default=0),max(cover,default=0)
def run():
    non,G=max_small()
    assert G==5040
    B=2215*G
    bs=denominators(B);acc=0;big=0;hist=Counter()
    for b in bs:
        ct,n,t=checkb(b);acc+=ct;big=max(big,n);hist[t]+=1
    print(f'{non} non-tame residue classes, maximum minimum small-part product {G}, denominator bound {B}.')
    print(f'{len(bs)} denominators, {acc} coarse (b,n) pairs, largest coarse row {big}, '
          f'zero survivors. Cover last-shift histogram: {dict(sorted(hist.items()))}')
if __name__=='__main__':run()
