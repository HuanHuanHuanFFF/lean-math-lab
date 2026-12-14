"""Static phase2 input audit; no Lean or whole contribution acceptance."""
import hashlib, json, re
from pathlib import Path
import audit_ci7_profiles as common
from extract import REPO

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-profile2'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 common.R=R;common.main()
 request=json.loads((R/'PROBE-REQUEST.json').read_text(encoding='utf-8'))
 result=json.loads((R/'STATIC-PROBE-AUDIT.json').read_text(encoding='utf-8'))
 result['effectiveHeartbeats']=400000;result['wallTimeoutSeconds']=180
 result['scope']='two repaired named-prefix endpoints; complete151 heights only; same i44 row decode/354 goods only; complete S pending'
 result['originalProfileEndpointMapping']=[x['details'] for x in request['probes'] if x['id'].startswith('Above')]
 decode=next(x for x in request['probes'] if x['id']=='A151DecodeMax354')
 goods=next(x for x in request['probes'] if x['id']=='A151GoodsMax354')
 assert decode['details']['originalRowExpressionSHA256']==goods['details']['originalRowExpressionSHA256']
 result['i44ExactInputExpressionSHA256']=decode['details']['originalRowExpressionSHA256']
 result['i44RowsGoodsLayers']={'rows':1,'goods':354,'layers':209}
 result['firstRoundInputsUnmodified']=True
 (R/'STATIC-PROBE-AUDIT.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'requestSHA256':sha(R/'PROBE-REQUEST.json'),'count':5,'scope':'diagnosis only; full151 height/check one exacti44row; no completeS','sourceBytes':request['selectedBytes'],'sourcePolicyErrors':result['sourceOnlyErrors'],'sourcePolicyReviews':result['sourceOnlyReviews']}))

if __name__=='__main__':main()
