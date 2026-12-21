module

public import NumpyFFT.Planner

/-! Bridge from the source's unrolled generic summations to the stage formula.
The caller gives the loop dimensions. As elsewhere the correspondence between
C++ instructions and the indicated block costs is a manual source audit. -/

@[expose] public section

namespace NumpyFFT

theorem unroll (t : Nat) : complexRow t = 14 + 8 * t ∧ realRow t = 7 + 4 * t := by
  unfold complexRow realRow
  omega

theorem loops_eq_stage (k : Kind) (t l u : Nat)
    (h : k.cut < 2 * (t + 2) + 1) :
    loopCount k t l u = stage k (2 * (t + 2) + 1) (l + u) l := by
  unfold stage
  dsimp only
  rw [ite_eq_right (Nat.not_le.mpr h), Nat.add_sub_cancel, Nat.add_sub_cancel_left]
  cases k <;> simp only [loopCount, (unroll t).1, (unroll t).2,
    Nat.add_mul, Nat.mul_add, Nat.mul_assoc, Nat.mul_left_comm, Nat.mul_comm,
    Nat.reduceMul] <;> simp only [← Nat.mul_assoc] <;> omega

end NumpyFFT
