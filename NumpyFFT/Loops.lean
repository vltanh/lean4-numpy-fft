import NumpyFFT.Planner

/-! Bridge from the source's unrolled generic summations to the stage formula.
The caller gives the loop dimensions. As elsewhere the correspondence between
C++ instructions and the indicated block costs is a manual source audit. -/
namespace NumpyFFT

def complexRow (t : Nat) := 14 + 16*(t/2) + 8*(t%2)
def realRow (t : Nat) := 7 + 16*(t/4) + 8*((t%4)/2) + 4*((t%4)%2)

theorem unroll (t : Nat) : complexRow t = 14+8*t ∧ realRow t = 7+4*t := by
  unfold complexRow realRow
  omega

-- t = h-2, u = (ido-1)*l1, d = ido*l1 = l+u.
def loopCount (k : Kind) (t l u : Nat) : Nat :=
  let h := t+2
  let d := l+u
  match k with
  | .complex =>
    d*(h*(complexRow t)) + d*(4*h) + d*(2*h) + d*(4*h) + u*(12*h)
  | .realForward =>
    d*(h*(realRow t)) + d*h + l*(2*h) + u*(8*h) + u*(2*h)
  | .realBackward =>
    d*(h*(realRow t)) + d*h + l*(2*h) + l*(2*h) + u*(2*h) + u*(2*h) + u*(6*h)

theorem loops_eq_stage (k : Kind) (t l u : Nat)
    (h : k.cut < 2*(t+2)+1) :
    loopCount k t l u = stage k (2*(t+2)+1) (l+u) l := by
  unfold stage
  dsimp only
  rw [if_neg (Nat.not_le.mpr h),Nat.add_sub_cancel,Nat.add_sub_cancel_left]
  cases k <;> simp only [loopCount,(unroll t).1,(unroll t).2,
    Nat.add_mul,Nat.mul_add,Nat.mul_assoc,Nat.mul_left_comm,Nat.mul_comm,
    Nat.mul_one,Nat.one_mul, Nat.reduceMul] <;> simp only [← Nat.mul_assoc] <;> omega

end NumpyFFT
