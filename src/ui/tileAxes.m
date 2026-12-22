function ax = tileAxes(parent, rows, cols, k, area, gap)
% Axes number k (row by row) of a rows x cols layout inside area = [x y w h].
    if nargin < 5 || isempty(area)
        area = [0.07 0.11 0.90 0.77];
    end
    if nargin < 6
        gap = [0.07 0.12];
    end
    w = (area(3) - (cols - 1) * gap(1)) / cols;
    h = (area(4) - (rows - 1) * gap(2)) / rows;
    r = ceil(k / cols);
    c = k - (r - 1) * cols;
    ax = axes('Parent', parent, 'Position', [area(1) + (c - 1) * (w + gap(1)), ...
              area(2) + (rows - r) * (h + gap(2)), w, h]);
end
