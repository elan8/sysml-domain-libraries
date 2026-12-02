"""Check the Elan8Tests results against references derived without a simulator: closed-form
circuit solutions, and MSL's Ebers-Moll transistor equations solved with Newton's method.

    python3 check.py <directory with <Model>.csv>
"""
import csv
import math
import sys
from pathlib import Path

OUT = Path(sys.argv[1])
results = []


def load(name):
    with open(OUT / f"{name}.csv") as f:
        return [{k: float(v) for k, v in row.items()} for row in csv.DictReader(f)]


def check(name, worst, limit, what):
    ok = worst <= limit
    results.append(ok)
    print(f"{'PASS' if ok else 'FAIL'}  {name}: {what}: worst error {worst:.3g} (limit {limit:.3g})")


V0, RI, Q0 = 3.0, 15.0, 220e-3 * 3600 * 0.8

# PrimaryCell with 10 kOhm: i = V0/(Ri + R), remaining charge Q0 - i t.
rows = load("CellResistor")
i = V0 / (RI + 10000)
check("CellResistor", max(abs(r["cell.current"] - i) for r in rows), 1e-12, "current [A]")
check("CellResistor", max(abs(r["cell.remainingCharge"] - (Q0 - i * r["time"])) for r in rows), 1e-9, "remaining charge [C]")

# RC charging from 0 V: v = V (1 - exp(-t/RC)).
rows = load("RcCharge")
tau = 1000 * 1e-6
check("RcCharge", max(abs(r["capacitor.v"] - 3.0 * (1 - math.exp(-r["time"] / tau))) for r in rows), 1e-6, "capacitor voltage [V]")

# PrimaryCell delivering 3 mA: terminal voltage V0 - Ri I, remaining charge Q0 - I t.
rows = load("CellCurrentSource")
check("CellCurrentSource", max(abs(r["cell.positive.v"] - (V0 - RI * 3e-3)) for r in rows), 1e-12, "terminal voltage [V]")
check("CellCurrentSource", max(abs(r["cell.remainingCharge"] - (Q0 - 3e-3 * r["time"])) for r in rows), 1e-9, "remaining charge [C]")

# Mass released from 0.1 m at rest on a spring (c = 100 N/m) and damper (d = 4 N s/m), m = 1 kg:
# w0 = 10 rad/s, zeta = 0.2, so s(t) = 0.1 exp(-2 t) (cos(wd t) + 2/wd sin(wd t)), wd = sqrt(96).
rows = load("MassSpringDamper")
wd = math.sqrt(96)
check("MassSpringDamper", max(abs(r["body.s"] - 0.1 * math.exp(-2 * r["time"]) * (math.cos(wd * r["time"]) + 2 / wd * math.sin(wd * r["time"]))) for r in rows), 1e-6, "position [m]")

def linear_motor(volts, resistance, inductance, k, inertia, t):
    """(armature current, shaft speed) at time t of L di/dt = V - R i - k w, J dw/dt = k i, from rest.
    Solved in closed form: x' = A x + b has x(t) = x_ss + exp(A t) (x(0) - x_ss), and for a 2 x 2 matrix
    with distinct real eigenvalues l1, l2, exp(A t) = (e^(l1 t) (A - l2 I) - e^(l2 t) (A - l1 I)) / (l1 - l2)."""
    a, b = [[-resistance / inductance, -k / inductance], [k / inertia, 0.0]], [volts / inductance, 0.0]
    trace, det = a[0][0] + a[1][1], a[0][0] * a[1][1] - a[0][1] * a[1][0]
    root = math.sqrt(trace * trace - 4 * det)
    l1, l2 = (trace + root) / 2, (trace - root) / 2
    steady = [-(a[1][1] * b[0] - a[0][1] * b[1]) / det, -(-a[1][0] * b[0] + a[0][0] * b[1]) / det]
    x0 = [-steady[0], -steady[1]]

    def term(lam, other):
        return [[math.exp(lam * t) * (a[i][j] - (other if i == j else 0)) for j in range(2)] for i in range(2)]

    m1, m2 = term(l1, l2), term(l2, l1)
    return [steady[i] + sum((m1[i][j] - m2[i][j]) / (l1 - l2) * x0[j] for j in range(2)) for i in range(2)]


