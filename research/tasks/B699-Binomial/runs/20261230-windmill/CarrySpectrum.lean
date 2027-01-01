import ColexUnrank
import ColexEnvelope
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith

/-! Sparse endpoint certificates for linear inequalities on Boolean shadow profiles. -/
set_option autoImplicit false
namespace Windmill.Carry
open Finset Finset.Colex Windmill.ColexBlocks Windmill.ColexDigits
open Windmill.ColexUnrank Windmill.ColexEnvelope
open scoped FinsetFamily
variable {N : ℕ}

def ends (m r g : ℕ) : ℕ × ℕ := (m.choose r,m.choose (r-g))
def addP (x y : ℕ × ℕ) := (x.1+y.1,x.2+y.2)
def beginP (X : Finset (Fin N)) (g : ℕ) : ℕ × ℕ := (code X 0,code X g)
def ok (a b c : ℚ) (p : ℕ × ℕ) := good a b c p.1 p.2

/-- Check the full endpoint, then lift the tests on the unique partial subblock.
When the remaining target level has rank zero, two endpoints suffice. -/
def cuts (m g : ℕ) (X : Finset (Fin N)) : List (ℕ × ℕ) :=
  if h : X.Nonempty then
    let x := X.max' h
    if X.card ≤ x.val ∧ g<X.card then
      ends m X.card g :: (cuts x.val g (X.erase x)).map (addP (ends x.val X.card g))
    else [ends m X.card g,beginP X g]
  else [ends m X.card g,beginP X g]
