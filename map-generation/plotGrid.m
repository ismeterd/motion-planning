function plotGrid(Map)
%PLOTGRID  Visualize a 2D occupancy grid map.
%
%   plotGrid(Map)
%
%   INPUT
%     Map : Struct containing field .data (2D matrix, 0=free, 1=obstacle).
%
%   The function displays the grid with gridlines and axis ticks.
%
%   Example:
%     Map = generateGrid();
%     plotGrid(Map);

% -------------------------------------------------------------------------
% Validate input
% -------------------------------------------------------------------------
if ~isstruct(Map) || ~isfield(Map, 'data')
    error('plotGrid:InvalidInput', ...
          'Input must be a struct containing field .data.');
end

gridData = Map.data;
if ~ismatrix(gridData)
    error('plotGrid:InvalidData', 'Map.data must be a 2D matrix.');
end

[rows, cols] = size(gridData);

% -------------------------------------------------------------------------
% Color map
% 0 = free (white)
% 1 = obstacle (black)
% -------------------------------------------------------------------------
cmap = [1 1 1; 0 0 0];
colormap(cmap);

% -------------------------------------------------------------------------
% Plot image
% -------------------------------------------------------------------------
imagesc(gridData);
axis image;
set(gca, 'YDir', 'normal', ...
         'XTick', 1:cols, ...
         'YTick', 1:rows, ...
         'GridColor', [0.8 0.8 0.8], ...
         'XGrid', 'off', ...
         'YGrid', 'off');

xlabel('columns of grid', 'Interpreter', 'latex');
ylabel('rows of grid', 'Interpreter', 'latex');
title(sprintf('\\textbf{Occupancy Grid ($%d\\times %d$)}', rows, cols), ...
      'Interpreter', 'latex', 'FontSize', 14);


% Optional overlay of light gridlines (for finer control)
hold on
for r = 0.5:1:rows+0.5
    line([0.5, cols+0.5], [r, r], 'Color', [0.9 0.9 0.9]);
end
for c = 0.5:1:cols+0.5
    line([c, c], [0.5, rows+0.5], 'Color', [0.9 0.9 0.9]);
end
hold off
end