# Motor (R = 2 ohm, L = 5 mH, k = 0.05 N m/A, rotor 1e-4 kg m2) plus a 2e-4 kg m2 load, from rest on 12 V.
rows = load("DcMotorSpinUp")
check("DcMotorSpinUp", max(abs(r["load.w"] - linear_motor(12, 2, 5e-3, 0.05, 3e-4, r["time"])[1]) for r in rows), 1e-4, "shaft speed [rad/s]")
check("DcMotorSpinUp", max(abs(r["motor.winding.i"] - linear_motor(12, 2, 5e-3, 0.05, 3e-4, r["time"])[0]) for r in rows), 1e-6, "armature current [A]")

# The same motor behind a 10:1 gear and a 30 mm wheel on a 1 kg body. With w_wheel = w_motor / 10 and
# v = 0.03 w_wheel, the body's kinetic energy M v^2 / 2 refers to the motor shaft as an inertia
# M (0.03 / 10)^2, so the motor sees J = 1e-4 + 9e-6 and the body's speed is 0.003 times the motor's.
J = 1e-4 + 1.0 * (0.03 / 10) ** 2
rows = load("DriveWheel")
check("DriveWheel", max(abs(r["body.v"] - 0.003 * linear_motor(12, 2, 5e-3, 0.05, J, r["time"])[1]) for r in rows), 1e-6, "body speed [m/s]")
check("DriveWheel", max(abs(r["motor.winding.i"] - linear_motor(12, 2, 5e-3, 0.05, J, r["time"])[0]) for r in rows), 1e-6, "armature current [A]")

# Inertia J = 0.01 kg m2 released 0.1 rad on a spring c = 1 N m/rad and damper d = 0.04 N m s/rad:
# w0 = sqrt(c/J) = 10 rad/s, zeta = d / (2 sqrt(c J)) = 0.2, so phi(t) = 0.1 exp(-2 t) (cos(wd t) + 2/wd sin(wd t)).
rows = load("TorsionalOscillator")
check("TorsionalOscillator", max(abs(r["rotor.phi"] - 0.1 * math.exp(-2 * r["time"]) * (math.cos(wd * r["time"]) + 2 / wd * math.sin(wd * r["time"]))) for r in rows), 1e-6, "angle [rad]")

# A constant torque tau on an inertia J from rest: w = tau t / J.
rows = load("TorqueSpinUp")
check("TorqueSpinUp", max(abs(r["rotor.w"] - 0.5 * r["time"] / 0.25) for r in rows), 1e-9, "angular velocity [rad/s]")
check("TorqueSpinUp", max(abs(r["speedSensor.w"] - 2 * r["time"]) for r in rows), 1e-9, "measured speed [rad/s]")
check("TorqueSpinUp", max(abs(r["angleSensor.phi"] - r["time"]**2) for r in rows), 1e-7, "measured angle [rad]")
check("TorqueSpinUp", max(abs(r["accelerationSensor.a"] - 2) for r in rows), 1e-9, "measured acceleration [rad/s²]")

# Transistor: MSL NPN static equations (no temperature dependency, substrate grounded).
IS, BF, BR, VAK, VT, G = 1e-16, 200.0, 0.1, 0.02, 0.02585, 1e-15


# PermanentMagnetSynchronousMotor, R = 0.5 ohm, Ld = 1 mH, Lq = 2 mH, flux 0.05 Wb, 4 pole pairs.
# With the rotor held the electrical speed is zero, so each axis is a first-order circuit.
R_S, L_D, L_Q, PSI, P_P, J_TOTAL = 0.5, 1e-3, 2e-3, 0.05, 4, 2e-3
rows = load("PmsmLockedRotor")
id_ = lambda t: 3 / R_S * (1 - math.exp(-R_S * t / L_D))
iq_ = lambda t: 5 / R_S * (1 - math.exp(-R_S * t / L_Q))
check("PmsmLockedRotor", max(abs(r["motor.id"] - id_(r["time"])) for r in rows), 1e-6, "d-axis current [A]")
check("PmsmLockedRotor", max(abs(r["motor.iq"] - iq_(r["time"])) for r in rows), 1e-6, "q-axis current [A]")
check("PmsmLockedRotor", max(abs(r["motor.electricalTorque"] - 1.5 * P_P * (PSI * iq_(r["time"]) + (L_D - L_Q) * id_(r["time"]) * iq_(r["time"]))) for r in rows), 1e-6, "torque [N m]")


