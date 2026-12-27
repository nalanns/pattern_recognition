function placeImage(ax, I, x, y, w, h, range, map)
% Draws the matrix I into the rectangle [x, x+w] x [y, y+h] of ax.
% range = [low high] of the gray scale (default: minimum and maximum of I).
    if nargin < 6 || isempty(h)
        h = w;
    end
    I = double(I);
    if nargin < 7 || isempty(range)
        range = [min(I(:)) max(I(:))];
    end
    if nargin < 8
        map = repmat(linspace(0, 1, 256)', 1, 3);
    end
    k = (I - range(1)) / max(range(2) - range(1), eps);
    k = 1 + round(min(max(k, 0), 1) * (size(map, 1) - 1));
    rgb = reshape(map(k(:), :), [size(I, 1) size(I, 2) 3]);
    dx = w / size(I, 2) / 2;
    dy = h / size(I, 1) / 2;
    image('Parent', ax, 'CData', rgb, 'XData', [x + dx, x + w - dx], 'YData', [y + dy, y + h - dy]);
end
