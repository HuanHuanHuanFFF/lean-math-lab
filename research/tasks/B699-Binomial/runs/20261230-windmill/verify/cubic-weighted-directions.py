#!/usr/bin/env python3
"""Independent exact finite checks behind the weighted and two-place arguments.
No integer factorization, hidden data or guessed bad pairs. Python 3.8+.
"""
from fractions import Fraction as Q
from math import comb
def dim(s,k):
    return sum(1 for b in range(2*s+1) for w in range(2*s+1)
               if abs(b-w)<=s and b+w>=k)
def d(s):return 3*s*(s+1)+1
def area(l):
    if l<=1:return 3-l*l/2
    if l<=3:return Q(7,2)-l
    return (4-l)**2/2
def run():
    n=0
    for s in range(1,45):
        for k in range(s+1):
            assert dim(s,k)==d(s)-comb(k+1,2)
            # At N=0, use the injected N^t times the forced row forms.
            two=sum(d(s-t)-comb(max(k-t,0)+1,2) for t in range(1,s+1))
            assert two==s**3-comb(k+1,3)
            n+=1
    print('exact triangular-cut and 2-adic filtration counts:',n)
    l=Q(27,80);delta=Q(21,125)
    A=area(l);J=1-l**3/6
    # theta ranges through [0,1]: both endpoints strictly win in squared form.
    assert 8*delta*A/9>(1-J/A)**2 and 8*delta*A/9>(1-l)**2
    # theta-dependent optimization: compare the proposed rational minimizer to a grid.
    for t in (Q(0),Q(1,10),Q(1,6),Q(1,5),Q(6,25),Q(1,4)):
        choice=6*t if t<=Q(1,6) else 7-1/t
        val=(1-t*choice)**2/(2*area(choice))
        expected=Q(1,6)-t*t if t<=Q(1,6) else 2*t-7*t*t
        assert val==expected
        assert all((1-t*x)**2>=2*area(x)*val for x in (Q(i,100) for i in range(400)))
    # Independent rational enclosures for the degree-independent exponent.
    lo,hi=Q(0),Q(1)
    for _ in range(60):
        mid=(lo+hi)/2
        if mid**3-9*mid+3>0:lo=mid
        else:hi=mid
    boundlo=1-9*(1-lo)**2/(8*area(hi))
    boundhi=1-9*(1-hi)**2/(8*area(lo))
    assert Q(832278138386,10**12)<boundlo<boundhi<Q(832278138387,10**12)
    print('unrestricted algebraic-direction exponent lies in (0.832278138386, 0.832278138387)')
    print('rational 104/125 uniform threshold and all 6 sampled weighted optima verified algebraically')
if __name__=='__main__':run()
