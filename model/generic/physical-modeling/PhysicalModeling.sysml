package PhysicalModeling {
    doc /*
     * Links a part definition to an external dynamic model, either a Modelica
     * class or an FMI Functional Mock-up Unit (FMU). The SysML part stays the
     * system-model identity; the linked artifact is what a simulation tool
     * executes.
     *
     * A simulation run is an analysis case specializing SimulationScenario:
     * inputs are `in` parameters, signals to trace are `out` parameters, and
     * the time horizon and solver are attributes of the case. This library
     * does not encode constitutive equations or assemble a DAE: component
     * physics is written in Modelica.
     */

    private import ScalarValues::*;
    private import MeasurementReferences::MeasurementUnit;
    private import Quantities::ScalarQuantityValue;
    private import ISQ::*;
    private import SI::*;
    private import Parts::*;

    enum def FmuKind {
        doc /* FMI interface kind of the linked FMU. */
        modelExchange;
        coSimulation;
        scheduledExecution;
    }

    metadata def ModelicaModel {
        doc /*
         * Binds a part definition to a Modelica class. `className` is the
         * fully qualified class. Without `resourceUri`, the class is found on
         * the Modelica libraries the simulation tool loads: the Modelica
         * Standard Library, and for the few parts it has no class for, the
         * `Elan8` Modelica package of this repository (`modelica/Elan8`). With
         * `resourceUri`, the class
         * is in that .mo file or package directory, a path relative to the
         * file that declares the annotation.
         *
         * `parameters` pairs SysML attributes with Modelica parameters, or with variables
         * whose initial value the attribute gives (`attribute :>> position := 0.1 [m]`), and
         * `pins` pairs SysML ports with Modelica pins or connectors, each as
         * "sysmlName=modelicaName", for example ("resistance=R") and
         * ("terminal1=p", "terminal2=n") for the Modelica Standard Library's
         * resistor. A SysML attribute or port with the name of a Modelica
         * parameter or pin is paired without an entry. A parameter receives
         * its attribute's value in SI units. Modelica parameters left unpaired
         * keep their Modelica defaults; every parameter without a default and
         * every pin must be paired. A port that subsets another
         * (`port positive :> terminal1`) is the pin of the port it subsets.
         * A part definition without its own binding uses the binding of its
         * nearest bound supertype.
         */
        :> annotatedElement : SysML::PartDefinition;
        attribute resourceUri : String[0..1];
        attribute className : String;
        attribute parameters : String[0..*];
        attribute pins : String[0..*];
    }

    metadata def FmuModel {
        doc /*
         * Binds a part definition to an FMU. `resourceUri` locates the .fmu.
         * `modelIdentifier` and `fmiVersion` repeat the modelDescription fields
         * a tool would otherwise read from the file.
         */
        :> annotatedElement : SysML::PartDefinition;
        attribute resourceUri : String;
        attribute fmuKind : FmuKind;
        attribute modelIdentifier : String[0..1];
        attribute fmiVersion : String[0..1];
    }

    metadata def ExternalVariable {
        doc /*
         * Modelica component variable or FMU scalar-variable name for the
         * annotated feature. Omit when that name is already the SysML feature
         * name. Used on the `in` and `out` parameters of a SimulationScenario.
         */
        attribute variableName : String;
    }

    metadata def TimeSeriesInput {
        doc /*
         * Time-series file that drives the annotated scenario input, instead
         * of a single constant value.
         */
        attribute resourceUri : String;
    }

    metadata def SampledController {
        doc /*
         * Declares the clock and context for a sampled controller interface.
         * Annotate the simulation scenario, the controller behavior owning the
         * controller state, and the verification case, in that order. The
         * simulation samples inputs on this clock and holds the outputs
         * between ticks. An implementation mapping supplies any latency and
         * associates the model features with that implementation's interface.
         */
        attribute samplePeriod : DurationValue;
    }

    metadata def ControllerInput {
        doc /*
         * Declares a signal read by the controller. Annotate the simulation
         * scenario and one of its output features, in that order. The
         * feature's type defines what the signal is: a quantity value is a
         * continuous (analog) signal, a Boolean a logical (digital) one, an
         * enumeration or Integer a discrete code. The optional unit is the
         * measurement unit of the numeric representation at the controller
         * interface, for example `unit = K;` for a temperature measurement.
         * The optional minimum and maximum give the range the controller
         * receives, for example `minimum = 273.15 [K];`.
         */
        attribute unit : MeasurementUnit[0..1];
        attribute minimum : ScalarQuantityValue[0..1];
        attribute maximum : ScalarQuantityValue[0..1];
    }

    metadata def ControllerOutput {
        doc /*
         * Declares a signal driven by the controller. Annotate the simulation
         * scenario and the controller behavior's output feature, in that
         * order. The feature's type defines what the signal is, as for
         * ControllerInput. The optional unit is the measurement unit of the
         * numeric representation at the controller interface, for example
         * `unit = W;` for a power command, and the optional minimum and
         * maximum give the range the controller drives.
         */
        attribute unit : MeasurementUnit[0..1];
        attribute minimum : ScalarQuantityValue[0..1];
        attribute maximum : ScalarQuantityValue[0..1];
    }

    attribute def SolverSelection {
        doc /*
         * Integrator for a Modelica model or an FMI Model Exchange FMU.
         * `name` is the identifier the target tool accepts, for example
         * "dassl", "ida", "cvode", or "euler". Co-simulation uses
         * SimulationScenario::communicationStep and may leave this unset.
         */
        attribute name : String;
        attribute relativeTolerance : Real[0..1];
        attribute absoluteTolerance : Real[0..1];
        attribute fixedStep : DurationValue[0..1];
    }

    analysis def SimulationScenario {
        doc /*
         * One simulation run of the subject part. The subject's behavior is
         * the Modelica class or FMU linked on its part definition.
         *
         * Specialize this definition to bind the subject, set the time horizon
         * and solver, declare `in` parameters for inputs, and declare `out`
         * parameters for signals to trace. A specialization may add an
         * objective when the run is also a pass/fail check.
         */
        subject simulatedSystem : Part;

        attribute startTime : DurationValue = 0 [s];
        attribute stopTime : DurationValue;
        attribute outputInterval : DurationValue[0..1];
        attribute communicationStep : DurationValue[0..1];
        attribute solver : SolverSelection[0..1];
    }
}
