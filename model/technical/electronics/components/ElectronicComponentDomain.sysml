package Components {
    private import Elan8::Electronics::Core::*;
    private import Elan8::Electronics::Interconnection::*;
    private import ISQ::*;
    private import ScalarValues::*;

    attribute def ComponentPackage :> String {
        doc /* Package or footprint designation, for example 0603 or SOT-23. */
    }

    attribute def ComponentTolerance :> Real {
        doc /* Relative tolerance expressed as a fraction, for example 0.05 for 5%. */
    }

    abstract part def BoardLevelElectronicComponent :> ElectronicsComponent {
        attribute packageType : ComponentPackage;
    }

    abstract part def TwoTerminalElectronicComponent
        :> BoardLevelElectronicComponent {
        port terminal1 : ElectricalTerminalPort;
        port terminal2 : ElectricalTerminalPort;
    }

    abstract part def ThreeTerminalElectronicComponent
        :> BoardLevelElectronicComponent {
        port terminal1 : ElectricalTerminalPort;
        port terminal2 : ElectricalTerminalPort;
        port terminal3 : ElectricalTerminalPort;
    }

    abstract part def PassiveElectronicComponent
        :> BoardLevelElectronicComponent;

    abstract part def TwoTerminalPassiveComponent
        :> PassiveElectronicComponent, TwoTerminalElectronicComponent;

    part def Resistor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Resistor";
            parameters = ("resistance=R");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute resistance : ResistanceValue;
        attribute tolerance : ComponentTolerance;
        attribute ratedPower : PowerValue;
        attribute maximumWorkingVoltage : ElectricPotentialValue;
    }

    part def Capacitor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Capacitor";
            parameters = ("capacitance=C");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute capacitance : CapacitanceValue;
        attribute tolerance : ComponentTolerance;
        attribute ratedVoltage : ElectricPotentialValue;
    }

    part def CeramicCapacitor :> Capacitor;

    part def PolarizedCapacitor :> Capacitor {
        port positive : ElectricalTerminalPort :> terminal1;
        port negative : ElectricalTerminalPort :> terminal2;
    }

    part def ElectrolyticCapacitor :> PolarizedCapacitor;
    part def TantalumCapacitor :> PolarizedCapacitor;

    part def Inductor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Inductor";
            parameters = ("inductance=L");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute inductance : InductanceValue;
        attribute tolerance : ComponentTolerance;
        attribute ratedCurrent : ElectricCurrentValue;
    }

    part def Fuse :> TwoTerminalPassiveComponent {
        attribute ratedCurrent : ElectricCurrentValue;
        attribute ratedVoltage : ElectricPotentialValue;
    }

    part def VoltageSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.ConstantVoltage";
            parameters = ("sourceVoltage=V");
            pins = ("terminal1=p", "terminal2=n");
        }
        doc /*
         * Ideal zero-internal-impedance source. Distinct from the
         * system-level power architecture parts in
         * Elan8::Electronics::Power (BatteryPack, VoltageRegulator, ...),
         * which model real supply hardware rather than an idealized
         * schematic primitive.
         */
        attribute sourceVoltage : ElectricPotentialValue;
    }

    part def CurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.ConstantCurrent";
            parameters = ("sourceCurrent=I");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute sourceCurrent : ElectricCurrentValue;
    }

    port def VoltageSignalPort {
        out attribute voltage : ElectricPotentialValue;
    }

    port def CurrentSignalPort {
        out attribute current : ElectricCurrentValue;
    }

    part def SignalControlledVoltageSource :> TwoTerminalElectronicComponent {
        doc /* Applies the command voltage across terminal1 and terminal2. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.SignalVoltage";
            pins = ("terminal1=p", "terminal2=n", "command=v");
        }
        port command : ~VoltageSignalPort;
    }

    part def StepVoltageSource :> TwoTerminalElectronicComponent {
        doc /* At stepTime, the voltage changes from initialVoltage to initialVoltage plus stepHeight. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.StepVoltage";
            parameters = ("stepHeight=V", "stepTime=startTime", "initialVoltage=offset");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute stepHeight : ElectricPotentialValue;
        attribute stepTime : DurationValue;
        attribute initialVoltage : ElectricPotentialValue;
    }

    part def CurrentSensor :> TwoTerminalElectronicComponent {
        doc /* Ideal series sensor. Current is positive from terminal1 to terminal2. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sensors.CurrentSensor";
            pins = ("terminal1=p", "terminal2=n", "signal=i");
        }
        port signal : CurrentSignalPort;
        attribute i : ElectricCurrentValue;
    }

    part def Ground :> BoardLevelElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Ground";
            pins = ("terminal=p");
        }
        doc /* Reference node of a circuit. */
        port terminal : ElectricalTerminalPort;
    }

    part def CrystalResonator :> TwoTerminalPassiveComponent {
        attribute resonantFrequency : FrequencyValue;
        attribute loadCapacitance : CapacitanceValue;
    }

    abstract part def SemiconductorDevice
        :> BoardLevelElectronicComponent;

    part def Diode
        :> SemiconductorDevice, TwoTerminalElectronicComponent {
        port anode : ElectricalTerminalPort :> terminal1;
        port cathode : ElectricalTerminalPort :> terminal2;
        attribute forwardVoltage : ElectricPotentialValue;
        attribute maximumReverseVoltage : ElectricPotentialValue;
        attribute maximumForwardCurrent : ElectricCurrentValue;
    }

    part def SchottkyDiode :> Diode;

    part def ZenerDiode :> Diode {
        attribute zenerVoltage : ElectricPotentialValue;
    }

    part def LightEmittingDiode :> Diode {
        attribute dominantWavelength : LengthValue;
    }

    abstract part def Transistor
        :> SemiconductorDevice, ThreeTerminalElectronicComponent;

    abstract part def BipolarJunctionTransistor :> Transistor {
        doc /* A bipolar junction transistor: an NpnTransistor or a PnpTransistor. */
        port base : ElectricalTerminalPort :> terminal1;
        port collector : ElectricalTerminalPort :> terminal2;
        port emitter : ElectricalTerminalPort :> terminal3;
        attribute currentGain : Real;
        attribute maximumCollectorEmitterVoltage : ElectricPotentialValue;
        attribute maximumCollectorCurrent : ElectricCurrentValue;
    }

    part def NpnTransistor :> BipolarJunctionTransistor {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Semiconductors.NPN";
            parameters = ("currentGain=Bf");
            pins = ("base=B", "collector=C", "emitter=E");
        }
    }

    part def PnpTransistor :> BipolarJunctionTransistor {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Semiconductors.PNP";
            parameters = ("currentGain=Bf");
            pins = ("base=B", "collector=C", "emitter=E");
        }
    }

    enum def FieldEffectChannel {
        nChannel;
        pChannel;
    }

    abstract part def FieldEffectTransistor :> Transistor {
        port gate : ElectricalTerminalPort :> terminal1;
        port drain : ElectricalTerminalPort :> terminal2;
        port source : ElectricalTerminalPort :> terminal3;
        attribute channel : FieldEffectChannel;
        attribute maximumDrainSourceVoltage : ElectricPotentialValue;
        attribute maximumDrainCurrent : ElectricCurrentValue;
    }

    part def Mosfet :> FieldEffectTransistor;
    part def JunctionFieldEffectTransistor :> FieldEffectTransistor;

    part def IntegratedCircuit :> SemiconductorDevice {
        port pins : ElectricalTerminalPort[2..*];
    }

    // Modelica analog primitives.

    port def ElectricPowerSignalPort {
        out attribute power : PowerValue;
    }

    port def ResistanceSignalPort {
        out attribute resistance : ResistanceValue;
    }

    port def ConductanceSignalPort {
        out attribute conductance : ConductanceValue;
    }

    port def CapacitanceSignalPort {
        out attribute capacitance : CapacitanceValue;
    }

    port def InductanceSignalPort {
        out attribute inductance : InductanceValue;
    }

    abstract part def FourTerminalElectronicComponent :> BoardLevelElectronicComponent {
        port inputPositive : ElectricalTerminalPort;
        port inputNegative : ElectricalTerminalPort;
        port outputPositive : ElectricalTerminalPort;
        port outputNegative : ElectricalTerminalPort;
    }

    abstract part def FourTerminalMosfet :> Mosfet {
        port bulk : ElectricalTerminalPort;
    }

    part def Conductor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Conductor";
            parameters = ("conductance=G");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute conductance : ConductanceValue;
    }

    part def Potentiometer :> ThreeTerminalElectronicComponent {
        doc /* The terminal3 wiper position is set as a fraction of the full track. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Potentiometer";
            parameters = ("resistance=R", "wiperPosition=rConstant");
            pins = ("terminal1=pin_p", "terminal2=pin_n", "terminal3=contact");
        }
        attribute resistance : ResistanceValue;
        attribute wiperPosition : Real[0..1];
    }

    part def VariableResistor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.VariableResistor";
            pins = ("terminal1=p", "terminal2=n", "command=R");
        }
        port command : ~ResistanceSignalPort;
    }

    part def VariableConductor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.VariableConductor";
            pins = ("terminal1=p", "terminal2=n", "command=G");
        }
        port command : ~ConductanceSignalPort;
    }

    part def VariableCapacitor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.VariableCapacitor";
            parameters = ("minimumCapacitance=Cmin");
            pins = ("terminal1=p", "terminal2=n", "command=C");
        }
        port command : ~CapacitanceSignalPort;
        attribute minimumCapacitance : CapacitanceValue[0..1];
    }

    part def VariableInductor :> TwoTerminalPassiveComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.VariableInductor";
            parameters = ("minimumInductance=Lmin");
            pins = ("terminal1=p", "terminal2=n", "command=L");
        }
        port command : ~InductanceSignalPort;
        attribute minimumInductance : InductanceValue[0..1];
    }

    part def CoupledInductor :> FourTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Transformer";
            parameters = ("primaryInductance=L1", "secondaryInductance=L2", "mutualInductance=M");
            pins = ("inputPositive=p1", "inputNegative=n1", "outputPositive=p2", "outputNegative=n2");
        }
        attribute primaryInductance : InductanceValue;
        attribute secondaryInductance : InductanceValue;
        attribute mutualInductance : InductanceValue;
    }

    part def Gyrator :> FourTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.Gyrator";
            parameters = ("forwardConductance=G1", "reverseConductance=G2");
            pins = ("inputPositive=p1", "inputNegative=n1", "outputPositive=p2", "outputNegative=n2");
        }
        attribute forwardConductance : ConductanceValue;
        attribute reverseConductance : ConductanceValue;
    }

    part def VoltageControlledVoltageSource :> FourTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.VCV";
            pins = ("inputPositive=p1", "inputNegative=n1", "outputPositive=p2", "outputNegative=n2");
        }
        attribute gain : Real;
    }

    part def VoltageControlledCurrentSource :> FourTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.VCC";
            parameters = ("transconductance=transConductance");
            pins = ("inputPositive=p1", "inputNegative=n1", "outputPositive=p2", "outputNegative=n2");
        }
        attribute transconductance : ConductanceValue;
    }

    part def CurrentControlledVoltageSource :> FourTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.CCV";
            parameters = ("transresistance=transResistance");
            pins = ("inputPositive=p1", "inputNegative=n1", "outputPositive=p2", "outputNegative=n2");
        }
        attribute transresistance : ResistanceValue;
    }

    part def CurrentControlledCurrentSource :> FourTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.CCC";
            pins = ("inputPositive=p1", "inputNegative=n1", "outputPositive=p2", "outputNegative=n2");
        }
        attribute gain : Real;
    }

    part def OpenCircuit :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.Idle";
            pins = ("terminal1=p", "terminal2=n");
        }
    }

    part def ShortCircuit :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.Short";
            pins = ("terminal1=p", "terminal2=n");
        }
    }

    part def IdealDiode :> Diode {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.IdealDiode";
            parameters = ("onResistance=Ron", "offConductance=Goff", "kneeVoltage=Vknee");
            pins = ("anode=p", "cathode=n");
        }
        attribute onResistance : ResistanceValue[0..1];
        attribute offConductance : ConductanceValue[0..1];
        attribute kneeVoltage : ElectricPotentialValue[0..1];
    }

    part def ExponentialDiode :> Diode {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Semiconductors.Diode";
            parameters = ("saturationCurrent=Ids", "thermalVoltage=Vt", "seriesResistance=R");
            pins = ("anode=p", "cathode=n");
        }
        attribute saturationCurrent : ElectricCurrentValue[0..1];
        attribute thermalVoltage : ElectricPotentialValue[0..1];
        attribute seriesResistance : ResistanceValue[0..1];
    }

    part def AvalancheZenerDiode :> ZenerDiode {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Semiconductors.ZDiode";
            parameters = (
                "zenerVoltage=Bv",
                "breakdownCurrent=Ibv",
                "saturationCurrent=Ids",
                "seriesResistance=R"
            );
            pins = ("anode=p", "cathode=n");
        }
        attribute breakdownCurrent : ElectricCurrentValue[0..1];
        attribute saturationCurrent : ElectricCurrentValue[0..1];
        attribute seriesResistance : ResistanceValue[0..1];
    }

    part def NChannelMosfet :> FourTerminalMosfet {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Semiconductors.NMOS";
            parameters = ("thresholdVoltage=Vt", "channelWidth=W", "channelLength=L");
            pins = ("gate=G", "drain=D", "source=S", "bulk=B");
        }
        attribute :>> channel = FieldEffectChannel::nChannel;
        attribute thresholdVoltage : ElectricPotentialValue[0..1];
        attribute channelWidth : LengthValue[0..1];
        attribute channelLength : LengthValue[0..1];
    }

    part def PChannelMosfet :> FourTerminalMosfet {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Semiconductors.PMOS";
            parameters = ("thresholdVoltage=Vt", "channelWidth=W", "channelLength=L");
            pins = ("gate=G", "drain=D", "source=S", "bulk=B");
        }
        attribute :>> channel = FieldEffectChannel::pChannel;
        attribute thresholdVoltage : ElectricPotentialValue[0..1];
        attribute channelWidth : LengthValue[0..1];
        attribute channelLength : LengthValue[0..1];
    }

    part def IdealOperationalAmplifier :> ThreeTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.IdealOpAmp3Pin";
            pins = ("terminal1=in_p", "terminal2=in_n", "terminal3=out");
        }
    }

    part def VoltageSensor :> TwoTerminalElectronicComponent {
        doc /* Measures terminal1 potential minus terminal2 potential. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sensors.VoltageSensor";
            pins = ("terminal1=p", "terminal2=n", "signal=v");
        }
        port signal : VoltageSignalPort;
        attribute v : ElectricPotentialValue;
    }

    part def PotentialSensor :> BoardLevelElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sensors.PotentialSensor";
            pins = ("terminal=p", "signal=phi");
        }
        port terminal : ElectricalTerminalPort;
        port signal : VoltageSignalPort;
        attribute phi : ElectricPotentialValue;
    }

    part def ElectricalPowerSensor :> BoardLevelElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sensors.PowerSensor";
            pins = (
                "voltagePositive=pv",
                "voltageNegative=nv",
                "currentPositive=pc",
                "currentNegative=nc",
                "powerSignal=power"
            );
        }
        port voltagePositive : ElectricalTerminalPort;
        port voltageNegative : ElectricalTerminalPort;
        port currentPositive : ElectricalTerminalPort;
        port currentNegative : ElectricalTerminalPort;
        port powerSignal : ElectricPowerSignalPort;
        attribute power : PowerValue;
    }

    part def ElectricalMultimeter :> BoardLevelElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sensors.MultiSensor";
            pins = (
                "voltagePositive=pv",
                "voltageNegative=nv",
                "currentPositive=pc",
                "currentNegative=nc",
                "voltageSignal=v",
                "currentSignal=i",
                "powerSignal=power"
            );
        }
        port voltagePositive : ElectricalTerminalPort;
        port voltageNegative : ElectricalTerminalPort;
        port currentPositive : ElectricalTerminalPort;
        port currentNegative : ElectricalTerminalPort;
        port voltageSignal : VoltageSignalPort;
        port currentSignal : CurrentSignalPort;
        port powerSignal : ElectricPowerSignalPort;
        attribute v : ElectricPotentialValue;
        attribute i : ElectricCurrentValue;
        attribute power : PowerValue;
    }

    part def SignalControlledCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.SignalCurrent";
            pins = ("terminal1=p", "terminal2=n", "command=i");
        }
        port command : ~CurrentSignalPort;
    }

    part def StepCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.StepCurrent";
            parameters = ("stepHeight=I", "initialCurrent=offset", "stepTime=startTime");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute stepHeight : ElectricCurrentValue;
        attribute initialCurrent : ElectricCurrentValue[0..1];
        attribute stepTime : DurationValue[0..1];
    }

    part def SineVoltageSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.SineVoltage";
            parameters = ("amplitude=V", "frequency=f");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricPotentialValue;
        attribute offset : ElectricPotentialValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
    }

    part def CosineVoltageSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.CosineVoltage";
            parameters = ("amplitude=V", "frequency=f");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricPotentialValue;
        attribute offset : ElectricPotentialValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
    }

    part def RampVoltageSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.RampVoltage";
            parameters = ("amplitude=V");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricPotentialValue;
        attribute offset : ElectricPotentialValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute duration : DurationValue;
    }

    part def SawtoothVoltageSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.SawToothVoltage";
            parameters = ("amplitude=V");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricPotentialValue;
        attribute offset : ElectricPotentialValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute period : DurationValue;
    }

    part def PulseVoltageSource :> TwoTerminalElectronicComponent {
        doc /* Pulse width is expressed in percentage points of the period. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.PulseVoltage";
            parameters = ("amplitude=V", "widthPercent=width");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricPotentialValue;
        attribute offset : ElectricPotentialValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute widthPercent : Real;
        attribute period : DurationValue;
    }

    part def SineCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.SineCurrent";
            parameters = ("amplitude=I", "frequency=f");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricCurrentValue;
        attribute offset : ElectricCurrentValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
    }

    part def CosineCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.CosineCurrent";
            parameters = ("amplitude=I", "frequency=f");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricCurrentValue;
        attribute offset : ElectricCurrentValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
    }

    part def RampCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.RampCurrent";
            parameters = ("amplitude=I");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricCurrentValue;
        attribute offset : ElectricCurrentValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute duration : DurationValue;
    }

    part def SawtoothCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.SawToothCurrent";
            parameters = ("amplitude=I");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricCurrentValue;
        attribute offset : ElectricCurrentValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute period : DurationValue;
    }

    part def PulseCurrentSource :> TwoTerminalElectronicComponent {
        doc /* Pulse width is expressed in percentage points of the period. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.PulseCurrent";
            parameters = ("amplitude=I", "widthPercent=width");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricCurrentValue;
        attribute offset : ElectricCurrentValue[0..1];
        attribute startTime : DurationValue[0..1];
        attribute widthPercent : Real;
        attribute period : DurationValue;
    }

    part def SmoothLimitedOperationalAmplifier :> BoardLevelElectronicComponent {
        doc /* Finite open-loop gain with smooth limiting at the two rail potentials. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.OpAmp";
            parameters = ("openLoopGain=Slope");
            pins = (
                "noninvertingInput=in_p",
                "invertingInput=in_n",
                "outputTerminal=out",
                "upperRail=VMax",
                "lowerRail=VMin"
            );
        }
        port noninvertingInput : ElectricalTerminalPort;
        port invertingInput : ElectricalTerminalPort;
        port outputTerminal : ElectricalTerminalPort;
        port upperRail : ElectricalTerminalPort;
        port lowerRail : ElectricalTerminalPort;
        attribute openLoopGain : Real;
    }

    part def DetailedOperationalAmplifier :> BoardLevelElectronicComponent {
        doc /* Includes input loading and offset, finite bandwidth and output limits. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Basic.OpAmpDetailed";
            parameters = (
                "differentialInputResistance=Rdm", "commonModeInputResistance=Rcm",
                "inputCapacitance=Cin", "inputOffsetVoltage=Vos", "inputBiasCurrent=Ib",
                "differentialGain=Avd0", "commonModeRejectionDecibels=CMRR",
                "dominantPoleFrequency=fp1", "outputResistance=Rout",
                "maximumSourceCurrent=Imaxso", "maximumSinkCurrent=Imaxsi"
            );
            pins = (
                "noninvertingInput=p", "invertingInput=m", "outputTerminal=outp",
                "positiveSupply=p_supply", "negativeSupply=m_supply"
            );
        }
        port noninvertingInput : ElectricalTerminalPort;
        port invertingInput : ElectricalTerminalPort;
        port outputTerminal : ElectricalTerminalPort;
        port positiveSupply : ElectricalTerminalPort;
        port negativeSupply : ElectricalTerminalPort;
        attribute differentialInputResistance : ResistanceValue[0..1];
        attribute commonModeInputResistance : ResistanceValue[0..1];
        attribute inputCapacitance : CapacitanceValue[0..1];
        attribute inputOffsetVoltage : ElectricPotentialValue[0..1];
        attribute inputBiasCurrent : ElectricCurrentValue[0..1];
        attribute differentialGain : Real[0..1];
        attribute commonModeRejectionDecibels : Real[0..1];
        attribute dominantPoleFrequency : FrequencyValue[0..1];
        attribute outputResistance : ResistanceValue[0..1];
        attribute maximumSourceCurrent : ElectricCurrentValue[0..1];
        attribute maximumSinkCurrent : ElectricCurrentValue[0..1];
    }

    part def IdealRailLimitedOperationalAmplifier :> BoardLevelElectronicComponent {
        doc /* Ideal amplifier with output constrained by the two rail potentials. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.IdealOpAmpLimited";
            pins = (
                "noninvertingInput=in_p",
                "invertingInput=in_n",
                "outputTerminal=out",
                "upperRail=VMax",
                "lowerRail=VMin"
            );
        }
        port noninvertingInput : ElectricalTerminalPort;
        port invertingInput : ElectricalTerminalPort;
        port outputTerminal : ElectricalTerminalPort;
        port upperRail : ElectricalTerminalPort;
        port lowerRail : ElectricalTerminalPort;
    }

    part def IdealDifferentialOperationalAmplifier :> BoardLevelElectronicComponent {
        doc /* Ideal op amp with separate differential input and output pin pairs. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.IdealOpAmp";
            pins = ("noninvertingInput=p1", "invertingInput=n1", "outputPositive=p2", "outputNegative=n2");
        }
        port noninvertingInput : ElectricalTerminalPort;
        port invertingInput : ElectricalTerminalPort;
        port outputPositive : ElectricalTerminalPort;
        port outputNegative : ElectricalTerminalPort;
    }

    part def DualRailVoltageSource :> BoardLevelElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.SupplyVoltage";
            parameters = ("positiveVoltage=Vps", "negativeVoltage=Vns");
            pins = ("positiveRail=pin_p", "negativeRail=pin_n", "referenceTerminal=ground");
        }
        port positiveRail : ElectricalTerminalPort;
        port negativeRail : ElectricalTerminalPort;
        port referenceTerminal : ElectricalTerminalPort;
        attribute positiveVoltage : ElectricPotentialValue[0..1];
        attribute negativeVoltage : ElectricPotentialValue[0..1];
    }

    part def VoltageControlledClosingSwitch :> TwoTerminalElectronicComponent {
        doc /* Closes when the control potential exceeds the threshold. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.ControlledIdealClosingSwitch";
            parameters = ("thresholdVoltage=level", "closedResistance=Ron", "openConductance=Goff");
            pins = ("terminal1=p", "terminal2=n", "controlTerminal=control");
        }
        port controlTerminal : ElectricalTerminalPort;
        attribute thresholdVoltage : ElectricPotentialValue[0..1];
        attribute closedResistance : ResistanceValue[0..1];
        attribute openConductance : ConductanceValue[0..1];
    }

    part def VoltageControlledOpeningSwitch :> TwoTerminalElectronicComponent {
        doc /* Opens when the control potential exceeds the threshold. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.ControlledIdealOpeningSwitch";
            parameters = ("thresholdVoltage=level", "closedResistance=Ron", "openConductance=Goff");
            pins = ("terminal1=p", "terminal2=n", "controlTerminal=control");
        }
        port controlTerminal : ElectricalTerminalPort;
        attribute thresholdVoltage : ElectricPotentialValue[0..1];
        attribute closedResistance : ResistanceValue[0..1];
        attribute openConductance : ConductanceValue[0..1];
    }

    part def VoltageControlledChangeoverSwitch :> BoardLevelElectronicComponent {
        doc /* Selects the high throw when the control potential exceeds the threshold. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.ControlledIdealTwoWaySwitch";
            parameters = ("thresholdVoltage=level", "closedResistance=Ron", "openConductance=Goff");
            pins = ("commonTerminal=p", "lowThrow=n1", "highThrow=n2", "controlTerminal=control");
        }
        port commonTerminal : ElectricalTerminalPort;
        port lowThrow : ElectricalTerminalPort;
        port highThrow : ElectricalTerminalPort;
        port controlTerminal : ElectricalTerminalPort;
        attribute thresholdVoltage : ElectricPotentialValue[0..1];
        attribute closedResistance : ResistanceValue[0..1];
        attribute openConductance : ConductanceValue[0..1];
    }

    part def VoltageControlledCrossoverSwitch :> BoardLevelElectronicComponent {
        doc /* Crosses the two paths when the control potential exceeds the threshold. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Ideal.ControlledIdealIntermediateSwitch";
            parameters = ("thresholdVoltage=level", "closedResistance=Ron", "openConductance=Goff");
            pins = ("inputA=p1", "inputB=p2", "outputA=n1", "outputB=n2", "controlTerminal=control");
        }
        port inputA : ElectricalTerminalPort;
        port inputB : ElectricalTerminalPort;
        port outputA : ElectricalTerminalPort;
        port outputB : ElectricalTerminalPort;
        port controlTerminal : ElectricalTerminalPort;
        attribute thresholdVoltage : ElectricPotentialValue[0..1];
        attribute closedResistance : ResistanceValue[0..1];
        attribute openConductance : ConductanceValue[0..1];
    }

    part def DampedSineVoltageSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.ExpSineVoltage";
            parameters = ("amplitude=V", "frequency=f", "dampingCoefficient=damping");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricPotentialValue;
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
        attribute dampingCoefficient : DampingCoefficientValue;
        attribute startTime : DurationValue[0..1];
        attribute offset : ElectricPotentialValue[0..1];
    }

    part def ExponentialPulseVoltageSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.ExponentialsVoltage";
            parameters = ("amplitude=vMax", "riseTimeConstant=riseTimeConst", "fallTimeConstant=fallTimeConst");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricPotentialValue;
        attribute riseTime : DurationValue;
        attribute riseTimeConstant : DurationValue;
        attribute fallTimeConstant : DurationValue;
        attribute startTime : DurationValue[0..1];
        attribute offset : ElectricPotentialValue[0..1];
    }

    part def DampedSineCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.ExpSineCurrent";
            parameters = ("amplitude=I", "frequency=f", "dampingCoefficient=damping");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricCurrentValue;
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
        attribute dampingCoefficient : DampingCoefficientValue;
        attribute startTime : DurationValue[0..1];
        attribute offset : ElectricCurrentValue[0..1];
    }

    part def ExponentialPulseCurrentSource :> TwoTerminalElectronicComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Electrical.Analog.Sources.ExponentialsCurrent";
            parameters = ("amplitude=iMax", "riseTimeConstant=riseTimeConst", "fallTimeConstant=fallTimeConst");
            pins = ("terminal1=p", "terminal2=n");
        }
        attribute amplitude : ElectricCurrentValue;
        attribute riseTime : DurationValue;
        attribute riseTimeConstant : DurationValue;
        attribute fallTimeConstant : DurationValue;
        attribute startTime : DurationValue[0..1];
        attribute offset : ElectricCurrentValue[0..1];
    }
}
