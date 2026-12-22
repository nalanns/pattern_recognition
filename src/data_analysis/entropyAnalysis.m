function [resized, ent] = entropyAnalysis(images, y, split, opts)
% Task 1: mean image entropy at 4x4, 8x8, 16x16, ... up to the original size.
% The images have different sizes. An image is never enlarged: above its own
% size it keeps its original entropy, because enlarging adds no information.
    N = numel(images);
    side = cellfun(@(I) min(size(I)), images(:));
    ent.origMeanPixels = mean(cellfun(@numel, images(:)));
    ent.resList = 2 .^ (2:max(3, ceil(log2(max(side)))));
    nR = numel(ent.resList);

    native = cellfun(@(I) imageEntropy(I), images(:));
    E = repmat(native, 1, nR);
    for i = 1:nR
        r = ent.resList(i);
        for n = find(side >= r)'
            E(n, i) = imageEntropy(imresize(images{n}, [r r]));
        end
        fprintf('  %3dx%-3d mean entropy %.3f bits\n', r, r, mean(E(:, i)));
    end
    ent.meanEnt = mean(E, 1);
    ent.stdEnt = std(E, 0, 1);
    ent.nativeEnt = mean(native);
    ent.gains = diff(ent.meanEnt);
    ent.realShare = arrayfun(@(r) mean(side >= r), ent.resList);
    ent.tolerance = opts.plateauTolerance;
    ent.Rstar = plateauResolution(ent.resList, ent.meanEnt, ent.tolerance);

    % Do the reduced images still allow recognition? 1NN on the pixels,
    % up to one doubling above the selected resolution.
    tr = split.train(1:opts.searchStride:end);
    va = split.val;
    ent.checkRes = ent.resList(ent.resList <= 2 * ent.Rstar);
    ent.checkAcc = zeros(size(ent.checkRes));
    for i = 1:numel(ent.checkRes)
        r = ent.checkRes(i);
        Ptr = normalizeImages(resizeAll(images(tr), r));
        Pva = normalizeImages(resizeAll(images(va), r));
        ent.checkAcc(i) = nn1Accuracy(reshape(Ptr, r * r, [])', y(tr), reshape(Pva, r * r, [])', y(va));
        fprintf('  %3dx%-3d 1NN validation accuracy %.4f\n', r, r, ent.checkAcc(i));
    end

    resized = resizeAll(images, ent.Rstar);
end

function P = resizeAll(images, r)
    P = zeros(r, r, numel(images), 'uint8');
    for n = 1:numel(images)
        P(:, :, n) = imresize(images{n}, [r r]);
    end
end
