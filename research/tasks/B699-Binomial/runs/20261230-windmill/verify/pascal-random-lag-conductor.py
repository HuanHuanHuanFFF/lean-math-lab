"""Conductor and large-lag borders of actual length-k Pascal words.
No external modules required. Exact finite counts, no sampling."""
from itertools import product
from math import comb
from fractions import Fraction as Q

def sig(w):
    k=len(w)
    return {d for d in range(1,k) if all(w[i]<=w[k-d+i] for i in range(d))}
def prof(p,m):
    if not m:return Q(1)
    v=[0]+[p-t for t in range(1,p)]
    for _ in range(1,m):
        v=[0]+[(p-t)*((t+1)*v[t]+sum(v[1:t])) for t in range(1,p)]
    return Q(sum(v),(p-1)*p**(2*m-1))
def formula(p,m):
    if m==0:return Q(1)
    if p==3:
        return Q(4*4**(m-1)-3**(m-1),(p-1)*p**(2*m-1))
    # coefficients of (1-9z)^-1,(1-8z)^-1,(1-8z)^-2,(1-5z)^-1.
    num=Q(225,4)*9**(m-1)-Q(392,9)*8**(m-1)-Q(8,3)*m*8**(m-1)-Q(1,36)*5**(m-1)
    return num/((p-1)*p**(2*m-1))
def check(p,k):
    m=k//2
    hits=[0]*(m+1);small=[0]*(m+1);rows=0;bc=0
    for a in range(1,p):
        for tail in product(range(p),repeat=k-1):
            w=(a,)+tail;S=sig(w);rows+=1
            if k<=4:
                x=0
                for t in w:x=p*x+t
                for d in range(1,k):
                    assert (comb(x,x//p**(k-d))%p!=0)==(d in S)
                    bc+=1
            e=0
            while e+1 in S:e+=1
            for d in range(1,m+1):
                small[d]+=d in S;hits[d]+=e>=d
    for d in range(1,m+1):
        assert Q(hits[d],rows)==prof(p,d)==formula(p,d)
        assert Q(small[d],rows)==Q(1,2)*Q(p+1,2*p)**(d-1)
    return rows,bc
def main():
    tot=raw=0
    for p in (3,5):
        for k in range(1,11 if p==3 else 8):
            n,b=check(p,k);tot+=n;raw+=b
        assert all(prof(p,t)==formula(p,t) for t in range(50))
        target=Q(19,20) if p==3 else Q(66721,73984)
        part=sum((prof(p,t) for t in range(1,50)),Q(0))
        assert 0<target-part<Q(1,10**14)
        print("base, mean limiting conductor deficit, mean proper zero lags:",p,target,Q(p,p-1))
    print("distinct positive words:",tot,"ordinary binomial tests:",raw)
if __name__=="__main__":main()
