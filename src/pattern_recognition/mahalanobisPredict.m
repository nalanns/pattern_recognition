function yhat = mahalanobisPredict(model, X)
    C = numel(model.classes);
    D = zeros(size(X, 1), C);
    for c = 1:C
        Z = (X - model.mu(c, :)) / model.R{c};
        D(:, c) = sum(Z .^ 2, 2);
    end
    [~, k] = min(D, [], 2);
    yhat = model.classes(k);
end
