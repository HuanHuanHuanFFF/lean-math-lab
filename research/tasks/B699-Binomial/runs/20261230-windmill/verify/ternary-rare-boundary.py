#!/usr/bin/env python3
"""Independent arithmetic tests for one-cell outliers in central binomials."""
from fractions import Fraction as F
from math import comb
def digit_sum(n):
    s=0
    while n:s+=n%3;n//=3
    return s
def low(m,x):
    h=0;c=0
    for _ in range(m):
        c=(2*(x%3)+c)//3;h+=c;x//=3
    return h
def exact(m,L):
    P=3**m;q=3**L;Q=(q-1)//2;S=P*Q-(P-3)//2
    C=[];W=[]
    for k in range(P):
        x=S+k;c=low(m,x);w=(2*digit_sum(x)-digit_sum(2*x))//2
        assert w==c+L*(k+1==P)
        if m<=3 and L<=3:
            z=comb(2*x,x);v=0
            while not z%3:v+=1;z//=3
            assert v==w
        C.append(c);W.append(w)
    assert C[-1]==m
    U=F(sum(C),P);V=F(sum(x*x for x in C),P)-U**2
    assert U==F(m,2)-(1-F(1,P))/4
    assert V==sum((1-F(1,9**j))*(2-F(1,3**(m-j)))/4 for j in range(1,m+1))
    M=F(sum(W),P);Var=F(sum(x*x for x in W),P)-M**2
    assert M==U+F(L,P)
    assert Var==V+F(2*L,P)*(m-U)+F(L*L*(P-1),P*P)
    return P
def H(P,x,y):return digit_sum(x//P)+digit_sum(y//P)-digit_sum((x+y)//P)
def coarse_sharp(r):
    U=3**(r-1);P=3*U
    if r==1:s=t=0;i=0;j=2
    else:s=P*(U-1);t=P+U;i=0;j=5
    def label(k):
        x=U*k+s;y=k+t
        return sum(a//(P*P)-b//(P*P) for a,b in ((x,s),(y,t),(x+y,s+t)))
    assert label(i)==label(j)==0
    assert H(P,U*i+s,i+t)-H(P,U*j+s,j+t)==2*r-1
def exact_projection(a,b):
    n=3**a;M=3**b;p=F(n-1,2*n)
    def tail(q):
        j=0
        while j<b and q%3==1:q//=3;j+=1
        return j
    def variance(z):return sum((w-sum(z)/len(z))**2 for w in z)/len(z)
    c=[F(low(b,q)) for q in range(M)]
    r=[F(tail(q)) for q in range(M)]
    proj=[F(sum(low(a+b,q*n+l) for l in range(n)),n) for q in range(M)]
    mu=F(a,2)-(1-F(1,n))/4
    for q in range(M):
        assert proj[q]==mu+c[q]+p*r[q]
        assert c[q]+c[M-1-q]+r[q]==b
    assert variance(proj)==variance(c)-p*(1-p)*variance(r)
    return n*M
if __name__=="__main__":
    print("spatial variance and complementary word identities:",sum(exact_projection(a,b) for a in range(5) for b in range(5)),"cells")
    print("full digit, low carry, mean and variance identities:",sum(exact(m,L) for m in range(1,8) for L in (1,2,3,8,21)),"cells; small subrange also checked by integer binomial")
    for r in range(1,101):coarse_sharp(r)
    print("sharp within-label diameter: minimal buffers r=1..100")
    for m in (4,20,100,500):
        P=3**m;mu=F(m,2)-(1-F(1,P))/4
        V=sum((1-F(1,9**j))*(2-F(1,3**(m-j)))/4 for j in range(1,m+1))
        full=V+2*(m-mu)+P-1
        print("L=P, m =",m,"bulk variance/m =",round(float(V/m),7),"full variance/P =",round(float(full/P),7))
