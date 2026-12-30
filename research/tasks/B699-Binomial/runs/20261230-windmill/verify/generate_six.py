"""Generate small Lean certificate modules (the generator is outside the trusted base).
All testing/evaluation proofs use only ordinary kernel reduction.
"""
from pathlib import Path
import sys
from generate import chunk_proof
from reciprocal6 import packets

def make(out):
    out.mkdir(exist_ok=True,parents=True)
    rows=packets()
    cover=['import SixSafe','set_option maxRecDepth 100000','set_option maxHeartbeats 0','namespace Windmill699']
    chunk_proof(cover,'cover6','coverSix',1800,5)
    cover+=['theorem cover_six_table : checkRange 1800 11 coverSix=true := R_cover6','end Windmill699','']
    (out/'SixResidues.lean').write_text('\n'.join(cover))
    for q in rows:
        b,per,cap,ks=(q[k] for k in ('b','per','cap','ks'))
        pref=f'six_{b}'
        t=['import SixPacket','set_option maxRecDepth 100000','set_option maxHeartbeats 0','namespace Windmill699']
        t.append(f'private def KS_{b} : List ℕ := '+str(ks))
        hi=chunk_proof(t,f'h_{pref}',f'highSix {b} {cap} KS_{b}',per,7)
        lo=chunk_proof(t,f'l_{pref}',f'lowSix {b} KS_{b}',cap//b+1,7)
        t+='''theorem reciprocal_six_B : ∀ j, 6<j → Good (B*j) 6 j :=
  six_packet (b:=B) (ks:=KS_B) (cap:=CAP) (per:=PER) (h:=HH) (l:=LL)
    (by decide) (by decide) (by decide) (by decide +kernel) HI LO
end Windmill699
'''.replace('CAP',str(cap)).replace('PER',str(per)).replace('HH',str((per-1).bit_length())).replace('LL',str((cap//b).bit_length())).replace('HI',hi).replace('LO',lo).replace('B',str(b)).splitlines()+['']
        (out/f'SixDen{b}.lean').write_text('\n'.join(t))
    bvals=[q['b'] for q in rows]
    main=['import SixBound','import SixResidues']+[f'import SixDen{b}' for b in bvals]
    main+=['set_option maxRecDepth 100000','set_option maxHeartbeats 0','namespace Windmill699',
           'def denList6 : List ℕ := '+str(bvals),
           'private theorem membership6 : checkRange 481 9 (fun b => decide (2≤b ∧ b∣30^9 → b∈denList6))=true := by decide +kernel',
           'theorem index_six_of_column_dvd {n j : ℕ} (hi : 6<j) (hh : j≤n/2) (hd : j∣n) : Good n 6 j := by',
           '  apply reciprocal_six_core _ cover_six_table hi hh hd','  intro b j hb hb4 hmark hj',
           '  have h := of_decide_eq_true (checkRange_sound membership6 (show b<481 by omega))',
           '  have hm := h ⟨hb,hmark⟩','  simp only [denList6,List.mem_cons,List.not_mem_nil,or_false] at hm',
           '  rcases hm with '+' | '.join(['rfl']*len(bvals))]
    main += [f'  · exact reciprocal_six_{b} j hj' for b in bvals]
    main+=['#print axioms index_six_of_column_dvd','#print axioms six_bad_den','end Windmill699','']
    (out/'WindmillReciprocalSix.lean').write_text('\n'.join(main))
if __name__=='__main__':make(Path(sys.argv[1]))
