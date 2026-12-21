module

public import Std

/-!
# Integer work model for PocketFFT

The PocketFFT selector at 33ae5dc9 tests the length before comparing scores.
Each generic stage charges binary scalar operations on data for one unscaled execution.
The count excludes planning, specialized stages and the Bluestein path.
-/

@[expose] public section

namespace NumpyFFT

/-! ## Least divisors and the factor list -/

/-- A prime is at least 2 and has no smaller divisor greater than 1. -/
def Prime (p : Nat) : Prop :=
  2 ≤ p ∧ ∀ d : Nat, d ∣ p → 2 ≤ d → p ≤ d

/-- Minimum of n and its divisors in the range from 2 through the second argument. -/
def scan (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => if 2 ≤ k + 1 ∧ k + 1 ∣ n then min (k + 1) (scan n k) else scan n k

/-- Least divisor greater than 1 for n ≥ 2. -/
def first (n : Nat) := scan n n

/-- Prime factors with multiplicity, obtained by successive least-divisor extraction. -/
def factors (n : Nat) : List Nat :=
  if _h : 2 ≤ n then first n :: factors (n / first n) else []
termination_by n
decreasing_by
  have h : ∀ k, 2 ≤ scan n k := by
    intro k
    induction k with
    | zero => exact _h
    | succ k ih => rw [scan]; split <;> omega
  exact Nat.div_lt_self (by omega) (h n)

/-- Product of the entries, with empty product 1. -/
def product : List Nat → Nat
  | [] => 1
  | p :: ps => p * product ps

/-- Maximum of 1 and all entries, giving P(1) = 1 for the empty factor list. -/
def largest : List Nat → Nat
  | [] => 1
  | p :: ps => max p (largest ps)

/-! ## Selector and generic stages -/

/-- Complex transforms share a count in both directions. Real counts depend on direction. -/
inductive Kind where
  | complex | realForward | realBackward
deriving Repr, DecidableEq

/-- Largest specialized prime radix for the selected kernel family. -/
def Kind.cut : Kind → Nat
  | .complex => 11
  | _ => 5

/-- The score uses ten times the header weights to keep the comparison integral. -/
def weight (p : Nat) : Nat := if p ≤ 5 then 10 * p else 11 * p

/-- Ten times the mixed-radix estimate G(n), in exact integer units. -/
def score (n : Nat) : Nat := n * ((factors n).map weight).sum

/-- Force mixed radix at small lengths or when P(n)² ≤ n. -/
def bypass (n : Nat) : Bool :=
  let p := largest (factors n)
  decide (n < 50 ∨ p * p ≤ n)

/-- The mixed-radix plan wins ties. A bypass accepts it for every threshold b. -/
def mixed (n b : Nat) := bypass n || decide (score n ≤ b)

/-- The header uses idl1 = d = n/p and l1 = l, the product of earlier radices. -/
def stage (kind : Kind) (p d l : Nat) : Nat :=
  let q := p - 1
  if p ≤ kind.cut then 0 else
    match kind with
    | .complex => 2 * (d * (q * q)) + 4 * q * d + 6 * q * (d - l)
    | .realForward => d * (q * q) + q * l + 5 * q * (d - l)
    | .realBackward => d * (q * q) + 2 * q * l + 5 * q * (d - l)

/-- Sum over the remaining radices, starting with prefix product l and total length n. -/
def stages (kind : Kind) (n l : Nat) : List Nat → Nat
  | [] => 0
  | p :: ps => stage kind p (n / p) l + stages kind n (l * p) ps

/-- Generic work Q(n,b) of the original selector, zero on a Bluestein decision. -/
def counted (kind : Kind) (n b : Nat) : Nat :=
  if mixed n b then stages kind n 1 (factors n) else 0

/-- At a prime square the variable q = p - 1 keeps all coefficients nonnegative. -/
def closed (kind : Kind) (q : Nat) : Nat :=
  match kind with
  | .complex => 4 * (q * (q * q)) + 18 * (q * q) + 8 * q
  | .realForward => 2 * (q * (q * q)) + 8 * (q * q) + 2 * q
  | .realBackward => 2 * (q * (q * q)) + 9 * (q * q) + 4 * q

/-! ## Unrolled loops -/

/-- Binary operations in a complex central row with t indices after the initial pair. -/
def complexRow (t : Nat) := 14 + 16 * (t / 2) + 8 * (t % 2)

/-- Binary operations in a real central row, including the unrolled groups and tail. -/
def realRow (t : Nat) := 7 + 16 * (t / 4) + 8 * ((t % 4) / 2) + 4 * ((t % 4) % 2)

/-- For radix 2h + 1 the row has t = h - 2 remaining indices and u = d - l. -/
def loopCount (k : Kind) (t l u : Nat) : Nat :=
  let h := t + 2
  let d := l + u
  match k with
  | .complex =>
    d * (h * (complexRow t)) + d * (4 * h) + d * (2 * h) + d * (4 * h) + u * (12 * h)
  | .realForward =>
    d * (h * (realRow t)) + d * h + l * (2 * h) + u * (8 * h) + u * (2 * h)
  | .realBackward =>
    d * (h * (realRow t)) + d * h + l * (2 * h) + l * (2 * h) + u * (2 * h) +
      u * (2 * h) + u * (6 * h)

/-! ## Bounds and repair rules -/

/-- Eventual O(n log n) with an integer constant and the base-two bit length. -/
def NearLinear (f : Nat → Nat) : Prop :=
  ∃ c n₀ : Nat, ∀ n, n₀ ≤ n → f n ≤ n * (c * (n.log2 + 1))

/-- All entries are at least 2. -/
def Good (xs : List Nat) := ∀ p ∈ xs, 2 ≤ p

/-- Generic work of the mixed-radix path before the selection test. -/
def raw (kind : Kind) (n : Nat) := stages kind n 1 (factors n)

/-- Logarithmic work unit H(n), the length times its bit length for n > 0. -/
def unitCost (n : Nat) := n * (n.log2 + 1)

/-- Generic work for a forced set and a length-dependent comparison threshold. -/
def routed (kind : Kind) (force : Nat → Bool) (budget : Nat → Nat) (n : Nat) : Nat :=
  if force n || decide (score n ≤ budget n) then raw kind n else 0

/-- On forced lengths the sum of prime factors is eventually O(log n). -/
def Controlled (force : Nat → Bool) : Prop :=
  ∃ c n₀ : Nat, ∀ n, n₀ ≤ n → force n = true → (factors n).sum ≤ c * (n.log2 + 1)

/-- The cutoff 11 with the small-length exception. -/
def repaired (n : Nat) : Bool := decide (n < 50 ∨ largest (factors n) ≤ 11)

/-- An upper bound from a positive 11-smooth convolution length at most four times n. -/
def Admissible (n b : Nat) : Prop :=
  ∃ m, 0 < m ∧ m ≤ 4 * n ∧ largest (factors m) ≤ 11 ∧ b ≤ 6 * score m

/-- Leading cost multiplier, 2 for complex stages and 1 for real stages. -/
def beta : Kind → Nat
  | .complex => 2
  | _ => 1

/-- S(n) equals the sum of prime factors with multiplicity on P(n)² ≤ n and zero elsewhere. -/
def restrictedSum (n : Nat) :=
  let p := largest (factors n)
  if p * p ≤ n then (factors n).sum else 0

/-- A length of the form p² with p prime. -/
def PrimeSquare (n : Nat) := ∃ p, Prime p ∧ n = p * p

/-- The comparison multipliers are 3 for complex transforms and 6 for real transforms. -/
def cap (k : Nat) := if k = 3 then 61 else 149

end NumpyFFT
