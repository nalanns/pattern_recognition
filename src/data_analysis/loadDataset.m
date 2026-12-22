function [images, y, classNames, groups] = loadDataset(dataFolder, opts)
% Loads the labeled images (from the cache if possible) with classes in numeric order.
    cacheFile = fullfile(opts.resultsDir, 'images_cache.mat');
    loaded = false;
    if opts.useCache && exist(cacheFile, 'file')
        S = load(cacheFile);
        if strcmp(S.dataFolder, dataFolder)
            images = S.images; y = S.y; classNames = S.classNames; groups = S.groups;
            fprintf('Loaded %d images from cache\n', numel(images));
            loaded = true;
        end
    end
    if ~loaded
        [images, y, classNames, groups] = loadImages(dataFolder);
        if opts.useCache
            if ~exist(opts.resultsDir, 'dir')
                mkdir(opts.resultsDir);
            end
            save(cacheFile, 'dataFolder', 'images', 'y', 'classNames', 'groups');
        end
    end
    v = str2double(classNames);
    if all(~isnan(v))
        [~, ord] = sort(v);
        classNames = classNames(ord);
        newIdx = zeros(numel(ord), 1);
        newIdx(ord) = 1:numel(ord);
        y = reshape(newIdx(y), [], 1);
    end
end
