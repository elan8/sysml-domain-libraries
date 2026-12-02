package ThermalResponse {
    private import Elan8::Thermal::*;
    private import ISQ::ThermodynamicTemperatureValue;
    private import SI::*;

    part def Experiment {
        part heater : FixedHeatFlow {
            attribute :>> heatFlow = 20 ['J/s'];
        }
        part body : HeatCapacitor {
            attribute :>> heatCapacity = 10 ['J/K'];
            attribute :>> temperature := 293.15 [K];
        }
        part link : ThermalConductor {
            attribute :>> conductance = 2 ['W/K'];
        }
        part ambient : FixedTemperature {
            attribute :>> temperature = 293.15 [K];
        }
        part thermometer : TemperatureSensor;

        connect heater.thermalPort to body.thermalPort;
        connect body.thermalPort to link.sideA;
        connect link.sideB to ambient.thermalPort;
        connect body.thermalPort to thermometer.thermalPort;

        attribute measuredTemperature : ThermodynamicTemperatureValue;
        bind measuredTemperature = thermometer.T;
    }
}
