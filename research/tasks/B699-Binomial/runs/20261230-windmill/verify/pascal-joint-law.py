#!/usr/bin/env python3
"""Empirical full-row two-color CDF discrepancy; exact integer tables until decimal display.
Default input sizes require a few seconds and no third-party package. Finite diagnostics cannot prove a limit."""
from collections import Counter
from fractions import Fraction as F
from math import comb
def trace(n,p):
    d=bytearray(n+1)
    for j in range(p,n+1,p):d[j]=d[j//p]+1
    out=bytearray(n+1);k=0
    for j in range(n):
        k+=d[n-j]-d[j+1];out[j+1]=k
    assert k==0
    return out
def result(n):
    X=trace(n,3);Y=trace(n,5);N=n+1
    if n<=100:
        def v(p,m):
            a=0
            while not m%p:a+=1;m//=p
            return a
        assert list(zip(X,Y))==[(v(3,comb(n,j)),v(5,comb(n,j))) for j in range(N)]
    mx=max(X);my=max(Y)
    counts=[[0]*(my+2) for _ in range(mx+2)]
    for (a,b),c in Counter(zip(X,Y)).items():counts[a+1][b+1]=c
    for i in range(1,mx+2):
      for j in range(1,my+2):
        counts[i][j]+=counts[i-1][j]+counts[i][j-1]-counts[i-1][j-1]
    assert counts[-1][-1]==N
    d=max(abs(N*counts[i][j]-counts[i][-1]*counts[-1][j]) for i in range(mx+2) for j in range(my+2))
    return F(d,N*N)
if __name__=='__main__':
    for n in range(1,101):result(n)
    for n in [2**12,2**16,2**20,3**8,3**10,3**12]:
        e=result(n)
        print(n,e,round(float(e),7))
