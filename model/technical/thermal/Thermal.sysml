package Thermal {
    private import ISQ::*;

    port def HeatPort {
        doc /* Heat exchange at a common temperature. Positive heat flow enters the component. */
        attribute temperature : ThermodynamicTemperatureValue;
        attribute heatFlow : PowerValue;
    }

    port def HeatFlowSignalPort {
        out attribute heatFlow : PowerValue;
    }

    part def HeatSource {
        doc /* Prescribed heat flow in watts. Positive input adds heat to the connected system. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow";
            pins = ("heat=port", "command=Q_flow");
        }
        port heat : HeatPort;
        port command : ~HeatFlowSignalPort;
    }

    part def HeatCapacity {
        doc /* Lumped thermal mass. Set the initial temperature with :=. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.HeatCapacitor";
            parameters = ("capacity=C", "temperature=T");
            pins = ("heat=port");
        }
        attribute capacity : HeatCapacityValue;
        attribute temperature : ThermodynamicTemperatureValue;
        port heat : HeatPort;
    }

    part def HeatConductor {
        doc /* Transfers heat in proportion to the temperature difference without storing it. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.ThermalConductor";
            parameters = ("conductance=G");
            pins = ("sideA=port_a", "sideB=port_b");
        }
        attribute conductance : ThermalConductanceValue;
        port sideA : HeatPort;
        port sideB : HeatPort;
    }

    part def FixedTemperature {
        doc /* An ideal boundary held at the specified temperature. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sources.FixedTemperature";
            parameters = ("temperature=T");
            pins = ("heat=port");
        }
        attribute temperature : ThermodynamicTemperatureValue;
        port heat : HeatPort;
    }
}
