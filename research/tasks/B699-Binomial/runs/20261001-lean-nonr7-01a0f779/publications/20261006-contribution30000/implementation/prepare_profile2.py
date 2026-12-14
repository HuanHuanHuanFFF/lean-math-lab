"""Freeze the minimum second diagnosis round from exact repaired source bytes."""
import hashlib, json, re
from datetime import datetime, timezone
from pathlib import Path
from extract import REPO
import prepare_ci7_profiles as helper

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-profile2'
A=BASE/'repairs/20261006-ci6-a151/A151Packed.lean'
ABOVE=BASE/'repairs/20261007-above-prefix-errors/I11AboveFinalCandidate.lean'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def source(p):return {'path':str(p.relative_to(REPO).as_posix()),'bytes':p.stat().st_size,'sha256':sha(p)}
def above(count):
 old=json.loads((BASE/'profiling/20261007-ci7-timeouts/PROBE-REQUEST.json').read_text(encoding='utf-8'))
 endpoint=next(x['details']['firstExcludedOriginal'] for x in old['probes'] if x['id']==f'AbovePrefix{count:03}')
 report=json.loads((BASE/'repairs/20261007-above-prefix-errors/analysis/i11-above-local-proof.json').read_text(encoding='utf-8'))
 local=next(x['localName'] for x in report['localSourceMap'] if x['original']==endpoint)
 freeze=json.loads((BASE/'repairs/20261007-above-prefix-errors/FREEZE.json').read_text(encoding='utf-8'))
 assert sha(ABOVE)==freeze['newArtifact']['sha256']
 root=freeze['newArtifact']['root'];relative=root[len(report['ownNamespace'])+1:]
 text=ABOVE.read_text(encoding='utf-8');start=text.index('theorem '+relative.split('.')[-1]+' {n j:ℕ}')
 proof=text.index(':= by\n',start)+len(':= by\n')
 signature=text[start:proof];goal=signature.index('\n    ∃ p:ℕ')
 end=re.search(r'^  (?:have|let) '+local+r'\b',text,re.M).start()
 copied=text[proof:end]
 actualCount=len(re.findall(r'^  (?:have|let) u\d+\b',copied,re.M))
 body=signature[:goal].rstrip()+' True := by\n'+copied+'  exact True.intro\n'
 return helper.finish(f'AboveRepairPrefix{count:03}',text[:start],body,ABOVE,{'relativeRoot':relative,'claim':'same root domain and copied complete typed proof prefix, conclusion True for diagnosis only','correspondingOriginalLocalCutCount':count,'actualRepairedLocalStepCount':actualCount,'firstExcludedOriginal':endpoint,'firstExcludedLocal':local,'globalDefinitionsRetainedForRw':report['rewriteDefinitionsKeptGlobal'],'prefixSHA256':hashlib.sha256(copied.encode()).hexdigest(),'fullRepairedSourceSHA256':sha(ABOVE),'notFullI11Acceptance':True})

def row_expression(text,index):
 rows=[line.strip() for line in text.splitlines() if line.strip().startswith('⟨{ height:=')]
 assert len(rows)==151
 row=rows[index];start=row.index('{');depth=0;quoted=False;escape=False
 for i,c in enumerate(row[start:],start):
  if quoted:
   if escape:escape=False
   elif c=='\\':escape=True
   elif c=='"':quoted=False
   continue
  if c=='"':quoted=True
  elif c=='{':depth+=1
  elif c=='}':
   depth-=1
   if depth==0:return row[start:i+1]
 raise ValueError('unbalanced row literal')

