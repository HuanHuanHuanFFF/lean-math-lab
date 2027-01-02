import PascalMidTrace
import Mathlib.Tactic.IntervalCases
set_option autoImplicit false
namespace Windmill.PascalTraceCubes
open Windmill.PascalMidTrace Windmill.ThirdDepth

/-- Least-significant trit first. A symbol is the sum of two trits BEFORE carrying. -/
def sig : ℕ → ℕ → ℕ → List ℕ
| 0,_,_ => []
| l+1,x,y => (x%3+y%3) :: sig l (x/3) (y/3)

def val : List ℕ → ℕ
| [] => 0
| d::s => d+3*val s

def width (d:ℕ) := if d≤4 then 1+min d (4-d) else 0

def vol (s : List ℕ) := (s.map width).prod

private theorem rem_sum {m n j:ℕ} (hm:0<m) (hj:j≤n) :
    j%m+(n-j)%m = n%m + (if n%m<j%m then m else 0) := by
  have eq : (j%m+(n-j)%m)%m=n%m := by rw [←Nat.add_mod,Nat.add_sub_of_le hj]
  have a:=Nat.mod_lt j hm
  have b:=Nat.mod_lt (n-j) hm
  by_cases h:j%m+(n-j)%m<m
  · rw [Nat.mod_eq_of_lt h] at eq
    split <;> omega
  · rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)] at eq
    split <;> omega

theorem same_iff_digitSums {n j k:ℕ} (hj:j≤n) (hk:k≤n) :
 same n j k ↔ ∀ e,trit j e+trit (n-j) e=trit k e+trit (n-k) e := by
  have prefEquiv (e:ℕ) : (borrow 3 n j e ↔ borrow 3 n k e) ↔
      j%(3^e)+(n-j)%(3^e)=k%(3^e)+(n-k)%(3^e) := by
    have pos:0<3^e:=by positivity
    rw [rem_sum pos hj,rem_sum pos hk]
    simp only [borrow]
    by_cases a:n%3^e<j%3^e <;> by_cases b:n%3^e<k%3^e <;> simp [a,b]
  constructor
  · intro h e
    have lo:=(prefEquiv e).mp (h e)
    have hi:=(prefEquiv (e+1)).mp (h (e+1))
    simp only [pow_succ,Nat.mod_mul] at hi
    apply Nat.eq_of_mul_eq_mul_left (show 0<3^e by positivity)
    unfold trit
    nlinarith
  · intro h e
    apply (prefEquiv e).mpr
    induction e with
    | zero => simp only [pow_zero,Nat.mod_one]
    | succ e ih =>
      have hh:=h e
      simp only [pow_succ,Nat.mod_mul]
      unfold trit at hh
      have u:=congrArg (fun t:ℕ=>3^e*t) hh
      simp only [Nat.mul_add] at u
      omega

