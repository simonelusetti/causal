import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# Fixed functions and what follows from them (meaning.formal: A3, D16, C9, C10)

`K` is the candidate set; a meaning vector is a function `K → ℝ`.
-/

open Finset

namespace Formal

noncomputable section

variable {K : Type*} [Fintype K]

/-- A3, the data: functions `φ i`, non-increasing rates `r i`, constants `B`, `η`. -/
structure FixedFunctions (K : Type*) (m : ℕ) where
  φ : Fin m → K → ℝ
  r : Fin m → ℕ → ℝ
  B : ℝ
  η : ℝ
  r_anti : ∀ i, Antitone (r i)
  B_nonneg : 0 ≤ B

/-- A3, the claim about one meaning vector at reach `c`. -/
def Represents {m : ℕ} (F : FixedFunctions K m) (mc : K → ℝ) (c : ℕ) : Prop :=
  ∃ (a : Fin m → ℝ) (b : ℝ) (e : K → ℝ),
    (∀ x, mc x = ∑ i, a i * F.φ i x + b + e x) ∧
    (∀ i, |a i| ≤ F.B * F.r i c) ∧ (∀ x, |e x| ≤ F.η)

/-- D16: the live set at reach `c` for threshold `ε`. -/
def live {m : ℕ} (F : FixedFunctions K m) (ε : ℝ) (c : ℕ) : Finset (Fin m) :=
  univ.filter (fun i => ε < F.B * F.r i c)

/-- The constant function and the live functions. -/
def liveFamily {m : ℕ} (F : FixedFunctions K m) (ε : ℝ) (c : ℕ) :
    Option (live F ε c) → (K → ℝ)
  | none => fun _ => 1
  | some i => F.φ i

/-- The span of the constant and the live functions. -/
def liveSpan {m : ℕ} (F : FixedFunctions K m) (ε : ℝ) (c : ℕ) : Submodule ℝ (K → ℝ) :=
  Submodule.span ℝ (Set.range (liveFamily F ε c))

/-- C9 (ii): live sets only shrink as the reach grows. -/
theorem live_antitone {m : ℕ} (F : FixedFunctions K m) (ε : ℝ) {c c' : ℕ} (h : c ≤ c') :
    live F ε c' ⊆ live F ε c := by
  intro i hi
  simp only [live, Finset.mem_filter, Finset.mem_univ, true_and] at hi ⊢
  exact lt_of_lt_of_le hi (mul_le_mul_of_nonneg_left (F.r_anti i h) F.B_nonneg)

/-- C9 (i): meaning is within `η + ε Σ_dead M i` of the live span. -/
theorem near_liveSpan {m : ℕ} (F : FixedFunctions K m) {ε : ℝ} (hε : 0 ≤ ε)
    (M : Fin m → ℝ) (hM : ∀ i x, |F.φ i x| ≤ M i) {mc : K → ℝ} {c : ℕ}
    (h : Represents F mc c) :
    ∃ u ∈ liveSpan F ε c, ∀ x, |mc x - u x| ≤ F.η + ε * ∑ i ∈ (live F ε c)ᶜ, M i := by
  obtain ⟨a, b, e, hrep, ha, he⟩ := h
  set L := live F ε c with hL
  set u : K → ℝ := (∑ i ∈ L.attach, a i • F.φ i) + b • (fun _ => (1 : ℝ)) with hu
  refine ⟨u, ?_, ?_⟩
  · refine Submodule.add_mem _ (Submodule.sum_mem _ (fun i _ => ?_)) ?_
    · exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨some i, rfl⟩)
    · exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨none, rfl⟩)
  · intro x
    have hsum : (∑ i ∈ L.attach, a i * F.φ i x) = ∑ i ∈ L, a i * F.φ i x :=
      Finset.sum_attach L (fun i => a i * F.φ i x)
    have hx : mc x - u x = (∑ i ∈ Lᶜ, a i * F.φ i x) + e x := by
      simp only [hu, Pi.add_apply, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, mul_one]
      rw [hsum, hrep x, ← Finset.sum_add_sum_compl L (fun i => a i * F.φ i x)]
      ring
    rw [hx]
    have hdead : ∀ i ∈ Lᶜ, |a i * F.φ i x| ≤ ε * M i := by
      intro i hi
      have hnot : ¬ (ε < F.B * F.r i c) := by
        intro hlt
        exact (Finset.mem_compl.mp hi) (by simp [hL, live, hlt])
      have hai : |a i| ≤ ε := (ha i).trans (not_lt.mp hnot)
      rw [abs_mul]
      exact mul_le_mul hai (hM i x) (abs_nonneg _) hε
    calc |(∑ i ∈ Lᶜ, a i * F.φ i x) + e x|
        ≤ |∑ i ∈ Lᶜ, a i * F.φ i x| + |e x| := abs_add_le _ _
      _ ≤ (∑ i ∈ Lᶜ, |a i * F.φ i x|) + F.η :=
          add_le_add (Finset.abs_sum_le_sum_abs _ _) (he x)
      _ ≤ (∑ i ∈ Lᶜ, ε * M i) + F.η := add_le_add (Finset.sum_le_sum hdead) le_rfl
      _ = F.η + ε * ∑ i ∈ Lᶜ, M i := by rw [Finset.mul_sum]; ring

