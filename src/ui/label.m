function label(ax, x, y, str, varargin)
% Centered text in data coordinates.
    s = uiStyle();
    text(x, y, str, 'Parent', ax, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
         'FontSize', 10, 'Color', s.ink, 'Interpreter', 'none', varargin{:});
end
