import Formal.Chord

/-!
# Joint laws and the remaining setting claims (meaning.formal: C2, C3, C7, C11)
-/

open Finset Function

namespace Formal

noncomputable section

variable {P V : Type*} [Fintype P] [DecidableEq P] [Fintype V] [DecidableEq V]

instance (S : Finset P) (x y : P → V) : Decidable (AgreeOn S x y) := by
  unfold AgreeOn; infer_instance

/-! ## Joint laws (D3) -/

/-- A strictly positive joint law on sentences (not necessarily normalised). -/
structure Joint (P V : Type*) where
  p : (P → V) → ℝ
  pos : ∀ y, 0 < p y

/-- D3: the single-site conditional of a joint law. -/
def condSite (J : Joint P V) (k : P) (y : P → V) (v : V) : ℝ :=
  J.p (update y k v) / ∑ w, J.p (update y k w)

/-- D3: compatibility of the model's conditionals with a joint law. -/
def Compatible (C : Conditionals P V) (J : Joint P V) : Prop :=
  ∀ k y v, C.f k y v = condSite J k y v

/-! ## C2: incompatibility from a violated pair identity -/

/-- The sentence `z` with `a` at `i` and then `b` at `k`. -/
def pair (z : P → V) (i k : P) (a b : V) : P → V := update (update z i a) k b

theorem update_pair_i {z : P → V} {i k : P} (h : i ≠ k) (a a' b : V) :
    update (pair z i k a b) i a' = pair z i k a' b := by
  unfold pair
  rw [update_comm h.symm, update_idem]

theorem update_pair_k (z : P → V) (i k : P) (a b b' : V) :
    update (pair z i k a b) k b' = pair z i k a b' := by
  unfold pair
  rw [update_idem]

/-- The necessary direction of Arnold–Press (L3), proven: a compatible pair of conditionals
has additive log-ratio. -/
theorem compatible_pair_identity [Nonempty V] {C : Conditionals P V} {J : Joint P V}
    (hc : Compatible C J) {i k : P} (h : i ≠ k) (z : P → V) :
    ∃ u w : V → ℝ, ∀ a b, Real.log (C.f i (pair z i k a b) a)
      - Real.log (C.f k (pair z i k a b) b) = u a + w b := by
  refine ⟨fun a => Real.log (∑ b', J.p (pair z i k a b')),
    fun b => -Real.log (∑ a', J.p (pair z i k a' b)), fun a b => ?_⟩
  rw [hc, hc]
  unfold condSite
  simp only [update_pair_i h, update_pair_k]
  have hp := J.pos (pair z i k a b)
  have h1 : 0 < ∑ a', J.p (pair z i k a' b) := Finset.sum_pos (fun _ _ => J.pos _) univ_nonempty
  have h2 : 0 < ∑ b', J.p (pair z i k a b') := Finset.sum_pos (fun _ _ => J.pos _) univ_nonempty
  rw [Real.log_div hp.ne' h1.ne', Real.log_div hp.ne' h2.ne']
  ring

/-- C2: if the pair identity fails for some pair, no joint law has these conditionals. -/
theorem not_compatible_of_violation [Nonempty V] {C : Conditionals P V} {i k : P}
    (h : i ≠ k) (z : P → V)
    (hviol : ¬ ∃ u w : V → ℝ, ∀ a b, Real.log (C.f i (pair z i k a b) a)
      - Real.log (C.f k (pair z i k a b) b) = u a + w b) :
    ∀ J : Joint P V, ¬ Compatible C J :=
  fun _J hc => hviol (compatible_pair_identity hc h z)

/-! ## C3: the weak-coupling condition fails -/

/-- Total variation distance between two functions on `V`. -/
def tv (p q : V → ℝ) : ℝ := (1 / 2) * ∑ v, |p v - q v|

