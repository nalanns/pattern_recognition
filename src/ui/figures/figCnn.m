function figCnn(parent, ctx, view)
    A = ctx.A;
    s = uiStyle();
    r = ctx.rec(find(strcmp({ctx.rec.name}, 'CNN'), 1));
    net = r.model.net;
    switch view
        case 'architecture'
            weights = 0;
            for l = 1:numel(net.layers)
                if isfield(net.layers{l}, 'W')
                    weights = weights + numel(net.layers{l}.W) + numel(net.layers{l}.b);
                end
            end
            headline(parent, 'CNN: the configured network', sprintf('Configuration "%s", %d weights to learn. ReLU follows every convolution and fully connected step.', r.params.config, weights));
            ax = axes('Parent', parent, 'Position', [0.02 0.05 0.96 0.82]);
            drawCNN(ax, net);
        case 'training'
            h = r.model.history;
            ep = 1:numel(h.loss);
            headline(parent, 'CNN: training', sprintf('The network of epoch %d is kept, because it is the best one on the validation set.', h.bestEpoch));
            ax = axes('Parent', parent, 'Position', [0.07 0.12 0.40 0.72]);
            plot(ax, ep, h.loss, '-o', 'Color', s.blue, 'LineWidth', 2, 'MarkerFaceColor', s.blue, 'MarkerSize', 6);
            styleAxes(ax, 'Training loss (cross-entropy)', 'Epoch', 'Loss');
            set(ax, 'XLim', [0.7 ep(end) + 0.3], 'XTick', ep, 'YLim', [0 max(h.loss) * 1.05]);
            ax = axes('Parent', parent, 'Position', [0.55 0.12 0.42 0.72]);
            hold(ax, 'on');
            h1 = plot(ax, ep, 100 * h.trainAcc, '-o', 'Color', s.blue, 'LineWidth', 2, 'MarkerFaceColor', s.blue, 'MarkerSize', 6);
            h2 = plot(ax, ep, 100 * h.valAcc, '-o', 'Color', s.orange, 'LineWidth', 2, 'MarkerFaceColor', s.orange, 'MarkerSize', 6);
            plot(ax, h.bestEpoch, 100 * h.valAcc(h.bestEpoch), 'o', 'Color', s.ink, 'LineWidth', 2, 'MarkerSize', 14);
            hold(ax, 'off');
            styleAxes(ax, 'Accuracy', 'Epoch', '%');
            low = floor(10 * min([h.trainAcc h.valAcc])) * 10;
            set(ax, 'XLim', [0.7 ep(end) + 0.3], 'XTick', ep, 'YLim', [low 100]);
            legend(ax, [h1 h2], {'training images (shifted)', 'validation images'}, 'Location', 'southeast', 'Box', 'off');
            label(ax, h.bestEpoch, 100 * h.valAcc(h.bestEpoch) - (100 - low) * 0.06, sprintf('%.1f', 100 * h.valAcc(h.bestEpoch)));
        case 'filters'
            L = net.layers{1};
            headline(parent, 'CNN: what the first layer has learned', ...
                     sprintf('%d filters of %dx%d pixels. Bright = positive weight, dark = negative. Many of them react to edges in one direction.', L.F, L.k, L.k));
            cols = min(8, L.F);
            rows = ceil(L.F / cols);
            ax = canvasAxes(parent, [0.05 0.04 0.90 0.84], [0 cols * 1.15], [0 rows * 1.15]);
            for f = 1:L.F
                w = reshape(double(L.W(f, 1:L.k ^ 2)), L.k, L.k);
                m = max(abs(w(:)));
                placeImage(ax, w, mod(f - 1, cols) * 1.15 + 0.07, floor((f - 1) / cols) * 1.15 + 0.05, 1, 1, [-m m]);
            end
        case 'activations'
            te = A.split.test;
            right = te(r.yhat == A.y(te));
            if isempty(right)
                right = te;
            end
            % the example with the strongest contrast in the middle of the sign
            R = size(A.images, 1);
            c = round(0.3 * R):round(0.7 * R);
            middle = reshape(double(A.images(c, c, right)), [], numel(right));
            [~, i] = max(std(middle, 0, 1));
            k = right(i);
            headline(parent, 'CNN: one sign on its way through the network', ...
                     'Each small picture is the output of one filter; dark blue = strong reaction. On the right the final probabilities.');
            X = methodInput(A, 'images', '', k);
            ax = canvasAxes(parent, [0.01 0.22 0.17 0.50], [0 1], [0 1.15]);
            placeImage(ax, X(:, :, 1), 0, 0, 1, 1, viewRange(X(:, :, 1)));
            label(ax, 0.5, 1.08, A.labels{A.y(k)}, 'FontSize', 12, 'FontWeight', 'bold');
            conv = find(cellfun(@(L) strcmp(L.type, 'conv'), net.layers));
            conv = conv(1:min(2, end));
            for j = 1:numel(conv)
                part = net;
                part.layers = net.layers(1:conv(j) + 1);
                M = cnnForward(part, X);
                n = min(32, size(M, 3));
                cols = ceil(sqrt(n));
                rows = ceil(n / cols);
                ax = canvasAxes(parent, [0.20 + (j - 1) * 0.27, 0.04, 0.25, 0.80], [0 cols * 1.08], [-0.5 max(rows * 1.08, cols * 1.08)]);
                label(ax, cols * 0.54, -0.25, sprintf('convolution %d: %d maps of %dx%d', j, size(M, 3), size(M, 1), size(M, 2)), 'FontWeight', 'bold');
                for f = 1:n
                    x = mod(f - 1, cols) * 1.08 + 0.04;
                    y = floor((f - 1) / cols) * 1.08;
                    placeImage(ax, M(:, :, f), x, y, 1, 1, [0 max(M(:)) * 0.7], s.ramp);
                    rectangle('Parent', ax, 'Position', [x y 1 1], 'EdgeColor', s.grid);
                end
            end
            z = double(cnnForward(net, X));
            p = exp(z - max(z));
            p = p / sum(p);
            [v, ord] = sort(p, 'descend');
            m = min(5, numel(p));
            ax = axes('Parent', parent, 'Position', [0.84 0.20 0.13 0.55]);
            barh(ax, 1:m, 100 * v(1:m), 0.5, 'FaceColor', s.orange, 'EdgeColor', 'none');
            styleAxes(ax, 'Probability', '%', '');
            set(ax, 'YDir', 'reverse', 'YTick', 1:m, 'YTickLabel', A.labels(ord(1:m)), 'XLim', [0 100], 'YLim', [0.4 m + 0.6], 'YGrid', 'off', 'FontSize', 9);
    end
end