def pmsm_free_spin(vd, vq, t_end, step=1e-6, l_d=L_D, l_q=L_Q):
    """Classical fourth-order Runge-Kutta, written here and not taken from a simulator."""
    def f(x):
        i_d, i_q, w = x
        we = P_P * w
        torque = 1.5 * P_P * (PSI * i_q + (l_d - l_q) * i_d * i_q)
        return [(vd - R_S * i_d + we * l_q * i_q) / l_d, (vq - R_S * i_q - we * (l_d * i_d + PSI)) / l_q, torque / J_TOTAL]
    x, t, out = [0.0, 0.0, 0.0], 0.0, {}
    while t < t_end - 1e-12:
        k1 = f(x)
        k2 = f([a + step / 2 * b for a, b in zip(x, k1)])
        k3 = f([a + step / 2 * b for a, b in zip(x, k2)])
        k4 = f([a + step * b for a, b in zip(x, k3)])
        x = [a + step / 6 * (b + 2 * c + 2 * d + e) for a, b, c, d, e in zip(x, k1, k2, k3, k4)]
        t += step
        out[round(t, 6)] = tuple(x)
    return out


# Salient motor from rest on vd = -2 V, vq = 10 V, free on a 1e-3 kg m2 load. The d and q axes couple
# through the speed, so the reference is an independent integration.
rows = load("PmsmFreeSpin")
ref = pmsm_free_spin(-2, 10, 0.1)
sampled = [r for r in rows if round(r["time"], 6) in ref and r["time"] > 0]
assert len(sampled) > 100, "the free-spin check must compare many samples"
check("PmsmFreeSpin", max(abs(r["motor.id"] - ref[round(r["time"], 6)][0]) for r in sampled), 1e-4, "d-axis current [A]")
check("PmsmFreeSpin", max(abs(r["motor.iq"] - ref[round(r["time"], 6)][1]) for r in sampled), 1e-4, "q-axis current [A]")
check("PmsmFreeSpin", max(abs(r["load.w"] - ref[round(r["time"], 6)][2]) for r in sampled), 1e-3, "shaft speed [rad/s]")


# ThreePhaseBldcMotor, R = 0.5 ohm, L = 1 mH, flux 0.01 Wb, 4 pole pairs, 24 V link, rotor held at 0.3 rad
# on duties 0.7 / 0.4 / 0.5. With the rotor held there is no back-EMF, so each phase current is a first-order
# circuit driven by its leg voltage relative to the mean of the three (the isolated neutral takes the mean).
R_B, L_B, PSI_B, VDC_B, THETA = 0.5, 1e-3, 0.01, 24.0, 4 * 0.3
legs = [(0.7 - 0.5) * VDC_B, (0.4 - 0.5) * VDC_B, (0.5 - 0.5) * VDC_B]
mean = sum(legs) / 3
for name, trapezoid in (("BldcLockedSine", False), ("BldcLockedTrapezoid", True)):
    rows = load(name)
    for k, phase in enumerate("ABC"):
        check(name, max(abs(r[f"motor.current{phase}"] - (legs[k] - mean) / R_B * (1 - math.exp(-R_B * r["time"] / L_B))) for r in rows), 1e-6, f"phase {phase} current [A]")

    def shape(angle):
        if trapezoid:
            return max(-1.0, min(1.0, 6 / math.pi * math.asin(math.sin(angle))))
        return math.sin(angle)

    f = [shape(THETA), shape(THETA - 2 * math.pi / 3), shape(THETA + 2 * math.pi / 3)]
    check(name, max(abs(r["motor.electricalTorque"] - PSI_B * 4 * sum(f[k] * (legs[k] - mean) / R_B * (1 - math.exp(-R_B * r["time"] / L_B)) for k in range(3))) for r in rows), 1e-6, "torque [N m]")

