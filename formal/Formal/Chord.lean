import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Fintype.Pi

/-!
# The chord (meaning.formal: D1, D2, D6–D9, C5)

Finite vocabulary `V`, finite set of positions `P`. Everything is a finite sum.
The rule (one-sweep kernel and the kernel up to the receiver's visit) is an input
that receives only chain states, never the observed sentence.
-/

open Finset

namespace Formal

variable {P V : Type*} [Fintype P] [DecidableEq P] [Fintype V] [DecidableEq V]

/-- Two sentences agree on a set of positions. -/
def AgreeOn (S : Finset P) (x y : P → V) : Prop := ∀ k ∈ S, x k = y k

theorem AgreeOn.trans' {S : Finset P} {a b c : P → V} (h1 : AgreeOn S a b)
    (h2 : AgreeOn S b c) : AgreeOn S a c :=
  fun k hk => (h1 k hk).trans (h2 k hk)

/-- D2: single-site conditionals with their basic properties (positive, normalised,
independent of the masked position's own value). -/
structure Conditionals (P V : Type*) [Fintype V] where
  f : P → (P → V) → V → ℝ
  local' : ∀ k (x y : P → V), (∀ j, j ≠ k → x j = y j) → f k x = f k y
  pos : ∀ k x v, 0 < f k x v
  sum_one : ∀ k x, ∑ v, f k x v = 1

/-- D6: a redraw rule, given as kernels on chain states. `K S` is one sweep with clipped set
`S`; `Kpre S` is the part of a sweep before the receiver's visit (averaged over orders). -/
structure Rule (P V : Type*) where
  K : Finset P → (P → V) → (P → V) → ℝ
  Kpre : Finset P → (P → V) → (P → V) → ℝ

/-- A kernel that sums to one and only moves positions outside `S`. -/
def KeepsAndSums (S : Finset P) (Q : (P → V) → (P → V) → ℝ) : Prop :=
  (∀ y, ∑ y', Q y y' = 1) ∧ (∀ y y', Q y y' ≠ 0 → AgreeOn S y' y)

/-- What C5 (ii) needs of a rule: both kernels sum to one and keep clipped positions. -/
structure Rule.Valid (R : Rule P V) : Prop where
  K_ok : ∀ S, KeepsAndSums S (R.K S)
  Kpre_ok : ∀ S, KeepsAndSums S (R.Kpre S)

/-- Both kernels are nonnegative. Kept apart from `Rule.Valid`, which C5 (i)–(ii) need alone. -/
structure Rule.Nonneg (R : Rule P V) : Prop where
  K_nonneg : ∀ S y y', 0 ≤ R.K S y y'
  Kpre_nonneg : ∀ S y y', 0 ≤ R.Kpre S y y'

/-- D7: the start. Clipped positions hold their observed values; free positions are
independent uniform draws. -/
noncomputable def start (S : Finset P) (x : P → V) (y : P → V) : ℝ :=
  ∏ k, if k ∈ S then (if y k = x k then 1 else 0) else (Fintype.card V : ℝ)⁻¹

/-- Law of the chain state after `t` sweeps. -/
noncomputable def law (R : Rule P V) (S : Finset P) (x : P → V) : ℕ → (P → V) → ℝ
  | 0 => start S x
  | t + 1 => fun y' => ∑ y, law R S x t y * R.K S y y'

/-- D8: the readout in sweep `t+1`: the receiver's prediction at its visit. -/
noncomputable def readout (C : Conditionals P V) (R : Rule P V) (r : P) (S : Finset P)
    (x : P → V) (t : ℕ) (v : V) : ℝ :=
  ∑ y, (∑ z, law R S x t z * R.Kpre S z y) * C.f r y v

/-- D9: the chord distribution on a window `W` of sweeps. -/
noncomputable def chord (C : Conditionals P V) (R : Rule P V) (r : P) (S : Finset P)
    (x : P → V) (W : Finset ℕ) (v : V) : ℝ :=
  (W.card : ℝ)⁻¹ * ∑ t ∈ W, readout C R r S x t v

/-! ## C5 (i): the chord depends on the sentence only through the clipped words -/

theorem start_congr {S : Finset P} {x x' : P → V} (h : AgreeOn S x x') :
    start S x = start S x' := by
  funext y
  unfold start
  refine Finset.prod_congr rfl (fun k _ => ?_)
  by_cases hk : k ∈ S
  · simp [hk, h k hk]
  · simp [hk]

theorem law_congr (R : Rule P V) {S : Finset P} {x x' : P → V} (h : AgreeOn S x x') :
    ∀ t, law R S x t = law R S x' t
  | 0 => start_congr h
  | t + 1 => by
      funext y'
      simp only [law, law_congr R h t]

theorem readout_congr (C : Conditionals P V) (R : Rule P V) (r : P) {S : Finset P}
    {x x' : P → V} (h : AgreeOn S x x') (t : ℕ) :
    readout C R r S x t = readout C R r S x' t := by
  funext v
  simp only [readout, law_congr R h t]

/-- C5 (i). -/
theorem chord_congr (C : Conditionals P V) (R : Rule P V) (r : P) {S : Finset P}
    {x x' : P → V} (h : AgreeOn S x x') (W : Finset ℕ) :
    chord C R r S x W = chord C R r S x' W := by
  funext v
  simp only [chord, readout_congr C R r h]

/-- C5 (i), receiver form: changing only the observed receiver changes no chord. -/
theorem chord_indep_receiver (C : Conditionals P V) (R : Rule P V) (r : P) {S : Finset P}
    (hr : r ∉ S) {x x' : P → V} (hx : ∀ j, j ≠ r → x j = x' j) (W : Finset ℕ) :
    chord C R r S x W = chord C R r S x' W :=
  chord_congr C R r (fun k hk => hx k (fun hkr => hr (hkr ▸ hk))) W

/-! ## C5 (ii): with every context position clipped, the chord is the masked prediction -/

/-- A law concentrated on sentences agreeing with `x` on `S`, with total mass one. -/
def Concentrated (S : Finset P) (x : P → V) (μ : (P → V) → ℝ) : Prop :=
  (∀ y, μ y ≠ 0 → AgreeOn S y x) ∧ ∑ y, μ y = 1

theorem start_mass [Nonempty V] (S : Finset P) (x : P → V) : ∑ y, start S x y = 1 := by
  unfold start
  have h := Fintype.prod_sum (fun k (v : V) =>
    if k ∈ S then (if v = x k then (1 : ℝ) else 0) else (Fintype.card V : ℝ)⁻¹)
  rw [← h]
  apply Finset.prod_eq_one
  intro k _
  by_cases hk : k ∈ S
  · simp [hk]
  · simp [hk, Finset.card_univ]

theorem start_concentrated [Nonempty V] (S : Finset P) (x : P → V) :
    Concentrated S x (start S x) := by
  refine ⟨fun y hy => ?_, start_mass S x⟩
  intro k hk
  by_contra hne
  apply hy
  unfold start
  exact Finset.prod_eq_zero (Finset.mem_univ k) (by simp [hk, hne])

theorem concentrated_step {S : Finset P} {x : P → V} {μ : (P → V) → ℝ}
    {Q : (P → V) → (P → V) → ℝ} (hμ : Concentrated S x μ) (hQ : KeepsAndSums S Q) :
    Concentrated S x (fun y' => ∑ y, μ y * Q y y') := by
  refine ⟨fun y' hy' => ?_, ?_⟩
  · obtain ⟨y, -, hy⟩ := Finset.exists_ne_zero_of_sum_ne_zero hy'
    exact (hQ.2 y y' (right_ne_zero_of_mul hy)).trans' (hμ.1 y (left_ne_zero_of_mul hy))
  · rw [Finset.sum_comm]
    simp_rw [← Finset.mul_sum, hQ.1, mul_one]
    exact hμ.2

theorem law_concentrated [Nonempty V] {R : Rule P V} (hR : R.Valid) (S : Finset P)
    (x : P → V) : ∀ t, Concentrated S x (law R S x t)
  | 0 => start_concentrated S x
  | t + 1 => concentrated_step (law_concentrated hR S x t) (hR.K_ok S)

theorem readout_all [Nonempty V] (C : Conditionals P V) {R : Rule P V} (hR : R.Valid)
    (r : P) (x : P → V) (t : ℕ) (v : V) :
    readout C R r (univ.erase r) x t v = C.f r x v := by
  have hν := concentrated_step (law_concentrated hR (univ.erase r) x t)
    (hR.Kpre_ok (univ.erase r))
  have hm : ∑ y, ∑ z, law R (univ.erase r) x t z * R.Kpre (univ.erase r) z y = 1 := hν.2
  unfold readout
  have key : ∀ y, (∑ z, law R (univ.erase r) x t z * R.Kpre (univ.erase r) z y) * C.f r y v
      = (∑ z, law R (univ.erase r) x t z * R.Kpre (univ.erase r) z y) * C.f r x v := by
    intro y
    by_cases h0 : (∑ z, law R (univ.erase r) x t z * R.Kpre (univ.erase r) z y) = 0
    · simp [h0]
    · have hag : AgreeOn (univ.erase r) y x := hν.1 y h0
      rw [C.local' r y x (fun j hj => hag j (Finset.mem_erase.mpr ⟨hj, Finset.mem_univ j⟩))]
  rw [Finset.sum_congr rfl (fun y _ => key y), ← Finset.sum_mul, hm, one_mul]

/-- C5 (ii). -/
theorem chord_all [Nonempty V] (C : Conditionals P V) {R : Rule P V} (hR : R.Valid)
    (r : P) (x : P → V) {W : Finset ℕ} (hW : W.Nonempty) (v : V) :
    chord C R r (univ.erase r) x W v = C.f r x v := by
  unfold chord
  simp_rw [readout_all C hR r x]
  rw [Finset.sum_const, nsmul_eq_mul, ← mul_assoc,
    inv_mul_cancel₀ (Nat.cast_ne_zero.mpr hW.card_pos.ne'), one_mul]

/-! ## C5 (iii): the chord is positive -/

theorem law_nonneg {R : Rule P V} (hN : R.Nonneg) (S : Finset P) (x : P → V) :
    ∀ t y, 0 ≤ law R S x t y
  | 0, y => by
      change 0 ≤ start S x y
      unfold start
      exact Finset.prod_nonneg (fun k _ => by split_ifs <;> positivity)
  | t + 1, y => by
      change 0 ≤ ∑ z, law R S x t z * R.K S z y
      exact Finset.sum_nonneg (fun z _ => mul_nonneg (law_nonneg hN S x t z) (hN.K_nonneg S z y))

theorem readout_pos [Nonempty V] (C : Conditionals P V) {R : Rule P V} (hR : R.Valid)
    (hN : R.Nonneg) (r : P) (S : Finset P) (x : P → V) (t : ℕ) (v : V) :
    0 < readout C R r S x t v := by
  have hν0 : ∀ y, 0 ≤ ∑ z, law R S x t z * R.Kpre S z y := fun y =>
    Finset.sum_nonneg (fun z _ => mul_nonneg (law_nonneg hN S x t z) (hN.Kpre_nonneg S z y))
  have hν1 : ∑ y, ∑ z, law R S x t z * R.Kpre S z y = 1 :=
    (concentrated_step (law_concentrated hR S x t) (hR.Kpre_ok S)).2
  obtain ⟨y, -, hy⟩ := Finset.exists_ne_zero_of_sum_ne_zero (s := Finset.univ)
    (f := fun y => ∑ z, law R S x t z * R.Kpre S z y) (by rw [hν1]; exact one_ne_zero)
  unfold readout
  exact Finset.sum_pos' (fun y' _ => mul_nonneg (hν0 y') (C.pos r y' v).le)
    ⟨y, Finset.mem_univ y, mul_pos (lt_of_le_of_ne (hν0 y) (Ne.symm hy)) (C.pos r y v)⟩

/-- C5 (iii). -/
theorem chord_pos [Nonempty V] (C : Conditionals P V) {R : Rule P V} (hR : R.Valid)
    (hN : R.Nonneg) (r : P) (S : Finset P) (x : P → V) {W : Finset ℕ} (hW : W.Nonempty) (v : V) :
    0 < chord C R r S x W v := by
  unfold chord
  exact mul_pos (inv_pos.mpr (Nat.cast_pos.mpr hW.card_pos))
    (Finset.sum_pos (fun t _ => readout_pos C hR hN r S x t v) hW)

end Formal
