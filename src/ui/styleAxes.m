function styleAxes(ax, titleText, xText, yText)
% Quiet axes: light grid, no box, dark text.
    s = uiStyle();
    set(ax, 'FontSize', s.font, 'Box', 'off', 'TickDir', 'out', 'Color', 'w', ...
            'XColor', s.muted, 'YColor', s.muted, 'GridColor', s.grid, 'GridAlpha', 1, 'Layer', 'bottom');
    grid(ax, 'on');
    title(ax, titleText, 'FontSize', s.font + 1, 'FontWeight', 'bold', 'Color', s.ink, 'Interpreter', 'none');
    if nargin > 2
        xlabel(ax, xText, 'Color', s.ink, 'Interpreter', 'none');
    end
    if nargin > 3
        ylabel(ax, yText, 'Color', s.ink, 'Interpreter', 'none');
    end
end
