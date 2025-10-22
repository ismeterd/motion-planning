function [path, goal_reached, cost, EXPAND] = a_star(Map, start, goal, heuristic)
% @file:   a_star.m
% @brief:  Global path planning with A* (selectable heuristic)
% @author: ismet
%
%   [path, goal_reached, cost, EXPAND] = a_star(Map, start, goal, heuristic)
%   heuristic: 'manhattan' | 'euclidean' | 'octile'  (case-insensitive)
%
%   OPEN/CLOSED row format: [row, col, g, h, pr, pc]

% -------------------------------------------------------------------------
% Defaults & validation
% -------------------------------------------------------------------------
if nargin < 4 || isempty(heuristic), heuristic = 'octile'; end
heuristic = lower(string(heuristic));
if heuristic == "euclidian"  % accept common misspelling
    heuristic = "euclidean";
end

map = Map.data;
[rows, cols] = size(map);

% Motions (8-connected)
motion = [  -1,  0, 1;          % N
             1,  0, 1;          % S
             0, -1, 1;          % W
             0,  1, 1;          % E
            -1, -1, sqrt(2);    % NW
            -1,  1, sqrt(2);    % NE
             1, -1, sqrt(2);    % SW
             1,  1, sqrt(2)];   % SE
motion_num = size(motion,1);

% Heuristic handle
h = makeHeuristic(heuristic, goal);

% -------------------------------------------------------------------------
% Init
% -------------------------------------------------------------------------
OPEN   = [];
CLOSED = [];
EXPAND = [];
goal_reached = false;
cost = 0;

% Start node: [r c g h pr pc]
node_s = [start, 0, h(start), start];
OPEN = [OPEN; node_s];

% -------------------------------------------------------------------------
% Main loop
% -------------------------------------------------------------------------
while ~isempty(OPEN)
    % pop node with min f = g + h
    f = OPEN(:,3) + OPEN(:,4);
    [~, idx] = min(f);
    cur = OPEN(idx,:);
    OPEN(idx,:) = [];

    % already closed?
    if loc_list(cur, CLOSED, [1,2])
        continue
    end

    % record expanded footprint
    if ~loc_list(cur, EXPAND, [1,2])
        EXPAND = [EXPAND; cur(1:2)];
    end

    % goal?
    if cur(1)==goal(1) && cur(2)==goal(2)
        CLOSED = [cur; CLOSED];
        goal_reached = true;
        cost = cur(3);
        break
    end

    % explore neighbors
    for k = 1:motion_num
        rr = cur(1) + motion(k,1);
        cc = cur(2) + motion(k,2);
    
        % bounds
        if rr < 1 || rr > rows || cc < 1 || cc > cols
            continue
        end
    
        % ---------- C) forbid diagonal corner-cutting ----------
        if motion(k,1) ~= 0 && motion(k,2) ~= 0   % diagonal move
            % The two face-adjacent cells you would "brush past":
            rMid1 = cur(1); cMid1 = cc;       % step horizontally, then vertically
            rMid2 = rr;    cMid2 = cur(2);    % step vertically, then horizontally
    
            % (Bounds are safe here because rr/cc are already in-bounds.)
            % Strict rule: both face-adjacent cells must be free.
            if map(rMid1, cMid1) == 1 || map(rMid2, cMid2) == 1
                continue
            end
    
            % If you prefer a looser rule (at least one must be free), use:
            % if map(rMid1, cMid1) == 1 && map(rMid2, cMid2) == 1
            %     continue
            % end
        end
        % --------------------------------------------------------
    
        % obstacle at target
        if map(rr,cc) == 1
            continue
        end
    
        % already closed
        tmp = [rr, cc, 0, 0, 0, 0];
        if loc_list(tmp, CLOSED, [1,2])
            continue
        end
    
        g_new = cur(3) + motion(k,3);
        h_new = h([rr, cc]);
        cand  = [rr, cc, g_new, h_new, cur(1), cur(2)];
    
        % de-duplicate OPEN: keep best g for same (r,c)
        j = loc_list(cand, OPEN, [1,2]);
        if j ~= 0
            if g_new < OPEN(j,3)
                OPEN(j,:) = cand;
            end
        else
            OPEN = [OPEN; cand];
        end
    end

    % push current to CLOSED
    CLOSED = [cur; CLOSED];
end

% -------------------------------------------------------------------------
% Reconstruct path
% -------------------------------------------------------------------------
path = extract_path(CLOSED, start);
end

% =========================================================================
% Heuristic factory
% =========================================================================
function h = makeHeuristic(kind, goal)
switch string(kind)
    case "manhattan"
        h = @(node) abs(node(1)-goal(1)) + abs(node(2)-goal(2));
    case "euclidean"
        h = @(node) hypot(node(1)-goal(1), node(2)-goal(2));
    case "octile"
        h = @(node) octile(node, goal);
    otherwise
        error('a_star:Heuristic','Unknown heuristic: %s', kind);
end
end

function val = octile(node, goal)
dr = abs(node(1) - goal(1));
dc = abs(node(2) - goal(2));
val = (dr + dc) + (sqrt(2) - 2) * min(dr, dc);
end

% =========================================================================
% Helpers
% =========================================================================
function index = loc_list(node, list, range)
n = size(list,1);
index = 0;
if n==0, return, end
for i = 1:n
    if isequal(node(range), list(i, range))
        index = i;
        return
    end
end
end

function path = extract_path(close, start)
path = [];
if isempty(close), return; end
idx = 1;                    % CLOSED head is goal when found
closeNum = size(close,1);
while true
    path = [path; close(idx,1:2)];
    if isequal(close(idx,1:2), start)
        break
    end
    found = false;
    for i = 1:closeNum
        if isequal(close(i,1:2), close(idx,5:6))
            idx = i; found = true; break
        end
    end
    if ~found
        path = flipud(path);
        return
    end
end
path = flipud(path);
end
