function plotSelection(ax, sel)
    d = numel(sel.topCurve);
    plot(ax, 1:d, sel.topCurve, '-o');
    hold(ax, 'on');
    plot(ax, 1:numel(sel.forwardAcc), sel.forwardAcc, '-s');
    plot(ax, [1 d], [sel.refAcc sel.refAcc], 'k--');
    plot(ax, [1 d], [sel.refAcc sel.refAcc] - sel.allowedDrop, 'k:');
    hold(ax, 'off');
    xlabel(ax, 'Number of features');
    ylabel(ax, '1NN validation accuracy');
    legend(ax, 'Top-k ranked', 'Forward selection', 'All features', 'Allowed drop', 'Location', 'southeast');
    title(ax, sprintf('Task 5: %d features, chosen %d by %s', d, numel(sel.chosen), sel.chosenMethod));
    grid(ax, 'on');
end
