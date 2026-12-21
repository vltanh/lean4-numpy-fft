module

public import NumpyFFT.Bounds

@[expose] public section

namespace NumpyFFT

theorem stages_lower (kind : Kind) (n l : Nat) (xs : List Nat) (hg : Good xs)
    (he : l * product xs = n) :
    n * xs.sum ≤ stages kind n l xs + 11 * n * xs.length := by
  induction xs generalizing l with
  | nil => simp
  | cons p ps ih =>
    have hp := hg p (by simp)
    have ht : Good ps := fun q t => hg q (by simp [t])
    rw [product, ← Nat.mul_assoc] at he
    specialize ih (l * p) ht he
    have hd : n / p * p = n := by
      apply Nat.div_mul_cancel
      exact ⟨l * product ps, by rw [← he, Nat.mul_comm p, Nat.mul_right_comm]⟩
    have hh : n * p ≤ stage kind p (n / p) l + 11 * n := by
      by_cases hc : 11 < p
      · have a := stage_lower kind hc (n / p) l
        have w : p * p ≤ (p - 1) * (p - 1) + 2 * p := by
          cases p with
          | zero => omega
          | succ q => simp [Nat.add_mul, Nat.mul_add]; omega
        have v := Nat.mul_le_mul_left (n / p) w
        rw [← Nat.mul_assoc, hd, Nat.mul_add, Nat.mul_left_comm (n / p) 2 p, hd] at v
        omega
      · have v := Nat.mul_le_mul_left n (show p ≤ 11 by omega)
        omega
    rw [stages, List.sum_cons, List.length_cons, Nat.mul_add, Nat.mul_succ]
    omega

theorem raw_bounds (k : Kind) {n : Nat} (hn : 0 < n) :
    n * (factors n).sum ≤ raw k n + 11 * unitCost n ∧
    raw k n ≤ 2 * (n * (factors n).sum) + 10 * unitCost n := by
  have he : 1 * product (factors n) = n := by rw [Nat.one_mul, (factor_spec _ hn).1]
  have a := stages_upper k n 1 _ (good_factors hn) he
  have b := stages_lower k n 1 _ (good_factors hn) he
  have c := Nat.mul_le_mul_left n (length_bound hn)
  simp only [Nat.mul_assoc] at a b
  unfold raw unitCost
  rw [Nat.mul_add]
  omega

theorem sum_small {xs : List Nat} {K : Nat} (h : largest xs ≤ K) : xs.sum ≤ K * xs.length := by
  induction xs with
  | nil => simp
  | cons p ps ih =>
    rw [largest] at h
    specialize ih (by omega)
    rw [List.sum_cons, List.length_cons, Nat.mul_succ]
    omega

theorem log_mono {a b : Nat} (ha : 0 < a) (hab : a ≤ b) : a.log2 ≤ b.log2 :=
  (Nat.le_log2 (show b ≠ 0 by omega)).mpr
    (Nat.le_trans (Nat.log2_self_le (by omega)) hab)

-- Includes both 3G(m) and 6G(m) thresholds after scaling by ten.
theorem smooth_budget {n m b : Nat} (hm : 0 < m)
    (hmn : m ≤ 4 * n) (hs : largest (factors m) ≤ 11) (hb : b ≤ 6 * score m) :
    b ≤ 11616 * unitCost n := by
  have h := log_mono hm hmn
  have h1 := log_mul_bound 4 n
  have ht := length_bound hm
  have hv := sum_small hs
  have h4 : Nat.log2 4 = 2 := Nat.log2_two_pow (n := 2)
  have hw : (factors m).sum ≤ 44 * (n.log2 + 1) := by omega
  have a := Nat.mul_le_mul hmn hw
  have bnd := (score_bounds m).2
  rw [Nat.mul_assoc, Nat.mul_left_comm n 44] at a
  unfold unitCost
  omega

