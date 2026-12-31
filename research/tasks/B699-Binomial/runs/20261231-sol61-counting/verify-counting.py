#!/usr/bin/env python3
"""Exact combinatorial checks, not any prime-factor procedure. Python stdlib."""
import json, math
from fractions import Fraction
from pathlib import Path

def log_comb(n,k):
    return math.lgamma(n+1)-math.lgamma(k+1)-math.lgamma(n-k+1)

def asymptotic(q,j):
    lam=(q+1)*math.log(q)
    logA=(q-1)/2*math.log(2*math.pi)+(q/2-1)*math.log(q)-(q-1)*math.log(q+1)
    return q*j/(q+1)-(q-1)/(2*lam)*math.log(j)-logA/lam

report={'scope':'Pure binomial counting; not a prime/divisor or witness computation.',
        'exhaustive_rows':0,'exhaustive_columns':0,'thresholds':[]}
for q in range(2,9):
    for j in range(2,251):
        vals=[math.comb(q*j,i)>math.comb(j,i)**q for i in range(j+1)]
        threshold=vals.index(True)
        assert not any(vals[:threshold]) and all(vals[threshold:])
        r=Fraction(1)
        ratios=[]
        for i in range(j):
            step=Fraction((q*j-i)*(i+1)**(q-1),(j-i)**q)
            if ratios: assert ratios[-1]<step
            ratios.append(step)
            r*=step
            assert r==Fraction(math.comb(q*j,i+1),math.comb(j,i+1)**q)
        for i in range(1,j):
            if q*j<=(q+1)*i: assert vals[i]
            if q==2 and i>=2 and 2*j<=3*i+1: assert vals[i]
        report['exhaustive_rows']+=1
        report['exhaustive_columns']+=j+1
        if j in [2,3,4,5,10,50,100,250]:
            t=asymptotic(q,j)
            report['thresholds'].append(dict(q=q,j=j,T=threshold,t=round(t,9),T_minus_t=round(threshold-t,9)))
# Exact high-row threshold cross-check, located using an integer binary search
# justified by the already proven single-crossing property; no factorization.
for q in [2,3,4,8]:
    for j in [1000,10000]:
        lo,hi=1,j
        while lo<hi:
            k=(lo+hi)//2
            if math.comb(q*j,k)>math.comb(j,k)**q: hi=k
            else: lo=k+1
        T=lo
        assert math.comb(q*j,T)>math.comb(j,T)**q
        assert math.comb(q*j,T-1)<=math.comb(j,T-1)**q
        t=asymptotic(q,j)
        report['thresholds'].append(dict(q=q,j=j,T=T,t=round(t,9),T_minus_t=round(T-t,9)))
assert math.comb(2,1)**2==math.comb(4,1)
assert math.comb(4,2)**2>math.comb(8,2)
report['fixed_column_rows']=0
report['fixed_column_examples']=[]
for i in range(2,13):
    fact=math.factorial(i)
    max_gap=0
    for j in range(i,501):
        target=math.comb(j,i)**2
        lo,hi=j,j*j+1
        while lo<hi:
            n=(lo+hi)//2
            if math.comb(n,i)>target:hi=n
            else:lo=n+1
        exact=lo
        lo,hi=j,j*j+1
        while lo<hi:
            n=(lo+hi)//2
            if (2*j-i+1)**(2*i)<=fact*(2*(2*n-i+1))**i:hi=n
            else:lo=n+1
        centered=lo
        assert math.comb(centered,i)>target
        assert exact<=centered
        # Both integer criteria are independently tested, not implemented by binomial ratios.
        lo,hi=j,j*j+1
        while lo<hi:
            n=(lo+hi)//2
            if j**(2*i)<=fact*n**i:hi=n
            else:lo=n+1
        uncentered=lo
        assert math.comb(uncentered,i)>target
        assert centered<=uncentered
        max_gap=max(max_gap,centered-exact)
        report['fixed_column_rows']+=1
        if j in [50,500]:
            a=math.exp(math.lgamma(i+1)/i)
            approximation=(j*j-(i-1)*j)/a+(i-1)/2+(i-1)*(i-2)/(6*a)
            report['fixed_column_examples'].append(dict(i=i,j=j,N=exact,centered_bound=centered,uncentered_bound=uncentered,second_order=round(approximation,9)))
    report.setdefault('max_centered_integer_slack',{})[str(i)]=max_gap
report['complementary_cases']=[]
for n,i,j in [(100,3,10),(600,200,300)]:
    short=2*j<=3*i
    center=(2*j-i+1)**(2*i)<=math.factorial(i)*(2*(2*n-i+1))**i
    actual=math.comb(j,i)**2<math.comb(n,i)
    assert actual and short!=center
    report['complementary_cases'].append(dict(n=n,i=i,j=j,short=short,centered=center,actual=actual))
report['result']='All exact checks passed.'
print(json.dumps(report,ensure_ascii=False,indent=2))
