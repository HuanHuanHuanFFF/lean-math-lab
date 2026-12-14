"""Analyze exact CI diagnostic logs and aggregate container samples safely."""
import hashlib, json, re
from datetime import datetime, timezone
from pathlib import Path

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-ci7-timeouts/results37506010389'
INTAKE=Path('D:/ResearchArtifacts/b699-contribution-validation-20261006/37506010389')
IDS=['A151Prelude','A151Height001','A151Height016','AbovePrefix064','AbovePrefix256']
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def source(p):return {'path':str(p),'bytes':p.stat().st_size,'sha256':sha(p)}
def main():
 stages=json.loads((INTAKE/'STAGES.json').read_text(encoding='utf-8'))
 request=json.loads((R.parent/'PROBE-REQUEST.json').read_text(encoding='utf-8'))
 expected={x['id']:x for x in request['probes']};results=[]
 for id in IDS:
  log=INTAKE/f'probe-{id}.log';raw=log.read_text(encoding='utf-8')
  lifePath=INTAKE/f'probe-{id}-CONTAINER-LIFECYCLE.json';life=json.loads(lifePath.read_text(encoding='utf-8'))
  objectPath=INTAKE/f'probe-{id}-OBJECT-BINDING.json';binding=json.loads(objectPath.read_text(encoding='utf-8'))
  assert life['sourceSha256']==expected[id]['sha256']
  entry=next(x for x in stages if x['label']=='probe-'+id)
  assert entry['logSha256']==sha(log)
  times={}
  for m in re.finditer(r'^\t([^\n]+?)\s+(\d+(?:\.\d+)?)(ms|s)\s*$',raw,re.M):
   times[m.group(1)]=float(m.group(2))*(1000 if m.group(3)=='s' else 1)
  # stderr cumulative tables can interleave within an stdout JSON record.
  # Keep raw bytes fixed; strip only exact profiling-table blocks for parsing.
  clean=re.sub(r'cumulative profiling times:\n(?:\t[^\n]*\n)+','',raw)
  messages=[];bad=[];decoder=json.JSONDecoder()
  for m in re.finditer(r'\{"caption":',clean):
   try:message,_=decoder.raw_decode(clean,m.start());messages.append(message)
   except json.JSONDecodeError as exc:bad.append({'offset':m.start(),'error':str(exc)})
  errors=[{'line':x.get('pos',{}).get('line'),'column':x.get('pos',{}).get('column'),'data':x.get('data','')} for x in messages if x.get('severity')=='error']
  peak=0;current=0;cpu=0;oom=0;oomkill=0;maxEvents=0
  for sample in life['samples']:
   metrics=sample.get('metrics','')
   def get(pattern):
    values=[int(x) for x in re.findall(pattern,metrics)];return max(values,default=0)
   peak=max(peak,get(r'B699_METRIC memory\.peak (\d+)'))
   current=max(current,get(r'B699_METRIC memory\.current (\d+)'))
   cpu=max(cpu,get(r'B699_METRIC cpu\.stat usage_usec (\d+)'))
   oom=max(oom,get(r'B699_METRIC memory\.events oom (\d+)'))
   oomkill=max(oomkill,get(r'B699_METRIC memory\.events oom_kill (\d+)'))
   maxEvents=max(maxEvents,get(r'B699_METRIC memory\.events max (\d+)'))
  final=life.get('finalContainerState') or {};final=final.get('State',final)
  results.append({'id':id,'sourceSHA256':life['sourceSha256'],'exitCode':life['exitCode'],'elapsedSeconds':life['elapsedSeconds'],'objects':binding.get('objects',{}),'jsonErrorCount':len(errors),'errors':errors,'jsonParseRepair':'removed cumulative profiling stderr tables only; raw log unchanged','unparsedJSONRecords':bad,'profilerExclusiveDisplayedMilliseconds':times,'sampling':{'samples':len(life['samples']),'memoryPeakObservedBytes':peak,'memoryPeakIsFinal':life['memoryPeakIsFinal'],'maxObservedCurrentBytes':current,'lastMaxCPUUsec':cpu,'oomEventsObserved':oom,'oomKillEventsObserved':oomkill,'memoryMaxEventsObserved':maxEvents,'finalStateOOMKilled':final.get('OOMKilled'),'finalStateExitCode':final.get('ExitCode'),'supervisorKilledStillRunningOwnedContainer':life['supervisorKilledStillRunningOwnedContainer'],'cleanupConfirmed':life['cleanupConfirmed']},'evidence':[source(log),source(lifePath),source(objectPath)]})
 alltimes={x['id']:x['profilerExclusiveDisplayedMilliseconds'] for x in results}
 def delta(id):
  return {k:round(alltimes[id].get(k,0)-v,4) for k,v in alltimes['A151Prelude'].items() if k in ['type checking','tactic execution','norm_num','interpretation','elaboration']}
 output={'status':'actual bounded profiler diagnosis; not full S proof acceptance','timeUTC':datetime.now(timezone.utc).isoformat(),'requestSHA256':sha(R.parent/'PROBE-REQUEST.json'),'run':37506010389,'actualSourceCommit':'a7b2 (Root supplied; exact object receipts bind full commit)','results':results,'a151DisplayedExclusiveMillisecondsDeltaAgainstPrelude':{'oneRow':delta('A151Height001'),'sixteenRows':delta('A151Height016')},'conclusions':['A151 same generic prelude and first1/16 height checks actually compiled with objects; no inference that all151 or goods coverage passed.','Above prefixes failed with explicit copied-source namespace/local-def rewrite/no-goal errors; these are separate from resource classification.','Prefix256400k heartbeat error is a diagnostic-budget exhaustion at its reported proof block; it does not establish a failure at the final10M budget.','Actual container OOM state and sampled events are recorded; source exit1 is never promoted to mathematical falsehood.'],'fullSContractUnchanged':True,'proofAccepted':False,'nativeLeanExecuted':False}
 (R/'ACTUAL-DIAGNOSIS.json').write_text(json.dumps(output,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps([{'id':x['id'],'exit':x['exitCode'],'elapsed':round(x['elapsedSeconds'],3),'errors':len(x['errors']),'parseErrors':len(x['unparsedJSONRecords']),'peakMiBObserved':round(x['sampling']['memoryPeakObservedBytes']/1048576,2),'oom':x['sampling']['finalStateOOMKilled'],'typeCheckMs':x['profilerExclusiveDisplayedMilliseconds'].get('type checking'),'tacticMs':x['profilerExclusiveDisplayedMilliseconds'].get('tactic execution')} for x in results],ensure_ascii=False))
 print(json.dumps({'a151DeltasMs':output['a151DisplayedExclusiveMillisecondsDeltaAgainstPrelude'],'aboveErrors':[{'id':x['id'],'errors':[dict(e,data=e['data'][:200]) for e in x['errors']]} for x in results if x['exitCode']!=0]},ensure_ascii=False))

if __name__=='__main__':main()
