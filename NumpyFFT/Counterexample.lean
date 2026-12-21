module

public import NumpyFFT.Planner

@[expose] public section

namespace NumpyFFT

theorem square_vs_pow (k : Nat) (hk : 4 ≤ k) : k * k ≤ 2 ^ k := by
  induction k with
  | zero => omega
  | succ k ih =>
    by_cases e : k = 3
    · have : k = 3 := by omega
      subst k; decide
    have h : 4 ≤ k := by omega
    specialize ih h
    have := Nat.mul_le_mul_right k h
    rw [Nat.pow_succ, Nat.succ_mul, Nat.mul_succ]
    omega

theorem log_mul_bound (x y : Nat) :
    (x * y).log2 ≤ x.log2 + y.log2 + 1 := by
  by_cases h : x * y = 0
  · simp [h]
  have hx := Nat.lt_log2_self (n := x)
  have hy := Nat.lt_log2_self (n := y)
  have hy' : y > 0 := Nat.pos_of_ne_zero (by intro e; simp [e] at h)
  have t := Nat.lt_trans (Nat.mul_lt_mul_of_pos_right hx hy')
    (Nat.mul_lt_mul_of_pos_left hy (Nat.two_pow_pos _))
  rw [← Nat.pow_add] at t
  have := (Nat.log2_lt h).mpr t
  omega

theorem beats_log (c p : Nat) (h : 2 ^ (4 * c + 4) < p) :
    c * ((p * p).log2 + 1) < p := by
  have hpow := Nat.two_pow_pos (4 * c + 4)
  have hp : p ≠ 0 := by omega
  have hl : 4 * c + 4 ≤ p.log2 := (Nat.le_log2 hp).mpr (by omega)
  have hs := square_vs_pow p.log2 (by omega)
  have ht := Nat.log2_self_le hp
  have hx := log_mul_bound p p
  have hr := Nat.mul_le_mul_right p.log2 hl
  have hh := Nat.mul_le_mul_left c (Nat.succ_le_succ hx)
  simp only [Nat.succ_eq_add_one, Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.mul_assoc] at hh hr ⊢
  omega

theorem counterexample (kind : Kind) (c n₀ : Nat) :
    ∃ p : Nat, Prime p ∧ 11 < p ∧ n₀ ≤ p * p ∧
      ∀ b, (p * p) * (c * ((p * p).log2 + 1)) < counted kind (p * p) b := by
  obtain ⟨p, hp, h⟩ := large_prime (n₀ + 11 + 2 ^ (4 * c + 4))
  have hpow := Nat.two_pow_pos (4 * c + 4)
  have hpos : 0 < p := by omega
  have hsq := Nat.le_mul_of_pos_right p hpos
  refine ⟨p, hp, by omega, by omega, ?_⟩
  intro b
  exact Nat.lt_of_lt_of_le
    (Nat.mul_lt_mul_of_pos_left (beats_log c p (by omega)) (Nat.mul_pos hpos hpos))
    (square_lower kind hp (by omega) b)

theorem not_nearLinear (kind : Kind) (budget : Nat → Nat) :
    ¬ NearLinear (fun n => counted kind n (budget n)) := by
  rintro ⟨c, n₀, h⟩
  obtain ⟨p, _, _, hbig, hbad⟩ := counterexample kind c n₀
  exact Nat.not_lt_of_le (h _ hbig) (hbad _)

-- Transfer to any fuller cost function that includes these generic stages.
theorem dominates_counterexample (kind : Kind) (budget work : Nat → Nat)
    (h : ∀ n, counted kind n (budget n) ≤ work n) : ¬ NearLinear work := by
  rintro ⟨c, n₀, H⟩
  exact not_nearLinear kind budget ⟨c, n₀, fun n hn => Nat.le_trans (h n) (H n hn)⟩

end NumpyFFT
