function figTask3(parent, ctx, view)
    A = ctx.A;
    s = uiStyle();
    G = 4;
    C = numel(A.classNames);
    switch view
        case 'features'
            headline(parent, 'Task 3: from an image to 16 numbers', ...
                     'The normalized image is divided into 4x4 regions; the mean of each region is one feature (F1 top left ... F16 bottom right).');
            pick = round(linspace(1, C, 3));
            if C == 43
                pick = [3 15 39];
            end
            for i = 1:3
                y = 0.655 - (i - 1) * 0.295;
                Z = normalizeImages(A.images(:, :, A.samples(pick(i)).index));
                f = double(extractFeatures(Z, G));
                ax = canvasAxes(parent, [0.02 y - 0.03 0.36 0.27], [0 2.35], [0 1]);
                placeImage(ax, Z, 0, 0, 1);
                for g = 0:G
                    plot(ax, [0 1], [g g] / G, '-', 'Color', s.orange, 'LineWidth', 1.5);
                    plot(ax, [g g] / G, [0 1], '-', 'Color', s.orange, 'LineWidth', 1.5);
                end
                placeImage(ax, reshape(f, G, G)', 1.3, 0, 1, 1, [-2 2]);
                for k = 1:16
                    r = ceil(k / G);
                    c = k - (r - 1) * G;
                    color = [1 1 1];
                    if f(k) > 0
                        color = s.ink;
                    end
                    label(ax, 1.3 + (c - 0.5) / G, (r - 0.5) / G, sprintf('F%d', k), 'Color', color, 'FontSize', 9);
                end
                label(ax, 1.15, 0.5, '>', 'FontSize', 16, 'FontWeight', 'bold');
                ax = axes('Parent', parent, 'Position', [0.45 y 0.52 0.20]);
                drawBars(ax, 1:16, f, 0.6, s.blue);
                styleAxes(ax, sprintf('Feature vector of "%s"', A.labels{pick(i)}), '', 'Region mean');
                set(ax, 'XLim', [0.4 16.6], 'YLim', [-2.2 2.2], 'XTick', 1:16, 'XGrid', 'off', ...
                        'XTickLabel', arrayfun(@(k) sprintf('F%d', k), 1:16, 'UniformOutput', false), 'FontSize', 9);
            end
        case 'classmeans'
            headline(parent, 'Task 3: the average 4x4 feature map of every class', ...
                     'Many classes look almost the same here. This is why 16 region means cannot separate all of them.');
            F = extractFeatures(normalizeImages(A.images(:, :, A.split.train)), G);
            y = A.y(A.split.train);
            cols = 11;
            rows = ceil(C / cols);
            ax = canvasAxes(parent, [0.02 0.02 0.96 0.89], [0 cols * 1.2], [0 rows * 1.3]);
            for c = 1:C
                m = mean(double(F(y == c, :)), 1);
                x0 = mod(c - 1, cols) * 1.2 + 0.1;
                y0 = floor((c - 1) / cols) * 1.3 + 0.02;
                placeImage(ax, reshape(m, G, G)', x0, y0, 1, 1, [-1 1]);
                label(ax, x0 + 0.5, y0 + 1.13, A.labels{c}, 'FontSize', 8);
            end
    end
end
