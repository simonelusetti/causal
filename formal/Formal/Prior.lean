import Formal.Joint
import Formal.Distinctions

/-!
# Priors (meaning.formal: D17, C13, C14, C15)
-/

open Finset Function

namespace Formal

noncomputable section

section Corpus

variable {P V : Type*} [Fintype P] [DecidableEq P] [Fintype V] [DecidableEq V]

/-- D17: the corpus prior for a law `ω` on sentences. -/
def corpusPrior (C : Conditionals P V) (r : P) (ω : (P → V) → ℝ) (v : V) : ℝ :=
  ∑ y, ω y * C.f r y v

/-- C13: the corpus prior is positive. -/
theorem corpusPrior_pos (C : Conditionals P V) (r : P) {ω : (P → V) → ℝ}
    (h0 : ∀ y, 0 ≤ ω y) (h1 : ∑ y, ω y = 1) (v : V) : 0 < corpusPrior C r ω v := by
  obtain ⟨y, -, hy⟩ := Finset.exists_ne_zero_of_sum_ne_zero (s := Finset.univ) (f := ω)
    (by rw [h1]; exact one_ne_zero)
  unfold corpusPrior
  exact Finset.sum_pos' (fun y' _ => mul_nonneg (h0 y') (C.pos r y' v).le)
    ⟨y, Finset.mem_univ y, mul_pos (lt_of_le_of_ne (h0 y) (Ne.symm hy)) (C.pos r y v)⟩

/-- C13: the corpus prior sums to one. -/
theorem corpusPrior_sum (C : Conditionals P V) (r : P) {ω : (P → V) → ℝ}
    (h1 : ∑ y, ω y = 1) : ∑ v, corpusPrior C r ω v = 1 := by
  unfold corpusPrior
  rw [Finset.sum_comm]
  simp_rw [← Finset.mul_sum, C.sum_one, mul_one]
  exact h1

/-- C14: the corpus prior of a compatible joint is the receiver's (unnormalised) marginal. -/
theorem corpusPrior_joint [Nonempty V] {C : Conditionals P V} {J : Joint P V}
    (hc : Compatible C J) (r : P) (v : V) :
    corpusPrior C r J.p v = ∑ y, if y r = v then J.p y else 0 := by
  have h := sum_mul_condSite J r v (fun _ => (1 : ℝ)) (fun _ _ => rfl)
  simp only [one_mul] at h
  rw [← h]
  unfold corpusPrior
  exact Finset.sum_congr rfl (fun y _ => by rw [hc r y v])

end Corpus

section Shift

variable {K : Type*} [Fintype K]

/-- C15: the fixed functions with one more function `δ / B`, at constant rate 1. -/
def FixedFunctions.extend {m : ℕ} (F : FixedFunctions K m) (δ : K → ℝ) :
    FixedFunctions K (m + 1) where
  φ := Fin.snoc (α := fun _ => K → ℝ) F.φ (fun x => δ x / F.B)
  r := Fin.snoc (α := fun _ => ℕ → ℝ) F.r (fun _ => 1)
  B := F.B
  η := F.η
  r_anti := by
    intro i
    induction i using Fin.lastCases with
    | last => simp only [Fin.snoc_last]; exact antitone_const
    | cast j => simp only [Fin.snoc_castSucc]; exact F.r_anti j
  B_nonneg := F.B_nonneg

/-- C15 (i): shifting a meaning vector by a fixed `δ` keeps A3 with the extended functions. -/
theorem represents_extend {m : ℕ} (F : FixedFunctions K m) (hB : 0 < F.B) {mc : K → ℝ}
    {c : ℕ} (h : Represents F mc c) (δ : K → ℝ) :
    Represents (F.extend δ) (fun x => mc x + δ x) c := by
  obtain ⟨a, b, e, hrep, ha, he⟩ := h
  refine ⟨Fin.snoc (α := fun _ => ℝ) a F.B, b, e, fun x => ?_, fun i => ?_, he⟩
  · change mc x + δ x = ∑ i, Fin.snoc (α := fun _ => ℝ) a F.B i
        * Fin.snoc (α := fun _ => K → ℝ) F.φ (fun x => δ x / F.B) i x + b + e x
    rw [Fin.sum_univ_castSucc]
    simp only [Fin.snoc_castSucc, Fin.snoc_last]
    have hB0 : F.B ≠ 0 := hB.ne'
    have hδ : F.B * (δ x / F.B) = δ x := by field_simp
    rw [hδ, hrep x]
    ring
  · change |Fin.snoc (α := fun _ => ℝ) a F.B i|
        ≤ F.B * Fin.snoc (α := fun _ => ℕ → ℝ) F.r (fun _ => 1) i c
    induction i using Fin.lastCases with
    | last => simp only [Fin.snoc_last]; rw [abs_of_pos hB, mul_one]
    | cast j => simp only [Fin.snoc_castSucc]; exact ha j

/-- C15 (iii). The enlarged radius is an ordinary norm bound even when it
lies outside the small-effect regime. -/
theorem shift_radius {mc δ : K → ℝ} {κ d : ℝ}
    (hm : ∀ x, |mc x| ≤ κ) (hd : ∀ x, |δ x| ≤ d) (x : K) :
    |mc x + δ x| ≤ κ + d :=
  (abs_add_le _ _).trans (add_le_add (hm x) (hd x))

end Shift

end

end Formal
