module

public import NumpyFFT.Repair

@[expose] public section

namespace NumpyFFT

theorem pow_log (p : Nat) (k : Nat) :
    (p ^ k).log2 ≤ k * (p.log2 + 1) := by
  induction k with
  | zero => rw [Nat.pow_zero, Nat.zero_mul]; exact Nat.le_of_eq (Nat.log2_two_pow (n := 0))
  | succ k ih =>
    have := log_mul_bound (p ^ k) p
    rw [Nat.pow_succ, Nat.succ_mul]
    omega

theorem copies_sum (p k : Nat) : (List.replicate k p).sum = k * p := by
  induction k with
  | zero => simp
  | succ k ih => rw [List.replicate_succ, List.sum_cons, ih, Nat.succ_mul, Nat.add_comm]

theorem growing_threshold (g : Nat → Nat)
    (hg : ∀ p, ∃ N, ∀ n, N ≤ n → p ≤ g n) :
    ¬ Controlled (fun n => decide (largest (factors n) ≤ g n)) := by
  rintro ⟨c, n₀, H⟩
  obtain ⟨p, hp, hbig⟩ := large_prime (2 ^ (4 * (2 * c) + 4))
  have hp2 := hp.1
  have hpos : 0 < p := by omega
  have hlog := beats_log (2 * c) p hbig
  have lm := log_mono hpos (Nat.le_mul_of_pos_right p hpos)
  have lt := Nat.mul_le_mul_left (2 * c) (Nat.succ_le_succ lm)
  obtain ⟨N, hN⟩ := hg p
  let k := n₀ + N
  have ht : k + 1 ≤ p ^ (k + 1) := by
    have a := Nat.pow_le_pow_left hp2 (k + 1)
    have a' : k + 1 ≤ 2 ^ (k + 1) := by
      suffices aux : ∀ t : Nat, t + 1 ≤ 2 ^ t by
        have := aux (k + 1)
        omega
      intro t
      induction t with
      | zero => decide
      | succ t ih => rw [Nat.pow_succ]; omega
    omega
  have a : n₀ ≤ p ^ (k + 1) := by unfold k at *; omega
  have b : N ≤ p ^ (k + 1) := by unfold k at *; omega
  have cond : decide (largest (factors (p ^ (k + 1))) ≤ g (p ^ (k + 1))) = true := by
    apply decide_eq_true
    rw [power_factors hp, largest_copies _ _ (by omega)]
    exact hN _ b
  have u := H _ a cond
  rw [power_factors hp, copies_sum] at u
  have c1 : c * (p.log2 + 1 + 1) < p := by
    simp only [Nat.succ_eq_add_one, Nat.mul_add, Nat.mul_one, Nat.mul_assoc] at lt hlog ⊢
    omega
  have t := Nat.mul_lt_mul_of_pos_left c1 (Nat.succ_pos k)
  have v : (p ^ (k + 1)).log2 + 1 ≤ (k + 1) * (p.log2 + 1 + 1) := by
    have := pow_log p (k + 1)
    rw [Nat.mul_add (k + 1) (p.log2 + 1) 1, Nat.mul_one]
    omega
  have := Nat.mul_le_mul_left c v
  rw [Nat.mul_left_comm c (k + 1)] at this
  exact Nat.not_lt_of_le (Nat.le_trans u this) t

theorem no_growing_shortcut (kind : Kind) (budget g : Nat → Nat)
    (hg : ∀ p, ∃ N, ∀ n, N ≤ n → p ≤ g n) :
    ¬ NearLinear (routed kind (fun n => decide (largest (factors n) ≤ g n)) budget) :=
  fun h => growing_threshold g hg (controlled_of_nearLinear _ _ _ h)

theorem admissible_budget (budget : Nat → Nat)
    (h : ∀ n, 50 ≤ n → Admissible n (budget n)) : NearLinear budget := by
  refine ⟨11616, 50, ?_⟩
  intro n hn
  obtain ⟨m, hm, hsize, hfac, hbound⟩ := h n hn
  rw [Nat.mul_left_comm]
  exact smooth_budget hm hsize hfac hbound

theorem patched (k : Kind) (budget : Nat → Nat)
    (h : ∀ n, 50 ≤ n → Admissible n (budget n)) :
    NearLinear (routed k repaired budget) :=
  repair_safe k budget (admissible_budget _ h)

/-- A fixed cutoff gives quasilinear generic work under any admissible comparison. -/
theorem bounded_cutoff (kind : Kind) (T : Nat) (budget : Nat → Nat)
    (h : ∀ n, 50 ≤ n → Admissible n (budget n)) :
    NearLinear (routed kind (fun n => decide (n < 50 ∨ largest (factors n) ≤ T)) budget) :=
  cutoff_safe kind T budget (admissible_budget _ h)

end NumpyFFT
