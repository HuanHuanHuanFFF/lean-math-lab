import Mathlib.NumberTheory.Padics.PadicVal.Basic
import PascalDensityIsland
set_option autoImplicit false
namespace Windmill.PascalIslandMath
private theorem valFac (p n d:ℕ) [Fact (Nat.Prime p)] (hd:d<p) :
 padicValNat p (p*n+d).factorial = padicValNat p n.factorial + n := by
 rw [padicValNat_factorial_mul_add n hd,padicValNat_factorial_mul]

private theorem valChoose (p n j:ℕ) [Fact (Nat.Prime p)] (hj:j≤n) :
 padicValNat p (n.choose j) + padicValNat p j.factorial + padicValNat p (n-j).factorial =
 padicValNat p n.factorial := by
 have z:=congrArg (padicValNat p) (Nat.choose_mul_factorial_mul_factorial hj)
 simpa only [padicValNat.mul (Nat.mul_ne_zero (Nat.choose_ne_zero hj) (Nat.factorial_ne_zero j)) (Nat.factorial_ne_zero _),
    padicValNat.mul (Nat.choose_ne_zero hj) (Nat.factorial_ne_zero j)] using z

private theorem digit_no_carry (p n j d r:ℕ) [Fact (Nat.Prime p)] (hjn:j≤n) (hd:d<p) (hr:r≤d) :
 padicValNat p ((p*n+d).choose (p*j+r))=padicValNat p (n.choose j) := by
 have hj:=Nat.mul_le_mul_left p hjn
 have zm:p*n+d-(p*j+r)=p*(n-j)+(d-r):=by rw [Nat.mul_sub_left_distrib];omega
 have a:=valChoose p (p*n+d) (p*j+r) (by omega)
 rw [zm,valFac _ _ _ (by omega),valFac _ _ _ (by omega),valFac _ _ _ hd] at a
 have b:=valChoose p n j hjn
 omega

