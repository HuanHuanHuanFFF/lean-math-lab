"""Fixed ternary/quinary dyadic tubes: independent exact finite checks.
No prime search, factoring, float approximations or hidden data.
The logarithmic-forms input to the paper theorem is not tested here."""
from math import comb

def depth(n,j,p):
    total=carry=0
    while n:
        j,b=divmod(j,p);n,d=divmod(n,p)
        carry=int(b+carry>d);total+=carry
    return total

def actual(n,j,p):
    w=comb(n,j);e=0
    while w%p==0:w//=p;e+=1
    return e

def certificate(N,W,p,a):
    P=p**a;Q=1;e=0
    while Q<=P*W:Q*=p;e+=1
    return Q,e,[(x,depth(x,x//P,p))
                 for x in range(max(0,N-W)//Q,(N+W)//Q+1)]

def small():
    checks=0
    for p in (3,5):
        for a in (1,2):
            P=p**a
            for N in (32,64,96,128,256):
                for W in (1,2,5,12):
                    Q,e,pref=certificate(N,W,p,a)
                    lower=min(r for x,r in pref)
                    for n in range(N-W,N+W+1):
                        x,s=divmod(n,Q);q,r=divmod(x,P);y=x-q
                        assert P*Q*y+(P-1)*s==(P-1)*n+Q*r
                        assert abs((P-1)*N-P*Q*y)<=2*P*Q
                        for j in range(max(0,(n-P*W+P-1)//P),min(n,(n+P*W)//P)+1):
                            assert lower<=actual(n,j,p)
                            checks+=1
    return checks

def residues(H):
    z=0;m=1;T=1<<(3*(H//4)+1)
    for v,d in [(1,2),(2,9),(2,7),(2,11),(2,13),(1,17),(1,19)]:
        if d!=2:v=v*pow(T,-1,d)%d
        z+=(v-z)*pow(m,-1,d)%d*m
        m*=d
    return T,z,m

def main():
    print("exact ordinary-binomial comparisons across perturbed rows:",small())
    for H in (256,512,1024,2048):
        N=1<<H;W=N>>(H.bit_length()**2)
        Q,e,pref=certificate(N,W,3,1)
        T,z,m=residues(H)
        u0=(N-W+T-1)//T;u1=(N+W)//T
        c=(u1-z)//m-(u0-1-z)//m
        assert 3*u1**3<T and min(r for x,r in pref)>=1
        print("H, log2(width), base-3 scale, certified lower depths, row count:",
              H,W.bit_length()-1,e,[r for x,r in pref],c)
        if H==512:
            rows=[T*u for u in range(u0+(-u0+z)%m,u1+1,m)]
            assert len(rows)==46 and all(abs(n-N)<=W and n%9==2 and
                all(n%d==2 for d in (7,11,13)) and
                all(n%d==1 for d in (17,19)) for n in rows)
        if H==1024:assert c==7484112544813309037593289021138190
if __name__=="__main__":main()
