function results = runTests()
    root = fileparts(fileparts(mfilename('fullpath')));
    addpath(genpath(fullfile(root, 'src')));
    rng(0);
    results = struct('name', {}, 'pass', {});

    I = uint8([zeros(4, 8); 255 * ones(4, 8)]);
    results(end+1) = check('Entropy of a two-level image is 1 bit', abs(imageEntropy(I) - 1) < 1e-12);
    results(end+1) = check('Entropy of a constant image is 0', imageEntropy(uint8(7 * ones(8))) == 0);

    I = kron(reshape(1:16, 4, 4)', ones(2));
    results(end+1) = check('4x4 block means of an 8x8 image', isequal(extractFeatures({I}, 4), 1:16));

    results(end+1) = check('Knee point of a saturating curve', kneePoint(log2([4 8 16 32 64]), [1 3 3.6 3.8 3.85]) == 2);

    results(end+1) = check('Plateau resolution of the GTSRB entropy curve', plateauResolution([4 8 16 32], [3.67 5.02 5.76 6.02]) == 16);
    results(end+1) = check('Plateau resolution falls back to the largest', plateauResolution([4 8 16], [1 2 3]) == 16);

    Z = normalizeImages({[1 2; 3 4] * 5 + 7, 3 * ones(2)});
    results(end+1) = check('Image standardization', abs(mean(Z{1}(:))) < 1e-12 && abs(std(Z{1}(:), 1) - 1) < 1e-12 && all(Z{2}(:) == 0));

    X = [1 1; 1 1; 2 2; 3 3; 3 3];
    s = separability(X, [1; 2; 1; 2; 2], 3);
    results(end+1) = check('Separability counts single-class groups', abs(s.ratioGroups - 2 / 3) < 1e-12 && abs(s.ratioImages - 3 / 5) < 1e-12);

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
        a = knnPredict(model, Xte);
        b = knnPredictBrute(model, Xte);
        results(end+1) = check(sprintf('Accelerated KNN equals brute force (K=%d)', K), isequal(a, b));
    end

    Xtr = randi(4, 800, 3);
    ytr = randi(5, 800, 1);
    Xte = randi(4, 300, 3);
    model = knnTrain(Xtr, ytr, struct('K', 3));
    results(end+1) = check('Accelerated KNN equals brute force with tied distances', ...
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
    m = svmTrain(Xb, yb, struct('lambda', 1e-3, 'lr', 0.1, 'epochs', 300));
    results(end+1) = check('SVM separates Gaussian blobs', mean(svmPredict(m, Xv) == yv) > 0.95);

    results(end+1) = check('CNN gradient check (relative error < 1e-6)', cnnGradCheck() < 1e-6);

    [T, yt] = stripes(200);
    [Tv, yvv] = stripes(100);
    net = cnnInit(cnnParseConfig('conv 4 3, pool 2, fc 16'), [8 8 1], 2);
    p = struct('epochs', 5, 'lr', 0.05, 'momentum', 0.9, 'batch', 20);
    net = cnnTrain(net, T, yt, Tv, yvv, p);
    results(end+1) = check('CNN learns horizontal vs vertical stripes', mean(cnnPredict(net, Tv) == yvv) > 0.95);

    nPass = sum([results.pass]);
    fprintf('\n%d / %d tests passed\n', nPass, numel(results));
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