# The sinusoidal phase model, driven by the same dq voltages (rotated to duties) as the dq model, must follow
# the dq model's coupled equations: the independent integration above with equal inductances.
rows = load("BldcFreeSpinSine")
ref = pmsm_free_spin(-2, 10, 0.1, l_d=1.5e-3, l_q=1.5e-3)
sampled = [r for r in rows if round(r["time"], 6) in ref and r["time"] > 0]
assert len(sampled) > 100, "the phase-model check must compare many samples"


def park(r):
    theta = r["motor.electricalAngle"]
    angles = (theta, theta - 2 * math.pi / 3, theta + 2 * math.pi / 3)
    currents = (r["motor.currentA"], r["motor.currentB"], r["motor.currentC"])
    return (-2 / 3 * sum(i * math.cos(a) for i, a in zip(currents, angles)), 2 / 3 * sum(i * math.sin(a) for i, a in zip(currents, angles)))


check("BldcFreeSpinSine", max(abs(park(r)[0] - ref[round(r["time"], 6)][0]) for r in sampled), 1e-3, "d-axis current [A]")
check("BldcFreeSpinSine", max(abs(park(r)[1] - ref[round(r["time"], 6)][1]) for r in sampled), 1e-3, "q-axis current [A]")
check("BldcFreeSpinSine", max(abs(r["motor.rotorSpeed"] - ref[round(r["time"], 6)][2]) for r in sampled), 1e-2, "shaft speed [rad/s]")


def driver(vrail=3.0, vdrive=3.0, rb=47000.0, rc=1000.0):
    """KCL at base and collector of a low-side NPN, solved for (vb, vc) by Newton's method."""

    def f(vb, vc):
        vbe, vbc = vb, vb - vc
        ibe = IS * (math.exp(vbe / VT) - 1) + vbe * G
        ibc = IS * (math.exp(vbc / VT) - 1) + vbc * G
        ic = (ibe - ibc) * (1 - vbc * VAK) - ibc / BR
        ib = ibe / BF + ibc / BR
        return ((vdrive - vb) / rb - ib, (vrail - vc) / rc - ic), ic

    vb, vc = 0.7, 0.1
    for _ in range(200):
        (f1, f2), _ = f(vb, vc)
        h = 1e-9
        (a1, a2), _ = f(vb + h, vc)
        (b1, b2), _ = f(vb, vc + h)
        j11, j21, j12, j22 = (a1 - f1) / h, (a2 - f2) / h, (b1 - f1) / h, (b2 - f2) / h
        det = j11 * j22 - j12 * j21
        dvb, dvc = (f1 * j22 - f2 * j12) / det, (j11 * f2 - j21 * f1) / det
        vb, vc = vb - dvb, vc - dvc
        if abs(dvb) + abs(dvc) < 1e-14:
            break
    return vb, vc, f(vb, vc)[1]


vb, vc, ic = driver()
settled = [r for r in load("NpnDriver") if r["time"] >= 1e-4]
check("NpnDriver", max(abs(r["transistor.C.i"] - ic) for r in settled), 1e-9, "collector current [A]")
check("NpnDriver", max(abs(r["transistor.C.v"] - vc) for r in settled), 1e-6, "collector voltage [V]")
# MSL's PNP is the NPN with every junction voltage and terminal current negated, so the
# mirrored circuit carries the same currents with the opposite sign, measured from the rail.
settled = [r for r in load("PnpDriver") if r["time"] >= 1e-4]
check("PnpDriver", max(abs(r["transistor.C.i"] + ic) for r in settled), 1e-9, "collector current [A]")
check("PnpDriver", max(abs(r["transistor.C.v"] - (3.0 - vc)) for r in settled), 1e-6, "collector voltage [V]")

