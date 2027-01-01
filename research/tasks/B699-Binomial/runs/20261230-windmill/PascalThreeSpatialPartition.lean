import PascalThreeMoments
set_option autoImplicit false
namespace Windmill.TernarySpatial
open Windmill.TernaryMoments

def oneTail:ℕ→ℕ→ℕ
| 0,_=>0
| m+1,x=>if x%3=1 then oneTail m (x/3)+1 else 0

theorem entry_effect (b q:ℕ):
    (path b q q 1).1=(path b q q 0).1+oneTail b q:=by
  induction b generalizing q with
  | zero=>rfl
  | succ b ih=>
    have h:q%3=0 ∨ q%3=1 ∨ q%3=2:=by omega
    rcases h with h|h|h
    · simp [path,oneTail,h]
    · simp [path,oneTail,h];have z:=ih (q/3);omega
    · simp [path,oneTail,h]

theorem complement (b x y c d:ℕ) (pair:x+y+1=3^b) (bit:c+d=1):
 (path b x x c).1+(path b y y d).1=b ∧
 (path b x x c).2+(path b y y d).2=1 ∧ oneTail b x=oneTail b y:=by
  induction b generalizing x y c d with
  | zero=>simp [path,oneTail,bit]
  | succ b ih=>
    rw [pow_succ'] at pair
    have tr:x%3+y%3=2:=by omega
    have p:x/3+y/3+1=3^b:=by omega
    let h:=(x%3+x%3+c)/3;let j:=(y%3+y%3+d)/3
    have carry:h+j=1:=by dsimp [h,j];omega
    have z:=ih (x/3) (y/3) h j p carry
    change h+(path b (x/3) (x/3) h).1+(j+(path b (y/3) (y/3) j).1)=b+1 ∧
      (path b (x/3) (x/3) h).2+(path b (y/3) (y/3) j).2=1 ∧ _ 
    refine ⟨by omega,z.2.1,?_⟩
    simp only [oneTail];split_ifs <;> omega

theorem complementary_zero_counts (b x y:ℕ) (pair:x+y+1=3^b):
 (path b x x 0).1+(path b y y 0).1+oneTail b x=b ∧
 oneTail b x=oneTail b y:=by
  have z:=complement b x y 0 1 pair rfl
  have e:=entry_effect b y
  omega

/-- Concatenated equally directed lower/upper trits, including end bit. -/
theorem concatenate (a b x c:ℕ):
 let D:=path a x x c;let E:=path b (x/3^a) (x/3^a) D.2
 path (a+b) x x c=(D.1+E.1,E.2):=by
  induction a generalizing x c with
  | zero=>simp [path]
  | succ a ih=>
    let q:=(x%3+x%3+c)/3
    have z:=ih (x/3) q
    rw [Nat.succ_add]
    simp only [path]
    change (q+(path (a+b) (x/3) (x/3) q).1,(path (a+b) (x/3) (x/3) q).2)=_
    rw [z]
    simp only [←Nat.div_div_eq_div_mul,pow_succ',←Nat.div_div_eq_div_mul,Nat.add_assoc]
    simp [q,Nat.add_assoc]

#print axioms entry_effect
#print axioms complementary_zero_counts
#print axioms concatenate
end Windmill.TernarySpatial
