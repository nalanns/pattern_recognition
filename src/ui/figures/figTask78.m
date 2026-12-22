function figTask78(parent, ctx, view)
    A = ctx.A;
    s = uiStyle();
    switch view
        case 'grids'
            nR = numel(A.grids);
            nG = sum(~isnan(A.grad.acc));
            headline(parent, 'Task 8: finer grids help, edge directions help much more', ...
                     sprintf('Required accuracy: %.0f %%. Region means of gray values stay far below it, so the refinement measures edge directions in each region.', 100 * ctx.opts.requiredAccuracy));
            ax = axes('Parent', parent, 'Position', [0.06 0.14 0.55 0.68]);
            all16 = 100 * arrayfun(@(g) g.sel.refAcc, A.grids);
            chosen = 100 * arrayfun(@(g) g.sel.chosenAcc, A.grids);
            grad = 100 * A.grad.acc(1:nG);
            hold(ax, 'on');
            h1 = drawBars(ax, (1:nR) - 0.19, all16, 0.34, s.soft);
            h2 = drawBars(ax, (1:nR) + 0.19, chosen, 0.34, s.blue);
            h3 = drawBars(ax, nR + 0.6 + (1:nG), grad, 0.5, s.orange);
            h4 = plot(ax, [0.4 nR + nG + 1.2], 100 * ctx.opts.requiredAccuracy * [1 1], '--', 'Color', s.muted, 'LineWidth', 1.5);
            hold(ax, 'off');
            for i = 1:nR
                label(ax, i - 0.19, all16(i) + 2.5, sprintf('%.0f', all16(i)), 'Color', s.muted);
                label(ax, i + 0.19, chosen(i) + 2.5, sprintf('%.0f', chosen(i)));
            end
            for i = 1:nG
                label(ax, nR + 0.6 + i, grad(i) - 4, sprintf('%.1f', grad(i)), 'Color', 'w', 'FontWeight', 'bold');
            end
            names = [arrayfun(@(g) sprintf('%dx%d', g.G, g.G), A.grids, 'UniformOutput', false), ...
                     arrayfun(@(g) sprintf('%dx%d', g, g), A.grad.grids(1:nG), 'UniformOutput', false)];
            styleAxes(ax, '1NN accuracy on the validation set', 'Region grid', '%');
            set(ax, 'XLim', [0.4 nR + nG + 1.2], 'YLim', [0 135], 'YTick', 0:20:100, 'XTick', [1:nR, nR + 0.6 + (1:nG)], 'XTickLabel', names, 'XGrid', 'off');
            legend(ax, [h1 h2 h3 h4], {'gray means, all features', 'gray means, selected features', 'gradient means + LDA', 'required accuracy'}, ...
                   'Location', 'northwest', 'Box', 'off');
            ax = axes('Parent', parent, 'Position', [0.68 0.14 0.30 0.68]);
            counts = [arrayfun(@(g) numel(g.sel.chosen), A.grids), repmat(size(A.grad.X, 2), 1, nG)];
            pos = [1:nR, nR + 0.6 + (1:nG)];
            hold(ax, 'on');
            drawBars(ax, pos(1:nR), counts(1:nR), 0.5, s.blue);
            drawBars(ax, pos(nR+1:end), counts(nR+1:end), 0.5, s.orange);
            hold(ax, 'off');
            for i = 1:numel(pos)
                label(ax, pos(i), counts(i) + max(counts) * 0.03, num2str(counts(i)));
            end
            styleAxes(ax, 'Length of the final feature vector', 'Region grid', 'Features');
            set(ax, 'XLim', [0.4 nR + nG + 1.2], 'YLim', [0 max(counts) * 1.12], 'XTick', pos, 'XTickLabel', names, 'XGrid', 'off', 'FontSize', 9);
        case 'gradient'
            G = A.grad.G;
            nB = A.grad.nBins;
            C = numel(A.classNames);
            pick = round(linspace(1, C, 3));
            if C == 43
                pick = [3 4 15];
            end
            headline(parent, 'Task 8 refinement: region means of edge directions', ...
                     sprintf('The edges of the image are split into %d directions. The mean of every region of every map gives %d numbers, which LDA compresses to %d.', nB, G * G * nB, size(A.grad.X, 2)));
            ax = canvasAxes(parent, [0.01 0.02 0.98 0.88], [0 (nB + 2) * 1.08 + 0.1], [-0.35 3 * 1.12]);
            for i = 1:3
                Z = normalizeImages(A.images(:, :, A.samples(pick(i)).index));
                maps = gradientMaps(Z, nB);
                total = zeros(size(Z));
                for b = 1:nB
                    total = total + maps{b};
                end
                y = (i - 1) * 1.12;
                placeImage(ax, Z, 0.05, y, 1, 1, viewRange(Z));
                placeImage(ax, total, 1.13, y, 1);
                top = max(total(:)) * 0.8;
                for b = 1:nB
                    x = 0.05 + (b + 1) * 1.08 + 0.06;
                    placeImage(ax, maps{b}, x, y, 1, 1, [0 top], [linspace(1, 0.05, 256)', linspace(1, 0.24, 256)', linspace(1, 0.49, 256)']);
                    for k = 1:G-1
                        plot(ax, x + [0 1], y + [k k] / G, '-', 'Color', s.soft);
                        plot(ax, x + [k k] / G, y + [0 1], '-', 'Color', s.soft);
                    end
                    rectangle('Parent', ax, 'Position', [x y 1 1], 'EdgeColor', s.soft);
                    if i == 1
                        a = 2 * pi * (b - 1) / nB;
                        quiver(ax, x + 0.5 - 0.1 * cos(a), -0.17 - 0.1 * sin(a), 0.2 * cos(a), 0.2 * sin(a), 0, 'Color', s.orange, 'LineWidth', 2, 'MaxHeadSize', 0.6);
                    end
                end
            end
            label(ax, 0.55, -0.17, 'image', 'FontWeight', 'bold');
            label(ax, 1.63, -0.17, 'edge strength', 'FontWeight', 'bold');
        case 'lda'
            headline(parent, 'What LDA does: it pulls the classes apart', ...
                     'Every dot is a validation image, every sign sits at the center of its class. Only two of the features can be drawn here.');
            idx = A.split.val;
            f = A.grids(A.chosen).sel.chosen;
            views = {A.X(:, 1:min(2, end)), A.grad.X(:, 1:2)};
            names = {sprintf('Region means F%d and F%d', f(1), f(min(2, end))), 'First two LDA features of the gradient means'};
            for v = 1:2
                P = views{v};
                if size(P, 2) < 2
                    P = [P zeros(size(P, 1), 1)];
                end
                for k = 1:2
                    lim = sort(P(idx, k));
                    lim = lim(max(1, round([0.005 0.995] * numel(lim))));
                    P(:, k) = (P(:, k) - lim(1)) / max(lim(2) - lim(1), eps);
                end
                ax = axes('Parent', parent, 'Position', [0.03 + (v - 1) * 0.49, 0.06, 0.46, 0.78]);
                hold(ax, 'on');
                scatterGroups(ax, P(idx, :), A.y(idx), A);
                for c = 1:numel(A.classNames)
                    m = median(P(idx(A.y(idx) == c), :), 1);
                    I = flipud(double(imresize(A.samples(c).crop, [32 32])));
                    placeImage(ax, I, m(1) - 0.028, m(2) - 0.028, 0.056, 0.056, viewRange(I));
                end
                hold(ax, 'off');
                styleAxes(ax, names{v});
                set(ax, 'XLim', [-0.05 1.05], 'YLim', [-0.05 1.05], 'XTick', [], 'YTick', []);
            end
    end
end

function scatterGroups(ax, P, y, A)
% Three sign families of GTSRB get a color, the rest stays gray.
    s = uiStyle();
    if numel(A.classNames) ~= 43
        plot(ax, P(:, 1), P(:, 2), '.', 'Color', s.soft, 'MarkerSize', 5);
        return;
    end
    id = y - 1;
    danger = id == 11 | (id >= 18 & id <= 31);
    blue = id >= 33 & id <= 40;
    limits = id <= 10 & id ~= 6;
    rest = ~(danger | blue | limits);
    sets = {rest, limits, danger, blue};
    cols = [s.soft; s.blue; s.orange; s.aqua];
    for k = 1:4
        plot(ax, P(sets{k}, 1), P(sets{k}, 2), '.', 'Color', cols(k, :), 'MarkerSize', 5);
    end
    h = [];
    for k = 2:4                     % larger dots for the legend
        h = [h, plot(ax, nan, nan, 'o', 'Color', cols(k, :), 'MarkerFaceColor', cols(k, :), 'MarkerSize', 7)];
    end
    legend(ax, h, {'round, red border', 'triangle (danger)', 'round, blue'}, 'Location', 'northeast');
end
