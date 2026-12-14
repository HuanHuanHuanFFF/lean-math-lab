"""Freeze minimum Bool-interface/codec controls before full re-encoding.
No Lean execution; every field equals the original i44 source record.
"""
import hashlib, json, re
from datetime import datetime, timezone
from pathlib import Path
from extract import REPO
from compress_a151 import ALPHABET
import prepare_ci7_profiles as helper
from prepare_profile2 import row_expression

BASE=Path(__file__).resolve().parent
R=BASE/'profiling/20261007-profile4-codec'
A=BASE/'repairs/20261006-ci6-a151/A151Packed.lean'
PACKED='''def decodePackedGoods (divisors : List Nat) (previous : Nat) (codes : List Nat) : List Good :=
  match codes with
  | [] => []
  | code :: rest =>
      let payload := code / 2
      let index := payload % 1369
      let width := (payload / 1369) % 1369
      let lo := previous + payload / 1874161
      let witness := if code % 2 = 0 then Witness.topPrime (lo - index)
        else Witness.largeDivisor (divisors[index]?.getD 0)
      ⟨lo, lo + width, witness⟩ :: decodePackedGoods divisors lo rest
termination_by structural codes

def decodePackedLayers (stop lower : Nat) (indices : List Nat) : List Layer :=
  match indices with
  | [] => []
  | index :: rest =>
      let upper := min (2 * lower) stop
      ⟨lower, upper, index⟩ :: decodePackedLayers stop upper rest
termination_by structural indices
'''
CHAR='''def digit37 (c : Char) : Nat :=
  let n := c.toNat
  if n ≤ 44 then n - 35 else if n = 46 then 10 else if n ≤ 64 then n - 37
    else if n = 91 then 28 else if n ≤ 96 then n - 64 else n - 90
def quadruple37 (a b c d : Char) : Nat :=
  37 * (37 * (37 * digit37 a + digit37 b) + digit37 c) + digit37 d
def double37 (a b : Char) : Nat := 37 * digit37 a + digit37 b
def decodeCharGoods (divisors : List Nat) : Nat → List Char → List Good
  | previous,k::a::b::c::d::e::f::g::h::rest =>
    let lo := previous + quadruple37 a b c d
    let witness := if k.toNat = 35 then Witness.topPrime (lo - double37 g h)
      else Witness.largeDivisor (divisors[double37 g h]?.getD 0)
    ⟨lo,lo + double37 e f,witness⟩ :: decodeCharGoods divisors lo rest
  | _,_ => []
def decodeCharLayers (stop : Nat) : Nat → List Char → List Layer
  | lower,a::b::cs =>
    let upper := min (2 * lower) stop
    ⟨lower,upper,double37 a b⟩ :: decodeCharLayers stop upper cs
  | _,_ => []
'''
TYPES='''inductive Witness where
  | topPrime (p : Nat)
  | largeDivisor (D : Nat)
  deriving DecidableEq
structure Good where
  lower : Nat
  upper : Nat
  witness : Witness
  deriving DecidableEq
structure Layer where
  lower : Nat
  upper : Nat
  M : Nat
  deriving DecidableEq
'''

def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def source(p):return {'path':str(p.relative_to(REPO).as_posix()),'bytes':p.stat().st_size,'sha256':sha(p)}
def number(chars):
 v=0
 for c in chars:v=37*v+ALPHABET.index(c)
 return v
