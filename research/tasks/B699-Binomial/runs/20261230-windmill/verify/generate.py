#!/usr/bin/env python3
"""Generate explicitly kernel-reducible Lean certificate modules from row8.py output.
All numerical input is untrusted: decision procedures are evaluated in Lean's kernel.
"""
import json,sys
from pathlib import Path
from math import gcd

def chunk_proof(text, ident, function, bound, maxdepth=8):
    depth=(bound-1).bit_length()
    base=f"f_{ident}"
    text += [f'private def {base} (x : ℕ) : Bool := if x < {bound} then {function} x else true']
    def gen(start,h):
        name=f"T_{ident}_{start}_{h}"
        typ=f'private theorem {name} : treeAll {base} {h} {start} = true :='
        if h<=maxdepth:
            text.extend([typ,'  by decide +kernel'])
        else:
            left=gen(start,h-1)
            right=gen(start+2**(h-1),h-1)
            text.extend([typ,f'  treeAll_join (h:={h-1}) (start:={start}) {left} {right}'])
        return name
    top=gen(0,depth)
    nm=f'R_{ident}'
    text.extend([f'private theorem {nm} : checkRange {bound} {depth} ({function}) = true :=',
                 f'  checkRange_intro (by decide) {top}'])
    return nm

def emit(packets,d):
    grouped={}
    for q in packets: grouped.setdefault(q['b'],[]).append(q)
    d.mkdir(parents=True,exist_ok=True)
    for b,rs in sorted(grouped.items()):
        text=['import SlopePacket','set_option maxRecDepth 100000','set_option maxHeartbeats 0','namespace Windmill699','']
        parts=[]
        for q in rs:
            initial=len(text)
            a=q['a'];n=q['upper'];per=88200//b; ks=','.join(map(str,q['ks']))
            text.append(f'private def ks_{a}_{b} : List ℕ := [{ks}]')
            hi=chunk_proof(text,f'h_{a}_{b}',f'high {b} {n} ks_{a}_{b}',per)
            lo=chunk_proof(text,f'l_{a}_{b}',f'low {a} {b} ks_{a}_{b}',n//b+1)
            text += [
                     f'theorem ratio_{a}_{b} : ∀ m, 8 < {a}*m → {a}*m ≤ {b}*m → Good ({b}*m) 8 ({a}*m) :=',
                     f'  packet_sound (a:={a}) (b:={b}) (cap:={n}) (per:={per}) (h:={(per-1).bit_length()}) (l:={(n//b).bit_length()}) (ks:=ks_{a}_{b})',
                     f'    (by decide) (by decide) (by decide +kernel) {hi} {lo}','']
            if b==70:
                # Keep the kernel's peak resident set bounded across certificates.
                name=f'Packet{b}a{a}'; parts.append(name)
                (d/f'{name}.lean').write_text('\n'.join(text[:5]+text[initial:]+['end Windmill699','']))
                del text[initial:]
        if parts:
            text=[f'import {name}' for name in parts]+['namespace Windmill699','']
        (d/f'Slopes{b}.lean').write_text('\n'.join(text+['end Windmill699','']))
    text=[*(f'import Slopes{b}' for b in sorted(grouped)),'import SlopeGlue','set_option maxRecDepth 100000','set_option maxHeartbeats 0','namespace Windmill699','',
    '/-- All 210 reduced positive slopes with denominator dividing 420, for arbitrary rows. -/',
    'theorem index_eight_of_denominator {n j : ℕ} (hj : 8 < j) (hhalf : j ≤ n / 2)',
    '    (hdiv : n ∣ 420*j) : Good n 8 j := by',
    '  obtain ⟨k,hk⟩ := hdiv',
    '  have hn : 0 < n := by omega',
    '  have hjn : j ≤ n := by omega',
    '  have hs : 420*j=k*n := by simpa [Nat.mul_comm n k] using hk',
    '  obtain ⟨hlo,hhi⟩ := slope_index_range hj hhalf hs',
    '  interval_cases k']
    for k in range(1,211):
        g=gcd(k,420); a=k//g; b=420//g
        assert any(q['a']==a for q in grouped[b])
        text += [f'  · exact recover_fraction (a:={a}) (b:={b}) (g:={g}) (by decide) (by decide) (by decide) (by decide) (by decide) hs hj hjn ratio_{a}_{b}']
    text += ['','/-- A putative bad row at i=8 has an exceptional small-prime power in n itself. -/',
    'theorem index_eight_of_row {n j : ℕ} (hj : 8 < j) (hhalf : j ≤ n / 2)',
    '    (hsmall : SmallSafe n) : Good n 8 j := by',
    '  by_contra hbad',
    '  exact hbad (index_eight_of_denominator hj hhalf (zero_row hbad (by omega) hsmall))',
    '','theorem index_eight_necessary {n j : ℕ} (hj : 8 < j) (hhalf : j ≤ n / 2)',
    '    (hbad : ¬Good n 8 j) : 8∣n ∨ 9∣n ∨ 25∣n ∨ 49∣n := by',
    '  by_contra! h',
    '  exact hbad (index_eight_of_row hj hhalf ⟨h.1,h.2.1,h.2.2.1,h.2.2.2⟩)',
    '','#print axioms index_eight_of_denominator','#print axioms index_eight_of_row',
    '#print axioms index_eight_necessary','end Windmill699','']
    (d/'WindmillEight.lean').write_text('\n'.join(text))
if __name__=='__main__':
    emit(json.loads(Path(sys.argv[1]).read_text()),Path(sys.argv[2]))
