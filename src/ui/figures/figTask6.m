function figTask6(parent, ctx, view)
% ctx.k = index of the method in ctx.rec (for the views of one method)
    A = ctx.A;
    rec = ctx.rec;
    s = uiStyle();
    te = A.split.test;
    switch view
        case 'accuracy'
            headline(parent, sprintf('Task 6: up to %.1f %% on signs the methods have never seen', 100 * max([rec.testAcc])), ...
                     sprintf('Test set: %d images of about %d signs. Differences of one or two points between methods are not meaningful.', numel(te), round(A.nTracks * numel(te) / numel(A.y))));
            ax = axes('Parent', parent, 'Position', [0.06 0.12 0.92 0.72]);
            [names, M] = accuracyTable(rec);
            sets = {'regionMeans', 'gradientLDA', 'images'};
            cols = [s.blue; s.orange; s.aqua];
            hold(ax, 'on');
            h = [];
            shown = {};
            for j = 1:3
                have = find(~isnan(M(:, j)))';
                if isempty(have)
                    continue;
                end
                dx = (j - 1.5) * 0.36 * (j < 3);
                h = [h, drawBars(ax, have + dx, 100 * M(have, j), 0.32, cols(j, :))];
                shown{end+1} = prettyName(sets{j});
                for i = have
                    label(ax, i + dx, 100 * M(i, j) + 2.5, sprintf('%.1f', 100 * M(i, j)), 'FontSize', 12, 'FontWeight', 'bold');
                end
            end
            hold(ax, 'off');
            styleAxes(ax, 'Test accuracy', '', '%');
            set(ax, 'XLim', [0.4 numel(names) + 0.6], 'YLim', [0 118], 'YTick', 0:20:100, 'XTick', 1:numel(names), ...
                    'XTickLabel', cellfun(@prettyName, names, 'UniformOutput', false), 'XGrid', 'off', 'FontSize', 12);
            legend(ax, h, shown, 'Location', 'northwest', 'Box', 'off');
        case 'official'
            best = bestPerMethod(rec);
            best = best(~isnan([rec(best).officialAcc]));
            headline(parent, 'Task 6: our test set and the official GTSRB test set', ...
                     'The same trained models on 12630 further images. Better feature set of each method.');
            ax = axes('Parent', parent, 'Position', [0.06 0.12 0.92 0.72]);
            V = 100 * [[rec(best).testAcc]' [rec(best).officialAcc]'];
            n = numel(best);
            hold(ax, 'on');
            h1 = drawBars(ax, (1:n) - 0.18, V(:, 1), 0.32, s.orange);
            h2 = drawBars(ax, (1:n) + 0.18, V(:, 2), 0.32, s.aqua);
            hold(ax, 'off');
            for i = 1:n
                label(ax, i - 0.18, V(i, 1) + 2.5, sprintf('%.1f', V(i, 1)), 'FontSize', 12);
                label(ax, i + 0.18, V(i, 2) + 2.5, sprintf('%.1f', V(i, 2)), 'FontSize', 12, 'FontWeight', 'bold');
            end
            styleAxes(ax, 'Accuracy', '', '%');
            set(ax, 'XLim', [0.4 n + 0.6], 'YLim', [0 118], 'YTick', 0:20:100, 'XTick', 1:n, 'XGrid', 'off', 'FontSize', 12, ...
                    'XTickLabel', arrayfun(@(k) prettyName(rec(k).name), best, 'UniformOutput', false));
            legend(ax, [h1 h2], {'our test set', 'official test set'}, 'Location', 'northwest', 'Box', 'off');
        case 'time'
            headline(parent, 'Task 6: training and prediction time', ...
                     sprintf('Logarithmic scale: every line is ten times the one before. Prediction covers all %d test images.', numel(te)));
            ax = axes('Parent', parent, 'Position', [0.22 0.12 0.74 0.72]);
            n = numel(rec);
            t = max([[rec.trainTime]' [rec.predictTime]'], 1e-4);
            hold(ax, 'on');
            for i = 1:n
                plot(ax, t(i, :), [i i], '-', 'Color', s.soft, 'LineWidth', 2);
            end
            h1 = plot(ax, t(:, 1), 1:n, 'o', 'Color', s.blue, 'MarkerFaceColor', s.blue, 'MarkerSize', 10);
            h2 = plot(ax, t(:, 2), 1:n, 's', 'Color', s.orange, 'MarkerFaceColor', s.orange, 'MarkerSize', 10);
            hold(ax, 'off');
            styleAxes(ax, 'Time', 'Seconds (left = faster)', '');
            names = arrayfun(@(r) sprintf('%s, %s', prettyName(r.name), prettyName(r.features)), rec, 'UniformOutput', false);
            set(ax, 'XScale', 'log', 'YDir', 'reverse', 'YLim', [0.5 n + 0.5], 'YTick', 1:n, 'YTickLabel', names, 'YGrid', 'off', 'XMinorGrid', 'off');
            legend(ax, [h1 h2], {'training', 'prediction'}, 'Location', 'northeast');
        case 'confusion'
            r = rec(ctx.k);
            C = size(r.confusion, 1);
            headline(parent, sprintf('Confusion matrix: %s, %s (%.1f %%)', prettyName(r.name), prettyName(r.features), 100 * r.testAcc), ...
                     'Row = true class, column = predicted class. A perfect result is only the diagonal.');
            ax = axes('Parent', parent, 'Position', [0.05 0.10 0.50 0.76]);
            M = 100 * r.confusion ./ max(sum(r.confusion, 2), 1);
            imagesc(ax, M);
            axis(ax, 'image');
            colorScale(ax, [0 100], '% of the true class');
            t = 1:max(1, round(C / 11)):C;
            set(ax, 'XTick', t, 'YTick', t, 'XTickLabel', A.classNames(t), 'YTickLabel', A.classNames(t), 'FontSize', 9);
            xlabel(ax, 'Predicted class id');
            ylabel(ax, 'True class id');
            [from, to, count] = topConfusions(r.confusion, 8);
            ax = canvasAxes(parent, [0.63 0.04 0.36 0.84], [0 6.4], [0 9]);
            label(ax, 3.2, 0.3, 'Most frequent mistakes', 'FontWeight', 'bold', 'FontSize', 13);
            for i = 1:numel(from)
                y = 0.75 + (i - 1) * 1.02;
                placeImage(ax, A.samples(from(i)).crop, 0.1, y, 0.9, 0.9, viewRange(A.samples(from(i)).crop));
                label(ax, 1.3, y + 0.45, '>', 'FontSize', 14);
                placeImage(ax, A.samples(to(i)).crop, 1.6, y, 0.9, 0.9, viewRange(A.samples(to(i)).crop));
                text(2.75, y + 0.28, sprintf('%s  >  %s', A.labels{from(i)}, A.labels{to(i)}), 'Parent', ax, 'FontSize', 10, 'Color', s.ink, 'Interpreter', 'none');
                text(2.75, y + 0.62, sprintf('%d of %d images', count(i), sum(r.confusion(from(i), :))), 'Parent', ax, 'FontSize', 10, 'Color', s.muted, 'Interpreter', 'none');
            end
        case 'classes'
            best = bestPerMethod(rec);
            C = numel(A.classNames);
            M = zeros(numel(best), C);
            for i = 1:numel(best)
                c = rec(best(i)).confusion;
                M(i, :) = 100 * diag(c)' ./ max(sum(c, 2)', 1);
            end
            E = 100 - M;
            [worst, w] = max(mean(E, 1));
            headline(parent, 'Which signs are hard?', ...
                     sprintf('Share of wrong answers per class, with the better feature set of each method. Hardest on average: %s (%.0f %% wrong).', A.labels{w}, worst));
            ax = axes('Parent', parent, 'Position', [0.09 0.30 0.84 0.54]);
            imagesc(ax, E);
            colorScale(ax, [0 60], '% wrong');
            names = arrayfun(@(k) prettyName(rec(k).name), best, 'UniformOutput', false);
            set(ax, 'YTick', 1:numel(best), 'YTickLabel', names, 'XTick', [], 'FontSize', 11, 'TickLength', [0 0]);
            for c = 1:C
                text(c, numel(best) + 0.6, A.labels{c}, 'Parent', ax, 'Rotation', 90, 'HorizontalAlignment', 'right', ...
                     'VerticalAlignment', 'middle', 'FontSize', 9, 'Color', s.ink, 'Interpreter', 'none');
            end
            for i = 1:numel(best)
                for c = 1:C
                    if E(i, c) >= 10
                        color = s.ink;
                        if E(i, c) > 24
                            color = [1 1 1];
                        end
                        label(ax, c, i, sprintf('%.0f', E(i, c)), 'Color', color, 'FontSize', 9);
                    end
                end
            end
        case 'predictions'
            r = rec(ctx.k);
            headline(parent, sprintf('Predictions of %s, %s', prettyName(r.name), prettyName(r.features)), ...
                     'Random test images. Green = correct. Red = wrong, with the predicted class and the true class below.');
            rng(7);
            gallery(parent, A, r, te, randperm(numel(te), min(40, numel(te))));
        case 'mistakes'
            r = rec(ctx.k);
            wrong = find(r.yhat ~= A.y(te));
            headline(parent, sprintf('Only the mistakes of %s, %s', prettyName(r.name), prettyName(r.features)), ...
                     sprintf('%d of %d test images are wrong. Many of these are dark, blurred or covered.', numel(wrong), numel(te)));
            if ~isempty(wrong)
                pick = wrong(unique(round(linspace(1, numel(wrong), min(40, numel(wrong))))));
                gallery(parent, A, r, te, pick);
            end
        case 'knn'
            r = rec(ctx.k);
            headline(parent, 'KNN: ordering the training samples shortens the search', ...
                     sprintf('Both searches give the same answer for %.2f %% of the test images. The ordered one skips groups that are too far away.', 100 * r.extra.agreement));
            data = {[100, 100 * r.extra.distFraction], [r.extra.bruteTime, r.predictTime]};
            titles = {'Distances that are computed', 'Search time for the whole test set'};
            units = {'%', 'seconds'};
            forms = {'%.1f %%', '%.2f s'};
            for k = 1:2
                ax = axes('Parent', parent, 'Position', [0.05 + (k - 1) * 0.24, 0.14, 0.19, 0.68]);
                hold(ax, 'on');
                drawBars(ax, 1, data{k}(1), 0.5, s.soft);
                drawBars(ax, 2, data{k}(2), 0.5, s.orange);
                hold(ax, 'off');
                for i = 1:2
                    label(ax, i, data{k}(i) + max(data{k}) * 0.03, sprintf(forms{k}, data{k}(i)), 'FontWeight', 'bold');
                end
                styleAxes(ax, titles{k}, '', units{k});
                set(ax, 'XLim', [0.4 2.6], 'YLim', [0 max(data{k}) * 1.1], 'XTick', 1:2, 'XTickLabel', {'brute force', 'ordered'}, 'XGrid', 'off');
            end
            knnSketch(parent, A, r);
        case 'svm'
            r = rec(ctx.k);
            headline(parent, sprintf('SVM training (%s)', prettyName(r.features)), ...
                     'The quantity that gradient descent makes smaller: margin errors plus the size of the weights, summed over all classes.');
            ax = axes('Parent', parent, 'Position', [0.07 0.12 0.90 0.72]);
            plot(ax, 1:numel(r.model.loss), r.model.loss, '-', 'Color', s.blue, 'LineWidth', 2);
            styleAxes(ax, 'Objective (logarithmic scale)', 'Step', 'Value');
            set(ax, 'XLim', [0 numel(r.model.loss)], 'YScale', 'log', 'YMinorGrid', 'off');
        case 'reduction'
            region = numel(A.selected);
            lda = size(A.grad.X, 2);
            R = A.ent.Rstar;
            bits = [A.ent.origMeanPixels * 8, R ^ 2 * 8, R ^ 2 * log2(A.dr.Bstar), lda * 32, region * 32];
            names = {'original gray image (mean)', sprintf('resized to %dx%d', R, R), sprintf('and quantized to %d levels', A.dr.Bstar), ...
                     sprintf('gradient + LDA, %d numbers', lda), sprintf('region means, %d numbers', region)};
            acc = {'', '', bestAcc(rec, 'images'), bestAcc(rec, 'gradientLDA'), bestAcc(rec, 'regionMeans')};
            headline(parent, 'Task 10: how small does an image become?', 'Bits per image on a logarithmic scale, and the best test accuracy reached with each representation.');
            ax = axes('Parent', parent, 'Position', [0.24 0.14 0.72 0.70]);
            patch('XData', [50 * ones(1, 5); bits; bits; 50 * ones(1, 5)], 'YData', [(1:5) - 0.25; (1:5) - 0.25; (1:5) + 0.25; (1:5) + 0.25], ...
                  'FaceColor', s.blue, 'EdgeColor', 'none', 'Parent', ax);
            styleAxes(ax, 'Size of one image', 'Bits', '');
            set(ax, 'XScale', 'log', 'YDir', 'reverse', 'XLim', [50 max(bits) * 25], 'YLim', [0.4 5.6], 'YTick', 1:5, 'YTickLabel', names, 'YGrid', 'off', 'XMinorGrid', 'off');
            for i = 1:5
                t = sprintf('%.0f bits  (%.0fx smaller)', bits(i), bits(1) / bits(i));
                if i == 1
                    t = sprintf('%.0f bits', bits(i));
                end
                if ~isempty(acc{i})
                    t = [t '   ' acc{i}];
                end
                text(bits(i) * 1.12, i, t, 'Parent', ax, 'FontSize', 11, 'Color', s.ink, 'Interpreter', 'none');
            end
    end
