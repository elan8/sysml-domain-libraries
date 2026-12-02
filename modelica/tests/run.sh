#!/usr/bin/env bash
# Checks every @ModelicaModel binding against its class (scripts/check_modelica_bindings.py), then
# compiles and simulates circuits of the bound classes with rumoca and checks the results against
# references derived without a simulator (check.py). Downloads the pinned rumoca release and the
# Modelica Standard Library into modelica/tests/.cache on first use; needs the GitHub CLI (`gh`).
set -euo pipefail

RUMOCA_VERSION=v0.10.4
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
# The Standard Library version is declared once, by the package's `uses(Modelica(version=...))`.
MSL_NUMBER="$(sed -n 's/.*uses(Modelica(version *= *"\([0-9.]*\)")).*/\1/p' "$repo/modelica/Elan8/package.mo")"
[[ -n "$MSL_NUMBER" ]] || { echo "modelica/Elan8/package.mo declares no uses(Modelica(version=...))" >&2; exit 1; }
MSL_VERSION="v$MSL_NUMBER"
cache="$here/.cache"
out="$here/out"
mkdir -p "$cache" "$out"

rumoca="$cache/rumoca-$RUMOCA_VERSION"
if [[ ! -x "$rumoca" ]]; then
  gh release download "$RUMOCA_VERSION" -R CogniPilot/rumoca -p rumoca-linux-x86_64 -O "$rumoca" --clobber
  chmod +x "$rumoca"
fi
msl="$cache/msl-$MSL_VERSION"
if [[ ! -d "$msl" ]]; then
  gh release download "$MSL_VERSION" -R modelica/ModelicaStandardLibrary \
    -p "ModelicaStandardLibrary_${MSL_VERSION}.zip" -O "$cache/msl.zip" --clobber
  unzip -q "$cache/msl.zip" -d "$msl"
fi
roots=(--source-root "$repo/modelica/Elan8" --source-root "$msl/Modelica $MSL_NUMBER"
       --source-root "$msl/Complex.mo" --source-root "$msl/ModelicaServices $MSL_NUMBER")
tol=(--rtol 1e-9 --atol 1e-12)

python3 -B "$here/test_msl_catalog.py"
python3 "$repo/scripts/check_modelica_bindings.py" --msl "$msl/Modelica $MSL_NUMBER" \
  --coverage-report "$out/msl-coverage.md" --coverage-baseline "$here/msl-coverage-baseline.txt"
python3 -B "$repo/scripts/generate_mechanics_bindings.py" --check --rumoca "$rumoca" \
  --msl "$msl/Modelica $MSL_NUMBER"
"$rumoca" --version
sim() { # model output-step
  "$rumoca" sim "$here/Elan8Tests.mo" -m "Elan8Tests.$1" "${roots[@]}" "${tol[@]}" --dt "$2" -o "$out/$1.csv"
}
sim CellResistor 0.5
sim RcCharge 1e-5
sim NpnDriver 1e-5
sim PnpDriver 1e-5
sim CellCurrentSource 0.5
sim MassSpringDamper 0.01
sim DcMotorSpinUp 1e-3
sim DriveWheel 1e-3
sim PmsmLockedRotor 1e-4
sim PmsmFreeSpin 1e-4
sim BldcLockedSine 1e-4
sim BldcLockedTrapezoid 1e-4
sim BldcFreeSpinSine 1e-4
sim StepperLockedRotor 1e-5
sim StepperOscillation 1e-5
sim StepperTorqueSlow 1e-5
sim StepperTorqueFast 1e-5
sim StepperOpenLoopRun 1e-5
sim StepperSaturated 1e-5
sim TorsionalOscillator 0.01
sim TorqueSpinUp 0.01
sim ForceDrivenMass 0.01
sim CommandedLinearMotion 0.01
sim ThermalStepResponse 0.05
sim ScalarStepResponse 0.02
sim MagneticCircuit 0.01
sim AnalogSineResponse 0.01
sim LimitedIntegratorResponse 0.01
sim VoltageControlledSwitchResponse 0.01
sim TranslationalEmfResponse 0.01
sim RectangularFluxTubeResponse 0.01
"$rumoca" sim "$repo/model/generic/physical-modeling/examples/mass-spring/models/MassSpring.mo" \
  -m Example.MassSpring "${tol[@]}" --dt 0.01 -o "$out/MassSpring.csv"

python3 "$here/check.py" "$out"
python3 "$repo/model/technical/mechanical/examples/force-driven-mass/check_position.py" "$out/ForceDrivenMass.csv"
python3 "$repo/model/technical/mechanical/examples/force-driven-mass/check_position.py" "$out/CommandedLinearMotion.csv" --commanded
cat >> "$out/msl-coverage.md" <<'EOF'

## Mechanics reference simulations

The Modelica reference simulations matched analytical results for shaft angle,
speed, and acceleration under constant torque, measured position under
constant and step forces, and measured motion under a signal-controlled force.
The binding inventory above records validated SysML bindings. The CI reference
simulations run from Modelica fixtures.
EOF
