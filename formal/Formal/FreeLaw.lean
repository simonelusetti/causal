import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Uniform minorisation for an arbitrary finite free-sweep kernel. -/
open Finset Filter Topology
namespace Formal
noncomputable section
variable {X : Type*} [Fintype X]

def probRow (p : X → ℝ) : Prop := (∀ x, 0 ≤ p x) ∧ ∑ x, p x = 1

def propagate (T : X → X → ℝ) (p : X → ℝ) (y : X) := ∑ x, p x * T x y

def rowGap (p q : X → ℝ) : ℝ := ∑ x, |p x - q x|

theorem propagate_prob {T : X → X → ℝ} (ht : ∀ x, probRow (T x))
    {p : X → ℝ} (hp : probRow p) : probRow (propagate T p) := by
  constructor
  · exact fun y => sum_nonneg fun x _ => mul_nonneg (hp.1 x) ((ht x).1 y)
  · unfold propagate
    rw [sum_comm]
    simp only [← mul_sum, fun x => (ht x).2, mul_one, hp.2]

theorem common_minorant [Nonempty X] {T : X → X → ℝ} (ht : ∀ x, probRow (T x))
    (hpos : ∀ x y, 0 < T x y) :
    ∃ b : X → ℝ, (∀ x y, b y ≤ T x y) ∧ 0 < ∑ y, b y ∧ ∑ y, b y ≤ 1 := by
  classical
  have hm (y : X) := Finset.exists_min_image (univ : Finset X) (fun x => T x y) univ_nonempty
  choose i hi using hm
  let b := fun y => T (i y) y
  have hb : ∀ x y, b y ≤ T x y := fun x y => (hi y).2 x (mem_univ _)
  refine ⟨b, hb, sum_pos (fun y _ => hpos _ _) univ_nonempty, ?_⟩
  let x : X := Classical.arbitrary X
  exact (sum_le_sum (s := univ) (fun y _ => hb x y)).trans_eq (ht x).2

theorem row_contraction {T : X → X → ℝ} (ht : ∀ x, probRow (T x))
    {b p q : X → ℝ} (hb : ∀ x y, b y ≤ T x y) (hp : probRow p) (hq : probRow q) :
    rowGap (propagate T p) (propagate T q) ≤ rowGap p q * (1 - ∑ y, b y) := by
  have aux (y : X) :
      propagate T p y - propagate T q y = ∑ x, (p x - q x) * (T x y - b y) := by
    simp only [propagate, mul_sub, sub_mul, sum_sub_distrib, ← sum_mul, hp.2, hq.2]
    ring
  unfold rowGap
  simp_rw [aux]
  calc
    _ ≤ ∑ y, ∑ x, |(p x - q x) * (T x y - b y)| :=
      sum_le_sum (fun y _ => Finset.abs_sum_le_sum_abs _ _)
    _ = _ := by
      rw [sum_comm, sum_mul]
      refine sum_congr rfl fun x _ => ?_
      simp_rw [abs_mul, fun y => abs_of_nonneg (sub_nonneg.mpr (hb x y))]
      rw [← mul_sum, sum_sub_distrib, (ht x).2]

