function [yhat, nDist] = knnPredict(model, Xq)
    Xs = model.X;
    ys = model.y;
    key = model.key;
    dim = model.dim;
    K = model.K;
    n = size(Xs, 1);
    q = size(Xq, 1);
    yhat = zeros(q, 1);
    nDist = 0;
    for i = 1:q
        x = Xq(i, :);
        pos = sum(key < x(dim));
        lo = pos + 1;
        hi = pos;
        d = zeros(0, 1);
        w = max(K, 16);
        while true
            newLo = max(1, pos - w + 1);
            newHi = min(n, pos + w);
            dl = sqDist(Xs, newLo, lo - 1, x);
            dr = sqDist(Xs, hi + 1, newHi, x);
            d = [dl; d; dr];
            nDist = nDist + numel(dl) + numel(dr);
            lo = newLo;
            hi = newHi;
            [ds, ord] = sort(d);
            kk = min(K, numel(d));
            dk = sqrt(ds(kk));
            gapL = inf;
            if lo > 1
                gapL = x(dim) - key(lo - 1);
            end
            gapR = inf;
            if hi < n
                gapR = key(hi + 1) - x(dim);
            end
            if (kk == K && gapL > dk && gapR > dk) || (lo == 1 && hi == n)
                break;
            end
            w = 2 * w;
        end
        yhat(i) = knnVote(ys(lo - 1 + ord(1:kk)));
    end
end

function d = sqDist(Xs, a, b, x)
    d = zeros(max(b - a + 1, 0), 1);
    for j = 1:size(Xs, 2)
        d = d + (Xs(a:b, j) - x(j)) .^ 2;
    end
end
