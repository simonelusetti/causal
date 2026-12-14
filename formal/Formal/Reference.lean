import Formal.Distinctions
import Formal.LogBound

/-!
# Reference models (meaning.formal: M1, M2, T1, T3, T4)

Textbook facts enter as hypotheses: the spectral expansion of the `c`-step (or `h`-step)
kernel, `hP`, and the conditional independence that reduces the far words to two boundary
words (Markov) or to one ancestor with law `w` (tree). Everything else is derived.
-/

open Finset

namespace Formal

noncomputable section

variable {V : Type*} [Fintype V]

/-- M1. Factor the normalised bridge before imposing any small-effect bound. -/
theorem markov_bridge {π : V → ℝ} {Pc u : V → V → ℝ}
    (hP : ∀ a x, Pc a x = π x * (1 + u a x)) (hsymm : ∀ a x, u a x = u x a)
    (a b x : V) :
    Pc a x * Pc x b / (∑ y, Pc a y * Pc y b) =
      π x * (1 + u a x) * (1 + u b x) / ((∑ y, Pc a y * Pc y b) / π b) := by
  have he : Pc a x * Pc x b = π x * (1 + u a x) * (1 + u b x) * π b := by
    rw [hP a x, hP x b, hsymm x b]
    ring
  rw [he, div_div_eq_mul_div]

/-- M1: in the Markov model, meaning at reach `c` is `u_a + u_b` up to a constant and an
error at most `2 (u_a² + u_b²)`. -/
theorem markov_reach [Nonempty V] {π : V → ℝ} (hπ : ∀ x, 0 < π x) {Pc u : V → V → ℝ}
    (hP : ∀ a x, Pc a x = π x * (1 + u a x)) (hsymm : ∀ a x, u a x = u x a)
    {a b : V} (hua : ∀ x, |u a x| ≤ 1 / 2) (hub : ∀ x, |u b x| ≤ 1 / 2) (x : V) :
    |(Real.log (Pc a x * Pc x b / ∑ y, Pc a y * Pc y b) - Real.log (π x))
      - (u a x + u b x - Real.log ((∑ y, Pc a y * Pc y b) / π b))|
      ≤ 2 * (u a x ^ 2 + u b x ^ 2) := by
  have hpos1 : ∀ y, 0 < 1 + u a y := fun y => by linarith [neg_abs_le (u a y), hua y]
  have hpos2 : ∀ y, 0 < 1 + u b y := fun y => by linarith [neg_abs_le (u b y), hub y]
  have hPa : ∀ y, 0 < Pc a y := fun y => by rw [hP]; exact mul_pos (hπ y) (hpos1 y)
  have hPb : ∀ y, 0 < Pc y b := fun y => by rw [hP, hsymm]; exact mul_pos (hπ b) (hpos2 y)
  have hZ : 0 < ∑ y, Pc a y * Pc y b :=
    Finset.sum_pos (fun y _ => mul_pos (hPa y) (hPb y)) Finset.univ_nonempty
  have e1 : Real.log (Pc a x * Pc x b / ∑ y, Pc a y * Pc y b)
      = Real.log (π x) + Real.log (1 + u a x) + (Real.log (π b) + Real.log (1 + u b x))
        - Real.log (∑ y, Pc a y * Pc y b) := by
    rw [Real.log_div (mul_pos (hPa x) (hPb x)).ne' hZ.ne', Real.log_mul (hPa x).ne' (hPb x).ne']
    rw [hP a x, hP x b, hsymm x b, Real.log_mul (hπ x).ne' (hpos1 x).ne',
      Real.log_mul (hπ b).ne' (hpos2 x).ne']
  rw [e1, Real.log_div hZ.ne' (hπ b).ne']
  have key : Real.log (π x) + Real.log (1 + u a x) + (Real.log (π b) + Real.log (1 + u b x))
        - Real.log (∑ y, Pc a y * Pc y b) - Real.log (π x)
      - (u a x + u b x - (Real.log (∑ y, Pc a y * Pc y b) - Real.log (π b)))
      = (Real.log (1 + u a x) - u a x) + (Real.log (1 + u b x) - u b x) := by ring
  rw [key]
  calc |(Real.log (1 + u a x) - u a x) + (Real.log (1 + u b x) - u b x)|
      ≤ |Real.log (1 + u a x) - u a x| + |Real.log (1 + u b x) - u b x| := abs_add_le _ _
    _ ≤ 2 * u a x ^ 2 + 2 * u b x ^ 2 :=
        add_le_add (abs_log_one_add_sub_le (hua x)) (abs_log_one_add_sub_le (hub x))
    _ = 2 * (u a x ^ 2 + u b x ^ 2) := by ring

