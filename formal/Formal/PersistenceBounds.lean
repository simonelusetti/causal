import Formal.Modes
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

/-! Conditional variance bounds for a fixed scalar contrast.
The coarse observation may include an independent predictor seed. -/
open Finset
namespace Formal
noncomputable section

variable {Ω A G : Type*} [Fintype Ω] [Fintype A]
  [DecidableEq A] [DecidableEq G]

theorem cell_energy {w z : Ω → ℝ} {a : Ω → A} {u : A → ℝ} (h : CellMean w z a u) :
    scoreEnergy w z = scoreEnergy w (fun x => z x - u (a x)) + scoreEnergy w (u ∘ a) := by
  simpa only [sub_zero, Function.comp_def] using prediction_excess h (fun _ => 0)

theorem score_bracket {w z d : Ω → ℝ} (hw : ∀ x, 0 ≤ w x)
    {a : Ω → A} {u : A → ℝ} (hz : CellMean w z a u) (hd : CellMean w d a u)
    (b : A → ℝ) (hupper : scoreEnergy w d ≤ scoreEnergy w z) :
    let L := scoreEnergy w z - scoreEnergy w (fun x => z x - b (a x))
    let M := scoreEnergy w (u ∘ a)
    let H := scoreEnergy w d
    L ≤ M ∧ M ≤ H ∧ H ≤ scoreEnergy w z ∧
      H - L = scoreEnergy w (fun x => d x - b (a x)) := by
  dsimp only
  have pos (f : Ω → ℝ) : 0 ≤ scoreEnergy w f :=
    sum_nonneg fun x _ => mul_nonneg (hw x) (sq_nonneg _)
  rw [prediction_excess hz b, prediction_excess hd b]
  have ez := cell_energy hz
  have ed := cell_energy hd
  refine ⟨?_, ?_, hupper, ?_⟩
  · linarith only [ez, pos (fun x => u (a x) - b (a x))]
  · linarith only [ed, pos (fun x => d x - u (a x))]
  · linarith only [ez, ed]

theorem squared_loss_tv (p q f : Ω → ℝ) (hp : ∑ x, p x = 1) (hq : ∑ x, q x = 1)
    (D : ℝ) (hf : ∀ x, |f x| ≤ D) :
    |scoreEnergy p f - scoreEnergy q f| ≤ D^2 * ((∑ x, |p x - q x|) / 2) := by
  have eq : scoreEnergy p f - scoreEnergy q f =
      ∑ x, (p x - q x) * ((f x)^2 - D^2 / 2) := by
    simp only [mul_sub, sub_mul, sum_sub_distrib, ← sum_mul,
      hp, hq, sub_self, sub_zero, scoreEnergy]
  rw [eq]
  calc
    _ ≤ ∑ x, |(p x - q x) * ((f x)^2 - D^2 / 2)| := abs_sum_le_sum_abs _ _
    _ ≤ ∑ x, |p x - q x| * (D^2 / 2) := by
      refine sum_le_sum fun x _ => ?_
      rw [abs_mul]
      apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
      have hs := pow_le_pow_left₀ (abs_nonneg _) (hf x) 2
      rw [sq_abs] at hs
      exact abs_le.mpr ⟨by linarith [sq_nonneg (f x)], by linarith⟩
    _ = _ := by rw [← sum_mul]; ring

theorem residual_tv {p q z : Ω → ℝ} {a : Ω → A} {u v : A → ℝ}
    (hp : ∑ x, p x = 1) (hq : ∑ x, q x = 1)
    (hp0 : ∀ x, 0 ≤ p x) (hq0 : ∀ x, 0 ≤ q x)
    (hu : CellMean p z a u) (hv : CellMean q z a v)
    (D : ℝ) (fu : ∀ x, |z x - u (a x)| ≤ D) (fv : ∀ x, |z x - v (a x)| ≤ D) :
    |scoreEnergy p (fun x => z x - u (a x)) - scoreEnergy q (fun x => z x - v (a x))| ≤
      D^2 * ((∑ x, |p x - q x|) / 2) := by
  have pu : 0 ≤ scoreEnergy p (fun x => u (a x) - v (a x)) :=
    sum_nonneg fun x _ => mul_nonneg (hp0 x) (sq_nonneg _)
  have qv : 0 ≤ scoreEnergy q (fun x => v (a x) - u (a x)) :=
    sum_nonneg fun x _ => mul_nonneg (hq0 x) (sq_nonneg _)
  apply abs_le.mpr
  constructor
  · have h := (abs_le.mp (squared_loss_tv p q (fun x => z x - u (a x)) hp hq D fu)).1
    rw [prediction_excess hv u] at h
    linarith only [qv,h]
  · have h := (abs_le.mp (squared_loss_tv p q (fun x => z x - v (a x)) hp hq D fv)).2
    rw [prediction_excess hu v] at h
    linarith only [pu,h]

