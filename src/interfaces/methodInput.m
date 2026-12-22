function X = methodInput(A, input, featureSet, idx)
% Input of a recognition method for the samples idx.
%   'images'                    R x R x 1 x N, normalized gray images (CNN)
%   'features', 'regionMeans'   region means chosen in Task 5
%   'features', 'gradientLDA'   gradient region means + LDA (Task 8 refinement)
    if strcmp(input, 'images')
        Z = normalizeImages(A.images(:, :, idx));
        X = reshape(Z, size(Z, 1), size(Z, 2), 1, []);
    elseif strcmp(featureSet, 'gradientLDA')
        X = A.grad.X(idx, :);
    elseif strcmp(featureSet, 'regionMeans')
        X = A.X(idx, :);
    else
        error('Unknown feature set %s', featureSet);
    end
end
