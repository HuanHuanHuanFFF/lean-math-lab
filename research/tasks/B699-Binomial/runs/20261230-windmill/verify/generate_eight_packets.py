"""Produce Lean proofs for the fixed 2,203 reciprocal denominator labels.
The generator is untrusted: the kernel checks all label arithmetic, collective
cover, supplied factorizations, residue classes, and terminal exclusions.
See reciprocal8.py and reciprocal8_independent.py for two independent replays.
"""
from pathlib import Path
import sys
from math import gcd,prod,lcm,isqrt
from reciprocal8 import denominators,rough_factors,patterns,P,L
from generate import chunk_proof
from generate_eight import PRE,write,proof_tree

def labels():
    out=[]
    for b in denominators(11163600):
        moves=[t for t in range(1,8) if t%b];gm=gcd(b,P);skip=L%b!=0
        allow=sum(1<<t for t in moves)
        mask=next(z for z in range(1,256) if z&allow==z and all(z&v for v in patterns(gm,not skip)))
        data={}
        ks=[0]*8
        for t in moves:
            fact={2:2,3:1,5:1,7:1}
            for r in range(t+1):
                for p,e in rough_factors(abs(t-b*r)):
                    fact[p]=max(e,fact.get(p,0))
            ks[t]=prod(p**e for p,e in fact.items())//420
            if mask & 1<<t:data[t]=list(fact.items())
        out.append((b,ks,(gm,skip,mask),data))
    return out

def tr(xs,leaf,node):
    if len(xs)==1:return leaf(xs[0])
    n=len(xs)//2
    return node(xs[n-1],tr(xs[:n],leaf,node),tr(xs[n:],leaf,node))

