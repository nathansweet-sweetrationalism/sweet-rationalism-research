# Sweet–Brash two-stage measurement-value certificate

Proof-only synthetic example; no tissue data or private correspondence. A deterministic policy may choose a follow-up from the visible first observation and a final action from the visible history. Feasibility and integer net gain over a baseline must hold in every listed world, after both stage costs. The solver is exact for the admitted finite policy list; it does not claim the list exhausts every implementable policy or that the worlds are empirically adequate. An external qualification flag and nonempty inputs are required. Uncertain costs or visibility laws must be reflected in the model or lead to abstention; no statistical coverage theorem is claimed.

## Reproduce

With the pinned Lean toolchain, run `lean -o /tmp/TwoStageMeasurementValue.olean TwoStageMeasurementValue.lean` and `python3 check_fixtures.py`. Lean 4.19.0 (6caaee842e94), standard library only. Twenty-six named theorems compiled; no proof holes, native decisions or added axioms. The listed core uses only the reported Lean standard axioms; the finite decision fixtures reported no axioms. Exact source SHA-256 e1ce62df327acec859310d994dc6be3242fae642cb80d111295bd72dc7493723.

```
'SweetBrash.MeasurementValue.search_go' depends on axioms: [propext, Quot.sound]
'SweetBrash.MeasurementValue.search_noGo_iff' depends on axioms: [propext, Quot.sound]
'SweetBrash.MeasurementValue.rejectingWorld_sound' depends on axioms: [propext]
'SweetBrash.MeasurementValue.search_rejected_policy_has_counterexample' depends on axioms: [propext, Quot.sound]
'SweetBrash.MeasurementValue.go_iff' depends on axioms: [propext, Quot.sound]
'SweetBrash.MeasurementValue.noGo_iff' depends on axioms: [propext, Quot.sound]
'SweetBrash.MeasurementValue.decision_same_visible_history' does not depend on any axioms
'SweetBrash.MeasurementValue.Fixtures.opposite_no_common_policy' depends on axioms: [propext]
'SweetBrash.MeasurementValue.Fixtures.either_measurement_alone_loses' does not depend on any axioms
'SweetBrash.MeasurementValue.Fixtures.paired_go' does not depend on any axioms
'SweetBrash.MeasurementValue.Fixtures.adaptive_go' does not depend on any axioms
'SweetBrash.MeasurementValue.Fixtures.all_fixed_actions_noGo' does not depend on any axioms
'SweetBrash.MeasurementValue.Fixtures.visible_policy_margins' does not depend on any axioms
PASS: opposite decoder, one-bit and paired histories, visibility and costs
Exact best worst-case gains: opposite -5; either single bit -5; pair +2; fixed visibility -1; adaptive visibility +1
```
