% dc_motor_params.m  -- run this before the Simulink model
clear; clc;

R  = 1;      % armature resistance (ohm)
L  = 0.3;    % armature inductance (H)
J  = 0.01;   % rotor inertia (kg m^2)
b  = 0.1;    % viscous friction (N m s)
Kt = 0.01;   % torque constant (N m/A)
Ke = 0.01;   % back-EMF constant (V s/rad)
V  = 12;     % step voltage (V)
K=0.01;      % K=Ke=Kt
% Transfer function check
p_motor = tf(Kt, [L*J, L*b + R*J, R*b + Kt*Ke]);
stepinfo(V*p_motor, 'SettlingTimeThreshold', 0.02)