/-- Forced lengths alone give the necessary condition, for any comparison budget. -/
theorem controlled_of_nearLinear (k : Kind) (force : Nat → Bool) (budget : Nat → Nat) :
    NearLinear (routed k force budget) → Controlled force := by
  rintro ⟨c, N, H⟩
  refine ⟨c + 11, N + 1, ?_⟩
  intro n hn h
  have hn' : 0 < n := by omega
  have w := H n (by omega)
  simp [routed, h] at w
  have v := (raw_bounds k hn').1
  apply Nat.le_of_mul_le_mul_left _ hn'
  rw [Nat.add_mul, Nat.mul_add, Nat.mul_left_comm n 11]
  unfold unitCost at v
  omega

theorem repair_iff (k : Kind) (force : Nat → Bool) (budget : Nat → Nat)
    (hb : NearLinear budget) : NearLinear (routed k force budget) ↔ Controlled force := by
  constructor
  · exact controlled_of_nearLinear k force budget
  · rintro ⟨c, N, H⟩
    obtain ⟨a, M, J⟩ := hb
    refine ⟨2 * c + 2 * a + 10, N + M + 1, ?_⟩
    intro n hn
    have hn' : 0 < n := by omega
    unfold routed
    split
    · next h =>
      have v := (raw_bounds k hn').2
      have u : n * (factors n).sum ≤ n * (c * (n.log2 + 1)) + n * (a * (n.log2 + 1)) := by
        simp only [Bool.or_eq_true, decide_eq_true_eq] at h
        rcases h with h | h
        · have := Nat.mul_le_mul_left n (H n (by omega) h)
          omega
        · have b := J n (by omega)
          have t := (score_bounds n).1
          omega
      unfold unitCost at v
      rw [Nat.add_mul, Nat.add_mul, Nat.mul_add, Nat.mul_add,
        Nat.mul_assoc 2 c, Nat.mul_assoc 2 a, Nat.mul_left_comm n 2,
        Nat.mul_left_comm n 2, Nat.mul_left_comm n 10]
      omega
    · omega

/-- Any fixed bound on the largest prime factor controls the forced branch. -/
theorem cutoff_safe (k : Kind) (T : Nat) (budget : Nat → Nat) (hb : NearLinear budget) :
    NearLinear (routed k (fun n => decide (n < 50 ∨ largest (factors n) ≤ T)) budget) := by
  apply (repair_iff _ _ _ hb).mpr
  refine ⟨T, 50, ?_⟩
  intro n hn hf
  simp [Nat.not_lt.mpr hn] at hf
  exact Nat.le_trans (sum_small hf) (Nat.mul_le_mul_left T
    (Nat.le_succ_of_le (length_bound (by omega))))

theorem repair_safe (k : Kind) (budget : Nat → Nat) (hb : NearLinear budget) :
    NearLinear (routed k repaired budget) :=
  cutoff_safe k 11 budget hb

-- A scale bound for every large n, B can be the least integer with n ≤ B².
theorem all_lengths (kind : Kind) {n B b : Nat} (hn : 50 ≤ n) (hB : n ≤ B * B)
    (hb : b ≤ 11616 * unitCost n) :
    counted kind n b ≤ 4 * (n * B) + 2400 * unitCost n := by
  have hn' : 0 < n := by omega
  have v := (raw_bounds kind hn').2
  change (if mixed n b then raw kind n else 0) ≤ _
  split
  · next h =>
    simp [mixed, bypass, Nat.not_lt.mpr hn] at h
    rcases h with h | h
    · have hmax : largest (factors n) ≤ B := by
        apply Classical.byContradiction; intro e
        have t := Nat.mul_le_mul (show B + 1 ≤ largest (factors n) by omega)
          (show B + 1 ≤ largest (factors n) by omega)
        rw [Nat.succ_mul, Nat.mul_succ] at t
        omega
      have w := Nat.mul_le_mul_left n (sum_envelope hn' hmax hB)
      rw [Nat.mul_add, Nat.mul_left_comm n 2] at w
      unfold unitCost at *
      rw [Nat.mul_add] at v ⊢
      omega
    · have t := (score_bounds n).1
      omega
  · omega

end NumpyFFT
