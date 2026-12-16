function model = knnTrain(X, y, p)
    [~, model.dim] = max(var(X, 0, 1));
    [model.key, ord] = sort(X(:, model.dim));
    model.X = X(ord, :);
    model.y = y(ord);
    model.K = p.K;
end