def gen(out):
    out.mkdir(exist_ok=True,parents=True)
    rows=labels(); groups=sorted({r[2] for r in rows});gidx={k:i for i,k in enumerate(groups)}
    for key in groups:
        g,skip,m=key;i=gidx[key];moves=[t for t in range(1,8) if m&1<<t]
        per=P//g;flag=str(skip).lower()
        s=['import EightPacket']+PRE[:]
        if per<=2048:
            nm=chunk_proof(s,'mask'+str(i),f'eightCovered {g} {flag} {moves}',per,6)
        else:
            depth=(per-1).bit_length();fn=f'maskVerifier{i}';mfn=f'EightMask{i}Fn'
            write(out,mfn,['import EightPacket']+PRE[:]+[
                f'def {fn} (x : ℕ) : Bool := if x<{per} then eightCovered {g} {flag} {moves} x else true'])
            ims=[];ns=[]
            for k in range(1<<(depth-10)):
                n=k*1024
                if n>=per:
                    ns.append(f'empty{i}x{k}')
                    continue
                mod=f'EightMask{i}Block{k}';ims.append(mod)
                z=['import '+mfn]+PRE[:]
                ns.append(proof_tree(z,f'coverMask{i}',fn,n,10,6,True))
                write(out,mod,z)
            s=['import '+m for m in ims]+PRE[:]
            for k,name in enumerate(ns):
                if name.startswith('empty'):
                    s.append(f'private theorem {name} : treeAll {fn} 10 {k*1024}=true := by decide +kernel')
            for h in range(10,depth):
                new=[]
                for k in range(0,len(ns),2):
                    n=k*2**h;name=f'joinMask{i}_{n}_{h+1}'
                    s.append(f'private theorem {name} : treeAll {fn} {h+1} {n}=true := treeAll_join (h:={h}) (start:={n}) {ns[k]} {ns[k+1]}')
                    new.append(name)
                ns=new
            nm=f'(checkRange_intro (by decide) {ns[0]})'
        s.append(f'theorem maskCover{i} : checkRange {per} {(per-1).bit_length()} (eightCovered {g} {flag} {moves})=true := {nm}')
        write(out,'EightMask'+str(i),s)
    primes=sorted({p for _,_,_,data in rows for fac in data.values() for p,e in fac})
    pgroup={p:i//64 for i,p in enumerate(primes)}
    def multSize(p):
        return min(k for k in [2,4,8,16,32,64,128,256,512,1024,2048,4096,8192,9000] if p<(k+1)**2)
    for k in sorted({multSize(p) for p in primes if p>3}):
        Z=lcm(*range(1,k+1));s=['import EightPacket']+PRE[:]
        s.append(f'def windMultiple{k} : ℕ := {Z}')
        key=chunk_proof(s,f'multi{k}',f'(fun q : ℕ => decide (q=0 ∨ q∣windMultiple{k}))',k+1,6)
        s.append(f'theorem windMultipleOK{k} : checkRange {k+1} {k.bit_length()} (fun q : ℕ => decide (q=0 ∨ q∣windMultiple{k}))=true := {key}')
        write(out,f'EightMulti{k}',s)
    for i in sorted(set(pgroup.values())):
        ps=[p for p in primes if pgroup[p]==i]
        s=['import EightPacket']+[f'import EightMulti{k}' for k in sorted({multSize(p) for p in ps if p>3})]+PRE[:]
        for p in ps:
            k=multSize(p)
            pf='by decide' if p<=3 else f'known_prime (by decide) (by decide) windMultipleOK{k} (by decide +kernel)'
            s.append(f'theorem windConstPrime{p} : Nat.Prime {p} := {pf}')
        write(out,f'EightPrimeBlock{i}',s)
    chunks=[rows[i:i+16] for i in range(0,len(rows),16)]
    for ix,chunk in enumerate(chunks):
        cbs=[c[0] for c in chunk]
        datmod=f'EightKeyBlock{ix}'
        exp=lambda m,l,r: f'(.node {m} {l} {r})'
        s=['import EightIndex']+PRE[:]+[
            f'def windKey{ix} : RatioTree := '+tr(cbs,lambda b:f'(.leaf {b})',exp)]
        write(out,datmod,s)
        mids=sorted({gidx[r[2]] for r in chunk});ps=sorted({pgroup[p] for *_,data in chunk for fac in data.values() for p,e in fac})
        s=['import '+datmod]+[f'import EightMask{i}' for i in mids]+[f'import EightPrimeBlock{i}' for i in ps]+PRE[:]
        for b,ks,key,data in chunk:
            g,skip,m=key;flag=str(skip).lower(); moves=list(data);per=P//g
            s += [f'private def K{b} : List ℕ := {ks}',
                  f'private theorem H{b} : checkDet 1 {b} K{b}=true := by decide +kernel']
            for t,fac in data.items():
                f=f'F{b}_{t}';nm=f'proof{b}_{t}'
                s += [f'private def {f} : List (ℕ×ℕ) := '+str(fac),
                      f'private theorem {nm} : ∀ j, 8<j → SmallSafe ({b}*j-{t}) → Good ({b}*j) 8 j := by',
                      f'  apply eight_anchor (ks:=K{b}) (fs:={f}) (skip:={flag}) (by decide) (by decide) (by decide) (by decide) H{b} (by decide +kernel)',
                      f'  · intro q hq; simp only [{f}, List.mem_cons, List.not_mem_nil, or_false] at hq',
                      '    rcases hq with '+'|'.join(['rfl']*len(fac))]
                s += [f'    · exact windConstPrime{p}' for p,e in fac]
                s += ['  · decide +kernel']
            s += [f'private theorem ratio{b} : Reciprocal8 {b} := by',
                  f'  apply eight_packet (g:={g}) (per:={per}) (skip:={flag}) (moves:={moves}) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) maskCover{gidx[key]}',
                  '  intro t ht',
                  '  simp only [List.mem_cons,List.not_mem_nil,or_false] at ht',
                  '  rcases ht with '+'|'.join(['rfl']*len(moves))]
            s += [f'  · exact proof{b}_{t}' for t in moves]
        s += [f'theorem validKey{ix} : windKey{ix}.valid := '+tr(cbs,lambda b:f'ratio{b}',lambda _,l,r:f'⟨{l}, {r}⟩')]
        write(out,f'EightVerified{ix}',s)
    ids=list(range(len(chunks)))
    s=[f'import EightKeyBlock{i}' for i in ids]+PRE[:]
    s += ['def windTree : RatioTree := '+tr(ids,lambda i:f'windKey{i}',lambda i,l,r:f'(.node {chunks[i][-1][0]} {l} {r})')]
    write(out,'EightKeys',s)
    for k in range(24):
        z=['import EightKeys']+PRE[:]
        for l in range(24):
            z.append(f'private theorem MM{k}_{l} : suppliedCheck (ratioMarker windTree) [(5,23),(7,23)] {2**k*3**l}=true := by decide +kernel')
        z.extend([f'theorem markRow{k} : suppliedCheck (ratioMarker windTree) [(3,23),(5,23),(7,23)] {2**k}=true := by',
            '  change (List.range 24).all _=true; apply List.all_eq_true.mpr',
            '  intro l hl; have := List.mem_range.mp hl','  interval_cases l'])
        z.extend(f'  · exact MM{k}_{l}' for l in range(24))
        write(out,f'EightLookupRow{k}',z)
    s=[f'import EightLookupRow{k}' for k in range(24)]+PRE[:]
    s+=['theorem marked_ratios : suppliedCheck (ratioMarker windTree) ratioExponents 1=true := by',
        '  change (List.range 24).all _=true; apply List.all_eq_true.mpr',
        '  intro k hk; have := List.mem_range.mp hk',
        '  interval_cases k']
    s += [f'  · exact markRow{k}' for k in range(24)]
    write(out,'EightLookup',s)
    s=['import EightLookup','import EightResidues']+[f'import EightVerified{i}' for i in ids]+PRE[:]
    s+=['theorem eight_tree_valid : windTree.valid := '+tr(ids,lambda i:f'validKey{i}',lambda _,l,r:f'⟨{l}, {r}⟩'),
        'theorem index_eight_of_column_dvd {n j : ℕ} (hj : 8<j) (hh : j≤n/2) (hd : j∣n) : Good n 8 j :=',
        '  eight_reciprocal_core eight_tree_valid marked_ratios cover_eight_table hj hh hd',
        '#print axioms index_eight_of_column_dvd']
    write(out,'WindmillReciprocalEight',s)

if __name__=='__main__':gen(Path(sys.argv[1]))
