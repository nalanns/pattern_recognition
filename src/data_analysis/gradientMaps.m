function maps = gradientMaps(images, nBins)
% Splits the image gradient into nBins direction maps (full circle, dark-to-bright
% direction kept). Each pixel is shared by the two nearest directions.
    images = single(images);
    [H, W, ~] = size(images);
    gx = (images(:, [2:W W], :) - images(:, [1 1:W-1], :)) / 2;
    gy = (images([2:H H], :, :) - images([1 1:H-1], :, :)) / 2;
    strength = sqrt(gx .^ 2 + gy .^ 2);
    direction = mod(atan2(gy, gx), 2 * pi) / (2 * pi) * nBins;
    lower = floor(direction);
    share = direction - lower;
    lower = mod(lower, nBins);
    upper = mod(lower + 1, nBins);
    maps = cell(1, nBins);
    for b = 1:nBins
        maps{b} = strength .* ((lower == b - 1) .* (1 - share) + (upper == b - 1) .* share);
    end
end
