function figTask2(parent, ctx, view)
    A = ctx.A;
    d = A.dr;
    s = uiStyle();
    nB = numel(d.binCounts);
    names = arrayfun(@num2str, d.binCounts, 'UniformOutput', false);
    switch view
        case 'bins'
            headline(parent, sprintf('Task 2: %d gray levels are enough', d.Bstar), ...
                     sprintf('Selected (orange) is the smallest number of bins that recognizes as well as 256 levels, within the uncertainty of the comparison (%.2f points).', 100 * d.allowedDrop(d.chosen)));
            data = {100 * d.occFrac, d.meanEnt, 100 * d.acc};
            titles = {'Occupied bins in an average image', 'Histogram entropy of an average image', 'Check: 1NN accuracy on the pixels (validation)'};
            units = {'% of the bins', 'Bits per pixel', '%'};
            for k = 1:3
                ax = tileAxes(parent, 1, 3, k, [0.05 0.14 0.93 0.68], [0.055 0]);
                hold(ax, 'on');
                drawBars(ax, 1:nB, data{k}, 0.6, s.blue);
                drawBars(ax, d.chosen, data{k}(d.chosen), 0.6, s.orange);
                if k == 3
                    plot(ax, [0.4 nB + 0.6], 100 * d.acc(1) * [1 1], '--', 'Color', s.muted, 'LineWidth', 1.5);
                    text(nB + 0.6, 100 * d.acc(1) + 2.5, '256 levels', 'Parent', ax, 'HorizontalAlignment', 'right', 'Color', s.muted);
                end
                hold(ax, 'off');
                styleAxes(ax, titles{k}, 'Histogram bins (gray levels)', units{k});
                set(ax, 'XLim', [0.4 nB + 0.6], 'XTick', 1:nB, 'XTickLabel', names, 'XGrid', 'off');
                for i = 1:nB
                    if i == d.chosen || i == 1
                        label(ax, i, data{k}(i) + max(data{k}) * 0.03, sprintf('%.1f', data{k}(i)));
                    end
                end
            end
        case 'range'
            headline(parent, sprintf('Task 2: an average image uses only %.0f of 256 gray values', mean(d.range)), ...
                     'Dark images use very few. Spreading the used part over the full scale keeps their details when the gray levels are reduced.');
            ax = axes('Parent', parent, 'Position', [0.06 0.12 0.36 0.72]);
            edges = 0:16:256;
            counts = histc(min(d.range, 255), edges);
            drawBars(ax, edges(1:end-1) + 8, 100 * counts(1:end-1) / numel(d.range), 14, s.blue);
            styleAxes(ax, 'Dynamic range of all images', 'Gray values between the 1st and 99th percentile', '% of the images');
            set(ax, 'XLim', [0 256], 'XTick', 0:64:256, 'XGrid', 'off');
            names = {'original', 'stretched'};
            for i = 1:4
                y = 0.67 - (i - 1) * 0.205;
                J = {d.examples.before(:, :, i), d.examples.after(:, :, i)};
                for k = 1:2
                    x = 0.47 + (k - 1) * 0.27;
                    ax = canvasAxes(parent, [x y 0.10 0.175], [0 1], [0 1]);
                    placeImage(ax, J{k}, 0, 0, 1, 1, [0 255]);
                    if i == 1
                        text(0.5, -0.08, names{k}, 'Parent', ax, 'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 11);
                    end
                    ax = axes('Parent', parent, 'Position', [x + 0.115, y + 0.03, 0.125, 0.13]);
                    h = accumarray(floor(double(J{k}(:)) / 8) + 1, 1, [32 1]);
                    drawBars(ax, (0:31) * 8 + 4, h, 7, s.orange);
                    styleAxes(ax, '');
                    if k == 1
                        title(ax, sprintf('%d gray values used', d.examples.range(i)), 'FontSize', 9);
                    end
                    set(ax, 'XLim', [0 256], 'XTick', [0 128 256], 'YTick', [], 'XGrid', 'off', 'FontSize', 8);
                end
            end
        case 'quantized'
            headline(parent, 'Task 2: one sign with fewer and fewer gray levels', ...
                     'Top: the image. Bottom: its histogram. Fewer bins means less data; the sign stays readable for a long time.');
            c = min(3, numel(A.samples));
            I = double(stretchRange(imresize(A.samples(c).crop, [A.ent.Rstar A.ent.Rstar])));
            for i = 1:nB
                B = d.binCounts(i);
                w = 256 / B;
                L = floor(I / w);
                x = 0.015 + (i - 1) * 0.123;
                ax = canvasAxes(parent, [x 0.47 0.115 0.40], [0 1], [-0.12 1.02]);
                placeImage(ax, L, 0, 0, 1, 1, [0 max(B - 1, 1)]);
                color = s.blue;
                if i == d.chosen
                    color = s.orange;
                    rectangle('Parent', ax, 'Position', [0 0 1 1], 'EdgeColor', s.orange, 'LineWidth', 4);
                end
                label(ax, 0.5, -0.07, sprintf('%d levels', B), 'FontSize', 12, 'FontWeight', 'bold');
                ax = axes('Parent', parent, 'Position', [x + 0.012 0.13 0.095 0.28]);
                h = accumarray(L(:) + 1, 1, [B 1]);
                drawBars(ax, (0:B-1) * w + w / 2, h, w, color);
                styleAxes(ax, sprintf('%d of %d used', sum(h > 0), B));
                set(ax, 'XLim', [0 256], 'XTick', [0 128 256], 'YTick', [], 'XGrid', 'off', 'FontSize', 9);
                xlabel(ax, 'Gray value');
            end
    end
end
