#!/usr/bin/env python3
"""Exact fixed-3 Pascal color counts on coordinate slices; no search for primes."""
from math import isqrt
from fractions import Fraction
from collections import Counter

def digits(n):
    a=[]
    while n:
        n,r=divmod(n,3);a.append(r)
    return a

def prefix(d,f,k):
    """Number of supported columns 0<=j<k using only literal ternary digit caps."""
    if k<=0:return 0
    t=digits(k)
    if len(t)>len(d):return f[-1]
    t += [0]*(len(d)-len(t))
    a=0
    for q in range(len(d)-1,-1,-1):
        a+=min(t[q],d[q]+1)*f[q]
        if t[q]>d[q]:break
    return a

def row_data(n,lo):
    hi=n//2
    if lo>hi:return 0,0,0
    slots=hi-lo+1
    if n%9>=3:return slots,0,0
    d=digits(n);f=[1]
    for x in d:f.append(f[-1]*(x+1))
    c=int(1 not in d)
    half=(f[-1]+c)//2
    assert half == prefix(d,f,hi+1)   # reflection versus bounded digit count
    ret=half-prefix(d,f,lo)
    return slots,slots-ret,ret

def finite_checks():
    row=[1];test=0;A=M=K=0
    for n in range(1200):
        d=digits(n);f=[1]
        for u in d:f.append(f[-1]*(u+1))
        cur=0
        for k in range(n+2):
            assert prefix(d,f,k)==cur
            if k<len(row):cur+=bool(row[k])
            test+=1
        for lo in (4,max(4,1+isqrt(max(0,n-1))),9):
            a=row[lo:n//2+1]
            eligible=(n<3 or row[3]==0)
            assert row_data(n,lo)==(len(a),sum(i==0 for i in a)*eligible,
                                     sum(i!=0 for i in a)*eligible)
        A+=sum(x!=0 for x in row)
        M+=row_data(n,4)[2]
        h=n+1
        if h>=9:
            w,r=divmod(h,9)
            def f0(a):
                p=1
                for digit in digits(a):p*=digit+1
                return p
            if r==0:K+=int(1 not in digits(w-1))
            t=min(r,3);L=t*(t+1)//2;B=int(t>0)+int(t==3)
            e=6*L-sum(f0(k) for k in range(r))
            assert A+12*K+24+e*f0(w)+6*B*int(1 not in digits(w))==12*M+72*w+12*L
        row=[1]+[(x+y)%3 for x,y in zip(row,row[1:])]+[1]
    print("direct_pascal_prefixes_checked",test)
    for q in (1,2,4,8,16,32,64,128):
        for H in (128,729,1094):
            nrows=[n for n in range(8,H) if n%q==0]
            u0=sum(row_data(n,4)[1] for n in nrows)
            u1=sum(row_data(n,max(4,isqrt(n-1)+1))[1] for n in nrows)
            assert u0>=u1>=0

def at_frontier():
    # External finite threshold is used *only* as coordinates of an example window.
    lo=10**22; hi=2*lo; q=2**56
    B=Counter()
    for k in range(lo//q+1,hi//q+1):
        n=q*k;B['rows']+=1;B['eligible_rows']+=n%9<3
        for name,j0 in (('original',4),('square_cut',max(4,isqrt(n-1)+1))):
            a,b,c=row_data(n,j0)
            B[name,'slots']+=a;B[name,'hit']+=b;B[name,'eligible_miss']+=c
    print("height_window",lo,hi,"strict_lower_inclusive_upper","dyadic_stride",q)
    print("rows",B['rows'],"row_eligible",B['eligible_rows'])
    for name in ('original','square_cut'):
        a,b,c=(B[name,col] for col in ('slots','hit','eligible_miss'))
        print(name,"slots",a,"literal3_hit",b,"eligible_miss",c,
              "hit_percent",f"{float(Fraction(100*b,a)):.9f}")

if __name__=='__main__':
    finite_checks()
    at_frontier()
