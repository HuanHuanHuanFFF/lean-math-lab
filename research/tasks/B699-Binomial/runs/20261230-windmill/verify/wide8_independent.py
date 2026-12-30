"""Cross-check 44,100 slopes without prime decomposition tables, height caps or a hitting-set optimizer."""
import math,functools,itertools
Q=88200; P=(2,3,5,7); ex=(8,9,25,49)
@functools.lru_cache(None)
def divs(x):
    assert 0<x<=7*Q
    return tuple(sorted(set(itertools.chain.from_iterable((d,x//d) for d in range(1,math.isqrt(x)+1) if not x%d))))
@functools.lru_cache(None)
def firsts(b):
    assert Q%b==0
    return tuple(next(t for t in range(1,8) if t%b and all((r-t)%d!=0 for d in ex)) for r in range(0,Q,b))
def rough(x):
    assert x>0
    for p in P:
        while not x%p:x//=p
    return x
def products(a,b,t):
    vals=[abs(a*t-b*r) for r in range(t+1)]
    assert 0 not in vals
    roughs=[rough(x) for x in vals]
    assert all(math.gcd(x,y)==1 for x,y in itertools.combinations(roughs,2))
    return [math.prod(q) for q in itertools.product(*(divs(x) for x in roughs))]
num=0; mx=0; remain=[]
for k in range(1,Q//2+1):
    g=math.gcd(k,Q); a,b=k//g,Q//g
    chosen=firsts(b)
    for t in set(chosen):
        for u in products(a,b,t):
            for v in divs(420):
                x=u*v
                n=x+t
                if n%b:continue
                m=n//b
                if chosen[m%len(chosen)]!=t:continue
                j=a*m
                if j<=8:continue
                assert 2*j<=n
                num+=1;mx=max(mx,n)
                if all(math.prod(a*s-b*r for r in range(s+1))%rough(n-s)==0 for s in range(1,8)):
                    remain.append((n,j))
assert num==571 and mx==1944810000 and not remain
print(f'slopes={Q//2}, canonically_assigned_pairs={num}, largest_row={mx}, survivors={len(remain)}')
