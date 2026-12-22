function figTask1(parent, ctx, view)
    A = ctx.A;
    e = A.ent;
    s = uiStyle();
    names = arrayfun(@(r) sprintf('%dx%d', r, r), e.resList, 'UniformOutput', false);
    sel = find(e.resList == e.Rstar);
    switch view
        case 'entropy'
            headline(parent, sprintf('Task 1: the entropy curve flattens at %dx%d', e.Rstar, e.Rstar), ...
                     sprintf('Selected is the first resolution whose next doubling adds less than %.2f bits.', e.tolerance));
            ax = axes('Parent', parent, 'Position', [0.07 0.12 0.40 0.72]);
            n = numel(e.resList);
            top = min(2 * log2(e.resList), 8);
            hold(ax, 'on');
            plot(ax, 1:n, top, '--', 'Color', s.muted, 'LineWidth', 1.5);
            plot(ax, 1:n, e.meanEnt, '-o', 'Color', s.blue, 'LineWidth', 2, 'MarkerFaceColor', s.blue, 'MarkerSize', 7);
            plot(ax, sel, e.meanEnt(sel), 'o', 'Color', s.orange, 'LineWidth', 2.5, 'MarkerSize', 16);
            hold(ax, 'off');
            styleAxes(ax, 'Mean image entropy', 'Resolution', 'Bits per pixel');
            set(ax, 'XLim', [0.6 n + 0.4], 'YLim', [0 8.5], 'XTick', 1:n, 'XTickLabel', names, 'FontSize', 10);
            for i = 1:n
                label(ax, i, e.meanEnt(i) - 0.45, sprintf('%.2f', e.meanEnt(i)));
            end
            legend(ax, {'highest possible value', 'mean over all images', 'selected'}, 'Location', 'southeast', 'Box', 'off');
            ax = axes('Parent', parent, 'Position', [0.55 0.55 0.42 0.29]);
            drawBars(ax, 1:n-1, e.gains, 0.5, s.blue);
            hold(ax, 'on');
            plot(ax, [0.4 n - 0.4], [1 1] * e.tolerance, '--', 'Color', s.muted, 'LineWidth', 1.5);
            hold(ax, 'off');
            styleAxes(ax, 'Entropy gained by the next doubling', '', 'Bits');
            steps = arrayfun(@(r) sprintf('%d to %d', r, 2 * r), e.resList(1:end-1), 'UniformOutput', false);
            set(ax, 'XLim', [0.4 n - 0.4], 'XTick', 1:n-1, 'XTickLabel', steps, 'XGrid', 'off', 'FontSize', 10, ...
                    'YLim', [min(0, min(e.gains)) - 0.02, max(e.gains) * 1.2]);
            text(n - 0.45, e.tolerance + max(e.gains) * 0.07, sprintf('tolerance %.2f', e.tolerance), 'Parent', ax, 'HorizontalAlignment', 'right', 'Color', s.muted);
            ax = axes('Parent', parent, 'Position', [0.55 0.12 0.42 0.27]);
            m = numel(e.checkRes);
            drawBars(ax, 1:m, 100 * e.checkAcc, 0.5, s.orange);
            styleAxes(ax, 'Check: 1NN accuracy on the pixels (validation)', 'Resolution', '%');
            set(ax, 'XLim', [0.4 m + 0.6], 'YLim', [0 100], 'XTick', 1:m, 'XTickLabel', names(1:m), 'XGrid', 'off', 'FontSize', 10);
            for i = 1:m
                label(ax, i, 100 * e.checkAcc(i) + 7, sprintf('%.1f', 100 * e.checkAcc(i)));
            end
        case 'resolutions'
            headline(parent, 'Task 1: the same signs at every resolution', ...
                     'The sign is not readable at 4x4 and 8x8. From the selected resolution (orange) on, the picture hardly changes.');
            res = e.resList(e.resList <= 2 * e.Rstar);
            pick = sampleRows(A, 4);
            m = numel(res) + 1;
            ax = canvasAxes(parent, [0.02 0.02 0.96 0.88], [0 m * 1.12 + 0.1], [0 4 * 1.08 + 0.2]);
            for j = 1:m
                x = (j - 1) * 1.12 + 0.1;
                if j < m
                    label(ax, x + 0.5, 0.08, sprintf('%dx%d', res(j), res(j)), 'FontSize', 12, 'FontWeight', 'bold');
                else
                    label(ax, x + 0.5, 0.08, 'original size', 'FontSize', 12, 'FontWeight', 'bold');
                end
                for i = 1:4
                    I = A.samples(pick(i)).crop;
                    v = viewRange(I);
                    if j < m
                        I = imresize(I, [res(j) res(j)]);
                    end
                    placeImage(ax, I, x, 0.2 + (i - 1) * 1.08, 1, 1, v);
                end
                if j < m && res(j) == e.Rstar
                    rectangle('Parent', ax, 'Position', [x - 0.03, 0.17, 1.06, 4 * 1.08 - 0.02], 'EdgeColor', s.orange, 'LineWidth', 3);
                end
            end
    end
end

function pick = sampleRows(A, n)
    C = numel(A.classNames);
    pick = unique(round(linspace(1, C, n)));
    if C == 43
        pick = [3 15 26 39];
    end
    pick = pick(mod(0:n-1, numel(pick)) + 1);
end
