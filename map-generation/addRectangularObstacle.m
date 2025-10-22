function Map = addRectangularObstacle(Map, topLeft, rectSize)
%ADDRECTANGULAROBSTACLE  Add a rectangular obstacle to a grid map.
%
%   Map = addRectangularObstacle(Map, topLeft, rectSize)
%
%   INPUTS
%     Map      : Struct with field .data (2D occupancy grid, 0=free, 1=obstacle).
%     topLeft  : [row, col] index of the top-left cell (positive integers).
%     rectSize : [height, width] in cells (positive integers).
%
%   OUTPUT
%     Map      : Updated struct; .data is modified and an entry is appended to
%                Map.obstacles (fields: type, position, size, value).
%
%   Example:
%     Map = addRectangularObstacle(Map, [5, 10], [3, 4]);
%

% -------------------------------------------------------------------------
% Constants
% -------------------------------------------------------------------------
OBSTACLE_VALUE = 1;

% -------------------------------------------------------------------------
% Validate Map structure
% -------------------------------------------------------------------------
if ~isstruct(Map)
    error('addRectangularObstacle:InvalidMap', 'Map must be a struct.');
end

if ~isfield(Map, 'data') || ~ismatrix(Map.data) || ~isnumeric(Map.data)
    error('addRectangularObstacle:MissingData', ...
          'Map.data must exist and be a 2D numeric matrix.');
end

% -------------------------------------------------------------------------
% Map size consistency
% -------------------------------------------------------------------------
mapSizeVec = size(Map.data);
mapRows    = mapSizeVec(1);
mapCols    = mapSizeVec(2);

if ~isfield(Map, 'size')
    Map.size = [mapRows, mapCols];
elseif ~isequal(Map.size, [mapRows, mapCols])
    error('addRectangularObstacle:SizeMismatch', ...
          'Map.size must match size(Map.data).');
end

% -------------------------------------------------------------------------
% Validate inputs
% -------------------------------------------------------------------------
validateattributes(topLeft,  {'numeric'}, ...
    {'vector', 'numel', 2, 'integer', 'positive'}, ...
    mfilename, 'topLeft', 2);

validateattributes(rectSize, {'numeric'}, ...
    {'vector', 'numel', 2, 'integer', 'positive'}, ...
    mfilename, 'rectSize', 3);

rStart = topLeft(1);
cStart = topLeft(2);
rEnd   = rStart + rectSize(1) - 1;
cEnd   = cStart + rectSize(2) - 1;

% -------------------------------------------------------------------------
% Bounds check
% -------------------------------------------------------------------------
if rStart < 1 || cStart < 1 || rEnd > mapRows || cEnd > mapCols
    error('addRectangularObstacle:OutOfBounds', ...
          'Obstacle [%d:%d, %d:%d] exceeds map bounds [1:%d, 1:%d].', ...
          rStart, rEnd, cStart, cEnd, mapRows, mapCols);
end

% -------------------------------------------------------------------------
% Overlap warning (optional)
% -------------------------------------------------------------------------
existingMask = Map.data(rStart:rEnd, cStart:cEnd) ~= 0;
if any(existingMask(:))
    warning('addRectangularObstacle:Overlap', ...
        'Obstacle overlaps %d occupied cell(s). Overwriting.', nnz(existingMask));
end

% -------------------------------------------------------------------------
% Paint obstacle
% -------------------------------------------------------------------------
Map.data(rStart:rEnd, cStart:cEnd) = OBSTACLE_VALUE;

% -------------------------------------------------------------------------
% Log metadata
% -------------------------------------------------------------------------
entry = struct('type', 'rectangle', ...
               'position', topLeft, ...
               'size', rectSize, ...
               'value', OBSTACLE_VALUE);

if ~isfield(Map, 'obstacles') || isempty(Map.obstacles)
    Map.obstacles = entry;
else
    Map.obstacles(end+1) = entry; 
end

end
