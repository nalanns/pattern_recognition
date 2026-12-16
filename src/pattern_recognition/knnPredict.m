function yhat = knnPredict(model, Xq)
    Xs = model.X;
    ys = model.y;
    K = min(model.K, size(Xs, 1));
    n = size(Xs, 1);
    q = size(Xq, 1);
    yhat = zeros(q, 1);
    sq = sum(Xs .^ 2, 2)';
    chunk = max(1, floor(2e7 / n));
    for s = 1:chunk:q
        idx = s:min(s + chunk - 1, q);
        m = numel(idx);
        D = sum(Xq(idx, :) .^ 2, 2) + sq - 2 * Xq(idx, :) * Xs';
        nb = zeros(m, K);
        for k = 1:K
            [~, j] = min(D, [], 2);
            nb(:, k) = j;
            D(sub2ind([m n], (1:m)', j)) = inf;
        end
        for i = 1:m
            yhat(idx(i)) = knnVote(ys(nb(i, :)));
        end
    end
end
