function F = extractFeatures(images, G)
% Task 3: divide each image into G x G regions; feature = mean intensity of the
% region, row by row. Input R x R x N array, output N x G^2 matrix.
    [H, W, N] = size(images);
    r = round(linspace(0, H, G + 1));
    c = round(linspace(0, W, G + 1));
    F = zeros(N, G * G, 'single');
    k = 1;
    for i = 1:G
        for j = 1:G
            region = single(images(r(i)+1:r(i+1), c(j)+1:c(j+1), :));
            F(:, k) = reshape(mean(mean(region, 1), 2), N, 1);
            k = k + 1;
        end
    end
end
