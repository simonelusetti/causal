import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# The bound used by the reference models (meaning.formal: M1, T1)
-/

namespace Formal

theorem log_one_add_bounds {u : ℝ} (hu : -1 < u) :
    0 ≤ u - Real.log (1 + u) ∧ u - Real.log (1 + u) ≤ u ^ 2 / (1 + u) := by
  have hpos : 0 < 1 + u := by linarith
  have hne : 1 + u ≠ 0 := hpos.ne'
  constructor
  · have := Real.log_le_sub_one_of_pos hpos
    linarith
  · have h := Real.one_sub_inv_le_log_of_pos hpos
    have e : u - (1 - (1 + u)⁻¹) = u ^ 2 / (1 + u) := by
      field_simp
      ring
    linarith

theorem abs_log_one_add_sub_le {u : ℝ} (hu : |u| ≤ 1 / 2) :
    |Real.log (1 + u) - u| ≤ 2 * u ^ 2 := by
  have h1 : -(1 / 2) ≤ u := by linarith [neg_abs_le u]
  obtain ⟨h0, h2⟩ := log_one_add_bounds (by linarith : -1 < u)
  have hpos : 0 < 1 + u := by linarith
  have h3 : u ^ 2 / (1 + u) ≤ 2 * u ^ 2 := by
    rw [div_le_iff₀ hpos]
    nlinarith [sq_nonneg u]
  rw [abs_sub_comm, abs_of_nonneg h0]
  linarith

end Formal
