import ClockBridge

#check RedshiftLWFormal.B_from_geometry_value
#check RedshiftLWFormal.redshiftLW_stage02_native_clock
#print axioms ClockBridge.radial_action
#print axioms ClockBridge.radial_update
#print axioms ClockBridge.native_slope
#print axioms ClockBridge.flat

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let idx := env.header.moduleNames.idxOf `ClockBridge
  if idx >= env.header.moduleNames.size then throwError "Missing packet module"
  let names := env.header.moduleData[idx]!.constNames
  if names.isEmpty then throwError "Empty packet module"
  for name in names do
    let some info := env.find? name | throwError "Missing declaration {name}"
    if let .axiomInfo _ := info then throwError "Declared axiom {name}"
    for ax in ← Lean.collectAxioms name do
      unless [``propext, ``Classical.choice, ``Quot.sound].contains ax do
        throwError "Forbidden dependency {ax} in {name}"
  logInfo m!"ClockBridge audited {names.size} declarations"
