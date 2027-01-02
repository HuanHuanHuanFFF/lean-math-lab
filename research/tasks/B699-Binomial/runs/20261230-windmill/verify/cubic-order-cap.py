#!/usr/bin/env python3
"""Independent D-first fixed finite enumeration; python3 cubic-order-cap.py.
No database, nonstandard package, or search for prime factors is required."""
from math import isqrt
from collections import defaultdict

def run(B=3969):
    found={}
    for D in range(1,B+1):
        for t in (0,1):
            # 3*S2-t^2 <= 2 sqrt(D); S2=t^2-2b.
            for z in range((isqrt(4*D)-2*t*t)//6+1):
                b=-z
                S=t*t-2*b
                for c in range(-isqrt(S**3//27),isqrt(S**3//27)+1):
                    d=t*t*b*b-4*b**3+4*t**3*c-18*t*b*c-27*c*c
                    if d<=0 or d%D: continue
                    k=isqrt(d//D)
                    if k*k*D!=d:continue
                    f=lambda x: ((x-t)*x+b)*x+c
                    if any(f(i)==0 for i in range(-isqrt(S),isqrt(S)+1)): continue
                    if all(f(x)%16 for x in range(16)):continue
                    found.setdefault(D,(t,b,c,k))
    out={}
    for r in [None,0,1,5]:
        for s in (False,True):
            out[r,s]=min(D for D in found if (r is None or D%8==r) and (not s or D%27==0))
    assert list(out.values())==[229,621,568,1944,961,3969,229,621],out
    for key,D in out.items():
        print(key,D,"finite-screen survivor",found[D])
    print("no claim that any survivor is the discriminant of a bad triple")
if __name__=="__main__": run()
