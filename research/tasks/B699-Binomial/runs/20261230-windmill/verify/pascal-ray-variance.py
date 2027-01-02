#!/usr/bin/env python3
"""Exact stationary correlations from the interval walk vs the closed formula.
Also tests the strict largest-possible variance limit and the isolated minimum."""
from pathlib import Path
from fractions import Fraction as F
from math import gcd
import runpy
U=runpy.run_path(str(Path(__file__).with_name('pascal-ray-pressure.py')))['UniformRay']
def correction(p,A,B,k=None):
    C=B-A
    for D,factor in [(A,F(1,B*C)),(C,F(1,A*B)),(B,F(-1,A*C))]:
        if D%p:continue
        v=0
        while D%p==0:v+=1;D//=p
        return (p**v-1)*factor if k is None else (p**(2*min(v,k))-1)*factor
    return F(0)
def variance(p,A,B):
    return F(p+1,12*(p-1))*(3+2*correction(p,A,B))
def run():
    pairchecks=ext=0
    for p in (3,5):
        for B in range(3,29):
          for A in range(1,(B+1)//2):
            if gcd(A,B)>1:continue
            r=U(p,A,B)
            lengths=[b-a for a,b in zip(r.cuts,r.cuts[1:])]
            f=[F(i)-F(1,2) for i in r.mask];vf=list(f)
            for k in range(8):
                actual=sum(x*y*z for x,y,z in zip(lengths,f,vf))
                assert actual==F(1,12*p**k)*(3+correction(p,A,B,k))
                pairchecks+=1
                vf=[sum(vf[j] for j in row)/p for row in r.adj]
        q=p
        while q<5:q*=p
        target=F(p+1,12*(p-1));runner=variance(p,2,q)
        for B in range(3,501):
            for A in range(1,(B+1)//2):
                if gcd(A,B)>1:continue
                V=variance(p,A,B)
                assert target<=V<5*target
                t=B
                while t%p==0:t//=p
                assert (V==target)==(A==1 and t==1)
                assert (V==runner)==((A,B)==(2,q))
                assert V==target or V>=runner
                ext+=1
        print("base",p,"min",target,"runner",runner,"at",2,q,"unattained supremum",5*target)
    print("exact stationary lag checks",pairchecks,"reduced-slope extremum checks",ext)
if __name__=='__main__':run()