# The mass-spring example (model/generic/physical-modeling/examples/mass-spring): released
# 0.1 m from rest, s(t) = 0.1 cos(sqrt(k/m) t) with k = 10 N/m and m = 1 kg.
rows = load("MassSpring")
omega = math.sqrt(10 / 1)
check("MassSpring", max(abs(r["s"] - 0.1 * math.cos(omega * r["time"])) for r in rows), 1e-6, "position [m]")

# StepperMotor, R = 1.6 ohm, L = 3.4 mH, torque constant 0.3 N m/A, 50 rotor teeth, rotor inertia 5.7e-6 kg m2,
# current regulation with a gain of 500 V/A on a 24 V supply, 1.5 A.
R_T, L_T, KT, NR, J_T, KC, I_T = 1.6, 3.4e-3, 0.3, 50, 5.7e-6, 500.0, 1.5

# With the rotor held at 0.5 electrical rad and the field at 0.8 rad, the regulated phase currents settle to
# I (cos 0.8, sin 0.8) (the bridge adds the voltage drop of the reference, so there is no steady error), and the
# torque is torque constant x I x sin(field angle - rotor angle).
rows = [r for r in load("StepperLockedRotor") if r["time"] >= 2e-3]
check("StepperLockedRotor", max(abs(r["motor.currentA"] - I_T * math.cos(0.8)) for r in rows), 1e-6, "phase A current [A]")
check("StepperLockedRotor", max(abs(r["motor.currentB"] - I_T * math.sin(0.8)) for r in rows), 1e-6, "phase B current [A]")
check("StepperLockedRotor", max(abs(r["motor.electricalTorque"] - KT * I_T * math.sin(0.8 - 0.5)) for r in rows), 1e-6, "holding torque [N m]")


def stepper_reference(psi, load_inertia, supply, t_end, step=2e-6, amplitude=I_T):
    """Classical fourth-order Runge-Kutta of the two phase currents, the rotor angle and speed, written here and not
    taken from a simulator. `psi(t)` is the commanded field angle."""
    j_total = J_T + load_inertia

    def f(t, x):
        i_a, i_b, theta, w = x
        phi = NR * theta
        ref_a, ref_b = amplitude * math.cos(psi(t)), amplitude * math.sin(psi(t))
        v_a = max(-supply, min(supply, R_T * ref_a + KC * (ref_a - i_a)))
        v_b = max(-supply, min(supply, R_T * ref_b + KC * (ref_b - i_b)))
        torque = KT * (-i_a * math.sin(phi) + i_b * math.cos(phi))
        return [(v_a - R_T * i_a + KT * w * math.sin(phi)) / L_T, (v_b - R_T * i_b - KT * w * math.cos(phi)) / L_T, w, torque / j_total]

    x, t, out = [0.0, 0.0, 0.0, 0.0], 0.0, {}
    while t < t_end - 1e-12:
        k1 = f(t, x)
        k2 = f(t + step / 2, [a + step / 2 * b for a, b in zip(x, k1)])
        k3 = f(t + step / 2, [a + step / 2 * b for a, b in zip(x, k2)])
        k4 = f(t + step, [a + step * b for a, b in zip(x, k3)])
        x = [a + step / 6 * (b + 2 * c + 2 * d + e) for a, b, c, d, e in zip(x, k1, k2, k3, k4)]
        t += step
        out[round(t, 6)] = list(x)
    return out


