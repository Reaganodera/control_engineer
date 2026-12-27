# Mass-Spring-Damper Simulation in Simulink

A Simulink model of a mass-spring-damper system, built directly from its equation of motion and driven from a MATLAB script. It compares how the damping coefficient changes the step response.

![Step response for three damping values](msd_damping.png)

## The physics

A mass *m* is attached to a spring of stiffness *k* and a damper with coefficient *c*, and is pushed by a force *F*. Newton's second law gives:

```
m·ẍ + c·ẋ + k·x = F
```

Solving for the highest derivative gives the form the Simulink model is built from:

```
ẍ = (F − c·ẋ − k·x) / m
```

The damping ratio decides the shape of the response:

```
ζ = c / (2·√(k·m))
```

## How the Simulink model works

| Block | Role |
|---|---|
| Step `F(t)` | Applied force: 0 N before t = 1 s, then `F0` |
| Sum (`+ − −`) | Net force = applied force − damper force (c·ẋ) − spring force (k·x) |
| Gain `1/m` | Converts net force into acceleration ẍ |
| Integrator 1 | Acceleration → velocity ẋ (initial condition: 0 m/s) |
| Integrator 2 | Velocity → position x (initial condition: 0 m) |
| Gain `c` | Feeds velocity back as the damper force |
| Gain `k` | Feeds position back as the spring force |
| Scope / To Workspace `x` | Displays position and logs it for plotting |

The two feedback paths are what make the system settle. All parameters are workspace variables set in the script, not numbers typed into blocks.

## Transfer function and state-space form

Taking Laplace transforms with zero initial conditions gives the transfer function from force to position:

```
X(s) / F(s) = 1 / (m·s² + c·s + k)
```

For c = 0.5, m = 1 and k = 4:

```
G(s) = 1 / (s² + 0.5·s + 4)
```

The poles are −0.25 ± 1.98j. The real part is −ζ·ωn = −0.25, and the imaginary part is the damped frequency ωd = ωn·√(1−ζ²) ≈ 1.98 rad/s. Both poles are in the left half-plane, so the system is stable. `damp` confirms ζ = 0.125 and ωn = 2 rad/s.

With x₁ = x and x₂ = ẋ, the state-space form is:

```
A = [0 1; −k/m −c/m] = [0 1; −4 −0.5]
B = [0; 1/m]         = [0; 1]
C = [1 0],   D = 0
```

Converting back with `ss2tf` returns the original transfer function, so the two forms agree.

## Results

Parameters: m = 1 kg, k = 4 N/m, F0 = 1 N, stop time 40 s, max step size 0.01 s.

| c (N·s/m) | ζ | Type | Behaviour |
|---|---|---|---|
| 0.5 | 0.125 | Underdamped | Peaks at about 0.42 m (≈ 67% overshoot), oscillates with a period of about 3.2 s, settles in about 14.7 s |
| 4 | 1.0 | Critically damped | Fastest response with no overshoot, settles in about 2.9 s |
| 8 | 2.0 | Overdamped | No overshoot, but slower: settles in about 7.4 s |

All three settle at the same final position, **x = F0/k = 0.25 m**.

The table below compares predicted and simulated values. The settling time uses the 2% band.

| c | ζ | Overshoot predicted | Overshoot simulated | Settling predicted | Settling simulated |
|---|---|---|---|---|---|
| 0.5 | 0.125 | 67.3% | 67.3% | 16.0 s | 14.7 s |
| 4 | 1.0 | 0% | 0% | 2.9 s | 2.9 s |
| 8 | 2.0 | 0% | 0% | 7.5 s | 7.4 s |

Overshoot is predicted from `e^(−πζ/√(1−ζ²))`, which is exact for ζ < 1. For ζ < 1, settling time uses `4/(ζ·ωn)`, which is an estimate and runs about 9% high for c = 0.5. For ζ = 1 it uses 5.83/ωn, and for ζ = 2 it uses 4 divided by the slow pole's magnitude.

**Key takeaway:** more damping is not always better. Critical damping (ζ = 1) gives the fastest settling without overshoot; beyond it, the response slows down again because one pole moves closer to zero.

## Files

| File | Description |
|---|---|
| `msd_model.slx` | Simulink model built from the equation of motion |
| `msd_init.m` | Sets the parameters, runs the model for c = 0.5, 4 and 8, and plots the results |
| `tf_basics.m` | Transfer function, state-space conversion, poles and damping, and the predicted vs simulated table |
| `msd_damping.png` | Step responses for all three damping values |

## How to run

1. Put `msd_model.slx` and `msd_init.m` in the same folder.
2. Open MATLAB in that folder and run:

```matlab
msd_init
```

The script runs all three simulations and saves `msd_damping.png`.

## Tools

MATLAB, Simulink
