function yhat = naiveBayesPredict(model, X)
    C = numel(model.classes);
    L = zeros(size(X, 1), C);
    for c = 1:C
        L(:, c) = model.logPrior(c) - 0.5 * sum(log(2 * pi * model.var(c, :))) ...
                  - 0.5 * sum((X - model.mu(c, :)) .^ 2 ./ model.var(c, :), 2);
    end
    [~, k] = max(L, [], 2);
    yhat = model.classes(k);
end
