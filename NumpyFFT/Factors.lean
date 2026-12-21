import Std

/-! Elementary arithmetic, including the supply of primes. All definitions are
over unbounded naturals. The trial division below specifies the factor list,
not the time taken by the C++ factor finder. -/
namespace NumpyFFT

def Prime (p : Nat) : Prop :=
  2 ≤ p ∧ ∀ d : Nat, d ∣ p → 2 ≤ d → p ≤ d

def scan (n : Nat) : Nat → Nat
  | 0 => n
  | k+1 => if 2 ≤ k+1 ∧ k+1 ∣ n then min (k+1) (scan n k) else scan n k

theorem scan_spec (n k : Nat) (hn : 2 ≤ n) :
    2 ≤ scan n k ∧ scan n k ∣ n ∧
    ∀ d : Nat, d ≤ k → 2 ≤ d → d ∣ n → scan n k ≤ d := by
  induction k with
  | zero => exact ⟨hn, Nat.dvd_refl _, by intros; omega⟩
  | succ k ih =>
    obtain ⟨hlo, hd, hm⟩ := ih
    rw [scan]
    split
    · next h =>
      refine ⟨by omega, ?_, ?_⟩
      · rcases Nat.le_total (k+1) (scan n k) with l|l
        · rw [Nat.min_eq_left l]; exact h.2
        · rw [Nat.min_eq_right l]; exact hd
      · intro d h1 h2 h3
        by_cases e : d = k+1
        · omega
        · have := hm d (by omega) h2 h3
          omega
    · next h =>
      refine ⟨hlo, hd, ?_⟩
      intro d h1 h2 h3
      apply hm d _ h2 h3
      apply Classical.byContradiction; intro e
      have eq : d = k+1 := by omega
      subst d
      exact h ⟨h2,h3⟩

def first (n : Nat) := scan n n

theorem first_dvd {n : Nat} (hn : 2 ≤ n) : first n ∣ n :=
  (scan_spec n n hn).2.1

theorem first_prime {n : Nat} (hn : 2 ≤ n) : Prime (first n) := by
  have h := scan_spec n n hn
  refine ⟨h.1, ?_⟩
  intro d hd h2
  have hd' := Nat.dvd_trans hd (first_dvd hn)
  exact h.2.2 d (Nat.le_of_dvd (by omega) hd') h2 hd'

def factorial : Nat → Nat
  | 0 => 1
  | k+1 => (k+1)*factorial k

theorem factorial_pos (k : Nat) : 0 < factorial k := by
  induction k with
  | zero => decide
  | succ k ih => exact Nat.mul_pos (Nat.succ_pos _) ih

theorem dvd_factorial {p k : Nat} (hp : 0 < p) (h : p ≤ k) : p ∣ factorial k := by
  induction k with
  | zero => omega
  | succ k ih =>
    rw [factorial]
    by_cases e : p = k+1
    · subst p; exact Nat.dvd_mul_right _ _
    · exact Nat.dvd_trans (ih (by omega)) (Nat.dvd_mul_left _ _)

theorem large_prime (k : Nat) : ∃ p, Prime p ∧ k < p := by
  have hf := factorial_pos k
  have h : 2 ≤ factorial k + 1 := by omega
  refine ⟨_, first_prime h, ?_⟩
  have h2 := (first_prime h).1
  apply Classical.byContradiction; intro w
  have a := dvd_factorial (p:=first (factorial k + 1)) (k:=k) (by omega) (by omega)
  have b := (Nat.dvd_add_iff_right a).mpr (first_dvd h)
  have := Nat.le_of_dvd (by decide : 0 < 1) b
  omega

def factors (n : Nat) : List Nat :=
  if _h : 2 ≤ n then first n :: factors (n / first n) else []
termination_by n
decreasing_by exact Nat.div_lt_self (by omega) (first_prime _h).1

def product : List Nat → Nat
  | [] => 1
  | p::ps => p * product ps

def largest : List Nat → Nat
  | [] => 1
  | p::ps => max p (largest ps)

theorem factor_spec (n : Nat) (hn : 0 < n) :
    product (factors n) = n ∧ ∀ p ∈ factors n, Prime p := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    rw [factors]
    split
    · next h =>
      have hp := first_prime h
      have hd := first_dvd h
      have h2 := hp.1
      have t := ih (n / first n) (Nat.div_lt_self hn h2)
        (Nat.div_pos (Nat.le_of_dvd hn hd) (by omega))
      rw [product,t.1,Nat.mul_div_cancel' hd]
      exact ⟨rfl,by simpa only [List.forall_mem_cons] using And.intro hp t.2⟩
    · simp [product]; omega

theorem prime_power_first {p n : Nat} (hp : Prime p) :
    ∀ d, d ∣ p^n → 2 ≤ d → p ≤ d := by
  induction n with
  | zero =>
    intro d hd h
    have := Nat.le_of_dvd (by decide : 0 < 1) (show d ∣ 1 by simpa using hd)
    omega
  | succ n ih =>
    intro d hd h
    rw [Nat.pow_succ] at hd
    obtain ⟨a,b,ha,hb,hab⟩ := Nat.dvd_mul.mp hd
    by_cases h1 : 2 ≤ a
    · exact Nat.le_trans (ih a ha h1) (Nat.le_of_dvd (by omega) ⟨b,hab.symm⟩)
    · have h2 : 2 ≤ b := by
        apply Classical.byContradiction; intro e
        have := Nat.mul_le_mul (show a ≤ 1 by omega) (show b ≤ 1 by omega)
        omega
      exact Nat.le_trans (hp.2 b hb h2) (Nat.le_of_dvd (by omega) ⟨a,by rw [Nat.mul_comm,hab]⟩)

theorem power_factors {p : Nat} (hp : Prime p) (k : Nat) :
    factors (p^k) = List.replicate k p := by
  induction k with
  | zero => rw [Nat.pow_zero,factors]; simp
  | succ k ih =>
    have h2 := hp.1
    have hpos : 0 < p ^ k := Nat.pow_pos (by omega)
    have h : 2 ≤ p^(k+1) := by
      rw [Nat.pow_succ]; exact Nat.le_trans h2 (Nat.le_mul_of_pos_left _ hpos)
    have f : first (p^(k+1)) = p := by
      have hd : p ∣ p^(k+1) := by rw [Nat.pow_succ]; exact Nat.dvd_mul_left _ _
      exact Nat.le_antisymm
        ((scan_spec _ _ h).2.2 p (Nat.le_of_dvd (by omega) hd) h2 hd)
        (prime_power_first hp _ (first_dvd h) (first_prime h).1)
    rw [factors,dif_pos h,f,Nat.pow_succ,Nat.mul_div_cancel _ (by omega : 0 < p),ih,
      List.replicate_succ]

end NumpyFFT
