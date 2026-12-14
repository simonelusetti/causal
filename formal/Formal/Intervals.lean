import Formal.PathBounds

/-! Independent outer observations, shared between all three moment readings. -/
open Finset
namespace Formal
noncomputable section
variable {Ω : Type*} [Fintype Ω]

theorem reading_tail (I : Type*) [Fintype I] [DecidableEq I]
    (p z : Ω → ℝ) (hp : ∑ a, p a = 1) (hn : ∀ a, 0 ≤ p a)
    {c r t δ : ℝ} (hd : ∀ a, |z a - c| ≤ r / 2) (ht : 0 < t)
    (budget : 3 * Fintype.card I * r ^ 2 ≤ 4 * δ * t) :
    (∑ x ∈ univ.filter (fun x : I → Ω =>
      t ≤ (∑ i, (z (x i) - ∑ b, p b * z b))^2), iidMass p x) ≤ δ / 3 := by
  let f := fun a => z a - ∑ b, p b * z b
  have hf : ∑ a, p a * f a = 0 := by
    simp only [f, mul_sub, sum_sub_distrib, ← sum_mul, hp, one_mul, sub_self]
  apply (mul_le_mul_iff_left₀ ht).mp
  refine (iid_tail I p f hp hn hf t).trans ?_
  have h := mul_le_mul_of_nonneg_left (midpoint_variance p z hp hn hd)
    (Nat.cast_nonneg (α := ℝ) (Fintype.card I))
  exact h.trans (by linarith)

theorem three_tails (p : Ω → ℝ) (hn : ∀ a, 0 ≤ p a)
    (A B C : Ω → Prop) [DecidablePred A] [DecidablePred B] [DecidablePred C]
    {δ : ℝ} (ha : (∑ x ∈ univ.filter A, p x) ≤ δ / 3)
    (hb : (∑ x ∈ univ.filter B, p x) ≤ δ / 3)
    (hc : (∑ x ∈ univ.filter C, p x) ≤ δ / 3) :
    (∑ x ∈ univ.filter (fun x => A x ∨ B x ∨ C x), p x) ≤ δ := by
  refine le_trans ?_ (show (∑ x ∈ univ.filter A, p x) + (∑ x ∈ univ.filter B, p x) +
    (∑ x ∈ univ.filter C, p x) ≤ δ by linarith)
  simp only [sum_filter, ← sum_add_distrib]
  apply sum_le_sum
  intro x _
  by_cases a : A x <;> by_cases b : B x <;> by_cases c : C x <;>
    simp [a, b, c] <;> linarith [hn x]

theorem ratio_interval {M V lo hi vl vh : ℝ}
    (h0 : 0 ≤ M) (h1 : M ≤ V) (hl : lo ≤ M) (hh : M ≤ hi)
    (hvl : 0 < vl) (hlo : vl ≤ V) (hhi : V ≤ vh) :
    max 0 lo / vh ≤ M / V ∧ M / V ≤ min 1 (hi / vl) := by
  have hv := hvl.trans_le hlo
  constructor
  · exact div_le_div₀ h0 (max_le h0 hl) hv hhi
  · exact le_min ((div_le_one hv).mpr h1) (div_le_div₀ (h0.trans hh) hh hvl hlo)

theorem averaged_width {A : Type*} [Fintype A] (q e l low high : A → ℝ)
    (m : ℝ) (hq : ∀ a, 0 ≤ q a)
    (hl : ∀ a, low a ≤ e a / (m * l a ^ 2))
    (hh : ∀ a, high a ≤ (1 / q a) * e a / (m * l a ^ 2)) :
    ∑ a, q a * (low a + high a) ≤
      (1 / m) * ∑ a, q a * (1 + 1 / q a) * e a / l a ^ 2 := by
  rw [mul_sum]
  apply sum_le_sum
  intro a _
  refine (mul_le_mul_of_nonneg_left (add_le_add (hl a) (hh a)) (hq a)).trans_eq ?_
  simp only [div_eq_mul_inv, mul_inv_rev]
  ring

end
end Formal
