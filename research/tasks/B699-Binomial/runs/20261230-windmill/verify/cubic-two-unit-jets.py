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

assert sp.expand(2*Q+gs[0]-6*gs[2]+3*gs[3]-2*gs[5])==0
assert sp.expand(Q.subs(n,0)-2*(j-1)**4*(j+2)**2)==0
assert sp.Poly(sp.cancel((Q-Q.subs(n,0))/(n*(j-1))),n,j).domain==sp.ZZ
for f in [6*n*H+J,6*n*H-J,Q,6*n*H-Q]:
 p=sp.Poly(sp.expand(f.subs(n,j+y+4).subs(j,x+4)),x,y)
 assert min(p.coeffs())>0 and p.coeff_monomial(1)>0
 print(len(p.terms()),p.coeff_monomial(1))
