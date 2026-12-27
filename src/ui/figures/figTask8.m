function figTask8(parent, ctx)
    A = ctx.A;
    s = uiStyle();
    n = numel(A.grids);
    names = arrayfun(@(g) sprintf('%dx%d', g.G, g.G), A.grids, 'UniformOutput', false);
    all1 = 100 * arrayfun(@(g) g.sel.refAcc, A.grids);
    chosen = 100 * arrayfun(@(g) g.sel.chosenAcc, A.grids);
    counts = arrayfun(@(g) numel(g.sel.chosen), A.grids);
    headline(parent, sprintf('Task 8: the %dx%d grid is selected', A.G, A.G), ...
             'Smaller regions keep more of the symbol. A few well chosen regions recognize better than all regions together.');
    ax = axes('Parent', parent, 'Position', [0.06 0.14 0.55 0.68]);
    hold(ax, 'on');
    h1 = drawBars(ax, (1:n) - 0.19, all1, 0.34, s.soft);
    h2 = drawBars(ax, (1:n) + 0.19, chosen, 0.34, s.blue);
    h3 = plot(ax, [0.4 n + 0.6], 100 * ctx.opts.requiredAccuracy * [1 1], '--', 'Color', s.muted, 'LineWidth', 1.5);
    hold(ax, 'off');
    for i = 1:n
        label(ax, i - 0.19, all1(i) + 2.5, sprintf('%.1f', all1(i)), 'Color', s.muted, 'FontSize', 12);
        label(ax, i + 0.19, chosen(i) + 2.5, sprintf('%.1f', chosen(i)), 'FontSize', 12, 'FontWeight', 'bold');
    end
    styleAxes(ax, '1NN accuracy on the validation set', 'Region grid', '%');
    set(ax, 'XLim', [0.4 n + 0.6], 'YLim', [0 128], 'YTick', 0:20:100, 'XTick', 1:n, 'XTickLabel', names, 'XGrid', 'off');
    legend(ax, [h1 h2 h3], {'all features of the grid', 'selected features', 'required accuracy'}, 'Location', 'northwest', 'Box', 'off');
    ax = axes('Parent', parent, 'Position', [0.68 0.14 0.30 0.68]);
    total = arrayfun(@(g) g.G ^ 2, A.grids);
    hold(ax, 'on');
    drawBars(ax, 1:n, total, 0.5, s.soft);
    drawBars(ax, 1:n, counts, 0.5, s.blue);
    hold(ax, 'off');
    for i = 1:n
        label(ax, i, total(i) + max(total) * 0.03, sprintf('%d of %d', counts(i), total(i)));
    end
    styleAxes(ax, 'Selected features (blue) of all features', 'Region grid', 'Features');
    set(ax, 'XLim', [0.4 n + 0.6], 'YLim', [0 max(total) * 1.12], 'XTick', 1:n, 'XTickLabel', names, 'XGrid', 'off');
end
