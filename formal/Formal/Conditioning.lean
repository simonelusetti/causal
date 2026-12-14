import Formal.Chord
import Formal.Modes
import Mathlib.Tactic.Linarith

/-! Conditional path probabilities. A trace contains all draws, including overwritten tokens. -/
open Finset Function
namespace Formal
noncomputable section

variable {P V : Type*} [DecidableEq P] [DecidableEq V] [Fintype V]

def lastState (x : P → V) : List (P × V) → P → V
  | [] => x
  | (i,v) :: tail => lastState (update x i v) tail

omit [DecidableEq V] [Fintype V] in
theorem untouched (x : P → V) (t : List (P × V)) (j : P)
    (hj : j ∉ t.map Prod.fst) : lastState x t j = x j := by
  induction t generalizing x with
  | nil => rfl
  | cons iv t ih =>
    rcases iv with ⟨i,v⟩
    simp only [List.map_cons, List.mem_cons, not_or] at hj
    rw [lastState, ih _ hj.2, update_of_ne hj.1]

def pathFree (C : Conditionals P V) (x : P → V) : List (P × V) → ℝ
  | [] => 1
  | (i,v) :: t => C.f i x v * pathFree C (update x i v) t

def pathProposal (C : Conditionals P V) (S : Finset P) (a x : P → V) :
    List (P × V) → ℝ
  | [] => 1
  | (i,v) :: t =>
    (if i ∈ S ∧ i ∉ t.map Prod.fst then (if v = a i then 1 else 0) else C.f i x v) *
      pathProposal C S a (update x i v) t

def pathWeight (C : Conditionals P V) (S : Finset P) (a x : P → V) :
    List (P × V) → ℝ
  | [] => 1
  | (i,v) :: t =>
    (if i ∈ S ∧ i ∉ t.map Prod.fst then C.f i x (a i) else 1) *
      pathWeight C S a (update x i v) t

omit [DecidableEq V] in
theorem pathWeight_pos (C : Conditionals P V) (S : Finset P) (a x : P → V)
    (t : List (P × V)) : 0 < pathWeight C S a x t := by
  induction t generalizing x with
  | nil => exact zero_lt_one
  | cons iv t ih =>
    rcases iv with ⟨i,v⟩
    rw [pathWeight]
    refine mul_pos ?_ (ih _)
    split
    · exact C.pos _ _ _
    · exact zero_lt_one

