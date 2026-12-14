import Formal.Modes
import Mathlib.Data.Fintype.Pi
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-! Exact finite sums for a shuffled free path among independent proposal paths.
Here z is any scalar projection, centred or otherwise. -/
open Finset
namespace Formal
noncomputable section
variable {Ω I : Type*} [Fintype Ω] [Fintype I] [DecidableEq I]

def iidMass (p : Ω → ℝ) (x : I → Ω) : ℝ := ∏ i, p (x i)

theorem iid_marginal (p f : Ω → ℝ) (hp : ∑ a, p a = 1) (i : I) :
    ∑ x : I → Ω, iidMass p x * f (x i) = ∑ a, p a * f a := by
  let g (j : I) (a : Ω) := p a * if i = j then f a else 1
  have one (j : I) : ∑ a, g j a = if i = j then ∑ a, p a * f a else 1 := by
    by_cases h : i = j <;> simp [g, h, hp]
  calc
    _ = ∑ x : I → Ω, ∏ j, g j (x j) := by
      refine sum_congr rfl fun x _ => ?_
      unfold g iidMass
      rw [prod_mul_distrib, Fintype.prod_ite_eq]
    _ = _ := by
      rw [← Fintype.prod_sum g]
      simp_rw [one]
      simp

theorem iid_sum (I : Type*) [Fintype I] [DecidableEq I] (p f : Ω → ℝ)
    (hp : ∑ a, p a = 1) :
    ∑ x : I → Ω, iidMass p x * (∑ i, f (x i)) =
      (Fintype.card I : ℝ) * ∑ a, p a * f a := by
  simp only [mul_sum]
  rw [sum_comm]
  simp only [iid_marginal p f hp, sum_const, card_univ, nsmul_eq_mul, mul_sum]

theorem iid_cross_zero (p f : Ω → ℝ) (hf : ∑ a, p a * f a = 0)
    {i j : I} (hne : i ≠ j) :
    ∑ x : I → Ω, iidMass p x * (f (x i) * f (x j)) = 0 := by
  let g (k : I) (a : Ω) := p a * ((if i = k then f a else 1) *
    (if j = k then f a else 1))
  calc
    _ = ∑ x : I → Ω, ∏ k, g k (x k) := by
      refine sum_congr rfl fun x _ => ?_
      unfold g iidMass
      rw [prod_mul_distrib, prod_mul_distrib, Fintype.prod_ite_eq, Fintype.prod_ite_eq]
    _ = 0 := by
      rw [← Fintype.prod_sum g]
      exact prod_eq_zero (mem_univ i) (by simp [g, hne.symm, hf])

theorem iid_square (I : Type*) [Fintype I] [DecidableEq I] (p f : Ω → ℝ)
    (hp : ∑ a, p a = 1) (hf : ∑ a, p a * f a = 0) :
    ∑ x : I → Ω, iidMass p x * (∑ i, f (x i))^2 =
      (Fintype.card I : ℝ) * ∑ a, p a * f a ^ 2 := by
  rw [← iid_sum I p (fun a => f a ^ 2) hp]
  simp only [sq, sum_mul, mul_sum]
  rw [sum_comm, sum_comm (s := (univ : Finset (I → Ω))) (t := (univ : Finset I))]
  refine sum_congr rfl fun i _ => ?_
  rw [sum_comm]
  exact sum_eq_single_of_mem i (mem_univ _)
    (fun j _ h => iid_cross_zero p f hf h)

def batchMean (w z : Ω → ℝ) (x : I → Ω) : ℝ :=
  (∑ i, w (x i) * z (x i)) / (∑ i, w (x i))

def batchMass (p w : Ω → ℝ) (q : ℝ) (x : I → Ω) : ℝ :=
  iidMass p x * (∑ i, w (x i)) / ((Fintype.card I : ℝ) * q)

