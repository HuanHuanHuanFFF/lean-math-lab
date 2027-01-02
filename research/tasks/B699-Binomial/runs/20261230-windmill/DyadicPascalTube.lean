import ScaledPascalWindows
set_option autoImplicit false
namespace Windmill.PascalTube

private theorem list_bound (b:ℕ) (l:List ℕ) (hb:∀ z∈l,z≤b):
 l.sum≤b*l.length := by
 induction l with
 | nil => simp
 | cons w t ih =>
   have hw:=hb w (by simp)
   have ht:=ih (fun z hz=>hb z (by simp [hz]))
   simp only [List.sum_cons,List.length_cons,Nat.mul_succ]
   omega

theorem residual_digits (p a r:ℕ) (hp:1<p) (hr:r<p^a) :
 (p.digits r).sum≤(p-1)*a := by
 have b:=list_bound (p-1) (p.digits r) (fun z hz=>by
   have h:=Nat.digits_lt_base hp hz
   omega)
 exact b.trans (Nat.mul_le_mul_left _ ((Nat.digits_length_le_iff hp r).mpr hr))

/-- Balanced equation before rounding: RHS target depends on a *single* digit
word y=B*q+r; both remainders are permitted to vary. -/
theorem signal (B Q q r s:ℕ):
 (B+1)*Q*(B*q+r)+B*s=B*(Q*((B+1)*q+r)+s)+Q*r := by ring

theorem two_sided (B Q q r s N:ℕ) (hr:r<B+1) (hs:s<Q)
 (left:N≤Q*((B+1)*q+r)+s+Q) (right:Q*((B+1)*q+r)+s≤N+Q):
 (B+1)*Q*(B*q+r)≤B*N+2*(B+1)*Q ∧
 B*N≤(B+1)*Q*(B*q+r)+2*(B+1)*Q := by
 let n:=Q*((B+1)*q+r)+s
 let z:=(B+1)*Q*(B*q+r)
 have eq:z+B*s=B*n+Q*r:=signal _ _ _ _ _
 have hb1:B*N≤B*n+B*Q:=calc
    _≤B*(n+Q):=Nat.mul_le_mul_left B left
    _=B*n+B*Q:=Nat.mul_add _ _ _
 have hb2:B*n≤B*N+B*Q:=calc
    _≤B*(N+Q):=Nat.mul_le_mul_left B right
    _=B*N+B*Q:=Nat.mul_add _ _ _
 have qr:Q*r≤B*Q:=calc
    _≤Q*B:=Nat.mul_le_mul_left Q (by omega:r≤B)
    _=B*Q:=Nat.mul_comm _ _
 have bs:B*s≤B*Q:=Nat.mul_le_mul_left B (Nat.le_of_lt hs)
 have big:2*(B+1)*Q=B*Q+B*Q+2*Q:=by ring
 change z≤B*N+2*(B+1)*Q ∧ B*N≤z+2*(B+1)*Q
 rw [big]
 omega

/-- Every actual under-depth column in the whole strict window yields this
named-prefix digit-sum upper bound, with no asymptotic hypothesis. -/
theorem small_signal (p a e q r s j S:ℕ) (fixed:p=3 ∨ p=5) (hr:r<p^a) (hs:s<p^e)
 (hj:j≤p^e*(p^a*q+r)+s)
 (left:p^e*(p^a*q+r)+s<p^a*j+p^e)
 (right:p^a*j<p^e*(p^a*q+r)+s+p^e)
 (bad:padicValNat p ((p^e*(p^a*q+r)+s).choose j)<S):
 (p.digits ((p^a-1)*q+r)).sum≤(p-1)*(S-1+a) := by
 have hp:1<p:=by rcases fixed with rfl|rfl <;> decide
 have pp:0<p^a:=pow_pos (by omega) _
 have h:=Windmill.PrefixWindow.depth_transport p (p^a) e (p^a*q+r) s j fixed pp hs hj left right
 rw [Nat.mul_add_div pp,Nat.div_eq_of_lt hr,Nat.add_zero] at h
 have eq:=Windmill.PrefixWindow.lag_digits p a q r fixed hr
 have t:=residual_digits p a r hp hr
 have u:=Nat.mul_le_mul_left (p-1) (show padicValNat p ((p^a*q+r).choose q)≤S-1 by omega)
 rw [Nat.mul_add]
 omega
#print axioms two_sided
#print axioms small_signal
end Windmill.PascalTube
