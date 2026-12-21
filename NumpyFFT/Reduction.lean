import NumpyFFT.Threshold

/-! A finite two-sided version of the analytic reduction, with the leading
coefficient preserved in each direction. -/
namespace NumpyFFT

def beta : Kind → Nat
  | .complex => 2
  | _ => 1

theorem stage_precise (k : Kind) (p d l : Nat) (hl : l ≤ d) :
    beta k*(d*p*p) ≤ stage k p d l + 22*(d*p) ∧
    stage k p d l ≤ beta k*(d*p*p) + 10*(d*p) := by
  have h0 : p-1 ≤ p := by omega
  have h1 := Nat.mul_le_mul_left d (Nat.mul_le_mul h0 h0)
  have h2 := Nat.mul_le_mul h0 hl
  have h3 := Nat.mul_le_mul h0 (show d-l ≤ d by omega)
  have h4 := Nat.mul_le_mul_right d h0
  rw [Nat.mul_comm p d] at h2 h3 h4
  have sq : p*p ≤ (p-1)*(p-1) + 2*p := by
    cases p with
    | zero => decide
    | succ q => simp [Nat.succ_eq_add_one,Nat.mul_add,Nat.add_mul]; omega
  have sqd := Nat.mul_le_mul_left d sq
  rw [Nat.mul_add,Nat.mul_left_comm d 2 p] at sqd
  unfold stage
  dsimp only
  split
  · next hc =>
      have lim : p ≤ 11 := by cases k <;> simp [Kind.cut] at hc <;> omega
      have h := Nat.mul_le_mul_left (d*p) lim
      rw [Nat.mul_comm (d*p) 11] at h
      cases k <;> simp only [beta, Nat.one_mul] <;> omega
  · cases k <;> simp only [beta, Nat.one_mul, Nat.mul_assoc] <;> omega

theorem stages_precise (k : Kind) (n l : Nat) (xs : List Nat)
    (hg : Good xs) (he : l*product xs=n) :
    beta k*(n*xs.sum) ≤ stages k n l xs + 22*n*xs.length ∧
    stages k n l xs ≤ beta k*(n*xs.sum) + 10*n*xs.length := by
  induction xs generalizing l with
  | nil => simp [stages]
  | cons p ps ih =>
    have h := hg p (by simp)
    have ht : Good ps := fun q t => hg q (by simp [t])
    rw [product,← Nat.mul_assoc] at he
    specialize ih (l*p) ht he
    have eq : n/p = l*product ps := by
      rw [← he, Nat.mul_right_comm,Nat.mul_div_cancel _ (show 0<p by omega)]
    have hl := Nat.le_mul_of_pos_right l (prod_positive ht)
    have hu := stage_precise k p (n/p) l (by omega)
    have e : n/p*p=n := by rw [eq,Nat.mul_right_comm,he]
    rw [e] at hu
    rw [stages,List.sum_cons,List.length_cons,Nat.mul_add,Nat.mul_add,
        Nat.mul_succ,Nat.mul_succ]
    omega

def restrictedSum (n : Nat) :=
  let p := largest (factors n)
  if p*p ≤ n then (factors n).sum else 0

theorem reduction (k : Kind) {n b : Nat} (hn : 50 ≤ n) (hb : Admissible n b) :
    beta k*(n*restrictedSum n) ≤ counted k n b + 22*unitCost n ∧
    counted k n b ≤ beta k*(n*restrictedSum n) + 2400*unitCost n := by
  have hn' : 0 < n := by omega
  have he : 1*product (factors n) = n := by rw [Nat.one_mul,(factor_spec _ hn').1]
  have h := stages_precise k n 1 _ (good_factors hn') he
  have c := Nat.mul_le_mul_left n (length_bound hn')
  unfold restrictedSum counted mixed bypass
  dsimp only
  by_cases ht : largest (factors n)*largest (factors n) ≤ n
  · simp only [ht,or_true,decide_true,Bool.true_or,if_true]
    simp only [Nat.mul_assoc] at h
    unfold unitCost
    rw [Nat.mul_add,Nat.mul_one]
    omega
  · simp only [ht, Nat.not_lt.mpr hn,or_self,decide_false,Bool.false_or,
        if_false,Nat.mul_zero,decide_eq_true_eq]
    split
    · next hh =>
      obtain ⟨m,hp,hs,hf,hb⟩ := hb
      have t := smooth_budget hp hs hf hb
      have s := (score_bounds n).1
      have u := (raw_bounds k hn').2
      unfold raw at u
      omega
    · omega

end NumpyFFT
