# Modelica behaviour of the domain libraries

A part definition gets its physics from a Modelica class, named with
`@Elan8::PhysicalModeling::ModelicaModel` (see
[`PhysicalModeling`](../model/generic/physical-modeling/README.md)). Most parts bind to the
Modelica Standard Library (MSL), at the version `package.mo` declares with `uses`; this directory holds the `Elan8` Modelica package
for the few the MSL has no class for.

| SysML package under `Elan8` | MSL 4.1.0 families |
| --- | --- |
| [`Control`](../model/technical/control/Control.sysml) | Scalar sources, arithmetic, continuous response and control, limits and delay |
| [`Electronics::Components`](../model/technical/electronics/components/ElectronicComponentDomain.sysml) | Analog passives, controlled sources, waveform sources, meters and semiconductor models |
| [`Magnetics`](../model/technical/magnetics/Magnetics.sysml) | Fixed-geometry flux tubes, sources, sensors, permeance, reluctance and electrical-to-magnetic conversion |
| [`Mechanical::Rotational`](../model/technical/mechanical/rotational/RotationalDomain.sysml), [`Mechanical::Translational`](../model/technical/mechanical/translational/TranslationalDomain.sysml) and [`Mechanical::Drivetrain`](../model/technical/mechanical/drivetrain/DrivetrainDomain.sysml) | 1D motion sources, sensors, compliance, inertia and transmission |
| [`Thermal`](../model/technical/thermal/Thermal.sysml) | Heat storage, conduction, convection, radiation, sources and sensors |

The [scalar control example](../model/technical/control/examples/scalar-control-response/scalar-control-response.sysml)
connects a step signal through a gain to a first-order plant. The
[thermal example](../model/technical/thermal/examples/thermal-response/thermal-response.sysml)
models the temperature response of a heated mass exchanging heat with ambient.
For thermal heat-flow settings use the SysML standard library's `['J/s']` reference.

The [DC motor drive](../model/technical/mechanical/examples/dc-motor-drive/README.md) composes
the brushed motor, a step voltage source, a rotational load and two sensors in SysML.
The [linear converter example](../model/technical/mechanical/examples/translational-emf/translational-emf.sysml)
connects an electrical source and resistor to a mechanical flange moving at a prescribed
speed. The voltage drop across the converter is 6 V and the resulting force is 6 N.

Specializations use their supertype's binding: a `TantalumCapacitor` is a
`Modelica.Electrical.Analog.Basic.Capacitor`. The catalog type `Diode` carries
ratings. Use `IdealDiode` or `ExponentialDiode` to select an electrical behavior,
or `AvalancheZenerDiode` for the MSL reverse-breakdown model.

`BrushedDcMotor` has its own class because the MSL's DC machine is a loss and thermal model whose
parameters are a datasheet's nominal point, not the plain resistance, inductance, torque constant
and rotor inertia that sizing a drive starts from. The class composes MSL elements: a `Resistor`, an
`Inductor`, a `RotationalEMF` and an `Inertia`. It is also the torque-level equivalent of a brushless
or permanent-magnet synchronous motor under ideal commutation or field-oriented control; a model of
the three phases themselves is not in the libraries yet.

## Initial values

A SysML attribute paired with a Modelica *variable* instead of a parameter names a state of
the component: `Translational::Mass` pairs `position` with `s` and `velocity` with `v`. A
simulation tool starts that state at the attribute's initial value, written with `:=`, and at
the Modelica class's default when there is none. `=` binds a parameter, so it is an error on a
state:

```sysml
part body : Mass {
    attribute :>> mass = 1 [kg];            // parameter m
    attribute :>> position := 0.1 [m];      // state s, starts at 0.1 m
}
```

See [`examples/mass-spring-damper`](../model/technical/mechanical/examples/mass-spring-damper/mass-spring-damper.sysml).

## Names

A binding pairs names with `parameters` and `pins`, as "sysmlName=modelicaName":

```sysml
part def Resistor :> TwoTerminalPassiveComponent {
    @Elan8::PhysicalModeling::ModelicaModel {
        className = "Modelica.Electrical.Analog.Basic.Resistor";
        parameters = ("resistance=R");
        pins = ("terminal1=p", "terminal2=n");
    }
    attribute resistance : ResistanceValue;
}
```

