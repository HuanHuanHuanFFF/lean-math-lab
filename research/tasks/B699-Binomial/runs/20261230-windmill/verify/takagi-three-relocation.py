"""Integer-only certificate for the compact part of the same-half relocation inequality."""
from fractions import Fraction as F

def verify(n=6):
    P=3**n; M=2*P
    # T_n evaluated exactly at k/M in units 1/M (each summand is integral units).
    def trunc(k):
        return sum(min(k%(M//3**j),(-k)%(M//3**j)) for j in range(n))
    # T values enclosed in units 1/(2*M). Tail at most (3/4)/P = 3/(2*M).
    tab=[trunc(k) for k in range(P+1)]
    V=[(2*min(tab[k:k+2]),2*max(tab[k:k+2])+3) for k in range(P)]
    count=0;fail=0;worst=(0,1)
    for i in range(M//6,P):
        # a in [i/M,(i+1)/M], b in [j/M,(j+1)/M];
        # allow b>=1/100, h>=1/216. Closed boxes overlap (fine).
        for j in range(M//100,i+1):
            if 216*(i+1-j)<M: continue
            al,au=V[i];bl,bu=V[j]
            D=max(abs((i+1)*bu-j*al),abs(i*bl-(j+1)*au))
            lhs=D**2*(M+2*(j+1))
            rhs=M*i*max(0,i-j-1)*(bl+3*j)**2
            count+=1
            if lhs>=rhs:fail+=1
            if lhs*worst[1]>rhs*worst[0]:worst=lhs,rhs
    print("depth, boxes, uncertified, max certified ratio",n,count,fail,F(*worst))
    return fail

if __name__=="__main__":
    assert verify()==0
