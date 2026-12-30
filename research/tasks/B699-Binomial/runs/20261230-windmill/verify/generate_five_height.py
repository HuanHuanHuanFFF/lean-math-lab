"""Tame original rows at i=5 imply n|60j. Certify all 30 slopes; no
external hypotheses, large coefficients, or database of rows are required."""
from math import gcd,prod
from pathlib import Path
import sys
from generate import chunk_proof
from generate_eight import PRE,write
def stats():
    rows=[]
    for k in range(1,31):
        g=gcd(k,60);a=k//g;b=60//g
        ks=[0]
        for t in range(1,5):
            P=prod(abs(a*t-b*r) for r in range(t+1))
            if P:
                while P%2==0:P//=2
                while P%3==0:P//=3
            ks.append(5*P)
        cap=max(min((t+ks[t])//b for t in range(1,5) if ks[t] and gcd(b*r-t,6)==1) for r in range(6))
        survivors=[]
        for m in range(cap+1):
            n,j=b*m,a*m
            if j<=5 or any(ks[t] and gcd(n-t,6)==1 and ks[t]%(n-t)!=0 for t in range(1,5)):continue
            lists=[(5,2,2),(7,1,2),(7,1,3),(11,1,1),(11,1,2)]
            assert any(n%p**e<5%p**e and n%p**h<j%p**h for p,e,h in lists)
            survivors.append((n,j))
        rows.append((k,a,b,g,ks,cap,survivors))
    return rows

def make(out):
    out.mkdir(exist_ok=True,parents=True)
    rows=stats()
    for k,a,b,g,ks,cap,_ in rows:
        name=f'FiveFixed{k}'
        l=['import FiveSlopes']+PRE[:]+[f'private def K : List ℕ := {ks}']
        lo=chunk_proof(l,f'qu{k}',f'quintLow {a} {b} K',cap+1,6)
        l.extend([f'theorem fixedFive{k} : ∀ m, 5<{a}*m→Good ({b}*m) 5 ({a}*m) :=',
           f'  quint_packet (cap:={cap}) (ks:=K) (by decide) (by decide +kernel) (by decide +kernel) {lo}'])
        write(out,name,l)
    l=[f'import FiveFixed{k}' for k,*_ in rows]+PRE[:]+[
        'theorem quintic_of_denominator {n j : ℕ} (hj : 5<j) (hh : j≤n/2) (d : n∣60*j) : Good n 5 j := by',
        '  obtain ⟨k,hk⟩ := d',
        '  have he : 60*j=k*n := by simpa [Nat.mul_comm n k] using hk',
        '  have hpos : 0<n := by omega',
        '  have hk0 : 0<k := by by_contra! h; obtain rfl := Nat.eq_zero_of_le_zero h; simp at he; omega',
        '  have hcap : k≤30 := by',
        '    apply Nat.le_of_mul_le_mul_right (c:=n) _ hpos; rw [←he]; omega',
        '  interval_cases k']
    for k,a,b,g,_,_,_ in rows:
        l.append(f'  · exact recover_ratio_general (a:={a}) (b:={b}) (g:={g}) (by decide) (by decide) (by decide) (by decide) (by decide) he hj fixedFive{k}')
    l+=['theorem quintic_cubic_height {n j a b m : ℕ} (hbad : ¬Good n 5 j) (hj : 5<j)',
        '    (hh : j≤n/2) (ha : 0<a) (hc : a.Coprime b) (hn : n=b*m) (hm : j=a*m) : n≤12+360*a^3 := by',
        '  rcases five_cubic_alternative hbad hj hh ha hc hn hm with h|h',
        '  · exact False.elim (hbad (quintic_of_denominator hj hh h))','  · exact h',
        '#print axioms quintic_cubic_height','#print axioms quintic_of_denominator']
    write(out,'WindmillFiveHeight',l)
    print(len(rows),'slopes;',sum(r[5]+1 for r in rows),'coarse interval points;',
          sorted(x for r in rows for x in r[6]),'direct checks.')
if __name__=='__main__':make(Path(sys.argv[1]))
