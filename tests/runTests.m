function results = runTests()
    root = fileparts(fileparts(mfilename('fullpath')));
    addpath(genpath(fullfile(root, 'src')));
    rng(0);
    results = struct('name', {}, 'pass', {});

    I = uint8([zeros(4, 8); 255 * ones(4, 8)]);
    results(end+1) = check('Entropy of a two-level image is 1 bit', abs(imageEntropy(I) - 1) < 1e-12);
    results(end+1) = check('Entropy of a constant image is 0', imageEntropy(uint8(7 * ones(8))) == 0);

    results(end+1) = check('Task 1: plateau is the first level that gains less than the tolerance', ...
                           plateauResolution([4 8 16 32 64], [3.7 5.1 5.8 6.03 6.03], 0.1) == 32);
    results(end+1) = check('Task 1: without a plateau the largest resolution is used', plateauResolution([4 8 16], [1 2 3], 0.1) == 16);

    small = uint8(randi(255, 10, 12));
    big = uint8(randi(255, 40, 50));
    results(end+1) = check('Border removal keeps the center and never empties an image', ...
                           isequal(cropBorder(big), big(6:35, 6:45)) && isequal(cropBorder(small), small));

    dark = uint8(repmat(20 + (0:9), 10, 1));
    [J, range] = stretchRange(dark);
    results(end+1) = check('Task 2: a dark image is spread over all gray values', range == 10 && J(1, 1) == 0 && J(1, 10) == 230 && all(diff(double(J(1, :))) > 0));

    I = repmat(uint8([0 64; 128 255]), [2 2 6]);
    y6 = [1 2 1 2 1 2]';
    sp6 = struct('train', (1:4)', 'val', (5:6)');
    [L, dr] = dynamicRange(I, y6, sp6, struct('binCounts', [256 4 2], 'searchStride', 1));
    results(end+1) = check('Task 2: occupied bins and entropy of a four-level image', ...
                           isequal(dr.occupied, [4 4 2]) && max(abs(dr.meanEnt - [2 2 1])) < 1e-9 && max(L(:)) == dr.Bstar - 1);

    I = kron(reshape(1:16, 4, 4)', ones(2));
    results(end+1) = check('Task 3: 4x4 block means of an 8x8 image', isequal(extractFeatures(I, 4), single(1:16)));

    Z = normalizeImages(cat(3, [1 2; 3 4] * 5 + 7, 3 * ones(2)));
    results(end+1) = check('Image standardization', abs(mean(mean(Z(:, :, 1)))) < 1e-6 && abs(std(reshape(Z(:, :, 1), [], 1), 1) - 1) < 1e-6 && all(all(Z(:, :, 2) == 0)));

    ramp = repmat(1:8, 8, 1);
    maps = gradientMaps(cat(3, ramp, ramp'), 8);
    results(end+1) = check('Gradient maps separate horizontal and vertical edges', ...
                           min(min(maps{1}(:, 2:7, 1))) == 1 && max(max(maps{3}(:, :, 1))) < 1e-6 && min(min(maps{3}(2:7, :, 2))) == 1);

    [Xl, yl] = blobs(3, 200, 6);
    Xl = Xl * diag([1 1 1 30 30 30]);
    lda = ldaTrain(Xl, yl, 2, 1e-6);
    P = ldaApply(lda, Xl);
    results(end+1) = check('LDA ignores noisy directions and whitens the classes', ...
                           size(P, 2) == 2 && mean(nearestMean(P, yl) == yl) > 0.95 && abs(mean(var(P(yl == 1, :))) - 1) < 0.3);

    X = [1 1; 1 1; 2 2; 3 3; 3 3];
    s = separability(X, [1; 2; 1; 2; 2], 3);
    results(end+1) = check('Task 7: separability counts single-class groups', abs(s.ratioGroups - 2 / 3) < 1e-12 && abs(s.ratioImages - 3 / 5) < 1e-12 ...
                           && abs(s.singleShare - 1 / 3) < 1e-12 && abs(s.ratioShared - 1 / 2) < 1e-12);

    y = repmat((1:3)', 40, 1);
    groups = (1:120)';
    groups = ceil(groups / 4) + 100 * y;
    sp = splitData(y, groups, [0.7 0.15 0.15], 1);
    noOverlap = isempty(intersect(groups(sp.train), groups(sp.test))) && isempty(intersect(groups(sp.train), groups(sp.val))) ...
                && isempty(intersect(groups(sp.val), groups(sp.test)));
    allUsed = numel(sp.train) + numel(sp.val) + numel(sp.test) == 120;
    results(end+1) = check('Split keeps each track in one subset', noOverlap && allUsed && numel(unique(y(sp.test))) == 3);

    Xtr = randn(500, 4);
    ytr = randi(5, 500, 1);
    Xte = randn(200, 4);
    for K = [1 5]
        model = knnTrain(Xtr, ytr, struct('K', K));
        [a, fraction] = knnPredict(model, Xte);
        b = knnPredictBrute(model, Xte);
        results(end+1) = check(sprintf('Ordered KNN equals brute force with fewer distances (K=%d)', K), isequal(a, b) && fraction < 0.9);
    end
    D = zeros(200, 500);
    for i = 1:200
        D(i, :) = sum((Xtr - Xte(i, :)) .^ 2, 2)';
    end
    [~, ord] = sort(D, 2);
    results(end+1) = check('Ordered KNN equals a plain loop over all distances', isequal(a, plainVote(ytr(ord(:, 1:5)))));

    Xtr = randi(4, 800, 3);
    ytr = randi(5, 800, 1);
    Xte = randi(4, 300, 3);
    model = knnTrain(Xtr, ytr, struct('K', 3));
    results(end+1) = check('Ordered KNN equals brute force with tied distances', ...
                           isequal(knnPredict(model, Xte), knnPredictBrute(model, Xte)));

    F = [0.10 0.20 0.90; 0.12 0.80 0.10; 0.90 0.10 0.15; 0.88 0.82 0.85];
    Ftr = repmat(F, 30, 1) + 0.01 * randn(120, 3);
    Fva = repmat(F, 10, 1) + 0.01 * randn(40, 3);
    Ff = [Ftr, randn(120, 6); Fva, randn(40, 6)];
    yf = [repmat((1:4)', 30, 1); repmat((1:4)', 10, 1)];
    spf = struct('train', (1:120)', 'val', (121:160)');
    sel = selectFeatures(Ff, yf, spf, 1:9);
    results(end+1) = check('Feature selection targets the best subset, not all features', ...
                           sel.bestAcc > sel.refAcc && numel(sel.chosen) <= 3);

    [Xb, yb] = blobs(3, 200, 6);
    [Xv, yv] = blobs(3, 100, 6);
    m = mahalanobisTrain(Xb, yb, struct('reg', 1e-3));
    results(end+1) = check('Mahalanobis separates Gaussian blobs', mean(mahalanobisPredict(m, Xv) == yv) > 0.95);
    m = naiveBayesTrain(Xb, yb, struct());
    results(end+1) = check('Naive Bayes separates Gaussian blobs', mean(naiveBayesPredict(m, Xv) == yv) > 0.95);
    m = svmTrain(Xb, yb, struct('lambda', 1e-3, 'lr', 0.1, 'momentum', 0.9, 'epochs', 200));
    results(end+1) = check('SVM separates Gaussian blobs', mean(svmPredict(m, Xv) == yv) > 0.95 && m.loss(end) < m.loss(1));

    results(end+1) = check('CNN gradient check, one convolution (relative error < 1e-6)', cnnGradCheck('conv 3 3, pool 2, fc 6', [7 7 1]) < 1e-6);
    results(end+1) = check('CNN gradient check, two convolutions (relative error < 1e-6)', cnnGradCheck('conv 3 3, pool 2, conv 4 2, fc 5', [9 9 1]) < 1e-6);

    [T, yt] = stripes(200);
    [Tv, yvv] = stripes(100);
    net = cnnInit(cnnParseConfig('conv 4 3, pool 2, fc 16'), [8 8 1], 2);
    p = struct('epochs', 15, 'lr', 0.05, 'momentum', 0.9, 'batch', 20);
    net = cnnTrain(net, T, yt, Tv, yvv, p);
    results(end+1) = check('CNN learns horizontal vs vertical stripes', mean(cnnPredict(net, Tv) == yvv) > 0.95);

    results(end+1) = check('Suggested CNN fits every resolution', suggestedNetsFit());

    nPass = sum([results.pass]);
    fprintf('\n%d / %d tests passed\n', nPass, numel(results));
end

function ok = suggestedNetsFit()
    ok = true;
    for R = [8 16 32 64]
        net = cnnInit(cnnParseConfig(suggestCnnConfig(R)), [R R 1], 5);
        ok = ok && isequal(size(cnnForward(net, randn(R, R, 1, 2))), [5 2]);
    end
end

function yhat = nearestMean(X, y)
    mu = zeros(max(y), size(X, 2));
    for c = 1:max(y)
        mu(c, :) = mean(X(y == c, :), 1);
    end
    [~, yhat] = min(squaredDistances(X, mu), [], 2);
end

function yhat = plainVote(L)
% Straightforward vote for one row at a time, to compare with knnVote.
    yhat = zeros(size(L, 1), 1);
    for i = 1:size(L, 1)
        count = arrayfun(@(c) sum(L(i, :) == c), L(i, :));
        yhat(i) = L(i, find(count == max(count), 1));
    end
end

function r = check(name, ok)
    r.name = name;
    r.pass = logical(ok);
    if ok
        fprintf('PASS  %s\n', name);
    else
        fprintf('FAIL  %s\n', name);
    end
end

function [X, y] = blobs(C, n, d)
    X = [];
    y = [];
    for c = 1:C
        mu = zeros(1, d);
        mu(c) = 6;
        X = [X; randn(n, d) + mu];
        y = [y; c * ones(n, 1)];
    end
end

function [T, y] = stripes(n)
    T = zeros(8, 8, 1, n);
    y = randi(2, n, 1);
    for i = 1:n
        I = 0.1 * randn(8);
        k = randi(8);
        if y(i) == 1
            I(k, :) = I(k, :) + 1;
        else
            I(:, k) = I(:, k) + 1;
        end
        T(:, :, 1, i) = I;
    end
end
