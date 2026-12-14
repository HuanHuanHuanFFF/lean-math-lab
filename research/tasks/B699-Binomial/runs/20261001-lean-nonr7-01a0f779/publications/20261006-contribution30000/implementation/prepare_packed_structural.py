"""One exact same-data codec probe using supported ordinary structural recursion."""
import hashlib,json,re
from pathlib import Path
from datetime import datetime,timezone
from extract import REPO
from prepare_codec_profiles import PACKED

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-packed-structural'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 (R/'probes').mkdir(parents=True,exist_ok=True)
 oldR=BASE/'profiling/20261007-profile4-codec'
 previous=json.loads((oldR/'PROBE-REQUEST.json').read_text(encoding='utf-8'))
 entry=next(x for x in previous['probes'] if x['id']=='A151PackedExact354')
 old=REPO/entry['path'];assert sha(old)==entry['sha256']
 text=old.read_text(encoding='utf-8');start=text.index('def decodePackedGoods ');end=text.index('def sourceGoods ')
 replaced=text[:start]+PACKED+text[end:]
 replaced=replaced.replace('Contribution.B699ProfilingA151PackedExact354','Contribution.B699ProfilingA151PackedStructural354')
 p=R/'probes/A151PackedStructural354.lean';p.write_text(replaced,encoding='utf-8',newline='\n')
 assert re.findall(r'^\s*set_option maxHeartbeats ([^\n]+)$',replaced,re.M)==['400000']
 assert replaced.count('termination_by structural')==2 and 'List.rec (motive :=' not in replaced
 new=dict(entry);new.update(id='A151PackedStructural354',path=str(p.relative_to(REPO).as_posix()),bytes=p.stat().st_size,sha256=sha(p),root=entry['root'].replace('A151PackedExact354','A151PackedStructural354'))
 new['details']=dict(entry['details'],explicitListRec=False,ordinaryStructuralRecursion=True,encoding='same oneNat pergood/layer, ordinary one-cons match and explicitstructural codes/indices',previousUnsupportedCodegenSHA256=entry['sha256'],sameAllInputAndExpectedDataBytes=True)
 request={'status':'one fixed supported-codegen diagnostic input, not executed','timeUTC':datetime.now(timezone.utc).isoformat(),'officialProductionCommit':previous['officialProductionCommit'],'officialPolicyCommit':previous['officialPolicyCommit'],'fixedLeanCommit':previous['fixedLeanCommit'],'sameRuntimeAndCachePinsRequired':True,'probes':[new],'executionOrder':[new['id']],'selectedBytes':new['bytes'],'sourceOnlyPolicy':'source-policy.json','nativeLeanExecuted':False,'proofAccepted':False,'fullSContractUnchanged':True,'contributionSourcesUnmodified':True,'reason':'actual compiler says explicitList.rec codegen unsupported; ordinary structural match preserves exact numeric encoding/expectedfields and both400k/180s limits','producer':{'path':str(Path(__file__).resolve().relative_to(REPO).as_posix()),'sha256':sha(Path(__file__).resolve())}}
 (R/'PROBE-REQUEST.json').write_text(json.dumps(request,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 receipt={'oldProbeSHA256':entry['sha256'],'newProbeSHA256':sha(p),'sameInputAndExpectedLiteralSuffixSHA256':hashlib.sha256(text[end:].replace('A151PackedExact354','A151PackedStructural354').encode()).hexdigest(),'onlyDecoderBodiesAndDiagnosticNamespaceChanged':True,'goods':354,'layers':209,'allExactOriginalFieldDataPreserved':True,'ordinaryStructuralRecursion':True,'sourceHeartbeatLimit':400000,'CLIHeartbeatLimit':400000,'wallSeconds':180,'actualLean':'pending'}
 (R/'SOURCE-REPAIR.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'requestSHA256':sha(R/'PROBE-REQUEST.json'),'sourceSHA256':sha(p),'bytes':p.stat().st_size,'root':new['root'],'sameAllData':True}))

if __name__=='__main__':main()
