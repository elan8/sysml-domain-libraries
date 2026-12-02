package Thermal {
    private import Elan8::Core::PhysicalComponent;
    private import ISQ::*;

    port def ThermalPort {
        doc /* Heat flow rate is positive into the owning component. */
        attribute temperature : ThermodynamicTemperatureValue;
        attribute heatFlow : HeatFlowRateValue;
    }

    interface def ThermalLink {
        end sideA : ThermalPort;
        end sideB : ThermalPort;
    }

    port def TemperatureSignalPort {
        out attribute temperature : ThermodynamicTemperatureValue;
    }

    port def TemperatureDifferenceSignalPort {
        out attribute temperatureDifference : TemperatureDifferenceValue;
    }

    port def HeatFlowSignalPort {
        out attribute heatFlow : HeatFlowRateValue;
    }

    port def ThermalConductanceSignalPort {
        out attribute conductance : ThermalConductanceValue;
    }

    port def ThermalResistanceSignalPort {
        out attribute resistance : ThermalResistanceValue;
    }

    abstract part def TwoPortThermalComponent :> PhysicalComponent {
        port sideA : ThermalPort;
        port sideB : ThermalPort;
    }

    part def HeatCapacitor :> PhysicalComponent {
        doc /* Stores thermal energy at a uniform temperature. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.HeatCapacitor";
            parameters = ("heatCapacity=C", "temperature=T");
            pins = ("thermalPort=port");
        }
        port thermalPort : ThermalPort;
        attribute heatCapacity : HeatCapacityValue;
        attribute temperature : ThermodynamicTemperatureValue;
    }

    part def ThermalConductor :> TwoPortThermalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.ThermalConductor";
            parameters = ("conductance=G");
            pins = ("sideA=port_a", "sideB=port_b");
        }
        attribute conductance : ThermalConductanceValue;
    }

    part def ThermalResistor :> TwoPortThermalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.ThermalResistor";
            parameters = ("thermalResistance=R");
            pins = ("sideA=port_a", "sideB=port_b");
        }
        attribute thermalResistance : ThermalResistanceValue;
    }

    part def BodyRadiation :> TwoPortThermalComponent {
        doc /* Radiative exchange driven by the difference in fourth powers of absolute temperature. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.BodyRadiation";
            parameters = ("radiativeExchangeArea=Gr");
            pins = ("sideA=port_a", "sideB=port_b");
        }
        attribute radiativeExchangeArea : AreaValue;
    }

    part def Convection :> PhysicalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.Convection";
            pins = ("conductanceCommand=Gc");
        }
        port solid : ThermalPort;
        port fluid : ThermalPort;
        port conductanceCommand : ~ThermalConductanceSignalPort;
    }

    part def ConvectiveResistor :> PhysicalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Components.ConvectiveResistor";
            pins = ("resistanceCommand=Rc");
        }
        port solid : ThermalPort;
        port fluid : ThermalPort;
        port resistanceCommand : ~ThermalResistanceSignalPort;
    }

    part def FixedTemperature :> PhysicalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sources.FixedTemperature";
            parameters = ("temperature=T");
            pins = ("thermalPort=port");
        }
        port thermalPort : ThermalPort;
        attribute temperature : ThermodynamicTemperatureValue;
    }

    part def FixedHeatFlow :> PhysicalComponent {
        doc /* A positive heat flow setting injects heat into the connected network. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow";
            parameters = ("heatFlow=Q_flow");
            pins = ("thermalPort=port");
        }
        port thermalPort : ThermalPort;
        attribute heatFlow : HeatFlowRateValue;
    }

    part def PrescribedTemperature :> PhysicalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sources.PrescribedTemperature";
            pins = ("thermalPort=port", "command=T");
        }
        port thermalPort : ThermalPort;
        port command : ~TemperatureSignalPort;
    }

    part def PrescribedHeatFlow :> PhysicalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow";
            pins = ("thermalPort=port", "command=Q_flow");
        }
        port thermalPort : ThermalPort;
        port command : ~HeatFlowSignalPort;
    }

    part def TemperatureSensor :> PhysicalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sensors.TemperatureSensor";
            pins = ("thermalPort=port", "signal=T");
        }
        port thermalPort : ThermalPort;
        port signal : TemperatureSignalPort;
        attribute T : ThermodynamicTemperatureValue;
    }

    part def RelativeTemperatureSensor :> TwoPortThermalComponent {
        doc /* Measures the temperature of side A minus that of side B. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sensors.RelTemperatureSensor";
            pins = ("sideA=port_a", "sideB=port_b", "signal=T_rel");
        }
        port signal : TemperatureDifferenceSignalPort;
        attribute T_rel : TemperatureDifferenceValue;
    }

    part def HeatFlowSensor :> TwoPortThermalComponent {
        doc /* Ideal series sensor. A positive reading denotes heat flowing from side A to side B. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Thermal.HeatTransfer.Sensors.HeatFlowSensor";
            pins = ("sideA=port_a", "sideB=port_b", "signal=Q_flow");
        }
        port signal : HeatFlowSignalPort;
        attribute Q_flow : HeatFlowRateValue;
    }
}
