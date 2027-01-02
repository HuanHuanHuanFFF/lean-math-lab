"""Check the fixed-digit weighting and residue decorrelation behind the
limiting measure. Standard library only. The rational tilt xi=1/2 is
used for exact integer tests; the paper gives arbitrary 0<xi<1."""
from math import comb, log

def digsum(n,p):
    s=0
    while n:
        n,r=divmod(n,p);s+=r
    return s

def valuation(n,p):
    z=0
    while n%p==0:
        n//=p;z+=1
    return z

def add_digits(w,p,mod):
    """Integer mass, digit d has weight 2^(p-1-d)."""
    out=[0]*mod
    for r,v in enumerate(w):
        for d in range(p):out[(p*r+d)%mod]+=v*(1<<(p-1-d))
    return out

def cylinder(p,a,k,pref):
    P=p**a; L=P-1
    g=[0]*L
    for s in range(P):g[s%L]+=1<<digsum(s,p)
    code=0;wt=1
    for d in pref:
        code=p*code+d;wt*=1<<(p-1-d)
    v=[0]*L;v[code%L]=wt
    for _ in range(k-len(pref)):v=add_digits(v,p,L)
    measured=sum(vr*gr for vr,gr in zip(v,g))
    return measured,sum(v),sum(g),L

def exact(p,a,k,pref):
    """The chosen y-prefix lies strictly inside the allowed y/p^k interval."""
    P=p**a; R=0
    code=0
    for d in pref:code=p*code+d
    low=code*p**(k-len(pref)); high=(code+1)*p**(k-len(pref))
    assert p*P*low>(P-1)*p**k and P*high<(P-1)*p**k
    for x in range(p**(k-1),p**k):
        q=x//P;y=x-q
        if low<=y<high:
            E=valuation(comb(x,q),p)
            R+=1<<((p-1)*(k-E))
    return R

def main():
    n=0
    for p in (3,5):
        for a in (1,2):
            for k in range(3,7 if p==3 else 5):
                for pref in ((1,0,1),(1,1,0)):
                    got=cylinder(p,a,k,pref)[0]
                    assert got==exact(p,a,k,pref),(p,a,k,pref)
                    n+=1
            errs=[]
            for k in (8,20,60,120):
                m,v,g,L=cylinder(p,a,k,(1,0,1))
                errs.append(abs(m*L-v*g)/(v*g))
            assert errs[-1]<1e-9,(p,a,errs)
            print("residue-mean relative error",p,a,errs)
    print("ordinary binomial / residue-weighted cylinders:",n)
    for p in (3,5):
        xi=p**(-1/(p-1));Z=sum(xi**i for i in range(p))
        w=[xi**i/Z for i in range(p)]
        dim=-sum(u*log(u,p) for u in w)
        print("color, digit probabilities, dimension:",p,w,dim)
if __name__=="__main__":main()
