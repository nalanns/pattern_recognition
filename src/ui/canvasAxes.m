function ax = canvasAxes(parent, area, xl, yl)
% Empty drawing area (y grows downwards) for images, boxes and text.
    ax = axes('Parent', parent, 'Position', area);
    hold(ax, 'on');
    set(ax, 'XLim', xl, 'YLim', yl, 'YDir', 'reverse', 'DataAspectRatio', [1 1 1]);
    axis(ax, 'off');
end
