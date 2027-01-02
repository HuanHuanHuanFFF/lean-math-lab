#!/usr/bin/env python3
"""Cross-check cumulative-height language, independently of compiled certificates.
With --all, NumPy (integer arrays only) recalculates both full finite margins."""
from itertools import product, permutations
from math import comb, factorial
from collections import defaultdict
import sys
def strict_word(w,L,K,H):
    return all(H-K<=sum(w[s:s+L-1])<=H for s in range(len(w)-L+2)) and all(
        sum(w[s:s+L])<=H for s in range(len(w)-L+1))
def path_count(L,K,H,N):
    W={s:1 for s in product(range(K+1),repeat=L) if sum(s)==H}
    for _ in range(N-(L-1)):
        V=defaultdict(int)
        for s,count in W.items():
            a,b,*tail=s
            for step in range(min(a,K-b)+1):V[(b+step,*tail,a-step)]+=count
        W=V
    return sum(W.values())
def finite():
    controls=0
    for L in (2,3,4,5):
        for K in (1,2,3):
            for n in (L-1,L,L+1,L+2):
                counts=[]
                for H in range(L*K+1):
                    cnt=sum(strict_word(w,L,K,H) for w in product(range(K+1),repeat=n))
                    assert cnt==path_count(L,K,H,n)
                    counts.append(cnt);controls+=1
                assert all(a*c<=b*b for a,b,c in zip(counts,counts[1:],counts[2:]))
    print('physical path counts equal independent sliding-word counts:',controls)
def volumes():
    def cyc(w):
        return sum(a>b for a,b in zip(w,w[1:]+w[:1]))
    checks=0; out=[]
    for n in range(4,8):
        for L in (3,4):
            for r in range(1,L):
                a=sum(all(cyc(w[j:j+L])>=r for j in range(n+2-L)) and
                      all(cyc(w[j:j+L+1])<=r for j in range(n+1-L))
                      for w in permutations(range(n+1)))
                # Alcoved polytopes: the leading Ehrhart difference equals n! * volume.
                b=sum((-1)**(n-k)*comb(n,k)*path_count(L,k,r*k,n) for k in range(n+1))
                assert a==(n+1)*b,(L,r,n,a,b)
                checks+=1
                if L==4 and n==7:out.append(a)
    print('permutation/independent leading Ehrhart coefficient controls:',checks,'length-8 permutation counts for L=4:',out)
def bounds(K,H):
    import numpy as np
    S=10**8; M=10**6; q=K+1
    a,b,c=np.ogrid[:q,:q,:q]
    v=(H-K<=a+b+c)&(a+b+c<=H)
    lo=np.maximum(0,H-K-b-c)
    hi=np.minimum(K,H-a-b-c)
    # Clip indices only on states outside the mask.
    lo=lo.clip(0,q); hi=(hi+1).clip(0,q)
    x=v.astype(np.int64)*S
    for _ in range(42):
        z=np.concatenate((np.zeros((q,q,1),dtype=np.int64),x.cumsum(axis=2)),axis=2)
        y=np.where(v,z[b,c,hi]-z[b,c,lo],0)
        if _==41:
            return int(((y[v]*M)//x[v]).min()),int(((y[v]*M+x[v]-1)//x[v]).max())
        # max 89*(1+10^8)*10^8; safely below int64 capacity.
        x=np.where(v,1+y*S//y.max(),0)
def checkall():
    z={k:[bounds(k,i*k) for i in (1,2,3)] for k in range(1,89)}
    direct=min(z[k][1][0]-max(z[k][0][1],z[k][2][1]) for k in range(1,40))
    coarse=min(z[k-6][1][0]-max(z[k][0][1],z[k+9][2][1]) for k in range(40,80))
    assert min(direct,coarse)>0
    print('independent integer-scaled margins at step 41, in millionths:', direct,coarse)
if __name__=='__main__':
    finite();volumes()
    if '--all' in sys.argv:checkall()
