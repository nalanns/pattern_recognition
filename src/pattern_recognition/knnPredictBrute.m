function yhat = knnPredictBrute(model, Xq)
% Reference: compares every test sample with every training sample.
    Xq = double(Xq);
    q = size(Xq, 1);
    n = size(model.X, 1);
    K = min(model.K, n);
    X(model.original, :) = model.X;
    y(model.original, 1) = model.y;
    J = zeros(q, K);
    chunk = 500;
    for s = 1:chunk:q
        idx = s:min(s + chunk - 1, q);
        [~, J(idx, :)] = smallestK(squaredDistances(Xq(idx, :), X), K);
    end
    yhat = knnVote(reshape(y(J), q, K));
end
