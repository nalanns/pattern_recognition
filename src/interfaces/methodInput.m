function X = methodInput(A, input, idx)
% Input of a recognition method for the samples idx.
%   'images'     R x R x 1 x N, normalized gray images (CNN)
%   'features'   N x d, region means chosen in Task 5 (all other methods)
    if strcmp(input, 'images')
        Z = normalizeImages(A.images(:, :, idx));
        X = reshape(Z, size(Z, 1), size(Z, 2), 1, []);
    else
        X = A.X(idx, :);
    end
end
