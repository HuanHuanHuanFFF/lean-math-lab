import sympy as sp
n,j,z=sp.symbols('n j z'); H=(n-1)**3*(n-2)**2
cs=[(a,b,3-a-b) for a in range(3) for b in range(3) if 0<=3-a-b<=2]
gs=[sp.prod((j-i*(n-1))**e*(j-1+(1-i)*(n-1))**(2-e) for i,e in enumerate(w)) for w in cs]
r0=[sp.Poly(g.subs(n,0),j) for g in gs]
M=sp.Matrix([[f.nth(i) for f in r0] for i in range(7)])
x,y=sp.symbols('x y')
c=[10,-243,-339,1326,-729,7,0];T=sum(t*g for t,g in zip(c,gs));t=sp.diff(T,n).subs({n:0,j:1})/4
W=sp.factor((T+t*n*H)/8);print('corr',t,'W',W);S=sp.cancel(W/(j-1));L=sp.factor((S-S.subs(n,0))/n);print('L=',L,'at(0,1)',L.subs({n:0,j:1}),'S0',sp.factor(S.subs(n,0)))
assert t==486 and S.subs({n:0,j:0})==20 and L.subs({n:0,j:1})==-96
assert sp.expand(S.subs(n,0)-4*(j-1)**4*(j+5))==0
for f in [24*n*H+W,24*n*H-W]:
 p=sp.Poly(sp.expand(f.subs(n,j+y+4).subs(j,x+4)),x,y)
 assert min(p.coeffs())>0 and p.coeff_monomial(1)>0
 print(len(p.terms()),p.coeff_monomial(1))
