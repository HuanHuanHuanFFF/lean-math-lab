"""Compile exactly the transitive local imports of the final theorem.
Run under the pinned Lake environment; the output directory is explicit.
"""
from concurrent.futures import FIRST_COMPLETED,ThreadPoolExecutor,wait
import os,re,subprocess,sys,time
from pathlib import Path
def main(out,jobs,top):
    src=out/'src';obj=out/'obj';logs=out/'logs'
    for q in (obj,logs):q.mkdir(parents=True,exist_ok=True)
    os.environ['LEAN_PATH']=str(obj)+':'+os.environ.get('LEAN_PATH','')
    deps={}
    def visit(m):
        if m in deps:return
        imports=[l[7:].strip() for l in (src/(m+'.lean')).read_text().splitlines() if l.startswith('import ')]
        deps[m]={x for x in imports if (src/(x+'.lean')).is_file()}
        for x in deps[m]:visit(x)
    visit(top)
    # Reuse an already built artifact only if neither its source nor any
    # imported local object is newer. Fresh directory means a true clean build.
    good={}
    def current(m):
        if m not in good:
            o=obj/(m+'.olean')
            good[m]=o.is_file() and o.stat().st_mtime >= (src/(m+'.lean')).stat().st_mtime and all(current(x) and o.stat().st_mtime>=(obj/(x+'.olean')).stat().st_mtime for x in deps[m])
        return good[m]
    done={m for m in deps if current(m)}
    def run(m):
        log=logs/(m+'.log')
        with log.open('w') as f:
            rc=subprocess.run(['lean','-j','1','-R',str(src),'-o',str(obj/(m+'.olean')),str(src/(m+'.lean'))],stdout=f,stderr=subprocess.STDOUT).returncode
        return m,rc,log
    def priority(m):
        if m.startswith('EightVerified'):return (0,int(m[13:]),m)
        if m in ('EightLookup','EightKeys','EightResidues') or m.startswith('EightLookupRow'):return (1,0,m)
        if m.startswith('EightMask') or m.startswith('EightPrimeBlock') or m.startswith('EightKeyBlock'):
            k=int(re.search(r'\d+',m).group())
            return (3,k,m)
        return (2,0,m)
    pool=ThreadPoolExecutor(jobs);active={};pending=set(deps)-done;failure=False
    print('using',jobs,'compiler processes; verified-current local objects:',len(done),'of',len(deps),flush=True)
    while pending or active:
        for m in sorted(pending,key=priority):
            if len(active)>=jobs or failure:break
            if deps[m]<=done:
                active[pool.submit(run,m)]=m;pending.remove(m)
        if not active:break
        completed,_=wait(active,return_when=FIRST_COMPLETED)
        for fut in completed:
            m,rc,log=fut.result();del active[fut]
            if rc:
                print('FAIL',m,rc,flush=True); print(log.read_text()[-2500:],flush=True);failure=True
            else:
                done.add(m);print('OK',m,len(done),len(deps),flush=True)
    pool.shutdown()
    if failure or pending:raise SystemExit(1)
    print((logs/(top+'.log')).read_text(),end='')
if __name__=='__main__':main(Path(sys.argv[1]).resolve(),int(sys.argv[2]),sys.argv[3] if len(sys.argv)>3 else 'WindmillReciprocalEight')
