"""Fixed quinary Pascal row envelopes in the residue classes 0/6, 6/12, 6/24.

Pure Python 3, exact rational arithmetic, no external data or package.
The short dynamic iteration *finds* table entries. Acceptance uses only
finite enumeration and explicit supersolution inequalities, not convergence.
"""
from fractions import Fraction as F
from math import comb

def G(n):
    """Weighted sum of legal columns, weighting each outgoing borrow by 1/5."""
    a,b=F(1),F(0)
    while n:
        n,d=divmod(n,5)
        a,b=(d+1)*a+d*b,((4-d)*a+(5-d)*b)/5
    return a

def A(q):
    return G(q-1)/q

def v(x):
    assert x>0
    k=0
    while x%5==0: x//=5; k+=1
    return k

def phi(k,c):
    return F(6-c,6)+F(c,6*25**k)

def check(mod,s,head,expected):
    cutoff=5000
    bucket=[F(0)]*mod
    for q in range(1,cutoff+1):
        if q%5: bucket[q%mod]=max(bucket[q%mod],A(q))
    def steps(r):
        return [(c,k,((r+c)*pow(5,k,mod))%mod) for c in range(1,5) for k in (1,2)]
    def finite_rhs(r,V):
        return max([bucket[r]]+[(1+F(c,cutoff))*phi(k,c)*V[h] for c,k,h in steps(r)])
    m=[F(1)]*mod
    for _ in range(45):
        m=[min(m[r],finite_rhs(r,m)) for r in range(mod)]
    assert all(finite_rhs(r,m)<=m[r] for r in range(mod))
    def infinite_rhs(r,V):
        return max(max(F(6-c,6)*m[h],phi(k,c)*V[h]) for c,k,h in steps(r))
    u=[F(1)]*mod
    for _ in range(45):
        u=[min(u[r],m[r],infinite_rhs(r,u)) for r in range(mod)]
    assert all(infinite_rhs(r,u)<=u[r] for r in range(mod))
    assert u[s]==expected==F(5,6)*A(head)
    h=head%mod
    assert m[h]==A(head)
    # All competing finite and infinite heads are separated by a strict gap.
    alt_head=max([A(q) for q in range(1,cutoff+1) if q%5 and q%mod==h and q!=head]+
                 [(1+F(c,cutoff))*phi(k,c)*m[j] for c,k,j in steps(h)])
    alt_branch=max([phi(k,c)*u[j] for c,k,j in steps(s)]+
                   [F(6-c,6)*m[j] for c,k,j in steps(s) if (c,k,j)!=(1,2,h)])
    assert alt_head<A(head) and alt_branch<expected
    print("mod, residue, unique head, head average, limsup:",mod,s,head,A(head),expected)
    print("other-head bound, other-branch bound:",alt_head,alt_branch)
    print("liminf double full-depth retention:",1-F(3,5)*expected)

def main():
    for n in range(150):
        assert G(n)==sum(F(1,5**v(comb(n,j))) for j in range(n+1))
    for q in range(1,1500):
        if not q%5: continue
        c=5-q%5; k=v(q+c); b=(q+c)//5**k
        lower=(1+F(c,q))*(phi(k,c)-F(c,25**k))*A(b)
        upper=(1+F(c,q))*phi(k,c)*A(b)
        assert lower<=A(q)<=upper
    check(6,0,1,F(5,6))
    check(12,6,19,F(83,114))
    check(24,6,199,F(16663,29850))

if __name__=="__main__": main()