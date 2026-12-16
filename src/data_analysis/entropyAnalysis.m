function [images, ent] = entropyAnalysis(images)
    N = numel(images);
    hw = cell2mat(cellfun(@(I) [size(I, 1) size(I, 2)], images, 'UniformOutput', false));
    ent.origMeanPixels = mean(hw(:, 1) .* hw(:, 2));
    maxRes = max(4, 2 ^ floor(log2(median(min(hw, [], 2)))));

    ent.resList = 2 .^ (2:log2(maxRes));
    ent.meanEnt = zeros(size(ent.resList));
    for i = 1:numel(ent.resList)
        r = ent.resList(i);
        e = zeros(N, 1);
        for n = 1:N
            e(n) = imageEntropy(imresize(images{n}, [r r]));
        end
        ent.meanEnt(i) = mean(e);
    end

    ent.gains = diff(ent.meanEnt);
    ent.Rstar = plateauResolution(ent.resList, ent.meanEnt);
    for n = 1:N
        images{n} = imresize(images{n}, [ent.Rstar ent.Rstar]);
    end
end
