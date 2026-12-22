function verifyDataset(images, y, classNames, groups)
% Task 10: check labels and input formats before anything is computed.
    N = numel(images);
    if N == 0
        error('The dataset is empty');
    end
    if numel(y) ~= N || numel(groups) ~= N
        error('Images, labels and tracks do not have the same length');
    end
    if any(y < 1) || any(y > numel(classNames)) || any(y ~= round(y))
        error('Labels must be integers 1 ... %d', numel(classNames));
    end
    if numel(unique(y)) ~= numel(classNames)
        error('Some classes have no images');
    end
    bad = find(~cellfun(@(I) isa(I, 'uint8') && ndims(I) == 2 && min(size(I)) >= 4, images), 1);
    if ~isempty(bad)
        error('Image %d is not a grayscale uint8 image of at least 4x4 pixels', bad);
    end
end
