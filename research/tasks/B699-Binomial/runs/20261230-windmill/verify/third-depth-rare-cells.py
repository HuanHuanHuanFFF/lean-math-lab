"""Exact independent verification of the bivariate third-index depth-loss law."""
from math import comb
from collections import Counter

def valuations(n,p):
    tab=[0]*(n+1)
    for x in range(p,n+1,p): tab[x]=tab[x//p]+1
    return tab
def count(p,maxm,i=3):
    nmax=p**maxm
    val=valuations(nmax,p)
    stat=Counter()
    for n in range(i,nmax):
        r=n%p
        if r>=i: continue
        t=val[n-r]; x=t-(p==i)
        if n<200:
            b=comb(n,i); e=0
            while b%p==0: e+=1; b//=p
            assert e==x
        if x<=0:continue
        y=0
        for j in range(n+1):
            if n<100:
                b=comb(n,j); e=0
                while b%p==0: e+=1; b//=p
                assert e==y
            if y<x:
                length=1
                while n>=p**length:length+=1
                for ell in range(1,x-y+1):
                    stat[length,r,ell,t]+=1
            if j<n:y+=val[n-j]-val[j+1]
        assert y==0
    return stat
def conv(A,B):
    C=[0]*(len(A)+len(B)-1)
    for i,x in enumerate(A):
        for j,y in enumerate(B): C[i+j]+=x*y
    return C
def gf(p,r,ell,y,m,i=3):
    D=p*(p+1)//2; E=p*(p-1)//2; H=(p-1)*(p-2)//2
    a=(p==i)+ell
    tail=E*H-D*(D-1)
    top=[0]*(a+1)+[(r+1)*y**a*x for x in (
        D-1,(p-1)*y*E-p*y*(D-1),y*tail,-p*y*y*((p-1)*E+tail))]
    den=conv([1,-(p+1)*y,p*y*y],[1,-D,-D*y,p**3*y])
    z=[]
    for i in range(m+1):
        z.append((top[i] if i<len(top) else 0)-sum(den[j]*z[i-j] for j in range(1,min(i+1,len(den)))))
    return z
def check(p,m,i=3):
    c=count(p,m,i);checks=0
    for r in range(i):
        for ell in range(1,m+1):
            # Polynomial identity in y in each finite size, not float fitting.
            for y in range(1,m+2):
                a=gf(p,r,ell,y,m,i); total=0
                for N in range(m+1):
                    total+=sum(c[N,r,ell,t]*y**t for t in range(m+1))
                    assert a[N]==total,(p,N,r,ell,y,a[N],total)
                    checks+=1
    print("reference",i,"color",p,p**m*(p**m+1)//2,"triangle cells,",checks,"bivariate coefficient checks")
    print("one-residue first-tail counts per size:",gf(p,0,1,1,m,i))
def main():
    check(3,7);check(5,5);check(5,4,4);check(5,4,5)
if __name__=="__main__":main()