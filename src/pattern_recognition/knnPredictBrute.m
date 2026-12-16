function yhat = knnPredictBrute(model, Xq)
    Xs = model.X;
    ys = model.y;
    K = model.K;
    q = size(Xq, 1);
    yhat = zeros(q, 1);
    chunk = 500;
    for s = 1:chunk:q
        idx = s:min(s + chunk - 1, q);
        D = zeros(numel(idx), size(Xs, 1));
        for j = 1:size(Xs, 2)
            D = D + (Xq(idx, j) - Xs(:, j)') .^ 2;
        end
        [~, ord] = sort(D, 2);
        for i = 1:numel(idx)
            yhat(idx(i)) = knnVote(ys(ord(i, 1:K)));
        end
    end
end
