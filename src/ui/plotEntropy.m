function plotEntropy(ax, ent)
    plot(ax, ent.resList, ent.meanEnt, '-o');
    hold(ax, 'on');
    plot(ax, ent.Rstar, ent.meanEnt(ent.resList == ent.Rstar), 'rs', 'MarkerSize', 12);
    hold(ax, 'off');
    set(ax, 'XScale', 'log', 'XTick', ent.resList, 'XTickLabel', arrayfun(@num2str, ent.resList, 'UniformOutput', false));
    xlabel(ax, 'Resolution (N x N)');
    ylabel(ax, 'Mean entropy (bits)');
    title(ax, sprintf('Task 1: mean entropy vs resolution (selected %dx%d)', ent.Rstar, ent.Rstar));
    grid(ax, 'on');
end
