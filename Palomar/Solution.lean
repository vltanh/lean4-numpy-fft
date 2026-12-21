module

public import NumpyFFT

/-! The planner bounds and score certificates for the integer model. -/

public section

open NumpyFFT

namespace NumpyFFTChallenge

theorem factor_spec (n : Nat) (hn : 0 < n) :
    product (factors n) = n ∧ ∀ p ∈ factors n, Prime p :=
  NumpyFFT.factor_spec n hn

theorem power_factors {p : Nat} (hp : Prime p) (k : Nat) :
    factors (p ^ k) = List.replicate k p :=
  NumpyFFT.power_factors hp k

theorem bypass_power {p : Nat} (hp : Prime p) (k : Nat) :
    bypass (p ^ (k + 2)) = true :=
  NumpyFFT.bypass_power hp k

theorem loops_eq_stage (k : Kind) (t l u : Nat)
    (h : k.cut < 2 * (t + 2) + 1) :
    loopCount k t l u = stage k (2 * (t + 2) + 1) (l + u) l :=
  NumpyFFT.loops_eq_stage k t l u h

theorem square_exact (kind : Kind) {p : Nat} (hp : Prime p) (h : 11 < p) (b : Nat) :
    counted kind (p * p) b = closed kind (p - 1) :=
  NumpyFFT.square_exact kind hp h b

theorem benchmark (b : Nat) :
    counted .complex 1018081 b = 4115067264 ∧
    counted .realForward 1018081 b = 2056515552 ∧
    counted .realBackward 1018081 b = 2057533632 :=
  NumpyFFT.benchmark b

theorem counterexample (kind : Kind) (c n₀ : Nat) :
    ∃ p : Nat, Prime p ∧ 11 < p ∧ n₀ ≤ p * p ∧
      ∀ b, (p * p) * (c * ((p * p).log2 + 1)) < counted kind (p * p) b :=
  NumpyFFT.counterexample kind c n₀

theorem not_nearLinear (kind : Kind) (budget : Nat → Nat) :
    ¬ NearLinear (fun n => counted kind n (budget n)) :=
  NumpyFFT.not_nearLinear kind budget

theorem dominates_counterexample (kind : Kind) (budget work : Nat → Nat)
    (h : ∀ n, counted kind n (budget n) ≤ work n) : ¬ NearLinear work :=
  NumpyFFT.dominates_counterexample kind budget work h

/-! ## Finite work bounds -/

theorem envelope {xs : List Nat} {B : Nat} (hg : Good xs) (hb : largest xs ≤ B) :
    B * xs.sum ≤ B * B + product xs + B * xs.length :=
  NumpyFFT.envelope hg hb

theorem smooth_budget {n m b : Nat} (hm : 0 < m)
    (hmn : m ≤ 4 * n) (hs : largest (factors m) ≤ 11) (hb : b ≤ 6 * score m) :
    b ≤ 11616 * unitCost n :=
  NumpyFFT.smooth_budget hm hmn hs hb

theorem all_lengths (kind : Kind) {n B b : Nat} (hn : 50 ≤ n) (hB : n ≤ B * B)
    (hb : b ≤ 11616 * unitCost n) :
    counted kind n b ≤ 4 * (n * B) + 2400 * unitCost n :=
  NumpyFFT.all_lengths kind hn hB hb

theorem reduction (k : Kind) {n b : Nat} (hn : 50 ≤ n) (hb : Admissible n b) :
    beta k * (n * restrictedSum n) ≤ counted k n b + 22 * unitCost n ∧
    counted k n b ≤ beta k * (n * restrictedSum n) + 2400 * unitCost n :=
  NumpyFFT.reduction k hn hb

theorem off_square {n B C : Nat} (hn : 50 ≤ n)
    (hb : n ≤ B * B) (hc : n ≤ C ^ 3) (hne : ¬ PrimeSquare n) :
    2 * restrictedSum n ≤ 3 * B + 2 * C + 2 * n.log2 :=
  NumpyFFT.off_square hn hb hc hne

theorem counted_gap (k : Kind) {n B C b : Nat} (hn : 50 ≤ n)
    (hb : n ≤ B * B) (hc : n ≤ C ^ 3) (hne : ¬ PrimeSquare n) (had : Admissible n b) :
    2 * counted k n b ≤ beta k * (n * (3 * B + 2 * C + 2 * n.log2)) + 4800 * unitCost n :=
  NumpyFFT.counted_gap k hn hb hc hne had

/-! ## Forced lengths -/

theorem repair_iff (k : Kind) (force : Nat → Bool) (budget : Nat → Nat)
    (hb : NearLinear budget) : NearLinear (routed k force budget) ↔ Controlled force :=
  NumpyFFT.repair_iff k force budget hb

theorem no_growing_shortcut (kind : Kind) (budget g : Nat → Nat)
    (hg : ∀ p, ∃ N, ∀ n, N ≤ n → p ≤ g n) :
    ¬ NearLinear (routed kind (fun n => decide (largest (factors n) ≤ g n)) budget) :=
  NumpyFFT.no_growing_shortcut kind budget g hg

theorem bounded_cutoff (kind : Kind) (T : Nat) (budget : Nat → Nat)
    (h : ∀ n, 50 ≤ n → Admissible n (budget n)) :
    NearLinear (routed kind (fun n => decide (n < 50 ∨ largest (factors n) ≤ T)) budget) :=
  NumpyFFT.bounded_cutoff kind T budget h

theorem patched (k : Kind) (budget : Nat → Nat)
    (h : ∀ n, 50 ≤ n → Admissible n (budget n)) :
    NearLinear (routed k repaired budget) :=
  NumpyFFT.patched k budget h

/-! ## Score certificates -/

theorem safe_cap {n m k : Nat} (hn : 2 ≤ n) (hm : 2 * n ≤ m + 1)
    (hk : k = 3 ∨ k = 6) (hg : largest (factors n) ≤ cap k)
    (hs : largest (factors m) ≤ 11) : score n ≤ k * score m :=
  NumpyFFT.safe_cap hn hm hk hg hs

theorem decision_iff {n m k T : Nat} (hn : 50 ≤ n) (hm : 2 * n ≤ m + 1)
    (hk : k = 3 ∨ k = 6) (hT : T ≤ cap k) (hs : largest (factors m) ≤ 11) :
    (n < 50 ∨ largest (factors n) ≤ T ∨ score n ≤ k * score m) ↔ score n ≤ k * score m :=
  NumpyFFT.decision_iff hn hm hk hT hs

set_option exponentiation.threshold 2048 in
theorem cap_next :
    67 ^ (60 * 3) < 3 ^ weight 67 ∧ 151 ^ (60 * 6) < 3 ^ weight 151 :=
  NumpyFFT.cap_next

end NumpyFFTChallenge