def decode_original(expr):
 strings=re.findall(r'"([^"\\]*)"',expr);assert len(strings)==2
 divisors=[int(x) for x in re.search(r'goods:= N5.d38 \[([^\]]*)\] 0',expr).group(1).split(',') if x]
 goods=[];codes=[];previous=0
 for start in range(0,len(strings[0]),9):
  s=strings[0][start:start+9];assert len(s)==9
  delta,width,index=number(s[1:5]),number(s[5:7]),number(s[7:9])
  tag=0 if s[0]=='#' else 1;lo=previous+delta;hi=lo+width
  val=lo-index if tag==0 else divisors[index]
  kind='topPrime' if tag==0 else 'largeDivisor';goods.append((lo,hi,kind,val))
  code=2*((delta*1369+width)*1369+index)+tag;codes.append(code)
  payload=code//2
  assert (previous+payload//1874161,previous+payload//1874161+(payload//1369)%1369,code%2,payload%1369)==(lo,hi,tag,index)
  previous=lo
 indices=[number(strings[1][k:k+2]) for k in range(0,len(strings[1]),2)]
 power=int(re.search(r'n0Power10:= (\d+)',expr).group(1));stop=10**power;lower=44*43;layers=[]
 for index in indices:
  upper=min(2*lower,stop);layers.append((lower,upper,index));lower=upper
 assert len(goods)==354 and len(layers)==209
 return strings,divisors,goods,codes,indices,layers,stop
def goods_literal(records):return '['+','.join(f'⟨{lo},{hi},.{kind} {v}⟩' for lo,hi,kind,v in records)+']'
def layers_literal(records):return '['+','.join(f'⟨{lo},{hi},{m}⟩' for lo,hi,m in records)+']'

def minimal(stem,decoder,body,details):
 own='Contribution.B699Profiling'+stem
 text='import Init\n\nnamespace '+own+'\nset_option autoImplicit false\nset_option Elab.async false\nset_option maxRecDepth 100000\nset_option maxHeartbeats 400000\nset_option profiler true\nset_option profiler.threshold 100\n'+TYPES+decoder+body+'\nend '+own+'\n\n#check '+own+'.codecExact\n#print axioms '+own+'.codecExact\n'
 p=R/'probes'/f'{stem}.lean';p.write_text(text,encoding='utf-8',newline='\n')
 return dict(source(p),id=stem,root=own+'.codecExact',originalSource=source(A),wallTimeoutSeconds=180,heartbeatLimit=400000,effectiveSourceHeartbeatLimit=400000,threads=1,memoryPolicy='same available cgroup budget and official guard; no more16GiB',purpose='decoder representation diagnosis only; no S coverage/primality claim',details=details)
def main():
 (R/'probes').mkdir(parents=True,exist_ok=True);helper.DEST=R
 assert sha(A)=='b24753cd36ceb3a69ddd35dbf09a855b39d3317728cb2e0df709f5845a73d841'
 text=A.read_text(encoding='utf-8')
 old='have hc:decide (g.lower ≤ g.upper ∧ p ≤ g.lower ∧ g.upper < p + i) && d103 p = true:= by'
 fixed='have hc:(decide (g.lower ≤ g.upper ∧ p ≤ g.lower ∧ g.upper < p + i) && d103 p) = true:= by'
 assert text.count(old)==1
 repaired=text.replace(old,fixed,1)
 cut=repaired.index('def d48 (row:d4):Bool')
 prefix=repaired[:cut]
 spec=helper.finish('A151BoolBridgeCore',prefix,'theorem profilingBoolBridgeCore : True := by\n  exact True.intro\n',A,{'relativeRoot':'N5.profilingBoolBridgeCore','claim':'same generic core including all151 heights and corrected fastGood spec; True root for compilation diagnosis only','exactMathematicalExpressionChange':'parentheses around complete Bool.and expression before =true, same intended soundness theorem','notDecoderOrGoodsCheck':True})
 expr=row_expression(text,10);strings,divisors,goods,codes,indices,layers,stop=decode_original(expr)
 base={'claim':'exact original decoded data equality only; no primality/coverage/fullS claim','i':44,'sourceExpressionSHA256':hashlib.sha256(expr.encode()).hexdigest(),'heightGenericPreludeExcluded':True,'originalDataRoundtrip':'every lo/hi/witness kind/value and layer lo/hi/M equal to original source values','explicitListRec':False}
 divlist='['+','.join(map(str,divisors))+']'
 tinybody=f'def sourceGoods : List Good := {goods_literal(goods[:1])}\ndef sourceLayers : List Layer := {layers_literal(layers[:1])}\ntheorem codecExact : decodeCharGoods {divlist} 0 "{strings[0][:9]}".toList = sourceGoods ∧ decodeCharLayers {stop} 1892 "{strings[1][:2]}".toList = sourceLayers := by\n  decide +kernel\n'
 tiny=minimal('A151CharControl001',CHAR,tinybody,dict(base,goods=1,layers=1,encoding='old exact Char9/Char2 patterns'))
 packedbody=f'def sourceGoods : List Good := {goods_literal(goods)}\ndef sourceLayers : List Layer := {layers_literal(layers)}\ndef packedGoods : List Nat := ['+','.join(map(str,codes))+']\ndef packedLayers : List Nat := ['+','.join(map(str,indices))+f']\ntheorem codecExact : decodePackedGoods {divlist} 0 packedGoods = sourceGoods ∧ decodePackedLayers {stop} 1892 packedLayers = sourceLayers := by\n  decide +kernel\n'
 packed=minimal('A151PackedExact354',PACKED,packedbody,dict(base,goods=354,layers=209,explicitListRec=True,encoding='oneNatpergood(delta,width,index,tag), oneNatperlayerM; direct List.rec, no Char/WF/brecOn'))
 oldprobe=BASE/'profiling/20261007-profile2/probes/AboveRepairPrefix256.lean'
 above=oldprobe.read_text(encoding='utf-8');assert above.count('set_option maxHeartbeats 400000\n')==1
 above=above.replace('set_option maxHeartbeats 400000\n','set_option maxHeartbeats 1000000\n',1).replace('Contribution.B699ProfilingAboveRepairPrefix256','Contribution.B699ProfilingAboveRepairPrefix256HB1M')
 p=R/'probes/AboveRepairPrefix256HB1M.lean';p.write_text(above,encoding='utf-8',newline='\n')
 prior=json.loads((BASE/'profiling/20261007-profile2/PROBE-REQUEST.json').read_text(encoding='utf-8'))
 aboveinfo=dict(next(x for x in prior['probes'] if x['id']=='AboveRepairPrefix256'))
 aboveinfo.update(source(p));aboveinfo.update(id='AboveRepairPrefix256HB1M',root=aboveinfo['root'].replace('AboveRepairPrefix256','AboveRepairPrefix256HB1M'),heartbeatLimit=1000000,effectiveSourceHeartbeatLimit=1000000)
 aboveinfo['diagnosticSubstitutions']=['unique Contribution namespace','same profiler true/threshold100','same exact semantic prefix; source+CLI1000000 instead of prior400000, no scoped override']
 aboveinfo['details']=dict(aboveinfo['details'],diagnosticHeartbeatChange='same exact named proof prefix; source+CLI1000000, wall180s, final10M/900s unchanged')
 probes=[spec,tiny,packed,aboveinfo]
 request={'status':'frozen fourth diagnostic controls, not executed; no S acceptance','timeUTC':datetime.now(timezone.utc).isoformat(),'officialProductionCommit':'6a786f997e18e8f095762a2830d191b7e25e505e','officialPolicyCommit':'be220ff2519ecfd61b28ba9e477321e4287ef6b4','fixedLeanCommit':'819816b2e0a3bf405af45ae5c7af2491d8f5bee6','sameRuntimeAndCachePinsRequired':True,'probes':probes,'executionOrder':[x['id'] for x in probes],'selectedBytes':sum(x['bytes'] for x in probes),'sourceOnlyPolicy':'source-policy.json','nativeLeanExecuted':False,'proofAccepted':False,'fullSContractUnchanged':True,'contributionSourcesUnmodified':True,'reason':'Actual profile3 diagnosed Bool/Prop precedence at1691/1695; managedkernelmemory duringdecode equality at1726 and400k Above command exhaustion. Explicit List.rec numeric input strategy is untested until these controls run.','budget':'serial180s/j1, perprobe source+CLI400k except sameAbove prefix1M explicitly authorized, no final10M/900s increase','continuationRules':['Compile corrected BoolBridgeCore before considering wholeA151 source ready.','CharControl1 equality establishes only one old-code record control.','Packed354 equality checks every reali44 field against direct original data; no genericheight prerequisite or primality check is included.','If Packed354 passes, regenerate all151 numeric records with exact roundtrip and test same-row actualgood check before wholeleaf.','Above1M prefix is still diagnosis only; final10M/900s fullAbove remains unaccepted.'],'producer':source(Path(__file__).resolve())}
 (R/'PROBE-REQUEST.json').write_text(json.dumps(request,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 roundtrip={'status':'Python representation comparison, not Lean/math acceptance','originalRowExpressionSHA256':hashlib.sha256(expr.encode()).hexdigest(),'originalDataRows':1,'goods':354,'layers':209,'numericEncodingDecodeAllFieldsEqual':True,'directExpectedGoodsDataSHA256':hashlib.sha256(goods_literal(goods).encode()).hexdigest(),'directExpectedLayersDataSHA256':hashlib.sha256(layers_literal(layers).encode()).hexdigest(),'packedGoodsCodesSHA256':hashlib.sha256(','.join(map(str,codes)).encode()).hexdigest(),'primitiveRecursorsUsed':'explicitList.rec; no String.toList/multiChar matching in packed candidate','probeSHA256':packed['sha256'],'completeSClaim':False}
 (R/'NUMERIC-ROUNDTRIP.json').write_text(json.dumps(roundtrip,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
 print(json.dumps({'requestSHA256':sha(R/'PROBE-REQUEST.json'),'bytes':request['selectedBytes'],'ids':request['executionOrder'],'packedProbeBytes':packed['bytes'],'allExactFieldsEqual':True,'actualLean':'pending'}))

if __name__=='__main__':main()
