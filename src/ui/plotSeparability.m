function plotSeparability(ax, grids, levels)
    hold(ax, 'on');
    names = {};
    for g = 1:numel(grids)
        G = grids(g).G;
        plot(ax, levels, [grids(g).sepAll.ratioGroups], '-o');
        plot(ax, levels, [grids(g).sep.ratioGroups], '--s');
        names{end+1} = sprintf('%dx%d all', G, G);
        names{end+1} = sprintf('%dx%d selected', G, G);
    end
    hold(ax, 'off');
    set(ax, 'XScale', 'log', 'XTick', levels, 'XTickLabel', arrayfun(@num2str, levels, 'UniformOutput', false));
    xlabel(ax, 'Quantization levels Q');
    ylabel(ax, 'Single-class groups / distinct groups');
    legend(ax, names, 'Location', 'southeast');
    title(ax, 'Task 7: class separability');
    grid(ax, 'on');
end
