#!/usr/bin/env python3
"""Exact optional extended circuit-clone census: python3 circuit-blowup-minima.py [7 8 ...]."""
from pathlib import Path
import runpy
globals().update({k:v for k,v in runpy.run_path(str(Path(__file__).with_name("circuit-blowup.py"))).items() if not k.startswith("__")})
def local_possible(w,parts=8):
    D=prod(w)*parts**len(w)
    for i in range(2,len(w),2):
        x,y=w[i-1],w[i]
        if x==y:return False
        for seg in range(parts):
            l=x*parts+seg*(y-x);h=l+y-x
            if prod(h-a*parts for a in w[:i])*prod(a*parts-l for a in w[i:])>=D:break
        else:return False
    return True
def targeted(n,slack=4):
    base=(49*n**3+241)//242
    import time
    for t in range(base,ceil(n/(2*sin(pi/(2*n))**2))+slack+1):
        cnt=[0,0,0]; ans=None
        def rec(w,rem):
            nonlocal ans
            k=n-len(w)
            if k==0:
                assert rem==0
                cnt[0]+=1
                if local_possible(w):
                    cnt[1]+=1
                    if roots_real(circuit(w))==n:ans=w;cnt[2]+=1
                return
            low=max(w[-1],(49*(len(w)+1)**3+241)//242-sum(w))
            if len(w)>=2 and w[-1]==w[-2]:low=max(low,w[-1]+1)
            for a in ([rem] if k==1 else range(low,rem//k+1)):
                if a<low:continue
                w2=w+(a,)
                if len(w2)%2 and len(w2)!=n and not local_possible(w2):continue
                rec(w2,rem-a)
                if ans:return
        rec((1,1),t-2)
        print(n,t,ans,cnt,flush=True)
        if ans:return
if __name__=='__main__':
    import sys
    for nn in map(int,sys.argv[1:] or (7,8)):targeted(nn,6)
