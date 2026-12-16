function model = svmTrain(X, y, p)
    model.mean = mean(X, 1);
    model.std = std(X, 1, 1) + 1e-12;
    Xs = (X - model.mean) ./ model.std;
    model.classes = unique(y);
    [n, d] = size(Xs);
    C = numel(model.classes);
    [~, yi] = ismember(y, model.classes);
    T = -ones(n, C);
    T(sub2ind([n C], (1:n)', yi(:))) = 1;
    W = zeros(d, C);
    b = zeros(1, C);
    for ep = 1:p.epochs
        S = Xs * W + b;
        G = -(T .* ((T .* S) < 1));
        W = W - p.lr * (p.lambda * W + Xs' * G / n);
        b = b - p.lr * sum(G, 1) / n;
    end
    model.W = W;
    model.b = b;
end