/-- D4: `D` dominates every change of a prediction caused by changing one position. -/
def DobrushinBound (C : Conditionals P V) (D : P → P → ℝ) : Prop :=
  ∀ i k (y y' : P → V), (∀ j, j ≠ i → y j = y' j) → tv (C.f k y) (C.f k y') ≤ D i k

/-- D4: the weak-coupling condition. -/
def WeakCoupling (C : Conditionals P V) : Prop :=
  ∃ D, DobrushinBound C D ∧ ∀ k, ∑ i ∈ univ.erase k, D i k < 1

/-- C3: one sentence and one position where single swaps add up to at least one rule out
weak coupling. -/
theorem not_weakCoupling (C : Conditionals P V) {k : P} {x : P → V} (s : P → P → V)
    (hs : ∀ i j, j ≠ i → s i j = x j)
    (hO2 : 1 ≤ ∑ i ∈ univ.erase k, tv (C.f k x) (C.f k (s i))) : ¬ WeakCoupling C := by
  rintro ⟨D, hD, hsum⟩
  have hle : ∑ i ∈ univ.erase k, tv (C.f k x) (C.f k (s i)) ≤ ∑ i ∈ univ.erase k, D i k :=
    Finset.sum_le_sum (fun i _ => hD i k x (s i) (fun j hj => (hs i j hj).symm))
  linarith [hsum k]

/-! ## C7: in a joint whose chain is stationary on the window, the chord is the conditional -/

/-- The joint law conditioned on agreeing with `x` on `S`. -/
def condLaw (J : Joint P V) (S : Finset P) (x : P → V) (y : P → V) : ℝ :=
  (if AgreeOn S y x then J.p y else 0) / ∑ y', (if AgreeOn S y' x then J.p y' else 0)

/-- The receiver's conditional marginal given `x_S`. -/
def condMarg (J : Joint P V) (S : Finset P) (x : P → V) (r : P) (v : V) : ℝ :=
  ∑ y, if y r = v then condLaw J S x y else 0

/-- Summing over sentences = summing over sentences with `y r = v`, then over the value at `r`. -/
theorem sum_fiber_update (r : P) (v : V) (Φ : (P → V) → ℝ) :
    ∑ y, Φ y = ∑ y ∈ univ.filter (fun y : P → V => y r = v), ∑ w, Φ (update y r w) := by
  have hfib : ∀ w, ∑ y ∈ univ.filter (fun y : P → V => y r = v), Φ (update y r w)
      = ∑ y ∈ univ.filter (fun y : P → V => y r = w), Φ y := by
    intro w
    apply Finset.sum_nbij' (fun y => update y r w) (fun y => update y r v)
    · intro y _; simp
    · intro y _; simp
    · intro y hy
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hy
      rw [update_idem, ← hy, update_eq_self]
    · intro y hy
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hy
      rw [update_idem, ← hy, update_eq_self]
    · intro y _; rfl
  rw [Finset.sum_comm, Finset.sum_congr rfl (fun w _ => hfib w)]
  exact (Finset.sum_fiberwise univ (fun y : P → V => y r) Φ).symm

/-- Averaging the receiver's conditional against the joint: the key identity. -/
theorem sum_mul_condSite [Nonempty V] (J : Joint P V) (r : P) (v : V) (G : (P → V) → ℝ)
    (hG : ∀ y w, G (update y r w) = G y) :
    ∑ y, G y * J.p y * condSite J r y v = ∑ y, if y r = v then G y * J.p y else 0 := by
  rw [sum_fiber_update r v (fun y => G y * J.p y * condSite J r y v),
    sum_fiber_update r v (fun y => if y r = v then G y * J.p y else 0)]
  refine Finset.sum_congr rfl (fun y _ => ?_)
  have hD : 0 < ∑ w, J.p (update y r w) := Finset.sum_pos (fun _ _ => J.pos _) univ_nonempty
  have hcs : ∀ w, condSite J r (update y r w) v
      = J.p (update y r v) / ∑ w', J.p (update y r w') := by
    intro w; unfold condSite; simp only [update_idem]
  simp only [hG, hcs, update_self]
  rw [Finset.sum_ite_eq']
  simp only [Finset.mem_univ, ite_true]
  rw [← Finset.sum_mul, ← Finset.mul_sum]
  field_simp

/-- C7. -/
theorem chord_joint [Nonempty V] {C : Conditionals P V} {J : Joint P V} (hc : Compatible C J)
    {R : Rule P V} {r : P} {S : Finset P} (hr : r ∉ S) {x : P → V} {W : Finset ℕ}
    (hW : W.Nonempty)
    (hstat : ∀ t ∈ W, ∀ y, ∑ z, law R S x t z * R.Kpre S z y = condLaw J S x y) (v : V) :
    chord C R r S x W v = condMarg J S x r v := by
  have hGinv : ∀ y w, (if AgreeOn S (update y r w) x then (1 : ℝ) else 0)
      = (if AgreeOn S y x then (1 : ℝ) else 0) := by
    intro y w
    have hiff : AgreeOn S (update y r w) x ↔ AgreeOn S y x := by
      constructor <;> intro h k hk
      · have hkr : k ≠ r := fun e => hr (e ▸ hk)
        rw [← update_of_ne hkr w y]; exact h k hk
      · have hkr : k ≠ r := fun e => hr (e ▸ hk)
        rw [update_of_ne hkr]; exact h k hk
    simp only [hiff]
  have key : ∑ y, (if AgreeOn S y x then (1 : ℝ) else 0) * J.p y * condSite J r y v
      = ∑ y, if y r = v then (if AgreeOn S y x then (1 : ℝ) else 0) * J.p y else 0 :=
    sum_mul_condSite J r v (fun y => if AgreeOn S y x then (1 : ℝ) else 0) hGinv
  have hread : ∀ t ∈ W, readout C R r S x t v = condMarg J S x r v := by
    intro t ht
    rw [show readout C R r S x t v = ∑ y, condLaw J S x y * condSite J r y v by
      unfold readout; simp only [hstat t ht, hc r]]
    unfold condMarg
    set Z := ∑ y', (if AgreeOn S y' x then J.p y' else 0) with hZ
    have hcl : ∀ y, condLaw J S x y = Z⁻¹ * ((if AgreeOn S y x then (1 : ℝ) else 0) * J.p y) := by
      intro y; unfold condLaw; rw [← hZ]; split_ifs <;> simp [div_eq_inv_mul]
    simp only [hcl]
    calc ∑ y, Z⁻¹ * ((if AgreeOn S y x then (1 : ℝ) else 0) * J.p y) * condSite J r y v
        = Z⁻¹ * ∑ y, (if AgreeOn S y x then (1 : ℝ) else 0) * J.p y * condSite J r y v := by
          rw [Finset.mul_sum]; refine Finset.sum_congr rfl (fun y _ => ?_); ring
      _ = Z⁻¹ * ∑ y, (if y r = v then (if AgreeOn S y x then (1 : ℝ) else 0) * J.p y else 0) := by
          rw [key]
      _ = ∑ y, (if y r = v then Z⁻¹ * ((if AgreeOn S y x then (1 : ℝ) else 0) * J.p y) else 0) := by
          rw [Finset.mul_sum]; refine Finset.sum_congr rfl (fun y _ => ?_); split_ifs <;> simp
  unfold chord
  rw [Finset.sum_congr rfl hread, Finset.sum_const, nsmul_eq_mul, ← mul_assoc,
    inv_mul_cancel₀ (Nat.cast_ne_zero.mpr hW.card_pos.ne'), one_mul]

/-! ## C11: receiving and sending in a joint -/

/-- The joint law of receiver `r` and position `j`, the rest held at `x`, at `(v, w)`. -/
def q2 (J : Joint P V) (x : P → V) (r j : P) (v w : V) : ℝ := J.p (pair x r j v w)

/-- With `r` and `j` free: the receiver's conditional. -/
def condPair (J : Joint P V) (x : P → V) (r j : P) (v : V) : ℝ :=
  (∑ w, q2 J x r j v w) / ∑ v', ∑ w, q2 J x r j v' w

/-- With `r` and `j` free: the conditional of `j`'s observed value. -/
def condPairJ (J : Joint P V) (x : P → V) (r j : P) : ℝ :=
  (∑ v', q2 J x r j v' (x j)) / ∑ v', ∑ w, q2 J x r j v' w

theorem pair_self {x : P → V} {r j : P} (h : j ≠ r) (v : V) :
    pair x r j v (x j) = update x r v := by
  unfold pair
  conv_rhs => rw [← update_eq_self j (update x r v)]
  rw [update_of_ne h]

/-- C11: what the receiver takes from `j` equals what the receiver says about `j`. -/
theorem receive_eq_send [Nonempty V] (J : Joint P V) (x : P → V) {r j : P} (h : j ≠ r) (v : V) :
    Real.log (condSite J r x v) - Real.log (condPair J x r j v)
      = Real.log (condSite J j (update x r v) (x j)) - Real.log (condPairJ J x r j) := by
  have hA : condSite J r x v = q2 J x r j v (x j) / ∑ v', q2 J x r j v' (x j) := by
    unfold condSite q2; simp only [pair_self h]
  have hB : condSite J j (update x r v) (x j) = q2 J x r j v (x j) / ∑ w, q2 J x r j v w := by
    unfold condSite q2 pair; rfl
  rw [hA, hB]
  unfold condPair condPairJ
  have hq : 0 < q2 J x r j v (x j) := J.pos _
  have hsA : 0 < ∑ v', q2 J x r j v' (x j) := Finset.sum_pos (fun _ _ => J.pos _) univ_nonempty
  have hsB : 0 < ∑ w, q2 J x r j v w := Finset.sum_pos (fun _ _ => J.pos _) univ_nonempty
  have hZ : 0 < ∑ v', ∑ w, q2 J x r j v' w :=
    Finset.sum_pos (fun _ _ => Finset.sum_pos (fun _ _ => J.pos _) univ_nonempty) univ_nonempty
  rw [Real.log_div hq.ne' hsA.ne', Real.log_div hsB.ne' hZ.ne', Real.log_div hq.ne' hsB.ne',
    Real.log_div hsA.ne' hZ.ne']
  ring

end

end Formal
