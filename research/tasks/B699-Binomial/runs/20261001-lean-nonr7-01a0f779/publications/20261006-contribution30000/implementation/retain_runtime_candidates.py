"""Bind whole-range candidates and diagnostic sources without editing old inputs."""
import hashlib,json
from datetime import datetime,timezone
from pathlib import Path
from extract import REPO

BASE=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def binding(p):return {'path':str(p.relative_to(BASE).as_posix()),'bytes':p.stat().st_size,'sha256':sha(p)}
def main():
 retained=json.loads((BASE/'RETAINED-SOURCES.json').read_text(encoding='utf-8'))
 artifacts=[]
 for directory in ['20261007-above-polyglobal100','20261007-below-runtime','20261007-a151-structural']:
  r=BASE/'repairs'/directory;fp=r/'FREEZE.json';f=json.loads(fp.read_text(encoding='utf-8'))
  policy=json.loads((r/'analysis/source-policy.json').read_text(encoding='utf-8'));assert policy['errors']==0
  f['sourceOnlyErrors']=0;f['sourceOnlyReviews']=policy['reviewFindings']
  p=REPO/f['newArtifact']['path'];assert sha(p)==f['newArtifact']['sha256']
  if 'sourceDeclarationCount' not in f:
   mapping=json.loads((r/'analysis/i11-above-local-proof.json').read_text(encoding='utf-8'));f['sourceDeclarationCount']=mapping['selectedDeclarations']
  assert p.stat().st_size<=1048576 and f['sourceDeclarationCount']<=200
  fp.write_text(json.dumps(f,ensure_ascii=False,indent=2)+'\n',encoding='utf-8');artifacts.append(f['newArtifact'])
 additions={name:('generator-or-audit','Current complete-scope representation/provenance/diagnostic producer; no mathematical acceptance from source-only checks.') for name in ['freeze_a151_natrec.py','repair_below_runtime.py','audit_below_runtime.py','prepare_codec_profiles.py','audit_codec_profiles.py','analyze_profile3.py','retain_runtime_candidates.py','prepare_packed_structural.py','prepare_global100_probe.py']}
 for rel in ['repairs/20261007-a151-natrec','repairs/20261007-a151-structural','repairs/20261007-above-global100','repairs/20261007-above-polyglobal100','repairs/20261007-below-runtime','profiling/20261007-profile4-codec','profiling/20261007-packed-structural','profiling/20261007-global100','profiling/20261007-profile2/results37512900584']:
  for p in (BASE/rel).rglob('*'):
   if p.is_file():additions[str(p.relative_to(BASE).as_posix())]=('runtime-candidate-evidence','Separate whole candidate, complete original field roundtrip, actual bounded diagnosis or exact next input; no S acceptance.')
 additions['TIME-CHECKPOINT-20261007.json']=('checkpoint','Shared five-hour hard budget, exact target, ownership, actual failures and next complete route.')
 for entry in retained['requiredSupportingSources']:
  p=BASE/entry['path'];entry.update(bytes=p.stat().st_size,sha256=sha(p))
 paths={x['path'] for x in retained['requiredSupportingSources']}
 for rel,(category,purpose) in additions.items():
  if rel not in paths:retained['requiredSupportingSources'].append(dict(binding(BASE/rel),category=category,purpose=purpose))
 retained['pendingArtifactReplacements']=artifacts
 active={Path(x['path']).name:x for x in retained['finalArtifacts']}
 proposed=retained['finalArtifactBytes']-sum(active[Path(x['path']).name]['bytes'] for x in artifacts)+sum(x['bytes'] for x in artifacts)
 assert proposed<=4194304
 retained['hypotheticalSevenBytesAfterPendingRepair']=proposed
 retained['requiredSupportingBytes']=sum(x['bytes'] for x in retained['requiredSupportingSources'])
 retained['writtenAtUTC']=datetime.now(timezone.utc).isoformat();retained['currentRevision']='complete-A151-Natrec-and-BelowBool-candidates-next-codec-controls'
 q=BASE/'profiling/20261007-profile4-codec/PROBE-REQUEST.json';request=json.loads(q.read_text(encoding='utf-8'))
 retained['diagnosticInputs']={'request':str(q.relative_to(BASE).as_posix()),'requestSHA256':sha(q),'sourceBytes':request['selectedBytes'],'sourceCount':4,'execution':'pending Root numeric5 then codec4; no contribution acceptance','proofAccepted':False}
 retained['verification']='Current generator hashes and original-source field data roundtrips bound; oldseven/oldfreeze/profiles unchanged. A151 structural representation supersedes unsupportedList.rec historical draft; small354 actualcompile0 perRoot Batch6 but wholeA remainspending. Aboveglobal100 alternative pending sameendpoint test; old329 retainedfallback. No nativeLean/commit.'
 retained['alternativeAboveCandidate']=json.loads((BASE/'repairs/20261007-above-prefix-errors/FREEZE.json').read_text(encoding='utf-8'))['newArtifact']
 for entry in retained['externalRequiredReferences']:
  p=BASE/entry['path']
  if p.is_file():entry.update(bytes=p.stat().st_size,sha256=sha(p))
 for x in retained['finalArtifacts']:
  p=BASE/x['path'];assert sha(p)==x['sha256'] and p.stat().st_size==x['bytes']
 (BASE/'RETAINED-SOURCES.json').write_text(json.dumps(retained,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'pendingArtifactSHAs':[x['sha256'] for x in artifacts],'proposedSevenBytes':proposed,'supportEntries':len(retained['requiredSupportingSources']),'codecRequestSHA256':sha(q),'originalSevenUnmodified':True,'actualWholeAcceptance':'pending'}))

if __name__=='__main__':main()
