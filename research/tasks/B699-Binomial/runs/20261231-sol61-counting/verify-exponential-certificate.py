#!/usr/bin/env python3
"""Exact two-block checks for the explicit growing-window certificate."""
from fractions import Fraction as F
from math import comb,isqrt
from pathlib import Path
import json

def cert(j,i):
    k=j-i;delta=2*j-3*i
    if delta<=0:return True,dict(kind='short')
    den=j;num=k*(j-k)*j.bit_length()
    R=isqrt(num//den)
    if R*R*den<num:R+=1
    R=max(1,R)
    a=max(1,k-R+1);b=min(j-1,k+R-1)
    rho=lambda m:F(m*(j-m),(m+1)*(j-m+1))
    root=min(rho(a),rho(b));h=min(R,k,j-k)
    margin=1+2*sum((root**(r*r) for r in range(1,h+1)),F(0))
    valid=margin*(i+1)**delta>(2*j-i)**delta
    return valid,dict(kind='interval-curvature',R=R,h=h,delta=delta,margin=float(margin))
rows=[]
for j in range(3,301):
    T=next(i for i in range(1,j+1) if comb(2*j,i)>comb(j,i)**2)
    Tc=next(i for i in range(T,j+1) if cert(j,i)[0])
    if T>1:assert not cert(j,T-1)[0]
    assert comb(2*j,Tc)>comb(j,Tc)**2
    rows.append(dict(j=j,T=T,certified=Tc,slack=Tc-T,**cert(j,Tc)[1]))
adv=1+2*sum((F(160,189)**(r*r) for r in range(1,4)),F(0))
assert F(755,209)<4<adv
out=dict(strict_advantage=dict(j=28,i=18,k=10,h=3,rho='160/189',exponential_margin=str(adv),best_quadratic_margin='755/209',required_margin=4),scope='finite exact checks; the eventual one-column theorem is separately paper-proved with no explicit cutoff',rows=len(rows),max_slack=max(r['slack'] for r in rows),exact_hits=sum(r['slack']==0 for r in rows),examples=[r for r in rows if r['j'] in (3,10,25,50,100,200,300)],result='All certificates sound in checked range')
Path(__file__).with_name('exponential-certificate-results.json').write_text(json.dumps(out,indent=2)+'\n')
print(out)
