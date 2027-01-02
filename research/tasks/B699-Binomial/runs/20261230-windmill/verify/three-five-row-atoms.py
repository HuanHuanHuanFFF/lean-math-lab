"""Exact checks for the fixed (3,5) criterion; stdlib Python, no external input."""
from itertools import combinations, combinations_with_replacement
from math import comb
from collections import Counter

def slots(n):
    x,t=n,1; w=[]
    while x:
        x,d=divmod(x,3)
        w.extend([t]*d)
        t*=3
    return w

def minimal(res):
    # Check proper nonempty subsets, not permutations or labelled rows.
    return bool(res) and sum(res)%5==0 and all(sum(u)%5 for z in range(1,len(res)) for u in combinations(res,z))

atoms={tuple(w) for z in range(1,6) for w in combinations_with_replacement(range(1,5),z) if minimal(w)}
assert Counter(map(len,atoms))=={2:2,3:4,4:4,5:4}

def isatom(n):
    return tuple(sorted(x%5 for x in slots(n))) in atoms

def count_formula(L):
    # Digit 1 forced zero; each remaining exponent can be used zero, one or two times.
    ct=Counter(pow(3,i,5) for i in range(L) if i!=1)
    def ways(m,a):
        return sum(comb(m,k)*comb(m-k,a-2*k) for k in range(a//2+1) if k<=m and a-2*k<=m-k)
    from math import prod
    return sum(prod(ways(ct[a],r.count(a)) for a in range(1,5)) for r in atoms)

if __name__=="__main__":
    healed=[]
    for n in range(1,1001):
        if n%5 or n%9>=3: continue
        test=all(comb(n,j)%3==0 or j%5!=0 for j in range(4,n//2+1))
        assert test==isatom(n)
        actual=all(comb(n,j)%3==0 or comb(n,j)%5==0 for j in range(4,n//2+1))
        if test: assert actual
        if actual and not test: healed.append(n)
    for L in range(1,11):
        brute=sum(isatom(n) for n in range(5,3**L,5) if n%9<3)
        assert brute==count_formula(L)
    assert sum(3**(4*k+2) for k in range(5))%5==0
    print("14 residue patterns:",sorted(atoms,key=lambda t:(len(t),t)))
    print("Exact counts for L=1,...,12:",[count_formula(L) for L in range(1,13)])
    print("Rows rescued by higher 5-adic digits up to 1000:",healed[:12])
