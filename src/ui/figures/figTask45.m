function figTask45(parent, ctx, view)
% ctx.g = index of the region grid
    A = ctx.A;
    g = A.grids(ctx.g);
    G = g.G;
    s = uiStyle();
    avg = averageSign(A);
    switch view
        case 'ranking'
            [~, bestF] = max(g.rank.score);
            headline(parent, sprintf('Task 4: how much each of the %d regions says alone (%dx%d grid)', G * G, G, G), ...
                     sprintf('Strongest single region: F%d. One region alone recognizes at most %.1f %% of the validation images; chance is %.1f %%.', ...
                             bestF, 100 * max(g.rank.score), 100 / numel(A.classNames)));
            data = {100 * g.rank.score, g.rank.MI};
            names = {'1NN accuracy with one feature', 'Mutual information with the class'};
            units = {'%', 'bits'};
            orders = {g.rank.order, g.rank.orderMI};
            for k = 1:2
                area = [0.05, 0.53 - (k - 1) * 0.44, 0.60, 0.31];
                ax = axes('Parent', parent, 'Position', area);
                ord = orders{k};
                ord = ord(1:min(25, end));
                drawBars(ax, 1:numel(ord), data{k}(ord), 0.7, s.blue);
                styleAxes(ax, names{k}, sprintf('Region number, best %d of %d', numel(ord), G * G), units{k});
                set(ax, 'XLim', [0.3 numel(ord) + 0.7], 'XGrid', 'off', 'XTick', 1:numel(ord), 'FontSize', 9, ...
                        'XTickLabel', arrayfun(@num2str, ord, 'UniformOutput', false));
                ax = canvasAxes(parent, [0.68, area(2) - 0.04, 0.30, 0.38], [0 2.2], [-0.1 1.02]);
                v = reshape(data{k}, G, G)';
                placeImage(ax, avg, 0, 0, 1);
                placeImage(ax, v, 1.15, 0, 1, 1, [min(v(:)) max(v(:))], s.ramp);
                numberRegions(ax, G, 1.15, v > mean([min(v(:)) max(v(:))]));
                label(ax, 0.5, -0.06, 'average image', 'Color', s.muted);
                label(ax, 1.65, -0.06, 'darker = more informative', 'Color', s.muted);
            end
        case 'selection'
            q = g.sel;
            headline(parent, sprintf('Task 5: %d of %d features are enough (%dx%d grid)', numel(q.chosen), G * G, G, G), ...
                     sprintf('All features: %.1f %%. Best subset: %.1f %%. Chosen: %.1f %% (%s), the smallest subset within one standard error of the best.', ...
                             100 * q.refAcc, 100 * q.bestAcc, 100 * q.chosenAcc, q.chosenMethod));
            ax = axes('Parent', parent, 'Position', [0.06 0.12 0.58 0.72]);
            d = G * G;
            hold(ax, 'on');
            h1 = plot(ax, 1:d, 100 * q.topCurve, '-o', 'Color', s.blue, 'LineWidth', 2, 'MarkerFaceColor', s.blue, 'MarkerSize', 5);
            h2 = plot(ax, 1:numel(q.forwardAcc), 100 * q.forwardAcc, '-s', 'Color', s.aqua, 'LineWidth', 2, 'MarkerFaceColor', s.aqua, 'MarkerSize', 5);
            h3 = plot(ax, [1 d], 100 * q.refAcc * [1 1], '--', 'Color', s.soft * 0.8, 'LineWidth', 1.5);
            h4 = plot(ax, [1 d], 100 * (q.bestAcc - q.allowedDrop) * [1 1], '--', 'Color', s.muted, 'LineWidth', 1.5);
            h5 = plot(ax, numel(q.chosen), 100 * q.chosenAcc, 'o', 'Color', s.orange, 'LineWidth', 2.5, 'MarkerSize', 15);
            hold(ax, 'off');
            styleAxes(ax, '1NN accuracy on the validation set', 'Number of features', '%');
            set(ax, 'XLim', [0.5 d + 0.5], 'YLim', [0 ceil(q.bestAcc * 10) * 10 + 5]);
            legend(ax, [h1 h2 h3 h4 h5], {'top k of the ranking', 'forward selection', 'baseline: all features', 'allowed drop from the best', 'chosen'}, ...
                   'Location', 'southeast', 'Box', 'off');
            ax = canvasAxes(parent, [0.68 0.12 0.30 0.72], [0 1], [-0.08 1.02]);
            placeImage(ax, avg, 0, 0, 1);
            for k = 1:d
                r = ceil(k / G);
                c = k - (r - 1) * G;
                pos = find(q.chosen == k);
                if isempty(pos)
                    patch([c-1 c c c-1] / G, [r-1 r-1 r r] / G, 'w', 'Parent', ax, 'FaceAlpha', 0.72, 'EdgeColor', s.soft);
                end
            end
            for k = q.chosen
                r = ceil(k / G);
                c = k - (r - 1) * G;
                rectangle('Parent', ax, 'Position', [(c - 1) / G, (r - 1) / G, 1 / G, 1 / G], 'EdgeColor', s.orange, 'LineWidth', 2.5);
                label(ax, (c - 0.5) / G, (r - 0.5) / G, sprintf('%d', find(q.chosen == k)), 'Color', 'w', 'FontWeight', 'bold', 'FontSize', 12);
            end
            label(ax, 0.5, -0.04, 'chosen regions on the average image, numbered by order', 'Color', s.muted);
    end
end

function avg = averageSign(A)
    avg = mean(double(normalizeImages(A.images(:, :, [A.samples.index]))), 3);
end

function numberRegions(ax, G, x0, dark)
    s = uiStyle();
    for k = 1:G*G
        r = ceil(k / G);
        c = k - (r - 1) * G;
        color = s.ink;
        if dark(r, c)
            color = [1 1 1];
        end
        label(ax, x0 + (c - 0.5) / G, (r - 0.5) / G, num2str(k), 'Color', color, 'FontSize', 9);
    end
end
