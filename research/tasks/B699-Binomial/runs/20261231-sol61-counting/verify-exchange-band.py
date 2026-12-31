#!/usr/bin/env python3
"""Exact checks of a purely combinatorial exchange-band certificate."""
import json,math
from fractions import Fraction

def band(j,i):
    k=j-i
    h=math.isqrt(i*k//j)
    L=3*i*k*(1+2*h)-j*h*(h+1)*(2*h+1)
    delta=max(2*j-3*i,0)
    return L*(i+1)**delta>3*i*k*(2*j-i)**delta, h,L,delta

def actual_threshold(j):
    lo,hi=1,j
    while lo<hi:
        m=(lo+hi)//2
        if math.comb(j,m)**2<math.comb(2*j,m):hi=m
        else:lo=m+1
    assert math.comb(j,lo)**2<math.comb(2*j,lo)
    assert math.comb(j,lo-1)**2>=math.comb(2*j,lo-1)
    return lo

out={'margin_cases':0,'individual_term_cases':0,'certificate_cases':0,'rows':0,
     'max_found_threshold_slack':0,'examples':[]}
# Independent exact test of every term of every permitted exchange band.
for j in range(2,201):
    for k in range(1,j):
        v=Fraction(k*(j-k),j)
        h=math.isqrt(k*(j-k)//j)
        T0=math.comb(j,k)**2
        for r in range(1,h+1):
            Tr=math.comb(j,k-r)*math.comb(j,k+r)
            assert Fraction(Tr,T0)>=1-Fraction(r*r,1)/v
            out['individual_term_cases']+=1
        margin=1+2*h-Fraction(h*(h+1)*(2*h+1),3)/v
        assert Fraction(math.comb(2*j,2*k),T0)>=margin
        out['margin_cases']+=1
for j in list(range(2,2001))+[3000,5000,10000,20000]:
    T=actual_threshold(j)
    old=(2*j+2)//3
    found=old
    for i in range(max(1,T-3),old):
        ok,h,L,delta=band(j,i)
        if ok:
            assert math.comb(j,i)**2<math.comb(2*j,i)
            found=min(found,i)
        out['certificate_cases']+=1
    out['rows']+=1
    out['max_found_threshold_slack']=max(out['max_found_threshold_slack'],found-T)
    if j in [3,10,100,1000,2000,3000,5000,10000,20000]:
        ok,h,L,delta=band(j,found) if found<j else (False,0,0,0)
        out['examples'].append(dict(j=j,actual_T=T,old_short_bound=old,certified=found,
                                    band_h=h,delta=delta,certificate=ok))
out['result']='All exact checks passed; these checks do not replace the paper proof.'
print(json.dumps(out,indent=2))