/-- M2: the Markov model satisfies A3, with rates `|λ_i|^c` and `B = 2 max|φ|`. -/
theorem markov_represents [Nonempty V] {m : ℕ} {π : V → ℝ} (hπ : ∀ x, 0 < π x)
    (lam : Fin m → ℝ) (φ : Fin m → V → ℝ) (hlam : ∀ i, |lam i| ≤ 1)
    {Mφ : ℝ} (hM0 : 0 ≤ Mφ) (hMφ : ∀ i v, |φ i v| ≤ Mφ) (c : ℕ) {Pc : V → V → ℝ}
    (hP : ∀ a x, Pc a x = π x * (1 + ∑ i, lam i ^ c * φ i a * φ i x))
    {a b : V} (hua : ∀ x, |∑ i, lam i ^ c * φ i a * φ i x| ≤ 1 / 2)
    (hub : ∀ x, |∑ i, lam i ^ c * φ i b * φ i x| ≤ 1 / 2) {η : ℝ}
    (hη : ∀ x, 2 * ((∑ i, lam i ^ c * φ i a * φ i x) ^ 2
      + (∑ i, lam i ^ c * φ i b * φ i x) ^ 2) ≤ η) :
    Represents (⟨φ, fun i c => |lam i| ^ c, 2 * Mφ, η,
        fun i _ _ hcc => pow_le_pow_of_le_one (abs_nonneg _) (hlam i) hcc, by linarith⟩ :
        FixedFunctions V m)
      (fun x => Real.log (Pc a x * Pc x b / ∑ y, Pc a y * Pc y b) - Real.log (π x)) c := by
  set u : V → V → ℝ := fun a x => ∑ i, lam i ^ c * φ i a * φ i x with hu
  have hsymm : ∀ a x, u a x = u x a := by
    intro a x; simp only [hu]; refine Finset.sum_congr rfl (fun i _ => ?_); ring
  have hreach : ∀ x, |(Real.log (Pc a x * Pc x b / ∑ y, Pc a y * Pc y b) - Real.log (π x))
      - (u a x + u b x - Real.log ((∑ y, Pc a y * Pc y b) / π b))|
      ≤ 2 * (u a x ^ 2 + u b x ^ 2) :=
    fun x => markov_reach hπ (u := u) (Pc := Pc) (fun a x => hP a x) hsymm hua hub x
  refine ⟨fun i => lam i ^ c * (φ i a + φ i b),
    -Real.log ((∑ y, Pc a y * Pc y b) / π b),
    fun x => (Real.log (Pc a x * Pc x b / ∑ y, Pc a y * Pc y b) - Real.log (π x))
      - (u a x + u b x - Real.log ((∑ y, Pc a y * Pc y b) / π b)), ?_, ?_, ?_⟩
  · intro x
    have hsplit : ∑ i, lam i ^ c * (φ i a + φ i b) * φ i x = u a x + u b x := by
      simp only [hu, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl (fun i _ => ?_); ring
    dsimp only
    rw [hsplit]; ring
  · intro i
    dsimp only
    rw [abs_mul, abs_pow]
    have hφ : |φ i a + φ i b| ≤ 2 * Mφ := by
      calc |φ i a + φ i b| ≤ |φ i a| + |φ i b| := abs_add_le _ _
        _ ≤ Mφ + Mφ := add_le_add (hMφ i a) (hMφ i b)
        _ = 2 * Mφ := by ring
    calc |lam i| ^ c * |φ i a + φ i b| ≤ |lam i| ^ c * (2 * Mφ) :=
          mul_le_mul_of_nonneg_left hφ (pow_nonneg (abs_nonneg _) _)
      _ = 2 * Mφ * |lam i| ^ c := by ring
  · intro x
    exact (hreach x).trans (hη x)

/-- T1, exact part: mixing the `h`-step kernel over the ancestor's law `w`. -/
theorem tree_mix {m : ℕ} (π : V → ℝ) (lam : Fin m → ℝ) (φ : Fin m → V → ℝ) (h : ℕ)
    {Ph : V → V → ℝ} (hP : ∀ y x, Ph y x = π x * (1 + ∑ i, lam i ^ h * φ i y * φ i x))
    (w : V → ℝ) (hw : ∑ y, w y = 1) (x : V) :
    ∑ y, w y * Ph y x = π x * (1 + ∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x) := by
  simp only [hP]
  have e1 : ∑ y, w y * (π x * (1 + ∑ i, lam i ^ h * φ i y * φ i x))
      = π x * ∑ y, (w y + ∑ i, w y * (lam i ^ h * φ i y * φ i x)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl (fun y _ => ?_)
    rw [← Finset.mul_sum]; ring
  rw [e1, Finset.sum_add_distrib, hw, Finset.sum_comm]
  congr 1; congr 1
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Finset.mul_sum, Finset.sum_mul]
  refine Finset.sum_congr rfl (fun y _ => ?_); ring

/-- T1, logarithm: meaning in the tree model is `u` up to `2u²`. -/
theorem tree_reach {m : ℕ} {π : V → ℝ} (hπ : ∀ x, 0 < π x) (lam : Fin m → ℝ)
    (φ : Fin m → V → ℝ) (h : ℕ) {Ph : V → V → ℝ}
    (hP : ∀ y x, Ph y x = π x * (1 + ∑ i, lam i ^ h * φ i y * φ i x))
    (w : V → ℝ) (hw : ∑ y, w y = 1)
    (hu : ∀ x, |∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x| ≤ 1 / 2) (x : V) :
    |(Real.log (∑ y, w y * Ph y x) - Real.log (π x))
      - ∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x|
      ≤ 2 * (∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x) ^ 2 := by
  rw [tree_mix π lam φ h hP w hw x]
  set u := ∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x with huu
  have hux : |u| ≤ 1 / 2 := hu x
  have hpos : 0 < 1 + u := by linarith [neg_abs_le u]
  rw [Real.log_mul (hπ x).ne' hpos.ne']
  have e : Real.log (π x) + Real.log (1 + u) - Real.log (π x) - u = Real.log (1 + u) - u := by
    ring
  rw [e]
  exact abs_log_one_add_sub_le hux

/-- T3: the tree model satisfies A3, given rates dominating `|λ_i|^h` at reach `c`. -/
theorem tree_represents {m : ℕ} {π : V → ℝ} (hπ : ∀ x, 0 < π x) (lam : Fin m → ℝ)
    (φ : Fin m → V → ℝ) {Mφ : ℝ} (hM0 : 0 ≤ Mφ) (hMφ : ∀ i v, |φ i v| ≤ Mφ) (h c : ℕ)
    {Ph : V → V → ℝ} (hP : ∀ y x, Ph y x = π x * (1 + ∑ i, lam i ^ h * φ i y * φ i x))
    (w : V → ℝ) (hw0 : ∀ y, 0 ≤ w y) (hw : ∑ y, w y = 1)
    (r : Fin m → ℕ → ℝ) (hr_anti : ∀ i, Antitone (r i)) (hr : ∀ i, |lam i| ^ h ≤ r i c)
    (hu : ∀ x, |∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x| ≤ 1 / 2) {η : ℝ}
    (hη : ∀ x, 2 * (∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x) ^ 2 ≤ η) :
    Represents (⟨φ, r, Mφ, η, hr_anti, hM0⟩ : FixedFunctions V m)
      (fun x => Real.log (∑ y, w y * Ph y x) - Real.log (π x)) c := by
  refine ⟨fun i => lam i ^ h * (∑ y, w y * φ i y), 0,
    fun x => (Real.log (∑ y, w y * Ph y x) - Real.log (π x))
      - ∑ i, lam i ^ h * (∑ y, w y * φ i y) * φ i x, ?_, ?_, ?_⟩
  · intro x; dsimp only; ring
  · intro i
    dsimp only
    have hμ : |∑ y, w y * φ i y| ≤ Mφ := by
      calc |∑ y, w y * φ i y| ≤ ∑ y, |w y * φ i y| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ y, w y * Mφ := Finset.sum_le_sum (fun y _ => by
            rw [abs_mul, abs_of_nonneg (hw0 y)]
            exact mul_le_mul_of_nonneg_left (hMφ i y) (hw0 y))
        _ = Mφ := by rw [← Finset.sum_mul, hw, one_mul]
    rw [abs_mul, abs_pow]
    calc |lam i| ^ h * |∑ y, w y * φ i y| ≤ r i c * Mφ :=
          mul_le_mul (hr i) hμ (abs_nonneg _) ((pow_nonneg (abs_nonneg _) _).trans (hr i))
      _ = Mφ * r i c := by ring
  · intro x
    exact (tree_reach hπ lam φ h hP w hw hu x).trans (hη x)

/-- T4: a mixture over unobserved trees keeps the same functions. -/
theorem tree_random {m : ℕ} {ι : Type*} [Fintype ι] (π : V → ℝ) (φ : Fin m → V → ℝ)
    (ν : ι → ℝ) (hν : ∑ T, ν T = 1) (a : ι → Fin m → ℝ) (x : V) :
    ∑ T, ν T * (π x * (1 + ∑ i, a T i * φ i x))
      = π x * (1 + ∑ i, (∑ T, ν T * a T i) * φ i x) := by
  have e1 : ∑ T, ν T * (π x * (1 + ∑ i, a T i * φ i x))
      = π x * ∑ T, (ν T + ∑ i, ν T * (a T i * φ i x)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl (fun T _ => ?_)
    rw [← Finset.mul_sum]; ring
  rw [e1, Finset.sum_add_distrib, hν, Finset.sum_comm]
  congr 1; congr 1
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl (fun T _ => ?_); ring

/-- T4: emitting words from hidden leaves keeps functions fixed across reach. -/
theorem emission {m : ℕ} {L : Type*} [Fintype L] (π : L → ℝ) (φ : Fin m → L → ℝ)
    (a : Fin m → ℝ) (E : L → V → ℝ) (x : V) :
    ∑ l, π l * (1 + ∑ i, a i * φ i l) * E l x
      = (∑ l, π l * E l x) + ∑ i, a i * (∑ l, π l * φ i l * E l x) := by
  have e1 : ∀ l, π l * (1 + ∑ i, a i * φ i l) * E l x
      = π l * E l x + ∑ i, a i * (π l * φ i l * E l x) := by
    intro l
    rw [show ∑ i, a i * (π l * φ i l * E l x) = (∑ i, a i * φ i l) * (π l * E l x) by
      rw [Finset.sum_mul]; refine Finset.sum_congr rfl (fun i _ => ?_); ring]
    ring
  simp only [e1]
  rw [Finset.sum_add_distrib, Finset.sum_comm]
  congr 1
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Finset.mul_sum]

/-- T4. Divide the channel-weighted coefficients by the word marginal, on its support. -/
theorem emission_normalized {m : ℕ} {L : Type*} [Fintype L] (π : L → ℝ)
    (φ : Fin m → L → ℝ) (a : Fin m → ℝ) (E : L → V → ℝ) (x : V)
    (hx : 0 < ∑ l, π l * E l x) :
    ∑ l, π l * (1 + ∑ i, a i * φ i l) * E l x =
      (∑ l, π l * E l x) * (1 + ∑ i, a i *
        ((∑ l, π l * φ i l * E l x) / ∑ l, π l * E l x)) := by
  rw [emission, mul_add, mul_one, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl (fun i _ => ?_)
  field_simp

end

end Formal
