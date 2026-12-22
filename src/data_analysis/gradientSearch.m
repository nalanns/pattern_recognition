function grad = gradientSearch(Z, y, split, opts)
% Task 8 refinement, used because gray-value region means do not reach the
% required accuracy. For each grid: region means of the gradient maps, then LDA
% fitted on the training images only. LDA always returns (classes - 1) features,
% so a finer grid does not make the final vector longer. Selected is the smallest
% grid that meets the target, otherwise the most accurate one.
    R = size(Z, 1);
    grad.grids = opts.gradientGrids(opts.gradientGrids <= R);
    grad.acc = nan(size(grad.grids));
    grad.rawCount = grad.grids .^ 2 * opts.gradientBins;
    grad.nBins = opts.gradientBins;
    C = numel(unique(y));
    best = -1;
    for i = 1:numel(grad.grids)
        G = grad.grids(i);
        H = gradientFeatures(Z, G, opts.gradientBins);
        model = ldaTrain(H(split.train, :), y(split.train), C - 1, opts.ldaReg);
        X = ldaApply(model, H);
        grad.acc(i) = nn1Accuracy(X(split.train, :), y(split.train), X(split.val, :), y(split.val));
        fprintf('  Gradient grid %dx%d: %d region means -> LDA %d features, 1NN %.4f (validation)\n', ...
                G, G, grad.rawCount(i), size(X, 2), grad.acc(i));
        if grad.acc(i) > best
            best = grad.acc(i);
            grad.chosen = i;
            grad.G = G;
            grad.lda = model;
            grad.X = X;
        end
        if grad.acc(i) >= opts.requiredAccuracy
            break;
        end
    end
end
