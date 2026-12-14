import Formal.Chord

/-!
# Meaning and form (meaning.formal: D10, D11, C6)
-/

open Finset

namespace Formal

variable {P V : Type*} [Fintype P] [DecidableEq P] [Fintype V] [DecidableEq V]

/-- Receiver position and distances: the receiver is at distance 0, every other position
at distance at least 1. -/
structure Geometry (P : Type*) where
  r : P
  dist : P → ℕ
  dist_r : dist r = 0
  dist_pos : ∀ k, k ≠ r → 1 ≤ dist k

/-- D11: the far words at reach `c`. -/
def far (G : Geometry P) (c : ℕ) : Finset P := univ.filter (fun k => c ≤ G.dist k)

/-- D10: what the clipped set `S` says about the receiver, against a prior `ν`.
`W` chooses a window for each clipped set. -/
noncomputable def logUpdate (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν : V → ℝ) (S : Finset P) (x : P → V) (v : V) : ℝ :=
  Real.log (chord C R G.r S x (W S) v) - Real.log (ν v)

/-- The whole update: every context position clipped. -/
noncomputable def total (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν : V → ℝ) (x : P → V) (v : V) : ℝ :=
  logUpdate C R G W ν (univ.erase G.r) x v

/-- D11: meaning at reach `c`. -/
noncomputable def meaning (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν : V → ℝ) (c : ℕ) (x : P → V) (v : V) : ℝ :=
  logUpdate C R G W ν (far G c) x v

/-- D11: form at reach `c`. -/
noncomputable def form (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν : V → ℝ) (c : ℕ) (x : P → V) (v : V) : ℝ :=
  total C R G W ν x v - meaning C R G W ν c x v

/-- The prior does not depend on the sentence (C5 (i) with nothing clipped). -/
theorem prior_indep (C : Conditionals P V) (R : Rule P V) (r : P) (x x' : P → V)
    (W : Finset ℕ) : chord C R r ∅ x W = chord C R r ∅ x' W :=
  chord_congr C R r (fun k hk => absurd hk (Finset.notMem_empty k)) W

/-- C6: the split is exact. -/
theorem split (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν : V → ℝ) (c : ℕ) (x : P → V) (v : V) :
    total C R G W ν x v = meaning C R G W ν c x v + form C R G W ν c x v := by
  unfold form; ring

theorem far_one (G : Geometry P) : far G 1 = univ.erase G.r := by
  ext k
  simp only [far, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_erase, and_true]
  constructor
  · intro h hk
    subst hk
    rw [G.dist_r] at h
    omega
  · intro hk
    exact G.dist_pos k hk

/-- C6: at reach 1 everything is meaning. -/
theorem meaning_one (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν : V → ℝ) (x : P → V) (v : V) :
    meaning C R G W ν 1 x v = total C R G W ν x v := by
  unfold meaning total
  rw [far_one]

/-- C6: with no far words and the chain prior, meaning is zero. -/
theorem meaning_empty (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) {ν : V → ℝ} {c : ℕ} (hc : far G c = ∅) (x : P → V) (v : V)
    (hν : ν v = chord C R G.r ∅ x (W ∅) v) :
    meaning C R G W ν c x v = 0 := by
  unfold meaning logUpdate
  rw [hc, hν, sub_self]

/-! ## C12: what the prior changes -/

theorem meaning_swap (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν ν' : V → ℝ) (c : ℕ) (x : P → V) (v : V) :
    meaning C R G W ν' c x v = meaning C R G W ν c x v + (Real.log (ν v) - Real.log (ν' v)) := by
  unfold meaning logUpdate; ring

theorem form_swap (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν ν' : V → ℝ) (c : ℕ) (x : P → V) (v : V) :
    form C R G W ν' c x v = form C R G W ν c x v := by
  unfold form total meaning logUpdate; ring

theorem meaning_sub_swap (C : Conditionals P V) (R : Rule P V) (G : Geometry P)
    (W : Finset P → Finset ℕ) (ν ν' : V → ℝ) (c c' : ℕ) (x : P → V) (v : V) :
    meaning C R G W ν' c x v - meaning C R G W ν' c' x v
      = meaning C R G W ν c x v - meaning C R G W ν c' x v := by
  unfold meaning logUpdate; ring

end Formal
