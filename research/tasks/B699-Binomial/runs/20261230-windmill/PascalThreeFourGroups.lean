import PascalThreeFourPeaks
set_option autoImplicit false
namespace Windmill.TernaryMoments

private theorem capDS (m x:ℕ): ds m x≤2*m:=by
  induction m generalizing x with
  | zero=>simp [ds]
  | succ m ih=>
    rw [ds];have h:=ih (x/3);omega

private theorem oneJump (T s w:ℕ) (hw:w<T):
    s/T≤(s+w)/T ∧ (s+w)/T≤s/T+1:=by
  have ht:0<T:=by omega
  have lo:=Nat.div_le_div_right (show s≤s+w by omega) (c:=T)
  have upper:s+w<(s/T+2)*T:=by
    have eq:=Nat.div_add_mod s T;have rem:=Nat.mod_lt s ht
    rw [Nat.add_mul,Nat.mul_comm (s/T) T];omega
  exact ⟨lo,by have:= (Nat.div_lt_iff_lt_mul ht).mpr upper;omega⟩

/-- The three quotients relative to the corresponding origin quotients. -/
def marker (T s t x y:ℕ):ℕ :=
    (x/T-s/T)+(y/T-t/T)+((x+y)/T-(s+t)/T)

theorem four_labels (P u v s t k r:ℕ) (h:u+v≤3^r) (kp:k<P):
  marker (P*3^r) s t (u*k+s) (v*k+t)≤3:=by
  have pp:0<P:=by omega
  have qp:0<3^r:=pow_pos (by decide) _
  have size (a:ℕ) (ha:a≤3^r):a*k<P*3^r:=
    calc a*k≤3^r*k:=Nat.mul_le_mul_right _ ha
         _<3^r*P:=Nat.mul_lt_mul_of_pos_left kp qp
         _=_:=Nat.mul_comm _ _
  have x:=oneJump _ s (u*k) (size u (by omega))
  have y:=oneJump _ t (v*k) (size v (by omega))
  have z:=oneJump _ (s+t) ((u+v)*k) (size _ h)
  unfold marker
  rw [show u*k+s+ (v*k+t)=s+t+(u+v)*k by ring, Nat.add_comm (u*k) s,Nat.add_comm (v*k) t]
  omega

private theorem marker_rigid (T s t x1 x2 y1 y2:ℕ)
  (hs:s≤x1) (ht:t≤y1) (hx:x1≤x2) (hy:y1≤y2)
  (he:marker T s t x1 y1=marker T s t x2 y2):
  x1/T=x2/T ∧ y1/T=y2/T ∧ (x1+y1)/T=(x2+y2)/T := by
  have a:=Nat.div_le_div_right hs (c:=T);have b:=Nat.div_le_div_right ht (c:=T)
  have c:=Nat.div_le_div_right hx (c:=T);have d:=Nat.div_le_div_right hy (c:=T)
  have e:=Nat.div_le_div_right (Nat.add_le_add hx hy) (c:=T)
  have f:=Nat.div_le_div_right (Nat.add_le_add hs ht) (c:=T)
  unfold marker at he;omega

private theorem digitChange (P r x y:ℕ) (eq:x/(P*3^r)=y/(P*3^r)):
   (total (x/P):ℤ)-total (y/P)≤2*(r:ℤ) ∧
   (total (y/P):ℤ)-total (x/P)≤2*(r:ℤ):=by
  have e:(x/P)/3^r=(y/P)/3^r:=by simpa only [Nat.div_div_eq_div_mul] using eq
  have a:=total_split r (x/P);have b:=total_split r (y/P)
  have c:=capDS r (x/P);have d:=capDS r (y/P)
  rw [e] at a;omega

/-- Same coarse label guarantees signed high corrections within 6r,
independently of the offsets, parameter range, and the high digit lengths. -/
theorem same_label (P u v s t i j r:ℕ) (ij:i≤j)
  (h:marker (P*3^r) s t (u*i+s) (v*i+t)=marker (P*3^r) s t (u*j+s) (v*j+t)):
  |upperC P (u*i+s) (v*i+t)-upperC P (u*j+s) (v*j+t)|≤6*(r:ℤ):=by
  have uo:u*i+s≤u*j+s:=Nat.add_le_add_right (Nat.mul_le_mul_left _ ij) _
  have vo:v*i+t≤v*j+t:=Nat.add_le_add_right (Nat.mul_le_mul_left _ ij) _
  obtain ⟨x,y,z⟩:=marker_rigid _ s t _ _ _ _ (by omega) (by omega) uo vo h
  have a:=digitChange P r _ _ x;have b:=digitChange P r _ _ y
  have c:=digitChange P r _ _ z
  unfold upperC;rw [abs_le];omega

/-- Binary entry carry and the number of middle carries. -/
private def cin (P x y:ℕ):ℕ:=if P≤x%P+y%P then 1 else 0

