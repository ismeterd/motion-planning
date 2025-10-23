function XY = gridToWorld(rc, Map)
    % rc: [N x 2] [row col]
    r = rc(:,1); c = rc(:,2);
    res = Map.resolution;
    x0 = Map.origin_m(1);
    y0 = Map.origin_m(2);

    X = x0 + (c - 1) .* res;
    Y = y0 + (r - 1) .* res;
    XY = [X Y];
end
