function plotMap(Map)
%plotMap  Visualize an occupancy grid map in world (metric) coordinates.
%
%   plotMap(Map) displays the occupancy grid stored in Map with
%   X and Y axes in meters, using the coordinate transform defined by
%   gridToWorld(). The map origin (Map.origin_m) defines the (0,0) location.
%
%   Input:
%       Map - Struct with at least the following fields:
%             .data        : 2D matrix (0=free, 1=obstacle)
%             .resolution  : meters per cell
%             .origin_m    : [x0, y0] world coordinates of the bottom-left cell
%             .x_size_m    : width of the map (m)
%             .y_size_m    : height of the map (m)
%
%   Notes:
%       - Y-axis increases upward (consistent with world coordinates).
%       - Obstacles (1) are shown in black, free space (0) in white.
%       - The visualization uses metric axes instead of grid indices.
%
%   Example:
%       M = generateEmptyGrid([5,3], 0.05);
%       M.origin_m = [0 0];
%       plotMap(M);
%
%   See also: plotGrid, gridToWorld, worldToGrid

    %-------------------- Validate input --------------------%
    if ~isstruct(Map) || ~isfield(Map, 'data')
        error('plotMap:InvalidInput', ...
              'Input must be a struct containing field .data.');
    end

    if ~isfield(Map, 'resolution')
        error('plotMap:MissingResolution', ...
              'Map must contain field .resolution (meters per cell).');
    end
    if ~isfield(Map, 'origin_m')
        Map.origin_m = [0 0];  % default origin
    end

    %-------------------- Setup data --------------------%
    mapData = Map.data;
    [rows, cols] = size(mapData);
    res = Map.resolution;
    x0  = Map.origin_m(1);
    y0  = Map.origin_m(2);

    % Compute physical extent of the map (meters)
    x_max = x0 + cols * res + Map.resolution/2;
    y_max = y0 + rows * res + Map.resolution/2;

    % Flip vertically so matrix row 1 = top
    % mapDisplay = flipud(mapData);
    mapDisplay = mapData;

    %-------------------- Plot --------------------%
    figure;
    imagesc('XData',[x0, x_max], 'YData',[y0, y_max], 'CData', mapDisplay);
    set(gca,'YDir','normal');  % Y increases upward
    axis image;

    % Colormap: 0=white (free), 1=black (obstacle)
    colormap(flipud(gray(2)));

    %-------------------- Axes formatting --------------------%
    xlabel('$x~[\mathrm{m}]$','Interpreter','latex');
    ylabel('$y~[\mathrm{m}]$','Interpreter','latex');
   title(sprintf('\\textbf{Occupancy Map ($%d \\mathrm{ m} \\times %d \\mathrm{ m}$)}', ...
       Map.x_size_m, Map.y_size_m), ...
      'Interpreter', 'latex', 'FontSize', 14);
    xticks(0:0.5:x_max);
    yticks(0:0.5:y_max);
    grid on;

    % %-------------------- Optional grid overlay --------------------%
    % hold on
    % for x = x0:res:x_max
    %     line([x x],[y0 y_max],'Color',[0.9 0.9 0.9]);
    % end
    % for y = y0:res:y_max
    %     line([x0 x_max],[y y],'Color',[0.9 0.9 0.9]);
    % end

    hold off
end
