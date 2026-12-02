package ScalarControlResponse {
    private import Elan8::Control::*;
    private import ScalarValues::Real;
    private import SI::s;

    part def Experiment {
        part command : StepSignal {
            attribute :>> stepHeight = 2.0;
            attribute :>> startTime = 1 [s];
        }
        part gain : GainBlock {
            attribute :>> gain = 3.0;
        }
        part plant : FirstOrderBlock {
            attribute :>> timeConstant = 2 [s];
        }

        connect command.outputSignal to gain.inputSignal;
        connect gain.outputSignal to plant.inputSignal;

        attribute response : Real;
        bind response = plant.y;
    }
}