private theorem capPath (m x y c:ℕ) (hc:c≤1):
    (path m x y c).1≤m ∧ (path m x y c).2≤1:=by
  induction m generalizing x y c with
  | zero=>exact ⟨by simp [path],hc⟩
  | succ m ih=>
    let h:=(x%3+y%3+c)/3
    have hh:h≤1:=by dsimp [h];omega
    have p:=ih (x/3) (y/3) h hh
    change h+(path m (x/3) (y/3) h).1≤m+1 ∧ (path m (x/3) (y/3) h).2≤1
    omega

private theorem fine_coarse (P r x y:ℕ) (hp:0<P):
 let S:=path r (x/P) (y/P) (cin P x y)
 upperC P x y-upperC (P*3^r) x y=2*(S.1:ℤ)+S.2-cin P x y ∧
 (x+y)/(P*3^r)=x/(P*3^r)+y/(P*3^r)+S.2 ∧ S.1≤r ∧ cin P x y≤1:=by
  have div:(x+y)/P=x/P+y/P+cin P x y:=Nat.add_div hp
  have c:cin P x y≤1:=by unfold cin;split <;> omega
  have g:=conservation r (x/P) (y/P) (cin P x y)
  have h:=terminal r (x/P) (y/P) (cin P x y)
  rw [←div] at g h;simp only [Nat.div_div_eq_div_mul] at h
  have a:=total_split r (x/P);have b:=total_split r (y/P);have e:=total_split r ((x+y)/P)
  simp only [Nat.div_div_eq_div_mul] at a b e
  have p:=capPath r (x/P) (y/P) (cin P x y) c
  refine ⟨?_,h,p.1,c⟩
  unfold upperC;omega

/-- Improved explicit diameter: 2r+1 in twice-valuation units. The outgoing
coarse carry is identical on a common label and cancels exactly. -/
theorem same_label_diameter (P u v s t i j r:ℕ) (hp:0<P) (ij:i≤j)
  (h:marker (P*3^r) s t (u*i+s) (v*i+t)=marker (P*3^r) s t (u*j+s) (v*j+t)):
  |upperC P (u*i+s) (v*i+t)-upperC P (u*j+s) (v*j+t)|≤2*(r:ℤ)+1:=by
  have uo:u*i+s≤u*j+s:=Nat.add_le_add_right (Nat.mul_le_mul_left _ ij) _
  have vo:v*i+t≤v*j+t:=Nat.add_le_add_right (Nat.mul_le_mul_left _ ij) _
  obtain ⟨x,y,z⟩:=marker_rigid _ s t _ _ _ _ (by omega) (by omega) uo vo h
  have hi:=fine_coarse P r (u*i+s) (v*i+t) hp
  have hj:=fine_coarse P r (u*j+s) (v*j+t) hp
  have coarse:upperC (P*3^r) (u*i+s) (v*i+t)=upperC (P*3^r) (u*j+s) (v*j+t):=by
    unfold upperC;rw [x,y,z]
  rw [abs_le];simp only [] at hi hj;omega

/-- Of the r outgoing bits, the last is known once the coarse quotients
are fixed. Only r-1 other outgoing bits can vary. -/
private theorem lastCount (d x y c:ℕ) (hc:c≤1):
 let S:=path (d+1) x y c
 S.2≤S.1 ∧ S.1≤d+S.2:=by
  induction d generalizing x y c with
  | zero=>simp [path]
  | succ d ih=>
    let h:=(x%3+y%3+c)/3
    have hh:h≤1:=by dsimp [h];omega
    have z:=ih (x/3) (y/3) h hh
    let w:=path (d+1) (x/3) (y/3) h
    change w.2≤w.1 ∧ w.1≤d+w.2 at z
    change w.2≤h+w.1 ∧ h+w.1≤d+1+w.2
    omega

theorem sharp_label_diameter (P u v s t i j d:ℕ) (hp:0<P) (ij:i≤j)
  (h:marker (P*3^(d+1)) s t (u*i+s) (v*i+t)=marker (P*3^(d+1)) s t (u*j+s) (v*j+t)):
  |upperC P (u*i+s) (v*i+t)-upperC P (u*j+s) (v*j+t)|≤2*(d:ℤ)+1:=by
  have uo:u*i+s≤u*j+s:=Nat.add_le_add_right (Nat.mul_le_mul_left _ ij) _
  have vo:v*i+t≤v*j+t:=Nat.add_le_add_right (Nat.mul_le_mul_left _ ij) _
  obtain ⟨x,y,z⟩:=marker_rigid _ s t _ _ _ _ (by omega) (by omega) uo vo h
  have hi:=fine_coarse P (d+1) (u*i+s) (v*i+t) hp
  have hj:=fine_coarse P (d+1) (u*j+s) (v*j+t) hp
  have ei:=lastCount d ((u*i+s)/P) ((v*i+t)/P) (cin P _ _) hi.2.2.2
  have ej:=lastCount d ((u*j+s)/P) ((v*j+t)/P) (cin P _ _) hj.2.2.2
  have coarse:upperC (P*3^(d+1)) (u*i+s) (v*i+t)=upperC (P*3^(d+1)) (u*j+s) (v*j+t):=by
    unfold upperC;rw [x,y,z]
  rw [abs_le];simp only [] at hi hj ei ej;omega