Names that are the same on both sides need no entry, so the `Elan8` classes use the SysML
names. Modelica parameters left unpaired keep their defaults; every parameter without a
default and every pin must be paired.

## Checks

```bash
modelica/tests/run.sh
```

downloads the pinned rumoca release and MSL into `modelica/tests/.cache` (needs `gh`), checks
every binding against its class (`scripts/check_modelica_bindings.py`), then simulates small
circuits of the bound classes (`tests/Elan8Tests.mo`) and the mass-spring example, and
compares the results with references derived without a simulator (`tests/check.py`):
closed-form circuit solutions, and the MSL transistor's Ebers-Moll equations solved with
Newton's method. This directory is not part of the KPAR bundle.

## MSL binding coverage

The Modelica CI job publishes covered and missing class counts by MSL domain.
Expand a domain in the job summary to see the names of both sets, grouped by
package. The comparison scans the pinned MSL release for public, non-partial
models and blocks declared in packages. It excludes `Resources` source files
and classes under `BaseClasses`, `Examples`, `Icons`, `Interfaces`, `Internal`,
and `UsersGuide`.

An MSL class counts as covered when a reusable domain-library part binds directly
to it and passes the binding check. The reference simulations exercise individual
assemblies separately. The baseline pins the direct bindings across the five
covered MSL domains.

Select new bindings when the component has a reusable engineering role and its
interface can be represented with typed ports and parameter attributes. Use
SysML's native states, actions and quantity library for state machines,
operations and units. Keep Modelica package internals in Modelica. A binding
must map the connectors exposed in its selected default configuration and
supply the required parameters. Add the class to the baseline and use a
reference simulation when introducing a new connector family or an important
new composition.

The remaining catalog includes several interfaces that need broader Run42
support. Fluid networks need medium selection and stream semantics, polyphase
circuits need connector arrays, and many digital and clocked blocks need
non-Real signals. Conditional connectors and array-valued parameters also
affect parts of the mechanics and thermal catalogs. The fixed-geometry flux tubes
use MSL's default nonlinear material record. Configurable material records need
support for structured parameters. The analytic derivative block currently
fails to flatten in pinned Rumoca 0.10.4.

CI checks every class listed in [the coverage baseline](tests/msl-coverage-baseline.txt).
New bindings appear in the report automatically. Add a class to the baseline when
its continued availability should be checked in CI.

To generate the same report locally using the pinned MSL release:

```bash
python3 scripts/check_modelica_bindings.py --msl "/path/to/Modelica 4.1.0" \
  --coverage-report msl-coverage.md --coverage-baseline modelica/tests/msl-coverage-baseline.txt
```

## Mechanics binding generator

[The reviewed mappings](mechanics-pilot.json) select MSL classes and name their
SysML parts, ports, and parameters. Rumoca 0.10.4 resolves inherited connectors,
parameter types, units, and defaults. The generator verifies the reviewed
mappings against that interface and updates only the marked regions of the
rotational and translational libraries. The force sources use the MSL default
of a fixed support. Changes to that default or to the resolved connector or
parameter inventory require review.

```bash
python3 -B scripts/generate_mechanics_bindings.py --rumoca /path/to/rumoca \
  --msl "/path/to/Modelica 4.1.0"
```

CI runs the same command with `--check` to detect drift in the committed
definitions. The command lists outstanding classes across the 1D components,
sensors, and sources packages. Validated bindings appear in the MSL coverage
table. The CI summary also records successful Modelica reference simulations.
The [force-driven mass](../model/technical/mechanical/examples/force-driven-mass/README.md)
exercises constant, step, and signal-controlled forces and measured motion
through SysML and Run42.

### MultiBody and advanced 1D interfaces

Rumoca 0.10.4 can run the MSL elementary pendulum as a precomposed Modelica
model. That assembly declares an `inner World` and supplies three-element
vectors for the revolute axis and body centre of mass. To compose it from
SysML parts, Run42 needs a way to declare the shared world at assembly scope,
pass dimensioned vector parameters, and map a typed 3D frame connection.

Completing the 1D catalog also requires array inputs for the `Move` sources,
configurable friction and loss tables, and verified conditional connector
configurations. The coverage report continues to list these classes until they
have validated bindings.
