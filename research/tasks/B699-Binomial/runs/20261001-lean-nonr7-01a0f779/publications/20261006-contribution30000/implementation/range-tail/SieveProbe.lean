import Init
set_option maxHeartbeats 1000000
set_option maxRecDepth 20000
namespace Contribution.SieveProbe
def count : List Nat → Nat → Int
  | [], b => b
  | p::ps, b => if b=0 then 0 else count ps b - count ps (b/p)
def ps : List Nat := [53,47,43,41,37,31,29,23,19,17,13,11,7,5,3,2]
theorem checked : count ps 31572 + 15 ≤ (4263 : Int) := by decide +kernel
end Contribution.SieveProbe
#print axioms Contribution.SieveProbe.checked
