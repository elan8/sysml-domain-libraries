package Magnetics {
    private import Elan8::Core::PhysicalComponent;
    private import Elan8::Electronics::Interconnection::ElectricalTerminalPort;
    private import ISQ::*;
    private import MeasurementReferences::DimensionOneValue;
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

    abstract part def FixedGeometryFluxTube :> TwoPortMagneticComponent {
        doc /* Uses the MSL default nonlinear permeability law and material record. */
    }

    part def MagneticCrossing :> PhysicalComponent {
        doc /* Routes two independent magnetic branches across each other. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.Crossing";
            pins = ("positiveA=port_p1", "negativeA=port_n1", "positiveB=port_p2", "negativeB=port_n2");
        }
        port positiveA : MagneticPort;
        port negativeA : MagneticPort;
        port positiveB : MagneticPort;
        port negativeB : MagneticPort;
    }

    part def FluxTubeEddyCurrentLoss :> TwoPortMagneticComponent {
        doc /* Uses geometry and resistivity to calculate loss conductance in the default configuration. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.EddyCurrent";
            parameters = ("resistivity=rho", "currentPathLength=l", "currentPathArea=A");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute resistivity : ResistivityValue[0..1];
        attribute currentPathLength : LengthValue[0..1];
        attribute currentPathArea : AreaValue[0..1];
    }

    part def ElectromagneticConverterWithLeakage :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.ElectroMagneticConverterWithLeakageInductance";
            parameters = (
                "turns=N",
                "leakagePathLength=L",
                "leakageCrossSection=A",
                "leakageRelativePermeability=mu_rel"
            );
            pins = (
                "positiveMagnetic=port_p",
                "negativeMagnetic=port_n",
                "positiveElectrical=p",
                "negativeElectrical=n"
            );
        }
        port positiveElectrical : ElectricalTerminalPort;
        port negativeElectrical : ElectricalTerminalPort;
        attribute turns : Real;
        attribute leakagePathLength : LengthValue[0..1];
        attribute leakageCrossSection : AreaValue[0..1];
        attribute leakageRelativePermeability : DimensionOneValue[0..1];
    }

    part def CoefficientDefinedFluxLeakage :> TwoPortMagneticComponent {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Basic.LeakageWithCoefficient";
            parameters = ("usefulFluxFraction=c_usefulFlux");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n", "usefulReluctanceSignal=R_mUsefulTot");
        }
        port usefulReluctanceSignal : ~ReluctanceSignalPort;
        attribute usefulFluxFraction : DimensionOneValue;
    }

    part def UniformFluxTube :> FixedGeometryFluxTube {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Shapes.FixedShape.GenericFluxTube";
            parameters = ("fluxPathLength=l", "crossSectionalArea=area");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute fluxPathLength : LengthValue[0..1];
        attribute crossSectionalArea : AreaValue[0..1];
    }

    part def RectangularFluxTube :> FixedGeometryFluxTube {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Shapes.FixedShape.Cuboid";
            parameters = ("fluxPathLength=l", "crossSectionWidth=a", "crossSectionHeight=b");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute fluxPathLength : LengthValue[0..1];
        attribute crossSectionWidth : LengthValue[0..1];
        attribute crossSectionHeight : LengthValue[0..1];
    }

    part def AxialHollowCylinderFluxTube :> FixedGeometryFluxTube {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Shapes.FixedShape.HollowCylinderAxialFlux";
            parameters = ("axialLength=l", "innerRadius=r_i", "outerRadius=r_o", "sectorAngle=alpha");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute axialLength : LengthValue[0..1];
        attribute innerRadius : LengthValue[0..1];
        attribute outerRadius : LengthValue[0..1];
        attribute sectorAngle : AngularMeasureValue[0..1];
    }

    part def CircumferentialHollowCylinderFluxTube :> FixedGeometryFluxTube {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Shapes.FixedShape.HollowCylinderCircumferentialFlux";
            parameters = ("axialWidth=l", "innerRadius=r_i", "outerRadius=r_o", "sectorAngle=alpha");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute axialWidth : LengthValue[0..1];
        attribute innerRadius : LengthValue[0..1];
        attribute outerRadius : LengthValue[0..1];
        attribute sectorAngle : AngularMeasureValue[0..1];
    }

    part def RadialHollowCylinderFluxTube :> FixedGeometryFluxTube {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Shapes.FixedShape.HollowCylinderRadialFlux";
            parameters = ("axialWidth=l", "innerRadius=r_i", "outerRadius=r_o", "sectorAngle=alpha");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute axialWidth : LengthValue[0..1];
        attribute innerRadius : LengthValue[0..1];
        attribute outerRadius : LengthValue[0..1];
        attribute sectorAngle : AngularMeasureValue[0..1];
    }

    part def ToroidalFluxTube :> FixedGeometryFluxTube {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Magnetic.FluxTubes.Shapes.FixedShape.Toroid";
            parameters = ("meanRadius=r", "coreDiameter=d", "sectorAngle=alpha");
            pins = ("positiveMagnetic=port_p", "negativeMagnetic=port_n");
        }
        attribute meanRadius : LengthValue[0..1];
        attribute coreDiameter : LengthValue[0..1];
        attribute sectorAngle : AngularMeasureValue[0..1];
    }
}
