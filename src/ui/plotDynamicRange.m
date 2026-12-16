function plotDynamicRange(ax, dr)
    [axs, h1, h2] = plotyy(ax, dr.wList, dr.histEnt, dr.wList, dr.occFrac);
    set(h1, 'Marker', 'o');
    set(h2, 'Marker', '^', 'LineStyle', '--');
    hold(axs(1), 'on');
    plot(axs(1), dr.wList(dr.filled), dr.histEnt(dr.filled), 'rs', 'MarkerSize', 10);
    hold(axs(1), 'off');
    set(axs, 'XScale', 'log', 'XTick', dr.wList, 'XTickLabel', arrayfun(@num2str, dr.wList, 'UniformOutput', false), 'XLim', [min(dr.wList) max(dr.wList)]);
    ylabel(axs(1), 'Histogram entropy (bits)');
    ylabel(axs(2), 'Mean fraction of occupied bins per image');
    xlabel(axs(1), 'Bin size (gray levels per bin)');
    title(axs(1), sprintf('Task 2: selected bin size %d, %d levels (red = all bins filled)', dr.wStar, dr.Bstar));
    grid(axs(1), 'on');
end
