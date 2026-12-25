% msd_init.m
m = 1; k = 4; F0 = 1;
cs = [0.5 4 8];

figure; hold on; grid on
for i = 1:numel(cs)
    c = cs(i);                       % model reads c from the workspace
    out = sim('msd_model');          % run the model
    plot(out.x.Time, out.x.Data, 'LineWidth', 1.5)
end
xlabel('Time (s)'); ylabel('Position x (m)')
title('Mass-spring-damper step response (m = 1 kg, k = 4 N/m)')
legend('c = 0.5 (\zeta = 0.125)', 'c = 4 (\zeta = 1)', 'c = 8 (\zeta = 2)')
saveas(gcf, 'msd_damping.png')