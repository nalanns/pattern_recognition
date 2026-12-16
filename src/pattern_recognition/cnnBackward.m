function grads = cnnBackward(net, caches, dZ)
    nL = numel(net.layers);
    grads = cell(nL, 1);
    d = dZ;
    for l = nL:-1:1
        L = net.layers{l};
        switch L.type
            case 'fc'
                grads{l} = struct('W', d * caches{l}', 'b', sum(d, 2));
                d = L.W' * d;
            case 'relu'
                d = d .* caches{l};
            case 'flatten'
                d = reshape(d, caches{l});
            case 'pool'
                d = poolBackward(d, L.p, caches{l});
            case 'conv'
                [d, grads{l}] = convBackward(d, L, caches{l});
        end
    end
end

function [dX, g] = convBackward(dOut, L, cache)
    H = cache.size(1); W = cache.size(2); C = cache.size(3); N = cache.size(4);
    k = L.k;
    Ho = H - k + 1;
    Wo = W - k + 1;
    dOutM = reshape(permute(dOut, [1 2 4 3]), Ho * Wo * N, L.F)';
    g.W = dOutM * cache.cols';
    g.b = sum(dOutM, 2);
    dCols = L.W' * dOutM;
    dX = zeros(H, W, C, N);
    r = 0;
    for c = 1:C
        for j = 1:k
            for i = 1:k
                r = r + 1;
                dX(i:i+Ho-1, j:j+Wo-1, c, :) = dX(i:i+Ho-1, j:j+Wo-1, c, :) + reshape(dCols(r, :), Ho, Wo, 1, N);
            end
        end
    end
end

function dX = poolBackward(dOut, p, cache)
    H = cache.size(1); W = cache.size(2); C = cache.size(3); N = cache.size(4);
    Ho = floor(H / p);
    Wo = floor(W / p);
    M = numel(dOut);
    dcol = zeros(p * p, M);
    dcol(sub2ind([p * p M], cache.idx, 1:M)) = dOut(:)';
    dXr = permute(reshape(dcol, p, p, Ho, Wo, C, N), [1 3 2 4 5 6]);
    dX = zeros(H, W, C, N);
    dX(1:Ho*p, 1:Wo*p, :, :) = reshape(dXr, Ho * p, Wo * p, C, N);
end
