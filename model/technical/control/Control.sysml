package Control {
    private import ScalarValues::Real;
    private import ISQ::*;

    port def RealSignalPort {
        doc /* Scalar Modelica Real signal. Any physical units are determined by the application. */
        out attribute value : Real;
    }

    port def AngleSignalPort {
        out attribute angle : AngularMeasureValue;
    }

    abstract part def ScalarBlock {
        port outputSignal : RealSignalPort;
        attribute y : Real;
    }

    abstract part def UnaryScalarBlock :> ScalarBlock {
        port inputSignal : ~RealSignalPort;
    }

    abstract part def BinaryScalarBlock :> ScalarBlock {
        port inputA : ~RealSignalPort;
        port inputB : ~RealSignalPort;
    }

    part def ConstantSignal :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Constant";
            parameters = ("level=k");
            pins = ("outputSignal=y");
        }
        attribute level : Real;
    }

    part def StepSignal :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Step";
            parameters = ("stepHeight=height");
            pins = ("outputSignal=y");
        }
        attribute stepHeight : Real[0..1];
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def RampSignal :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Ramp";
            pins = ("outputSignal=y");
        }
        attribute height : Real[0..1];
        attribute duration : DurationValue;
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def SineSignal :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Sine";
            parameters = ("frequency=f");
            pins = ("outputSignal=y");
        }
        attribute amplitude : Real[0..1];
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def CosineSignal :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Cosine";
            parameters = ("frequency=f");
            pins = ("outputSignal=y");
        }
        attribute amplitude : Real[0..1];
        attribute frequency : FrequencyValue;
        attribute phase : AngularMeasureValue[0..1];
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def SawtoothSignal :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.SawTooth";
            pins = ("outputSignal=y");
        }
        attribute amplitude : Real[0..1];
        attribute period : DurationValue;
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def ExponentialPulse :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Exponentials";
            parameters = ("amplitude=outMax", "riseTimeConstant=riseTimeConst", "fallTimeConstant=fallTimeConst");
            pins = ("outputSignal=y");
        }
        attribute amplitude : Real[0..1];
        attribute riseTime : DurationValue;
        attribute riseTimeConstant : DurationValue[0..1];
        attribute fallTimeConstant : DurationValue[0..1];
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def TrapezoidSignal :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Trapezoid";
            parameters = ("riseTime=rising", "highTime=width", "fallTime=falling");
            pins = ("outputSignal=y");
        }
        attribute amplitude : Real[0..1];
        attribute riseTime : DurationValue[0..1];
        attribute highTime : DurationValue[0..1];
        attribute fallTime : DurationValue[0..1];
        attribute period : DurationValue;
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def GainBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Gain";
            parameters = ("gain=k");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute gain : Real;
    }

    part def AbsoluteValueBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Abs";
            pins = ("inputSignal=u", "outputSignal=y");
        }
    }

    part def SignBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Sign";
            pins = ("inputSignal=u", "outputSignal=y");
        }
    }

    part def SquareRootBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Sqrt";
            pins = ("inputSignal=u", "outputSignal=y");
        }
    }

    part def ExponentialBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Exp";
            pins = ("inputSignal=u", "outputSignal=y");
        }
    }

    part def LogarithmBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Log";
            parameters = ("baseValue=base");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute baseValue : Real[0..1];
    }

    part def CommonLogBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Log10";
            pins = ("inputSignal=u", "outputSignal=y");
        }
    }

    part def WeightedSumBlock :> BinaryScalarBlock {
        doc /* Weighted sum of A and B. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Add";
            parameters = ("gainA=k1", "gainB=k2");
            pins = ("inputA=u1", "inputB=u2", "outputSignal=y");
        }
        attribute gainA : Real[0..1];
        attribute gainB : Real[0..1];
    }

    part def DifferenceBlock :> BinaryScalarBlock {
        doc /* Subtracts B from A. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Feedback";
            pins = ("inputA=u1", "inputB=u2", "outputSignal=y");
        }
    }

    part def ProductBlock :> BinaryScalarBlock {
        doc /* Multiplies A by B. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Product";
            pins = ("inputA=u1", "inputB=u2", "outputSignal=y");
        }
    }

    part def DivisionBlock :> BinaryScalarBlock {
        doc /* Divides A by B. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Division";
            pins = ("inputA=u1", "inputB=u2", "outputSignal=y");
        }
    }

    part def MinimumBlock :> BinaryScalarBlock {
        doc /* Returns the smaller input. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Min";
            pins = ("inputA=u1", "inputB=u2", "outputSignal=y");
        }
    }

    part def MaximumBlock :> BinaryScalarBlock {
        doc /* Returns the larger input. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Max";
            pins = ("inputA=u1", "inputB=u2", "outputSignal=y");
        }
    }

    part def FirstOrderBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Continuous.FirstOrder";
            parameters = ("gain=k", "timeConstant=T");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute gain : Real[0..1];
        attribute timeConstant : DurationValue;
    }

    part def ProportionalIntegralController :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Continuous.PI";
            parameters = ("gain=k", "timeConstant=T");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute gain : Real[0..1];
        attribute timeConstant : DurationValue;
    }

    part def ProportionalIntegralDerivativeController :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Continuous.PID";
            parameters = ("gain=k", "integralTime=Ti", "derivativeTime=Td");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute gain : Real[0..1];
        attribute integralTime : DurationValue;
        attribute derivativeTime : DurationValue;
    }

    part def SecondOrderBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Continuous.SecondOrder";
            parameters = ("gain=k", "angularFrequency=w", "dampingRatio=D");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute gain : Real[0..1];
        attribute angularFrequency : AngularVelocityValue;
        attribute dampingRatio : Real;
    }

    part def SineBlock :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Sin";
            pins = ("angle=u", "outputSignal=y");
        }
        port angle : ~AngleSignalPort;
    }

    part def CosineBlock :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Cos";
            pins = ("angle=u", "outputSignal=y");
        }
        port angle : ~AngleSignalPort;
    }

    part def TangentBlock :> ScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Tan";
            pins = ("angle=u", "outputSignal=y");
        }
        port angle : ~AngleSignalPort;
    }

    part def Atan2Block {
        doc /* Computes atan2(A, B) in radians. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Math.Atan2";
            pins = ("inputA=u1", "inputB=u2", "outputSignal=y");
        }
        port inputA : ~RealSignalPort;
        port inputB : ~RealSignalPort;
        port outputSignal : AngleSignalPort;
        attribute y : AngularMeasureValue;
    }

    part def IntegratorBlock :> UnaryScalarBlock {
        doc /* Uses the MSL configuration without a reset or set input. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Continuous.Integrator";
            parameters = ("gain=k");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute gain : Real[0..1];
    }

    part def FilteredDerivativeBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Continuous.Derivative";
            parameters = ("gain=k", "timeConstant=T");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute gain : Real[0..1];
        attribute timeConstant : DurationValue[0..1];
    }

    part def PulseSignal :> ScalarBlock {
        doc /* Pulse width is expressed in percentage points of the period. */
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Sources.Pulse";
            parameters = ("widthPercent=width");
            pins = ("outputSignal=y");
        }
        attribute amplitude : Real[0..1];
        attribute widthPercent : Real[0..1];
        attribute period : DurationValue;
        attribute offset : Real[0..1];
        attribute startTime : DurationValue[0..1];
    }

    part def LimiterBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Nonlinear.Limiter";
            parameters = ("upperLimit=uMax", "lowerLimit=uMin");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute upperLimit : Real;
        attribute lowerLimit : Real[0..1];
    }

    part def DeadZoneBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Nonlinear.DeadZone";
            parameters = ("upperThreshold=uMax", "lowerThreshold=uMin");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute upperThreshold : Real;
        attribute lowerThreshold : Real[0..1];
    }

    part def FixedDelayBlock :> UnaryScalarBlock {
        @Elan8::PhysicalModeling::ModelicaModel {
            className = "Modelica.Blocks.Nonlinear.FixedDelay";
            parameters = ("delay=delayTime");
            pins = ("inputSignal=u", "outputSignal=y");
        }
        attribute delay : DurationValue;
    }
}
