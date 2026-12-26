# Damped Pendulum: Nonlinear vs Linearised Model

A Python study of when a linearised model can be trusted. It simulates a damped pendulum with its full nonlinear equation and with its linearisation about the hanging position, compares them at three starting angles, and uses the Jacobian's eigenvalues to show why the hanging position is stable and the inverted position is not.

![Nonlinear vs linear response](pendulum_compare.png)

## The physics

A pendulum of length *L* with viscous damping *b* obeys:

```
θ'' = −(g/L)·sin(θ) − b·θ'
```

With the states x₁ = θ and x₂ = ω = θ', it becomes a first-order system:

```
x₁' = x₂
x₂' = −(g/L)·sin(x₁) − b·x₂
```

**Equilibria** (both derivatives zero): θ = 0 (hanging) and θ = π (inverted).

**Linearisation.** The Jacobian of the system is:

```
A(θ) = [ 0              1 ]
       [ −(g/L)·cos(θ)  −b ]
```

Near an equilibrium the linear model is ẋ = A·x. At θ = 0, cos θ = 1, which is the same as the small-angle approximation sin θ ≈ θ. At θ = π, cos θ = −1 and the sign of the spring-like term flips.

Parameters: g = 9.81 m/s², L = 1.0 m, b = 0.5 s⁻¹. 

## Stability from eigenvalues

| Equilibrium | Jacobian A | Eigenvalues | Meaning |
|---|---|---|---|
| Hanging (θ = 0) | [[0, 1], [−9.81, −0.5]] | −0.25 ± 3.12j | Negative real part → **stable**; imaginary part → oscillates at about 3.12 rad/s (period ≈ 2.0 s) |
| Inverted (θ = π) | [[0, 1], [9.81, −0.5]] | +2.89, −3.39 | One positive eigenvalue → **unstable**; a small disturbance grows like e^(2.89t), so the pendulum falls in well under a second |

## Results: how far does the linear model hold?

Both models were simulated for 10 s from rest at 10°, 45° and 90° using `scipy.integrate.solve_ivp` (max step 0.01 s).

![Linearisation error](pendulum_error.png)

| Initial angle | Peak error | Verdict |
|---|---|---|
| 10° | ≈ 0.1° | Linear model is excellent |
| 45° | ≈ 4° (about 10% of the swing) | Usable with care; slow phase drift |
| 90° | ≈ 33° (as large as the swing) | Linear model fails |

Observations:

- At large angles the nonlinear pendulum swings **more slowly** (first return peak at about 2.2 s instead of 2.0 s), because sin θ < θ, so the real restoring force is weaker than the linear model assumes.
- The error **grows over the first few cycles** as the two responses drift out of phase, then **shrinks** as damping brings both back into the small-angle region where the linear model is accurate again.

## Conclusion

Linearisation is reliable below roughly 20–30° and breaks down beyond about 45°. A controller designed on a linear model must therefore be tested on the full nonlinear model, especially for large or aggressive motions. The inverted position is unstable because its Jacobian has a positive eigenvalue, and that is the system to be stabilised with state feedback (LQR) on a cart-pole later in this repository.

## Files

| File | Description |
|---|---|
| `pendulum.py` | Nonlinear and linear models, Jacobian, eigenvalues, simulations and both figures |
| `pendulum_compare.png` | Nonlinear vs linear response at 10°, 45° and 90° |
| `pendulum_error.png` | Linearisation error over time for each angle |
|

## How to run

```bash
pip install numpy scipy matplotlib
python pendulum.py
```

The script prints both Jacobians and their eigenvalues, then saves both figures.

## Tools

Python, NumPy, SciPy (`solve_ivp`), Matplotlib