omit [Fintype Ω] in
theorem hidden_index (p w : Ω → ℝ) (q : ℝ) (x : I → Ω) (i : I) :
    (∏ j, if i = j then p (x j) * w (x j) / q else p (x j)) =
      iidMass p x * w (x i) / q := by
  calc
    _ = ∏ j, p (x j) * (if i = j then w (x j) / q else 1) := by
      refine prod_congr rfl fun j _ => ?_
      split <;> ring
    _ = _ := by rw [prod_mul_distrib, Fintype.prod_ite_eq]; unfold iidMass; ring

variable [Nonempty I]

theorem batch_total (I : Type*) [Fintype I] [DecidableEq I] [Nonempty I]
    (p w : Ω → ℝ) (hp : ∑ a, p a = 1) {q : ℝ} (hq : 0 < q)
    (hw : ∑ a, p a * w a = q) :
    ∑ x : I → Ω, batchMass p w q x = 1 := by
  have hm : 0 < (Fintype.card I : ℝ) := by exact_mod_cast Fintype.card_pos
  simp only [batchMass, div_eq_mul_inv, ← sum_mul]
  rw [iid_sum I p w hp, hw, mul_inv_cancel₀ (mul_pos hm hq).ne']

theorem batch_expect (I : Type*) [Fintype I] [DecidableEq I] [Nonempty I]
    (p w z : Ω → ℝ) (hp : ∑ a, p a = 1) (hw : ∀ a, 0 < w a) (q : ℝ) :
    ∑ x : I → Ω, batchMass p w q x * batchMean w z x =
      (∑ a, p a * (w a * z a)) / q := by
  have hm : (Fintype.card I : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  calc
    _ = (∑ x : I → Ω, iidMass p x * (∑ i, w (x i) * z (x i))) /
          ((Fintype.card I : ℝ) * q) := by
      rw [div_eq_mul_inv, sum_mul]
      refine sum_congr rfl fun x _ => ?_
      have hx : 0 < ∑ i, w (x i) := sum_pos (fun _ _ => hw _) univ_nonempty
      unfold batchMass batchMean
      rw [div_eq_mul_inv, div_eq_mul_inv]
      calc
        _ = iidMass p x * (∑ i, w (x i) * z (x i)) *
              ((Fintype.card I : ℝ) * q)⁻¹ * ((∑ i, w (x i)) * (∑ i, w (x i))⁻¹) := by ring
        _ = _ := by rw [mul_inv_cancel₀ hx.ne', mul_one]
    _ = _ := by
      rw [iid_sum I p (fun a => w a * z a) hp, mul_div_mul_left _ _ hm]

omit [Fintype Ω] [DecidableEq I] in
theorem weighted_residual (w z : Ω → ℝ) (hw : ∀ a, 0 < w a) (x : I → Ω) :
    ∑ i, w (x i) * (z (x i) - batchMean w z x) = 0 := by
  have h : 0 < ∑ i, w (x i) := sum_pos (fun _ _ => hw _) univ_nonempty
  simp only [mul_sub, sum_sub_distrib, ← sum_mul, batchMean]
  rw [mul_div_cancel₀ _ h.ne', sub_self]

omit [Fintype Ω] [DecidableEq I] in
theorem batch_jensen (w z : Ω → ℝ) (hw : ∀ a, 0 < w a) (x : I → Ω) :
    batchMean w z x ^ 2 ≤ batchMean w (fun a => z a ^ 2) x := by
  have h : 0 < ∑ i, w (x i) := sum_pos (fun _ _ => hw _) univ_nonempty
  let d := batchMean w z x
  have aux : d^2 * (∑ i, w (x i)) ≤ ∑ i, w (x i) * z (x i)^2 := by
    calc
      _ = ∑ i, w (x i) * (d^2 + 2*d*(z (x i)-d)) := by
        have h0 : ∑ i, w (x i) * (z (x i)-d) = 0 := weighted_residual w z hw x
        rw [show (∑ i, w (x i) * (d^2 + 2*d*(z (x i)-d))) =
          (∑ i, w (x i)) * d^2 + 2*d*(∑ i, w (x i) * (z (x i)-d)) by
            rw [sum_mul, mul_sum, ← sum_add_distrib]
            exact sum_congr rfl fun i _ => by ring]
        rw [h0]; ring
      _ ≤ _ := sum_le_sum (fun i _ =>
        mul_le_mul_of_nonneg_left (by nlinarith [sq_nonneg (z (x i) - d)]) (hw _).le)
  exact (le_div_iff₀ h).mpr aux

theorem batch_second (I : Type*) [Fintype I] [DecidableEq I] [Nonempty I]
    (p w z : Ω → ℝ) (hp : ∑ a, p a = 1) (hn : ∀ a, 0 ≤ p a)
    (hw : ∀ a, 0 < w a) {q : ℝ} (hq : 0 < q) :
    scoreEnergy (batchMass p w q) (fun x : I → Ω => batchMean w z x) ≤
      (∑ a, p a * (w a * z a ^ 2)) / q := by
  rw [← batch_expect I p w (fun a => z a ^ 2) hp hw q]
  apply sum_le_sum
  intro x _
  refine mul_le_mul_of_nonneg_left (batch_jensen w z hw x) ?_
  exact div_nonneg (mul_nonneg (prod_nonneg fun i _ => hn (x i))
    (sum_nonneg fun i _ => (hw _).le)) (mul_nonneg (Nat.cast_nonneg _) hq.le)

omit [Fintype Ω] [DecidableEq I] in
theorem tilted_domination (p w : Ω → ℝ) (hn : ∀ a, 0 ≤ p a)
    (hw : ∀ a, w a ≤ 1) {q : ℝ} (hq : 0 < q) (x : I → Ω) :
    batchMass p w q x ≤ (1/q) * iidMass p x := by
  have hm : 0 < (Fintype.card I : ℝ) := by exact_mod_cast Fintype.card_pos
  have h : (∑ i, w (x i)) ≤ (Fintype.card I : ℝ) := by
    simpa using sum_le_sum (s := univ) (fun i _ => hw (x i))
  refine (div_le_iff₀ (mul_pos hm hq)).mpr ?_
  have hi : 0 ≤ iidMass p x := prod_nonneg fun i _ => hn _
  refine (mul_le_mul_of_nonneg_left h hi).trans_eq ?_
  field_simp

/-- A common rate for ordinary batches and batches with a hidden free path.
The constant can be very large for rare retained cells. -/
theorem weighted_mse_bound (p w z : Ω → ℝ) (hp : ∑ a, p a = 1)
    (r : (I → Ω) → ℝ) (hr : ∀ x, 0 ≤ r x) {C l u : ℝ}
    (dom : ∀ x, r x ≤ C * iidMass p x)
    (hl : 0 < l) (lower : ∀ a, l ≤ w a)
    (centre : ∑ a, p a * (w a * (z a - u)) = 0) :
    scoreEnergy r (fun x => batchMean w z x - u) ≤
      C * (∑ a, p a * (w a * (z a - u))^2) / ((Fintype.card I : ℝ)*l^2) := by
  let m := (Fintype.card I : ℝ)
  have hm : 0 < m := by unfold m; exact_mod_cast Fintype.card_pos
  let f := fun a => w a * (z a - u)
  have row (x : I → Ω) :
      r x * (batchMean w z x - u)^2 * (m*l)^2 ≤
        C * (iidMass p x * (∑ i, f (x i))^2) := by
    have mass : m*l ≤ ∑ i, w (x i) := by
      simpa [m] using sum_le_sum (s := univ) (fun i _ => lower (x i))
    have den := lt_of_lt_of_le (mul_pos hm hl) mass
    have eq : (batchMean w z x - u) * (∑ i, w (x i)) = ∑ i, f (x i) := by
      rw [sub_mul, batchMean, div_mul_cancel₀ _ den.ne']
      simp only [f, mul_sub, sum_sub_distrib, ← sum_mul]
      ring
    calc
      _ ≤ r x * (batchMean w z x - u)^2 * (∑ i, w (x i))^2 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (mul_pos hm hl).le mass 2)
          (mul_nonneg (hr x) (sq_nonneg _))
      _ = r x * (∑ i, f (x i))^2 := by rw [mul_assoc, ← mul_pow, eq]
      _ ≤ _ := by rw [← mul_assoc]; exact mul_le_mul_of_nonneg_right (dom x) (sq_nonneg _)
  have h := sum_le_sum (s := univ) fun x _ => row x
  rw [← sum_mul, ← mul_sum, iid_square I p f hp centre] at h
  change scoreEnergy r _ ≤ C * (∑ a, p a * f a ^ 2) / (m*l^2)
  apply (le_div_iff₀ (mul_pos hm (pow_pos hl 2))).mpr
  apply le_of_mul_le_mul_left _ hm
  unfold scoreEnergy
  unfold m at *
  linarith only [h]

omit [Fintype Ω] in
theorem batch_posterior (p w z : Ω → ℝ) (q : ℝ) (hw : ∀ a, 0 < w a) (x : I → Ω) :
    (∑ i, ((∏ j, if i = j then p (x j) * w (x j) / q else p (x j)) /
      (Fintype.card I : ℝ)) * z (x i)) = batchMass p w q x * batchMean w z x := by
  simp_rw [hidden_index p w q x]
  have den : 0 < ∑ i, w (x i) := sum_pos (fun _ _ => hw _) univ_nonempty
  have eq : (∑ i, w (x i) * z (x i)) = (∑ i, w (x i)) * batchMean w z x := by
    unfold batchMean; rw [mul_div_cancel₀ _ den.ne']
  calc
    _ = iidMass p x / ((Fintype.card I : ℝ)*q) * (∑ i, w (x i) * z (x i)) := by
      rw [mul_sum]
      exact sum_congr rfl fun i _ => by simp only [div_eq_mul_inv, mul_inv_rev]; ring
    _ = _ := by rw [eq]; unfold batchMass; ring

/-- Finite-sample Chebyshev bound in unnormalised sum coordinates. -/
theorem iid_tail (I : Type*) [Fintype I] [DecidableEq I]
    (p f : Ω → ℝ) (hp : ∑ a, p a = 1) (hn : ∀ a, 0 ≤ p a)
    (hf : ∑ a, p a * f a = 0) (t : ℝ) :
    (∑ x ∈ univ.filter (fun x : I → Ω => t ≤ (∑ i, f (x i))^2), iidMass p x) * t ≤
      (Fintype.card I : ℝ) * ∑ a, p a * f a ^ 2 := by
  rw [← iid_square I p f hp hf, sum_filter, sum_mul]
  refine sum_le_sum fun x _ => ?_
  have hi : 0 ≤ iidMass p x := prod_nonneg fun i _ => hn _
  split
  · rename_i h; exact mul_le_mul_of_nonneg_left h hi
  · rw [zero_mul]; exact mul_nonneg hi (sq_nonneg _)

theorem midpoint_variance (p z : Ω → ℝ) (hp : ∑ a, p a = 1) (hn : ∀ a, 0 ≤ p a)
    {m d : ℝ} (hd : ∀ a, |z a - m| ≤ d) :
    ∑ a, p a * (z a - ∑ b, p b * z b)^2 ≤ d^2 := by
  let u := ∑ b, p b * z b
  have h : (∑ a, p a * (z a - m)^2) ≤ d^2 := by
    have hh := sum_le_sum (s := univ) (fun a _ => mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (abs_nonneg _) (hd a) 2) (hn a))
    simpa only [sq_abs, ← sum_mul, hp, one_mul] using hh
  have hz : ∑ a, p a * (z a - u) = 0 := by
    simp only [mul_sub, sum_sub_distrib, ← sum_mul, hp, one_mul, sub_self, u]
  calc
    _ ≤ (∑ a, p a * (z a - u)^2) + (u-m)^2 := le_add_of_nonneg_right (sq_nonneg _)
    _ = ∑ a, p a * (z a - m)^2 := by
      calc
        _ = (∑ a, p a * (z a - u)^2) + (∑ a, p a) * (u-m)^2 +
            (∑ a, p a * (z a - u)) * (2*(u-m)) := by rw [hz, hp]; ring
        _ = _ := by
          rw [sum_mul, sum_mul, ← sum_add_distrib, ← sum_add_distrib]
          exact sum_congr rfl fun a _ => by ring
    _ ≤ _ := h

end
end Formal