def main():
 (R/'probes').mkdir(parents=True,exist_ok=True);helper.DEST=R
 assert sha(A)=='b24753cd36ceb3a69ddd35dbf09a855b39d3317728cb2e0df709f5845a73d841'
 text=A.read_text(encoding='utf-8')
 prelude=text[:text.index('theorem d58:\n')]
 height=helper.finish('A151Height151',prelude,'theorem profilingHeight151 : List.all d57 d61 = true := by\n  decide +kernel\n',A,{'relativeRoot':'N5.profilingHeight151','claim':'the unchanged original HeightValid checker on every one of the151 original height rows; no goods/layers/fullS acceptance','heightRowsChecked':151,'algorithm':'same d8/d61/Decidable, original n0 getter and every original numeric row','originalTargetTheoremNotClaimed':True})
 meta=json.loads((BASE/'repairs/20261006-ci6-a151/analysis/a151-compression.json').read_text(encoding='utf-8'))
 index=max(range(len(meta['rows'])),key=lambda i:meta['rows'][i]['goodsCount']);row=meta['rows'][index]
 assert row['i']==44 and row['goodsCount']==354 and row['layerCount']==209
 expr=row_expression(text,index)
 core=text[:text.index('def d12:List N5.d0:= [')]
 prefix=core+'def profilingRow : N5.d4 := '+expr+'\n'
 common={'originalRowIndex':index,'i':44,'goods':354,'layers':209,'originalRowExpressionBytes':len(expr.encode()),'originalRowExpressionSHA256':hashlib.sha256(expr.encode()).hexdigest(),'exactOriginalDataExpression':True,'checkedProofFromCarrierExcluded':True,'sameImportedPrelude':True,'noAll151GoodsOrCoverageConclusion':True}
 decode=helper.finish('A151DecodeMax354',prefix,'theorem profilingDecode : profilingRow.goods.length = 354 ∧ profilingRow.layers.length = 209 := by\n  decide +kernel\n',A,dict(common,relativeRoot='N5.N8.N7.profilingDecode',claim='exact original compressed i44 row decoded to354 goods and209 layers; no primality/coverage claim',algorithm='same d38/d39 structural Char-list decoders, same exact source strings and divisor numbers'))
 goods=helper.finish('A151GoodsMax354',prefix,'theorem profilingGoods : profilingRow.goods.all (N5.d50 profilingRow.height.i profilingRow.height.r profilingRow.height.s) = true := by\n  decide +kernel\n',A,dict(common,relativeRoot='N5.N8.N7.profilingGoods',claim='same fastGood predicate on the354 actual i44 goods only; no layers/common-prime/fullS conclusion',algorithm='unchangedd50/d103 trialPrimeCheck/largeDivisor branch and original numeric inputs'))
 probes=[above(64),above(256),height,decode,goods]
 request={'status':'second frozen bounded diagnosis inputs, not executed; no contribution acceptance','timeUTC':datetime.now(timezone.utc).isoformat(),'officialProductionCommit':'6a786f997e18e8f095762a2830d191b7e25e505e','officialPolicyCommit':'be220ff2519ecfd61b28ba9e477321e4287ef6b4','fixedLeanCommit':'819816b2e0a3bf405af45ae5c7af2491d8f5bee6','sameRuntimeAndCachePinsRequired':True,'probes':probes,'executionOrder':[x['id'] for x in probes],'selectedBytes':sum(x['bytes'] for x in probes),'effectiveDiagnosticBudget':{'wallSeconds':180,'sourceMaxHeartbeats':400000,'cliHeartbeats':400000,'scopedHeartbeatOverrides':[],'threads':1,'memory':'actual available cgroup cap, unchanged official guard and no more16GiB'},'actualPreviousResult':source(BASE/'profiling/20261007-ci7-timeouts/results37506010389/ACTUAL-DIAGNOSIS.json'),'profiler':{'options':['profiler true','profiler.threshold100'],'sourceBinding':source(BASE/'profiling/20261007-ci7-timeouts/PROFILE-OPTIONS-SOURCE.json'),'logContract':'same frozen runner, exact source/object/log/elapsed, stdout+stderr; sampled actual memorypeak/current/events/cpu, final OOM state and ownedUUIDcleanup'},'continuationRules':['Repair remaining explicit front-end errors before interpreting failed-prefix time as mathematical cost.','400k diagnostic heartbeat exhaustion is separately classified; it never implies final10M/900s failure.','Height151 succeeds: the exact finite full-height certificate is executable; this does not check37313goods or original unrestrictedn/j theorem.','Decode354 succeeds butGoods354 exhausts budget: isolate trialPrimeCheck/largeDivisor costs next, without extrapolating37k scale.','Decode354 stalls: inspect the exact pure String/Char decoder and construct smaller same-data prefixes; no oracle or hidden uncheckedinput.','Only future complete seven fixed-source literal/AX/runtime checks can accept the fullS contract.'],'scope':'unchangedS={1,2,11,29}union[35,30000], same actualPrime>=i divides full twochoose, everylegalNatn/i/j; fiveprobes only diagnostic','sourceOnlyPolicy':'source-policy.json','producer':source(Path(__file__).resolve()),'nativeLeanExecuted':False,'proofAccepted':False,'contributionArtifactInputsUnmodified':True}
 assert request['selectedBytes']<4194304
 (R/'PROBE-REQUEST.json').write_text(json.dumps(request,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'probes':len(probes),'bytes':request['selectedBytes'],'requestSHA256':sha(R/'PROBE-REQUEST.json'),'ids':request['executionOrder'],'rowIndex':index,'row44DataSHA256':hashlib.sha256(expr.encode()).hexdigest(),'proofAccepted':False}))

if __name__=='__main__':main()
