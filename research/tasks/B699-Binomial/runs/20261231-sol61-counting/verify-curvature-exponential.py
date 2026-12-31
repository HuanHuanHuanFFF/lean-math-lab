#!/usr/bin/env python3
"""Independent exact tests of an interval-curvature product bound."""
from fractions import Fraction as F
from itertools import product
from math import comb,prod
from pathlib import Path
import json
cases=points=curvatures=0
examples=[]
for q in range(2,6):
 for j in range(3,21):
  cc=[comb(j,x) for x in range(j+1)]
  for k in range(1,j):
   for r in range(1,min(4,max(k,j-k))+1):
    a=max(1,k-r+1);b=min(j-1,k+r-1)
    rho=lambda x:F(x*(j-x),(x+1)*(j-x+1))
    root=min(rho(a),rho(b))
    for m in range(a,b+1):
     assert F(cc[m-1]*cc[m+1],cc[m]**2)==rho(m)>=root
     curvatures+=1
    for lead in product(range(-r,r+1),repeat=q-1):
     z=lead+(-sum(lead),)
     if abs(z[-1])>r or any(not 0<=k+t<=j for t in z):continue
     e=sum(t*t for t in z)//2
     assert sum(t*t for t in z)%2==0
     actual=F(prod(cc[k+t] for t in z),cc[k]**q)
     assert actual>=root**e,(q,j,k,r,z,root,e)
     points+=1
    cases+=1
    if q==2 and j in (14,20) and k==j//2-1 and r==2:
     e=4;w=F(cc[k-r]*cc[k+r],cc[k]**2)
     examples.append(dict(q=q,j=j,k=k,r=r,actual=str(w),interval_bound=str(root**e),false_center_bound=str(rho(k)**e),center_fails=w<rho(k)**e))
out=dict(scope='Finite exact checks, not a formal proof of the real-logarithm corollary or asymptotics',parameter_cases=cases,curvature_points=curvatures,product_points=points,examples=examples,result='All interval-curvature checks passed')
Path(__file__).with_name('curvature-exponential-results.json').write_text(json.dumps(out,indent=2)+'\n')
print(cases,curvatures,points)
