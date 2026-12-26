import numpy as np
from scipy.integrate import solve_ivp
import matplotlib.pyplot as plt

g,L,b = 9.81,1.0,0.5
def nonlinear(t, x):
    theta = x[0]
    omega = x[1]
    
    theta_dot = omega
    omega_dot = -(g/L)*np.sin(theta) - b*omega
    return [theta_dot, omega_dot]
#  Find the equilibrium points, theta = 0 and theta = pi
equilibria = [[0,0], #hanging
              [np.pi,0] # inverted
              ]
# Linearize
def jacobian(theta):
    return np.array([[0, 1], 
                    [-(g/L)*np.cos(theta), -b]
                    ])
#Evaluate jacobian at every equilibrim
A0 = jacobian(0) # hanging position
A_inverted = jacobian(np.pi)
def linear(t, x):
    return A0@x #@ matrix multiplication

print(A0)
print(A_inverted)

print(np.linalg.eigvals(A0))
print(np.linalg.eigvals(A_inverted))



# Initial angles
angles = [10, 45, 90]

# ==========================================
# PLOT 1: Nonlinear vs Linear Comparison
# ==========================================

fig, axes = plt.subplots(3, 1, figsize=(8, 9), sharex=True)

for ax, angle in zip(axes, angles):

    # Initial conditions
    x0 = [np.radians(angle), 0]

    # Solve nonlinear model
    sol_nl = solve_ivp(
        nonlinear, (0, 10), x0, max_step=0.01
    )

    # Solve linear model
    sol_lin = solve_ivp(
        linear, (0, 10), x0, max_step=0.01
    )

    # Plot angular displacement in degrees
    ax.plot(
        sol_nl.t,
        np.degrees(sol_nl.y[0]),
        label='Nonlinear'
    )

    ax.plot(
        sol_lin.t,
        np.degrees(sol_lin.y[0]),
        '--',
        label='Linear'
    )

    ax.set_title(f'Initial angle = {angle} degrees')
    ax.set_ylabel('Angle (degrees)')
    ax.legend()
    ax.grid(True)

axes[-1].set_xlabel('Time (seconds)')

fig.suptitle('Nonlinear vs Linear Pendulum Response')
fig.tight_layout()
plt.savefig('pendulum_compare.png', dpi=300)
plt.show()


# ==========================================
# PLOT 2: Linearisation Error
# ==========================================

# Time points
t = np.linspace(0, 10, 1001)

plt.figure(figsize=(8, 4))

for angle in angles:

    # Initial conditions
    x0 = [np.radians(angle), 0]

    # Solve nonlinear model
    nl = solve_ivp(
        nonlinear, (0, 10), x0,
        t_eval=t, max_step=0.01
    )

    # Solve linear model
    lin = solve_ivp(
        linear, (0, 10), x0,
        t_eval=t, max_step=0.01
    )

    # Calculate error in degrees
    error = np.degrees(nl.y[0] - lin.y[0])

    # Plot error
    plt.plot(t, error, label=f'{angle}°')

plt.xlabel('Time (s)')
plt.ylabel('Error (degrees)')
plt.title('Linearisation Error: Nonlinear - Linear')
plt.legend()
plt.grid(True)
plt.tight_layout()

plt.savefig('pendulum_error.png', dpi=300)
plt.show()
