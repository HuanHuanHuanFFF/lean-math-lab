"""Kernel certificates for Windmill's bounded fixed-index reciprocal-eight argument."""
from pathlib import Path
import sys
PRE=['set_option maxRecDepth 100000','set_option maxHeartbeats 0','namespace Windmill699']
def write(out,name,src):
    path=out/(name+'.lean');data='\n'.join(src+['end Windmill699',''])
    if not path.exists() or path.read_text()!=data:path.write_text(data)
def proof_tree(lines,pref,fn,lo,h,block,public=False):
    name=f'{pref}_{lo}_{h}'
    if h<=block:
        pf='by decide +kernel'
    else:
        l=proof_tree(lines,pref,fn,lo,h-1,block)
        r=proof_tree(lines,pref,fn,lo+2**(h-1),h-1,block)
        pf=f'treeAll_join (h:={h-1}) (start:={lo}) {l} {r}'
    lines.append(('theorem' if public else 'private theorem')+
        f' {name} : treeAll {fn} {h} {lo}=true := {pf}')
    return name
def cover(out):
    write(out,'EightResidueFn',['import EightRough']+PRE+[
        'def windCoverFn (x : ℕ) : Bool := if x<88200 then coverEight x else true'])
    ims=[];names=[]
    for i in range(128):
        n=i*1024
        if n>=88200:continue
        mod=f'EightResidueBlock{i}';ims.append(mod)
        lines=['import EightResidueFn']+PRE[:]
        names.append(proof_tree(lines,'cert8cover','windCoverFn',n,10,6,True))
        write(out,mod,lines)
    lines=['import '+m for m in ims]+PRE[:]
    for i in range(len(names),128):
        n=i*1024;name=f'cert8empty_{i}';names.append(name)
        lines.append(f'private theorem {name} : treeAll windCoverFn 10 {n}=true := by decide +kernel')
    size=1024;depth=10
    while len(names)>1:
        vals=[]
        for i in range(0,len(names),2):
            n=i*size;name=f'cert8join_{n}_{depth+1}'
            lines.append(f'private theorem {name} : treeAll windCoverFn {depth+1} {n}=true := '
                         f'treeAll_join (h:={depth}) (start:={n}) {names[i]} {names[i+1]}')
            vals.append(name)
        depth+=1;size*=2;names=vals
    lines.append(f'theorem cover_eight_table : checkRange 88200 17 coverEight=true := checkRange_intro (by decide) {names[0]}')
    write(out,'EightResidues',lines)
if __name__=='__main__':
    out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True);cover(out)
