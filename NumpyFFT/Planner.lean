import NumpyFFT.Factors

/-! Execution model of PocketFFT 33ae5dc9. The numerical branches in this file
are in units of one real addition, subtraction or multiplication. No arithmetic
is charged here for fixed radices, the fallback or normalization. Thus the count
is a lower bound, exact on the all-generic path with scale 1. -/
namespace NumpyFFT
inductive Kind where
  | complex | realForward | realBackward
deriving Repr, DecidableEq

def Kind.cut : Kind → Nat
  | .complex => 11
  | _ => 5

def weight (p : Nat) : Nat := if p ≤ 5 then 10*p else 11*p
def score (n : Nat) : Nat := n * ((factors n).map weight).sum

def bypass (n : Nat) : Bool :=
  let p := largest (factors n)
  decide (n < 50 ∨ p*p ≤ n)

-- b is the comparison bound in units of the integerized score.
-- It can be any function, so the lower bound also covers rounded scores
-- or a perfect comparison oracle after the bypass.
def mixed (n b : Nat) := bypass n || decide (score n ≤ b)

-- d is idl1 = n/p, l is l1. In the real passes the product of
-- the later (larger) factors is odd for a generic stage.
def stage (kind : Kind) (p d l : Nat) : Nat :=
  let q := p-1
  if p ≤ kind.cut then 0 else
    match kind with
    | .complex => 2*(d*(q*q)) + 4*q*d + 6*q*(d-l)
    | .realForward => d*(q*q) + q*l + 5*q*(d-l)
    | .realBackward => d*(q*q) + 2*q*l + 5*q*(d-l)

def stages (kind : Kind) (n l : Nat) : List Nat → Nat
  | [] => 0
  | p::ps => stage kind p (n/p) l + stages kind n (l*p) ps

def counted (kind : Kind) (n b : Nat) : Nat :=
  if mixed n b then stages kind n 1 (factors n) else 0

theorem largest_copies (p k : Nat) (h : 1 ≤ p) :
    largest (List.replicate (k+1) p) = p := by
  induction k with
  | zero => simp [largest, Nat.max_eq_left h]
  | succ k ih => rw [List.replicate_succ,largest,ih,Nat.max_self]

theorem bypass_power {p : Nat} (hp : Prime p) (k : Nat) :
    bypass (p^(k+2)) = true := by
  have h := hp.1
  unfold bypass
  rw [power_factors hp,largest_copies p (k+1) (by omega)]
  apply decide_eq_true
  right
  simpa [Nat.pow_two] using (Nat.pow_le_pow_right (show p > 0 by omega) (show 2 ≤ k+2 by omega))

theorem square_eval (kind : Kind) {p : Nat} (hp : Prime p) (b : Nat) :
    counted kind (p*p) b = stage kind p p 1 + stage kind p p p := by
  have h := hp.1
  have hb := bypass_power hp 0
  have hf := power_factors hp 2
  simp only [Nat.zero_add, Nat.pow_two] at hb hf
  simp [counted,mixed,hb,hf,stages,Nat.mul_div_cancel_left _ (show 0 < p by omega),
    List.replicate_succ]

-- Normal form in q = p-1 keeps all coefficients nonnegative.
def closed (kind : Kind) (q : Nat) : Nat :=
  match kind with
  | .complex => 4*(q*(q*q)) + 18*(q*q) + 8*q
  | .realForward => 2*(q*(q*q)) + 8*(q*q) + 2*q
  | .realBackward => 2*(q*(q*q)) + 9*(q*q) + 4*q

theorem square_exact (kind : Kind) {p : Nat} (hp : Prime p) (h : 11 < p) (b : Nat) :
    counted kind (p*p) b = closed kind (p-1) := by
  rw [square_eval kind hp]
  cases p with
  | zero => omega
  | succ q =>
    have h5 : ¬ q+1 ≤ 5 := by omega
    have h11 : ¬ q+1 ≤ 11 := by omega
    cases kind <;> simp [stage,Kind.cut,closed,h5,h11,Nat.add_mul,Nat.mul_add,
      Nat.mul_assoc,Nat.succ_eq_add_one] <;> omega

theorem stage_lower (kind : Kind) {p : Nat} (h : 11 < p) (d l : Nat) :
    d*((p-1)*(p-1)) ≤ stage kind p d l := by
  have h5 : ¬p ≤ 5 := by omega
  have h11 : ¬p ≤ 11 := by omega
  cases kind <;> simp [stage,Kind.cut,h5,h11] <;> omega

theorem square_lower (kind : Kind) {p : Nat} (hp : Prime p) (h : 11 < p) (b : Nat) :
    (p*p)*p ≤ counted kind (p*p) b := by
  rw [square_exact kind hp h]
  cases p with
  | zero => omega
  | succ q =>
    have hq : 11 ≤ q := by omega
    have hsq := Nat.mul_le_mul_right q hq
    cases kind <;> simp [closed,Nat.succ_eq_add_one,Nat.add_mul,Nat.mul_add,
      Nat.mul_assoc] <;> omega

end NumpyFFT
