function grads = cnnBackward(net, caches, dZ)
% Backpropagation: starts with dZ = d loss / d scores and goes through the layers
% from last to first. In every layer the chain rule gives the gradient of the
% weights and the gradient that is passed on to the layer before.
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
                [d, grads{l}] = convBackward(d, L, caches{l}, l > 1);
        end
    end
end

function [dX, g] = convBackward(dOut, L, cache, needInput)
    H = cache.size(1); W = cache.size(2); C = cache.size(3); N = cache.size(4);
    k = L.k;
    Ho = H - k + 1;
    Wo = W - k + 1;
    dRowsOut = reshape(permute(dOut, [1 2 4 3]), Ho * Wo * N, L.F);
    g.W = dRowsOut' * cache.rows;
    g.b = sum(dRowsOut, 1)';
    dX = [];
    if ~needInput
        return;
    end
    dRows = dRowsOut * L.W;
    dX = zeros(H, W, C, N, class(dOut));
    r = 0;
    for c = 1:C
        for j = 1:k
            for i = 1:k
                r = r + 1;
                dX(i:i+Ho-1, j:j+Wo-1, c, :) = dX(i:i+Ho-1, j:j+Wo-1, c, :) + reshape(dRows(:, r), Ho, Wo, 1, N);
            end
        end
    end
end

function dX = poolBackward(dOut, p, cache)
% Only the pixel that was the maximum of its window receives the gradient.
    H = cache.size(1); W = cache.size(2); C = cache.size(3); N = cache.size(4);
    Ho = floor(H / p);
    Wo = floor(W / p);
    M = numel(dOut);
    dcol = zeros(p * p, M, class(dOut));
    dcol(cache.idx + (0:M-1) * p * p) = dOut(:)';
    dXr = permute(reshape(dcol, p, p, Ho, Wo, C, N), [1 3 2 4 5 6]);
    dX = zeros(H, W, C, N, class(dOut));
    dX(1:Ho*p, 1:Wo*p, :, :) = reshape(dXr, Ho * p, Wo * p, C, N);
end
