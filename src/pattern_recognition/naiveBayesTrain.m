function model = naiveBayesTrain(X, y, p)
    model.classes = unique(y);
    C = numel(model.classes);
    d = size(X, 2);
    floorVar = 1e-6 * mean(var(X, 1, 1)) + eps;
    model.mu = zeros(C, d);
    model.var = zeros(C, d);
    model.logPrior = zeros(C, 1);
    for c = 1:C
        Xc = X(y == model.classes(c), :);
        model.mu(c, :) = mean(Xc, 1);
        model.var(c, :) = var(Xc, 1, 1) + floorVar;
        model.logPrior(c) = log(size(Xc, 1) / size(X, 1));
    end
end
