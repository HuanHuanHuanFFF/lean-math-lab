#!/usr/bin/env python3
"""Independent high-to-low actual minima and exact distribution from low-to-high
four-state fair marks. Standard library; no random sampling is used."""
from collections import Counter
from math import sqrt, log
from argparse import ArgumentParser
# Alternatives for the least sum digit in a full redundant expansion.
def high_minima(N):
    m=[1,2,3]
    for n in range(3,N):
        q,d=divmod(n,3);a,b=m[q],m[q-1]
        m.append((min(a,2*b),min(2*a,b),3*a)[d])
    return m
# State: all preceding trits equal 2, then O+,O-,I+,I-.
go=(((1,1),(2,1),(0,3)),
    ((1,1),(2,1),(4,1)),((3,1),(1,1),(2,1)),
    ((1,2),(4,1),(2,3)),((1,3),(3,1),(2,2)))
out=(1,1,2,2,3)
def law(L):
    vals=Counter({(0,1):1}); marked=Counter({(0,0,0):1})
    for _ in range(L):
        nxt=Counter()
        for (s,c),f in vals.items():
            for t,k in go[s]:nxt[t,k*c]+=f
        vals=nxt
        q=Counter()
        for (i,a,b),f in marked.items():
            if i==0:q[0,a,b]+=2*f;q[1,a,b]+=f
            else:q[0,a+1,b]+=f;q[0,a,b+1]+=f;q[1,a,b]+=f
        marked=q
    raw=Counter(); bt=Counter()
    for (s,c),f in vals.items():raw[c*out[s]]+=f
    # Test exact fair count of 2 and 3 rewards conditional on the total.
    from math import comb
    for (s,a,b),f in marked.items():bt[a,b]+=f
    for (a,b),f in bt.items():
        assert f==comb(a+b,a)*bt[a+b,0]
    return raw
def direct(n):
    qs=[];q=3
    while q<=n:qs.append(q);q*=3
    return min(Counter(tuple(j%q>n%q for q in qs) for j in range(n+1)).values())
if __name__=="__main__":
    ap=ArgumentParser();ap.add_argument("--digits",type=int,default=12)
    ap.add_argument("--direct-rows",type=int,default=700)
    a=ap.parse_args();m=high_minima(3**a.digits)
    assert all(direct(n)==m[n] for n in range(a.direct_rows+1))
    for l in range(a.digits+1):
        assert law(l)==Counter(m[:3**l])
    mu=log(6)/9
    sd=sqrt(2*(log(2)**2+log(3)**2-log(2)*log(3))/27)
    lo,hi=1.,2.
    for _ in range(70):
        s=(lo+hi)/2
        if 3**(s-1)>(3+sqrt(1+4*(2**s+3**s)))/6:hi=s
        else:lo=s
    print("exact integer rows; direct rows; exhaustive histogram lengths:",len(m),a.direct_rows+1,a.digits+1)
    print("typical exponent; trit log-sd; moment transition:",mu/log(3),sd,(lo+hi)/2)
