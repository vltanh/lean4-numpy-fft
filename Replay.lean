import NumpyFFT
open NumpyFFT

-- Check the independent C++ operator-overload trace against the formal model.
def main : IO Unit := do
  let text ← IO.FS.readFile "experiments/operators.csv"
  let lines := (text.trim.splitOn "\n").drop 1
  unless lines.length == 44 do throw (IO.userError "expected 44 rows")
  for line in lines do
    let fields := (line.splitOn ",").map String.toNat!
    match fields with
    | [p,n,c,d,r,s] =>
      unless n == p*p && first p == p && c == d &&
             closed .complex (p-1) == c && closed .realForward (p-1) == r &&
             closed .realBackward (p-1) == s do
        throw (IO.userError s!"disagreement at {p}")
    | _ => throw (IO.userError "bad row")
  IO.println "All 176 measured operation totals match the Lean polynomials."
