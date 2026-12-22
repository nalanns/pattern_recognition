function [out, range] = stretchRange(images)
% Intensity mapping of Task 2. Most photos use only a part of the 256 gray
% values (dark images only 20 or 30 of them). The part between the 1st and the
% 99th percentile of every image is spread linearly over 0 ... 255.
% range(n) = width of the used part in gray values = dynamic range of image n.
    [R, C, N] = size(images);
    X = double(reshape(images, R * C, N));
    S = sort(X, 1);
    lo = S(max(1, round(0.01 * R * C)), :);
    hi = S(round(0.99 * R * C), :);
    range = (hi - lo + 1)';
    X = (X - lo) ./ (hi - lo + 1) * 256;
    out = reshape(uint8(floor(min(max(X, 0), 255))), R, C, N);
end
