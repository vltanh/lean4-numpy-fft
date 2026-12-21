module

public meta import Lean.Elab.Command
import all NumpyFFT
import all NumpyFFT.Bounds
import all NumpyFFT.Certificate
import all NumpyFFT.Counterexample
import all NumpyFFT.Defs
import all NumpyFFT.Factors
import all NumpyFFT.Gap
import all NumpyFFT.Loops
import all NumpyFFT.Planner
import all NumpyFFT.Reduction
import all NumpyFFT.Repair
import all NumpyFFT.Threshold
import all Palomar.Solution

/-! Audit transitive axiom dependencies, including private declarations and proof auxiliaries. -/

open Lean Elab Command

elab "#audit" : command => do
  let env ← getEnv
  let allowed := [``propext, ``Classical.choice, ``Quot.sound]
  let mut report := #[]
  for modName in env.header.moduleNames, data in env.header.moduleData do
    unless (`NumpyFFT).isPrefixOf modName || modName == `Palomar.Solution do continue
    for name in data.constNames do
      let axioms ← liftCoreM <| collectAxioms name
      unless axioms.all (allowed.contains ·) do
        throwError m!"unexpected axioms in {name} {axioms}"
      if name.getPrefix == `NumpyFFTChallenge then
        let names := (axioms.map toString).qsort (· < ·)
        let deps := if names.isEmpty then "none" else String.intercalate ", " names.toList
        report := report.push s!"{name}  {deps}"
  if report.isEmpty then throwError "no comparison theorems found"
  logInfo (String.intercalate "\n" (report.qsort (· < ·)).toList)

#audit

example : NumpyFFT.closed .complex 12 = 9600 := by decide
