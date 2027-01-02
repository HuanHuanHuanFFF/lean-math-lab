"""Fixed row-mixture theorem checks. No factorization, randomness or external input.
Small pairs: ordinary exact binomials. Large rows: only the separately proved
single-color formula; never infer independence of column colors."""
from math import comb,prod

def words(n,p):
    while n:
        n,d=divmod(n,p);yield d

def nz(n,j,p):
    while j:
        j,a=divmod(j,p);n,b=divmod(n,p)
        if a>b:return 0
    return 1

def raw_surv(n,p):
    row=prod(d+1 for d in words(n,p))
    cen=nz(n,n//2,p) if n%2==0 else 0
    return (row+cen)//2-sum(nz(n,j,p) for j in range(4))

def status(n):
    return n%9<3,n%5<3

def rowclass(u,H):
    xs=[status((1<<h)*u) for h in range(H,H+12)]
    return tuple(sum(f(x) for x in xs) for f in [lambda x:x[0],lambda x:x[1],lambda x:all(x)])

def small():
    checks=0
    for n in range(8,351):
        a,b=status(n)
        assert a==(comb(n,3)%3==0) and b==(comb(n,3)%5==0)
        vals=[comb(n,j) for j in range(4,n//2+1)]
        for p in [3,5]:
            assert raw_surv(n,p)==sum(x%p!=0 for x in vals)
        checks+=len(vals)
    for u in range(1,91):
        for H in [0,1,7,19]:
            a,b,both=rowclass(u,H)
            assert a==(12 if u%9==0 else 0 if u%3==0 else 4)
            assert b==(12 if u%5==0 else 6)
            assert 12*both==a*b
    for p in [3,5]:
        for m in range(5):
            B=p**m
            for h in (0,1,2,3):
                actual=sum(prod(d+1 for d in words(n,p))**h for n in range(B))
                assert actual == sum((d+1)**h for d in range(p))**m
    return checks

def odds_limit(h):
    N=2**h;L=0;R=N
    while L+1<R:
        m=(L+R)//2
        if 3*m**3<N:L=m
        else:R=m
    return range(1,L+1,2)

def report(pop):
    # Rigorous per-row union lower/upper bounds; decimal summaries are descriptive.
    from fractions import Fraction as F
    lo=hi=F(0);count=0
    for n in pop:
        active=[p for p,z in zip((3,5),status(n)) if z]
        N=n//2-3
        if active:
            hi+=1
            lo+=1-F(min(raw_surv(n,p) for p in active),N)
        count+=1
    return count, str(round(float(hi/count),8)), format(float((hi-lo)/count),'.4g')

if __name__=="__main__":
    print("Exact direct small column checks:",small())
    for h in [18,24,30]:
        print("fixed h",h,"rows / exact active share (rounded) / upper bound on its deficit (rounded)",report(((1<<h)*u for u in odds_limit(h))))
    for u in [1,3,5,9,45]:
        print("fixed u",u,"rows / exact active share (rounded) / upper bound on its deficit (rounded)",report(((1<<h)*u for h in range(96,192))))
