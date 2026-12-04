package TimedServiceExample {
    private import DiscreteEvents::*;
    private import SI::s;

    item def Lot;

    action def PackLot :> TimedService {
        in item unsealed : Lot;
        out item sealed : Lot;
        attribute :>> processingDuration = 10 [s];
    }

    part def PackingCell {
        part packers : ResourcePool {
            attribute :>> capacity = 1;
        }
        part queue : FifoBuffer {
            attribute :>> capacity = 1;
        }
        action pack : PackLot {
            ref part :>> resource = packers;
            ref part :>> waiting = queue;
        }
    }

    part cell : PackingCell;

    analysis cutoffScreen : DiscreteEventScenario {
        ref part :>> configuration = cell;
        attribute :>> cutoff = 20 [s];
    }
}
