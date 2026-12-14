import Formal.Joint

/-! Free finite scans. The order may contain repeated sites. -/
open Finset Function
namespace Formal
noncomputable section

variable {P V : Type*} [Fintype P] [DecidableEq P] [Fintype V] [DecidableEq V]

def scanMass (C : Conditionals P V) : List P → (P → V) → (P → V) → ℝ
  | [], x, y => if x = y then 1 else 0
  | i :: tail, x, y => ∑ v, C.f i x v * scanMass C tail (update x i v) y

theorem scan_nonneg (C : Conditionals P V) (s : List P) (x y : P → V) :
    0 ≤ scanMass C s x y := by
  induction s generalizing x with
  | nil => simp only [scanMass]; split <;> simp
  | cons i s ih =>
    rw [scanMass]
    exact sum_nonneg fun v _ => mul_nonneg (C.pos _ _ _).le (ih _)

theorem scan_total (C : Conditionals P V) (s : List P) (x : P → V) :
    ∑ y, scanMass C s x y = 1 := by
  induction s generalizing x with
  | nil => simp [scanMass]
  | cons i s ih =>
    simp only [scanMass]
    rw [sum_comm]
    simp only [← mul_sum, ih, mul_one, C.sum_one]

theorem scan_positive (C : Conditionals P V) (s : List P) (x y : P → V)
    (reach : ∀ i, i ∉ s → x i = y i) : 0 < scanMass C s x y := by
  induction s generalizing x with
  | nil =>
    have h : x = y := funext (fun i => reach i (by simp))
    simp [scanMass, h]
  | cons i s ih =>
    rw [scanMass]
    apply sum_pos' (fun v _ => mul_nonneg (C.pos _ _ _).le (scan_nonneg _ _ _ _))
    refine ⟨y i, mem_univ _, mul_pos (C.pos _ _ _) (ih _ ?_)⟩
    intro j hj
    by_cases h : j = i
    · subst j; exact update_self _ _ _
    rw [update_of_ne h]
    exact reach j (by simp [h, hj])

theorem scan_compatible [Nonempty V] {C : Conditionals P V} {J : Joint P V}
    (hc : Compatible C J) (s : List P) (y : P → V) :
    ∑ x, J.p x * scanMass C s x y = J.p y := by
  induction s with
  | nil => simp [scanMass]
  | cons i s ih =>
    have step (v : V) :
        ∑ x, J.p x * (C.f i x v * scanMass C s (update x i v) y) =
        ∑ x, if x i = v then scanMass C s x y * J.p x else 0 := by
      have hh := sum_mul_condSite J i v (fun x => scanMass C s (update x i v) y)
        (by intros; rw [update_idem])
      refine Eq.trans ?_ (hh.trans ?_)
      · refine sum_congr rfl fun x _ => ?_
        rw [hc]; ring
      · refine sum_congr rfl fun x _ => ?_
        split
        · rename_i h; rw [← h, update_eq_self]
        · rfl
    simp only [scanMass, mul_sum]
    rw [sum_comm]
    simp_rw [step]
    rw [sum_comm]
    simpa [mul_comm] using ih

variable {I : Type*} [Fintype I]

def orderMixture (C : Conditionals P V) (s : I → List P) (w : I → ℝ) (x y : P → V) :=
  ∑ i, w i * scanMass C (s i) x y

theorem mixture_stochastic (C : Conditionals P V) (s : I → List P) (w : I → ℝ)
    (hw : ∀ i, 0 ≤ w i) (hs : ∑ i, w i = 1) (x : P → V) :
    (∀ y, 0 ≤ orderMixture C s w x y) ∧ ∑ y, orderMixture C s w x y = 1 := by
  constructor
  · exact fun y => sum_nonneg fun i _ => mul_nonneg (hw i) (scan_nonneg _ _ _ _)
  · unfold orderMixture
    rw [sum_comm]
    simp only [← mul_sum, scan_total, mul_one, hs]

theorem mixture_positive [Nonempty I] (C : Conditionals P V) (s : I → List P) (w : I → ℝ)
    (hw : ∀ i, 0 < w i) (hcov : ∀ i j, j ∈ s i) (x y : P → V) :
    0 < orderMixture C s w x y := by
  exact sum_pos (fun i _ => mul_pos (hw i)
    (scan_positive _ _ _ _ fun j hj => False.elim (hj (hcov i j)))) univ_nonempty

theorem mixture_compatible [Nonempty V] {C : Conditionals P V} {J : Joint P V}
    (hc : Compatible C J) (s : I → List P) (w : I → ℝ) (hs : ∑ i, w i = 1) (y : P → V) :
    ∑ x, J.p x * orderMixture C s w x y = J.p y := by
  unfold orderMixture
  simp only [mul_sum]
  rw [sum_comm]
  simp_rw [mul_left_comm (J.p _) (w _)]
  simp only [← mul_sum, scan_compatible hc, ← sum_mul, hs, one_mul]

end
end Formal
