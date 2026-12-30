"""Rebuild fixed rational interpolation certificates (SymPy; not needed for checking)."""
from itertools import combinations
from pathlib import Path
import json
import sympy as sp
from sympy.polys.matrices import DomainMatrix

X, Y = sp.symbols('X Y')
def build(T):
    k = len(T)
    cells = [(sp.Rational(t,r),r) for t in T for r in range(1,t+1)]
    mons = [(d,e) for d in range(1,2*k) for e in range(k) if d+e < 2*k]
    rows = [[q**d*y**e for d,e in mons]+[sp.Integer(-1)] for q,y in cells]
    A = DomainMatrix.from_list_sympy(len(cells), len(mons)+1, rows).to_field()
    Z, piv = A.rref()
    assert len(mons) not in piv
    B = Z.to_Matrix()
    vals = [sp.Integer(0)] * len(mons)
    for h,c in enumerate(piv):
        vals[c] = B[h,-1]
    p = sp.Poly.from_dict({(0,0): sp.Integer(1), **dict(zip(mons,vals))}, (X,Y))
    p = p.clear_denoms(convert=True)[1].primitive()[1]
    terms = sorted((d,e,int(c)) for (d,e),c in p.terms())
    return {"T": T, "terms": terms}

if __name__ == '__main__':
    for i,k in [(3,2),(4,2),(5,3),(6,3),(8,4)]:
        entries = [build(T) for T in combinations(range(1,i),k)]
        Path(__file__).with_name(f'i{i}.jsonl').write_text(''.join(
            json.dumps(x,separators=(',',':'))+'\n' for x in entries))
