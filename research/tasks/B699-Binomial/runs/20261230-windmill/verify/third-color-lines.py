#!/usr/bin/env python3
"""Independent fixed-3 line checks using literal integer binomials and Pascal addition."""
from math import comb
from collections import Counter

def v3(x):
    assert x>0
    r=0
    while x%3==0:
        x//=3;r+=1
    return r

def paths(n,j,m,inc=0):
    out=0
    for t in range(m):
        n,a=divmod(n,3);j,b=divmod(j,3)
        inc=int(a<b+inc);out|=inc<<t
    return out
def bit_mass(mask,m,start=0):
    f=1
    for t in range(m):
        nxt=(mask>>t)&1
        if nxt==start:f*=2
        start=nxt
    return f
def B(a,e):
    return sum((a*j+e)%9<3 and j<=(a*j+e)%9 for j in range(3))
def main():
    phase={}
    for a in (2,5,8):
        phase[a]=[B(a,e) for e in range(9)]
    colors=0; pcount=0
    for a in (2,5,8,11,20,41):
        for e in (0,1,2,3,4,5,6,7,8,23,92,511):
            for m in range(6):
                L=3**m;nz=0;sel=0;hist=Counter();hit=0
                for j in range(L):
                    n=a*j+e
                    # Direct integer/polynomial arithmetic, not digital carry recursion.
                    if n<3000:
                        raw=comb(n,j)%3
                        assert (raw!=0)==(paths(n,j,m)==0)
                        colors+=1
                    p=paths(n,j,m);nz+=not p;sel+=(n%9<3 and not p)
                    hist[p]+=1
                    hit+=(j>=4 and n%9<3 and p==0)
                assert nz==2**m
                if m>=2:
                    assert sel==B(a,e)*2**(m-2)
                    if B(a,e)==0: assert hit==0
                for bits in range(1<<m):
                    assert hist[bits]==bit_mass(bits,m)
                    pcount+=1
                if m<=3:
                    hist=Counter(paths(a*j+e,j,m,1) for j in range(L))
                    for bits in range(1<<m):
                        assert hist[bits]==bit_mass(bits,m,1)
                        pcount+=1
    vals=0; offsets=0
    for m in range(1,6):
        L=3**m
        baseline=Counter(v3(comb(2*j,j)) for j in range(L))
        expected=((2*m-1)*L+1)//4
        assert sum(v*n for v,n in baseline.items())==expected
        es=range(9*L) if m<=3 else list(range(3*L-5,3*L+7))+[0,1,2,L-1,L,L+1,L+2,2*L-1,2*L,2*L+1,8*L-1,9*L-1]
        for e in es:
            q,r=divmod(e,L)
            hist=Counter()
            for j in range(L):
                n=2*j+e
                z=v3(comb(n,j))
                pop=paths(n,j,m).bit_count()
                high=n//L
                assert z==pop+(v3(high) if n%L<j else 0)
                hist[z]+=1;vals+=1
            shift=(L-r)//2*v3(q+1)+(r//2)*v3(q+2)
            assert sum(v*n for v,n in hist.items())==expected+shift
            assert (hist==baseline)==(e%(3*L)<=L+1 or e%(3*L)==3*L-1)
            offsets+=1
    print("affine_low_residue_counts_mod9",phase)
    print("direct_integer_nonzero_comparisons",colors)
    print("prescribed_borrow_string_multiplicities",pcount)
    print("full_shift_valuation_integer_comparisons",vals,"shift_histograms",offsets)
    print("examples_m=3,L=27")
    for e in [0,28,29,53,79,80,81,242,243,244,245]:
        v=Counter(v3(comb(2*j+e,j)) for j in range(27))
        print(e,sorted(v.items()),"sum=",sum(i*n for i,n in v.items()))

if __name__=="__main__":main()