# A small step of the field: torque = k (psi - p theta) with k = torque constant x I, so the rotor rings about its
# new rest angle psi / p at sqrt(KT I p / J) rad/s, and the finite gain of the current regulation damps it with the
# viscous coefficient KT^2 / (R + KC). The first peak is at pi / (damped frequency), the amplitude twice the step.
rows = load("StepperOscillation")
j_all = J_T + 4.3e-6
w0 = math.sqrt(KT * I_T * NR / j_all)
zeta = (KT ** 2 / (R_T + KC)) / (2 * math.sqrt(KT * I_T * NR * j_all))
wd = w0 * math.sqrt(1 - zeta ** 2)
rest = 0.02 / NR
peak = max(rows, key=lambda r: r["load.phi"])
check("StepperOscillation", abs(peak["time"] - math.pi / wd) / (math.pi / wd), 5e-3, "time of the first peak, relative")
check("StepperOscillation", abs(peak["load.phi"] - rest * (1 + math.exp(-zeta * math.pi / math.sqrt(1 - zeta ** 2)))) / rest, 5e-3, "first peak over the rest angle, relative")
ref = stepper_reference(lambda t: 0.02, 4.3e-6, 24, 0.03)
sampled = [r for r in rows if round(r["time"], 6) in ref and r["time"] > 0]
assert len(sampled) > 1000, "the oscillation check must compare many samples"
check("StepperOscillation", max(abs(r["load.phi"] - ref[round(r["time"], 6)][2]) for r in sampled), 2e-7, "rotor angle against the integrated model [rad]")

# Turned at a constant speed w with the field a quarter cycle ahead and no saturation, the regulated currents are
# a phasor S e^(j p theta) with S (R + KC + j p w L) = j ((R + KC) I - KT w) (the bridge adds R x reference and KC x the
# error), so the torque is KT ((R + KC) I - KT w) (R + KC) / ((R + KC)^2 + (p w L)^2).
for name, w in (("StepperTorqueSlow", 20), ("StepperTorqueFast", 60)):
    rows = [r for r in load(name) if r["time"] >= 1e-3]
    drop = ((R_T + KC) * I_T - KT * w) * (R_T + KC) / ((R_T + KC) ** 2 + (NR * w * L_T) ** 2)
    check(name, max(abs(r["motor.electricalTorque"] - KT * drop) for r in rows), 2e-4, "torque [N m]")
    check(name, max(abs(r["motor.rotorSpeed"] - w) for r in rows), 1e-9, "speed [rad/s]")

# The field turning at 300 electrical rad/s from rest on a 24 V supply: the integrated model includes the voltage
# limit, and the rotor pulls in with a lag and overshoot before it runs in step.
rows = load("StepperOpenLoopRun")
ref = stepper_reference(lambda t: 300 * t, 4.3e-6, 24, 0.05)
sampled = [r for r in rows if round(r["time"], 6) in ref and r["time"] > 0]
assert len(sampled) > 1000, "the open-loop run must compare many samples"
check("StepperOpenLoopRun", max(abs(r["load.phi"] - ref[round(r["time"], 6)][2]) for r in sampled), 2e-6, "rotor angle against the integrated model [rad]")
check("StepperOpenLoopRun", max(abs(r["motor.currentA"] - ref[round(r["time"], 6)][0]) for r in sampled), 5e-3, "phase A current against the integrated model [A]")

# At 100 rad/s the back-EMF (30 V) and the inductive drop (p w L I = 25 V) exceed the 24 V supply, so the current
# cannot follow: the torque is a fraction of what the regulation would give. The reference integrates the two phase
# currents alone with the rotor angle forced to w t and the field a quarter cycle ahead, saturating at the supply.
def stepper_forced(w, supply, t_end, step=2e-6):
    def f(t, x):
        i_a, i_b = x
        phi = NR * w * t
        ref_a, ref_b = I_T * math.cos(phi + math.pi / 2), I_T * math.sin(phi + math.pi / 2)
        v_a = max(-supply, min(supply, R_T * ref_a + KC * (ref_a - i_a)))
        v_b = max(-supply, min(supply, R_T * ref_b + KC * (ref_b - i_b)))
        return [(v_a - R_T * i_a + KT * w * math.sin(phi)) / L_T, (v_b - R_T * i_b - KT * w * math.cos(phi)) / L_T]

    x, t, torques = [0.0, 0.0], 0.0, []
    while t < t_end - 1e-12:
        k1 = f(t, x)
        k2 = f(t + step / 2, [a + step / 2 * b for a, b in zip(x, k1)])
        k3 = f(t + step / 2, [a + step / 2 * b for a, b in zip(x, k2)])
        k4 = f(t + step, [a + step * b for a, b in zip(x, k3)])
        x = [a + step / 6 * (b + 2 * c + 2 * d) + step / 6 * e for a, b, c, d, e in zip(x, k1, k2, k3, k4)]
        t += step
        phi = NR * w * t
        torques.append((t, KT * (-x[0] * math.sin(phi) + x[1] * math.cos(phi))))
    return torques


