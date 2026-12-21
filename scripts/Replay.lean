module

import all NumpyFFT.Defs

open NumpyFFT

/-- Replay the input grid and every execution column of experiments/operators.cpp. -/
public def main : IO Unit := do
  let csv ← IO.FS.readFile "experiments/operators.csv"
  let header :: rows := csv.trimAscii.toString.splitOn "\n"
    | throw (IO.userError "empty operation trace")
  unless header == "p,n,c_forward,c_backward,r_forward,r_backward" do
    throw (IO.userError "unexpected operation trace header")
  let primes := ((List.range 200).filter fun p => 11 < p && first p == p) ++ [257, 509, 1009]
  unless rows.length == primes.length do
    throw (IO.userError "the operation trace does not cover the prime grid")
  for p in primes, row in rows do
    let c := closed .complex (p - 1)
    let expected := [p, p * p, c, c, closed .realForward (p - 1), closed .realBackward (p - 1)]
    unless (row.splitOn ",").map String.toNat? == expected.map some do
      throw (IO.userError s!"operation trace disagrees at p = {p}")
  IO.println "The measured operation totals agree with the prime-square polynomials."
