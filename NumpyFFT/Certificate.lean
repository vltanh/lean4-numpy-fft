module

public import NumpyFFT.Threshold

/-! Arithmetic certificate for skipping the cost comparison with no
change of decision. All powers here are exact integers. -/

@[expose] public section

namespace NumpyFFT

set_option maxRecDepth 4096
set_option exponentiation.threshold 2048
set_option maxHeartbeats 1000000

private theorem high (p : Nat) (hp : 2 ≤ p) (h : p ≤ 11) :
    p ^ 30 ≤ 3 ^ weight p := by
  have w : (List.range 12).all (fun x => decide (x < 2 ∨ x ^ 30 ≤ 3 ^ weight x)) = true := by decide
  have t := List.all_eq_true.mp w p (List.mem_range.mpr (by omega))
  exact (of_decide_eq_true t).resolve_left (by omega)

private theorem low (p k : Nat) (hk : k = 3 ∨ k = 6) (hp : 2 ≤ p) (h : p ≤ cap k) :
    3 ^ weight p ≤ p ^ (60 * k) := by
  have w : (List.range (cap k + 1)).all
      (fun x => decide (x < 2 ∨ 3 ^ weight x ≤ x ^ (60 * k))) = true := by
    rcases hk with rfl | rfl <;> decide
  have t := List.all_eq_true.mp w p (List.mem_range.mpr (by omega))
  exact (of_decide_eq_true t).resolve_left (by omega)

theorem cap_next :
    67 ^ (60 * 3) < 3 ^ weight 67 ∧ 151 ^ (60 * 6) < 3 ^ weight 151 := by decide

private theorem hi_prod (xs : List Nat) (hg : Good xs) (hm : largest xs ≤ 11) :
    (product xs) ^ 30 ≤ 3 ^ ((xs.map weight).sum) := by
  induction xs with
  | nil => simp [product]
  | cons p ps ih =>
    rw [largest] at hm
    rw [product, Nat.mul_pow, List.map_cons, List.sum_cons, Nat.pow_add]
    exact Nat.mul_le_mul (high p (hg p (by simp)) (by omega))
      (ih (fun x t => hg x (by simp [t])) (by omega))

private theorem lo_prod (xs : List Nat) (k : Nat) (hk : k = 3 ∨ k = 6)
    (hg : Good xs) (hm : largest xs ≤ cap k) :
    3 ^ ((xs.map weight).sum) ≤ (product xs) ^ (60 * k) := by
  induction xs with
  | nil => simp [product]
  | cons p ps ih =>
    rw [largest] at hm
    rw [product, Nat.mul_pow, List.map_cons, List.sum_cons, Nat.pow_add]
    exact Nat.mul_le_mul (low p k hk (hg p (by simp)) (by omega))
      (ih (fun x t => hg x (by simp [t])) (by omega))

private theorem bernoulli (n d j : Nat) :
    n ^ j * (n + j * d) ≤ (n + d) ^ (j + 1) := by
  induction j with
  | zero => simp
  | succ j ih =>
    have s := Nat.mul_le_mul_right (n + d) ih
    rw [Nat.pow_succ _ (j + 1)]
    apply Nat.le_trans _ s
    rw [Nat.pow_succ, Nat.mul_assoc, Nat.mul_assoc]
    apply Nat.mul_le_mul_left
    have t := Nat.mul_le_mul_right d (show n ≤ n + j * d by omega)
    rw [Nat.succ_mul, Nat.mul_add (n + j * d), Nat.mul_comm (n + j * d) n, ← Nat.add_assoc,
      Nat.mul_add n (n + j * d)]
    omega

theorem size_power {n m : Nat} (hn : 2 ≤ n) (hm : 2 * n ≤ m + 1) :
    n ^ (2 * n) ≤ m ^ m := by
  obtain ⟨j, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show m ≠ 0 by omega)
  let d := j + 1 - n
  have hd : n + d = j + 1 := by unfold d; omega
  have t := bernoulli n d j
  rw [hd] at t
  have v := Nat.mul_le_mul_right (n - 1) (show n ≤ j by omega)
  have u := Nat.mul_le_mul_left j (show n - 1 ≤ d by unfold d; omega)
  have e : n * n ≤ n + j * d := by
    rw [Nat.mul_sub, Nat.mul_one] at v
    omega
  have a := Nat.mul_le_mul_left (n ^ j) e
  rw [← Nat.pow_two, ← Nat.pow_add] at a
  exact Nat.le_trans (Nat.pow_le_pow_right (by omega) (by omega)) (Nat.le_trans a t)

theorem safe_cap {n m k : Nat} (hn : 2 ≤ n) (hm : 2 * n ≤ m + 1)
    (hk : k = 3 ∨ k = 6) (hg : largest (factors n) ≤ cap k)
    (hs : largest (factors m) ≤ 11) : score n ≤ k * score m := by
  have hn' : 0 < n := by omega
  have hm' : 0 < m := by omega
  have a := lo_prod _ k hk (good_factors hn') hg
  have b := hi_prod _ (good_factors hm') hs
  rw [(factor_spec n hn').1] at a
  rw [(factor_spec m hm').1] at b
  have u := Nat.pow_le_pow_left a n
  have v := Nat.pow_le_pow_left b (k * m)
  have z := Nat.pow_le_pow_left (size_power hn hm) (30 * k)
  rw [← Nat.pow_mul, ← Nat.pow_mul, Nat.mul_comm _ n] at u
  rw [← Nat.pow_mul, ← Nat.pow_mul, Nat.mul_comm ((factors m).map weight).sum (k * m)] at v
  rw [← Nat.pow_mul, ← Nat.pow_mul] at z
  have e : 2 * n * (30 * k) = 60 * k * n := by
    simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
  rw [e, show m * (30 * k) = 30 * (k * m) by simp [Nat.mul_assoc, Nat.mul_comm]] at z
  unfold score
  rw [← Nat.mul_assoc]
  exact (Nat.pow_le_pow_iff_right (by decide : 1 < 3)).mp (Nat.le_trans u (Nat.le_trans z v))

-- The early return leaves the full mixed-radix decision unchanged.
theorem decision_iff {n m k T : Nat} (hn : 50 ≤ n) (hm : 2 * n ≤ m + 1)
    (hk : k = 3 ∨ k = 6) (hT : T ≤ cap k) (hs : largest (factors m) ≤ 11) :
    (n < 50 ∨ largest (factors n) ≤ T ∨ score n ≤ k * score m) ↔ score n ≤ k * score m := by
  constructor
  · rintro (h | h | h)
    · omega
    · exact safe_cap (by omega) hm hk (Nat.le_trans h hT) hs
    · exact h
  · intro h; exact Or.inr (Or.inr h)

end NumpyFFT
