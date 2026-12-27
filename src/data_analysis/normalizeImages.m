function Z = normalizeImages(images)
% Zero mean and unit variance for every image (removes brightness and contrast).
% Input and output: R x R x N array.
    [R, C, N] = size(images);
    X = reshape(single(images), R * C, N);
    X = X - mean(X, 1);
    s = sqrt(mean(X .^ 2, 1));
    s(s == 0) = 1;
    Z = reshape(X ./ s, R, C, N);
end
