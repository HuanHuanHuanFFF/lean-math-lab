"""Independent finite check for the fixed i=6 reciprocal certificate.
Uses explicit divisors of the bounded forms (each <= 5*480); no row-height scanning.
"""
from math import gcd, isqrt
from itertools import combinations
def fac(v):
    assert 0<v<=2400
    ans={}
    for p in range(2,isqrt(v)+1):
        while v%p==0: ans[p]=ans.get(p,0)+1;v//=p
    if v>1:ans[v]=1
    return ans
def by_divisors(b):
    def divs(f):
        ds=[1]
        for p,e in f.items():ds=[x*p**k for x in ds for k in range(e+1)]
        return ds
    K={}; cand=set()
    for t in range(1,6):
        forms=[abs(t-b*r) for r in range(0,t+1)]
        if not min(forms):continue
        f={2:2,3:1,5:1}
        for h in forms:
            for p,e in fac(h).items():
                if p>5:f[p]=max(e,f.get(p,0))
        K[t]=1
        for p,e in f.items():K[t]*=p**e
        for d in divs(f):
            if (d+t)%b==0 and (d+t)//b>6:cand.add((d+t)//b)
    # Every residue class has a tame nonsingular shift, so this enumerates a superset.
    for j in range(1800):
        assert any(all((b*j-t)%q for q in (8,9,25)) for t in K)
    surv=[j for j in cand if all(K[t]%(b*j-t)==0 for t in K if
             all((b*j-t)%q for q in (8,9,25)))]
    return len(cand),surv
def run():
    B=sorted({2**a*3**b*5**c for a in range(9) for b in range(6) for c in range(4)
              if 2<=2**a*3**b*5**c<=480})
    assert len(B)==64
    count=0
    for b in B:
        got,s=by_divisors(b);count+=got;assert not s,(b,s)
    print(f'{len(B)} denominators, {count} coarse (b,j) pairs by divisor generation, zero survivors.')
if __name__=='__main__':run()