end

function [names, M] = accuracyTable(rec)
    sets = {'regionMeans', 'gradientLDA', 'images'};
    names = {};
    for i = 1:numel(rec)
        if ~any(strcmp(names, rec(i).name))
            names{end+1} = rec(i).name;
        end
    end
    M = nan(numel(names), 3);
    for i = 1:numel(rec)
        M(strcmp(names, rec(i).name), strcmp(sets, rec(i).features)) = rec(i).testAcc;
    end
end

function t = bestAcc(rec, set)
    k = find(strcmp({rec.features}, set));
    t = '';
    if ~isempty(k)
        [a, i] = max([rec(k).testAcc]);
        t = sprintf('best accuracy %.1f %% (%s)', 100 * a, prettyName(rec(k(i)).name));
    end
end

function [from, to, count] = topConfusions(M, n)
    M(1:size(M, 1)+1:end) = 0;
    [v, ord] = sort(M(:), 'descend');
    n = min(n, sum(v > 0));
    [from, to] = ind2sub(size(M), ord(1:n));
    count = v(1:n);
end

function gallery(parent, A, r, te, pick)
    s = uiStyle();
    ax = canvasAxes(parent, [0.01 0.01 0.98 0.90], [0 10 * 1.2], [0 4 * 1.48]);
    for i = 1:numel(pick)
        n = te(pick(i));
        x = mod(i - 1, 10) * 1.2 + 0.1;
        y = floor((i - 1) / 10) * 1.48 + 0.05;
        ok = r.yhat(pick(i)) == A.y(n);
        color = s.bad;
        if ok
            color = s.good;
        end
        placeImage(ax, A.images(:, :, n), x, y, 1, 1, viewRange(A.images(:, :, n)));
        rectangle('Parent', ax, 'Position', [x y 1 1], 'EdgeColor', color, 'LineWidth', 3);
        if ok
            label(ax, x + 0.5, y + 1.13, A.labels{A.y(n)}, 'FontSize', 9);
        else
            label(ax, x + 0.5, y + 1.13, ['said: ' A.labels{r.yhat(pick(i))}], 'FontSize', 8, 'FontWeight', 'bold');
            label(ax, x + 0.5, y + 1.28, ['true: ' A.labels{A.y(n)}], 'FontSize', 8, 'Color', s.muted);
        end
    end
