import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
set_option autoImplicit false
namespace Windmill.TakagiPinned
inductive K where | l18 | l6 | l3 | l49 | r18 | r6 | r3 | r49
deriving DecidableEq
structure Entry where
 U : Int
 V : Int
 W : Int
 X : Int
 Y : Int

def E (p:Int) : K → Entry
 | .l18 => ⟨p+9,8*p,9*(p-1),7*p^2-8*p+9,9*(p-1)*(3*p-1)⟩
 | .l6  => ⟨3*(p+3),6*p,9*(p-1),3*(p-1)*(5*p-3),9*(p-1)*(3*p-1)⟩
 | .l3  => ⟨6*p,3*(p+3),9*(p-1),12*p*(p-1),9*(p-1)*(3*p-1)⟩
 | .l49 => ⟨8*p,p+9,9*(p-1),4*p*(5*p-7),9*(p-1)*(3*p-1)⟩
 | .r18 => ⟨9*(p+1),8*p,p-9,9*(p-1)*(3*p-1),(p-9)*(7*p-1)⟩
 | .r6  => ⟨9*(p+1),6*p,3*(p-3),9*(p-1)*(3*p-1),3*(p-3)*(5*p-1)⟩
 | .r3  => ⟨9*(p+1),3*(p-3),6*p,9*(p-1)*(3*p-1),12*p*(p+1)⟩
 | .r49 => ⟨9*(p+1),p-9,8*p,9*(p-1)*(3*p-1),4*p*(5*p+7)⟩

def num (e:Entry) := e.X^2*e.V*e.W+(e.Y-e.X)^2*e.U*e.W+e.Y^2*e.U*e.V
def den (e:Entry) := e.U*e.V*e.W
def margin (p:Int) (k:K) := num (E p .r3)*den (E p k)-num (E p k)*den (E p .r3)
def factored (p:Int) : K → Int
 | .l18 | .l49 => 419904*p^3*(p-3)^2*(p-1)*((p-1)*(9*p-5)+4)
 | .l6 | .l3 => 3779136*p^4*(p-3)^2*(p-1)^2
 | .r18 | .r49 => 1259712*p^3*(p-9)*(p-3)*(p-1)*(p+1)^2
 | .r6 | .r3 => 0
theorem margins (p:Int) (k:K) : margin p k = factored p k := by
 cases k <;> simp [margin,num,den,E,factored] <;> ring

theorem denominators (p:Int) (h:27≤p) (k:K) : 0<den (E p k) := by
 have p0:0<p:=by omega
 have p1:0<p-1:=by omega
 have p3:0<p-3:=by omega
 have p9:0<p-9:=by omega
 cases k <;> dsimp [den,E] <;> positivity

theorem two_strict_winners (p:Int) (h:27≤p) (k:K) :
 (k=.r3 ∨ k=.r6) ∧ margin p k=0 ∨ (k≠.r3 ∧ k≠.r6) ∧ 0<margin p k := by
 have p0:0<p:=by omega
 have p1:0<p-1:=by omega
 have p3:0<p-3:=by omega
 have p9:0<p-9:=by omega
 have p5:0<9*p-5:=by omega
 rw [margins]
 cases k <;> simp [factored] <;> positivity

theorem winning_value (p:Int) :
 8*p^2*(p+1)*num (E p .r3) = 288*p^3*den (E p .r3)*(p-1)^2*(5*p+1) := by
 dsimp [num,den,E];ring

#print axioms margins
#print axioms denominators
#print axioms two_strict_winners
#print axioms winning_value
end Windmill.TakagiPinned