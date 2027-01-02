import Mathlib.Data.Nat.Basic
set_option autoImplicit false
set_option maxRecDepth 160000
set_option maxHeartbeats 30000000

/-! A kernel certificate for the small quinary branch table.  Natural pairs
are nonnegative rational numerators/denominators, without quotient reduction.
This file does not formalize Kummer's theorem or the final limsup argument. -/
namespace Windmill.QuinaryEnvelope

abbrev Fr := Nat × Nat
def le (a b : Fr) : Bool := decide (a.1*b.2 ≤ b.1*a.2)
def lt (a b : Fr) : Bool := decide (a.1*b.2 < b.1*a.2)
def mul (a b : Fr) : Fr := (a.1*b.1,a.2*b.2)
def get (v : List Fr) (k : Nat) : Fr := v.getD k (0,1)
def weighted : Nat → Nat → Nat × Nat → Nat × Nat
  | 0, _, z => z
  | l+1,n,(a,b) =>
    let d := n % 5
    weighted l (n/5) (5*((d+1)*a+d*b),(4-d)*a+(5-d)*b)
def amplitude (q : Nat) : Fr := ((weighted 4 (q-1) (1,0)).1,625*q)
def ratio (c k : Nat) : Fr := ((6-c)*25^k+c,6*25^k)
def low (c : Nat) : Fr := (6-c,6)
def norm (c : Nat) : Fr := (250+c,250)
def m6 : List Fr := [(13,15),(1,1),(1,1),(1,1),(1,1),(22841,31250)]
def u6 : List Fr := [(5,6),(5,6),(5,6),(5,6),(5,6),(13,18)]
def m12 : List Fr := [(13,15),(1,1),(1,1),(1,1),(1,1),(19327,31250),(11,15),(83,95),(4,5),(41,45),(437493,593750),(22841,31250)]
def u12 : List Fr := [(5,6),(5,6),(5,6),(5,6),(5,6),(581,950),(83,114),(5,6),(41,54),(5,6),(83,114),(13,18)]
def m24 : List Fr := [(13,15),(1,1),(1,1),(1,1),(1,1),(11485704938883,24291992187500),(2179037173,3886718750),(16663,24875),(4,5),(41,45),(87830673,155468750),(33775403109,63476562500),(6407779,10156250),(49,65),(31,35),(17,25),(258279,406250),(19327,31250),(11,15),(83,95),(213,275),(1289,1725),(437493,593750),(22841,31250)]
def u24 : List Fr := [(5,6),(5,6),(5,6),(5,6),(5,6),(116641,248750),(16663,29850),(2,3),(41,54),(5,6),(14,25),(343,650),(49,78),(31,42),(5,6),(2,3),(49,78),(581,950),(83,114),(5,6),(41,54),(31,42),(83,114),(13,18)]

def certified (N s head : Nat) (opt : Fr) (m u : List Fr) : Bool := Id.run do
  let b := head % N
  let scan := (List.range 251).all fun q =>
    q==0 || q%5==0 ||
      (le (amplitude q) (get m (q%N)) &&
        (q%N != b || q==head || lt (amplitude q) (get m b)))
  let branches := (List.range N).all fun r =>
    [1,2,3,4].all fun c =>
      [1,2].all fun k =>
        let h := (r+c)*5^k%N
        let H := mul (norm c) (mul (ratio c k) (get m h))
        let Z := mul (low c) (get m h)
        let W := mul (ratio c k) (get u h)
        le H (get m r) && le Z (get u r) && le W (get u r) &&
        (r != b || lt H (get m r)) &&
        (r != s || (lt W opt && ((c==1 && k==2 && h==b) || lt Z opt)))
  return scan && branches && m.length==N && u.length==N &&
    (m++u).all (fun a => a.2 != 0) &&
    le (get m b) (amplitude head) && le (amplitude head) (get m b) &&
    le (get u s) opt && le opt (get u s) &&
    le (mul (low 1) (amplitude head)) opt && le opt (mul (low 1) (amplitude head))

theorem certificate6 : certified 6 0 1 (5,6) m6 u6=true := by decide +kernel
theorem certificate12 : certified 12 6 19 (83,114) m12 u12=true := by decide +kernel
theorem certificate24 : certified 24 6 199 (16663,29850) m24 u24=true := by decide +kernel

#print axioms certificate6
#print axioms certificate12
#print axioms certificate24
end Windmill.QuinaryEnvelope
