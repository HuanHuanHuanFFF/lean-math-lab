"""Certified lower bounds for the minimum fixed-color depth ON AN ENTIRE interval.
No search for a prime: only the indicated colors 3 and 5 are compared.
Python 3; examples at finite exponent heights illustrate, do not prove, density limits.
"""
from math import comb
def v(w,p):
    assert w>0
    a=0
    while w%p==0: w//=p;a+=1
    return a
def reference(n,p):
    r=n%p
    return (v(n-r,p)-(p==3)) if r<=2 else 0
def cert(n,p,l,r,ms):
    return sum(l//P==r//P and l%P>n%P for P in ms)
def powers(n,p):
    ms=[];P=p
    while P<=n:ms.append(P);P*=p
    return ms
def small_check():
    ntest=0
    for n in range(8,171):
        for p in (3,5):
            ms=powers(n,p)
            w=[v(comb(n,j),p) for j in range(n+1)]
            for l in range(n//2+1):
                for delta in (0,1,4,10):
                    r=min(n//2,l+delta)
                    c=cert(n,p,l,r,ms)
                    assert c<=min(w[l:r+1])
                    if l==r:assert c==w[l]
                    ntest+=1
    return ntest
def demo(stop=6552):
    top={3:1,5:1}
    Hs=(600,1800,3600,6500)
    counts={};phase={}
    for h in range(1,stop+1):
        n=1<<h
        for p in top:
            while top[p]*p<=n:top[p]*=p
        if h<60:continue
        # Every j in this slowly shrinking window is safe whenever its
        # uniform certificate reaches the actual row's reference depth.
        w=n//(h*h)
        l=(n+2)//3-w;r=n//3+w
        c={}
        for p in (3,5):
            P=top[p]; ms=[]
            while P>1 and P>r-l:ms.append(P);P//=p
            c[p]=cert(n,p,l,r,ms)>=reference(n,p)
        for H in Hs:
            if h>H:continue
            a=counts.setdefault(H,[0,0]);a[0]+=1;a[1]+=all(c.values())
            if h%60==1:
                b=phase.setdefault(H,[0,0]);b[0]+=1;b[1]+=all(c.values())
    for H in Hs:
        print(H,counts[H],phase[H])
if __name__=="__main__":
    print("exact small interval comparisons:",small_check());demo()