/-- The induction hypothesis constrains only the sites still written in the suffix. -/
theorem last_draw_factor (C : Conditionals P V) (S : Finset P) (a x : P → V)
    (t : List (P × V)) (cover : ∀ i ∈ S, i ∈ t.map Prod.fst) :
    pathProposal C S a x t * pathWeight C S a x t =
      if ∀ i ∈ S, lastState x t i = a i then pathFree C x t else 0 := by
  classical
  suffices hh : ∀ (u : List (P × V)) (y : P → V),
      pathProposal C S a y u * pathWeight C S a y u =
      if ∀ i ∈ S, i ∈ u.map Prod.fst → lastState y u i = a i then pathFree C y u else 0 by
    rw [hh]
    have e : (∀ i ∈ S, i ∈ t.map Prod.fst → lastState x t i = a i) ↔
        (∀ i ∈ S, lastState x t i = a i) :=
      ⟨fun h i hi => h i hi (cover i hi), fun h i hi _ => h i hi⟩
    simp only [e]
  intro u
  induction u with
  | nil => intro y; simp [pathProposal, pathWeight, pathFree]
  | cons iv u ih =>
    rcases iv with ⟨i,v⟩
    intro y
    let y' := update y i v
    let ok := ∀ j ∈ S, j ∈ u.map Prod.fst → lastState y' u j = a j
    let mark := i ∈ S ∧ i ∉ u.map Prod.fst
    have e : (∀ j ∈ S, j ∈ ((i,v) :: u).map Prod.fst →
        lastState y ((i,v) :: u) j = a j) ↔ (mark → v = a i) ∧ ok := by
      constructor
      · intro h
        refine ⟨fun hm => ?_, fun j hj hj' => h j hj (List.mem_cons_of_mem _ hj')⟩
        have h' := h i hm.1 (by simp)
        rw [lastState, untouched _ _ _ hm.2, update_self] at h'
        exact h'
      · rintro ⟨h,ht⟩ j hj hj'
        rcases List.mem_cons.mp hj' with eq | hj'
        · change j = i at eq
          subst j
          by_cases hmem : i ∈ u.map Prod.fst
          · exact ht i hj hmem
          rw [lastState, untouched _ _ _ hmem, update_self]
          exact h ⟨hj,hmem⟩
        · exact ht j hj hj'
    rw [pathProposal, pathWeight, mul_mul_mul_comm, ih, pathFree, if_congr e rfl rfl]
    by_cases hm : mark
    · by_cases hv : v = a i
      · subst v
        simp [mark, y', ok, show i ∈ S ∧ i ∉ u.map Prod.fst from hm, mul_ite]
      · simp [mark, show i ∈ S ∧ i ∉ u.map Prod.fst from hm, hv]
    · have hnot : ¬ (i ∈ S ∧ i ∉ u.map Prod.fst) := hm
      rw [ite_eq_right hnot, ite_eq_right hnot, mul_one]
      simp [hm, ok, y', mul_ite]

omit [DecidableEq V] in
theorem pathWeight_le_one (C : Conditionals P V) (S : Finset P) (a x : P → V)
    (t : List (P × V)) : pathWeight C S a x t ≤ 1 := by
  induction t generalizing x with
  | nil => exact le_rfl
  | cons iv t ih =>
    rcases iv with ⟨i,v⟩
    rw [pathWeight]
    refine (mul_le_of_le_one_left (pathWeight_pos _ _ _ _ _).le ?_).trans (ih _)
    split
    · exact (single_le_sum (f := C.f i x) (fun j _ => (C.pos _ _ _).le)
        (mem_univ (a i))).trans_eq (C.sum_one i x)
    · exact le_rfl

variable {Ω : Type*} [Fintype Ω]

theorem weighted_readout (p r w z : Ω → ℝ) (event : Ω → Prop) [DecidablePred event]
    (factor : ∀ x, r x * w x = if event x then p x else 0) :
    (∑ x, r x * w x * z x) / (∑ x, r x * w x) =
    (∑ x ∈ univ.filter event, p x * z x) / (∑ x ∈ univ.filter event, p x) := by
  simp only [factor, ite_mul, zero_mul, sum_filter]

/-- All starts and both scan orders may be random. The same base mass is used
for the two path laws. This equality is for a whole observation cell. -/
theorem path_cell_sum (C : Conditionals P V) (S : Finset P) (a : P → V)
    (startAt : Ω → P → V) (traceAt : Ω → List (P × V)) (base z : Ω → ℝ)
    (cover : ∀ o i, i ∈ S → i ∈ (traceAt o).map Prod.fst) :
    (∑ o, base o * pathProposal C S a (startAt o) (traceAt o) *
      pathWeight C S a (startAt o) (traceAt o) * z o) =
    ∑ o ∈ univ.filter (fun o => ∀ i ∈ S, lastState (startAt o) (traceAt o) i = a i),
      base o * pathFree C (startAt o) (traceAt o) * z o := by
  rw [sum_filter]
  refine sum_congr rfl fun o _ => ?_
  rw [mul_assoc (base o) (pathProposal ..), last_draw_factor C S a _ _ (cover o)]
  split <;> simp

/-- The weighted estimator satisfies the same cell equations used in modes.D2. -/
theorem corrected_cell {A : Type*} [Fintype A] [DecidableEq A]
    (p z : Ω → ℝ) (obs : Ω → A) (r w : A → Ω → ℝ)
    (factor : ∀ a x, r a x * w a x = if obs x = a then p x else 0)
    (pos : ∀ a, 0 < ∑ x, r a x * w a x) :
    CellMean p z obs (fun a =>
      (∑ x, r a x * w a x * z x) / (∑ x, r a x * w a x)) := by
  intro a
  let d := ∑ x, r a x * w a x
  let n := ∑ x, r a x * w a x * z x
  have hd : (∑ x ∈ univ.filter (fun x => obs x = a), p x) = d := by
    simp only [d, factor, sum_filter]
  have hn : (∑ x ∈ univ.filter (fun x => obs x = a), p x * z x) = n := by
    simp only [n, factor, ite_mul, zero_mul, sum_filter]
  simp only [mul_sub, sum_sub_distrib, ← sum_mul]
  rw [hd, hn]
  exact sub_eq_zero.mpr (mul_div_cancel₀ _ (pos a).ne').symm

end
end Formal
