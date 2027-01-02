#!/usr/bin/env python3
"""Exact interpolation for pressures intersecting the closed all-unit branch.
Optional requires SymPy; finite integer Collatz and basic controls do not.
Usage: python ray-pressure-roots.py 3 3 11 or 3 11 35.
"""
import sys,runpy,math,os
from pathlib import Path
from fractions import Fraction as F
from sympy import symbols,Poly,ZZ,QQ
from sympy.polys.matrices import DomainMatrix
U=runpy.run_path(str(Path(__file__).with_name('pascal-ray-pressure.py')))['UniformRay']
p,A,B=map(int,sys.argv[1:4]);ray=U(p,A,B);n=ray.n;q=(p+1)//2;t=symbols('t')
def det(x):
 den=q*x-p;num=x*(x-q);scale=den*x
 W=[[0]*n for i in range(n)]
 for i,row in enumerate(ray.adj):
  W[i][i]=scale
  for j in row:W[i][j]-=(num if ray.mask[j] else den)
 # Ask SymPy to keep the sparse integer representation for determinants.
 return int(DomainMatrix.from_list(W,ZZ).to_sparse().det())
def reconstruct():
 vals=[det(x) for x in range(2*n+1)];diff=vals
 poly=Poly(0,t,domain=ZZ);term=Poly(1,t,domain=ZZ);fac=1
 for j in range(2*n+1):
  w,rem=divmod(diff[0],fac);assert rem==0
  poly+=term*w
  diff=[b-a for a,b in zip(diff,diff[1:])];fac*=j+1
  term*=Poly(t-j,t,domain=ZZ)
 assert all(poly.eval(x)==det(x) for x in [-7,-1,2*n+2])
 return poly
D=reconstruct(); print("degree",D.degree(),"from exact integer determinants",2*n+4,flush=True)
for pp,e in D.factor_list()[1]:
 print("factor",pp.degree(),"multiplicity",e,pp.as_expr(),flush=True)
 for (l,h),cnt in pp.intervals(eps=QQ(1,10**15),inf=q,sup=p):
  mid=float((l+h)/2)
  if q<mid<p:
   z=mid*(mid-q)/(q*mid-p)
   print("interior algebraic candidate x %.12f z %.12f"%(mid,z),"Sturm bracket",l,h,flush=True)
# Signed Perron comparisons distinguish intersections with the Perron
# branch from coincidences with another eigenvalue of the positive matrix.
for z in (F(1,200),F(1,p),F(1,2)):
    lo,hi=ray.bounds(z,125)
    def above(x):
        return 2*x>q*(1+z) and x*x-q*(1+z)*x+p*z>0
    def below(x):
        return 2*x<=q*(1+z) or x*x-q*(1+z)*x+p*z<0
    ans=1 if above(lo) else (-1 if below(hi) else 0)
    print("weight",z,"strict sign vs unit root:",ans)
    if (p,A,B)==(3,11,35):assert ans==(-1 if z==F(1,3) else 1)
    if (p,A,B)==(3,3,11):assert ans==(1 if z==F(1,2) else -1)
# Zero-carry loops through the origin are accepted by the true homogeneous
# coefficient, including the high flush. This check needs no positive weight.
edges={i:[j for j in row if not ray.mask[j]] for i,row in enumerate(ray.adj)}
rev={j:[] for j in edges}
for i,row in edges.items():
    for j in row:rev[j].append(i)
def reach(g):
    s={0};todo=[0]
    while todo:
        for j in g[todo.pop()]:
            if j not in s:s.add(j);todo.append(j)
    return s
scc=reach(edges)&reach(rev);v={j:1 for j in scc}
for _ in range(201):
    prev=v;v={i:sum(prev.get(j,0) for j in edges[i]) for i in scc}
lo=min(F(v[i],prev[i]) for i in scc);hi=max(F(v[i],prev[i]) for i in scc)
print("origin zero-carry component",len(scc),"root times 1e9 outward",
    lo.numerator*10**9//lo.denominator,-(-hi.numerator*10**9//hi.denominator))
if (p,A,B)==(3,11,35):assert lo>2
