% tf_basics.m
% Mass-spring-damper: m*x'' + c*x' + k*x = F(t)
% Transfer function: X(s)/F(s) = 1/(m*s^2 + c*s + k)

clear; clc; close all;

m  = 1;          % mass (kg)
k  = 4;          % spring stiffness (N/m)
F0 = 1;          % step force (N)
cs = [0.5 4 8];  % damping coefficients (N*s/m)

wn   = sqrt(k/m);             % natural frequency (rad/s)
zeta = cs/(2*sqrt(k*m));      % damping ratio for each c

fprintf('wn = %.2f rad/s\n\n', wn);

% --- 1. Transfer function and state-space form (c = 0.5)
c = cs(1);
G = tf(1, [m c k]);
disp('Transfer function, c = 0.5:'); disp(G)

A = [0 1; -k/m -c/m];
B = [0; 1/m];
C = [1 0];
D = 0;
sys_ss = ss(A, B, C, D);
disp('State-space, c = 0.5:'); disp(sys_ss)

% --- 2. Convert between forms
[num, den] = ss2tf(A, B, C, D);
G_back = tf(num, den);          % should match G
disp('ss2tf of the state-space model:'); disp(G_back)
sys_back = tf2ss(num, den);     % back to state-space

% --- 3. Poles, zeros and damping (c = 0.5)
disp('Poles (c = 0.5):'); disp(pole(G))
disp('Zeros (c = 0.5):'); disp(zero(G))
damp(G)

% --- 4. Predicted vs simulated for all three damping values
fprintf('\n%-6s %-8s %-14s %-14s %-14s %-14s\n', ...
    'c', 'zeta', 'OS pred (%)', 'OS sim (%)', 'ts pred (s)', 'ts sim (s)');

figure; hold on; grid on
for i = 1:numel(cs)
    c = cs(i);
    z = zeta(i);
    G = tf(1, [m c k]);
    info = stepinfo(F0*G, 'SettlingTimeThreshold', 0.02);

    % predicted values from zeta and wn
    if z < 1
        OS_pred = 100*exp(-pi*z/sqrt(1 - z^2));
        ts_pred = 4/(z*wn);
    elseif z == 1
        OS_pred = 0;
        ts_pred = 5.83/wn;
    else
        OS_pred = 0;
        p_slow  = wn*(z - sqrt(z^2 - 1));   % slowest pole magnitude
        ts_pred = 4/p_slow;
    end

    fprintf('%-6.1f %-8.3f %-14.1f %-14.1f %-14.2f %-14.2f\n', ...
        c, z, OS_pred, info.Overshoot, ts_pred, info.SettlingTime);

    step(F0*G, 0:0.05:30);
end
legend('c = 0.5', 'c = 4', 'c = 8', 'Location', 'southeast');
xlabel('Time (s)'); ylabel('x (m)');
title('Step response, m = 1 kg, k = 4 N/m');