end

function knnSketch(parent, A, r)
% The groups made by knnTrain, seen in the first two features.
    s = uiStyle();
    m = r.model;
    ax = axes('Parent', parent, 'Position', [0.55 0.10 0.42 0.74]);
    x = methodInput(A, 'features', r.features, A.split.test(1));
    if numel(x) == 1
        x(2) = 0;                   % a single feature is drawn on a line
        m.X(:, 2) = 0;
        m.centers(:, 2) = 0;
    end
    [~, d] = sort(sqrt(sum((m.centers - x) .^ 2, 2)) - m.radius(m.last));
    near = false(size(m.X, 1), 1);
    for j = d(1:max(1, round(numel(d) * 0.05)))'
        near(m.first(j):m.last(j)) = true;
    end
    hold(ax, 'on');
    plot(ax, m.X(~near, 1), m.X(~near, 2), '.', 'Color', s.soft, 'MarkerSize', 3);
    plot(ax, m.X(near, 1), m.X(near, 2), '.', 'Color', s.blue, 'MarkerSize', 5);
    h1 = plot(ax, nan, nan, 'o', 'Color', s.soft, 'MarkerFaceColor', s.soft, 'MarkerSize', 7);
    h2 = plot(ax, nan, nan, 'o', 'Color', s.blue, 'MarkerFaceColor', s.blue, 'MarkerSize', 7);
    h3 = plot(ax, m.centers(:, 1), m.centers(:, 2), 'x', 'Color', s.muted, 'MarkerSize', 6);
    h4 = plot(ax, x(1), x(2), 'p', 'Color', s.orange, 'MarkerFaceColor', s.orange, 'MarkerSize', 18);
    hold(ax, 'off');
    styleAxes(ax, 'One test sample and the groups closest to it (first two features)');
    set(ax, 'XTick', [], 'YTick', []);
    legend(ax, [h4 h2 h1 h3], {'test sample', 'closest 5 % of the groups', 'other training samples', 'group centers'}, 'Location', 'northeast');
end
