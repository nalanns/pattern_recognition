function [grids, chosen] = gridSearch(Z, y, split, opts, Q, sepLevels)
% Tasks 3, 4, 5, 7 and 8 for every region grid. A finer grid is only tried while
% the required validation accuracy is not reached. Selected is the smallest grid
% that meets the target; if none does, the smallest grid within one standard
% error of the best one.
    R = size(Z, 1);
    grids = struct([]);
    for G = opts.gridSizes
        if G > R
            fprintf('  Grid %dx%d skipped: larger than the %dx%d images\n', G, G, R, R);
            continue;
        end
        F = extractFeatures(Z, G);
        rk = rankFeatures(F, y, split, Q);
        sel = selectFeatures(F, y, split, rk.order, opts.searchStride);
        seps = cell(1, numel(sepLevels));
        sepsAll = cell(1, numel(sepLevels));
        for i = 1:numel(sepLevels)
            seps{i} = separability(F(:, sel.chosen), y, sepLevels(i));
            sepsAll{i} = separability(F, y, sepLevels(i));
        end

        g = numel(grids) + 1;
        grids(g).G = G;
        grids(g).F = F;
        grids(g).rank = rk;
        grids(g).sel = sel;
        grids(g).sep = [seps{:}];
        grids(g).sepAll = [sepsAll{:}];
        fprintf('  Grid %dx%d: all %d features %.4f, %s keeps %d features %.4f (validation)\n', ...
                G, G, G * G, sel.refAcc, sel.chosenMethod, numel(sel.chosen), sel.chosenAcc);
        if sel.chosenAcc >= opts.requiredAccuracy
            chosen = g;
            return;
        end
    end
    accs = arrayfun(@(s) s.sel.chosenAcc, grids);
    best = max(accs);
    chosen = find(accs >= best - standardError(best, numel(split.val)), 1);
end
