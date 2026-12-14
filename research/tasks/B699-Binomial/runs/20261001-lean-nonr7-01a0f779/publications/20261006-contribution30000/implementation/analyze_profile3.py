"""Bounded actual profile3 JSON/profile/resource aggregation."""
import hashlib,json,re
from pathlib import Path
from datetime import datetime,timezone
from extract import REPO

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-profile2/results37512900584'
I=Path('D:/ResearchArtifacts/b699-contribution-validation-20261006/37512900584')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 R.mkdir(exist_ok=True)
 request=json.loads((R.parent/'PROBE-REQUEST.json').read_text(encoding='utf-8'));rows=[]
 stages=json.loads((I/'STAGES.json').read_text(encoding='utf-8'))
 for probe in request['probes']:
  id=probe['id'];lp=I/f'probe-{id}.log';raw=lp.read_text(encoding='utf-8')
  life=json.loads((I/f'probe-{id}-CONTAINER-LIFECYCLE.json').read_text(encoding='utf-8'))
  binding=json.loads((I/f'probe-{id}-OBJECT-BINDING.json').read_text(encoding='utf-8'))
  assert life['sourceSha256']==probe['sha256']
  stage=next(x for x in stages if x['label']=='probe-'+id);assert stage['logSha256']==sha(lp)
  clean=re.sub(r'cumulative profiling times:\n(?:\t[^\n]*\n)+','',raw);decoder=json.JSONDecoder();errors=[];bad=[]
  for m in re.finditer(r'\{"caption":',clean):
   try:
    value,_=decoder.raw_decode(clean,m.start())
    if value.get('severity')=='error':errors.append({'line':value.get('pos',{}).get('line'),'data':value['data']})
   except json.JSONDecodeError as e:bad.append(str(e))
  profile={m.group(1):float(m.group(2))*(1000 if m.group(3)=='s' else 1) for m in re.finditer(r'^\t([^\n]+?)\s+(\d+(?:\.\d+)?)(ms|s)\s*$',raw,re.M)}
  def maximum(pattern):return max((int(x) for s in life['samples'] for x in re.findall(pattern,s.get('metrics',''))),default=0)
  state=life['finalContainerState'];state=state.get('State',state)
  rows.append({'id':id,'sourceSHA256':probe['sha256'],'sourceCommit':binding.get('sourceCommit'),'exitCode':life['exitCode'],'elapsedSeconds':life['elapsedSeconds'],'objects':binding.get('objects',{}),'errors':errors,'unparsedJSON':bad,'profilerExclusiveDisplayedMilliseconds':profile,'observedMemoryPeakBytes':maximum(r'B699_METRIC memory\.peak (\d+)'),'peakIsFinal':life['memoryPeakIsFinal'],'observedOOMKillEvents':maximum(r'B699_METRIC memory\.events oom_kill (\d+)'),'finalOOMKilled':state['OOMKilled'],'cleanupConfirmed':life['cleanupConfirmed'],'logPath':str(lp),'logSHA256':sha(lp)})
 output={'status':'actual bounded profile3 diagnosis, not completeS acceptance','timeUTC':datetime.now(timezone.utc).isoformat(),'requestSHA256':sha(R.parent/'PROBE-REQUEST.json'),'results':rows,'interpretation':['Above64 repaired context/proof interfaces compile with object; prefix rootTrue does not prove original conclusion.','Above256 only400k budget exhaustion/downstreammissingRoot, not final10M failure.','Exact all151 original height checker compiled; no goods/layers/fullS acceptance.','Decode/Goods shared Bool/Prop bridge error precedes actualkernelmemory at their deciding theorem; not DockerOOM or successfuldecoder/good completion.'],'nativeLeanExecuted':False,'proofAccepted':False}
 (R/'ACTUAL-DIAGNOSIS.json').write_text(json.dumps(output,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps([{'id':x['id'],'exit':x['exitCode'],'wall':round(x['elapsedSeconds'],3),'errors':len(x['errors']),'typeCheckingMs':x['profilerExclusiveDisplayedMilliseconds'].get('type checking'),'observedPeakBytes':x['observedMemoryPeakBytes'],'OOMKilled':x['finalOOMKilled'],'parseErrors':len(x['unparsedJSON'])} for x in rows]))

if __name__=='__main__':main()
