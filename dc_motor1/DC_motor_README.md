# DC Motor Speed Model (Armature-Controlled)

Model of a permanent-magnet DC motor driven by an armature voltage, with the output taken as rotor speed ω. The model is derived by hand, written as a transfer function and a state-space model in MATLAB, and built as a block diagram in Simulink. The step response is checked against the design requirements.

## Physical setup

The motor has an armature circuit with resistance R and inductance L, driven by voltage V. The rotor has inertia J and viscous friction b. Current i produces torque K·i. Rotation produces back-EMF K·ω. In SI units the torque constant and back-EMF constant are numerically equal, so one constant K is used for both.

## Governing equations

Mechanical (Newton's second law for rotation):

J·dω/dt + b·ω = K·i

Electrical (Kirchhoff's voltage law around the armature):

L·di/dt + R·i = V − K·ω

## Transfer function

Taking Laplace transforms with zero initial conditions and eliminating i:

ω(s) / V(s) = K / [(Js + b)(Ls + R) + K²]

Expanded denominator:

LJ·s² + (Lb + RJ)·s + (Rb + K²)

## State-space model

States: x₁ = ω, x₂ = i. Input: u = V. Output: y = ω.

```
A = [ -b/J    K/J ]      B = [ 0  ]      C = [ 1  0 ]      D = 0
    [ -K/L   -R/L ]          [ 1/L ]
```

## Parameters

| Symbol | Meaning | Value | Unit |
|---|---|---|---|
| R | Armature resistance | 1 | Ω |
| L | Armature inductance | 0.3 | H |
| J | Rotor inertia | 0.01 | kg·m² |
| b | Viscous friction | 0.1 | N·m·s |
| K | Torque and back-EMF constant (K = Kₜ = Kₑ) | 0.01 | N·m/A = V·s/rad |
| V | Applied voltage (step) | 12 | V |

## Predicted behaviour

- **Steady-state speed:** ω_ss = K·V / (Rb + K²) = 0.12 / 0.1001 ≈ **1.199 rad/s**
- **Poles** (roots of the denominator): **−3.33** and **−10.0**
- The slow pole is electrical (≈ −R/L). The fast pole is mechanical (≈ −b/J).
- Both poles are real, so the response is overdamped and has no overshoot.

## Design requirements

| Requirement | Target | Result | Status |
|---|---|---|---|
| Settling time (2% band) | < 2 s | 1.29 s | Pass |
| Overshoot | < 5% | 0% | Pass |
| Steady-state error (vs 1.2 rad/s target) | < 1% | ≈ 0.1% | Pass |

The steady-state error is measured against a 1.2 rad/s target. The model has no feedback loop, so the output settles to its open-loop value.

## Predicted vs simulated

| Quantity | Predicted | Simulated (`stepinfo`) |
|---|---|---|
| Final speed | 1.199 rad/s | 1.198 rad/s (last sample) |
| Settling time | ≈ 1.3 s | 1.29 s |
| Overshoot | 0% | 0% |
| Rise time | — | 0.72 s |

## Simulink model

Blocks, from left to right:

1. **Step** (voltage): 0 V before t = 0, 12 V after. Connected directly to the + input of the electrical sum.
2. **Electrical sum:** V − R·i − K·ω.
3. **1/L gain** and **integrator 1/s:** gives di/dt, then i.
4. **K gain** (on i): torque = K·i.
5. **Mechanical sum:** K·i − b·ω.
6. **1/J gain** and **integrator 1/s:** gives dω/dt, then ω.
7. **Feedback gains:** K acts on ω for the back-EMF, and b acts on ω for friction.
8. **Scope:** plots the speed ω (rad/s). A second scope on i shows the armature current, which settles near 12 A.

Simulation: stop time 5 s, default solver. The gain blocks refer to workspace variables (`R`, `L`, `J`, `b`, `K`), so run the parameter script before the model.



## Assumptions and limitations

- The motor is ideal: no Coulomb friction, no load torque, no saturation, no brush losses.
- K is the same constant for torque and back-EMF, which holds in SI units.
- The model is open-loop. The speed is not regulated, so the 1% steady-state requirement holds only for a 1.2 rad/s target. For any other target, a feedback loop (such as PI on speed error) is needed.
- Settling time uses the 2% band.

## Files

- `dc_motor.slx`: Simulink model
- `dc_motor_params.m`: parameter script, run before the model
- `DC_motor_README.md`: this file
