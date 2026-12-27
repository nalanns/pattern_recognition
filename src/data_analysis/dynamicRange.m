function [levels, dr] = dynamicRange(images, y, split, opts)
% Task 2: first the gray values of every image are spread over the full range
% (stretchRange). Then histograms with 256, 128, ... 2 bins are made for every
% image. Selected is the smallest bin count that still recognizes as well as 256
% levels: 1NN on the validation set, allowed drop = one standard error of the
% difference. Mapping: level = floor(stretched value / bin size), 0 ... B-1.
    [R, ~, N] = size(images);
    original = images;
    [images, dr.range] = stretchRange(images);
    % four training images from very dark or flat to average, for the figures
    [~, ord] = sort(dr.range(split.train));
    pick = split.train(ord(max(1, round([0.02 0.08 0.20 0.50] * numel(ord)))));
    dr.examples = struct('before', original(:, :, pick), 'after', images(:, :, pick), 'range', dr.range(pick));
    clear original
    fprintf('  an average image uses %.0f of the 256 gray values before stretching\n', mean(dr.range));
    H = imageHistograms(images);
    dr.binCounts = opts.binCounts;
    nB = numel(dr.binCounts);
    dr.meanEnt = zeros(1, nB);
    dr.occupied = zeros(1, nB);
    dr.acc = zeros(1, nB);
    dr.allowedDrop = zeros(1, nB);

    tr = split.train(1:opts.searchStride:end);
    va = split.val;
    for i = 1:nB
        B = dr.binCounts(i);
        w = 256 / B;
        h = reshape(sum(reshape(H, w, B, N), 1), B, N);
        dr.occupied(i) = mean(sum(h > 0, 1));
        p = h / (R * R);
        logp = zeros(size(p));
        logp(p > 0) = log2(p(p > 0));
        dr.meanEnt(i) = mean(-sum(p .* logp, 1));
        Ptr = normalizeImages(floor(double(images(:, :, tr)) / w));
        Pva = normalizeImages(floor(double(images(:, :, va)) / w));
        [dr.acc(i), hit] = nn1Accuracy(reshape(Ptr, R * R, [])', y(tr), reshape(Pva, R * R, [])', y(va));
        if i == 1
            reference = hit;
        end
        % both classifiers see the same images, so only the images on which
        % they disagree make the difference uncertain
        dr.allowedDrop(i) = sqrt(sum(hit ~= reference)) / numel(va);
        fprintf('  %3d bins: %5.1f occupied, entropy %.3f bits, 1NN validation accuracy %.4f\n', ...
                B, dr.occupied(i), dr.meanEnt(i), dr.acc(i));
    end
    dr.occFrac = dr.occupied ./ dr.binCounts;
    dr.pooled = sum(H, 2);
    ok = find(dr.acc >= dr.acc(1) - dr.allowedDrop);
    [dr.Bstar, k] = min(dr.binCounts(ok));
    dr.chosen = ok(k);
    dr.wStar = 256 / dr.Bstar;
    levels = uint8(floor(double(images) / dr.wStar));
end

function H = imageHistograms(images)
% 256 x N matrix, one histogram per column.
    [R, C, N] = size(images);
    H = zeros(256, N);
    chunk = 2000;
    for s = 1:chunk:N
        idx = s:min(s + chunk - 1, N);
        v = double(reshape(images(:, :, idx), [], 1)) + 1;
        k = reshape(repmat(1:numel(idx), R * C, 1), [], 1);
        H(:, idx) = accumarray([v k], 1, [256 numel(idx)]);
    end
end
