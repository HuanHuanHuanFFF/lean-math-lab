"""One matched Above endpoint with100 generic steps named globally."""
import hashlib,json,re
from datetime import datetime,timezone
from pathlib import Path
from extract import REPO
import prepare_ci7_profiles as helper

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-global100'
A=BASE/'repairs/20261007-above-global100'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 (R/'probes').mkdir(parents=True,exist_ok=True);helper.DEST=R
 freeze=json.loads((A/'FREEZE.json').read_text(encoding='utf-8'));report=json.loads((A/'analysis/i11-above-local-proof.json').read_text(encoding='utf-8'))
 p=REPO/freeze['newArtifact']['path'];assert sha(p)==freeze['newArtifact']['sha256']
 text=p.read_text(encoding='utf-8');relative=freeze['newArtifact']['root'][len(report['ownNamespace'])+1:]
 endpoint='Math.B699.I11ThreeTwoGrowth.Shared.eSeedZ';local=next(x['localName'] for x in report['localSourceMap'] if x['original']==endpoint)
 start=text.index('theorem '+relative.split('.')[-1]+' {n j:ℕ}');proof=text.index(':= by\n',start)+len(':= by\n');head=text[start:proof];goal=head.index('\n    ∃ p:ℕ')
 end=re.search(r'^  (?:let|have) '+local+r'\b',text,re.M).start();copied=text[proof:end]
 info=helper.finish('AboveGlobal100Endpoint256',text[:start],head[:goal].rstrip()+' True := by\n'+copied+'  exact True.intro\n',p,{'relativeRoot':relative,'claim':'same semantic first-excluded eSeedZ endpoint as earlier256; True diagnostic endpoint, no fullS claim','globalPrefixSteps':100,'remainingLocalSteps':len(re.findall(r'^  (?:let|have) u\d+\b',copied,re.M)),'firstExcludedOriginal':endpoint,'mathematicalProofsPreserved':True,'globalPurpose':'named closed helper declarations reduce local context repetition and reset ordinary percommand inference budget; sourceDecl<=200'})
 request={'status':'one matched diagnosis input, not executed','timeUTC':datetime.now(timezone.utc).isoformat(),'officialProductionCommit':'6a786f997e18e8f095762a2830d191b7e25e505e','officialPolicyCommit':'be220ff2519ecfd61b28ba9e477321e4287ef6b4','fixedLeanCommit':'819816b2e0a3bf405af45ae5c7af2491d8f5bee6','sameRuntimeAndCachePinsRequired':True,'probes':[info],'executionOrder':[info['id']],'selectedBytes':info['bytes'],'sourceOnlyPolicy':'source-policy.json','nativeLeanExecuted':False,'proofAccepted':False,'fullSContractUnchanged':True,'contributionSourcesUnmodified':True,'budget':'sourceCLI400k/180s/j1, final10M/900sunchanged','producer':{'path':str(Path(__file__).resolve().relative_to(REPO).as_posix()),'sha256':sha(Path(__file__).resolve())}}
 (R/'PROBE-REQUEST.json').write_text(json.dumps(request,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'requestSHA256':sha(R/'PROBE-REQUEST.json'),'sourceSHA256':info['sha256'],'bytes':info['bytes'],'root':info['root'],'globalPrefix':100,'localRemaining':info['details']['remainingLocalSteps']}))

if __name__=='__main__':main()
