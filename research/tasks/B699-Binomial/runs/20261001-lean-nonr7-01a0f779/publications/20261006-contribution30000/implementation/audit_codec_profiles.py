"""Hash/limits/namespace/data static check; no Lean or S acceptance."""
import hashlib, importlib.util, json, re, sys
from pathlib import Path
from extract import REPO

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-profile4-codec'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 request=json.loads((R/'PROBE-REQUEST.json').read_text(encoding='utf-8'))
 policy=json.loads((R/'source-policy.json').read_text(encoding='utf-8'));assert policy['errors']==0
 checker=REPO/'.tools/b699-contribution-platform-20261006/contribution/src/conjectures_contribution/lean.py'
 spec=importlib.util.spec_from_file_location('b699_codec_official_source',checker)
 official=importlib.util.module_from_spec(spec);sys.modules[spec.name]=official;spec.loader.exec_module(official)
 output=[]
 for entry in request['probes']:
  p=REPO/entry['path'];text=p.read_text(encoding='utf-8');assert sha(p)==entry['sha256']
  budget=entry['heartbeatLimit'];assert budget==entry['effectiveSourceHeartbeatLimit']
  assert re.findall(r'^\s*set_option maxHeartbeats ([^\n]+)$',text,re.M)==[str(budget)]
  assert entry['wallTimeoutSeconds']==180 and entry['threads']==1
  names=official.declarations(text);assert len(names)<=200
  assert all(name.startswith('Contribution.B699Profiling'+entry['id']+'.') for name in names)
  assert '#check '+entry['root'] in text and '#print axioms '+entry['root'] in text
  if entry['id']=='A151BoolBridgeCore':
   assert '(decide (g.lower ≤ g.upper ∧ p ≤ g.lower ∧ g.upper < p + i) && d103 p) = true' in text
  if entry['id']=='A151PackedExact354':
   assert text.count('List.rec (motive :=')==2
   assert not re.search(r'brecOn|WellFounded|String\.toList|\.toList',text)
  output.append({'id':entry['id'],'sha256':sha(p),'bytes':p.stat().st_size,'sourceDeclarations':len(names),'effectiveHeartbeats':budget,'wallSeconds':180,'actualLeanExecuted':False,'proofAccepted':False})
 result={'status':'static input/limit/namespace/data check only; execution pending','requestSHA256':sha(R/'PROBE-REQUEST.json'),'sources':output,'sourcePolicyErrors':0,'sourcePolicyReviews':policy['reviewFindings'],'everyFullDeliverySourceUnmodified':True,'fullSUnchanged':True,'nativeLeanExecuted':False,'proofAccepted':False}
 (R/'STATIC-PROBE-AUDIT.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'requestSHA256':sha(R/'PROBE-REQUEST.json'),'sourceDeclarations':[x['sourceDeclarations'] for x in output],'sourceBytes':sum(x['bytes'] for x in output),'policyErrors':0,'policyReviews':policy['reviewFindings'],'actualLean':'pending'}))

if __name__=='__main__':main()
