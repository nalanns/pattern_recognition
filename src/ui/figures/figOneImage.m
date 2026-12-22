function figOneImage(parent, A, rec, t)
% Task 9: one test image (t = position in the test set) and the answer of every trained method.
    s = uiStyle();
    n = A.split.test(t);
    truth = A.y(n);
    headline(parent, sprintf('Test image %d: %s', t, A.labels{truth}), 'Each trained method answers with a class; the small picture is a training image of that class.');
    ax = canvasAxes(parent, [0.03 0.18 0.34 0.62], [0 1], [0 1.12]);
    placeImage(ax, A.images(:, :, n), 0, 0, 1, 1, viewRange(A.images(:, :, n)));
    label(ax, 0.5, 1.06, sprintf('true class: %s', A.labels{truth}), 'FontSize', 13, 'FontWeight', 'bold');
    m = numel(rec);
    ax = canvasAxes(parent, [0.42 0.05 0.56 0.84], [0 9], [0 max(m, 5) * 1.15]);
    for i = 1:m
        y = (i - 1) * 1.15 + 0.05;
        guess = rec(i).yhat(t);
        color = s.bad;
        verdict = 'wrong';
        if guess == truth
            color = s.good;
            verdict = 'correct';
        end
        text(0.1, y + 0.32, prettyName(rec(i).name), 'Parent', ax, 'FontSize', 13, 'FontWeight', 'bold', 'Color', s.ink);
        text(0.1, y + 0.72, prettyName(rec(i).features), 'Parent', ax, 'FontSize', 11, 'Color', s.muted);
        placeImage(ax, A.samples(guess).crop, 3.4, y, 1, 1, viewRange(A.samples(guess).crop));
        rectangle('Parent', ax, 'Position', [3.4 y 1 1], 'EdgeColor', color, 'LineWidth', 3);
        text(4.7, y + 0.32, A.labels{guess}, 'Parent', ax, 'FontSize', 13, 'Color', s.ink, 'Interpreter', 'none');
        text(4.7, y + 0.72, verdict, 'Parent', ax, 'FontSize', 11, 'Color', s.muted);
    end
end
