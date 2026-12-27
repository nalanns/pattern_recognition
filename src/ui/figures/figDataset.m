function figDataset(parent, ctx, view)
    A = ctx.A;
    s = uiStyle();
    C = numel(A.classNames);
    switch view
        case 'samples'
            headline(parent, sprintf('The dataset: %d classes', C), 'One training image per class, border removed. Class id and name below.');
            cols = 10;
            rows = ceil(C / cols);
            ax = canvasAxes(parent, [0.02 0.01 0.96 0.88], [0 cols * 1.2], [0 rows * 1.42]);
            for c = 1:C
                x = mod(c - 1, cols) * 1.2 + 0.1;
                y = floor((c - 1) / cols) * 1.42 + 0.02;
                placeImage(ax, A.samples(c).crop, x, y, 1, 1, viewRange(A.samples(c).crop));
                label(ax, x + 0.5, y + 1.12, A.classNames{c}, 'FontWeight', 'bold', 'FontSize', 9);
                label(ax, x + 0.5, y + 1.26, A.labels{c}, 'FontSize', 8, 'Color', s.muted);
            end
        case 'distribution'
            headline(parent, 'How many images per class, and how large they are', ...
                     sprintf('%d images of %d physical signs (tracks). All frames of one sign stay in one subset.', numel(A.y), A.nTracks));
            n = zeros(C, 3);
            sets = {A.split.train, A.split.val, A.split.test};
            for k = 1:3
                n(:, k) = accumarray(A.y(sets{k}), 1, [C 1]);
            end
            ax = axes('Parent', parent, 'Position', [0.06 0.55 0.92 0.33]);
            h = bar(ax, 1:C, n, 0.75, 'stacked', 'EdgeColor', 'w');
            cols = [s.blue; s.orange; s.aqua];
            for k = 1:3
                set(h(k), 'FaceColor', cols(k, :));
            end
            styleAxes(ax, 'Images per class', '', 'Images');
            set(ax, 'XLim', [0.3 C + 0.7], 'XTick', 1:C, 'XTickLabel', A.classNames, 'FontSize', 9, 'XGrid', 'off');
            xlabel(ax, 'Class id');
            legend(ax, {'train', 'validation', 'test'}, 'Location', 'northeast', 'Box', 'off');
            side = min(A.sizes, [], 2);
            ax = axes('Parent', parent, 'Position', [0.06 0.10 0.92 0.30]);
            edges = 20:5:150;
            counts = histc(min(side, 149), edges);
            drawBars(ax, edges(1:end-1) + 2.5, counts(1:end-1), 4.2, s.blue);
            styleAxes(ax, sprintf('Shorter side of the images (median %d pixels, smallest %d, largest %d)', ...
                      round(median(side)), min(side), max(side)), 'Pixels (last bar: 145 and more)', 'Images');
            set(ax, 'XLim', [20 150], 'XGrid', 'off');
        case 'border'
            headline(parent, 'Border removal', 'Top: original image with the kept area in orange. Bottom: what the analysis uses. The background carries no class information.');
            pick = round(linspace(1, C, 5));
            ax = canvasAxes(parent, [0.02 0.03 0.96 0.86], [0 5 * 1.15], [0 2.35]);
            for i = 1:5
                x = (i - 1) * 1.15 + 0.07;
                I = A.samples(pick(i)).raw;
                J = A.samples(pick(i)).crop;
                placeImage(ax, I, x, 0, 1, 1, viewRange(J));
                a = (size(I, 1) - size(J, 1)) / 2 / size(I, 1);
                b = (size(I, 2) - size(J, 2)) / 2 / size(I, 2);
                rectangle('Parent', ax, 'Position', [x + b, a, 1 - 2 * b, 1 - 2 * a], 'EdgeColor', s.orange, 'LineWidth', 2);
                placeImage(ax, J, x, 1.12, 1, 1, viewRange(J));
                label(ax, x + 0.5, 2.22, A.labels{pick(i)});
            end
    end
end
