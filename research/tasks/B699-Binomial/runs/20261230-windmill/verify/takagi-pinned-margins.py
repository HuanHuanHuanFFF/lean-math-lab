"""Exact rational comparison of the eight pinned ternary Takagi three-bin candidates.
Requires Python 3 and sympy. The separate exhaustive checker has no dependency."""
from fractions import Fraction as F
from itertools import product
import sympy as z
P=z.symbols('P',positive=True)
def ords(alpha):
    den=alpha.denominator
    eps=F(1,2) if den%2==0 else F(0)
    den=den//2 if eps else den
    l=0
    while den>1:
        assert den%3==0
        l+=1;den//=3
    x=z.Rational(alpha.numerator,alpha.denominator)+z.Rational(eps.numerator,eps.denominator)/P
    D=P/3**l
    raw=(3*D-1)*(D-1)/(8*D) if eps else 0
    for b in range(l):
        N=P/3**b
        beta=F(alpha*3**b)%1
        v=z.Rational(beta.numerator,beta.denominator)*N+z.Rational(eps.numerator,eps.denominator)
        if beta<=F(1,2):raw+=(1-1/N)*v/2
        else:raw+=(1+1/N)*(N-v)/2
    return x,z.factor(raw/P)
def enr(a,b):
    x,u=ords(a);y,v=ords(b)
    return z.factor(u*u/x+(v-u)**2/(y-x)+v*v/(1-y))
H=F(1,2)
side=[F(1,18),F(1,6),F(1,3),F(4,9)]
if __name__=='__main__':
    win=enr(H,F(2,3))
    print('win',win,'gap',z.factor(F(5,8)-win))
    for pair in [(a,H) for a in side]+[(H,1-a) for a in side]:
        sc=enr(*pair); delta=z.factor(win-sc)
        print(*pair,'margin:',delta)
        if not delta: continue
        n,d=z.fraction(delta)
        n=z.Poly(n.subs(P,P+27).expand(),P)
        d=z.Poly(d.subs(P,P+27).expand(),P)
        assert all(x>=0 for x in n.all_coeffs()+d.all_coeffs())
        assert n.eval(0)>0 and d.eval(0)>0