theorem persistence_tv {V W M N e : ℝ} (hv : 0 < V) (hw : 0 < W)
    (hm : 0 ≤ M) (hn : 0 ≤ N) (hmv : M ≤ V) (hnw : N ≤ W)
    (hden : |V - W| ≤ e) (hnum : |M - N| ≤ e) :
    |(1-M/V) - (1-N/W)| ≤ min 1 (2*e / max V W) := by
  have aux (a b x y : ℝ) (ha : 0 < a) (hb : 0 < b) (hy : 0 ≤ y) (hyb : y ≤ b)
      (hd : |a-b| ≤ e) (hn' : |x-y| ≤ e) :
      |(1-x/a)-(1-y/b)| ≤ 2*e/a := by
    apply (le_div_iff₀ ha).mpr
    rw [← abs_of_pos ha, ← abs_mul, abs_of_pos ha]
    have eq : ((1-x/a)-(1-y/b))*a = (y-x) + (y/b)*(a-b) := by field_simp; ring
    rw [eq]
    refine (abs_add_le _ _).trans ?_
    rw [abs_sub_comm y x, abs_mul, abs_of_nonneg (div_nonneg hy hb.le)]
    have r := mul_le_mul_of_nonneg_right ((div_le_one hb).mpr hyb) (abs_nonneg (a-b))
    linarith only [r,hd,hn']
  apply le_min
  · have mv := (div_le_one hv).mpr hmv
    have nw := (div_le_one hw).mpr hnw
    exact abs_le.mpr ⟨by linarith [div_nonneg hn hw.le], by linarith [div_nonneg hm hv.le]⟩
  · rcases le_total W V with h | h
    · rw [max_eq_left h]; exact aux V W M N hv hw hn hnw hden hnum
    · rw [max_eq_right h, abs_sub_comm]
      rw [abs_sub_comm] at hden hnum
      exact aux W V N M hw hv hm hmv hden hnum

/-- The weighted cell equations imply consistency across two retained views. -/
theorem conditional_tower {w z : Ω → ℝ} {a : Ω → A} {u : A → ℝ} {v : G → ℝ}
    (forget : A → G) (hu : CellMean w z a u) (hv : CellMean w z (forget ∘ a) v) :
    CellMean w (u ∘ a) (forget ∘ a) v := by
  intro g
  have hh := cell_orthogonal hu (fun i => if forget i = g then 1 else 0)
  simp only [mul_ite, mul_one, mul_zero] at hh
  have key : ∑ x ∈ univ.filter (fun x => (forget ∘ a) x = g), w x * (z x - u (a x)) = 0 := by
    rw [sum_filter]
    exact hh
  have he := hv g
  have h := congrArg₂ (fun x y : ℝ => x - y) he key
  change _ - _ = (0:ℝ) - 0 at h
  rw [sub_zero, ← sum_sub_distrib] at h
  refine Eq.trans ?_ h
  exact sum_congr rfl fun x _ => by simp only [Function.comp_apply]; ring

/-- Pair-difference estimator for any scalar reading, with independent repeats. -/
theorem pair_variance (p z : Ω → ℝ) (hp : ∑ x, p x = 1) :
    (∑ x, ∑ y, p x * p y * ((z x - z y)^2 / 2)) =
      (∑ x, p x * z x ^ 2) - (∑ x, p x * z x)^2 := by
  have key (x y : Ω) : p x * p y * ((z x - z y)^2 / 2) =
      (p x * z x^2 / 2) * p y + (p x / 2) * (p y * z y^2) -
      (p x * z x) * (p y * z y) := by ring
  simp_rw [key]
  simp only [sum_sub_distrib, sum_add_distrib, ← mul_sum, ← sum_mul, hp, mul_one,
    div_eq_mul_inv]
  ring

/-- Variational characterisation at a fixed rank. The family contains the
unit spheres of subspaces at that rank. -/
def variationalValue {G : Type*} (spaces : Set (Set G)) (f : G → ℝ) (v : ℝ) : Prop :=
  (∃ s ∈ spaces, ∀ x ∈ s, v ≤ f x) ∧ (∀ s ∈ spaces, ∃ x ∈ s, f x ≤ v)

theorem ordered_form_bound {G R : Type*} [Fintype R]
    (spaces : Set (Set G)) (w : R → ℝ) (hw : ∀ i, 0 ≤ w i)
    (f g : R → G → ℝ) (h : ∀ i x, f i x ≤ g i x)
    {a b : ℝ}
    (ha : variationalValue spaces (fun x => ∑ i, w i * f i x) a)
    (hb : variationalValue spaces (fun x => ∑ i, w i * g i x) b) :
    a ≤ b := by
  obtain ⟨s, hs, lower⟩ := ha.1
  obtain ⟨x, hx, upper⟩ := hb.2 s hs
  exact (lower x hx).trans ((sum_le_sum fun i _ =>
    mul_le_mul_of_nonneg_left (h i x) (hw i)).trans upper)

end
end Formal
