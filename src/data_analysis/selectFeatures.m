function sel = selectFeatures(F, y, split, order, stride)
% Task 5: accuracy with the top k ranked features for k = 1 ... d, and the
% smallest subset within the allowed drop. The baseline with all features is
% refAcc. Extra features can also hurt 1NN, so the target is the best accuracy
% reached with any k; it is never below the baseline.
% Forward selection is a second way to build subsets: it adds the feature that
% helps most together with those already chosen. It searches on every
% stride-th image (neighboring frames of a track are nearly equal) and the
% resulting order is then measured on all images.
    if nargin < 5
        stride = 1;
    end
    Xtr = single(F(split.train, :));
    ytr = y(split.train);
    Xva = single(F(split.val, :));
    yva = y(split.val);
    d = size(F, 2);

    sel.topCurve = zeros(1, d);
    for k = 1:d
        cols = order(1:k);
        sel.topCurve(k) = nn1Accuracy(Xtr(:, cols), ytr, Xva(:, cols), yva);
    end
    sel.refAcc = sel.topCurve(d);

    sel.forwardSet = forwardSearch(Xtr(1:stride:end, :), ytr(1:stride:end), Xva(1:stride:end, :), yva(1:stride:end));
    sel.forwardAcc = zeros(1, numel(sel.forwardSet));
    for k = 1:numel(sel.forwardSet)
        cols = sel.forwardSet(1:k);
        sel.forwardAcc(k) = nn1Accuracy(Xtr(:, cols), ytr, Xva(:, cols), yva);
    end

    sel.bestAcc = max([sel.topCurve sel.forwardAcc]);
    sel.allowedDrop = standardError(sel.bestAcc, numel(yva));
    goal = sel.bestAcc - sel.allowedDrop;
    kTop = find(sel.topCurve >= goal, 1);
    kFwd = find(sel.forwardAcc >= goal, 1);
    if isempty(kTop) || (~isempty(kFwd) && kFwd < kTop)
        sel.chosen = sel.forwardSet(1:kFwd);
        sel.chosenMethod = 'forward selection';
        sel.chosenAcc = sel.forwardAcc(kFwd);
    else
        sel.chosen = order(1:kTop);
        sel.chosenMethod = 'top-k ranking';
        sel.chosenAcc = sel.topCurve(kTop);
    end
end

function chosen = forwardSearch(Xtr, ytr, Xva, yva)
% The distance matrix grows by one feature per step, so a candidate only needs
% its own squared difference. Stops when 3 steps in a row bring no improvement.
    n = size(Xtr, 1);
    q = size(Xva, 1);
    remaining = 1:size(Xtr, 2);
    chosen = [];
    curve = [];
    D = zeros(n, q, 'single');
    while ~isempty(remaining)
        acc = zeros(size(remaining));
        for i = 1:numel(remaining)
            f = remaining(i);
            [~, nearest] = min(D + (Xtr(:, f) - Xva(:, f)') .^ 2, [], 1);
            acc(i) = mean(ytr(nearest(:)) == yva);
        end
        [best, i] = max(acc);
        f = remaining(i);
        chosen(end+1) = f;
        curve(end+1) = best;
        remaining(i) = [];
        D = D + (Xtr(:, f) - Xva(:, f)') .^ 2;
        [~, peak] = max(curve);
        if numel(curve) - peak >= 3
            break;
        end
    end
end
