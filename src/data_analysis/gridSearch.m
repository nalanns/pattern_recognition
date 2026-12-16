function [grids, chosen] = gridSearch(images, y, split, gridSizes, Q, sepLevels, requiredAccuracy)
    R = size(images{1}, 1);
    grids = struct([]);
    chosen = [];
    for G = gridSizes
        if G > R
            fprintf('  Grid %dx%d skipped: larger than the %dx%d images\n', G, G, R, R);
            continue;
        end
        F = extractFeatures(images, G);
        rk = rankFeatures(F, y, split, Q);
        sel = selectFeatures(F, y, split, rk.order);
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

        if ~isempty(requiredAccuracy) && sel.chosenAcc >= requiredAccuracy
            chosen = g;
            return;
        end
    end

    accs = arrayfun(@(s) s.sel.chosenAcc, grids);
    if isempty(requiredAccuracy)
        [best, b] = max(accs);
        se = sqrt(best * (1 - best) / numel(split.val));
        chosen = find(accs >= best - se, 1);
    else
        [~, chosen] = max(accs);
    end
end
