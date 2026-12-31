#!/usr/bin/env python3
"""Exact lattice-box counting checks; no prime/divisor computations."""
from math import comb
from fractions import Fraction
from itertools import product
import json

def math_comb_check(q,j,i):
 return comb(j,i)**q<comb(q*j,i)

out={'whole_box_cases':0,'individual_vector_cases':0,'examples':[]}
for q in range(2,7):
 d=q-1
 for j in range(2,81):
  for k in range(1,j):
   for h in range(0,min(k,j-k)//d+1):
    # Full-vector tests only in deliberately small boxes; full inequality uses comb exactly.
    C=Fraction(j+1,(k+1)*(j-k))
    Cs=Fraction(j+1,(k+1)*(j-k+1))
    N=(2*h+1)**d
    margin=N*(1-C*d*h*(h+1)/3)
    T0=comb(j,k)**q
    total=Fraction(comb(q*j,q*k),T0)
    assert total>=margin
    sharp_margin=N*(1-Cs*d*h*(h+1)/3)
    assert total>=sharp_margin>=margin
    out['whole_box_cases']+=1
    if j<=15 and (2*h+1)**d<=15000:
     sum_norm=0
     sum_ratio=Fraction(0)
     for coords in product(range(-h,h+1),repeat=d):
      z=coords+(-sum(coords),)
      assert sum(z)==0 and all(0<=k+t<=j for t in z)
      norm=sum(t*t for t in z)
      weight=1
      for t in z:weight*=comb(j,k+t)
      assert Fraction(weight,T0)>=1-C*norm/2
      assert Fraction(weight,T0)>=1-Cs*norm/2
      sum_norm+=norm
      sum_ratio+=Fraction(weight,T0)
      out['individual_vector_cases']+=1
     assert sum_norm==N*2*d*h*(h+1)//3
     assert sum_ratio>=margin and total>=sum_ratio
for q,j,k,h in [(2,100,33,4),(3,100,25,4),(4,200,40,4),(5,300,50,5)]:
 d=q-1;C=Fraction(j+1,(k+1)*(j-k));N=(2*h+1)**d
 margin=N*(1-C*d*h*(h+1)/3)
 out['examples'].append({'q':q,'j':j,'k':k,'h':h,'margin':str(margin),'margin_float':float(margin),'actual_ratio_float':float(Fraction(comb(q*j,q*k),comb(j,k)**q))})
out['certificate_examples']=[]
for q,j,i,h in [(3,1000,749,11),(4,1000,799,9),(5,1000,833,8)]:
    k=j-i;d=q-1;delta=q*j-(q+1)*i
    assert delta>0 and d*h<=min(k,i)
    D=3*(k+1)*i
    B=D-(j+1)*d*h*(h+1)
    N=(2*h+1)**d
    assert N*B*(i+1)**delta>D*(q*j-i)**delta
    assert math_comb_check(q,j,i)
    out['certificate_examples'].append(dict(q=q,j=j,i=i,h=h,delta=delta,certificate=True))
out['sharp_quadratic_verified']={'whole_boxes':out['whole_box_cases'],'individual_vectors':out['individual_vector_cases']}
C=Fraction(13,40)
actual=Fraction(comb(12,11)*comb(12,8)**2,comb(12,9)**3)
assert 0<1-3*C<=actual<(1-C)**3
out['exponential_upgrade_counterexample']={'q':3,'j':12,'k':9,'z':[2,-1,-1],'sharp_C':str(C),'linear_lower':str(1-3*C),'actual_ratio':str(actual),'false_exponential_lower':str((1-C)**3)}
out['result']='All exact checks passed; does not replace the uniform paper proof.'
print(json.dumps(out,indent=2))