/-- C9 (iii): modulo the live span, form equals the whole update, up to the same bound. -/
theorem form_mod_liveSpan {m : ℕ} (F : FixedFunctions K m) {ε : ℝ} (hε : 0 ≤ ε)
    (M : Fin m → ℝ) (hM : ∀ i x, |F.φ i x| ≤ M i) {mc : K → ℝ} {c : ℕ}
    (h : Represents F mc c) (I : K → ℝ) :
    ∃ u ∈ liveSpan F ε c, ∀ x, |(I x - mc x) - (I x - u x)|
      ≤ F.η + ε * ∑ i ∈ (live F ε c)ᶜ, M i := by
  obtain ⟨u, hu, hb⟩ := near_liveSpan F hε M hM h
  refine ⟨u, hu, fun x => ?_⟩
  have : (I x - mc x) - (I x - u x) = -(mc x - u x) := by ring
  rw [this, abs_neg]
  exact hb x

/-- C10 (nesting): the live span at a larger reach lies inside the live span at a smaller one. -/
theorem liveSpan_mono {m : ℕ} (F : FixedFunctions K m) (ε : ℝ) {c c' : ℕ} (h : c ≤ c') :
    liveSpan F ε c' ≤ liveSpan F ε c := by
  apply Submodule.span_le.mpr
  rintro _ ⟨o, rfl⟩
  cases o with
  | none => exact Submodule.subset_span ⟨none, rfl⟩
  | some i =>
      exact Submodule.subset_span ⟨some ⟨i.1, live_antitone F ε h i.2⟩, rfl⟩

/-- C10 (dimension): the live span has dimension at most one plus the number of live
functions. -/
theorem finrank_liveSpan_le {m : ℕ} (F : FixedFunctions K m) (ε : ℝ) (c : ℕ) :
    Module.finrank ℝ (liveSpan F ε c) ≤ (live F ε c).card + 1 := by
  have h := finrank_range_le_card (R := ℝ) (liveFamily F ε c)
  rw [Fintype.card_option, Fintype.card_coe] at h
  exact h

/-- C10. One common span works for any family of represented columns, with each
column's own error bound. No relation between fitted principal components is assumed. -/
theorem grid_liveSpan {m : ℕ} (F : FixedFunctions K m) {ε : ℝ} (hε : 0 ≤ ε)
    (M : Fin m → ℝ) (hM : ∀ i x, |F.φ i x| ≤ M i)
    {ι : Type*} (c : ι → ℕ) (mc : ι → K → ℝ) (c₀ : ℕ) (hc : ∀ j, c₀ ≤ c j)
    (h : ∀ j, Represents F (mc j) (c j)) :
    Module.finrank ℝ (liveSpan F ε c₀) ≤ (live F ε c₀).card + 1 ∧
    ∀ j, ∃ u ∈ liveSpan F ε c₀, ∀ x, |mc j x - u x| ≤
      F.η + ε * ∑ i ∈ (live F ε (c j))ᶜ, M i := by
  refine ⟨finrank_liveSpan_le F ε c₀, fun j => ?_⟩
  obtain ⟨u, hu, hb⟩ := near_liveSpan F hε M hM (h j)
  exact ⟨u, liveSpan_mono F ε (hc j) hu, hb⟩

/-- C16. Fix the coordinate functions once for the entire class. With no dimension
or decay requirement, they represent every bounded column at every reach. -/
theorem coordinate_representation (κ : ℝ) (hκ : 0 ≤ κ) :
    ∃ F : FixedFunctions K (Fintype.card K), F.B = κ ∧ F.η = 0 ∧
      (∀ i c, F.r i c = 1) ∧
      ∀ (u : K → ℝ) (c : ℕ), (∀ x, |u x| ≤ κ) → Represents F u c := by
  let e := Fintype.equivFin K
  refine ⟨⟨fun i x => if i = e x then 1 else 0, fun _ _ => 1, κ, 0,
    fun _ => antitone_const, hκ⟩, rfl, rfl, fun _ _ => rfl, ?_⟩
  intro u c hu
  refine ⟨fun i => u (e.symm i), 0, fun _ => 0, ?_, ?_, ?_⟩
  · intro x
    simp [mul_ite]
  · intro i
    simpa using hu (e.symm i)
  · intro x
    simp

end

end Formal
