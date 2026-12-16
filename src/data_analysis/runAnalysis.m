function A = runAnalysis(dataFolder, opts)
    cacheFile = fullfile(opts.resultsDir, 'images_cache.mat');
    if opts.useCache && exist(cacheFile, 'file')
        S = load(cacheFile);
        if strcmp(S.dataFolder, dataFolder)
            images = S.images; y = S.y; classNames = S.classNames; groups = S.groups;
            fprintf('Loaded %d images from cache\n', numel(images));
        else
            [images, y, classNames, groups] = loadImages(dataFolder);
            save(cacheFile, 'dataFolder', 'images', 'y', 'classNames', 'groups');
        end
    else
        [images, y, classNames, groups] = loadImages(dataFolder);
        if opts.useCache
            save(cacheFile, 'dataFolder', 'images', 'y', 'classNames', 'groups');
        end
    end
    v = str2double(classNames);
    if all(~isnan(v))
        [~, ord] = sort(v);
        classNames = classNames(ord);
        newIdx(ord) = 1:numel(ord);
        y = reshape(newIdx(y), [], 1);
    end
    fprintf('%d images, %d classes, %d tracks\n', numel(images), numel(classNames), numel(unique(groups)));

    A.dataFolder = dataFolder;
    A.y = y;
    A.classNames = classNames;
    A.split = splitData(y, groups, opts.splitRatios, opts.seed);
    fprintf('Split: %d train, %d validation, %d test\n', numel(A.split.train), numel(A.split.val), numel(A.split.test));

    [images, A.ent] = entropyAnalysis(images);
    fprintf('Task 1: selected resolution %d x %d\n', A.ent.Rstar, A.ent.Rstar);

    [images, A.dr] = dynamicRange(images);
    fprintf('Task 2: bin size %d, %d gray levels\n', A.dr.wStar, A.dr.Bstar);

    images = normalizeImages(images);

    A.Q = A.dr.Bstar;
    A.sepLevels = 2 .^ (1:log2(A.dr.Bstar));
    fprintf('Tasks 3-5, 7, 8: feature grids\n');
    [A.grids, A.chosen] = gridSearch(images, y, A.split, opts.gridSizes, A.Q, A.sepLevels, opts.requiredAccuracy);
    g = A.grids(A.chosen);
    A.G = g.G;
    A.selected = g.sel.chosen;
    A.X = g.F(:, A.selected);
    fprintf('Chosen grid %dx%d with %d features: %s\n', A.G, A.G, numel(A.selected), mat2str(A.selected));

    R = A.ent.Rstar;
    A.T = zeros(R, R, 1, numel(images));
    for n = 1:numel(images)
        A.T(:, :, 1, n) = images{n};
    end
end