rows = [r for r in load("StepperSaturated") if r["time"] >= 2e-3]
saturated = sum(r["motor.electricalTorque"] for r in rows) / len(rows)
ref = [torque for t, torque in stepper_forced(100, 24, 5e-3) if t >= 2e-3]
unsaturated = KT * ((R_T + KC) * I_T - KT * 100) * (R_T + KC) / ((R_T + KC) ** 2 + (NR * 100 * L_T) ** 2)
check("StepperSaturated", abs(saturated - sum(ref) / len(ref)), 1e-3, "mean torque against the integrated model [N m]")
check("StepperSaturated", 0.0 if saturated < 0.5 * unsaturated else 1.0, 0.5, "torque is less than half the unsaturated one (0 = yes)")
check("StepperSaturated", 0.0 if all(abs(r["motor.voltageA"]) <= 24 + 1e-9 and abs(r["motor.voltageB"]) <= 24 + 1e-9 for r in rows) else 1.0, 0.5, "bridge voltages stay within the supply (0 = yes)")

rows = load("ThermalStepResponse")
check("ThermalStepResponse", max(
    abs(row["thermometer.T"] - (293.15 + 10 * (1 - math.exp(-row["time"] / 5))))
    for row in rows
), 1e-5, "temperature after heat input [K]")

rows = load("ScalarStepResponse")
check("ScalarStepResponse", max(
    abs(row["plant.y"] - 6 * (1 - math.exp(-max(0, row["time"] - 1) / 2)))
    for row in rows
), 1e-5, "first-order step response")

rows = load("MagneticCircuit")
check("MagneticCircuit", max(abs(row["meter.Phi"] - 12 / 1200) for row in rows),
      1e-9, "flux through the reluctance [Wb]")

rows = load("AnalogSineResponse")
check("AnalogSineResponse", max(
    abs(row["meter.v"] - 4 * math.sin(4 * math.pi * row["time"]))
    for row in rows
), 1e-7, "measured sinusoidal voltage [V]")

rows = load("LimitedIntegratorResponse")
check("LimitedIntegratorResponse", max(abs(row["integrator.y"] - min(row["time"], 0.75)) for row in rows),
      1e-6, "integration up to the output limit")

rows = load("VoltageControlledSwitchResponse")
for label, samples, switch_resistance in (
    ("open", [row for row in rows if row["time"] < 0.49], 1 / 0.01),
    ("closed", [row for row in rows if row["time"] > 0.51], 0.1),
):
    check("VoltageControlledSwitchResponse", max(abs(row["load.i"] - 10 / (10 + switch_resistance)) for row in samples),
          1e-8, f"{label} switch current [A]")

rows = load("TranslationalEmfResponse")
current = (10 - 3 * 2) / 2
check("TranslationalEmfResponse", max(abs(row["converter.i"] - current) for row in rows),
      1e-8, "current under back EMF [A]")
check("TranslationalEmfResponse", max(abs(row["converter.fElectrical"] - 3 * current) for row in rows),
      1e-8, "electrical force [N]")

# With the default material, mu_r = 1 + B/(1 + 2*B) for positive B.
# B = a*mu_r, where a is vacuum permeability times the applied field.
rows = load("RectangularFluxTubeResponse")
a = (4 * math.pi * 1e-7) * 5000 / 0.02
b = 1 - 3 * a
density = (-b + math.sqrt(b * b + 8 * a)) / 4
check("RectangularFluxTubeResponse", max(abs(row["meter.Phi"] - density * 0.01 * 0.03) for row in rows),
      1e-8, "flux through the default material [Wb]")

print(f"{sum(results)}/{len(results)} checks pass")
sys.exit(0 if all(results) else 1)
