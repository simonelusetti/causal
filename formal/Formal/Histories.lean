import Formal.FreeSweep
import Formal.Conditioning
import Mathlib.Data.Fintype.Pi

/-! Sum over every draw, including draws overwritten by later visits. -/
open Finset Function
namespace Formal
noncomputable section
variable {P V : Type*} [DecidableEq P] [DecidableEq V] [Fintype V]

def draws : (s : List P) → (Fin s.length → V) → List (P × V)
  | [], _ => []
  | i :: s, v => (i, v 0) :: draws s (fun j => v j.succ)

omit [DecidableEq P] [DecidableEq V] [Fintype V] in
theorem draws_sites (s : List P) (v : Fin s.length → V) :
    (draws s v).map Prod.fst = s := by
  induction s with
  | nil => rfl
  | cons i s ih => simp [draws, ih]

omit [DecidableEq P] [DecidableEq V] in
theorem draws_sum (i : P) (s : List P) (f : List (P × V) → ℝ) :
    ∑ v : Fin (i :: s).length → V, f (draws (i :: s) v) =
      ∑ a : V, ∑ v : Fin s.length → V, f ((i,a) :: draws s v) := by
  let e := Fin.consEquiv (n := s.length) (fun _ => V)
  rw [← Fintype.sum_prod_type']
  refine Fintype.sum_equiv e.symm _ _ ?_
  intro v
  rfl

theorem proposal_total (C : Conditionals P V) (x a : P → V) (S : Finset P) (s : List P) :
    ∑ v : Fin s.length → V, pathProposal C S a x (draws s v) = 1 := by
  induction s generalizing x with
  | nil => simp [draws, pathProposal]
  | cons i s ih =>
    rw [draws_sum i s (pathProposal C S a x)]
    simp only [pathProposal, draws_sites, ← mul_sum, ih, mul_one]
    by_cases h : i ∈ S ∧ i ∉ s
    · simp [h]
    · simp [h, C.sum_one]

theorem draws_readout (C : Conditionals P V) (x : P → V) (s : List P)
    (g : (P → V) → ℝ) [Fintype P] :
    (∑ v : Fin s.length → V, pathFree C x (draws s v) * g (lastState x (draws s v))) =
      ∑ y, scanMass C s x y * g y := by
  induction s generalizing x with
  | nil => simp [draws, pathFree, lastState, scanMass]
  | cons i s ih =>
    rw [draws_sum i s (fun t => pathFree C x t * g (lastState x t))]
    simp only [pathFree, lastState, mul_assoc, ← mul_sum, ih]
    simp only [scanMass, sum_mul, mul_sum, mul_assoc]
    rw [sum_comm]

theorem corrected_scan (C : Conditionals P V) (x a : P → V) (S : Finset P)
    (s : List P) (cover : ∀ i ∈ S, i ∈ s) (g : (P → V) → ℝ) [Fintype P] :
    (∑ v : Fin s.length → V, pathProposal C S a x (draws s v) *
      pathWeight C S a x (draws s v) * g (lastState x (draws s v))) =
      ∑ y, scanMass C s x y * (if ∀ i ∈ S, y i = a i then g y else 0) := by
  rw [← draws_readout C x s (fun y => if ∀ i ∈ S, y i = a i then g y else 0)]
  refine sum_congr rfl fun v _ => ?_
  rw [last_draw_factor C S a x _ (by rw [draws_sites]; exact cover)]
  split <;> simp

theorem scan_append [Fintype P] (C : Conditionals P V) (s t : List P) (x y : P → V) :
    scanMass C (s ++ t) x y = ∑ z, scanMass C s x z * scanMass C t z y := by
  induction s generalizing x with
  | nil => simp [scanMass]
  | cons i s ih =>
    simp only [List.cons_append, scanMass, ih, sum_mul, mul_sum, mul_assoc]
    rw [sum_comm]

/-- First average over two independent orders, then over the starting law. -/
theorem mixture_visit [Fintype P] {I J : Type*} [Fintype I] [Fintype J]
    (C : Conditionals P V) (s : I → List P) (t : J → List P)
    (w : I → ℝ) (u : J → ℝ) (p : (P → V) → ℝ) (y : P → V) :
    (∑ x, p x * ∑ i, w i * ∑ j, u j * scanMass C (s i ++ t j) x y) =
      ∑ z, (∑ x, p x * orderMixture C s w x z) * orderMixture C t u z y := by
  have step (x : P → V) (i : I) :
      (∑ j, u j * scanMass C (s i ++ t j) x y) =
        ∑ z, scanMass C (s i) x z * orderMixture C t u z y := by
    simp only [scan_append, orderMixture, mul_sum]
    rw [sum_comm]
    exact sum_congr rfl fun z _ => sum_congr rfl fun j _ => mul_left_comm _ _ _
  have row (x : P → V) :
      (∑ i, w i * ∑ j, u j * scanMass C (s i ++ t j) x y) =
        ∑ z, orderMixture C s w x z * orderMixture C t u z y := by
    simp_rw [step]
    simp only [orderMixture, sum_mul, mul_sum, mul_assoc]
    rw [sum_comm]
    exact sum_congr rfl fun _ _ => sum_comm
  simp_rw [row]
  simp only [sum_mul, mul_sum, mul_assoc]
  rw [sum_comm]

end
end Formal
