function headline(parent, text1, text2)
% Title line of a figure and a smaller line below it.
    s = uiStyle();
    ax = axes('Parent', parent, 'Position', [0 0.92 1 0.08]);
    axis(ax, 'off');
    set(ax, 'XLim', [0 1], 'YLim', [0 1]);
    text(0.03, 0.62, text1, 'Parent', ax, 'FontSize', 15, 'FontWeight', 'bold', 'Color', s.ink, 'Interpreter', 'none');
    if nargin > 2
        text(0.03, 0.08, text2, 'Parent', ax, 'FontSize', 11, 'Color', s.muted, 'Interpreter', 'none');
    end
end