private theorem tritPower (d:ℕ):total (3^d)=1:=by
  induction d with
  | zero=>decide
  | succ d ih=>rw [total_step (3^(d+1)),pow_succ'];simp [ih]

private theorem tritFull (d:ℕ):total (3^d-1)=2*d:=by
  induction d with
  | zero=>decide
  | succ d ih=>
    have p:0<3^d:=pow_pos (by decide) _
    rw [total_step (3^(d+1)-1),pow_succ',
      show (3*3^d-1)%3=2 by omega,show (3*3^d-1)/3=3^d-1 by omega,ih];omega

/-- The diameter 2r-1 is attained for every r=d+2. Here P=Q=3^r
and (u,v)=(Q/3,1), so r really is the least admissible buffer. The
two parameter values are 0 and 5, both strictly below P. -/
theorem diameter_attained (d:ℕ):
 let U:=3^(d+1); let Q:=3*U; let s:=Q*(U-1); let t:=Q+U
 5<Q ∧ U<U+1 ∧ U+1≤Q ∧
 marker (Q*Q) s t s t=marker (Q*Q) s t (5*U+s) (5+t) ∧
 upperC Q s t-upperC Q (5*U+s) (5+t)=2*((d:ℤ)+2)-1:=by
  let U:=3^(d+1);let Q:=3*U;let s:=Q*(U-1);let t:=Q+U
  have u:3≤U:=by dsimp [U];rw [pow_succ'];have:=pow_pos (by decide : 0<3) d;omega
  have q:0<Q:=by dsimp [Q];omega
  have r:Q=3*U:=rfl
  have km:5<Q:=by omega
  have dv (a b:ℕ) (hb:b<Q):(Q*a+b)/Q=a:=by rw [Nat.mul_add_div q,Nat.div_eq_of_lt hb,add_zero]
  have u0:Q*(U-1)+Q=Q*U:=by
    calc _=Q*((U-1)+1):=by ring
         _=_:=by congr 1;omega
  have x5:5*U+s=Q*U+2*U:=by change 5*U+Q*(U-1)=_;omega
  have y5:5+t=Q*1+(U+5):=by dsimp [t];ring
  have z0:s+t=Q*U+U:=by dsimp [s,t];omega
  have z5:(5*U+s)+(5+t)=Q*(U+2)+5:=by rw [x5,y5,Nat.mul_add];simp only [mul_one];omega
  have small:(5*U+s)+(5+t)<Q*Q:=by
    rw [z5]
    calc Q*(U+2)+5<Q*((U+2)+1):=by rw [show Q*((U+2)+1)=Q*(U+2)+Q by ring];omega
         _≤_:=Nat.mul_le_mul_left Q (by omega)
  have hi0 (a:ℕ) (ha:a≤(5*U+s)+(5+t)):a/(Q*Q)=0:=Nat.div_eq_of_lt (by omega)
  have xlo:s/Q=U-1:=by change Q*(U-1)/Q=U-1;simpa using dv (U-1) 0 q
  have ylo:t/Q=1:=by
    change (Q+U)/Q=1
    simpa using dv 1 U (by omega)
  have cap:total (U+2)=3:=by
    have a:=concatenate (d+1) 1 2 (by change 2<U;omega)
    rw [mul_one] at a; change total (U+2)=total 1+total 2 at a;have o:total 1=1:=by decide
    have two:total 2=2:=by decide
    omega
  change 5<Q ∧ U<U+1 ∧ U+1≤Q ∧ _ ∧ _
  refine ⟨km,by omega,by omega,?_,?_⟩
  · change marker (Q*Q) s t s t=marker (Q*Q) s t (5*U+s) (5+t)
    unfold marker
    rw [hi0 s (by omega),hi0 t (by omega),hi0 (s+t) (by omega),
        hi0 (5*U+s) (by omega),hi0 (5+t) (by omega),hi0 _ (by omega)]
  · change upperC Q s t-upperC Q (5*U+s) (5+t)=_
    unfold upperC
    rw [xlo,ylo,z0,z5,x5,y5,dv U U (by omega),dv U (2*U) (by omega),dv 1 (U+5) (by omega),dv (U+2) 5 km]
    have p:total U=1:=tritPower _
    have n:total (U-1)=2*(d+1):=tritFull _
    have o:total 1=1:=by decide
    omega

#print axioms diameter_attained
#print axioms sharp_label_diameter
#print axioms same_label_diameter
#print axioms four_labels
#print axioms same_label
end Windmill.TernaryMoments