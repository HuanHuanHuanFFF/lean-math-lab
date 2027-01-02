#!/usr/bin/env python3
"""Run with Python and SymPy: independent rational polynomial identities and coefficient signs."""
import sympy as sp
n,j,z=sp.symbols('n j z'); H=(n-1)**3*(n-2)**2
cs=[(a,b,3-a-b) for a in range(3) for b in range(3) if 0<=3-a-b<=2]
gs=[sp.prod((j-i*(n-1))**e*(j-1+(1-i)*(n-1))**(2-e) for i,e in enumerate(w)) for w in cs]
r0=[sp.Poly(g.subs(n,0),j) for g in gs]
M=sp.Matrix([[f.nth(i) for f in r0] for i in range(7)])
x,y=sp.symbols('x y')
v=[-1,0,6,-3,0,2,0];Q=sp.expand(sum(c*g for c,g in zip(v,gs))/2);Q=sp.factor(Q+n*H*sp.diff(Q,n).subs({n:0,j:1})/4);pass
R= (2*j**4-6*j**3*n+2*j**3-3*j**2*n**2+23*j**2*n-18*j**2-4*j*n**3+19*j*n**2-37*j*n+22*j+9*n**4-32*n**3+29*n**2+2*n-8)
J=2*j*(j-1)*R

assert sp.expand(2*J-(-27*gs[1]-31*gs[2]+144*gs[3]-81*gs[4]+3*gs[5]+54*n*H))==0
assert sp.expand(J.subs(n,0)-4*j*(j-1)**4*(j+4))==0
E=sp.cancel((J.subs(n,0)-J)/(2*n*j*(j-1)))
assert sp.Poly(E,n,j).domain==sp.ZZ and E.subs({n:0,j:1})%2==0
def positive(poly,subs):
 pp=sp.Poly(sp.expand(poly.subs(*subs[0]).subs(*subs[1])),x,y)
 assert min(pp.coeffs())>0 and pp.coeff_monomial(1)>0
 return len(pp.terms()),pp.coeff_monomial(1)
print('R,4nA-J (term count, positive constant):',*[positive(f,[(n,2*j+y),(j,x+4)]) for f in [R,4*n*H-J]])
