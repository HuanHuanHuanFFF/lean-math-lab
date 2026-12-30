#!/usr/bin/env python3
"""Generate finite certificate declarations. All arithmetic is rechecked by Lean."""
import sys
from pathlib import Path
from generate import chunk_proof
from reciprocal5 import denominators

def run(out):
    out.mkdir(exist_ok=True,parents=True)
    caps,_=denominators()
    text=['import ReciprocalFive','set_option maxRecDepth 100000','set_option maxHeartbeats 0','namespace Windmill699','']
    for b,cap in caps.items():
        chunk_proof(text,f'd_{b}',f'reciprocalOK {b}',cap+1,7)
    text+=['private theorem denAll (b j : ℕ) (hb : 2≤b) (hd : b∣60) (hj : 5<j) : Good (b*j) 5 j := by',
           '  have hend := Nat.le_of_dvd (by decide : 0<60) hd',
           '  apply fixed5_from_low hb hd hj','  intro x hx',
           '  interval_cases b <;> first | exact False.elim (absurd hd (by decide))']
    text[-1]+=' | first\n'+'\n'.join(f'    | exact checkRange_sound R_d_{b} (show x < {cap+1} by norm_num [denCap] at hx; omega)' for b,cap in caps.items())
    for t in (1,2):
        chunk_proof(text,f'tr_{t}',f'fun k => checkRange 121 7 (tracePair {t} k)',61,1)
    text += ['/-- All legal original triples at index five with j dividing n, without a row bound. -/',
    'theorem index_five_of_column_dvd {n j : ℕ} (hj : 5 < j) (hh : j ≤ n/2) (hd : j∣n) : Good n 5 j := by',
    '  apply reciprocal_five_core denAll _ hj hh hd','  intro t h0 h2',
    '  interval_cases t',
    '  · exact R_tr_1','  · exact R_tr_2',
    '#print axioms index_five_of_column_dvd','end Windmill699','']
    # Function-valued string needs parentheses when applied to the argument.
    s='\n'.join(text)
    for t in (1,2):
        s=s.replace(f'then fun k => checkRange 121 7 (tracePair {t} k) x else',f'then (fun k => checkRange 121 7 (tracePair {t} k)) x else')
    (out/'WindmillReciprocalFive.lean').write_text(s)
if __name__=='__main__':run(Path(sys.argv[1]))