private theorem trit_shift (j e:ℕ) : trit (j/3) e=trit j (e+1) := by
  unfold trit
  rw [Nat.div_div_eq_div_mul,pow_succ',Nat.mul_comm 3 (3^e)]

theorem sig_eq_iff (l x y x' y':ℕ) :
 sig l x y = sig l x' y' ↔ ∀e<l,trit x e+trit y e = trit x' e+trit y' e := by
  induction l generalizing x y x' y' with
  | zero => simp [sig]
  | succ l ih =>
    simp only [sig,List.cons.injEq,ih]
    constructor
    · rintro ⟨lo,hi⟩ (_|e) he
      · simpa [trit] using lo
      · simpa only [trit_shift] using hi e (by omega)
    · intro h
      refine ⟨by simpa [trit] using h 0 (by omega),?_⟩
      intro e he
      simpa only [trit_shift] using h (e+1) (by omega)

theorem same_iff_sig {n j k l:ℕ} (hn:n<3^l) (hj:j≤n) (hk:k≤n) :
 same n j k ↔ sig l j (n-j) = sig l k (n-k) := by
 rw [same_iff_digitSums hj hk,sig_eq_iff]
 constructor
 · exact fun h e _=>h e
 · intro h e
   by_cases he:e<l
   · exact h e he
   · have p:=Nat.pow_le_pow_right (by decide : 0<3) (show l≤e by omega)
     have sm (a:ℕ) (ha:a≤n) : trit a e=0 := by
       simp [trit,Nat.div_eq_of_lt (show a<3^e by omega)]
     simp [sm j hj,sm k hk,sm (n-j) (Nat.sub_le _ _),sm (n-k) (Nat.sub_le _ _)]

def digitPairs (d:ℕ) : Finset (ℕ×ℕ) := ((Finset.range 3) ×ˢ (Finset.range 3)).filter
  (fun a => a.1+a.2=d)

private theorem digitPairs_spec {x y d:ℕ} : (x,y)∈digitPairs d ↔ x<3 ∧ y<3 ∧ x+y=d := by
  simp [digitPairs,and_assoc]

theorem digitPairs_card (d:ℕ) : (digitPairs d).card=width d := by
  by_cases h:d≤4
  · interval_cases d <;> decide
  · have emp : digitPairs d=∅ := by
      apply Finset.eq_empty_iff_forall_notMem.mpr
      rintro ⟨x,y⟩ mem
      have := digitPairs_spec.mp mem
      omega
    simp [emp,width,h]

def pack (t:(ℕ×ℕ)×(ℕ×ℕ)) : ℕ×ℕ := (t.1.1+3*t.2.1,t.1.2+3*t.2.2)

def pairs : List ℕ → Finset (ℕ×ℕ)
| [] => {(0,0)}
| d::s => ((digitPairs d) ×ˢ (pairs s)).image pack

theorem pairs_spec (s:List ℕ) (x y:ℕ) :
 (x,y)∈pairs s ↔ x<3^s.length ∧ y<3^s.length ∧ sig s.length x y=s := by
 induction s generalizing x y with
 | nil => simp [pairs,sig]
 | cons d s ih =>
   simp only [pairs,Finset.mem_image,Finset.mem_product,List.length_cons,pow_succ',sig,List.cons.injEq]
   constructor
   · rintro ⟨⟨⟨u,v⟩,⟨i,j⟩⟩,⟨lo,hi⟩,eq⟩
     obtain ⟨hu,hv,hs⟩:=digitPairs_spec.mp lo
     obtain ⟨hi,hj,hh⟩:=(ih i j).mp hi
     have xy:=Prod.ext_iff.mp eq
     simp only [pack] at xy
     obtain ⟨rfl,rfl⟩:=xy
     have one : (u+3*i)%3=u := by omega
     have two : (v+3*j)%3=v := by omega
     have uv : (u+3*i)/3=i := by omega
     have vw : (v+3*j)/3=j := by omega
     exact ⟨by omega,by omega,by simpa [one,two] using hs,by simpa [uv,vw] using hh⟩
   · rintro ⟨hx,hy,hs,ht⟩
     refine ⟨((x%3,y%3),(x/3,y/3)),⟨digitPairs_spec.mpr ⟨Nat.mod_lt _ (by decide),Nat.mod_lt _ (by decide),hs⟩,
          (ih _ _).mpr ⟨by omega,by omega,ht⟩⟩,?_⟩
     apply Prod.ext <;> simp only [pack] <;> omega

theorem pairs_sum {s:List ℕ} {x y:ℕ} (mem:(x,y)∈pairs s) : x+y=val s := by
 induction s generalizing x y with
 | nil =>
   simp only [pairs,Finset.mem_singleton,Prod.mk.injEq] at mem
   simp [mem,val]
 | cons d s ih =>
   obtain ⟨⟨⟨u,v⟩,⟨i,j⟩⟩,mem,eq⟩:=Finset.mem_image.mp mem
   obtain ⟨lo,hi⟩:=Finset.mem_product.mp mem
   have dd:=digitPairs_spec.mp lo
   have hh:=ih hi
   have xy:=Prod.ext_iff.mp eq
   simp only [pack] at xy
   simp only [val]
   omega

theorem pairs_card (s:List ℕ) : (pairs s).card=vol s := by
 induction s with
 | nil => simp [pairs,vol]
 | cons d s ih =>
   have inj : Set.InjOn pack (↑((digitPairs d) ×ˢ (pairs s))) := by
     rintro ⟨⟨a,b⟩,⟨i,j⟩⟩ h ⟨⟨a',b'⟩,⟨i',j'⟩⟩ h' eq
     have x:=digitPairs_spec.mp (Finset.mem_product.mp h).1
     have y:=digitPairs_spec.mp (Finset.mem_product.mp h').1
     have eq':=Prod.ext_iff.mp eq
     simp only [pack] at eq'
     simp only [Prod.mk.injEq]
     omega
   simp only [pairs,Finset.card_image_of_injOn inj,Finset.card_product,digitPairs_card,ih,vol,List.map_cons,List.prod_cons]

@[simp] theorem sig_length (l x y:ℕ) : (sig l x y).length=l := by
 induction l generalizing x y with
 | zero => rfl
 | succ l ih => simp [sig,ih]

noncomputable def fiber (n j:ℕ) : Finset ℕ := by
 classical
 exact (Finset.range (n+1)).filter fun k=>same n k j

/-- Cardinality of the ACTUAL, untruncated borrow-trace class in the full row. -/
theorem fiber_card {n j l:ℕ} (hn:n<3^l) (hj:j≤n) :
 (fiber n j).card = vol (sig l j (n-j)) := by
 classical
 let s:=sig l j (n-j)
 have sl : s.length=l := sig_length _ _ _
 have init : (j,n-j)∈pairs s := (pairs_spec s ..).mpr (by rw [sl]; exact ⟨by omega,by omega,rfl⟩)
 have value : val s=n := by have h:=pairs_sum init;omega
 have eq : fiber n j=(pairs s).image Prod.fst := by
   ext k
   simp only [fiber,Finset.mem_filter,Finset.mem_range,Finset.mem_image]
   constructor
   · rintro ⟨le,eq⟩
     have hk : k≤n:=by omega
     refine ⟨(k,n-k),(pairs_spec s ..).mpr ?_,rfl⟩
     rw [sl]
     exact ⟨by omega,by omega,(same_iff_sig hn hk hj).mp eq⟩
   · rintro ⟨⟨u,v⟩,mem,eq⟩
     change u=k at eq
     subst u
     have sum:=pairs_sum mem
     have h:= (pairs_spec s ..).mp mem
     have hk : k≤n := by omega
     have hv : v=n-k := by omega
     refine ⟨by omega,(same_iff_sig hn hk hj).mpr ?_⟩
     simpa only [sl,hv] using h.2.2
 rw [eq,Finset.card_image_of_injOn, pairs_card]
 rintro ⟨a,b⟩ ha ⟨c,d⟩ hc eq
 have h:=pairs_sum ha
 have h':=pairs_sum hc
 change a=c at eq
 simp only [Prod.mk.injEq]
 omega

def splitSites : List ℕ → ℕ
| [] => 0
| d::s => d%2+splitSites s

def centerSites : List ℕ → ℕ
| [] => 0
| d::s => (if d=2 then 1 else 0)+centerSites s

theorem sig_small (l x y:ℕ) : ∀d∈sig l x y,d≤4 := by
 induction l generalizing x y with
 | zero => simp [sig]
 | succ l ih =>
   intro d mem
   simp only [sig,List.mem_cons] at mem
   rcases mem with rfl|h
   · omega
   · exact ih _ _ _ h

theorem multiplicities (s:List ℕ) (valid:∀d∈s,d≤4) :
 vol s=2^splitSites s*3^centerSites s ∧ val s%2=splitSites s%2 ∧
 (splitSites s=0 → val s%4=2*(centerSites s%2)) := by
 induction s with
 | nil => simp [vol,val,splitSites,centerSites]
 | cons d s ih =>
   have le:=valid d (by simp)
   obtain ⟨v,p,q⟩:=ih (fun e h=>valid e (by simp [h]))
   have recur : vol (d::s)=width d*vol s:=rfl
   interval_cases d <;> simp only [recur,v,val,splitSites,centerSites] <;>
     norm_num [width,pow_succ',Nat.pow_add,Nat.mul_assoc] <;> (repeat' first | constructor | intro) <;> first | omega | ring

/-- Each even-row fiber has size 4^a*3^b. In rows divisible by four,
if its size is odd its exponent b is itself even. -/
theorem spectrum {n j l:ℕ} (hn:n<3^l) (hj:j≤n) (h4:n%4=0) :
 ∃a b:ℕ,(fiber n j).card=4^a*3^b ∧ (a=0 → b%2=0) := by
 let s:=sig l j (n-j)
 have sl : s.length=l := sig_length _ _ _
 have init : (j,n-j)∈pairs s := (pairs_spec s ..).mpr (by rw [sl]; exact ⟨by omega,by omega,rfl⟩)
 have value : val s=n := by have h:=pairs_sum init;omega
 obtain ⟨v,p,q⟩:=multiplicities s (sig_small l j (n-j))
 have ev:splitSites s%2=0:=by omega
 have a: splitSites s=2*(splitSites s/2):=by omega
 have four : (4:ℕ)=(2:ℕ)^2:=by decide
 refine ⟨splitSites s/2,centerSites s,?_,?_⟩
 · rw [fiber_card hn hj,show vol (sig l j (n-j))=vol s from rfl,v,four,←pow_mul,←a]
 · intro z
   have t:=q (by omega)
   omega

theorem actual_spectrum {n j:ℕ} (hj:j≤n) (h4:n%4=0) :
 ∃a b:ℕ,(fiber n j).card=4^a*3^b ∧ (a=0 → b%2=0) :=
 spectrum (Nat.lt_pow_self (by decide : 1<3)) hj h4

theorem gap_after_singleton {n j:ℕ} (hj:j≤n) (h4:n%4=0) :
 (fiber n j).card=1 ∨ 4≤(fiber n j).card := by
 obtain ⟨a,b,h,odd⟩:=actual_spectrum hj h4
 rw [h]
 by_cases az:a=0
 · subst a
   have b0:=odd rfl
   rcases b with _|b
   · simp
   · have le:2≤b+1:=by omega
     have up:=Nat.pow_le_pow_right (by decide : 0<3) le
     simp
     omega
 · have p:=Nat.pow_le_pow_right (by decide : 0<4) (show 1≤a by omega)
   have q:=Nat.mul_le_mul_left (4^a) (show 1≤3^b from Nat.succ_le_of_lt (pow_pos (by decide : 0<3) b))
   simp only [pow_one] at p
   simp only [Nat.mul_one] at q
   exact Or.inr (p.trans q)

#print axioms actual_spectrum
#print axioms gap_after_singleton
#print axioms multiplicities

#print axioms fiber_card
#print axioms same_iff_digitSums
#print axioms pairs_card
#print axioms same_iff_sig
end Windmill.PascalTraceCubes