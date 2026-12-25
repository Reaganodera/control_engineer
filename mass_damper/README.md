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

## Results

Parameters: m = 1 kg, k = 4 N/m, F0 = 1 N, stop time 40 s, max step size 0.01 s.

| c (N·s/m) | ζ | Type | Behaviour |
|---|---|---|---|
| 0.5 | 0.125 | Underdamped | Peaks at about 0.42 m (≈ 67% overshoot), oscillates with a period of about 3.2 s, settles in about 15 s |
| 4 | 1.0 | Critically damped | Fastest response with no overshoot, settles about 3–4 s after the step |
| 8 | 2.0 | Overdamped | No overshoot, but slower: settles about 9 s after the step |

All three settle at the same final position, **x = F0/k = 0.25 m**.

The simulated results match the theory:

- Predicted overshoot `e^(−πζ/√(1−ζ²))` for ζ = 0.125 is ≈ 67%, the same as the simulation.
- Predicted settling time `4/(ζ·ωn)` = 16 s, consistent with the simulated ≈ 15 s.

**Key takeaway:** more damping is not always better. Critical damping (ζ = 1) gives the fastest settling without overshoot; beyond it, the response slows down again because one pole moves closer to zero.

## Files

| File | Description |
|---|---|
| `msd_model.slx` | Simulink model built from the equation of motion |
| `msd_init.m` | Sets the parameters, runs the model for c = 0.5, 4 and 8, and plots the results |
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
