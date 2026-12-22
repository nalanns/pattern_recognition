function [yhat, fraction] = knnPredict(model, Xq)
% Exact K-nearest-neighbor search that uses the order made by knnTrain.
% Every test sample first searches its own group. The K-th distance found there
% is a limit: a group whose closest possible point is farther away is skipped,
% and inside a group only samples with a suitable center distance are compared
% (triangle inequality). fraction = share of all distances that was computed.
    Xq = double(Xq);
    q = size(Xq, 1);
    n = size(model.X, 1);
    K = min(model.K, n);
    M = size(model.centers, 1);
    toCenter = sqrt(squaredDistances(Xq, model.centers));
    [nearest, own] = min(toCenter, [], 2);
    centerGap = sqrt(squaredDistances(model.centers, model.centers));

    bestD = inf(q, K);
    bestI = inf(q, K);
    computed = 0;
    for pass = 1:2
        for j = 1:M
            a = model.first(j);
            b = model.last(j);
            if pass == 1
                rows = find(own == j);
                if isempty(rows)
                    continue;
                end
            else
                limit = sqrt(bestD(:, K));
                ball = toCenter(:, j) - model.radius(b);
                plane = (toCenter(:, j) .^ 2 - nearest .^ 2) ./ max(2 * centerGap(own, j), eps);
                rows = find(own ~= j & max(ball, plane) <= limit + 1e-9);
                if isempty(rows)
                    continue;
                end
                r = model.radius(a:b);
                lo = min(toCenter(rows, j) - limit(rows)) - 1e-9;
                hi = max(toCenter(rows, j) + limit(rows)) + 1e-9;
                inside = find(r >= lo & r <= hi);
                if isempty(inside)
                    continue;
                end
                b = a + inside(end) - 1;
                a = a + inside(1) - 1;
            end
            [bestD(rows, :), bestI(rows, :)] = searchGroup(model, Xq(rows, :), a, b, K, bestD(rows, :), bestI(rows, :));
            computed = computed + numel(rows) * (b - a + 1);
        end
    end
    labels = zeros(n, 1);
    labels(model.original) = model.y;
    yhat = knnVote(reshape(labels(bestI), q, K));
    fraction = (computed + q * M) / (q * n);
end

function [bestD, bestI] = searchGroup(model, Xq, a, b, K, bestD, bestI)
% Compares the test samples with stored samples a ... b and keeps the K best.
% Equal distances are decided by the original sample position, as in brute force.
    [pos, ord] = sort(model.original(a:b));
    D = squaredDistances(Xq, model.X(a - 1 + ord, :));
    [newD, col] = smallestK(D, min(K, numel(pos)));
    allD = [bestD newD];
    allI = [bestI reshape(pos(col), size(col))];
    m = size(allD, 1);
    for k = 1:K
        v = min(allD, [], 2);
        candidates = allI;
        candidates(allD > v) = inf;
        [bestI(:, k), c] = min(candidates, [], 2);
        bestD(:, k) = v;
        at = (1:m)' + (c - 1) * m;
        allD(at) = inf;
        allI(at) = inf;
    end
end
