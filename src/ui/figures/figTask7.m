function figTask7(parent, ctx, view)
    A = ctx.A;
    s = uiStyle();
    g = A.grids(A.chosen);
    switch view
        case 'separability'
            headline(parent, 'Task 7: do equal feature vectors come from one class?', ...
                     'Two vectors count as equal when every feature falls into the same of Q equal bins. The ratio is an indicator, not an accuracy.');
            sets = {g.sep, g.sepAll, A.grad.sep};
            names = {sprintf('selected region means (%d)', numel(A.selected)), sprintf('all region means (%d)', g.G ^ 2), sprintf('gradient + LDA (%d)', size(A.grad.X, 2))};
            cols = [s.blue; s.orange; s.aqua];
            what = {'ratioGroups', 'singleShare', 'ratioShared'};
            titles = {'Single-class groups / all distinct groups', 'Groups that hold only one image', 'The same ratio without the one-image groups'};
            Q = [g.sep.Q];
            for k = 1:3
                ax = tileAxes(parent, 1, 3, k, [0.05 0.14 0.93 0.68], [0.05 0]);
                hold(ax, 'on');
                h = [];
                for j = 1:3
                    h = [h, plot(ax, log2(Q), 100 * [sets{j}.(what{k})], '-o', 'Color', cols(j, :), 'LineWidth', 2, 'MarkerFaceColor', cols(j, :), 'MarkerSize', 6)];
                end
                hold(ax, 'off');
                styleAxes(ax, titles{k}, 'Bins per feature, Q', '%');
                set(ax, 'XLim', [0.7 log2(Q(end)) + 0.3], 'YLim', [0 105], 'XTick', log2(Q), 'XTickLabel', arrayfun(@num2str, Q, 'UniformOutput', false));
                if k == 1
                    legend(ax, h, names, 'Location', 'southeast', 'Box', 'off');
                end
            end
        case 'collisions'
            [pairs, q] = collisionExamples(g.sep);
            headline(parent, 'Task 7: different signs with the same feature vector', ...
                     sprintf('Each row: images from different classes whose %d selected region means fall into the same bins (Q = %d). At this precision the features cannot tell them apart.', numel(A.selected), q));
            n = min(4, numel(pairs));
            if n == 0
                return;
            end
            ax = canvasAxes(parent, [0.02 0.02 0.96 0.88], [0 11.2], [0 n * 1.32]);
            for i = 1:n
                y0 = (i - 1) * 1.32;
                p = pairs{i};
                label(ax, 0.85, y0 + 0.35, sprintf('%d images', p.count), 'FontWeight', 'bold', 'FontSize', 12);
                label(ax, 0.85, y0 + 0.6, sprintf('%d classes', numel(p.classes)), 'FontSize', 11, 'Color', s.muted);
                m = min(8, numel(p.classes));
                for j = 1:m
                    k = p.members(find(A.y(p.members) == p.classes(j), 1));
                    x = 1.8 + (j - 1) * 1.15;
                    placeImage(ax, A.images(:, :, k), x, y0, 1, 1, viewRange(A.images(:, :, k)));
                    label(ax, x + 0.5, y0 + 1.12, A.labels{p.classes(j)}, 'FontSize', 9);
                end
            end
    end
end

function [pairs, q] = collisionExamples(sep)
% The finest Q that still has four groups with at least four classes each.
    pairs = {};
    q = sep(1).Q;
    for i = numel(sep):-1:1
        c = sep(i).collisions;
        if (numel(c) >= 4 && numel(c{4}.classes) >= 4) || i == 1
            pairs = sep(i).collisions;
            q = sep(i).Q;
            return;
        end
    end
end
