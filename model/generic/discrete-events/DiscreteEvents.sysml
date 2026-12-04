package DiscreteEvents {
    private import ScalarValues::Integer;
    private import ISQ::DurationValue;
    private import SI::s;
    private import Parts::Part;

    part def ResourcePool {
        doc /* Concurrent interchangeable units. Each service occurrence reserves
             * one unit when it starts and releases it on completion. */
        attribute capacity : Integer;
        assert constraint { capacity > 0 }
    }

    part def FifoBuffer {
        doc /* Waiting items in arrival order. In-service items occupy resource
             * units and do not consume buffer space. A full buffer refuses an
             * admission explicitly. */
        attribute capacity : Integer;
        assert constraint { capacity >= 0 }
    }

    action def TimedService {
        doc /* A fixed-duration service with exclusive occupancy of one pool
             * unit and a FIFO wait. Real systems specialize this action and
             * specify their own typed input and output items. */
        ref part resource : ResourcePool;
        ref part additionalResource[0..1] : ResourcePool;
        ref part waiting : FifoBuffer;
        ref action nextService[0..1] : TimedService;
        attribute processingDuration : DurationValue;
        assert constraint { processingDuration > 0 [s] }
    }

    item def ScheduledArrival {
        doc /* One work item enters at an authored scenario time. Its identity
             * is retained through service handoffs. */
        attribute arrivalTime : DurationValue;
        ref action entryService : TimedService;
        assert constraint { arrivalTime >= 0 [s] }
    }

    analysis def DiscreteEventScenario {
        doc /* A time-bounded execution scenario. A completion at the cutoff
             * counts in the result. Completions release all their resources
             * before same-time handoffs and external arrivals. Owned items
             * typed by ScheduledArrival supply the scenario arrivals. */
        subject system : Part = configuration;
        ref part configuration : Part;
        attribute cutoff : DurationValue;
        assert constraint { cutoff >= 0 [s] }
    }

    item def BatchDemand {
        doc /* One campaign's target quantity. Split it into lots up to the
             * batch size, including a partial final lot when needed. The
             * predecessor links specify campaign order. */
        ref item predecessor[0..1] : BatchDemand;
        attribute targetReleasedUnits : Integer;
        attribute maximumUnitsPerLot : Integer;
        assert constraint { targetReleasedUnits > 0 and maximumUnitsPerLot > 0 }
    }

    action def BatchResourceUse {
        doc /* Occupancy of one interchangeable resource unit by a lot. */
        ref part resource : ResourcePool;
    }

    action def FixedBatchResourceUse :> BatchResourceUse {
        attribute duration : DurationValue;
        assert constraint { duration > 0 [s] }
    }

    action def VariableBatchResourceUse :> BatchResourceUse {
        doc /* Occupancy is the lot quantity divided by the number of units
             * processed per rate interval. */
        attribute unitsPerInterval : Integer;
        attribute rateInterval : DurationValue;
        assert constraint { unitsPerInterval > 0 and rateInterval > 0 [s] }
    }

    part def SynchronizedBatchRoute {
        doc /* Screening policy for two preparation paths feeding a shared
             * transfer service. Each lot has two matching inputs, joined by
             * lot identity. Pace both preparation paths to transfer and keep
             * their resources occupied until transfer starts. Reserve the
             * downstream processing unit for the transfer's completion time
             * before starting transfer. That reservation precludes an
             * intermediate waiting queue. After downstream processing, lots
             * queue FIFO for release review. A new campaign starts preparation
             * after the prior campaign clears transfer and changeover ends.
             * Downstream processing and review can continue across campaigns. */
        action firstPreparation : BatchResourceUse;
        action secondPreparation : FixedBatchResourceUse;
        action synchronizedTransfer : VariableBatchResourceUse;
        action downstreamProcessing : FixedBatchResourceUse;
        action releaseReview : FixedBatchResourceUse;
        attribute startupDuration : DurationValue;
        attribute changeoverDuration : DurationValue;
        assert constraint { startupDuration >= 0 [s] and changeoverDuration >= 0 [s] }
    }

    item def PairedBatchDemand :> BatchDemand {
        doc /* The first preparation path can vary by campaign. */
        attribute firstPreparationDuration : DurationValue;
        assert constraint { firstPreparationDuration > 0 [s] }
    }

    item def TransferInterruption {
        doc /* At completion of the indicated lot's transfer, block the
             * transfer resource for outageDuration. The affected lot retains
             * its downstream reservation and is held through cutoff. Add a
             * replacement of equal quantity to the same campaign. */
        ref item campaign : BatchDemand;
        attribute completedLotOrdinal : Integer;
        attribute outageDuration : DurationValue;
        assert constraint { completedLotOrdinal > 0 and outageDuration >= 0 [s] }
    }

    item def BatchCampaignResult {
        ref item campaign : BatchDemand;
        attribute releasedUnits : Integer;
        attribute heldUnits : Integer;
    }

    part def StagedBatchPreparation {
        doc /* An upstream kit passes through three equipment stations in
             * order. A crew unit is assigned to the kit throughout. A staging
             * position is reserved from the first operation until first
             * preparation starts. The second preparation path remains independent. */
        part crew : ResourcePool;
        part staging : ResourcePool;
        action firstOperation : FixedBatchResourceUse;
        action secondOperation : FixedBatchResourceUse;
        action thirdOperation : FixedBatchResourceUse;
    }

    analysis def BatchCapacityScenario :> DiscreteEventScenario {
        doc /* Evaluate a finite campaign chain under the SynchronizedBatchRoute
             * policy. Count only reviewed lots by the inclusive cutoff. Record
             * output and held quantity by campaign, and the margin from final
             * review completion to cutoff. */
        ref part :>> configuration : SynchronizedBatchRoute;
        ref item finalCampaign : PairedBatchDemand;
        ref item transferInterruption[0..1] : TransferInterruption;
        ref part upstreamPreparation[0..1] : StagedBatchPreparation;
        attribute upstreamPreparationLead : DurationValue default = 0 [s];
        doc /* Upstream work for a successor may start this much before its
             * downstream campaign opens, subject to the same prep pools and
             * staging limit. Cooking and transfer still wait for clearance.
             * The first campaign cannot start prep before startup. */
        assert constraint { upstreamPreparationLead >= 0 [s] }
        out item campaignResults[0..*] : BatchCampaignResult;
        out attribute releasedUnits : Integer;
        out attribute heldUnits : Integer;
        out attribute cutoffMargin : DurationValue;
    }
}
