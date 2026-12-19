import ClockBridge
import Axial405
import Train405
import Reading405
import Release405
import Arrival405

#check RedshiftLWFormal.B_from_geometry_value
#check RedshiftLWFormal.redshiftLW_stage02_native_clock
#print axioms ClockBridge.radial_action
#print axioms ClockBridge.radial_update
#print axioms ClockBridge.native_slope
#print axioms ClockBridge.flat

#print axioms Carrier405.native_step
#print axioms Carrier405.train_free
#print axioms Carrier405.stationary_control
#print axioms Carrier405.oriented
#print axioms Carrier405.released_free
#print axioms Carrier405.exact_arrival
#print axioms Carrier405.front_decay
#print axioms Carrier405.first_interval
#print axioms Carrier405.local_comparison

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  for mod in [`ClockBridge, `Axial405, `Train405, `Reading405, `Release405, `Arrival405] do
    let idx := env.header.moduleNames.idxOf mod
    if idx >= env.header.moduleNames.size then throwError "Missing packet module"
    let names := env.header.moduleData[idx]!.constNames
    if names.isEmpty then throwError "Empty packet module"
    for name in names do
      let some info := env.find? name | throwError "Missing declaration {name}"
      if let .axiomInfo _ := info then throwError "Declared axiom {name}"
      for ax in ← Lean.collectAxioms name do
        unless [``propext, ``Classical.choice, ``Quot.sound].contains ax do
          throwError "Forbidden dependency {ax} in {name}"
    logInfo m!"{mod} audited {names.size} declarations"
