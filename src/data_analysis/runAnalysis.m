function A = runAnalysis(dataFolder, opts)
% Data analysis module: Tasks 1-5, 7 and 8 on one dataset.
    [images, y, classNames, groups] = loadDataset(dataFolder, opts);
    verifyDataset(images, y, classNames, groups);
    fprintf('%d images, %d classes, %d tracks\n', numel(images), numel(classNames), numel(unique(groups)));

    A.version = 2;
    A.dataFolder = dataFolder;
    A.y = y;
    A.classNames = classNames;
    A.labels = classLabels(classNames);
    A.split = splitData(y, groups, opts.splitRatios, opts.seed);
    A.nTracks = numel(unique(groups));
    A.sizes = cell2mat(cellfun(@size, images(:), 'UniformOutput', false));
    fprintf('Split: %d train, %d validation, %d test\n', numel(A.split.train), numel(A.split.val), numel(A.split.test));

    original = images;
    if opts.cropBorder
        images = cellfun(@cropBorder, images, 'UniformOutput', false);
    end
    A.samples = pickSamples(original, images, y, A.split);
    clear original

    fprintf('Task 1: mean entropy versus resolution\n');
    [resized, A.ent] = entropyAnalysis(images, y, A.split, opts);
    clear images
    fprintf('Task 1: selected resolution %d x %d\n', A.ent.Rstar, A.ent.Rstar);

    fprintf('Task 2: dynamic range\n');
    [A.images, A.dr] = dynamicRange(resized, y, A.split, opts);
    fprintf('Task 2: selected %d gray levels (bin size %d)\n', A.dr.Bstar, A.dr.wStar);
    if opts.saveProcessedImages
        levels = A.images;
        save(fullfile(opts.resultsDir, 'processed_images.mat'), 'resized', 'levels', 'y', 'classNames');
    end
    clear resized levels

    Z = normalizeImages(A.images);
    A.Q = A.dr.Bstar;
    A.sepLevels = 2 .^ (1:8);
    fprintf('Tasks 3-5, 7, 8: region means\n');
    [A.grids, A.chosen] = gridSearch(Z, y, A.split, opts, A.Q, A.sepLevels);
    g = A.grids(A.chosen);
    A.G = g.G;
    A.selected = g.sel.chosen;
    A.X = double(g.F(:, A.selected));
    fprintf('Chosen grid %dx%d with %d features: %s\n', A.G, A.G, numel(A.selected), mat2str(A.selected));

    fprintf('Task 8 refinement: gradient region means + LDA\n');
    A.grad = gradientSearch(Z, y, A.split, opts);
    seps = cell(1, numel(A.sepLevels));
    for i = 1:numel(A.sepLevels)
        seps{i} = separability(A.grad.X, y, A.sepLevels(i));
    end
    A.grad.sep = [seps{:}];
    fprintf('Chosen gradient grid %dx%d, %d features\n', A.grad.G, A.grad.G, size(A.grad.X, 2));
end

function samples = pickSamples(original, cropped, y, split)
% One clear training image per class for the figures: high contrast in the middle
% of the sign, not too small.
    C = max(y);
    samples = struct('raw', cell(1, C), 'crop', cell(1, C), 'index', cell(1, C));
    inTrain = false(numel(y), 1);
    inTrain(split.train) = true;
    for c = 1:C
        idx = find(y == c & inTrain);
        side = cellfun(@(I) min(size(I)), cropped(idx));
        big = idx(side >= min(48, max(side)));
        contrast = cellfun(@centerContrast, cropped(big));
        [~, k] = max(contrast);
        samples(c).raw = original{big(k)};
        samples(c).crop = cropped{big(k)};
        samples(c).index = big(k);
    end
end

function c = centerContrast(I)
    [h, w] = size(I);
    I = double(I(round(0.25 * h):round(0.75 * h), round(0.25 * w):round(0.75 * w)));
    c = std(I(:));
end
