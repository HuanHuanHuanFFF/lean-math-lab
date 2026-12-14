"""Refresh supporting sources and new pending drafts without changing CI7 inputs."""
import hashlib, importlib.util, json, sys
from datetime import datetime, timezone
from pathlib import Path
from extract import REPO

BASE=Path(__file__).resolve().parent
R=BASE/'repairs/20261007-above-prefix-errors'
P=BASE/'profiling/20261007-profile2'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def binding(p):return {'path':str(p.relative_to(BASE).as_posix()),'bytes':p.stat().st_size,'sha256':sha(p)}
def main():
 freeze=json.loads((R/'FREEZE.json').read_text(encoding='utf-8'))
 source=REPO/freeze['newArtifact']['path'];text=source.read_text(encoding='utf-8')
 assert sha(source)==freeze['newArtifact']['sha256']
 policy=json.loads((R/'analysis/source-policy.json').read_text(encoding='utf-8'))
 data=json.loads((R/'analysis/data-roundtrip.json').read_text(encoding='utf-8'))
 assert policy['errors']==0 and data['numericArrayInitializerMultisetsEqual'] and data['allExplicitNumericLiteralMultisetsEqual']
 checker=REPO/'.tools/b699-contribution-platform-20261006/contribution/src/conjectures_contribution/lean.py'
 spec=importlib.util.spec_from_file_location('b699_above_official_source',checker)
 official=importlib.util.module_from_spec(spec);sys.modules[spec.name]=official;spec.loader.exec_module(official)
 declarations=official.declarations(text);assert len(declarations)<=200
 assert f"#check ({freeze['newArtifact']['root']} : {freeze['newArtifact']['literalExpectedType']})" in text
 freeze.update(sourceOnlyErrors=policy['errors'],sourceOnlyReviews=policy['reviewFindings'],sourceDeclarationCount=len(declarations),numericArraysUnchanged=81,numericLiteralMultisetUnchanged=18483)
 auditSource={'path':str((BASE/'audit_above_profile_repair.py').relative_to(REPO).as_posix()),'bytes':(BASE/'audit_above_profile_repair.py').stat().st_size,'sha256':sha(BASE/'audit_above_profile_repair.py')}
 freeze['producerSources']=[x for x in freeze['producerSources'] if x['path']!=auditSource['path']]+[auditSource]
 (R/'FREEZE.json').write_text(json.dumps(freeze,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 retained=json.loads((BASE/'RETAINED-SOURCES.json').read_text(encoding='utf-8'))
 for entry in retained['requiredSupportingSources']:
  p=BASE/entry['path'];entry.update(bytes=p.stat().st_size,sha256=sha(p))
 additions={
  'analyze_ci7_profiles.py':('audit','Parse actual fixed CI logs and aggregate sampled cgrouppeak/CPU/OOM; no source/proof mutation.'),
  'repair_above_profile_errors.py':('generator','Separate full Above producer repair for actual namespace/local-def-rw/rfl diagnostics.'),
  'audit_above_profile_repair.py':('audit','Compare81 mathematical coefficient arrays and18483 explicit numeric literals after old/new name mapping.'),
  'prepare_profile2.py':('generator','Freeze same semantic Above cutpoints and all151heights/one reali44decode/good checks.'),
  'audit_profile2.py':('audit','Bind unique400k/180s profiler/source/root/data diagnostic inputs, without wholeS acceptance.'),
  'retain_above_profile2.py':('generator','Refresh exact ordinary-source/hash selections and two pending replacements.')}
 for directory in [R,P,BASE/'profiling/20261007-ci7-timeouts/results37506010389']:
  for p in directory.rglob('*'):
   if p.is_file():additions[str(p.relative_to(BASE).as_posix())]=('diagnosis-repair-record','Actual bounded diagnosis evidence or separately frozen repair/probe; fullS/kernel/900s acceptance pending.')
 existing={x['path'] for x in retained['requiredSupportingSources']}
 for rel,(category,purpose) in additions.items():
  if rel not in existing:retained['requiredSupportingSources'].append(dict(binding(BASE/rel),category=category,purpose=purpose))
 retained['requiredSupportingBytes']=sum(x['bytes'] for x in retained['requiredSupportingSources'])
 retained['writtenAtUTC']=datetime.now(timezone.utc).isoformat()
 below=json.loads((BASE/'repairs/20261007-i11-below-options/FREEZE.json').read_text(encoding='utf-8'))['newArtifact']
 retained['pendingArtifactReplacements']=[freeze['newArtifact'],below]
 active={Path(x['path']).name:x for x in retained['finalArtifacts']}
 proposed=retained['finalArtifactBytes']-active['I11AboveFinalCandidate.lean']['bytes']-active['I11BelowFinalCandidate.lean']['bytes']+freeze['newArtifact']['bytes']+below['bytes']
 assert proposed<=4194304
 retained['hypotheticalSevenBytesAfterPendingRepair']=proposed
 retained['diagnosticInputs']={'request':'profiling/20261007-profile2/PROBE-REQUEST.json','requestSHA256':sha(P/'PROBE-REQUEST.json'),'sourceBytes':538282,'sourceCount':5,'execution':'pending actual Linux, after Root-owned range profiling round; no contribution acceptance','proofAccepted':False}
 retained['currentRevision']='above-explicit-profile-errors-repair-and-next5-diagnosis'
 retained['verification']='Active CI7 seven remain byte-unchanged; new Above329103 and Belowb67 are separate pending candidates; actual first5 results are diagnosis not fullS. No native Lean/commit or old artifact mutation.'
 for entry in retained['externalRequiredReferences']:
  p=BASE/entry['path']
  if p.is_file():entry.update(bytes=p.stat().st_size,sha256=sha(p))
 for entry in retained['finalArtifacts']:
  p=BASE/entry['path'];assert sha(p)==entry['sha256'] and p.stat().st_size==entry['bytes']
 (BASE/'RETAINED-SOURCES.json').write_text(json.dumps(retained,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'aboveSHA256':freeze['newArtifact']['sha256'],'aboveBytes':freeze['newArtifact']['bytes'],'aboveSourceDeclarations':len(declarations),'abovePolicyErrors':0,'abovePolicyReviews':policy['reviewFindings'],'nextRequestSHA256':sha(P/'PROBE-REQUEST.json'),'proposedSevenBytes':proposed,'supportEntries':len(retained['requiredSupportingSources']),'currentSevenUnmodified':True}))

if __name__=='__main__':main()
