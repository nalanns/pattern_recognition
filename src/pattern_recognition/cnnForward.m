function [Z, caches] = cnnForward(net, X)
% Runs the images X (R x R x 1 x N) through the network. Z(c, n) is the score of
% class c for image n; caches keep what cnnBackward needs.
    nL = numel(net.layers);
    caches = cell(nL, 1);
    for l = 1:nL
        L = net.layers{l};
        switch L.type
            case 'conv'
                [X, caches{l}] = convForward(X, L);
            case 'relu'
                caches{l} = X > 0;
                X = X .* caches{l};
            case 'pool'
                [X, caches{l}] = poolForward(X, L.p);
            case 'flatten'
                caches{l} = [size(X, 1) size(X, 2) size(X, 3) size(X, 4)];
                X = reshape(X, [], size(X, 4));
            case 'fc'
                caches{l} = X;
                X = L.W * X + L.b;
        end
    end
    Z = X;
end

function [out, cache] = convForward(X, L)
% Every k x k x C window becomes one row of "rows"; the convolution is then one
% matrix product with the filters.
    H = size(X, 1); W = size(X, 2); C = size(X, 3); N = size(X, 4);
    k = L.k;
    Ho = H - k + 1;
    Wo = W - k + 1;
    rows = zeros(Ho * Wo * N, k * k * C, class(X));
    r = 0;
    for c = 1:C
        for j = 1:k
            for i = 1:k
                r = r + 1;
                rows(:, r) = reshape(X(i:i+Ho-1, j:j+Wo-1, c, :), [], 1);
            end
        end
    end
    out = rows * L.W' + L.b';
    out = permute(reshape(out, Ho, Wo, N, L.F), [1 2 4 3]);
    cache.rows = rows;
    cache.size = [H W C N];
end

function [out, cache] = poolForward(X, p)
    H = size(X, 1); W = size(X, 2); C = size(X, 3); N = size(X, 4);
    Ho = floor(H / p);
    Wo = floor(W / p);
    Xr = reshape(X(1:Ho*p, 1:Wo*p, :, :), p, Ho, p, Wo, C, N);
    Xr = reshape(permute(Xr, [1 3 2 4 5 6]), p * p, []);
    [m, idx] = max(Xr, [], 1);
    out = reshape(m, Ho, Wo, C, N);
    cache.idx = idx;
    cache.size = [H W C N];
end
