"""Independent exact check of the Jacobi root-count bridge.
No floating roots: compare Euclidean Sturm divisions of binomial coefficient
polynomials against the signed leading minors of the radial Hamming matrix.
Python 3 standard library only."""
from math import comb, gcd
from functools import reduce

def primitive(p):
    while p and p[-1] == 0: p.pop()
    g=reduce(gcd,p,0)
    return [a//g for a in p] if p else []

def neg_remainder(a,b):
    r=list(a)
    while r and len(r)>=len(b):
        s=len(r)-len(b); lb=b[-1]
        c=(1 if lb>0 else -1)*r[-1]
        r=[abs(lb)*x for x in r]
        for i,v in enumerate(b):r[i+s]-=c*v
        r=primitive(r)
    return [-x for x in r]

def sturm(f):
    seq=[primitive(f[:]),primitive([i*f[i] for i in range(1,len(f))])]
    while seq[-1]:
        r=neg_remainder(seq[-2],seq[-1])
        if not r: break
        seq.append(r)
    assert len(seq[-1])==1, "multiplicity not expected"
    return seq

def numerator(f,u,v):
    return sum(a*(-u)**r*v**(len(f)-1-r) for r,a in enumerate(f))

def changes(xs):
    xs=[x>0 for x in xs if x]
    return sum(a!=b for a,b in zip(xs,xs[1:]))

def euclid(seq,u,v):
    at=[numerator(g,u,v) for g in seq]
    atmin=[g[-1]*(-1)**(len(g)-1) for g in seq]
    on=int(at[0]==0)
    return changes(atmin)-changes(at)-on,on

def radial(n,j,k,u,v):
    c=n-j; level=u*c-v*j
    vals=[1,level]
    for h in range(1,k):
        vals.append((level-(u-v)*h)*vals[-1]-u*v*h*(n-h+1)*vals[-2])
    return changes(vals),int(vals[-1]==0)

def check():
    cases=oncut=0
    for n in range(3,55):
      for j in range(1,n//2+1):
        for k in range(1,min(9,j)+1):
          f=[comb(j,k-a)*comb(n-j,a) for a in range(k+1)]
          seq=sturm(f)
          for u,v in [(1,4),(1,2),(2,3),(1,1),(3,2),(2,1),(3,1),(4,1),(7,2)]:
            got,expected=radial(n,j,k,u,v),euclid(seq,u,v)
            assert got==expected,(n,j,k,u,v,got,expected)
            cases+=1;oncut+=got[1]
            if k==3 and u==v:
                assert (got==(0,0)) == ((n-2*j)**2>3*n-2)
    terminal=[]
    for d in (0,1,2,3,6,91):
        from math import isqrt
        h=1+2*d*d*(d*d-1)//3
        z=isqrt(h); assert z*z==h
        for n in {d*d+1+z,d*d+1-z}:
            if (n-d)%2:continue
            j=(n-d)//2
            if j<=4 or 2*j>n:continue
            f=[comb(j,4-a)*comb(n-j,a) for a in range(5)]
            nr=euclid(sturm(f),1,1)
            assert nr==radial(n,j,4,1,1) and nr[1]==1
            terminal.append((n,j,nr[0]))
    assert sorted(terminal)==[(17,7,1),(66,30,1),(1521,715,0),(15043,7476,1)]
    print(cases,"strict-cut comparisons;",oncut,"exact endpoint hits.")
    print("Quartic endpoint rows and number strictly beyond:",sorted(terminal))
if __name__=="__main__":check()