termination_by X.card
decreasing_by
  exact card_lt_card (erase_ssubset (max'_mem _ _))

theorem full_mem (m g : ℕ) (X : Finset (Fin N)) : ends m X.card g ∈ cuts m g X := by
  rw [cuts]
  split
  · dsimp only
    split <;> simp
  · simp

theorem cuts_bound (m g : ℕ) (X : Finset (Fin N)) :
    (cuts m g X).length ≤ X.card-g+2 := by
  induction X using Finset.eraseInduction generalizing m with
  | _ X ih =>
    rw [cuts]
    split
    next hn =>
      dsimp only
      split
      next h =>
        obtain ⟨_,hg⟩ := h
        have h' := ih _ (max'_mem X hn) (X.max' hn).val
        rw [card_erase_of_mem (max'_mem X hn)] at h'
        simp only [List.length_cons,List.length_map]
        omega
      next => simp
    next => simp

theorem translate (a b c : ℚ) (x y : ℕ × ℕ) :
    ok a b c (addP x y) ↔ ok a b (c+a*x.2-b*x.1) y := by
  unfold ok good addP
  push_cast
  constructor <;> intro h <;> linarith

theorem before_support (m : ℕ) {X : Finset (Fin N)} (hx : ∀ z ∈ X, z.val<m) :
    before X ⊆ ((univ : Finset (Fin N)).filter (fun z => z.val<m)).powersetCard X.card := by
  intro s hs
  obtain ⟨sc,sl⟩ := mem_before.mp hs
  exact mem_powersetCard.mpr ⟨fun z hz => mem_filter.mpr ⟨mem_univ _, by
    by_cases hm : z ∈ X
    · exact hx z hm
    · obtain ⟨a,ha,_,za⟩ := toColex_le_toColex.mp sl.le hz hm
      exact (Fin.le_iff_val_le_val.mp za).trans_lt (hx a ha)⟩,sc⟩

def ground (N m : ℕ) : Finset (Fin N) := univ.filter fun z => z.val<m
theorem prefix_card {m : ℕ} (hm : m≤N) : (ground N m).card=m := by
  by_cases e : m=N
  · subst m
    simp [ground]
  · let z : Fin N := ⟨m,by omega⟩
    have h : ground N m=Iio z := by ext i;simp [ground,z,Fin.lt_def]
    rw [h,Fin.card_Iio]

private theorem monotone_boundary {X Y : Finset (Fin N)} (r : X.card=Y.card)
    (h : toColex X ≤ toColex Y) : code X 0 ≤ code Y 0 := by
  rw [← before_card,← before_card];apply card_le_card
  intro z hz;exact mem_before.mpr ⟨(mem_before.mp hz).1.trans r,(mem_before.mp hz).2.trans_le h⟩

theorem boundary_order {X Y : Finset (Fin N)} (r : X.card=Y.card) :
    toColex X ≤ toColex Y ↔ code X 0 ≤ code Y 0 := by
  refine ⟨monotone_boundary r,?_⟩
  intro c
  by_contra! opp
  have d := monotone_boundary r.symm opp.le
  have e := unique_boundary r (le_antisymm c d)
  exact opp.ne (congrArg toColex e).symm

theorem full_after {m : ℕ} {X : Finset (Fin N)} (hm : m≤N)
    (hx : ∀ z ∈ X, z.val<m) : code X 0 < m.choose X.card := by
  let A := (ground N m).powersetCard X.card
  have incl : before X ⊆ A := before_support m hx
  have self : X ∈ A := mem_powersetCard.mpr ⟨fun z hz => mem_filter.mpr ⟨mem_univ _,hx _ hz⟩,rfl⟩
  have ssub : before X ⊂ A := Finset.ssubset_iff_subset_ne.mpr ⟨incl,fun eq => by
    rw [←eq] at self;exact (mem_before.mp self).2.false⟩
  have h := card_lt_card ssub
  simpa [A,before_card,card_powersetCard,prefix_card hm] using h

/-- Testing both ends of a run from completed ground lo to completed ground hi
covers every partial level whose largest allowed element lies between them. -/
theorem inside_complete_run {a b c : ℚ} {lo hi g : ℕ} {y : Fin N} {Y : Finset (Fin N)}
    (ha : 0≤a) (hY : ∀ z ∈ Y, z<y) (hg : g≤Y.card) (rlo : Y.card+1≤lo)
    (ly : lo≤y.val) (yh : y.val<hi)
    (low : ok a b c (ends lo (Y.card+1) g)) (high : ok a b c (ends hi (Y.card+1) g)) :
    ok a b c (beginP (insert y Y) g) := by
  have gs : Y.card+1-g=Y.card-g+1 := by omega
  unfold ok ends at low high
  simp only [gs] at low high
  have cone (i : ℕ) (h0 : lo≤i) (h1 : i≤hi) :=
    complete_run ha (Nat.sub_le Y.card g) (by omega : Y.card≤lo) h0 h1 low high
  have start := cone y.val ly yh.le
  have finish := cone (y.val+1) (by omega) (by omega)
  have V : (before Y) ⊆ (Iio y).powersetCard Y.card := below_max hY
  have minor := local_chord (b:=Y.card-g) V (by rw [Fin.card_Iio];omega) (Nat.sub_le ..)
  rw [Fin.card_Iio,before_card,down_before_card Y g hg] at minor
  have width : 0 < y.val.choose Y.card := Nat.choose_pos (by omega)
  have size := card_le_card V
  rw [before_card,card_powersetCard,Fin.card_Iio] at size
  have hi' : good a b c (y.val.choose (Y.card+1)+y.val.choose Y.card)
       (y.val.choose (Y.card-g+1)+y.val.choose (Y.card-g)) := by
    simpa [Nat.choose_succ_succ,Nat.add_comm] using finish
  have z := chord_nat ha width size minor start hi'
  have hgood : Y.card+1≤y.val := by omega
  have leaf : g≤Y.card+1 := by omega
  simpa [ok,beginP,code_insert hY,hgood,leaf,gs] using z


theorem cuts_empty (m g : ℕ) : cuts m g (∅ : Finset (Fin N)) =
    [ends m 0 g,beginP (∅ : Finset (Fin N)) g] := by rw [cuts];simp

theorem cuts_insert {m g : ℕ} {x : Fin N} {X : Finset (Fin N)}
    (hX : ∀ z ∈ X, z < x) :
    cuts m g (insert x X)=
      if X.card+1≤x.val ∧ g<X.card+1 then
        ends m (X.card+1) g :: (cuts x.val g X).map (addP (ends x.val (X.card+1) g))
      else [ends m (X.card+1) g,beginP (insert x X) g] := by
  have nx : x ∉ X := fun h => (hX _ h).false
  have mx : (insert x X).max' (insert_nonempty _ _)=x :=
    (max'_eq_iff _ _ _).mpr ⟨mem_insert_self _ _,fun z hz =>
      (mem_insert.mp hz).elim le_of_eq (fun h => (hX z h).le)⟩
  rw [cuts,dif_pos (insert_nonempty _ _)]
  simp only [mx,card_insert_of_notMem nx,erase_insert nx]

theorem small_support {m : ℕ} {X : Finset (Fin N)}
    (hm : m≤N) (hX : ∀ z ∈ X, z.val<m) : X.card≤m := by
  have s : X ⊆ ground N m := fun z hz => mem_filter.mpr ⟨mem_univ _,hX z hz⟩
  simpa only [prefix_card hm] using card_le_card s

private theorem empty_code {X : Finset (Fin N)} {g : ℕ} (hg : g≤X.card)
    (h0 : code X 0=0) : code X g=0 := by
  have e : before X=∅ := card_eq_zero.mp ((before_card _).trans h0)
  rw [←down_before_card _ _ hg,e];simp [down]

private theorem last_code_one {X : Finset (Fin N)} (h0 : 0<code X 0) : code X X.card=1 := by
  have hn := card_pos.mp ((before_card X).symm ▸ h0)
  have e : down 0 (before X)={∅} := by
    ext y;simp only [mem_down,card_eq_zero,mem_singleton]
    constructor
    · rintro ⟨_,_,_,rfl⟩;rfl
    · rintro rfl;obtain ⟨a,ha⟩ := hn;exact ⟨a,ha,empty_subset _,rfl⟩
  rw [←down_before_card _ _ le_rfl,Nat.sub_self,e,card_singleton]

/-- Starting at the empty family, the ordinary LYM chord suffices. Starting
at a positive rank-zero tail, its shadow stays constant. -/
private theorem stop_branch {m g : ℕ} {X Y : Finset (Fin N)} {a b c : ℚ}
    (hm : m≤N) (hY : ∀ z ∈ Y, z.val<m) (r : Y.card=X.card) (hg : g≤X.card)
    (ha : 0≤a) (hb : 0≤b) (u : code X 0≤code Y 0) (stop : code X 0=0 ∨ g=X.card)
    (beg : ok a b c (beginP X g)) (last : ok a b c (ends m X.card g)) :
    ok a b c (beginP Y g) := by
  by_cases z : code X 0=0
  · have zw := empty_code hg z
    have h0 : good a b c 0 0 := by simpa [ok,beginP,z,zw] using beg
    have base : Y.card≤(ground N m).card := by rw [prefix_card hm];exact small_support hm hY
    have inc := local_chord (V:=ground N m) (b:=Y.card-g) (before_support m hY) base (Nat.sub_le ..)
    rw [prefix_card hm,before_card,down_before_card Y g (r ▸ hg)] at inc
    have full : 0 < m.choose Y.card := Nat.choose_pos (small_support hm hY)
    have li := (full_after hm hY).le
    have lf : good a b c (0+m.choose Y.card) (0+m.choose (Y.card-g)) := by simpa [ok,ends,r] using last
    simpa [ok,beginP] using chord_nat ha full li inc h0 lf
  · have eg := stop.resolve_left z
    have oy : code Y g=1 := by
      rw [eg,←r];exact last_code_one (lt_of_lt_of_le (Nat.pos_of_ne_zero z) u)
    have l : (code Y 0 : ℚ)≤m.choose X.card := by exact_mod_cast r ▸ (full_after hm hY).le
    have lf : 0 ≤ a*(1:ℚ)-b*(m.choose X.card)+c := by simpa [ok,ends,good,eg] using last
    unfold ok beginP good
    simp only [oy,Nat.cast_one]
    linarith [mul_le_mul_of_nonneg_left l hb]



private theorem complete_join (x r g : ℕ) (hg : g≤r) :
    addP (ends x (r+1) g) (ends x r g)=ends (x+1) (r+1) g := by
  have e : r+1-g=r-g+1 := by omega
  simp [addP,ends,e,Nat.choose_succ_succ,Nat.add_comm]

private theorem begin_join {x : Fin N} {X : Finset (Fin N)} {g : ℕ}
    (hX : ∀ z ∈ X, z<x) (top : X.card+1≤x.val) (hg : g≤X.card) :
    addP (ends x.val (X.card+1) g) (beginP X g)=beginP (insert x X) g := by
  simp [beginP,ends,addP,code_insert hX,top,(by omega : g≤X.card+1)]

private theorem cancel_same_le {x : Fin N} {a b : Finset (Fin N)} (ha : x ∉ a) (hb : x ∉ b) :
    toColex (insert x a)≤toColex (insert x b) ↔ toColex a≤toColex b := by
  have z := toColex_sdiff_le_toColex_sdiff
    (singleton_subset_iff.mpr (mem_insert_self x a))
    (singleton_subset_iff.mpr (mem_insert_self x b))
  simpa [sdiff_singleton_eq_erase,ha,hb] using z.symm

/-- Endpoint tests cover every eligible actual boundary, including when the
first incomplete block has empty tail or the tail target rank is zero. -/
theorem cuts_sound (X : Finset (Fin N)) {m g : ℕ} {a b c : ℚ}
    (hm : m≤N) (hX : ∀ z ∈ X, z.val<m) (hg : g≤X.card) (ha : 0≤a) (hb : 0≤b)
    (all : ∀ p ∈ cuts m g X, ok a b c p) :
    ∀ Y : Finset (Fin N), Y.card=X.card → (∀ z ∈ Y, z.val<m) →
      code X 0≤code Y 0 → ok a b c (beginP Y g) := by
  induction X using Finset.induction_on_max generalizing m a b c with
  | empty =>
    rw [cuts_empty] at all
    intro Y yr yv uy
    exact stop_branch hm yv yr hg ha hb uy (Or.inl (by simp [code]))
      (all _ (by simp)) (all _ (by simp))
  | insert x X xlt ih =>
    have xn : x ∉ X := fun h => (xlt _ h).false
    have cardx := card_insert_of_notMem xn
    have xm := hX x (mem_insert_self _ _)
    rw [cuts_insert xlt] at all
    by_cases branch : X.card+1≤x.val ∧ g<X.card+1
    · rw [if_pos branch] at all
      have gx : g≤X.card := by omega
      let pt := ends x.val (X.card+1) g
      have smaller : ∀ p ∈ cuts x.val g X, ok a b (c+a*pt.2-b*pt.1) p := by
        intro p hp
        apply (translate a b c pt p).mp
        exact all _ (List.mem_cons_of_mem _ (List.mem_map.mpr ⟨_,hp,rfl⟩))
      have stop : ok a b c (ends m (X.card+1) g) := all _ (by simp)
      have step : ok a b c (ends (x.val+1) (X.card+1) g) := by
        rw [←complete_join _ _ _ gx]
        exact (translate a b c pt _).mpr (smaller _ (full_mem _ _ _))
      intro Y yr yv uy
      have hn : Y.Nonempty := card_pos.mp (by rw [yr,cardx];omega)
      let y := Y.max' hn
      let Z := Y.erase y
      have ym : y∈Y := max'_mem _ _
      have repr : insert y Z=Y := insert_erase ym
      have zlt : ∀ z ∈ Z, z<y := by
        intro z hz
        obtain ⟨ne,zY⟩ := mem_erase.mp hz
        exact (Y.le_max' z zY).lt_of_ne ne
      have zc : Z.card=X.card := by dsimp [Z];rw [card_erase_of_mem ym,yr,cardx];omega
      have rel := (boundary_order yr.symm).mpr uy
      have xy : x≤y := forall_le_mono rel (fun q hq => Y.le_max' q hq) x (mem_insert_self x X)
      rcases xy.eq_or_lt with E|L
      · have repl : insert x Z=Y := E ▸ repr
        have nz : x ∉ Z := E ▸ (notMem_erase y Y)
        have zl : ∀ z ∈ Z, z<x := E ▸ zlt
        rw [←repl] at rel
        have zz := (cancel_same_le xn nz).mp rel
        have U := ih (m:=x.val) (a:=a) (b:=b) (c:=c+a*pt.2-b*pt.1)
          x.isLt.le (fun z hz => xlt z hz) gx ha hb smaller Z zc (fun z hz => zl z hz)
          ((boundary_order zc.symm).mp zz)
        have lifted := (translate a b c pt _).mpr U
        have rZ : Z.card+1≤x.val := zc ▸ branch.1
        have gZ : g≤Z.card := zc ▸ gx
        have pj : addP pt (beginP Z g)=beginP (insert x Z) g := by
          dsimp only [pt];rw [←zc];exact begin_join zl rZ gZ
        rw [pj,repl] at lifted
        exact lifted
      · have low : ok a b c (ends (x.val+1) (Z.card+1) g) := zc ▸ step
        have hi : ok a b c (ends m (Z.card+1) g) := zc ▸ stop
        have jt := inside_complete_run ha zlt (zc ▸ gx) (by omega : Z.card+1≤x.val+1)
          (by exact L : x.val+1≤y.val) (yv y ym) low hi
        simpa [repr] using jt
    · rw [if_neg branch] at all
      have stop : code (insert x X) 0=0 ∨ g=(insert x X).card := by
        by_cases q : g<X.card+1
        · have bad : x.val<X.card+1 := by omega
          have supp : ∀ z ∈ insert x X, z.val<x.val+1 := by
            intro z hz
            rcases mem_insert.mp hz with e|mem
            · subst z;omega
            · exact lt_trans (xlt z mem) (Nat.lt_succ_self _)
          have param : x.val+1≤N := x.isLt
          have rle := small_support param supp
          have rc : (insert x X).card=x.val+1 := by rw [cardx] at *;omega
          have z := full_after param supp
          rw [rc,Nat.choose_self] at z
          exact Or.inl (by omega)
        · exact Or.inr (le_antisymm hg (by rw [cardx];omega))
      intro Y yr ys uy
      exact stop_branch hm ys yr hg ha hb uy stop (all _ (by simp)) (by rw [cardx];exact all _ (by simp))

#print axioms cuts_bound
#print axioms cuts_sound


theorem down_complete {V : Finset (Fin N)} {r b : ℕ} (hb : b≤r) (hr : r≤V.card) :
    down b (V.powersetCard r)=V.powersetCard b := by
  ext y
  constructor
  · intro hy;obtain ⟨X,hX,ys,yc⟩ := mem_down.mp hy
    exact mem_powersetCard.mpr ⟨ys.trans (mem_powersetCard.mp hX).1,yc⟩
  · intro hy;obtain ⟨ys,yc⟩ := mem_powersetCard.mp hy
    obtain ⟨X,yx,xs,xc⟩ := exists_subsuperset_card_eq ys (yc ▸ hb) hr
    exact mem_down.mpr ⟨X,mem_powersetCard.mpr ⟨xs,xc⟩,yx,yc⟩

/-- This pair arises from an eligible family in the initial segment of the ground. -/
def Realizes (X : Finset (Fin N)) (m g : ℕ) (p : ℕ × ℕ) : Prop :=
    code X 0≤p.1 ∧ ∃ T ⊆ (ground N m).powersetCard X.card,
      T.card=p.1 ∧ (down (X.card-g) T).card=p.2

private theorem realize_full {X : Finset (Fin N)} {m g : ℕ}
    (hm : m≤N) (hX : ∀ z ∈ X, z.val<m) :
    Realizes X m g (ends m X.card g) := by
  refine ⟨(full_after hm hX).le,(ground N m).powersetCard X.card,Subset.rfl,?_,?_⟩
  · simp [ends,prefix_card hm]
  · have sm := small_support hm hX
    rw [down_complete (Nat.sub_le _ _) (by rwa [prefix_card hm]),card_powersetCard,prefix_card hm];rfl

private theorem realize_begin {X : Finset (Fin N)} {m g : ℕ}
    (hX : ∀ z ∈ X, z.val<m) (hg : g≤X.card) : Realizes X m g (beginP X g) :=
  ⟨le_rfl,before X,before_support m hX,before_card X,down_before_card X g hg⟩

private theorem realize_lift {m g : ℕ} {x : Fin N} {X : Finset (Fin N)} {p : ℕ × ℕ}
    (hX : ∀ z ∈ X, z<x) (xm : x.val<m) (hr : X.card+1≤x.val) (hg : g≤X.card)
    (h : Realizes X x.val g p) :
    Realizes (insert x X) m g (addP (ends x.val (X.card+1) g) p) := by
  have e : ground N x.val=Iio x := by ext z;simp only [ground,mem_filter,mem_univ,true_and,mem_Iio];rfl
  have nx : x ∉ X := fun h => (hX _ h).false
  have xv : x ∉ Iio x := by simp
  have vs : Iio x ⊆ ground N m := fun z hz =>
    mem_filter.mpr ⟨mem_univ _,(Fin.lt_def.mp (show z<x from mem_Iio.mp hz)).trans xm⟩
  obtain ⟨st,T,ts,tc,tw⟩ := h
  rw [e] at ts
  have supp z hz := (mem_powersetCard.mp (ts (show z ∈ T from hz))).1
  have rc : (insert x X).card=X.card+1 := card_insert_of_notMem nx
  have shift : X.card+1-g=X.card-g+1 := by omega
  refine ⟨?_,block x (Iio x) X.card T,?_,?_,?_⟩
  · simpa [code_insert hX,hr,addP,ends] using Nat.add_le_add_left st (x.val.choose (X.card+1))
  · intro z hz
    rw [rc]
    rcases mem_union.mp hz with hz|hz
    · obtain ⟨zs,zc⟩ := mem_powersetCard.mp hz
      exact mem_powersetCard.mpr ⟨zs.trans vs,zc⟩
    · obtain ⟨c,hc,rfl⟩ := mem_image.mp hz
      obtain ⟨cs,cc⟩ := mem_powersetCard.mp (ts hc)
      have xc : x∉c := fun h => xv (cs h)
      exact mem_powersetCard.mpr ⟨insert_subset (mem_filter.mpr ⟨mem_univ _,xm⟩) (cs.trans vs),
        by rw [card_insert_of_notMem xc,cc]⟩
  · rw [block_card xv supp,Fin.card_Iio,tc];rfl
  · rw [rc,shift,down_block xv ts (Nat.sub_le _ _) (by rwa [Fin.card_Iio]),block_card xv,Fin.card_Iio,tw]
    · simp [addP,ends,shift]
    · intro a ha
      obtain ⟨c,hc,ac,_⟩ := mem_down.mp ha
      exact ac.trans (supp c hc)

theorem cuts_realized (X : Finset (Fin N)) {m g : ℕ}
    (hm : m≤N) (hX : ∀ z ∈ X, z.val<m) (hg : g≤X.card) :
    ∀ p ∈ cuts m g X, Realizes X m g p := by
  induction X using Finset.induction_on_max generalizing m with
  | empty =>
    rw [cuts_empty]
    intro p hp
    simp only [List.mem_cons,List.not_mem_nil,or_false] at hp
    rcases hp with rfl|rfl
    · exact realize_full hm hX
    · exact realize_begin hX hg
  | insert x X xlt ih =>
    have xn : x∉X := fun h => (xlt _ h).false
    have rc := card_insert_of_notMem xn
    have xm := hX x (mem_insert_self _ _)
    rw [cuts_insert xlt]
    split
    next branch =>
      intro p hp
      rcases List.mem_cons.mp hp with rfl|hp
      · rw [←rc];exact realize_full hm hX
      · obtain ⟨q,hq,rfl⟩ := List.mem_map.mp hp
        have gp : g≤X.card := by omega
        exact realize_lift xlt xm branch.1 gp (ih x.isLt.le (fun z hz => xlt z hz) gp _ hq)
    next =>
      intro p hp
      simp only [List.mem_cons,List.not_mem_nil,or_false] at hp
      rcases hp with rfl|rfl
      · rw [←rc];exact realize_full hm hX
      · exact realize_begin hX hg

/-- All affine support tests of nonnegative weights reduce exactly to the
sparse carry list, including the full endpoint. Each rejected test has an
actual family of the eligible size, not merely a numerical pair. -/
theorem sparse_criterion (X : Finset (Fin N)) {g : ℕ} {a b c : ℚ}
    (hg : g≤X.card) (ha : 0≤a) (hb : 0≤b) :
    (∀ T : Finset (Finset (Fin N)), (T : Set (Finset (Fin N))).Sized X.card →
      code X 0≤T.card → good a b c T.card (∂^[g] T).card) ↔
    ∀ p ∈ cuts N g X, ok a b c p := by
  have allx : ∀ z ∈ X, z.val<N := fun z _ => z.isLt
  constructor
  · intro all p hp
    obtain ⟨sc,T,ts,tc,tw⟩ := cuts_realized X le_rfl allx hg _ hp
    have tr : (T : Set (Finset (Fin N))).Sized X.card := fun _ hm => (mem_powersetCard.mp (ts hm)).2
    rw [down_eq_iterated tr hg] at tw
    have res := all T tr (tc ▸ sc)
    simpa only [ok,tc,tw] using res
  · intro checks T tr ts
    let S := (univ : Finset (Fin N)).powersetCard X.card
    have supp : T ⊆ S := fun z hz => mem_powersetCard.mpr ⟨subset_univ _,tr hz⟩
    have tot : S.card=N.choose X.card := by simp [S]
    rcases (card_le_card supp).eq_or_lt with eq|lt
    · have isfull : T=S := eq_of_subset_of_card_le supp eq.ge
      have rle : X.card≤(univ : Finset (Fin N)).card := card_le_card (subset_univ X)
      have F := checks _ (full_mem _ _ _)
      rw [←down_eq_iterated tr hg,isfull]
      simpa only [S,down_complete (Nat.sub_le _ _) rle,card_powersetCard,card_univ,Fintype.card_fin,ok,ends] using F
    · rw [tot] at lt
      obtain ⟨Y,yr,yc⟩ := exists_boundary lt
      have y0 := cuts_sound X le_rfl allx hg ha hb checks Y yr (fun z _ => z.isLt) (yc ▸ ts)
      have cmp := numeric_KK Y (yr ▸ tr) (yr ▸ hg) (le_of_eq yc)
      unfold ok beginP good at y0
      change 0 ≤ a*(((∂^[g] T).card):ℚ)-b*T.card+c
      simp only [yc] at y0
      have leq : (code Y g:ℚ)≤(∂^[g] T).card := by exact_mod_cast cmp
      linarith [mul_le_mul_of_nonneg_left leq ha]

#print axioms cuts_realized
#print axioms sparse_criterion


/-- Structurally recursive, evaluable copy of the well-founded certificate.
Enough fuel is the size of the initial boundary face. -/
def cutFuel : (h m g : ℕ) → (X : Finset (Fin N)) → List (ℕ × ℕ)
  | 0,m,g,X => [ends m X.card g,beginP X g]
  | h+1,m,g,X =>
    if ne : X.Nonempty then
      let x := X.max' ne
      if X.card ≤ x.val ∧ g<X.card then
       ends m X.card g :: (cutFuel h x.val g (X.erase x)).map (addP (ends x.val X.card g))
      else [ends m X.card g,beginP X g]
    else [ends m X.card g,beginP X g]

theorem cutFuel_eq {h : ℕ} (m g : ℕ) (X : Finset (Fin N)) (hx : X.card≤h) :
    cutFuel h m g X=cuts m g X := by
  induction h generalizing m X with
  | zero =>
    have e : X=∅ := card_eq_zero.mp (by omega)
    subst X
    rw [cutFuel,cuts_empty];rfl
  | succ h ih =>
    rw [cutFuel,cuts]
    split
    next hn =>
      dsimp only
      split
      next _ =>
        rw [ih]
        rw [card_erase_of_mem (max'_mem _ _)];omega
      next _ => rfl
    next _ => rfl

end Windmill.Carry
