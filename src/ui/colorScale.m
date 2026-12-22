function colorScale(ax, limits, name)
% Blue color scale for a matrix drawn with imagesc, with its legend on the right.
    s = uiStyle();
    colormap(ax, s.ramp);
    set(ax, 'CLim', limits);
    p = get(ax, 'Position');
    cb = axes('Parent', get(ax, 'Parent'), 'Position', [p(1) + p(3) + 0.012, p(2), 0.014, p(4)]);
    image('Parent', cb, 'CData', reshape(s.ramp, [], 1, 3), 'XData', [0.5 0.5], 'YData', limits);
    set(cb, 'XLim', [0 1], 'YLim', limits, 'XTick', [], 'YAxisLocation', 'right', 'YDir', 'normal', ...
            'Box', 'on', 'FontSize', 9, 'XColor', s.muted, 'YColor', s.muted);
    ylabel(cb, name);
end
