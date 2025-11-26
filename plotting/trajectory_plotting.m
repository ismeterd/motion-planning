%% Differential Drive Robot Trajectory Visualization
% Assumes Simulink outputs: x_out, y_out (timeseries objects)

% Extract data and time
x = out.x.Data;
y = out.y.Data;
t = out.tout;  % assumes both share the same time vector

% Create figure
figure('Color', 'w');
plot(x, y, 'b-', 'LineWidth', 2); hold on;
scatter(x(1), y(1), 60, 'go', 'filled', 'DisplayName', 'Start');
scatter(x(end), y(end), 60, 'ro', 'filled', 'DisplayName', 'Goal');

% Styling
grid on; axis equal;
xlabel('X Position (m)', "Interpreter", "latex");
ylabel('Y Position (m)', "Interpreter", "latex");
title('Differential Drive Robot Trajectory for 10 Second', "FontSize", 14, "Interpreter", "latex");
legend('Trajectory', 'Start', 'Goal', 'Location', 'best', "Interpreter", "latex");
