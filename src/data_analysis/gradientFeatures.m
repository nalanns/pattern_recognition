function F = gradientFeatures(images, G, nBins)
% Task 8 refinement: the same region means as in Task 3, but taken on nBins maps
% of the image gradient instead of the gray values. Map b holds the edge strength
% in direction b, so each region says how strong its edges are in every direction.
% Output: N x (G^2 * nBins).
    N = size(images, 3);
    F = zeros(N, G * G * nBins, 'single');
    chunk = 2000;
    for s = 1:chunk:N
        idx = s:min(s + chunk - 1, N);
        maps = gradientMaps(images(:, :, idx), nBins);
        for b = 1:nBins
            F(idx, (b-1)*G*G+1 : b*G*G) = extractFeatures(maps{b}, G);
        end
    end
    F = sqrt(F ./ (sqrt(sum(F .^ 2, 2)) + 1e-6));
end
