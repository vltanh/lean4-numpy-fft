module

public import NumpyFFT.Counterexample

@[expose] public section

namespace NumpyFFT

theorem good_factors {n : Nat} (hn : 0 < n) : Good (factors n) :=
  fun p h => ((factor_spec _ hn).2 p h).1

theorem prod_lower {xs : List Nat} (h : Good xs) : 2 ^ xs.length ≤ product xs := by
  induction xs with
  | nil => decide
  | cons p ps ih =>
    rw [List.length_cons, Nat.pow_succ, Nat.mul_comm, product]
    exact Nat.mul_le_mul (h p (by simp)) (ih fun q t => h q (by simp [t]))

theorem length_bound {n : Nat} (hn : 0 < n) : (factors n).length ≤ n.log2 := by
  apply (Nat.le_log2 (by omega)).mpr
  simpa only [(factor_spec _ hn).1] using prod_lower (good_factors hn)

theorem prod_positive {xs : List Nat} (h : Good xs) : 0 < product xs :=
  Nat.lt_of_lt_of_le (Nat.two_pow_pos _) (prod_lower h)

theorem sum_le_product {xs : List Nat} (h : Good xs) : xs.sum ≤ product xs := by
  induction xs with
  | nil => decide
  | cons p ps ih =>
    have hp := h p (by simp)
    have hg : Good ps := fun q t => h q (by simp [t])
    specialize ih hg
    rw [product, List.sum_cons]
    cases ps with
    | nil => simp [product]
    | cons q qs =>
      have hq := hg q (by simp)
      have ht : 0 < product qs := prod_positive (fun r t => hg r (by simp [t]))
      have hh : 2 ≤ product (q :: qs) := Nat.le_trans hq (Nat.le_mul_of_pos_right q ht)
      have u := Nat.mul_le_mul_left p hh
      have v := Nat.mul_le_mul_right (product (q :: qs)) hp
      omega

-- Finite inequality, valid for arbitrary factor lists with entries in [2,B].
theorem envelope {xs : List Nat} {B : Nat} (hg : Good xs) (hb : largest xs ≤ B) :
    B * xs.sum ≤ B * B + product xs + B * xs.length := by
  induction xs with
  | nil => simp
  | cons p ps ih =>
    have hp := hg p (by simp)
    have ht : Good ps := fun q t => hg q (by simp [t])
    rw [largest] at hb
    have hpB : p ≤ B := by omega
    specialize ih ht (by omega)
    rw [List.sum_cons, List.length_cons, product, Nat.mul_add, Nat.mul_succ]
    by_cases small : product ps ≤ B
    · have hs := Nat.mul_le_mul_left B (sum_le_product ht)
      have u := Nat.mul_le_mul_left (B - p) small
      rw [Nat.sub_mul, Nat.sub_mul] at u
      have v := Nat.mul_le_mul_right B hpB
      rw [Nat.mul_comm p B] at u v
      omega
    ·
      have v := Nat.mul_le_mul_left (p - 1) (show B ≤ product ps by omega)
      rw [Nat.sub_mul, Nat.sub_mul, Nat.one_mul, Nat.one_mul, Nat.mul_comm p B] at v
      have w := Nat.mul_le_mul_right (product ps) (show 1 ≤ p by omega)
      rw [Nat.one_mul] at w
      omega

theorem sum_envelope {n B : Nat} (hn : 0 < n)
    (hm : largest (factors n) ≤ B) (hb : n ≤ B * B) :
    (factors n).sum ≤ 2 * B + n.log2 := by
  have pos : 0 < B := by
    cases B with
    | zero => simp at hb; omega
    | succ => omega
  apply Nat.le_of_mul_le_mul_left _ pos
  have h := envelope (good_factors hn) hm
  rw [(factor_spec n hn).1] at h
  have l := Nat.mul_le_mul_left B (length_bound hn)
  rw [Nat.mul_add, Nat.mul_left_comm B 2 B]
  omega

theorem stage_upper (k : Kind) (p d l : Nat) (hl : l ≤ d) :
    stage k p d l ≤ 2 * (d * p) * p + 10 * (d * p) := by
  have h0 : p - 1 ≤ p := by omega
  have h1 := Nat.mul_le_mul_left d (Nat.mul_le_mul h0 h0)
  have h2 := Nat.mul_le_mul h0 hl
  have h3 := Nat.mul_le_mul h0 (show d - l ≤ d by omega)
  have h4 := Nat.mul_le_mul_right d h0
  rw [Nat.mul_comm p d] at h2 h3 h4
  unfold stage
  dsimp only
  split
  · omega
  · cases k <;> simp only [Nat.mul_assoc] <;> omega

theorem stages_upper (k : Kind) (n l : Nat) (xs : List Nat) (hg : Good xs)
    (he : l * product xs = n) :
    stages k n l xs ≤ 2 * n * xs.sum + 10 * n * xs.length := by
  induction xs generalizing l with
  | nil => simp [stages]
  | cons p ps ih =>
    have h := hg p (by simp)
    have ht : Good ps := fun q t => hg q (by simp [t])
    rw [product, ← Nat.mul_assoc] at he
    specialize ih (l * p) ht he
    have eq : n / p = l * product ps := by
      rw [← he, Nat.mul_right_comm, Nat.mul_div_cancel _ (show 0 < p by omega)]
    have hl := Nat.le_mul_of_pos_right l (prod_positive ht)
    have hu := stage_upper k p (n / p) l (by omega)
    have e : n / p * p = n := by rw [eq, Nat.mul_right_comm, he]
    rw [e] at hu
    rw [stages, List.sum_cons, List.length_cons, Nat.mul_add, Nat.mul_succ]
    omega

theorem weight_bounds (xs : List Nat) :
    10 * xs.sum ≤ (xs.map weight).sum ∧ (xs.map weight).sum ≤ 11 * xs.sum := by
  induction xs with
  | nil => simp
  | cons p ps ih =>
    simp only [List.map_cons, List.sum_cons, weight, Nat.mul_add]
    split <;> omega

theorem score_bounds (n : Nat) :
    10 * (n * (factors n).sum) ≤ score n ∧ score n ≤ 11 * (n * (factors n).sum) := by
  have h := weight_bounds (factors n)
  unfold score
  rw [Nat.mul_left_comm 10 n, Nat.mul_left_comm 11 n]
  exact ⟨Nat.mul_le_mul_left n h.1, Nat.mul_le_mul_left n h.2⟩

end NumpyFFT