theorem low_maximal (p:ℕ) (fixed:p=3 ∨ p=5) (a n j r:ℕ) (hj:j≤n) (hr:r<p^a) :
 padicValNat p ((p^a*n+(p^a-1)).choose (p^a*j+r))=padicValNat p (n.choose j) := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime:=⟨pr⟩
 have hp:=pr.pos
 induction a generalizing r with
 | zero =>
   simp only [pow_zero] at hr;rw [show r=0 by omega];simp
 | succ a ih =>
   have pos:0<p^a:=pow_pos hp _
   have z:=Nat.mul_le_mul_left p pos
   have own:p^(a+1)*n+(p^(a+1)-1)=p*(p^a*n+(p^a-1))+(p-1):=by
     rw [pow_succ',Nat.mul_add,Nat.mul_sub_left_distrib,Nat.mul_one,Nat.mul_assoc]
     omega
   have div:=Nat.div_add_mod r p
   have col:p^(a+1)*j+r=p*(p^a*j+r/p)+(r%p):=by rw [pow_succ',Nat.mul_add,Nat.mul_assoc];omega
   have rhi:r/p<p^a := by apply (Nat.div_lt_iff_lt_mul hp).mpr;simpa only [pow_succ] using hr
   have hi:=Nat.mul_le_mul_left (p^a) hj
   have extra:=Nat.mod_lt r hp
   rw [own,col,digit_no_carry _ _ _ _ _ (by omega) (by omega) (by omega)]
   exact ih _ rhi
private theorem liftVal (p a y x:ℕ) (pr:p.Prime) (pos:0<x) (small:x<p^a) :
 padicValNat p (p^a*y+x)=padicValNat p x := by
 have eqv (e:ℕ) (he:e≤a) : (p^e∣p^a*y+x) ↔ p^e∣x :=
   (Nat.dvd_add_iff_right (dvd_mul_of_dvd_left (pow_dvd_pow p he) y)).symm
 have h0:p^a*y+x≠0:=by omega
 have nod:¬p^a∣x:=fun h=>by have := Nat.le_of_dvd pos h;omega
 have hi:padicValNat p (p^a*y+x)<a:= by
   by_contra! hh;exact nod ((eqv a (le_refl a)).mp ((Nat.pow_dvd_iff_le_padicValNat pr.ne_one h0).mpr hh))
 have lo:padicValNat p x<a:=by
   by_contra! hh;exact nod ((Nat.pow_dvd_iff_le_padicValNat pr.ne_one pos.ne').mpr hh)
 apply le_antisymm
 · apply (Nat.pow_dvd_iff_le_padicValNat pr.ne_one pos.ne').mp
   exact (eqv _ hi.le).mp pow_padicValNat_dvd
 · apply (Nat.pow_dvd_iff_le_padicValNat pr.ne_one h0).mp
   exact (eqv _ lo.le).mpr pow_padicValNat_dvd

theorem low_relay (p:ℕ) (fixed:p=3 ∨ p=5) (a n j x:ℕ) (ha:0<a) (hj:j≤n) (hx:x+1<p^a) :
 padicValNat p ((p^a*n+(p^a-2)).choose (p^a*j+x)) =
   padicValNat p (x+1)+padicValNat p (n.choose j) := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime:=⟨pr⟩
 let Q:=p^a
 have hQ:2≤Q:=by
   have :=Nat.pow_le_pow_right pr.pos (show 1≤a from ha);simpa only [pow_one] using pr.two_le.trans (by simpa using this)
 have dv:p∣Q:=dvd_pow_self p ha.ne'
 have zdiv:p∣Q*n+Q:=by rw [←Nat.mul_add_one];exact dvd_mul_of_dvd_left dv _
 have no:¬p∣Q*n+(Q-1):=by
   intro h
   have z:=Nat.dvd_sub zdiv h
   rw [show Q*n+Q-(Q*n+(Q-1))=1 by omega] at z
   exact pr.not_dvd_one z
 have hscale:=Nat.mul_le_mul_left Q hj
 have hkn:Q*j+x≤Q*n+(Q-2):=by omega
 have z:= congrArg (padicValNat p) (Nat.add_one_mul_choose_eq (Q*n+(Q-2)) (Q*j+x))
 rw [padicValNat.mul (Nat.succ_ne_zero _) (Nat.choose_ne_zero hkn),
     padicValNat.mul (Nat.choose_ne_zero (Nat.succ_le_succ hkn)) (Nat.succ_ne_zero _),
     show (Q*n+(Q-2)).succ=Q*n+(Q-1) by omega,
     show (Q*j+x).succ=Q*j+(x+1) by omega,
     padicValNat.eq_zero_of_not_dvd no,
     low_maximal p fixed a n j (x+1) hj hx,liftVal p a j (x+1) pr (by omega) hx] at z
 simpa only [Q,Nat.zero_add,Nat.add_comm] using z
open Finset Windmill.PascalIsland

/-- Equality with the single mandatory residue is equivalent to the entire
smaller row having first-power full support. This concerns only the fixed colors. -/
theorem no_extra_iff (p:ℕ) (fixed:p=3 ∨ p=5) (a n:ℕ) (ha:0<a) :
 (∀ j≤p^a*n+(p^a-2), p^a∣(p^a*n+(p^a-2)).choose j → p^a∣j+1) ↔
 (∀ y≤n, ¬p∣n.choose y) := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 let _ : Fact p.Prime:=⟨pr⟩
 let Q:=p^a
 have hQ:2≤Q:=pr.two_le.trans (by simpa [Q] using Nat.pow_le_pow_right pr.pos (show 1≤a from ha))
 constructor
 · intro only y hy div
   let R:=p^(a-1)
   have pos:0<R:=pow_pos pr.pos _
   have small:R<Q:=Nat.pow_lt_pow_right pr.one_lt (by omega)
   have plus:R-1+1=R:=by omega
   have h:=low_relay p fixed a n y (R-1) ha hy (by omega)
   have hkn:Q*y+(R-1)≤Q*n+(Q-2):=by have :=Nat.mul_le_mul_left Q hy;omega
   have l:1≤padicValNat p (n.choose y):=(Nat.pow_dvd_iff_le_padicValNat pr.ne_one (Nat.choose_ne_zero hy)).mp (by simpa using div)
   have z:padicValNat p (R-1+1)=a-1:=by rw [plus];exact padicValNat.prime_pow _
   have hit:Q∣(Q*n+(Q-2)).choose (Q*y+(R-1)) := by
     apply (Nat.pow_dvd_iff_le_padicValNat pr.ne_one (Nat.choose_ne_zero hkn)).mpr
     rw [h,z];omega
   have bad:=only _ hkn hit
   have Rdiv:Q∣R:=(Nat.dvd_add_iff_right (dvd_mul_right Q y)).mpr (by simpa only [Nat.add_assoc,plus] using bad)
   exact (Nat.not_dvd_of_pos_of_lt pos small) Rdiv
 · intro all j hj hit
   by_contra ng
   let x:=j%Q
   let y:=j/Q
   have qp:0<Q:=by omega
   have low:x<Q:=Nat.mod_lt j qp
   have shape:Q*y+x=j:=Nat.div_add_mod j Q
   have hx:x+1<Q:=by
     by_contra! h
     have e:x+1=Q:=by omega
     have w:j+1=Q*(y+1):=by rw [Nat.mul_add,Nat.mul_one];omega
     exact ng (w ▸ dvd_mul_right Q (y+1))
   have hy:y≤n:= by
     change j≤Q*n+(Q-2) at hj
     have l:j<Q*(n+1):=by rw [Nat.mul_add,Nat.mul_one];omega
     have hy': j/Q<n+1:= (Nat.div_lt_iff_lt_mul qp).mpr (by simpa only [Nat.mul_comm] using l)
     omega
   have h:=low_relay p fixed a n y x ha hy hx
   have z0:=padicValNat.eq_zero_of_not_dvd (all y hy)
   have zlt:padicValNat p (x+1)<a:=by
     by_contra! zz
     have dvd:Q∣x+1:=(Nat.pow_dvd_iff_le_padicValNat pr.ne_one (Nat.succ_ne_zero x)).mpr zz
     exact (Nat.not_dvd_of_pos_of_lt (Nat.succ_pos x) hx) dvd
   have big: a≤padicValNat p ((Q*n+(Q-2)).choose j) :=
     (Nat.pow_dvd_iff_le_padicValNat pr.ne_one (Nat.choose_ne_zero hj)).mp hit
   change padicValNat p ((Q*n+(Q-2)).choose (Q*y+x)) = _ at h
   rw [shape,z0,Nat.add_zero] at h
   omega

def full (p n:ℕ) := ∀ j≤n, ¬p∣n.choose j

private theorem max_full (p:ℕ) (fixed:p=3 ∨ p=5) (a n:ℕ) :
 full p (p^a*n+(p^a-1)) ↔ full p n := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have qp:0<p^a:=pow_pos pr.pos _
 have eqv (j r:ℕ) (hj:j≤n) (hr:r<p^a) :
   (p∣(p^a*n+(p^a-1)).choose (p^a*j+r)) ↔ (p∣n.choose j) := by
   have z:=low_maximal p fixed a n j r hj hr
   have a0:=Nat.mul_le_mul_left (p^a) hj
   have hsub:p^a*j+r≤p^a*n+(p^a-1):=by omega
   have pow1 (w:ℕ) (hw:0<w): (p∣w) ↔ 1≤padicValNat p w := by
     simpa using (Nat.pow_dvd_iff_le_padicValNat (k:=1) pr.ne_one hw.ne')
   rw [pow1 _ (Nat.choose_pos hsub),pow1 _ (Nat.choose_pos hj),z]
 constructor
 · intro h j hj dv
   have hle:=Nat.mul_le_mul_left (p^a) hj
   exact h (p^a*j+0) (by omega) ((eqv j 0 hj qp).mpr dv)
 · intro h j hj dv
   have u: j/p^a<n+1 := (Nat.div_lt_iff_lt_mul qp).mpr (by rw [Nat.add_mul,Nat.one_mul,Nat.mul_comm n];omega)
   have z:=eqv (j/p^a) (j%p^a) (by omega) (Nat.mod_lt j qp)
   rw [Nat.div_add_mod] at z
   exact h _ (by omega) (z.mp dv)

theorem full_characterization (p:ℕ) (fixed:p=3 ∨ p=5) (n:ℕ) :
 full p n ↔ ∃ b t:ℕ, 0<b ∧ b<p ∧ n+1=b*p^t := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have safe (b:ℕ) (hb:b<p) : full p b := by
   intro j hj
   rcases fixed with hp|hp <;> subst p <;> interval_cases b <;> interval_cases j <;> decide
 constructor
 · induction n using Nat.strong_induction_on with
   | h n ih =>
     intro h
     by_cases small:n+1<p
     · exact ⟨n+1,0,n.succ_pos,small,by simp⟩
     · have dv:p∣n+1 := by
         by_contra nd
         have w:=Windmill.PascalIsland.mandatory (a:=1) fixed nd (j:=p-1) (by simp only [show p-1+1=p by have:=pr.pos;omega,pow_one,dvd_refl])
         rw [pow_one] at w
         exact h _ (by omega) w
       obtain ⟨u,hu⟩:=dv
       have up:0<u:=by by_contra! he;rw [show u=0 by omega,Nat.mul_zero] at hu;omega
       have cut:u-1<n:=by
         have nu:=Nat.mul_le_mul_right u pr.two_le
         omega
       have shape:n=p*(u-1)+(p-1):=by
         rw [Nat.mul_sub_left_distrib,Nat.mul_one]
         have lo:=Nat.mul_le_mul_left p up;omega
       have hlow: full p (u-1) := by
         apply (max_full p fixed 1 (u-1)).mp
         simpa only [pow_one,←shape] using h
       obtain ⟨b,t,hb,bt,eq⟩:=ih (u-1) cut hlow
       refine ⟨b,t+1,hb,bt,?_⟩
       rw [show u-1+1=u by omega] at eq
       rw [hu,eq,pow_succ];ring
 · rintro ⟨b,t,hb,bt,eq⟩
   have qp:=pow_pos pr.pos t
   have scale: p^t≤b*p^t:=by simpa using Nat.mul_le_mul_right (p^t) hb
   have shape:n=p^t*(b-1)+(p^t-1):=by rw [Nat.mul_sub_left_distrib,Nat.mul_one,Nat.mul_comm _ b];omega
   rw [shape,max_full p fixed t (b-1)]
   exact safe _ (by omega)
private theorem forced_mem {Q n j:ℕ} (hQ:0<Q) :
 j∈forced Q n ↔ j≤n ∧ Q∣j+1 := by
 have next (t:ℕ) : col Q t+1=Q*(t+1):=by unfold col;rw [Nat.mul_add,Nat.mul_one];omega
 constructor
 · intro h
   obtain ⟨t,ht,rfl⟩:=mem_image.mp h
   have z:=Nat.mul_le_mul_left Q (show t+1≤(n+1)/Q by simpa using ht)
   have cut:=Nat.mul_div_le (n+1) Q
   exact ⟨by have:=next t;omega,by rw [next];exact dvd_mul_right _ _⟩
 · rintro ⟨hj,k,hk⟩
   have kp:0<k:=by by_contra! h;rw [show k=0 by omega,Nat.mul_zero] at hk;omega
   have kcut:k≤(n+1)/Q:=(Nat.le_div_iff_mul_le hQ).mpr (by rw [Nat.mul_comm];omega)
   apply mem_image.mpr;refine ⟨k-1,mem_range.mpr (by omega),?_⟩
   have :=next (k-1);rw [show k-1+1=k by omega] at this;omega

theorem strict_iff_exhaust {p a n:ℕ} (fixed:p=3 ∨ p=5) (ha:0<a) (unit:¬p∣n+1) :
 p^a*(bad (p^a) n).card<n+1 ↔ (∀ j≤n, p^a∣n.choose j → p^a∣j+1) := by
 let Q:=p^a
 have hp:0<p:=by rcases fixed with rfl|rfl <;> decide
 have hQ:0<Q:=pow_pos hp _
 have nd:¬Q∣n+1:=fun h=>unit ((dvd_pow_self p ha.ne').trans h)
 have modnz:(n+1)%Q≠0:=fun h=>nd (Nat.dvd_of_mod_eq_zero h)
 have lo:=forced_subset (a:=a) fixed unit
 have fcard:(forced Q n).card=(n+1)/Q := by
   unfold forced
   have inj: Function.Injective (col Q):=by
     intro t s h;unfold col at h;exact Nat.eq_of_mul_eq_mul_left hQ (by omega)
   rw [card_image_of_injective _ inj,card_range]
 constructor
 · intro h j hj hit
   have hi : (bad Q n).card≤(n+1)/Q :=
     (Nat.le_div_iff_mul_le hQ).mpr (le_of_lt (by simpa only [Nat.mul_comm] using h))
   have eq : forced Q n=bad Q n := eq_of_subset_of_card_le (show forced Q n⊆bad Q n from lo) (by rwa [fcard])
   have mem:j∈bad Q n:=mem_filter.mpr ⟨mem_range.mpr (by omega),hit⟩
   rw [←eq] at mem
   exact ((forced_mem hQ).mp mem).2
 · intro h
   have eq:bad Q n=forced Q n:=by
     apply Finset.Subset.antisymm _ lo
     intro j hj
     obtain ⟨bd,hit⟩:=mem_filter.mp hj
     have bound:j≤n:=by simpa using bd
     exact (forced_mem hQ).mpr ⟨bound,h j bound hit⟩
   change Q*(bad Q n).card<n+1
   rw [eq,fcard];have z:=Nat.div_add_mod (n+1) Q;omega

/-- The complete open near-full island for the reduced row size, in integral form. -/
theorem near_full_iff {p a n:ℕ} (fixed:p=3 ∨ p=5) (ha:0<a) (unit:¬p∣n+1) (hn:p^a≤n+1) :
 p^a*(bad (p^a) n).card<n+1 ↔
 ∃ b t:ℕ, 0<b ∧ b<p ∧ n+2=b*p^(a+t) := by
 let Q:=p^a
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have hQ:2≤Q:=pr.two_le.trans (by simpa [Q] using Nat.pow_le_pow_right pr.pos (show 1≤a from ha))
 constructor
 · intro h
   have residue:=reflection_forces_residue fixed unit hn h
   change (n+1)%Q=Q-1 at residue
   let k:=(n+1)/Q
   have z:Q*k+(n+1)%Q=n+1:=Nat.div_add_mod (n+1) Q
   have shape:n=Q*k+(Q-2):=by omega
   have only:∀ j≤n, Q∣n.choose j → Q∣j+1 :=(strict_iff_exhaust fixed ha unit).mp h
   rw [shape] at only
   have hfull:= (no_extra_iff p fixed a k ha).mp only
   obtain ⟨b,t,bp,bt,be⟩:=(full_characterization p fixed k).mp hfull
   refine ⟨b,t,bp,bt,?_⟩
   calc
    _ = Q*(k+1) := by rw [Nat.mul_add,Nat.mul_one];omega
    _ = _ := by rw [be,pow_add];dsimp [Q];ring
 · rintro ⟨b,t,bp,bt,h⟩
   let v:=b*p^t
   have vp:0<v:=Nat.mul_pos bp (pow_pos pr.pos _)
   have w:n+2=Q*v:=by rw [h,pow_add];dsimp [Q,v];ring
   have shape:n=Q*(v-1)+(Q-2):=by
     have z:=Nat.mul_le_mul_left Q vp
     rw [Nat.mul_sub_left_distrib,Nat.mul_one];omega
   have hfull: full p (v-1) :=(full_characterization p fixed _).mpr ⟨b,t,bp,bt,by change v-1+1=v;omega⟩
   apply (strict_iff_exhaust fixed ha unit).mpr
   rw [shape]
   exact (no_extra_iff p fixed a (v-1) ha).mpr hfull

private theorem blocks (b L:ℕ) (f:ℕ→ℕ) :
 ∑ j ∈ range (b*L), f j = ∑ k ∈ range L,∑ r ∈ range b,f (b*k+r) := by
 induction L with
 | zero => simp
 | succ L ih =>
   rw [Nat.mul_succ,Finset.sum_range_add,ih,Finset.sum_range_succ]

theorem replicate (p:ℕ) (fixed:p=3 ∨ p=5) (h a n:ℕ) :
 (bad (p^a) (p^h*n+(p^h-1))).card=p^h*(bad (p^a) n).card := by
 have pr:p.Prime:=by rcases fixed with rfl|rfl <;> decide
 have hp:0<p^h:=pow_pos pr.pos _
 have shape:p^h*n+(p^h-1)+1=p^h*(n+1):=by rw [Nat.mul_add,Nat.mul_one];omega
 simp only [bad,Finset.card_filter,shape,blocks,Finset.mul_sum]
 apply sum_congr rfl
 intro y hy
 have hyn:y≤n:=by simpa using hy
 have part (r:ℕ) (hr:r<p^h) :
  (p^a∣(p^h*n+(p^h-1)).choose (p^h*y+r)) ↔ p^a∣n.choose y := by
   have hi:=Nat.mul_le_mul_left (p^h) hyn
   have le:p^h*y+r≤p^h*n+(p^h-1):=by omega
   rw [Nat.pow_dvd_iff_le_padicValNat pr.ne_one (Nat.choose_ne_zero le),
      Nat.pow_dvd_iff_le_padicValNat pr.ne_one (Nat.choose_ne_zero hyn),low_maximal p fixed h n y r hyn hr]
 calc
  _ = ∑ _r ∈ range (p^h), (if p^a∣n.choose y then 1 else 0 : ℕ) := by
    apply sum_congr rfl
    intro r hr
    by_cases hit:p^a∣n.choose y
    · simp only [if_pos hit,if_pos ((part r (mem_range.mp hr)).mpr hit)]
    · simp only [if_neg hit,if_neg (fun dv=>hit ((part r (mem_range.mp hr)).mp dv))]
  _ = _ := by simp
#print axioms replicate
#print axioms near_full_iff
#print axioms full_characterization
#print axioms no_extra_iff
#print axioms low_relay
#print axioms low_maximal
end Windmill.PascalIslandMath