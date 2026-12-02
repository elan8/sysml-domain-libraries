package Magnetics {
    private import Elan8::Core::PhysicalComponent;
    private import Elan8::Electronics::Interconnection::ElectricalTerminalPort;
    private import ISQ::*;
    private import ScalarValues::Real;

    port def MagneticPort {
        doc /* Magnetic flux is positive into the owning component. */
        attribute magneticPotential : MagnetomotiveForceValue;
        attribute magneticFlux : MagneticFluxValue;
    }

    interface def MagneticLink {
        end sideA : MagneticPort;
        end sideB : MagneticPort;
    }

    port def MagneticFluxSignalPort {
        out attribute magneticFlux : MagneticFluxValue;
    }

    port def MagneticPotentialSignalPort {
        out attribute magneticPotentialDifference : MagnetomotiveForceValue;
    }

    port def PermeanceSignalPort {
        out attribute permeance : PermeanceValue;
    }

    port def ReluctanceSignalPort {
        out attribute reluctance : ReluctanceValue;
    }

    abstract part def TwoPortMagneticComponent :> PhysicalComponent {
        port positiveMagnetic : MagneticPort;
        port negativeMagnetic : MagneticPort;
    }

    part def ConstantReluctance :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.ConstantReluctance";
            parameters = ("reluctance=R_m");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute reluctance : ReluctanceValue[0..1];
    }

    part def ConstantPermeance :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.ConstantPermeance";
            parameters = ("permeance=G_m");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute permeance : PermeanceValue[0..1];
    }

    part def VariableReluctance :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.VariableReluctance";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n", "command=R_m");
        }
        port command : ~ReluctanceSignalPort;
    }

    part def VariablePermeance :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.VariablePermeance";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n", "command=G_m");
        }
        port command : ~PermeanceSignalPort;
    }

    part def MagneticGround :> PhysicalComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.Ground";
            pins = ("magneticPort=port");
        }
        port magneticPort : MagneticPort;
    }

    part def MagneticOpenCircuit :> TwoPortMagneticComponent {
        doc /* Sets flux to zero between the two magnetic ports. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.Idle";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
    }

    part def MagneticShortCircuit :> TwoPortMagneticComponent {
        doc /* Constrains the two magnetic ports to equal potential. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.Short";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
    }

    part def ElectromagneticConverter :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.ElectroMagneticConverter";
            parameters = ("turns=N");
            pins = (
                "positiveMagnetic=port_p",
                "negativeMagnetic=port_n",
                "positiveElectrical=p",
                "negativeElectrical=n"
            );
        }
        port positiveElectrical : ElectricalTerminalPort;
        port negativeElectrical : ElectricalTerminalPort;
        attribute turns : Real[0..1];
    }

    part def ConstantMagneticFluxSource :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Sources.ConstantMagneticFlux";
            parameters = ("magneticFlux=Phi");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute magneticFlux : MagneticFluxValue[0..1];
    }

    part def ConstantMagneticPotentialSource :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Sources.ConstantMagneticPotentialDifference";
            parameters = ("potentialDifference=V_m");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute potentialDifference : MagnetomotiveForceValue;
    }

    part def PrescribedMagneticFlux :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Sources.SignalMagneticFlux";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n", "command=Phi");
        }
        port command : ~MagneticFluxSignalPort;
    }

    part def PrescribedMagneticPotential :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Sources.SignalMagneticPotentialDifference";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n", "command=V_m");
        }
        port command : ~MagneticPotentialSignalPort;
    }

    part def MagneticFluxSensor :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Sensors.MagneticFluxSensor";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n", "signal=Phi");
        }
        port signal : MagneticFluxSignalPort;
        attribute Phi : MagneticFluxValue;
    }

    part def MagneticPotentialSensor :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Sensors.MagneticPotentialDifferenceSensor";
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n", "signal=V_m");
        }
        port signal : MagneticPotentialSignalPort;
        attribute V_m : MagnetomotiveForceValue;
    }
}
