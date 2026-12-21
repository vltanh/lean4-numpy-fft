import NumpyFFT
open NumpyFFT
#print axioms factor_spec
#print axioms large_prime
#print axioms power_factors
#print axioms loops_eq_stage
#print axioms square_exact
#print axioms counterexample
#print axioms not_nearLinear
#print axioms dominates_counterexample
#print axioms all_lengths
#print axioms reduction
#print axioms off_square
#print axioms counted_gap
#print axioms repair_iff
#print axioms patched
#print axioms safe_cap
#print axioms decision_iff
#print axioms cap_next
#print axioms no_growing_shortcut

example : closed .complex 1008 = 4115067264 := by decide
example : closed .realForward 1008 = 2056515552 := by decide
example : closed .realBackward 1008 = 2057533632 := by decide
example : closed .complex 12 = 9600 := by decide
