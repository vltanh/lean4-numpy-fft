module

public import NumpyFFT.Factors

/-! Execution model of PocketFFT 33ae5dc9. The numerical branches in this file
are in units of one real addition, subtraction or multiplication. No arithmetic
is charged here for fixed radices, the fallback or normalization. Thus the count
is a lower bound, exact on the all-generic path with scale 1. -/

@[expose] public section

namespace NumpyFFT

theorem largest_copies (p k : Nat) (h : 1 ≤ p) :
    largest (List.replicate (k + 1) p) = p := by
  induction k with
  | zero => simp [largest, Nat.max_eq_left h]
  | succ k ih => rw [List.replicate_succ, largest, ih, Nat.max_self]

theorem bypass_power {p : Nat} (hp : Prime p) (k : Nat) :
    bypass (p ^ (k + 2)) = true := by
  have h := hp.1
  unfold bypass
  rw [power_factors hp, largest_copies p (k + 1) (by omega)]
  apply decide_eq_true
  right
  simpa [Nat.pow_two] using (Nat.pow_le_pow_right (show p > 0 by omega) (show 2 ≤ k + 2 by omega))

theorem square_eval (kind : Kind) {p : Nat} (hp : Prime p) (b : Nat) :
    counted kind (p * p) b = stage kind p p 1 + stage kind p p p := by
  have h := hp.1
  have hb := bypass_power hp 0
  have hf := power_factors hp 2
  simp only [Nat.zero_add, Nat.pow_two] at hb hf
  simp [counted, mixed, hb, hf, stages, Nat.mul_div_cancel_left _ (show 0 < p by omega),
    List.replicate_succ]

theorem square_exact (kind : Kind) {p : Nat} (hp : Prime p) (h : 11 < p) (b : Nat) :
    counted kind (p * p) b = closed kind (p - 1) := by
  rw [square_eval kind hp]
  cases p with
  | zero => omega
  | succ q =>
    have h5 : ¬ q + 1 ≤ 5 := by omega
    have h11 : ¬ q + 1 ≤ 11 := by omega
    cases kind <;> simp [stage, Kind.cut, closed, h5, h11, Nat.add_mul, Nat.mul_add,
      Nat.mul_assoc] <;> omega

theorem stage_lower (kind : Kind) {p : Nat} (h : 11 < p) (d l : Nat) :
    d * ((p - 1) * (p - 1)) ≤ stage kind p d l := by
  have h5 : ¬ p ≤ 5 := by omega
  have h11 : ¬ p ≤ 11 := by omega
  cases kind <;> simp [stage, Kind.cut, h5, h11] <;> omega

theorem square_lower (kind : Kind) {p : Nat} (hp : Prime p) (h : 11 < p) (b : Nat) :
    (p * p) * p ≤ counted kind (p * p) b := by
  rw [square_exact kind hp h]
  cases p with
  | zero => omega
  | succ q =>
    have hq : 11 ≤ q := by omega
    have hsq := Nat.mul_le_mul_right q hq
    cases kind <;> simp [closed, Nat.add_mul, Nat.mul_add,
      Nat.mul_assoc] <;> omega

/-- Execution counts at the prime square in the benchmark, for any comparison budget. -/
theorem benchmark (b : Nat) :
    counted .complex 1018081 b = 4115067264 ∧
    counted .realForward 1018081 b = 2056515552 ∧
    counted .realBackward 1018081 b = 2057533632 := by
  have hp : Prime 1009 := by
    have h : first 1009 = 1009 := by decide +kernel
    exact h ▸ first_prime (n := 1009) (by decide)
  have h := fun k => square_exact k hp (by decide) b
  change counted .complex (1009 * 1009) b = _ ∧
    counted .realForward (1009 * 1009) b = _ ∧ counted .realBackward (1009 * 1009) b = _
  rw [h, h, h]
  decide

end NumpyFFT