theorem iterated_row_bound {T : X → X → ℝ} (ht : ∀ x, probRow (T x))
    {b p q : X → ℝ} (hb : ∀ x y, b y ≤ T x y) (hb1 : ∑ y, b y ≤ 1)
    (hp : probRow p) (hq : probRow q) (n : ℕ) :
    rowGap ((propagate T)^[n] p) ((propagate T)^[n] q) ≤
      rowGap p q * (1 - ∑ y, b y)^n := by
  have law (s : X → ℝ) (hs : probRow s) (k : ℕ) : probRow ((propagate T)^[k] s) := by
    induction k with
    | zero => exact hs
    | succ k ih => rw [Function.iterate_succ_apply']; exact propagate_prob ht ih
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply', pow_succ, ← mul_assoc]
    exact (row_contraction ht hb (law p hp n) (law q hq n)).trans
      (mul_le_mul_of_nonneg_right ih (sub_nonneg.mpr hb1))

theorem free_stationary [Nonempty X] {T : X → X → ℝ} (ht : ∀ x, probRow (T x))
    (hpos : ∀ x y, 0 < T x y) :
    ∃! p, probRow p ∧ propagate T p = p := by
  classical
  obtain ⟨b,hb,h0,h1⟩ := common_minorant ht hpos
  let p := T (Classical.arbitrary X)
  let a := fun n : ℕ => (propagate T)^[n] p
  have ha (n : ℕ) : probRow (a n) := by
    induction n with
    | zero => exact ht _
    | succ n ih =>
      change probRow ((propagate T)^[n+1] p)
      rw [Function.iterate_succ_apply']
      exact propagate_prob ht ih
  have hlim (x : X) : ∃ l, Tendsto (fun n => a n x) atTop (𝓝 l) := by
    apply cauchySeq_tendsto_of_complete
    apply cauchySeq_of_le_geometric (1 - ∑ y, b y) (rowGap p (propagate T p)) (by linarith)
    intro n
    rw [Real.dist_eq]
    have hn := iterated_row_bound ht hb h1 (show probRow p from ht _)
      (propagate_prob ht (show probRow p from ht _)) n
    rw [← Function.iterate_succ_apply] at hn
    exact (Finset.single_le_sum (f := fun i => |a n i - a (n+1) i|)
      (fun i _ => abs_nonneg _) (mem_univ x)).trans hn
  choose l hl using hlim
  have lp : probRow l := by
    refine ⟨fun x => ge_of_tendsto (hl x) (Eventually.of_forall fun n => (ha n).1 x), ?_⟩
    have hh : Tendsto (fun n => ∑ x, a n x) atTop (𝓝 (∑ x, l x)) :=
      tendsto_finsetSum _ fun x _ => hl x
    simp only [fun n => (ha n).2] at hh
    exact tendsto_nhds_unique hh tendsto_const_nhds
  have fixed : propagate T l = l := by
    funext y
    have hh : Tendsto (fun n => propagate T (a n) y) atTop (𝓝 (propagate T l y)) :=
      tendsto_finsetSum _ fun x _ => (hl x).mul tendsto_const_nhds
    have hstep (n : ℕ) : propagate T (a n) y = a (n+1) y := by
      simp only [a, Function.iterate_succ_apply']
    simp_rw [hstep] at hh
    exact tendsto_nhds_unique hh ((hl y).comp (tendsto_add_atTop_nat 1))
  refine ⟨l, ⟨lp, fixed⟩, ?_⟩
  rintro q ⟨hq,hfix⟩
  have h := row_contraction ht hb hq lp
  rw [fixed, hfix] at h
  have hz : rowGap q l ≤ 0 := by
    by_contra! hh
    nlinarith [mul_pos hh h0]
  funext x
  exact sub_eq_zero.mp (abs_nonpos_iff.mp
    ((Finset.single_le_sum (f := fun i => |q i - l i|) (fun i _ => abs_nonneg _)
      (mem_univ x)).trans hz))

theorem stationary_context_bound {T H : X → X → ℝ} (ht : ∀ x, probRow (T x))
    (hh : ∀ x, probRow (H x)) {b p q : X → ℝ} (hb : ∀ x y, b y ≤ T x y)
    (hb1 : ∑ y, b y ≤ 1) (hp : probRow p) (hq : probRow q)
    (fixed : propagate T q = q) (n : ℕ) :
    rowGap (propagate H ((propagate T)^[n] p)) (propagate H q) ≤
      2 * (1 - ∑ y, b y)^n := by
  have law : ∀ k, probRow ((propagate T)^[k] p) := by
    intro k
    induction k with
    | zero => exact hp
    | succ k ih => rw [Function.iterate_succ_apply']; exact propagate_prob ht ih
  have small := row_contraction hh (b := fun _ => 0) (fun x y => (hh x).1 y) (law n) hq
  simp only [sum_const_zero, sub_zero, mul_one] at small
  have h := iterated_row_bound ht hb hb1 hp hq n
  have eq : ∀ j : ℕ, (propagate T)^[j] q = q := by
    intro j
    induction j with
    | zero => rfl
    | succ k ih => rw [Function.iterate_succ_apply', ih, fixed]
  rw [eq] at h
  refine small.trans (h.trans (mul_le_mul_of_nonneg_right ?_ (pow_nonneg (sub_nonneg.mpr hb1) n)))
  calc
    rowGap p q ≤ ∑ x, (p x + q x) := sum_le_sum fun x _ =>
      (abs_sub_le _ 0 _).trans (by
        rw [sub_zero, zero_sub, abs_neg, abs_of_nonneg (hp.1 _), abs_of_nonneg (hq.1 _)])
    _ = 2 := by rw [sum_add_distrib, hp.2, hq.2]; norm_num

theorem projected_gap {A : Type*} [Fintype A] [DecidableEq A] (a : X → A)
    (p q : X → ℝ) :
    rowGap (fun i => ∑ x, if a x = i then p x else 0)
      (fun i => ∑ x, if a x = i then q x else 0) ≤ rowGap p q := by
  calc
    _ ≤ ∑ i, ∑ x, if a x = i then |p x - q x| else 0 := by
      apply sum_le_sum
      intro i _
      rw [← sum_sub_distrib]
      refine (abs_sum_le_sum_abs _ _).trans ?_
      exact sum_le_sum fun x _ => by by_cases h : a x = i <;> simp [h]
    _ = _ := by rw [sum_comm]; simp [rowGap]

theorem invariant_visit [Nonempty X] {T H : X → X → ℝ}
    (ht : ∀ x, probRow (T x)) (hpos : ∀ x y, 0 < T x y)
    {p q : X → ℝ} (hp : probRow p) (hq : probRow q)
    (hpt : propagate T p = p) (hph : propagate H p = p)
    (hqt : propagate T q = q) : q = p ∧ propagate H (propagate T q) = p := by
  have heq : q = p := (free_stationary ht hpos).unique ⟨hq,hqt⟩ ⟨hp,hpt⟩
  exact ⟨heq, by rw [heq, hpt, hph]⟩

end
end Formal
