import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Subtree counting and power-law rates (meaning.formal: T2)

In a complete `q`-ary tree the receiver's ancestor at height `h` covers a block of `q^h`
consecutive leaves, in which the receiver sits at offset `d < q^h`. The block lies at distance
below `c` iff `d < c` and `q^h - 1 - d < c`.
-/

namespace Formal

/-- The height-`h` block lies within distance below `c` of the receiver. -/
def BlockWithin (Q d c : ℕ) : Prop := d < c ∧ Q - 1 - d < c

/-- T2: a block of at most `c` leaves lies within distance below `c`. -/
theorem blockWithin_of_le {Q d c : ℕ} (hd : d < Q) (hQ : Q ≤ c) : BlockWithin Q d c := by
  unfold BlockWithin; omega

/-- T2: a block within distance below `c` has at most `2c - 1` leaves. -/
theorem le_of_blockWithin {Q d c : ℕ} (hd : d < Q) (hw : BlockWithin Q d c) : Q ≤ 2 * c - 1 := by
  unfold BlockWithin at hw; omega

/-- `l^h` as a power of `q^h` with exponent `-α`, `α = log(1/l) / log q`. -/
theorem pow_eq_rpow_neg {q : ℕ} (hq : 1 < q) {l : ℝ} (hl0 : 0 < l) (h : ℕ) :
    l ^ h = ((q : ℝ) ^ h) ^ (-(Real.log (1 / l) / Real.log q)) := by
  have hq' : (0 : ℝ) < q := by exact_mod_cast (lt_trans zero_lt_one hq)
  have hlogq : Real.log q ≠ 0 := (Real.log_pos (by exact_mod_cast hq)).ne'
  rw [Real.rpow_def_of_pos (pow_pos hq' h), Real.log_pow,
    ← Real.exp_log (pow_pos hl0 h), Real.log_pow]
  congr 1
  rw [one_div, Real.log_inv]
  field_simp

/-- T2: with `c < q^(h+1)` and `q^h ≤ 2c - 1`, the weight `l^h` is a power law in `c`. -/
theorem tree_rate_bounds {q : ℕ} (hq : 1 < q) {l : ℝ} (hl0 : 0 < l) (hl1 : l < 1)
    {h c : ℕ} (hc : 0 < c) (h1 : c < q ^ (h + 1)) (h2 : q ^ h ≤ 2 * c - 1) :
    ((2 * c - 1 : ℕ) : ℝ) ^ (-(Real.log (1 / l) / Real.log q)) ≤ l ^ h ∧
      l ^ h < (c : ℝ) ^ (-(Real.log (1 / l) / Real.log q)) / l := by
  have hq' : (0 : ℝ) < q := by exact_mod_cast (lt_trans zero_lt_one hq)
  have h1l : 1 < 1 / l := by rw [lt_div_iff₀ hl0]; linarith
  have hα : 0 < Real.log (1 / l) / Real.log q :=
    div_pos (Real.log_pos h1l) (Real.log_pos (by exact_mod_cast hq))
  constructor
  · rw [pow_eq_rpow_neg hq hl0 h]
    apply Real.rpow_le_rpow_of_nonpos (pow_pos hq' h) _ (by linarith)
    exact_mod_cast h2
  · have e : l ^ (h + 1) = ((q : ℝ) ^ (h + 1)) ^ (-(Real.log (1 / l) / Real.log q)) :=
      pow_eq_rpow_neg hq hl0 (h + 1)
    have hlt : ((q : ℝ) ^ (h + 1)) ^ (-(Real.log (1 / l) / Real.log q))
        < (c : ℝ) ^ (-(Real.log (1 / l) / Real.log q)) :=
      Real.rpow_lt_rpow_of_neg (by exact_mod_cast hc) (by exact_mod_cast h1) (by linarith)
    rw [lt_div_iff₀ hl0, ← pow_succ, e]
    exact hlt

instance (Q d c : ℕ) : Decidable (BlockWithin Q d c) := by
  unfold BlockWithin; infer_instance

/-- T2: `h_c`, the highest height (up to the tree's depth `D`) whose block lies within distance
below `c`, satisfies `c < q^(h_c+1)` and `q^h_c ≤ 2c - 1`. -/
theorem tree_height_bounds {q p c D : ℕ} (hq : 1 < q) (hc : 0 < c) (hD : Nat.log q c ≤ D) :
    c < q ^ (Nat.findGreatest (fun h => BlockWithin (q ^ h) (p % q ^ h) c) D + 1) ∧
      q ^ (Nat.findGreatest (fun h => BlockWithin (q ^ h) (p % q ^ h) c) D) ≤ 2 * c - 1 := by
  set hc' := Nat.findGreatest (fun h => BlockWithin (q ^ h) (p % q ^ h) c) D with hdef
  have hq0 : 0 < q := lt_trans zero_lt_one hq
  have hP : ∀ h, q ^ h ≤ c → BlockWithin (q ^ h) (p % q ^ h) c := fun h hle =>
    blockWithin_of_le (Nat.mod_lt _ (pow_pos hq0 h)) hle
  have hk : q ^ Nat.log q c ≤ c := Nat.pow_log_le_self q hc.ne'
  have hle : Nat.log q c ≤ hc' := Nat.le_findGreatest hD (hP _ hk)
  constructor
  · calc c < q ^ (Nat.log q c + 1) := Nat.lt_pow_succ_log_self hq c
      _ ≤ q ^ (hc' + 1) := Nat.pow_le_pow_right hq0 (by omega)
  · have hspec : BlockWithin (q ^ hc') (p % q ^ hc') c :=
      Nat.findGreatest_spec (P := fun h => BlockWithin (q ^ h) (p % q ^ h) c) hD (hP _ hk)
    exact le_of_blockWithin (Nat.mod_lt _ (pow_pos hq0 hc')) hspec
/-- T3. A zero eigenvalue still has weight one at height zero. The height bound
forces positive height once the reach is at least the branching factor. -/
theorem zero_mode_bound {q h c : ℕ} (h1 : c < q ^ (h + 1)) :
    Antitone (fun t : ℕ => if t < q then (1 : ℝ) else 0) ∧
      (0 : ℝ) ^ h ≤ if c < q then 1 else 0 := by
  constructor
  · intro a b hab
    dsimp
    split_ifs <;> norm_num
    omega
  · cases h with
    | zero => simp at h1; simp [h1]
    | succ h => simp only [zero_pow (Nat.succ_ne_zero h)]; split <;> norm_num

end Formal
