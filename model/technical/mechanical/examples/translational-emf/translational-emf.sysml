package TranslationalEmfExample {
    private import Elan8::Electronics::Actuation::TranslationalElectromechanicalConverter;
    private import Elan8::Electronics::Components::*;
    private import Elan8::Mechanical::Translational::ConstantLinearSpeedSource;
    private import ISQ::ForceValue;
    private import SI::*;

    part def Experiment {
        part supply : VoltageSource {
            attribute :>> sourceVoltage = 10 [V];
        }
        part resistor : Resistor {
            attribute :>> resistance = 2 [ohm];
        }
        part converter : TranslationalElectromechanicalConverter {
            attribute :>> forceConstant = 3 [N/A];
        }
        part motion : ConstantLinearSpeedSource {
            attribute :>> speed = 2 [m/s];
        }
        part reference : Ground;

        connect supply.terminal1 to resistor.terminal1;
        connect resistor.terminal2 to converter.terminal1;
        connect converter.terminal2 to reference.terminal;
        connect supply.terminal2 to reference.terminal;
        connect converter.linearSide to motion.side;

        attribute electricalForce : ForceValue;
        bind electricalForce = converter.fElectrical;
    }
}
