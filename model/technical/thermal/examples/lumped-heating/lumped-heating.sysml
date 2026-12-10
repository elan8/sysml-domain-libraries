package LumpedHeating {
    private import Elan8::Thermal::*;
    private import Elan8::PhysicalModeling::*;
    private import ISQ::*;
    private import SI::*;

    part def Bench {
        part heater : HeatSource;
        part thermalMass : HeatCapacity {
            attribute :>> capacity = 18 [J / K];
            attribute :>> temperature := 298.15 [K];
        }
        part losses : HeatConductor {
            attribute :>> conductance = 0.04210526315789474 [W / K];
        }
        part ambient : FixedTemperature {
            attribute :>> temperature = 298.15 [K];
        }
        connect heater.heat to thermalMass.heat;
        connect thermalMass.heat to losses.sideA;
        connect losses.sideB to ambient.heat;
    }

    analysis def constantPower :> SimulationScenario {
        subject bench : Bench :>> simulatedSystem;
        attribute :>> stopTime = 10 [s];
        attribute :>> outputInterval = 0.5 [s];
        in heaterPower : PowerValue = 80 [W];
        @ExternalVariable about heaterPower { variableName = "Q_flow"; }
        out temperature : ThermodynamicTemperatureValue;
        @ExternalVariable about temperature { variableName = "thermalMass.T"; }
    }
}
