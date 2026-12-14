import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring

/-! # Persistence of contrasts under a common finite reference law

The scalar signal is the activation of any one contrast after population centring.
Observation maps give finite partitions. The projection calculations use the
weighted cell equations, so there is no division by a zero-mass cell.
-/

open Finset

namespace Formal

noncomputable section

variable {Ω F G : Type*} [Fintype Ω] [Fintype F] [Fintype G]
  [DecidableEq F] [DecidableEq G]

/-- modes.D2. A prediction indexed by the observations is their weighted cell mean. -/
def CellMean (w z : Ω → ℝ) (obs : Ω → F) (u : F → ℝ) : Prop :=
  ∀ a, ∑ x ∈ univ.filter (fun x => obs x = a), w x * (z x - u a) = 0

/-- modes.D3. Second moment, equal to variance for a centred signal. -/
def scoreEnergy (w z : Ω → ℝ) : ℝ := ∑ x, w x * (z x) ^ 2

theorem cell_orthogonal {w z : Ω → ℝ} {obs : Ω → F} {u : F → ℝ}
    (hu : CellMean w z obs u) (f : F → ℝ) :
    ∑ x, w x * (z x - u (obs x)) * f (obs x) = 0 := by
  rw [← Finset.sum_fiberwise univ obs]
  apply Finset.sum_eq_zero
  intro a _
  calc
    _ = ∑ x ∈ univ.filter (fun x => obs x = a), w x * (z x - u a) * f a := by
      refine Finset.sum_congr rfl (fun x hx => ?_)
      rw [(Finset.mem_filter.mp hx).2]
    _ = 0 := by rw [← Finset.sum_mul, hu a, zero_mul]

/-- modes.C1. Forgetting observations costs exactly the squared difference of the means. -/
theorem nested_loss {w z : Ω → ℝ} {obs : Ω → F} {u : F → ℝ} {v : G → ℝ}
    (forget : F → G) (hu : CellMean w z obs u)
    (hv : CellMean w z (forget ∘ obs) v) :
    scoreEnergy w (u ∘ obs) - scoreEnergy w (v ∘ forget ∘ obs) =
      scoreEnergy w (fun x => u (obs x) - v (forget (obs x))) := by
  have hf := cell_orthogonal hu (v ∘ forget)
  have hg := cell_orthogonal hv v
  simp only [Function.comp_apply] at hf hg
  unfold scoreEnergy
  simp only [Function.comp_apply]
  rw [sub_eq_iff_eq_add]
  conv_rhs => rw [← Finset.sum_add_distrib]
  calc
    _ = (∑ x, w x * (u (obs x)) ^ 2) +
        2 * (∑ x, w x * (z x - u (obs x)) * v (forget (obs x))) -
        2 * (∑ x, w x * (z x - v (forget (obs x))) * v (forget (obs x))) := by
      rw [hf, hg]; ring
    _ = _ := by
      rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib,
        ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl (fun x _ => ?_)
      ring

theorem persistence_antitone {w z : Ω → ℝ} {obs : Ω → F} {u : F → ℝ} {v : G → ℝ}
    (forget : F → G) (hu : CellMean w z obs u)
    (hv : CellMean w z (forget ∘ obs) v) (hw : ∀ x, 0 ≤ w x)
    (hz : 0 < scoreEnergy w z) :
    scoreEnergy w (v ∘ forget ∘ obs) / scoreEnergy w z ≤
      scoreEnergy w (u ∘ obs) / scoreEnergy w z := by
  apply div_le_div_of_nonneg_right _ hz.le
  apply sub_nonneg.mp
  rw [nested_loss forget hu hv]
  exact Finset.sum_nonneg (fun x _ => mul_nonneg (hw x) (sq_nonneg _))

/-- modes.C6. Excess squared error of a proposed conditional predictor. -/
theorem prediction_excess {w z : Ω → ℝ} {obs : Ω → F} {u : F → ℝ}
    (hu : CellMean w z obs u) (b : F → ℝ) :
    scoreEnergy w (fun x => z x - b (obs x)) =
      scoreEnergy w (fun x => z x - u (obs x)) +
      scoreEnergy w (fun x => u (obs x) - b (obs x)) := by
  have h := cell_orthogonal hu (fun a => u a - b a)
  unfold scoreEnergy
  rw [← Finset.sum_add_distrib]
  symm
  calc
    _ = (∑ x, (w x * (z x - u (obs x)) ^ 2 + w x * (u (obs x) - b (obs x)) ^ 2))
          + 2 * (∑ x, w x * (z x - u (obs x)) * (u (obs x) - b (obs x))) := by
      rw [h]; ring
    _ = _ := by
      rw [Finset.mul_sum, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl (fun x _ => ?_)
      ring

variable {K J : Type*} [Fintype K] [Fintype J] [DecidableEq J]

/-- modes.C4. The rows g read activations and the columns d reconstruct them.
In the spectral construction d i is B applied to g i. -/
theorem mode_reconstruct (g d : J → K → ℝ)
    (dual : ∀ i j, ∑ k, g i k * d j k = if j = i then 1 else 0)
    (y : K → ℝ) (hy : ∃ a : J → ℝ, ∀ k, y k = ∑ j, a j * d j k) (k : K) :
    ∑ i, (∑ l, g i l * y l) * d i k = y k := by
  obtain ⟨a, ha⟩ := hy
  have coeff (i : J) : ∑ l, g i l * y l = a i := by
    simp_rw [ha, Finset.mul_sum]
    rw [Finset.sum_comm]
    calc
      _ = ∑ j, a j * ∑ l, g i l * d j l := by
        simp_rw [Finset.mul_sum]
        refine Finset.sum_congr rfl (fun j _ => Finset.sum_congr rfl (fun l _ => ?_))
        ring
      _ = a i := by simp [dual]
  simp_rw [coeff]
  exact (ha k).symm

end

end Formal
