import Init
set_option maxRecDepth 65536
set_option maxHeartbeats 1000000
namespace Contribution.CodecProbe
def gapsOne : Nat → List Char → List Nat
  | _, [] => []
  | p, c::cs =>
      let v := c.toNat - 32
      let q := p + if p=2 then 2*v-1 else 2*v
      q :: gapsOne q cs
termination_by structural p cs => cs
def gapsWide : Nat → List Char → List Nat
  | _, [] => []
  | _, [_] => []
  | p, c::d::cs =>
      let v := c.toNat - 32 + 94*(d.toNat-32)
      let q := p + if p=2 then 2*v-1 else 2*v
      q :: gapsWide q cs
termination_by structural p cs => cs
def D (wide : Bool) (p : Nat) (s : String) : List Nat :=
  if wide then gapsWide p s.toList else gapsOne p s.toList
theorem checked : D false 2 "zy{yt{z|zx|zzu|w" = [181,359,541,719,887,1069,1249,1433,1613,1789,1973,2153,2333,2503,2687,2861] := by decide +kernel
end Contribution.CodecProbe
#print axioms Contribution.CodecProbe.checked
