module

public import NumpyFFT.Reduction

/-! Finite form of the gap between prime squares and all other lengths.
B and C may be chosen as the ceiling square and cube roots. -/

@[expose] public section

namespace NumpyFFT

theorem small_divisor {n a C : Nat} {xs : List Nat}
    (hn : 50 ≤ n) (hc : n ≤ C ^ 3) (hf : factors n = a :: xs)
    (hb : largest (factors n) * largest (factors n) ≤ n)
    (hne : ¬ PrimeSquare n) : a ≤ C := by
  have he := (factor_spec n (by omega)).1
  have hg := good_factors (n := n) (by omega)
  have hp := (factor_spec n (by omega)).2 a (by simp [hf])
  have ha := hp.1
  rw [hf] at hb he hg
  rw [product] at he
  have h1 : 2 ≤ n := by omega
  have hfirst : first n = a := by
    rw [factors, dite_eq_left h1] at hf
    exact (List.cons.inj hf).1
  have min : ∀ d, d ∣ n → 2 ≤ d → a ≤ d := by
    intro d hd h2
    rw [← hfirst]
    exact (scan_spec n n h1).2.2 d (Nat.le_of_dvd (by omega) hd) h2 hd
  cases xs with
  | nil =>
    simp only [product, Nat.mul_one] at he
    have l : a ≤ largest [a] := Nat.le_max_left _ _
    have u := Nat.mul_le_mul l l
    have v := Nat.mul_le_mul_right a ha
    omega
  | cons b ys =>
    have h2 := hg b (by simp)
    rw [product] at he
    have hba := min b ⟨a * product ys, by rw [← he, Nat.mul_left_comm]⟩ h2
    cases ys with
    | nil =>
      simp only [product, Nat.mul_one] at he
      have l : b ≤ largest [a, b] :=
        Nat.le_trans (Nat.le_max_left _ _) (Nat.le_max_right _ _)
      have u := Nat.mul_le_mul l l
      have v : b ≤ a := Nat.le_of_mul_le_mul_right (by omega) (by omega : 0 < b)
      have eq : b = a := by omega
      exact (hne ⟨a, hp, by rw [← he, eq]⟩).elim
    | cons c zs =>
      rw [product] at he
      have h3 := hg c (by simp)
      have ht : Good zs := fun z t => hg z (by simp [t])
      have hca := min c ⟨a * (b * product zs), by
        rw [← he, Nat.mul_left_comm b c, Nat.mul_left_comm a c]⟩ h3
      have v := Nat.le_mul_of_pos_right c (prod_positive ht)
      have u := Nat.mul_le_mul_left a (Nat.mul_le_mul hba (Nat.le_trans hca v))
      rw [he, ← Nat.mul_assoc, ← Nat.pow_two, ← Nat.pow_succ] at u
      change a ^ 3 ≤ n at u
      apply Classical.byContradiction
      intro hn'
      have := Nat.pow_lt_pow_left (show C < a by omega) (show 3 ≠ 0 by decide)
      omega

theorem off_square {n B C : Nat} (hn : 50 ≤ n)
    (hb : n ≤ B * B) (hc : n ≤ C ^ 3) (hne : ¬ PrimeSquare n) :
    2 * restrictedSum n ≤ 3 * B + 2 * C + 2 * n.log2 := by
  have hn' : 0 < n := by omega
  have hpos : 0 < B := by cases B <;> simp_all
  unfold restrictedSum
  dsimp only
  split
  · next h =>
    have hm : largest (factors n) ≤ B := by
      apply Classical.byContradiction
      intro v
      have := Nat.mul_le_mul (show B + 1 ≤ largest (factors n) by omega)
        (show B + 1 ≤ largest (factors n) by omega)
      rw [Nat.succ_mul, Nat.mul_succ] at this
      omega
    have he := (factor_spec n hn').1
    have hg := good_factors hn'
    have hl := length_bound hn'
    cases hf : factors n with
    | nil => simp
    | cons a xs =>
      have small := small_divisor hn hc hf h hne
      rw [hf] at he hg hl hm
      rw [largest] at hm
      rw [product] at he
      rw [List.length_cons] at hl
      have ht : Good xs := fun p hp => hg p (by simp [hp])
      have env := envelope ht (show largest xs ≤ B by omega)
      have ha := Nat.mul_le_mul_right (product xs) (hg a (by simp))
      have t := Nat.mul_le_mul_left B (show xs.length ≤ n.log2 by omega)
      have step : 2 * xs.sum ≤ 3 * B + 2 * n.log2 := by
        apply Nat.le_of_mul_le_mul_left _ hpos
        rw [Nat.mul_add, Nat.mul_left_comm B 2 xs.sum, Nat.mul_left_comm B 3 B,
          Nat.mul_left_comm B 2 n.log2]
        omega
      rw [List.sum_cons]
      omega
  · simp

theorem counted_gap (k : Kind) {n B C b : Nat} (hn : 50 ≤ n)
    (hb : n ≤ B * B) (hc : n ≤ C ^ 3) (hne : ¬ PrimeSquare n) (had : Admissible n b) :
    2 * counted k n b ≤ beta k * (n * (3 * B + 2 * C + 2 * n.log2)) + 4800 * unitCost n := by
  have h := Nat.mul_le_mul_left (beta k) (Nat.mul_le_mul_left n (off_square hn hb hc hne))
  rw [Nat.mul_left_comm n 2, Nat.mul_left_comm (beta k) 2] at h
  have := (reduction k hn had).2
  omega

end NumpyFFT
