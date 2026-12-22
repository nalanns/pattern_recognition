function h = drawBars(ax, x, values, width, color, base)
% Bars of the same width at the positions x, drawn as one patch. Used instead of
% bar(), whose width depends on how many bars one call draws.
    if nargin < 6
        base = 0;
    end
    x = x(:)';
    v = double(values(:)');
    b = base * ones(size(v));
    h = patch('XData', [x - width / 2; x - width / 2; x + width / 2; x + width / 2], 'YData', [b; v; v; b], ...
              'FaceColor', color, 'EdgeColor', 'none', 'Parent', ax);
end
