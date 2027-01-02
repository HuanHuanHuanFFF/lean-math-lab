"""Exact small checks; Python 3, no dependencies. Not a proof by sampling."""
from fractions import Fraction as F
from itertools import accumulate

def carry(k, m, s):
    c = z = 0
    for _ in range(m):
        k, t = divmod(k, s)
        c = (2*t+c)//s
        z += c
    return z, c

def tail(q, b, s):
    if s % 2 == 0:
        return 0
    r = 0
    while r < b and q % s == s//2:
        q //= s
        r += 1
    return r

def var(x):
    u = F(sum(x),len(x))
    return sum((t-u)**2 for t in x)/len(x)

def check(s,m):
    N = s**m
    X = [carry(k,m,s)[0] for k in range(N)]
    # Independent identity: j-th outgoing bit is floor(2*(k mod s^j)/s^j).
    assert X == [sum(2*(k%s**j)//s**j for j in range(1,m+1)) for k in range(N)]
    v = F(s+1,4*(s-1)) if s%2 else F(1,4)
    assert 0 <= v*m-var(X) <= F(7,16)
    for b in range(m+1):
        Q, L = s**b,s**(m-b)
        Z, R = [carry(q,b,s)[0] for q in range(Q)], [tail(q,b,s) for q in range(Q)]
        low = [carry(l,m-b,s) for l in range(L)]
        assert all(X[q*L+l] == low[l][0]+Z[q]+low[l][1]*R[q] for q in range(Q) for l in range(L))
        p = F(sum(y for _,y in low), L)
        E = [F(sum(X[q*L:(q+1)*L]),L) for q in range(Q)]
        assert var(E)==var(Z)-p*(1-p)*var(R)
    S = list(accumulate(X,initial=0))
    E = [[F(0) if t<=i else F((S[t]-S[i])**2,t-i) for t in range(N+1)] for i in range(N)]
    # Optimal interval energy with exactly K nonempty bins by all previous endpoints.
    last = [None]*(N+1); last[0] = F(0)
    for k in range(1,N+1):
        nxt = [None]*(N+1)
        for t in range(k,N+1):
            nxt[t]=max(last[i]+E[i][t] for i in range(k-1,t) if last[i] is not None)
        score = nxt[N]/N-F(S[-1],N)**2
        # Use integer enclosure around log_s k, no floating point acceptance.
        d = 0
        while s**(d+1)<=k: d+=1
        assert score >= v*(d+(s**d!=k))-F(9,8)
        assert score <= v*d+F(11,4)
        if k==N: assert score==var(X)
        last=nxt
    return N

if __name__=="__main__":
    pairs = [(2,6),(3,4),(4,3),(5,2),(6,2),(7,2),(9,2),(10,1),(3,0)]
    print("checked full K ranges:", [(s,m,check(s,m)) for s,m in pairs])
