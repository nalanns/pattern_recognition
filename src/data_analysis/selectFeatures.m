function sel = selectFeatures(F, y, split, order)
    Xtr = F(split.train, :);
    ytr = y(split.train);
    Xva = F(split.val, :);
    yva = y(split.val);
    d = size(F, 2);

    sel.topCurve = zeros(1, d);
    for k = 1:d
        cols = order(1:k);
        sel.topCurve(k) = nn1Accuracy(Xtr(:, cols), ytr, Xva(:, cols), yva);
    end
    sel.refAcc = sel.topCurve(d);
    [sel.bestAcc, sel.bestK] = max(sel.topCurve);
    sel.allowedDrop = sqrt(sel.bestAcc * (1 - sel.bestAcc) / numel(yva));
    goal = sel.bestAcc - sel.allowedDrop;
    sel.kTop = find(sel.topCurve >= goal, 1);
    sel.topSet = order(1:sel.kTop);

    sel.forwardSet = [];
    sel.forwardAcc = [];
    remaining = 1:d;
    while ~isempty(remaining)
        best = -1;
        bestF = 0;
        for f = remaining
            cols = [sel.forwardSet f];
            a = nn1Accuracy(Xtr(:, cols), ytr, Xva(:, cols), yva);
            if a > best
                best = a;
                bestF = f;
            end
        end
        sel.forwardSet(end+1) = bestF;
        sel.forwardAcc(end+1) = best;
        remaining(remaining == bestF) = [];
        if best >= goal
            break;
        end
    end

    if numel(sel.forwardSet) < numel(sel.topSet)
        sel.chosen = sel.forwardSet;
        sel.chosenMethod = 'forward selection';
        sel.chosenAcc = sel.forwardAcc(end);
    else
        sel.chosen = sel.topSet;
        sel.chosenMethod = 'top-k ranking';
        sel.chosenAcc = sel.topCurve(sel.kTop);
    end
end
