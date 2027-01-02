"""Cross-check extremal full-depth envelopes, using a weighted two-state digit automaton.
Python 3. No search for factors; 3 and 5 are the two named colors."""
from fractions import Fraction
from math import comb
def depth(x,p):
    assert x>0 and p in (3,5)
    t=0
    while x%p==0: t+=1; x//=p
    return t
def digitword(n,p):
    if not n: return [0]
    d=[]
    while n:
        d.append(n%p); n//=p
    return d
def poly(n,p,H):
    """Coefficients of the valuation enumerator up to degree H."""
    a=[1]+[0]*H; b=[0]*(H+1)
    for d in digitword(n,p):
        a,b=([(d+1)*x+d*y for x,y in zip(a,b)],
             [0]+[(p-d-1)*x+(p-d)*y for x,y in zip(a[:-1],b[:-1])])
    return a
def transform(n,p):
    a,b=Fraction(1),Fraction(0)
    for d in digitword(n,p):
        a,b=(d+1)*a+d*b,((p-d-1)*a+(p-d)*b)/p
    return a
def fail(n,p):
    x=depth(comb(n,3),p)
    return Fraction(sum(poly(n,p,x-1)),n+1) if x else Fraction(0)
def enclosure(n):
    a,b=fail(n,3),fail(n,5)
    return max(Fraction(0),1-a-b),1-max(a,b)
def main():
    for p in (3,5):
        for n in range(3,161):
            tab=poly(n,p,12)
            exact=[depth(comb(n,j),p) for j in range(n+1)]
            assert tab==[exact.count(k) for k in range(13)]
            assert transform(n,p)==sum(Fraction(1,p**x) for x in exact)
    for n in range(3,280):
        lo,hi=enclosure(n)
        x,y=depth(comb(n,3),3),depth(comb(n,3),5)
        truth=Fraction(sum(depth(comb(n,j),3)>=x and depth(comb(n,j),5)>=y for j in range(n+1)),n+1)
        assert lo<=truth<=hi
    print('equal residues r=2; rigorous enclosures for retention of both full depths')
    for k in range(6):
        m=2*3**k
        n=5**m*(5**m-1)+2
        a,b=enclosure(n)
        print(k,depth(comb(n,3),3),depth(comb(n,3),5),round(float(a),8),round(float(b),8))
    print('unequal residues r3=2,r5=1; target 3/5')
    for k in range(1,7):
        t=2*3**k
        n=5**t+1
        a,b=enclosure(n)
        print(k,depth(comb(n,3),3),depth(comb(n,3),5),round(float(a),8),round(float(b),8))
if __name__=='__main__': main()